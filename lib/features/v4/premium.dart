import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../core/motion/folio_tactile_ui.dart';
import '../../core/theme/folio_tokens.dart';
import '../../core/utils/currency_formatter.dart';
import '../insights/portfolio.dart';
import 'alert_rules.dart';

String money4(int paise) => CurrencyFormatter.formatInr(paise/100,forceDecimals:true);

class CopperPanel extends StatelessWidget {
  const CopperPanel({super.key,required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context)=>RepaintBoundary(
    child: ClipRRect(borderRadius:BorderRadius.circular(FolioRadius.card),
      child:DecoratedBox(decoration:const BoxDecoration(gradient:RadialGradient(
        center:Alignment(1,-1),radius:1.15,colors:[Color(0xFF653723),Color(0xFF28272A),Color(0xFF1C1C20)])),
        child:CustomPaint(painter:const _Lines(),child:child))));
}

class _Lines extends CustomPainter {
  const _Lines();
  @override
  void paint(Canvas canvas,Size size) {
    final p=Paint()..color=const Color(0x40FF9459)..style=PaintingStyle.stroke..strokeWidth=.8;
    for(var i=0;i<40;i++){
      final a=i/40;
      canvas.drawPath(Path()..moveTo(size.width*(.50+.48*a),0)
          ..quadraticBezierTo(size.width*(1-.12*a),size.height*a*.4,
            size.width+12,size.height*(.76-.43*a)),p);
    }
  }
  @override
  bool shouldRepaint(_Lines oldDelegate)=>false;
}

class FolioBrandMark extends StatelessWidget {
  const FolioBrandMark({super.key, this.size = 28});
  final double size;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: const _FolioMarkPainter(),
        ),
      );
}

class _FolioMarkPainter extends CustomPainter {
  const _FolioMarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = const Color(0xFFFF7034)
      ..style = PaintingStyle.fill;
    final stem = Path()
      ..moveTo(w * 0.14, h * 0.10)
      ..lineTo(w * 0.88, h * 0.10)
      ..lineTo(w * 0.78, h * 0.30)
      ..lineTo(w * 0.36, h * 0.30)
      ..lineTo(w * 0.36, h * 0.90)
      ..lineTo(w * 0.14, h * 0.90)
      ..close();
    final bar = Path()
      ..moveTo(w * 0.36, h * 0.44)
      ..lineTo(w * 0.72, h * 0.44)
      ..lineTo(w * 0.64, h * 0.62)
      ..lineTo(w * 0.36, h * 0.62)
      ..close();
    canvas.drawPath(stem, paint);
    canvas.drawPath(bar, paint);
  }

  @override
  bool shouldRepaint(covariant _FolioMarkPainter oldDelegate) => false;
}

class OverviewBalance extends StatelessWidget {
  const OverviewBalance({
    super.key,
    required this.p,
    required this.review,
    required this.calculation,
    required this.accounts,
    this.onDaysTap,
  });
  final Portfolio p;
  final bool review;
  final VoidCallback calculation, accounts;
  final VoidCallback? onDaysTap;
  @override
  Widget build(BuildContext context){
    final text=Theme.of(context).textTheme;
    final known=p.banks.any((b)=>b.balanceKnown != false);
    final value=p.buffer??p.cash;
    final amount=known?money4(value.abs()):'Amount unknown';
    final split=amount.split('.');
    final label=p.buffer==null?'Known cash':value<0?'Projected shortfall':
        review?'After known bills':'Safe to spend';
    final small=text.bodySmall!.tabular.copyWith(color:const Color(0xFFDFDCDD));
    Widget figure(String label,String amount)=>Column(
        crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:small),
      const SizedBox(height:4),
      Text(amount,style:text.titleMedium!.tabular.copyWith(color:Colors.white)),
    ]);
    return CopperPanel(child:Padding(padding:const EdgeInsets.all(FolioSpacing.lg),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            Expanded(
              child: InkWell(
                onTap: onDaysTap,
                borderRadius: BorderRadius.circular(FolioRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          '$label \u00B7 ${p.days} days',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall!.copyWith(color: Colors.white),
                        ),
                      ),
                      if (onDaysTap != null) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            IconButton(onPressed:calculation,tooltip:'See calculation',
                icon:const Icon(Icons.info_outline,color:Colors.white,size:20)),
          ]),
          if(!known)Text('Amount unknown',style:text.headlineSmall!.copyWith(color:Colors.white))
          else TactileRollingAmount(value:value.abs()/100,wholeText:split.first,
            decimalText:split.length==2?'.${split.last}':null,
            color:Colors.white,decimalColor:const Color(0xFFCAC9CC),fontSize:41),
          if(review) Text('Some bills still need checking.',style:small),
          if(p.reserve>0) Text('Includes a reserve of ${money4(p.reserve)}',style:small),
          const Divider(height:30,color:Color(0x33FFFFFF)),
          IntrinsicHeight(
            child: Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Expanded(child:InkWell(onTap:accounts,child:ConstrainedBox(
                constraints:const BoxConstraints(minHeight:48),
                child:figure(known?'Available cash':'Link a bank',known?money4(p.cash):'Add account')))),
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: const Color(0x33FFFFFF),
              ),
              Expanded(child:figure('Bills due',money4(p.due))),
            ]),
          ),
        ])));
  }
}

class ScenarioPanel extends StatefulWidget {
  const ScenarioPanel({super.key,required this.portfolio});
  final Portfolio portfolio;
  @override
  State<ScenarioPanel> createState()=>_ScenarioPanelState();
}

class _ScenarioPanelState extends State<ScenarioPanel> {
  int? bank,spend=0;
  bool income=false;
  @override
  Widget build(BuildContext context){
    final p=widget.portfolio;
    final eligible=p.banks.where((b)=>b.balanceKnown != false).toList();
    final selected=eligible.where((b)=>b.id==bank).firstOrNull;
    final base=income?p.scenario:p.runway;
    final out=spend??0;
    final low=base.reduce((a,b)=>a<b?a:b)-out;
    final idx=base.indexWhere((v)=>v<out);
    final date=DateTime(p.today.year,p.today.month,p.today.day+idx);
    final gaps=p.gaps(simulation: {if(selected!=null)selected.id:-out});
    return ExpansionTile(title:const Text('What if I spend today?'),
      subtitle:const Text('A simulation only. No money moves.'),
      childrenPadding:const EdgeInsets.all(FolioSpacing.md),
      children:[
        TextField(decoration:const InputDecoration(labelText:'Purchase amount in INR'),
          keyboardType:const TextInputType.numberWithOptions(decimal:true),
          onChanged:(v)=>setState(()=>spend=v.isEmpty?0:AlertRules.paise(v.trim()))),
        DropdownButton<int>(isExpanded:true,value:selected?.id,hint:const Text('Choose funding account'),
          items:[for(final b in eligible) DropdownMenuItem(value:b.id,
            child:Text('${b.accountNickname} \u2022\u2022 ${b.last4}',overflow:TextOverflow.ellipsis))],
          onChanged:(v)=>setState(()=>bank=v)),
        SwitchListTile(title:const Text('Include expected income in combined forecast'),
            value:income,onChanged:(v)=>setState(()=>income=v)),
        if(spend==null) const Text('Enter an INR amount with at most two decimals.')
        else if(p.buffer==null) const Text('Complete your balances to see the projection.')
        else ...[
          Text('Lowest combined balance  ${money4(low)}',style:Theme.of(context).textTheme.titleMedium!.tabular),
          if(idx>=0) Text('First projected gap  ${DateFormat.yMMMd().format(date)}'),
          if(selected!=null && out>(selected.currentBalance*100).round())
            const Text('Purchase exceeds the selected balance.'),
          for(final gap in gaps.entries)
            Text('${eligible.firstWhere((e)=>e.id==gap.key).accountNickname} needs ${money4(gap.value.$2)} for ${p.label(gap.value.$1)}.'),
          const Text('Account estimates exclude future income and bills without a funding account.'),
        ],
      ]);
  }
}
