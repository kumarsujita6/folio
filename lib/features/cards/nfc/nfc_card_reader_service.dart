import '../../../core/services/platform_channel_service.dart';
import 'emv_apdu_parser.dart';

enum NfcAvailability {
  unavailable,
  disabled,
  ready,
}

/// Offline EMV contactless card reader service wrapping [PlatformChannelService].
/// Returns strictly `{last4, network, suggestedBankName, suggestedSkinId}`.
class NfcCardReaderService {
  NfcCardReaderService({required this._platform});

  final PlatformChannelService _platform;

  Future<NfcAvailability> checkAvailability() async {
    final status = await _platform.getNfcStatus();
    return switch (status) {
      'ready' => NfcAvailability.ready,
      'disabled' => NfcAvailability.disabled,
      _ => NfcAvailability.unavailable,
    };
  }

  Future<bool> openSettings() => _platform.openNfcSettings();

  Future<bool> startScan({
    required void Function(NfcCardResult result) onCardRead,
    required void Function(String message) onError,
  }) {
    _platform.setNfcHandlers(
      onCardRead: (raw) {
        final safe = EmvApduParser.fromRawRead(
          last4: raw.last4,
          network: raw.network,
          temporaryBin: raw.bin,
        );
        onCardRead(safe);
      },
      onError: onError,
    );
    return _platform.startNfcScan();
  }

  Future<void> stopScan() async {
    _platform.setNfcHandlers(onCardRead: null, onError: null);
    await _platform.stopNfcScan();
  }
}
