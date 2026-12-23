import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../data/providers/folio_providers.dart';
import '../app_update_models.dart';
import '../app_update_service.dart';

/// Animated modal bottom sheet presenting an available GitHub Releases APK
/// update, install-unknown-apps permission step, streaming progress bar,
/// cancel action, and SHA-256 checksum verification status.
class AppUpdateSheet extends ConsumerStatefulWidget {
  const AppUpdateSheet({
    super.key,
    required this.installedVersion,
    required this.update,
  });

  final InstalledAppVersion installedVersion;
  final AppUpdateInfo update;

  static Future<void> show(
    BuildContext context, {
    required InstalledAppVersion installedVersion,
    required AppUpdateInfo update,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AppUpdateSheet(
        installedVersion: installedVersion,
        update: update,
      ),
    );
  }

  @override
  ConsumerState<AppUpdateSheet> createState() => _AppUpdateSheetState();
}

class _AppUpdateSheetState extends ConsumerState<AppUpdateSheet>
    with WidgetsBindingObserver {
  bool _canInstall = true;
  bool _downloading = false;
  int _bytesReceived = 0;
  int _bytesTotal = 0;
  String? _statusBadge;
  bool _verified = false;
  String? _error;
  UpdateCancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bytesTotal = widget.update.apkSizeBytes;
    _refreshInstallPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelToken?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshInstallPermission();
    }
  }

  Future<void> _refreshInstallPermission() async {
    final allowed =
        await ref.read(appUpdateServiceProvider).canRequestPackageInstalls();
    if (mounted) {
      setState(() => _canInstall = allowed);
    }
  }

  String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    return mb.toStringAsFixed(1);
  }

  Future<void> _startDownloadAndInstall() async {
    if (_downloading) return;
    final token = UpdateCancelToken();
    setState(() {
      _downloading = true;
      _error = null;
      _statusBadge = null;
      _verified = false;
      _bytesReceived = 0;
      _bytesTotal = widget.update.apkSizeBytes;
      _cancelToken = token;
    });

    final service = ref.read(appUpdateServiceProvider);
    try {
      final result = await service.downloadAndVerify(
        info: widget.update,
        cancelToken: token,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _bytesReceived = received;
            if (total > 0) _bytesTotal = total;
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _downloading = false;
        _verified = result.checksumVerified;
        _statusBadge = result.checksumNote;
      });

      HapticFeedback.mediumImpact();
      final launched = await service.installApk(result.filePath);
      if (!launched && mounted) {
        setState(() {
          _error =
              'Could not launch Android installer. Ensure "Install unknown apps" is allowed for Folio.';
        });
      }
    } on AppUpdateCancelledException {
      if (mounted) {
        setState(() {
          _downloading = false;
          _bytesReceived = 0;
          _statusBadge = 'Download cancelled';
          _verified = false;
        });
      }
    } on AppUpdateException catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = 'Something went wrong while downloading the update.';
        });
      }
    } finally {
      _cancelToken = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;
    final progress =
        _bytesTotal > 0 ? (_bytesReceived / _bytesTotal).clamp(0.0, 1.0) : 0.0;
    final pct = (progress * 100).round();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.folioBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Update Available',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: _downloading ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Version pill + APK size
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: FolioColors.emerald.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: FolioColors.emerald.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${widget.installedVersion.displayTag} \u2192 ${update.tagName}',
                    style: const TextStyle(
                      color: FolioColors.emerald,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (update.architecture != null || update.apkSizeBytes > 0)
                  Text(
                    [
                      if (update.architecture != null) update.architecture!,
                      if (update.apkSizeBytes > 0)
                        '${_formatMb(update.apkSizeBytes)} MB',
                    ].join(' \u00B7 '),
                    style: TextStyle(
                      color: context.folioTextSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.folioElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Text(
                    update.hasChecksum ? 'SHA-256 ready' : 'Signature checked',
                    style: TextStyle(
                      color: context.folioTextMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Text(
              'RELEASE NOTES',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 190),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: context.folioElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.folioBorder),
              ),
              child: SingleChildScrollView(
                child: Text(
                  update.releaseNotes,
                  style: TextStyle(
                    color: context.folioTextPrimary,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            if (_downloading) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: progress),
                  duration: FolioMotion.durationOf(context, FolioMotion.fast),
                  curve: FolioMotion.curveOf(context, FolioMotion.easeOut),
                  builder: (context, val, _) => LinearProgressIndicator(
                    value: _bytesTotal > 0 ? val : null,
                    minHeight: 7,
                    backgroundColor: context.folioElevated,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      FolioColors.emerald,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _bytesTotal > 0
                    ? '$pct% \u00B7 ${_formatMb(_bytesReceived)} / ${_formatMb(_bytesTotal)} MB'
                    : '${_formatMb(_bytesReceived)} MB downloaded\u2026',
                style: TextStyle(
                  color: context.folioTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (_statusBadge != null && !_downloading) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: (_verified ? FolioColors.emerald : FolioColors.amber)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (_verified ? FolioColors.emerald : FolioColors.amber)
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _verified
                          ? Icons.verified_rounded
                          : Icons.shield_outlined,
                      size: 16,
                      color:
                          _verified ? FolioColors.emerald : FolioColors.amber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _statusBadge!,
                        style: TextStyle(
                          color: _verified
                              ? FolioColors.emerald
                              : FolioColors.amber,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (_error != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: FolioColors.crimson.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FolioColors.crimson.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: FolioColors.crimson,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (!_canInstall && !_downloading) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    await ref
                        .read(appUpdateServiceProvider)
                        .openUnknownSourcesSettings();
                  },
                  icon: const Icon(Icons.admin_panel_settings_outlined, size: 19),
                  label: const Text('Allow Installs from Folio'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Grant permission once so Android can install the verified APK.',
                  style: TextStyle(
                    color: context.folioTextMuted,
                    fontSize: 11,
                  ),
                ),
              ),
            ] else if (_downloading) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _cancelToken?.cancel();
                  },
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Cancel Download'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _startDownloadAndInstall,
                  icon: const Icon(Icons.system_update_rounded, size: 19),
                  label: const Text(
                    'Download & Install',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
