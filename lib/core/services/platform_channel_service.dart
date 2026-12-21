import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// In-memory payload for an imported or shared bank statement PDF.
/// Raw bytes are never written to unencrypted permanent storage.
class IncomingPdfPayload {
  const IncomingPdfPayload({
    required this.bytes,
    required this.fileName,
  });

  final Uint8List bytes;
  final String fileName;

  /// Best-effort wipe of the byte buffer after parsing completes.
  void clear() {
    try {
      bytes.fillRange(0, bytes.length, 0);
    } catch (_) {}
  }
}

/// Bridges Flutter to native Android security, Share-to-Folio PDF intents,
/// and Storage Access Framework APIs without network or storage permissions.
class PlatformChannelService {
  static const MethodChannel _channel =
      MethodChannel('com.folio.finance/platform');

  /// Registers a callback fired when Android delivers a warm-start PDF intent.
  void setPdfSharedHandler(VoidCallback? handler) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onPdfShared') {
        handler?.call();
      }
      return null;
    });
  }

  /// Atomically consumes a buffered PDF shared via `ACTION_SEND` / `ACTION_VIEW`.
  Future<IncomingPdfPayload?> consumePendingPdf() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'consumePendingPdf',
      );
      return _decodePdfPayload(raw);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Opens Android SAF (`ACTION_OPEN_DOCUMENT`, `application/pdf`) and reads
  /// the selected statement directly into memory with zero temp files.
  Future<IncomingPdfPayload?> openPdfFile() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'PDF import requires Android Storage Access Framework.',
      );
    }
    final raw = await _channel.invokeMapMethod<String, dynamic>('openPdfFile');
    return _decodePdfPayload(raw);
  }

  IncomingPdfPayload? _decodePdfPayload(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final bytes = raw['bytes'];
    if (bytes is! Uint8List) return null;
    final name = (raw['fileName'] as String?)?.trim();
    return IncomingPdfPayload(
      bytes: bytes,
      fileName: (name == null || name.isEmpty) ? 'statement.pdf' : name,
    );
  }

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
