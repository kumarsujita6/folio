import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// In-memory payload for an imported or shared bank statement PDF.
/// Raw bytes are never written to unencrypted permanent storage.
class IncomingPdfPayload {
  const IncomingPdfPayload({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  /// Best-effort wipe of the byte buffer after parsing completes.
  void clear() {
    try {
      bytes.fillRange(0, bytes.length, 0);
    } catch (_) {}
  }
}

/// Raw NFC read envelope strictly containing non-sensitive summary fields.
/// Full PAN and expiry date are zeroed inside native code before crossing.
class RawNfcCardRead {
  const RawNfcCardRead({required this.last4, required this.network, this.bin});

  final String last4;
  final String network;
  final String? bin;
}

class UpiAppInfo {
  const UpiAppInfo({required this.packageName, required this.appName});

  final String packageName;
  final String appName;
}

class RawSmsEnvelope {
  const RawSmsEnvelope({
    required this.id,
    required this.sender,
    required this.body,
    required this.dateMs,
  });

  final int id;
  final String sender;
  final String body;
  final int dateMs;
}

/// Bridges Flutter to native Android security, Share-to-Folio PDF intents,
/// NFC EMV IsoDep reader, scoped UPI Quick-Pay, optional SMS inbox reader,
/// and Storage Access Framework APIs.
class PlatformChannelService {
  static const MethodChannel _channel = MethodChannel(
    'com.folio.finance/platform',
  );

  VoidCallback? _onPdfShared;
  void Function(RawNfcCardRead read)? _onNfcCardRead;
  void Function(String message)? _onNfcError;
  bool _handlerRegistered = false;

  void _ensureHandler() {
    if (_handlerRegistered ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    _handlerRegistered = true;
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onPdfShared':
          _onPdfShared?.call();
        case 'onNfcCardRead':
          final map = call.arguments;
          if (map is Map) {
            final last4 = (map['last4'] as String?) ?? '';
            final network = (map['network'] as String?) ?? 'Other';
            final bin = map['bin'] as String?;
            if (last4.length == 4) {
              _onNfcCardRead?.call(
                RawNfcCardRead(last4: last4, network: network, bin: bin),
              );
            }
          }
        case 'onNfcError':
          final msg = call.arguments as String? ?? 'NFC read error';
          _onNfcError?.call(msg);
      }
      return null;
    });
  }

  void setPdfSharedHandler(VoidCallback? handler) {
    _onPdfShared = handler;
    _ensureHandler();
  }

  void setNfcHandlers({
    void Function(RawNfcCardRead read)? onCardRead,
    void Function(String message)? onError,
  }) {
    _onNfcCardRead = onCardRead;
    _onNfcError = onError;
    _ensureHandler();
  }

  // --- PDF Share / SAF ---

  Future<IncomingPdfPayload?> consumePendingPdf() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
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

  // --- Screen Protection ---

  Future<bool> getAllowScreenshots() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('getAllowScreenshots') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> setAllowScreenshots(bool allow) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return allow;
    try {
      return await _channel.invokeMethod<bool>('setAllowScreenshots', {
            'allow': allow,
          }) ??
          allow;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  // --- Backup SAF ---

  Future<bool> saveBackupFile({
    required String suggestedName,
    required String content,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'Backup file picker requires Android Storage Access Framework.',
      );
    }
    return await _channel.invokeMethod<bool>('saveBackupFile', {
          'suggestedName': suggestedName,
          'content': content,
        }) ??
        false;
  }

  Future<String?> openBackupFile() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'Backup file picker requires Android Storage Access Framework.',
      );
    }
    return _channel.invokeMethod<String>('openBackupFile');
  }

  // --- Offline NFC Tap-to-Add ---

  Future<String> getNfcStatus() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return 'unavailable';
    }
    try {
      return await _channel.invokeMethod<String>('getNfcStatus') ??
          'unavailable';
    } on PlatformException {
      return 'unavailable';
    } on MissingPluginException {
      return 'unavailable';
    }
  }

  Future<bool> openNfcSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('openNfcSettings') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> startNfcScan() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('startNfcScan') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopNfcScan() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>('stopNfcScan');
    } catch (_) {}
  }

  // --- Offline UPI Quick-Pay ---

  Future<List<UpiAppInfo>> getInstalledUpiApps() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const [];
    }
    try {
      final raw = await _channel.invokeListMethod<dynamic>(
        'getInstalledUpiApps',
      );
      if (raw == null) return const [];
      return raw
          .whereType<Map>()
          .map(
            (m) => UpiAppInfo(
              packageName: (m['packageName'] as String?) ?? '',
              appName: (m['appName'] as String?) ?? 'UPI App',
            ),
          )
          .where((a) => a.packageName.isNotEmpty)
          .toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<bool> launchUpiIntent({
    required String uri,
    String? packageName,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('launchUpiIntent', {
            'uri': uri,
            'packageName': packageName,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> launchUpiAppOnly({String? packageName}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('launchUpiAppOnly', {
            'packageName': packageName,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  // --- Optional On-Device SMS Sync ---

  Future<bool> hasSmsPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('hasSmsPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> requestSmsPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('requestSmsPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> live([bool? value]) async =>
      await _channel.invokeMethod<bool>(
        value == null ? 'isLive' : 'live',
        value,
      ) ??
      false;
  static Future<bool> requestLive() async =>
      await _channel.invokeMethod<bool>('requestLive') ?? false;
  static Future<void> complete(bool ok) =>
      _channel.invokeMethod('complete', ok);
  static Future<void> notifications() => _channel.invokeMethod('notifications');
  Future<List<RawSmsEnvelope>> readInboxSmsSince({
    required int lastDateMs,
    required int lastId,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const [];
    }
    final raw = await _channel.invokeListMethod<dynamic>('readInboxSmsSince', {
      'lastDateMs': lastDateMs,
      'lastId': lastId,
    });
    if (raw == null) throw StateError('Unavailable');
    return raw
        .whereType<Map>()
        .map(
          (m) => RawSmsEnvelope(
            id: (m['id'] as num?)?.toInt() ?? 0,
            sender: (m['sender'] as String?) ?? '',
            body: (m['body'] as String?) ?? '',
            dateMs: (m['dateMs'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();
  }

  /// Reads the latest [limit] inbox SMS strictly in RAM for the Settings
  /// SMS Parser Debugger. Raw bodies are never persisted to disk or DB.
  Future<List<RawSmsEnvelope>> readRecentInboxSms({int limit = 40}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const [];
    }
    try {
      final raw = await _channel.invokeListMethod<dynamic>(
        'readRecentInboxSms',
        {'limit': limit.clamp(1, 100)},
      );
      if (raw == null) return const [];
      return raw
          .whereType<Map>()
          .map(
            (m) => RawSmsEnvelope(
              id: (m['id'] as num?)?.toInt() ?? 0,
              sender: (m['sender'] as String?) ?? '',
              body: (m['body'] as String?) ?? '',
              dateMs: (m['dateMs'] as num?)?.toInt() ?? 0,
            ),
          )
          .toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }
}
