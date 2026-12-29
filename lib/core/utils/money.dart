/// Forms and legacy backups accept rupees. SQLite and calculations use paise.
abstract final class Money {
  static int paise(num amount) {
    if (!amount.isFinite) throw ArgumentError('Invalid amount');
    return double.parse((amount * 100).toStringAsFixed(6)).round();
  }

  static double exact(num amount) => paise(amount) / 100;
  static double remaining(num billed, num paid) =>
      (paise(billed) - paise(paid)).clamp(0, 0x7fffffffffffffff) / 100;
  static int month(DateTime date) => date.year * 100 + date.month;
  static String edit(num amount) =>
      amount.toStringAsFixed(paise(amount) % 100 == 0 ? 0 : 2);
}
