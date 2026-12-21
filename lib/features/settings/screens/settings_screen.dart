import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backup_crypto_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/folio_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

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

            // Privacy Guarantee Card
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
                        'Zero Cloud \u00B7 100% Offline Vault',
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
                    'No INTERNET permission \u00B7 No ads \u00B7 No analytics \u00B7 AES-256 SQLCipher database keyed by Android Keystore \u00B7 Last 4 digits only.',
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
                    'Populate sample cards, loans, banks & payment history',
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

            Center(
              child: Text(
                'Folio v0.2.1 \u00B7 MIT Open Source',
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
          'This permanently deletes all credit cards, loans, bank accounts, payment history, and local reminders on this device.',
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
    HapticFeedback.mediumImpact();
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
