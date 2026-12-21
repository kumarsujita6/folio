import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/biometric_lock_service.dart';
import 'package:folio/core/utils/validators.dart';

void main() {
  group('FolioValidators.last4', () {
    test('accepts strictly 4 numeric digits', () {
      expect(FolioValidators.last4('4682'), isNull);
      expect(FolioValidators.last4('0007'), isNull);
    });

    test('rejects full card numbers, letters, and incomplete values', () {
      expect(FolioValidators.last4('4111111111111111'), isNotNull);
      expect(FolioValidators.last4('12345'), isNotNull);
      expect(FolioValidators.last4('123'), isNotNull);
      expect(FolioValidators.last4('12ab'), isNotNull);
      expect(FolioValidators.last4(''), isNotNull);
    });
  });

  group('BiometricLockService.shouldRelock', () {
    final bg = DateTime(2026, 12, 21, 14, 0, 0);

    test('re-locks after 30 seconds in background when enabled', () {
      expect(
        BiometricLockService.shouldRelock(
          backgroundedAt: bg,
          resumedAt: bg.add(const Duration(seconds: 29)),
          lockEnabled: true,
        ),
        isFalse,
      );
      expect(
        BiometricLockService.shouldRelock(
          backgroundedAt: bg,
          resumedAt: bg.add(const Duration(seconds: 30)),
          lockEnabled: true,
        ),
        isTrue,
      );
      expect(
        BiometricLockService.shouldRelock(
          backgroundedAt: bg,
          resumedAt: bg.add(const Duration(minutes: 5)),
          lockEnabled: false,
        ),
        isFalse,
      );
    });
  });
}
