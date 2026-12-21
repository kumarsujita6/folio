import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../data/providers/folio_providers.dart';
import '../nfc/emv_apdu_parser.dart';
import '../nfc/nfc_card_reader_service.dart';

/// Pulsing concentric NFC radar bottom sheet for offline Tap-to-Add card setup.
/// Returns strictly `{last4, network, suggestedBankName, suggestedSkinId}`.
class NfcScanSheet extends ConsumerStatefulWidget {
  const NfcScanSheet({super.key});

  static Future<NfcCardResult?> show(BuildContext context) {
    return showModalBottomSheet<NfcCardResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const NfcScanSheet(),
    );
  }

  @override
  ConsumerState<NfcScanSheet> createState() => _NfcScanSheetState();
}

class _NfcScanSheetState extends ConsumerState<NfcScanSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  NfcAvailability _availability = NfcAvailability.unavailable;
  bool _checking = true;
  bool _succeeded = false;
  String? _statusMessage;
  NfcCardResult? _result;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    Future.microtask(_initNfc);
  }

  Future<void> _initNfc() async {
    final service = ref.read(nfcCardReaderServiceProvider);
    final avail = await service.checkAvailability();
    if (!mounted) return;
    setState(() {
      _availability = avail;
      _checking = false;
    });
    if (avail == NfcAvailability.ready) {
      await service.startScan(
        onCardRead: (result) {
          if (!mounted || _succeeded) return;
          HapticFeedback.mediumImpact();
          setState(() {
            _succeeded = true;
            _result = result;
            _statusMessage = null;
          });
          _pulseCtrl.stop();
          service.stopScan();
          Future.delayed(const Duration(milliseconds: 650), () {
            if (mounted) Navigator.pop(context, result);
          });
        },
        onError: (msg) {
          if (!mounted || _succeeded) return;
          HapticFeedback.heavyImpact();
          setState(() => _statusMessage = msg);
        },
      );
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    ref.read(nfcCardReaderServiceProvider).stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.folioBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 22),
            if (_checking)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            else if (_availability == NfcAvailability.unavailable) ...[
              Icon(
                Icons.nfc_rounded,
                size: 46,
                color: context.folioTextMuted,
              ),
              const SizedBox(height: 12),
              Text(
                'NFC unavailable on this device',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'You can add your card manually using only the last 4 digits.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ] else if (_availability == NfcAvailability.disabled) ...[
              const Icon(
                Icons.sensors_off_rounded,
                size: 46,
                color: FolioColors.amber,
              ),
              const SizedBox(height: 12),
              Text(
                'Turn on NFC to tap your card',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Folio reads only the last 4 digits and network offline. Full card numbers and expiry dates are immediately discarded in RAM.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        await ref
                            .read(nfcCardReaderServiceProvider)
                            .openSettings();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('NFC Settings'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: 148,
                height: 148,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!_succeeded && !MediaQuery.disableAnimationsOf(context))
                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (context, _) {
                          return CustomPaint(
                            size: const Size(148, 148),
                            painter: _NfcRadarPainter(
                              progress: _pulseCtrl.value,
                              color: context.folioAccent,
                            ),
                          );
                        },
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutBack,
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _succeeded
                            ? FolioColors.emerald
                            : context.folioElevated,
                        border: Border.all(
                          color: _succeeded
                              ? FolioColors.emerald
                              : context.folioAccent.withValues(alpha: 0.65),
                          width: 1.6,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _succeeded
                            ? const Icon(
                                Icons.check_rounded,
                                key: ValueKey('ok'),
                                size: 36,
                                color: Colors.white,
                              )
                            : Icon(
                                Icons.contactless_rounded,
                                key: const ValueKey('scan'),
                                size: 34,
                                color: context.folioAccent,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _succeeded
                    ? 'Card detected (${_result?.network} \u2022\u2022 ${_result?.last4})'
                    : 'Hold card behind your phone',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _statusMessage ??
                    'Reads only last 4 digits and network offline. Full card number & expiry are immediately discarded in RAM.',
                style: TextStyle(
                  color: _statusMessage != null
                      ? FolioColors.amber
                      : context.folioTextSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Note: contactless support varies by issuer (especially RuPay, Amex & Diners Club).',
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              if (!_succeeded)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NfcRadarPainter extends CustomPainter {
  const _NfcRadarPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 3; i++) {
      final phase = (progress + i / 3) % 1.0;
      final r = 34.0 + phase * 40.0;
      final alpha = (1.0 - phase) * 0.55;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NfcRadarPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
