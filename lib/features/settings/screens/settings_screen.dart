import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/backup_crypto_service.dart';
import '../../../core/services/platform_channel_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/folio_providers.dart';
import '../../sms/screens/sms_debugger_screen.dart';
import '../../sms/widgets/sms_review_sheet.dart';
import '../../statements/statement_import_coordinator.dart';
import '../../updates/app_update_models.dart';
import '../../updates/widgets/app_update_sheet.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;
  bool _checkingUpdates = false;
  String _currentVersionLabel = 'v0.5.3';
  String? _deviceAbi;
  String? _upToDateMessage;
  String? _updateError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadInstalledVersion);
  }

  Future<void> _loadInstalledVersion() async {
    final service = ref.read(appUpdateServiceProvider);
    await service.cleanupStaleCache();
    final version = await service.getInstalledVersion();
    final abis = await service.getSupportedAbis();
    if (mounted) {
      setState(() {
        _currentVersionLabel = version.displayTag;
        _deviceAbi = abis.isNotEmpty ? abis.first : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final isDark = settings.themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            FolioSpacing.lg,
            FolioSpacing.sm,
            FolioSpacing.lg,
            FolioSpacing.xxl,
          ),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: context.folioTextPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: FolioTypography.trackingPx(24, -0.025),
              ),
            ),
            const SizedBox(height: FolioSpacing.md),

            // Honest Local-First Privacy Guarantee Card
            Container(
              padding: const EdgeInsets.all(FolioSpacing.md),
              decoration: BoxDecoration(
                color: context.folioSuccess.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(FolioRadius.lg),
                border: Border.all(
                  color: context.folioSuccess.withValues(alpha: 0.25),
                  width: FolioBorders.hairline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.shieldCheck,
                        color: context.folioSuccess,
                        size: 19,
                      ),
                      const SizedBox(width: FolioSpacing.xs),
                      Expanded(
                        child: Text(
                          'Local-First \u00B7 Encrypted Vault',
                          style: TextStyle(
                            color: context.folioSuccess,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FolioSpacing.xs),
                  Text(
                    'No ads \u00B7 No analytics \u00B7 No cloud AI \u00B7 No background traffic \u00B7 AES-256 SQLCipher + Android Keystore \u00B7 Last 4 digits only. Network access is strictly gated behind manual GitHub Releases update checks and opt-in IMAP TLS Sync (port 993).',
                    style: TextStyle(
                      color: context.folioSuccess,
                      fontSize: 12,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('APPEARANCE'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: Icon(
                    isDark ? LucideIcons.moon : LucideIcons.sun,
                    size: 19,
                  ),
                  title: const Text('Pitch-Black AMOLED Dark Mode'),
                  subtitle: Text(
                    isDark
                        ? 'Pure #000000 dark vault active'
                        : 'Crisp minimalist light mode active',
                  ),
                  value: isDark,
                  onChanged: (dark) {
                    HapticFeedback.lightImpact();
                    ref
                        .read(appSettingsProvider.notifier)
                        .setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('SECURITY'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(LucideIcons.fingerprintPattern, size: 19),
                  title: const Text('Biometric Lock'),
                  subtitle: const Text(
                    'Lock on launch & auto-lock after 30s in background',
                  ),
                  value: settings.biometricEnabled,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    ref
                        .read(appSettingsProvider.notifier)
                        .setBiometricEnabled(v);
                  },
                ),
                const _InsetDivider(),
                SwitchListTile.adaptive(
                  secondary: const Icon(LucideIcons.smartphone, size: 19),
                  title: const Text('Allow Screenshots'),
                  subtitle: Text(
                    settings.allowScreenshots
                        ? 'FLAG_SECURE disabled \u2014 balances visible in Recents'
                        : 'FLAG_SECURE active \u2014 screenshots & Recents hidden',
                  ),
                  value: settings.allowScreenshots,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    ref
                        .read(appSettingsProvider.notifier)
                        .setAllowScreenshots(v);
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('ON-DEVICE SMS AUTO-SYNC (OPTIONAL)'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(LucideIcons.messageSquare, size: 19),
                  title: const Text('Enable On-Device SMS Sync'),
                  subtitle: const Text(
                    'Parses bank debit/credit, bill, spend & balance alerts locally. Zero raw SMS stored.',
                  ),
                  value: settings.smsSyncEnabled,
                  onChanged: (enable) => _toggleSmsSync(context, enable),
                ),
                if (settings.smsSyncEnabled) ...[
                  const _InsetDivider(),
                  SwitchListTile.adaptive(
                    secondary: const Icon(LucideIcons.scanLine, size: 19),
                    title: const Text('Auto-Scan on App Open'),
                    subtitle: const Text(
                      'Incremental scan on launch/resume \u2014 zero background service drain',
                    ),
                    value: settings.smsAutoScanOnOpen,
                    onChanged: (v) {
                      HapticFeedback.lightImpact();
                      ref
                          .read(appSettingsProvider.notifier)
                          .setSmsAutoScanOnOpen(v);
                    },
                  ),
                  const _InsetDivider(),
                  SwitchListTile.adaptive(
                    secondary: const Icon(LucideIcons.zap, size: 19),
                    title: const Text('Auto-Apply Bank & Card Updates'),
                    subtitle: Text(
                      settings.smsAutoApplyUpdates
                          ? 'High-confidence deltas, snapshots & spends apply automatically'
                          : 'OFF (Review Banner) \u2014 confirm updates manually before applying',
                    ),
                    value: settings.smsAutoApplyUpdates,
                    onChanged: (v) {
                      HapticFeedback.lightImpact();
                      ref
                          .read(appSettingsProvider.notifier)
                          .setSmsAutoApplyUpdates(v);
                    },
                  ),
                  const _InsetDivider(),
                  ListTile(
                    leading: const Icon(LucideIcons.refreshCw, size: 19),
                    title: const Text('Scan Inbox Now'),
                    subtitle: const Text(
                      'Checks new messages since last checkpoint',
                    ),
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: context.folioTextMuted,
                    ),
                    onTap: () => _scanSmsNow(context),
                  ),
                ],
                const _InsetDivider(),
                ListTile(
                  leading: const Icon(LucideIcons.bug, size: 19),
                  title: const Text('Diagnose Recent Bank SMS (RAM Only)'),
                  subtitle: const Text(
                    'Inspect latest ~40 messages locally with redacted debug log export',
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: context.folioTextMuted,
                  ),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SmsDebuggerScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('EMAIL STATEMENT SYNC (IMAP, OPTIONAL)'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(LucideIcons.mailCheck, size: 19),
                  title: const Text('Enable IMAP Email Sync'),
                  subtitle: const Text(
                    'OFF by default. Direct TLS port 993 to your mail server \u2014 no third-party servers.',
                  ),
                  value: settings.imapEnabled,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    ref.read(appSettingsProvider.notifier).setImapEnabled(v);
                  },
                ),
                const _InsetDivider(),
                ListTile(
                  leading: const Icon(LucideIcons.mailOpen, size: 19),
                  title: Text(
                    settings.hasImapCredentials
                        ? 'IMAP Account (${settings.imapEmailMasked ?? 'Saved'})'
                        : 'Configure Email & App Password',
                  ),
                  subtitle: const Text(
                    'Use a 16-char Google App Password (stored in Android Keystore)',
                  ),
                  trailing: settings.hasImapCredentials
                      ? IconButton(
                          tooltip: 'Delete IMAP credentials',
                          icon: Icon(
                            LucideIcons.trash2,
                            size: 19,
                            color: context.folioError,
                          ),
                          onPressed: () async {
                            HapticFeedback.heavyImpact();
                            await ref
                                .read(appSettingsProvider.notifier)
                                .deleteImapCredentials();
                            if (context.mounted) {
                              FolioToast.info(
                                context,
                                'IMAP credentials removed from Keystore.',
                              );
                            }
                          },
                        )
                      : Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: context.folioTextMuted,
                        ),
                  onTap: () => _editImapCredentials(context, settings.imapHost),
                ),
                if (settings.imapEnabled && settings.hasImapCredentials) ...[
                  const _InsetDivider(),
                  ListTile(
                    enabled: !_busy,
                    leading: const Icon(LucideIcons.refreshCw, size: 19),
                    title: const Text('Sync Emails & Statements Now'),
                    subtitle: Text(
                      settings.imapLastSyncAt != null
                          ? 'Last sync: ${DueDateUtils.formatFull(settings.imapLastSyncAt!)}'
                          : 'Checks recent bank alerts & PDF attachments in RAM',
                    ),
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: context.folioTextMuted,
                    ),
                    onTap: () => _syncImapNow(context),
                  ),
                ],
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('REMINDERS'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(LucideIcons.bellRing, size: 19),
                  title: const Text('Local Due-Date Reminders'),
                  subtitle: const Text(
                    '5 days before, 2 days before & 9:00 AM on due date',
                  ),
                  value: settings.remindersEnabled,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    ref
                        .read(appSettingsProvider.notifier)
                        .setRemindersEnabled(v);
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('ENCRYPTED BACKUP (SAF)'),
            _SettingsCard(
              children: [
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(LucideIcons.upload, size: 19),
                  title: const Text('Export Encrypted Backup'),
                  subtitle: const Text(
                    'AES-256-GCM encrypted JSON via Android file saver',
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: context.folioTextMuted,
                  ),
                  onTap: () => _exportBackup(context),
                ),
                const _InsetDivider(),
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(LucideIcons.download, size: 19),
                  title: const Text('Restore Encrypted Backup'),
                  subtitle: const Text(
                    'Decrypt & replace vault data with your passphrase',
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: context.folioTextMuted,
                  ),
                  onTap: () => _restoreBackup(context),
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('DATA & TESTING'),
            _SettingsCard(
              children: [
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(LucideIcons.sparkles, size: 19),
                  title: const Text('Load Sample Data'),
                  subtitle: const Text(
                    'Populate sample cards (incl. Diners Club), loans & banks',
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: context.folioTextMuted,
                  ),
                  onTap: () => _loadSampleData(context),
                ),
                const _InsetDivider(),
                ListTile(
                  enabled: !_busy,
                  leading: Icon(
                    LucideIcons.trash2,
                    size: 19,
                    color: context.folioError,
                  ),
                  title: Text(
                    'Clear All Data',
                    style: TextStyle(
                      color: context.folioError,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Wipes all cards, loans, accounts & scheduled alerts',
                  ),
                  onTap: () => _clearAllData(context),
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('APP UPDATES'),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(LucideIcons.arrowDownToLine, size: 19),
                  title: const Text('Check for Updates'),
                  subtitle: Text(
                    _deviceAbi != null
                        ? 'Current version: Folio $_currentVersionLabel \u00B7 $_deviceAbi \u00B7 GitHub Releases'
                        : 'Current version: Folio $_currentVersionLabel \u00B7 GitHub Releases',
                    style: Theme.of(context).textTheme.bodySmall?.tabular,
                  ),
                  trailing: _checkingUpdates
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: context.folioTextMuted,
                        ),
                  onTap:
                      _checkingUpdates ? null : () => _checkForUpdates(context),
                ),
                if (_upToDateMessage != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      FolioSpacing.md,
                      0,
                      FolioSpacing.md,
                      FolioSpacing.sm,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: FolioSpacing.sm,
                        vertical: FolioSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.folioSuccess.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(FolioRadius.sm),
                        border: Border.all(
                          color: context.folioSuccess.withValues(alpha: 0.30),
                          width: FolioBorders.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 16,
                            color: context.folioSuccess,
                          ),
                          const SizedBox(width: FolioSpacing.xs),
                          Expanded(
                            child: Text(
                              _upToDateMessage!,
                              style: TextStyle(
                                color: context.folioSuccess,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ).tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_updateError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      FolioSpacing.md,
                      0,
                      FolioSpacing.md,
                      FolioSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.wifiOff,
                          size: 16,
                          color: context.folioWarning,
                        ),
                        const SizedBox(width: FolioSpacing.xs),
                        Expanded(
                          child: Text(
                            _updateError!,
                            style: TextStyle(
                              color: context.folioWarning,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            Center(
              child: Text(
                'Folio $_currentVersionLabel \u00B7 MIT Open Source',
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ).tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleSmsSync(BuildContext context, bool enable) async {
    if (!enable) {
      HapticFeedback.lightImpact();
      await ref.read(appSettingsProvider.notifier).setSmsSyncEnabled(false);
      return;
    }

    final agreed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('On-Device SMS Sync'),
        content: const Text(
          'Folio reads bank bill, EMI, payment, and balance alerts strictly on this phone.\n\n'
          '\u2022 Raw SMS text never leaves your device.\n'
          '\u2022 Raw SMS bodies are never stored in the database.\n'
          '\u2022 Every update requires your review before applying.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Allow & Enable'),
          ),
        ],
      ),
    );
    if (agreed != true) return;

    final granted =
        await ref.read(platformChannelProvider).requestSmsPermission();
    if (!granted) {
      if (mounted) {
        FolioToast.warning(
          this.context,
          'SMS permission denied. Sync remains disabled.',
        );
      }
      return;
    }
    await ref.read(appSettingsProvider.notifier).setSmsSyncEnabled(true);
    HapticFeedback.mediumImpact();
    if (context.mounted) await _scanSmsNow(context);
  }

  Future<void> _editImapCredentials(
    BuildContext context,
    String currentHost,
  ) async {
    final hostCtrl = TextEditingController(text: currentHost);
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('IMAP Email Sync Setup'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'For Gmail: enable 2-Step Verification -> create a 16-character App Password. '
                'No OAuth or third-party servers. Stored strictly inside Android Keystore.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: FolioSpacing.sm),
              TextField(
                controller: hostCtrl,
                decoration: const InputDecoration(
                  labelText: 'IMAP Host (TLS port 993)',
                  hintText: SettingsService.defaultImapHost,
                ),
              ),
              const SizedBox(height: FolioSpacing.sm),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@gmail.com',
                ),
              ),
              const SizedBox(height: FolioSpacing.sm),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '16-Char App Password',
                  hintText: 'xxxx xxxx xxxx xxxx',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save to Keystore'),
          ),
        ],
      ),
    );

    if (saved == true &&
        emailCtrl.text.trim().isNotEmpty &&
        passCtrl.text.trim().isNotEmpty) {
      await ref.read(appSettingsProvider.notifier).setImapHost(hostCtrl.text);
      await ref.read(appSettingsProvider.notifier).setImapCredentials(
            email: emailCtrl.text.trim(),
            appPassword: passCtrl.text.trim(),
          );
      if (mounted) {
        FolioToast.success(
          this.context,
          'IMAP credentials saved inside Android Keystore.',
        );
      }
    }
    hostCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _syncImapNow(BuildContext context) async {
    final settingsService = ref.read(settingsServiceProvider);
    final settings = ref.read(appSettingsProvider);
    final email = await settingsService.readImapEmail();
    final pass = await settingsService.readImapAppPassword();
    if (email == null || pass == null) {
      if (mounted) {
        FolioToast.warning(
          this.context,
          'Configure IMAP email and App Password first.',
        );
      }
      return;
    }

    setState(() => _busy = true);
    try {
      final lastUid = await settingsService.readImapLastUid();
      final batch = await ref.read(imapSyncServiceProvider).syncInbox(
            imapEnabled: settings.imapEnabled,
            host: settings.imapHost,
            email: email,
            appPassword: pass,
            lastUid: lastUid,
          );

      if (batch.maxUid > lastUid) {
        await settingsService.writeImapLastUid(batch.maxUid);
      }
      await ref
          .read(appSettingsProvider.notifier)
          .recordImapSync(DateTime.now());

      if (batch.alertUpdates.isNotEmpty) {
        ref
            .read(pendingSmsUpdatesProvider.notifier)
            .queueExternalUpdates(batch.alertUpdates);
      }

      if (!context.mounted) {
        for (final pdf in batch.pdfAttachments) {
          pdf.clear();
        }
        return;
      }

      if (batch.pdfAttachments.isNotEmpty) {
        for (final pdf in batch.pdfAttachments) {
          if (!context.mounted) {
            pdf.clear();
            continue;
          }
          await StatementImportCoordinator.processPayload(
            context,
            ref,
            payload: IncomingPdfPayload(
              fileName: pdf.fileName,
              bytes: pdf.bytes,
            ),
          );
        }
      }

      if (batch.alertUpdates.isNotEmpty && context.mounted) {
        await SmsReviewSheet.show(
          context,
          updates: ref.read(pendingSmsUpdatesProvider).updates,
        );
      } else if (batch.pdfAttachments.isEmpty && context.mounted) {
        FolioToast.info(
          context,
          'Scanned ${batch.scannedCount} email${batch.scannedCount == 1 ? '' : 's'}. No new bank alerts or statements found.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        FolioToast.error(context, 'IMAP sync failed: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkForUpdates(BuildContext context) async {
    HapticFeedback.lightImpact();
    setState(() {
      _checkingUpdates = true;
      _upToDateMessage = null;
      _updateError = null;
    });
    try {
      final result =
          await ref.read(appUpdateServiceProvider).checkForUpdates();
      if (!mounted) return;
      setState(() {
        _currentVersionLabel = result.installedVersion.displayTag;
        if (result.status == CheckUpdateStatus.upToDate) {
          _upToDateMessage =
              'You are on the latest version (${result.installedVersion.displayTag})';
        }
      });
      if (result.status == CheckUpdateStatus.updateAvailable &&
          result.update != null &&
          context.mounted) {
        await AppUpdateSheet.show(
          context,
          installedVersion: result.installedVersion,
          update: result.update!,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _updateError = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _checkingUpdates = false);
    }
  }

  Future<void> _scanSmsNow(BuildContext context) async {
    HapticFeedback.lightImpact();
    final result = await ref
        .read(pendingSmsUpdatesProvider.notifier)
        .scanInboxWithResult(forceManual: true);
    if (!context.mounted) return;
    if (result.autoAppliedMessage != null) {
      FolioToast.info(context, result.autoAppliedMessage!);
    } else if (result.pendingCount == 0) {
      FolioToast.info(context, 'No new bank bill or balance SMS alerts found.');
    } else {
      final updates = ref.read(pendingSmsUpdatesProvider).updates;
      await SmsReviewSheet.show(context, updates: updates);
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    final passphrase = await _promptPassphrase(
      context,
      title: 'Encrypt Backup',
      subtitle:
          'Choose a passphrase to encrypt your offline backup with AES-256-GCM. Folio cannot recover lost passphrases.',
      confirmMode: true,
    );
    if (passphrase == null || !context.mounted) return;

    setState(() => _busy = true);
    try {
      final snapshot =
          await ref.read(folioRepositoryProvider).exportSnapshot();
      final encrypted =
          await ref.read(backupCryptoServiceProvider).encryptPayload(
                payload: snapshot,
                passphrase: passphrase,
              );
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 10)
          .replaceAll('-', '');
      final saved = await ref.read(platformChannelProvider).saveBackupFile(
            suggestedName: 'folio_backup_$stamp.folio',
            content: encrypted,
          );
      if (!context.mounted) return;
      if (saved) {
        FolioToast.success(context, 'Encrypted backup saved offline.');
      } else {
        FolioToast.info(context, 'Backup export cancelled.');
      }
    } on UnsupportedError catch (e) {
      if (context.mounted) {
        FolioToast.warning(context, e.message ?? 'Unsupported platform.');
      }
    } catch (e) {
      if (context.mounted) {
        FolioToast.error(context, 'Export failed: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    setState(() => _busy = true);
    String? rawFile;
    try {
      rawFile = await ref.read(platformChannelProvider).openBackupFile();
    } on UnsupportedError catch (e) {
      if (mounted) setState(() => _busy = false);
      if (context.mounted) {
        FolioToast.warning(context, e.message ?? 'Unsupported platform.');
      }
      return;
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      if (context.mounted) {
        FolioToast.error(context, 'Could not open file: $e');
      }
      return;
    }

    if (rawFile == null || !context.mounted) {
      if (mounted) setState(() => _busy = false);
      return;
    }

    final passphrase = await _promptPassphrase(
      context,
      title: 'Decrypt & Restore',
      subtitle:
          'Enter the passphrase used when creating this backup. Existing vault data will be replaced.',
      confirmMode: false,
    );
    if (passphrase == null || !context.mounted) {
      if (mounted) setState(() => _busy = false);
      return;
    }

    try {
      final payload =
          await ref.read(backupCryptoServiceProvider).decryptPayload(
                encryptedEnvelope: rawFile,
                passphrase: passphrase,
              );
      await ref.read(folioRepositoryProvider).importSnapshot(
            payload,
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
      if (context.mounted) {
        FolioToast.success(context, 'Vault restored & reminders re-synced.');
      }
    } on BackupCryptoException catch (e) {
      if (context.mounted) FolioToast.error(context, e.message);
    } catch (e) {
      if (context.mounted) FolioToast.error(context, 'Restore failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadSampleData(BuildContext context) async {
    setState(() => _busy = true);
    try {
      await ref.read(folioRepositoryProvider).loadSampleData(
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
      if (context.mounted) {
        FolioToast.success(context, 'Sample cards, loans & accounts loaded.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearAllData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Vault Data?'),
        content: const Text(
          'This permanently deletes all credit cards, loans, bank accounts, statements, and local reminders on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FolioColors.roseLight,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    HapticFeedback.heavyImpact();
    setState(() => _busy = true);
    try {
      await ref.read(folioRepositoryProvider).clearAllData();
      ref.read(selectedCardIdProvider.notifier).select(null);
      if (context.mounted) {
        FolioToast.warning(context, 'All vault data cleared.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _promptPassphrase(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool confirmMode,
  }) async {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: FolioSpacing.md),
              TextFormField(
                controller: passCtrl,
                obscureText: true,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Passphrase'),
                validator: FolioValidators.passphrase,
              ),
              if (confirmMode) ...[
                const SizedBox(height: FolioSpacing.sm),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm Passphrase',
                  ),
                  validator: (v) =>
                      v != passCtrl.text ? 'Passphrases do not match' : null,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, passCtrl.text);
              }
            },
            child: Text(confirmMode ? 'Encrypt' : 'Decrypt'),
          ),
        ],
      ),
    );

    passCtrl.dispose();
    confirmCtrl.dispose();
    return result;
  }
}

class _InsetDivider extends StatelessWidget {
  const _InsetDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 56,
      endIndent: FolioSpacing.md,
      color: context.folioBorder,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: FolioSpacing.xxs,
        bottom: FolioSpacing.xs,
      ),
      child: Text(title, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.lg),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Column(children: children),
    );
  }
}
