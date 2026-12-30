import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/folio_tokens.dart';
import '../../core/ui/folio_toast.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../sms/parser/sms_models.dart';
import 'alert_rules.dart';
import 'review_tools.dart';

String _money(int n)=>CurrencyFormatter.formatInr(n/100);

class ReviewPanel extends ConsumerStatefulWidget {
  const ReviewPanel({super.key});
  @override
  ConsumerState<ReviewPanel> createState()=>_ReviewPanelState();
}

class _ReviewPanelState extends ConsumerState<ReviewPanel> {
  late final tools=ReviewTools(ref.read(appDatabaseProvider));
  late final events=tools.suggestions();
  late final rules=tools.rules();
  bool busy=false;
  Future<void> perform(Future<void> Function() run) async {
    if (busy) return;
    setState(()=>busy=true);
    try {await run();} catch (_) {
      if(mounted) FolioToast.error(context,'Check for a duplicate or an alert that changed.');
    } finally {
      if(mounted) setState(()=>busy=false);
    }
  }
  Future<void> plan(StandardRow r,DateTime? proposed) async {
    final now=DateTime.now();
    final at=await showDatePicker(context:context,initialDate:proposed??now,
        firstDate:DateTime(1970),lastDate:DateTime(now.year+20));
    if(at==null || !mounted) return;
    final initial=r.paise==null?'':(r.paise!/100).toStringAsFixed(2);
    var text=initial;
    final value=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(
      title: Text('Add ${r.owner} to bills?'),
      content: Column(mainAxisSize:MainAxisSize.min,children:[
        Text('Due ${MaterialLocalizations.of(ctx).formatMediumDate(at)}. Check existing bills first. This creates one planned payment without debiting your account.'),
        TextFormField(initialValue:initial,keyboardType:const TextInputType.numberWithOptions(decimal:true),
          onChanged:(v)=>text=v,decoration:const InputDecoration(labelText:'Amount in INR')),
      ]),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
        FilledButton(onPressed:(){
          final n=AlertRules.paise(text.trim());
          if(n==null||n<=0){FolioToast.error(ctx,'Enter a positive INR amount.');return;}
          Navigator.pop(ctx,n);
        },child:const Text('Add to plan')),
      ]));
    if(value==null || !mounted) return;
    final rule=jsonDecode(r.payload)['suggested'];
    var selected=r;
    if(ReviewTools.categories.contains(rule) && rule!=r.owner) {
      final apply=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
          title:Text('Use $rule for this bill?'),actions:[
            TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text('Keep ${r.owner}')),
            FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text('Use $rule')),
          ]));
      if(apply==null||!mounted)return;
      if(apply)selected=r.copyWith(owner:rule as String);
    }
    await tools.accept(r,at,value,null,category:selected.owner);
    if(mounted) FolioToast.success(context,'Added. Assign a bank in Planning.');
  }
  Future<void> learn(StandardRow r) async {
    final category=await showModalBottomSheet<String>(context:context,
      useSafeArea:true,builder:(ctx)=>ListView(shrinkWrap:true,children:[
        const ListTile(title:Text('Suggest a category next time'),
          subtitle:Text('For this sender and alert type only. Existing suggestions stay unchanged. No money will be moved or recorded.')),
        for(final c in ReviewTools.categories)ListTile(title:Text(c),onTap:()=>Navigator.pop(ctx,c)),
      ]));
    if(category==null||!mounted)return;
    await tools.remember(r,category);
    if(mounted)FolioToast.success(context,'Saved locally for future suggestions.');
  }
  Future<void> restore() async {
    final rows=await tools.repairPreview();
    if(!mounted) return;
    if(rows.isEmpty){FolioToast.info(context,'No eligible missing bills found.');return;}
    final chosen=<String>{};
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(
      builder:(ctx,refresh)=>AlertDialog(
        title:const Text('Recover for review'),
        content:SizedBox(width:360,child:ListView(shrinkWrap:true,children:[
          const Text('These older bills may have been dismissed. Select only those you want back in Review. No payments will be posted.'),
          for(final row in rows) CheckboxListTile(
            value:chosen.contains(row.token),
            title:Text(SmsParsedUpdate.fromReview(jsonDecode(row.payload)).summary),
            subtitle:Text(MaterialLocalizations.of(ctx).formatMediumDate(row.at)),
            onChanged:(v)=>refresh((){if(v==true){chosen.add(row.token);}else{chosen.remove(row.token);}})),
        ])),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
          FilledButton(onPressed:chosen.isEmpty?null:()=>Navigator.pop(ctx,true),child:const Text('Restore selected')),
        ])));
    if(ok!=true||!mounted) return;
    final count=await tools.restoreForReview(chosen);
    if(!mounted) return;
    ref.invalidate(pendingSmsUpdatesProvider);
    FolioToast.info(context,'$count restored for review.');
  }
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    TextButton(onPressed:busy?null:()=>perform(restore),child:const Text('Check for missing bills from earlier scans')),
    StreamBuilder<List<StandardRow>>(stream:rules,builder:(ctx,snap){
      final list=snap.data??const <StandardRow>[];
      if(list.isEmpty)return const SizedBox.shrink();
      return ExpansionTile(title:const Text('Local biller rules'),children:[
        for(final rule in list) ListTile(title:Text('${rule.owner} to ${rule.payload}'),
          subtitle:Text('Saved ${MaterialLocalizations.of(ctx).formatMediumDate(rule.at)}'),
          trailing:TextButton(onPressed:busy?null:()=>perform(()=>tools.forget(rule)),child:const Text('Forget'))),
      ]);
    }),
    StreamBuilder<List<StandardRow>>(stream:events,builder:(ctx,snap){
      if(snap.hasError) return const Text('Could not check suggested bills.');
      final rows=snap.data??const <StandardRow>[];
      if(rows.isEmpty) return const SizedBox.shrink();
      return ExpansionTile(title:Text('Check ${rows.length} possible bills or payments'),
        subtitle:const Text('These do not change balances.'),children:[
          for(final r in rows) buildSuggestion(r),
        ]);
    }),
  ]);
  Widget buildSuggestion(StandardRow r) {
    final data = jsonDecode(r.payload);
    final d = data['due'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(data['due']);
    final date = d == null
        ? 'Date unknown'
        : MaterialLocalizations.of(context).formatMediumDate(d);
    final minPaise = data['minPaise'] as int?;
    final amountText = r.paise != null
        ? _money(r.paise!)
        : (minPaise != null
              ? 'Total unknown (Min ${_money(minPaise)})'
              : 'Check amount');
    return Padding(padding:const EdgeInsets.all(FolioSpacing.sm),child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${r.owner} \u00B7 ${data["reason"]}',style:Theme.of(context).textTheme.titleMedium),
      Text('$date \u00B7 $amountText'),
      if(tools.canPlan(r) && data['suggested']!=null)
        Text('Your local category suggestion is ${data["suggested"]}.'),
      if(tools.canPlan(r))TextButton(onPressed:busy?null:()=>perform(()=>learn(r)),child:const Text('Teach Folio')),
      if(!tools.canPlan(r)) const Text('Compare with the original statement or debit in Wallet or Money.'),
      Wrap(children:[
        if(tools.canPlan(r)) TextButton(onPressed:busy?null:()=>perform(()=>plan(r,d)),child:const Text('Review bill')),
        TextButton(onPressed:busy?null:()=>perform(()=>tools.hide(r)),child:const Text('Dismiss suggestion')),
      ]),
    ]));
  }
}
