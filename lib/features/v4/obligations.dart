import 'dart:math' as math;

/// Day keys represent the issuer's civil date, independent of DST offsets.
DateTime civil(DateTime d) => DateTime.utc(d.year, d.month, d.day);
DateTime monthAt(DateTime base, int offset, int day) {
  if (day < 1 || day > 31) throw const FormatException('Invalid schedule');
  final last = DateTime.utc(base.year, base.month + offset + 1, 0);
  return DateTime.utc(last.year, last.month, math.min(last.day, day));
}

enum Phase { expected, review, open, partial, overdue, paid, zero }
enum Proof { scheduled, attempted, debit, confirmed, reversed, failed }

class Posting {
  const Posting(this.id, this.bill, this.at, this.paise, this.proof,
      {this.reverses, this.debitId});
  final String id, bill;
  final String? reverses, debitId;
  final int paise;
  final DateTime at;
  final Proof proof;
}

class ObligationV4 {
  const ObligationV4(this.id, this.issuer, this.due, this.total,
      {this.minimum, this.replaces, this.account, this.provisional = false});
  final String id, issuer;
  final String? replaces, account;
  final DateTime? due;
  final int? total, minimum;
  final bool provisional;
}

typedef BalanceV4 = ({int? remaining, int paid, int credit, bool minimumMet,
    Phase phase, bool pending});

/// Pure replay. The caller supplies one currency and profile per projection.
/// Only explicit, verified full reversals can cancel a confirmed posting.
Map<String, BalanceV4> projectBills(List<ObligationV4> bills,
    Iterable<Posting> input, DateTime now) {
  final byId = {for (final b in bills) b.id: b};
  if (byId.length != bills.length) throw StateError('Duplicate cycle');
  final events = <String, Posting>{};
  final used = <String, String>{};
  final reversedAmount = <String, int>{};
  final blocked = <String>{};
  for (final e in input) {
    if (!byId.containsKey(e.bill) || e.paise <= 0) {
      throw const FormatException('Invalid event');
    }
    final prior = events[e.id];
    if (prior != null && (prior.bill != e.bill || prior.proof != e.proof ||
        prior.paise != e.paise || prior.at != e.at ||
        prior.reverses != e.reverses || prior.debitId != e.debitId)) {
      throw StateError('Inconsistent event replay');
    }
    events[e.id] = e;
  }
  for (final e in events.values) {
    if (e.proof == Proof.reversed) {
      final original = events[e.reverses];
      if (original == null || original.bill != e.bill ||
          original.proof != Proof.confirmed || e.paise > original.paise ||
          original.at.isAfter(e.at) || e.at.isAfter(now)) {
        blocked.add(e.bill);
      } else {
        final next = (reversedAmount[original.id] ?? 0) + e.paise;
        if (next > original.paise) {
          blocked.add(e.bill);
        } else {
          reversedAmount[original.id] = next;
        }
      }
    } else if (e.proof == Proof.confirmed && e.debitId != null) {
      final owner = used.putIfAbsent(e.debitId!, () => e.id);
      if (owner != e.id) throw StateError('Debit allocated twice');
    }
  }
  final paid = <String,int>{};
  final pending = <String, Set<String>>{};
  final resolved = <String>{};
  for (final e in events.values) {
    if (e.at.isAfter(now) && e.proof != Proof.scheduled) {
      blocked.add(e.bill);
      continue;
    }
    final key = '${e.bill}|${e.debitId ?? e.id}';
    if (e.proof == Proof.confirmed || e.proof == Proof.failed) resolved.add(key);
    if (e.proof == Proof.debit || e.proof == Proof.attempted) {
      (pending[e.bill] ??= {}).add(key);
    }
    if (e.proof == Proof.confirmed) {
      final net = e.paise - (reversedAmount[e.id] ?? 0);
      if (net > 0) {
        paid[e.bill] = (paid[e.bill] ?? 0) + net;
      }
    }
  }
  final result = <String, BalanceV4>{};
  for (final b in bills) {
    final n = paid[b.id] ?? 0, total = b.total;
    if ((total ?? 0) < 0 || (b.minimum ?? 0) < 0 ||
        total != null && (b.minimum ?? 0) > total) {
      throw const FormatException('Invalid bill');
    }
    final open = total == null ? null : math.max(0,total-n);
    final waiting = pending[b.id]?.any((k)=>!resolved.contains(k)) ?? false;
    final phase = blocked.contains(b.id) ? Phase.review :
        b.provisional ? Phase.expected :
        open == null || b.due == null ? Phase.review :
        total == 0 ? Phase.zero :
        open == 0 ? Phase.paid :
        civil(b.due!).isBefore(civil(now)) ? Phase.overdue :
        n > 0 ? Phase.partial : Phase.open;
    result[b.id] = (remaining:open,paid:n,credit: total==null?0:math.max(0,n-total),
        minimumMet:b.minimum!=null && n>=b.minimum!,phase:phase,pending:waiting);
  }
  return result;
}

/// Only explicit confirmed supersession removes earlier amounts from the sum.
/// The previous bill is retained for display with its true payment state.
int? payable(List<ObligationV4> bills, Map<String,BalanceV4> states) {
  final byId = {for(final b in bills)b.id:b};
  final omitted = <String>{};
  for(final b in bills) {
    if(b.replaces==null) continue;
    final prev=byId[b.replaces];
    if (prev == null || prev.issuer != b.issuer || prev.due == null ||
        b.due == null || !prev.due!.isBefore(b.due!) ||
        b.provisional || !omitted.add(prev.id)) {
      return null;
    }
  }
  var due=0;
  for(final b in bills) {
    if(omitted.contains(b.id)) continue;
    final s=states[b.id];
    if (s == null || s.phase == Phase.review || s.phase == Phase.expected ||
        s.remaining == null || s.pending) {
      return null;
    }
    due+=s.remaining!;
  }
  return due;
}

typedef CandidateV4 = ({String id, String issuer, String? funding,
    int amount, DateTime at, String? reference, bool used});
enum LinkAction { reject, suggest, automatic }

/// A commitment is a loan or card cycle. Choose date windows relative to that
/// cycle so a receipt on 1 January can refer to a debit on 31 December.
({LinkAction action, String? debit}) matchDebit({
  required CandidateV4 receipt, required List<CandidateV4> debits,
  required DateTime now, required bool permitted, required bool verified,
  required DateTime from, required DateTime through,
}) {
  const reject = (action: LinkAction.reject, debit: null);
  if (receipt.amount<=0 || receipt.used || receipt.at.isAfter(now)) return reject;
  final pool=debits.where((d)=>!d.used && d.amount==receipt.amount &&
      d.issuer==receipt.issuer && !d.at.isAfter(now) &&
      d.at.difference(receipt.at).abs()<=const Duration(hours:72) &&
      (receipt.funding==null || receipt.funding==d.funding)).toList();
  if(pool.isEmpty) return reject;
  final exact=pool.where((d)=>receipt.reference!=null &&
      receipt.reference!.isNotEmpty && d.reference==receipt.reference).toList();
  final selected=exact.length==1 ? exact.single : pool.length==1 ? pool.single : null;
  if(selected==null) return (action:LinkAction.suggest,debit:null);
  final unique=debits.where((d)=>d.reference==receipt.reference).length==1;
  bool inside(DateTime t)=> !civil(t).isBefore(civil(from)) &&
      !civil(t).isAfter(civil(through));
  final auto=permitted && verified && unique && exact.length==1 &&
      receipt.funding!=null && inside(receipt.at) && inside(selected.at) &&
      selected.at.difference(receipt.at).abs()<=const Duration(hours:48);
  return (action:auto?LinkAction.automatic:LinkAction.suggest,debit:selected.id);
}

class RepeatRule {
  const RepeatRule(this.id,this.first,this.everyMonths,{this.last});
  final String id;
  final DateTime first;
  final DateTime? last;
  final int everyMonths;
  Iterable<({String id,DateTime due})> between(DateTime start,DateTime end) sync* {
    if(everyMonths<1 || everyMonths>120) throw const FormatException('Interval');
    final gap=(start.year-first.year)*12+start.month-first.month;
    for(int n=math.max(0,gap~/everyMonths);;n++) {
      final d=monthAt(first,n*everyMonths,first.day);
      if(d.isAfter(civil(end)) || last!=null && d.isAfter(civil(last!))) break;
      if(!d.isBefore(civil(start))) yield (id:'$id/${d.year}/${d.month}',due:d);
    }
  }
}

/// Infer monthly cadence only after three distinct consecutive months.
/// Dates are clamped to the correct month end.
DateTime? missingStatement(Iterable<DateTime> history, DateTime now,{int grace=3}) {
  final dates = history.map(civil).toSet().toList()..sort();
  if(dates.length<3 || grace<0) return null;
  final three=dates.sublist(dates.length-3);
  final days=three.map((e)=>e.day).toList()..sort();
  final target = days[1];
  for(var i=0;i<3;i++){
    if(monthAt(three.first,i,target).difference(three[i]).inDays.abs()>3) return null;
  }
  final expected=monthAt(three.last,1,target);
  return civil(now).difference(expected).inDays>=grace ? expected : null;
}
