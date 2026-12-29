import '../../core/utils/money.dart';

abstract final class SnapshotValidation {
  static const amounts = {
    'creditCards': 'totalDue',
    'loans': 'emiAmount',
    'bankAccounts': 'currentBalance',
    'paymentHistory': 'amount',
    'bankTransactions': 'amount',
    'statements': 'totalDue',
    'statementTransactions': 'amount',
    'cardTransactions': 'amount',
  };
  static Map<String, int> totals(Map<String, dynamic> data) => {
    for (final e in amounts.entries)
      e.key: (data[e.key] as List? ?? []).fold<int>(
        0,
        (n, r) => n + Money.paise((r[e.value] ?? 0) as num),
      ),
  };
  static void check(Map<String, dynamic> data, {String profile = 'personal'}) {
    Never fail() =>
        throw const FormatException('Incomplete or inconsistent Folio backup');
    try {
      final version = data['schemaVersion'] as int;
      if (data['app'] != 'Folio' ||
          version < 1 ||
          version > 10 ||
          (data['profile'] ?? 'personal') != profile ||
          DateTime.tryParse(data['exportedAt']) == null) {
        fail();
      }
      final required = [
        'creditCards',
        'loans',
        'bankAccounts',
        'paymentHistory',
        if (version >= 2) ...['statements', 'statementTransactions'],
        if (version >= 4) ...['bankTransactions', 'cardTransactions'],
        if (version >= 6) 'processedSmsKeys',
        if (version >= 8) 'processedImapUids',
        if (version >= 9) ...['billingCycles', 'reviewItems'],
        if (version >= 10) 'standardRecords',
      ];
      final ids = <String, Set<int>>{};
      for (final name in required) {
        if (data[name] is! List) fail();
        final seen = ids[name] = <int>{};
        for (final row in data[name]) {
          if (row is! Map) fail();
          if ((version >= 10 && amounts.containsKey(name)) ||
              row['id'] != null) {
            final id = row['id'] as int;
            if (id < 1 || !seen.add(id)) fail();
          }
          if (['creditCards', 'bankAccounts'].contains(name) &&
              !RegExp(r'^\d{4}$').hasMatch(row['last4'])) {
            fail();
          }
          for (final key in [
            'txDate',
            'createdAt',
            'paidAt',
            'statementDate',
            'dueDate',
            'activeDueDate',
          ]) {
            if (row[key] is String && DateTime.tryParse(row[key]) == null) {
              fail();
            }
          }
        }
      }
      void link(
        String collection,
        String key,
        String parent, {
        bool optional = false,
      }) {
        for (final row in (data[collection] as List? ?? [])) {
          final id = row[key];
          if (optional && id == null) continue;
          if (!(ids[parent]?.contains(id) ?? false)) fail();
        }
      }

      link('statements', 'cardId', 'creditCards');
      link('statementTransactions', 'statementId', 'statements');
      link('cardTransactions', 'statementId', 'statements', optional: true);
      link(
        'statementTransactions',
        'ledgerId',
        'cardTransactions',
        optional: true,
      );
      for (final n in [
        'statementTransactions',
        'cardTransactions',
        'billingCycles',
      ]) {
        link(n, 'cardId', 'creditCards');
      }
      link('bankTransactions', 'accountId', 'bankAccounts');
      link('paymentHistory', 'bankTxId', 'bankTransactions', optional: true);
      link('loans', 'linkedBankAccountId', 'bankAccounts', optional: true);
      link('creditCards', 'fundingBankId', 'bankAccounts', optional: true);
      for (final row in data['paymentHistory']) {
        final parent = switch (row['entityType']) {
          'loan' => 'loans',
          'card' => 'creditCards',
          _ => fail(),
        };
        if (!ids[parent]!.contains(row['entityId'])) fail();
      }
      if (version >= 10) {
        for (final e in totals(data).entries) {
          if (data['totals'][e.key] != e.value) fail();
        }
      }
    } catch (_) {
      fail();
    }
  }
}
