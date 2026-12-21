import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridges Flutter to native Android security & Storage Access Framework APIs
/// without requesting any cloud or broad storage permissions.
class PlatformChannelService {
  static const MethodChannel _channel =
      MethodChannel('com.folio.finance/platform');

  /// Returns whether screenshots & recent-app previews are currently allowed.
  /// Defaults to `false` (FLAG_SECURE enabled).
  Future<bool> getAllowScreenshots() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>('getAllowScreenshots');
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Toggles Android `FLAG_SECURE` dynamically and persists the preference
  /// natively so it applies immediately on the next app launch.
  Future<bool> setAllowScreenshots(bool allow) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return allow;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'setAllowScreenshots',
        {'allow': allow},
      );
      return result ?? allow;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens Android's Storage Access Framework (`ACTION_CREATE_DOCUMENT`) to
  /// write an encrypted backup file. Returns `true` if saved, `false` if cancelled.
  Future<bool> saveBackupFile({
    required String suggestedName,
    required String content,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'Backup file picker requires Android Storage Access Framework.',
      );
    }
    final result = await _channel.invokeMethod<bool>(
      'saveBackupFile',
      {'suggestedName': suggestedName, 'content': content},
    );
    return result ?? false;
  }

  /// Opens Android's Storage Access Framework (`ACTION_OPEN_DOCUMENT`) to
  /// pick an encrypted backup file. Returns `null` if the user cancelled.
  Future<String?> openBackupFile() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'Backup file picker requires Android Storage Access Framework.',
      );
    }
    return _channel.invokeMethod<String>('openBackupFile');
  }
}
