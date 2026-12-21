import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/backup_crypto_service.dart';
import '../../../core/services/platform_channel_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/folio_providers.dart';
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
  String _currentVersionLabel = 'v0.4.2';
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
    if (mounted) {
      setState(() => _currentVersionLabel = version.displayTag);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final isDark = settings.themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: context.folioTextPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 16),

            // Honest Local-First Privacy Guarantee Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FolioColors.emerald.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: FolioColors.emerald.withValues(alpha: 0.28),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: FolioColors.emerald,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Local-First \u00B7 Encrypted Vault',
                        style: TextStyle(
                          color: FolioColors.emerald,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'No ads \u00B7 No analytics \u00B7 No background traffic \u00B7 AES-256 SQLCipher + Android Keystore \u00B7 Last 4 digits only. Network access is strictly gated behind opt-in BYOK Gemini AI (generativelanguage.googleapis.com), opt-in IMAP TLS Sync (port 993), and manual GitHub Releases update checks.',
                    style: TextStyle(
                      color: FolioColors.emerald,
                      fontSize: 12,
                      height: 1.38,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            const _SectionHeader('APPEARANCE'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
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
            const SizedBox(height: 18),

            const _SectionHeader('SECURITY'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.fingerprint_rounded),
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
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.screenshot_outlined),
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
            const SizedBox(height: 18),

            const _SectionHeader('AI ASSISTANT (BYOK GEMINI)'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Enable AI Assistant (Opt-In)'),
                  subtitle: const Text(
                    'OFF by default. Sends only anonymized JSON to Google Gemini.',
                  ),
                  value: settings.aiEnabled,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    ref.read(appSettingsProvider.notifier).setAiEnabled(v);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.key_rounded),
                  title: Text(
                    settings.hasGeminiApiKey
                        ? 'Gemini API Key (Saved in Keystore)'
                        : 'Add Gemini API Key',
                  ),
                  subtitle: Text(
                    settings.hasGeminiApiKey
                        ? '\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022 (Google AI Studio BYOK)'
                        : 'Get a free key at aistudio.google.com',
                  ),
                  trailing: settings.hasGeminiApiKey
                      ? IconButton(
                          tooltip: 'Delete Key',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: FolioColors.crimson,
                          ),
                          onPressed: () async {
                            HapticFeedback.heavyImpact();
                            await ref
                                .read(appSettingsProvider.notifier)
                                .deleteGeminiApiKey();
                            if (context.mounted) {
                              _showSnack('Gemini API key deleted from Keystore.');
                            }
                          },
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editGeminiApiKey(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Gemini Model'),
                  subtitle: Text(settings.geminiModel),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editGeminiModel(context, settings.geminiModel),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.forum_outlined),
                  title: const Text('Persist AI Chat in Vault'),
                  subtitle: Text(
                    settings.persistAiChat
                        ? 'Stored inside encrypted SQLCipher database'
                        : 'Ephemeral \u2014 cleared when you leave',
                  ),
                  value: settings.persistAiChat,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    ref
                        .read(appSettingsProvider.notifier)
                        .setPersistAiChat(v);
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),

            const _SectionHeader('ON-DEVICE SMS AUTO-SYNC (OPTIONAL)'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.sms_outlined),
                  title: const Text('Enable On-Device SMS Sync'),
                  subtitle: const Text(
                    'Parses bank bill/spend/EMI/balance alerts locally. Zero raw SMS stored.',
                  ),
                  value: settings.smsSyncEnabled,
                  onChanged: (enable) => _toggleSmsSync(context, enable),
                ),
                if (settings.smsSyncEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.refresh_rounded),
                    title: const Text('Scan Inbox Now'),
                    subtitle: const Text(
                      'Checks new messages since last checkpoint',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _scanSmsNow(context),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),

            const _SectionHeader('EMAIL STATEMENT SYNC (IMAP, OPTIONAL)'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.mark_email_read_outlined),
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
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.mail_lock_outlined),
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
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: FolioColors.crimson,
                          ),
                          onPressed: () async {
                            HapticFeedback.heavyImpact();
                            await ref
                                .read(appSettingsProvider.notifier)
                                .deleteImapCredentials();
                            if (context.mounted) {
                              _showSnack('IMAP credentials removed from Keystore.');
                            }
                          },
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editImapCredentials(context, settings.imapHost),
                ),
                if (settings.imapEnabled && settings.hasImapCredentials) ...[
                  const Divider(height: 1),
                  ListTile(
                    enabled: !_busy,
                    leading: const Icon(Icons.sync_rounded),
                    title: const Text('Sync Emails & Statements Now'),
                    subtitle: Text(
                      settings.imapLastSyncAt != null
                          ? 'Last sync: ${DueDateUtils.formatFull(settings.imapLastSyncAt!)}'
                          : 'Checks recent bank alerts & PDF attachments in RAM',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _syncImapNow(context),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),

            const _SectionHeader('REMINDERS'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.notifications_active_outlined),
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
            const SizedBox(height: 18),

            const _SectionHeader('ENCRYPTED BACKUP (SAF)'),
            _SettingsCard(
              children: [
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(Icons.upload_file_rounded),
                  title: const Text('Export Encrypted Backup'),
                  subtitle: const Text(
                    'AES-256-GCM encrypted JSON via Android file saver',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _exportBackup(context),
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(Icons.download_rounded),
                  title: const Text('Restore Encrypted Backup'),
                  subtitle: const Text(
                    'Decrypt & replace vault data with your passphrase',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _restoreBackup(context),
                ),
              ],
            ),
            const SizedBox(height: 18),

            const _SectionHeader('DATA & TESTING'),
            _SettingsCard(
              children: [
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(Icons.auto_awesome_rounded),
                  title: const Text('Load Sample Data'),
                  subtitle: const Text(
                    'Populate sample cards (incl. Diners Club), loans & banks',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _loadSampleData(context),
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(
                    Icons.delete_forever_rounded,
                    color: FolioColors.crimson,
                  ),
                  title: const Text(
                    'Clear All Data',
                    style: TextStyle(
                      color: FolioColors.crimson,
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
            const SizedBox(height: 22),

            const _SectionHeader('APP UPDATES'),
            _SettingsCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.system_update_outlined),
                  title: const Text('Check for Updates'),
                  subtitle: Text(
                    'Current version: Folio $_currentVersionLabel \u00B7 GitHub Releases',
                  ),
                  trailing: _checkingUpdates
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _checkingUpdates ? null : () => _checkForUpdates(context),
                ),
                if (_upToDateMessage != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: FolioColors.emerald.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: FolioColors.emerald.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: FolioColors.emerald,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _upToDateMessage!,
                              style: const TextStyle(
                                color: FolioColors.emerald,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_updateError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 16,
                          color: FolioColors.amber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _updateError!,
                            style: const TextStyle(
                              color: FolioColors.amber,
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
            const SizedBox(height: 18),

            Center(
              child: Text(
                'Folio $_currentVersionLabel \u00B7 MIT Open Source',
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editGeminiApiKey(BuildContext context) async {
    final ctrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gemini API Key (BYOK)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stored exclusively inside Android Keystore. Generate a key at aistudio.google.com.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'API Key',
                hintText: 'AIza\u2026',
              ),
            ),
          ],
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
    if (saved == true && ctrl.text.trim().isNotEmpty) {
      await ref
          .read(appSettingsProvider.notifier)
          .setGeminiApiKey(ctrl.text.trim());
      HapticFeedback.mediumImpact();
      if (mounted) _showSnack('Gemini API key saved inside Android Keystore.');
    }
    ctrl.dispose();
  }

  Future<void> _editGeminiModel(BuildContext context, String current) async {
    final ctrl = TextEditingController(text: current);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gemini Model Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Model ID',
            hintText: SettingsService.defaultGeminiModel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await ref.read(appSettingsProvider.notifier).setGeminiModel(ctrl.text);
      HapticFeedback.selectionClick();
    }
    ctrl.dispose();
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
          '\u2022 Raw SMS is never sent to the AI Assistant.\n'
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
      if (mounted) _showSnack('SMS permission denied. Sync remains disabled.');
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
              const SizedBox(height: 12),
              TextField(
                controller: hostCtrl,
                decoration: const InputDecoration(
                  labelText: 'IMAP Host (TLS port 993)',
                  hintText: SettingsService.defaultImapHost,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@gmail.com',
                ),
              ),
              const SizedBox(height: 10),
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
      HapticFeedback.mediumImpact();
      if (mounted) _showSnack('IMAP credentials saved inside Android Keystore.');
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
      if (mounted) _showSnack('Configure IMAP email and App Password first.');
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
      await ref.read(appSettingsProvider.notifier).recordImapSync(DateTime.now());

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
        _showSnack(
          'Scanned ${batch.scannedCount} email${batch.scannedCount == 1 ? '' : 's'}. No new bank alerts or statements found.',
        );
      }
    } catch (e) {
      if (context.mounted) _showSnack('IMAP sync failed: $e');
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
    final found =
        await ref.read(pendingSmsUpdatesProvider.notifier).scanInbox();
    if (!context.mounted) return;
    if (found == 0) {
      _showSnack('No new bank bill or balance SMS alerts found.');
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
      _showSnack(
        saved
            ? 'Encrypted backup saved offline.'
            : 'Backup export cancelled.',
      );
    } on UnsupportedError catch (e) {
      if (context.mounted) _showSnack(e.message ?? 'Unsupported platform.');
    } catch (e) {
      if (context.mounted) _showSnack('Export failed: $e');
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
      if (context.mounted) _showSnack(e.message ?? 'Unsupported platform.');
      return;
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      if (context.mounted) _showSnack('Could not open file: $e');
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
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        _showSnack('Vault restored & reminders re-synced.');
      }
    } on BackupCryptoException catch (e) {
      if (context.mounted) _showSnack(e.message);
    } catch (e) {
      if (context.mounted) _showSnack('Restore failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadSampleData(BuildContext context) async {
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    try {
      await ref.read(folioRepositoryProvider).loadSampleData(
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
      if (context.mounted) _showSnack('Sample cards, loans & accounts loaded.');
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
          'This permanently deletes all credit cards, loans, bank accounts, statements, chat history, and local reminders on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FolioColors.crimson),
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
      if (context.mounted) _showSnack('All vault data cleared.');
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
              const SizedBox(height: 14),
              TextFormField(
                controller: passCtrl,
                obscureText: true,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Passphrase'),
                validator: FolioValidators.passphrase,
              ),
              if (confirmMode) ...[
                const SizedBox(height: 10),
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

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.2,
            ),
      ),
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
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(children: children),
    );
  }
}
