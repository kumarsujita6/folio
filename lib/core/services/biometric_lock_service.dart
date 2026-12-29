import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Result returned when attempting to unlock the Folio vault.
enum AuthAttemptStatus {
  authenticated,
  failed,
  deviceUnsupported,
  missingCredentials,
  lockedOut,
  cancelled,
}

/// Handles biometric / device-credential authentication via `local_auth`.
class BiometricLockService {
  BiometricLockService({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Auto-lock timeout duration when the app stays in the background.
  static const Duration autoLockTimeout = Duration(seconds: 30);

  /// Returns `true` if the device supports biometrics or screen-lock credentials.
  Future<bool> isDeviceSupported() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Prompts the user for fingerprint, face, or device PIN/pattern/password.
  Future<AuthAttemptStatus> authenticate({
    String reason = 'Unlock your encrypted Folio vault',
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return AuthAttemptStatus.deviceUnsupported;
    }
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        return AuthAttemptStatus.deviceUnsupported;
      }
      final didAuth = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
      return didAuth
          ? AuthAttemptStatus.authenticated
          : AuthAttemptStatus.cancelled;
    } on PlatformException catch (e) {
      if (e.code == 'NotAvailable' || e.code == 'NotEnrolled') {
        return AuthAttemptStatus.deviceUnsupported;
      }
      return AuthAttemptStatus.failed;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet) {
        return AuthAttemptStatus.missingCredentials;
      }
      if (e.code == LocalAuthExceptionCode.temporaryLockout ||
          e.code == LocalAuthExceptionCode.biometricLockout) {
        return AuthAttemptStatus.lockedOut;
      }
      if (e.code == LocalAuthExceptionCode.userCanceled ||
          e.code == LocalAuthExceptionCode.systemCanceled) {
        return AuthAttemptStatus.cancelled;
      }
      return AuthAttemptStatus.failed;
    } catch (_) {
      return AuthAttemptStatus.failed;
    }
  }

  /// Pure helper for unit testing the 30-second background re-lock rule.
  static bool shouldRelock({
    required DateTime? backgroundedAt,
    required DateTime resumedAt,
    required bool lockEnabled,
    Duration timeout = autoLockTimeout,
  }) {
    if (!lockEnabled || backgroundedAt == null) return false;
    return resumedAt.difference(backgroundedAt) >= timeout;
  }
}
