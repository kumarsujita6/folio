import '../../v4/privacy_panel.dart';
import 'package:folio/core/motion/folio_transitions.dart';
import '../../shell/demo_vault.dart';
import '../../standard/activity.dart' show fields;
import '../../../core/ui/privacy_curtain.dart';
import '../../sms/screens/discover_screen.dart';
import '../../../core/services/platform_channel_service.dart';
import '../../../data/repositories/snapshot_validation.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/backup_crypto_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_bubble_switch.dart';
import '../../../core/ui/folio_floating_dock.dart';
import '../../../core/ui/folio_toast.dart';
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
  String _currentVersionLabel = 'Checking installed version';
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
      backgroundColor: context.folioScaffold,
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            FolioSpacing.lg,
            FolioSpacing.xs + 2,
            FolioSpacing.lg,
            FolioFloatingDock.scrollBottomPadding(context),
          ),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: [
            const _SectionHeader('Appearance'),
            _SettingsCard(
              children: [
                _SettingsSwitchRow(
                  icon: isDark ? LucideIcons.moon : LucideIcons.sun,
                  title: 'Dark Mode',
                  subtitle: isDark
                      ? (graphite4.value
                            ? 'Graphite dark canvas'
                            : 'Pure black OLED canvas')
                      : 'Porcelain light canvas',
                  value: isDark,
                  onChanged: (dark) {
                    ref
                        .read(appSettingsProvider.notifier)
                        .setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
                const _InsetDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: FolioSpacing.md,
                    vertical: FolioSpacing.xs,
                  ),
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (v) {
                      ref
                          .read(appSettingsProvider.notifier)
                          .setThemeMode(v.single);
                    },
                  ),
                ),
              ],
            ),
            for(final flag in [
              if(isDark)(graphite4,'graphite','Graphite surfaces (vs OLED black)'),
              (reduceMotion4,'motion','Reduce motion'),
            ]) ValueListenableBuilder<bool>(valueListenable:flag.$1,builder:(ctx,value,_)=>SwitchListTile(
              title:Text(flag.$3),value:value,onChanged:(v) async{
                try{
                  await ref.read(settingsServiceProvider).saveFlag4(flag.$2,v);
                  flag.$1.value=v;
                }catch(_){
                  if(ctx.mounted)FolioToast.error(ctx,'Could not save appearance.');
                }
              })),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('Security'),
            _SettingsCard(
              children: [
                _SettingsSwitchRow(
                  icon: LucideIcons.fingerprintPattern,
                  title: 'Biometric Lock',
                  subtitle: 'Unlock with fingerprint or face',
                  value: settings.biometricEnabled,
                  onChanged: (v) async {
                    try {
                      await ref
                          .read(appSettingsProvider.notifier)
                          .setBiometricEnabled(v);
                    } catch (_) {
                      if (context.mounted) {
                        FolioToast.error(
                          context,
                          'Authenticate with your device lock to change protection.',
                        );
                      }
                    }
                  },
                ),
                const _InsetDivider(),
                _SettingsSwitchRow(
                  icon: settings.allowScreenshots
                      ? LucideIcons.eye
                      : LucideIcons.eyeOff,
                  title: 'Allow Screenshots',
                  subtitle: settings.allowScreenshots
                      ? 'Show balances in screenshots'
                      : 'Blur balances in recent apps',
                  value: settings.allowScreenshots,
                  onChanged: (v) {
                    ref
                        .read(appSettingsProvider.notifier)
                        .setAllowScreenshots(v);
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('Privacy centre'),
            const PrivacyPanel(),
            _SettingsCard(
              children: [
                _SettingsActionRow(
                  icon: LucideIcons.inbox,
                  title: 'Review SMS access and history',
                  subtitle: 'Check consent, pause or resume. Only structured alerts stay on this device.',
                  onTap: () => Navigator.push(
                    context,
                    FolioSmoothRoute<void>(
                      builder: (_) => const DiscoverScreen(),
                    ),
                  ),
                ),
                _SettingsActionRow(
                  icon: LucideIcons.shield,
                  title: 'Hide details on screen',
                  subtitle: 'Manual GitHub checks and downloads expose normal connection details such as IP. Chosen file providers and payment apps control data you send.',
                  onTap: () => hiddenVault.value = true,
                ),
                if (settings.biometricEnabled)
                  ValueListenableBuilder<bool>(
                    valueListenable: immediateLock,
                    builder: (_, value, child) => _SettingsSwitchRow(
                      icon: LucideIcons.lock,
                      title: 'Lock immediately',
                      subtitle: 'Otherwise lock after 30 seconds away',
                      value: value,
                      onChanged: (v) async {
                        await ref
                            .read(settingsServiceProvider)
                            .saveImmediate(v);
                        immediateLock.value = v;
                      },
                    ),
                  ),
                for (final profile in ['family', 'business'])
                  _SettingsActionRow(
                    icon: LucideIcons.users,
                    title: 'Open $profile profile',
                    subtitle: 'Separate local vault. SMS and reminders stay with Personal.',
                    onTap: () async {
                      try {
                        await DemoVault.profileScreen(context, profile);
                      } catch (_) {
                        if (context.mounted) {
                          FolioToast.error(
                            context,
                            'Profile unavailable. Existing data preserved.',
                          );
                        }
                      }
                    },
                  ),
              ],
            ),
            const _SectionHeader('SMS Sync'),
            _SettingsCard(
              children: [
                _SettingsSwitchRow(
                  icon: LucideIcons.messageSquare,
                  title: 'Auto-Read Bank Alerts',
                  subtitle: 'Tracks balances & spends on-device',
                  value: settings.smsSyncEnabled,
                  onChanged: (enable) => _toggleSmsSync(context, enable),
                ),
                if (settings.smsSyncEnabled) ...[
                  const _InsetDivider(),
                  _SettingsSwitchRow(
                    icon: LucideIcons.scanLine,
                    title: 'Auto-Scan on Open',
                    subtitle: 'Checks new alerts when opening Folio',
                    value: settings.smsAutoScanOnOpen,
                    onChanged: (v) {
                      ref
                          .read(appSettingsProvider.notifier)
                          .setSmsAutoScanOnOpen(v);
                    },
                  ),
                  const _InsetDivider(),
                  _SettingsSwitchRow(
                    icon: LucideIcons.zap,
                    title: 'Auto-Apply Updates',
                    subtitle: 'Apply balance and spend alerts. Review bills and payments.',
                    value: settings.smsAutoApplyUpdates,
                    onChanged: (v) {
                      ref
                          .read(appSettingsProvider.notifier)
                          .setSmsAutoApplyUpdates(v);
                    },
                  ),
                  const _InsetDivider(),
                  _SettingsActionRow(
                    icon: LucideIcons.refreshCw,
                    title: 'Scan Inbox Now',
                    subtitle: 'Check recent bank alerts',
                    onTap: () => _scanSmsNow(context),
                  ),
                ],
                const _InsetDivider(),
                _SettingsActionRow(
                  icon: LucideIcons.bug,
                  title: 'SMS Diagnostics',
                  subtitle: 'Inspect recent parser matches',
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      FolioSmoothRoute<void>(
                        builder: (_) => const SmsDebuggerScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('Statement files'),
            _SettingsCard(
              children: [
                _SettingsActionRow(
                  icon: LucideIcons.fileUp,
                  title: 'Import local PDF',
                  subtitle: 'Choose a file or share a PDF from mail. Folio never signs into mail.',
                  onTap: () =>
                      StatementImportCoordinator.pickAndImport(context, ref),
                ),
                _SettingsActionRow(
                  icon: LucideIcons.trash2,
                  title: 'Forget old mail credentials',
                  subtitle: 'Remove saved mail settings and password. Imported statements stay in your vault.',
                  onTap: () async {
                    await ref
                        .read(appSettingsProvider.notifier)
                        .deleteImapCredentials();
                    if (context.mounted) {
                      FolioToast.success(context, 'Mail credentials removed');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),
            const _SectionHeader('Reminders'),
            _SettingsCard(
              children: [
                _SettingsSwitchRow(
                  icon: LucideIcons.bellRing,
                  title: 'Due-Date Alerts',
                  subtitle: settings.remindersEnabled
                      ? '${ref.watch(notificationServiceProvider).days.join(", ")} days before, 9 AM'
                      : 'Off or blocked by Android',
                  value: settings.remindersEnabled,
                  onChanged: (v) {
                    ref
                        .read(appSettingsProvider.notifier)
                        .setRemindersEnabled(v);
                  },
                ),
                _SettingsActionRow(
                  icon: LucideIcons.settings,
                  title: 'Open notification settings',
                  subtitle:
                      'Check permission and the Due Date Reminders channel',
                  onTap: PlatformChannelService.notifications,
                ),
                if (settings.remindersEnabled)
                  _SettingsActionRow(
                    icon: LucideIcons.calendar,
                    title: 'Reminder timing',
                    subtitle:
                        'Next scheduled \u00B7 ${ref.read(notificationServiceProvider).next?.toString().split(".").first ?? "no future alerts in this session"}',
                    onTap: () async {
                      final service = ref.read(notificationServiceProvider);
                      final input = await fields(context, 'Days before due', [
                        'First',
                        'Second',
                        'Third',
                      ], initial: service.days.map((d) => '$d').toList());
                      if (input == null || !context.mounted) return;
                      final offsets =
                          input
                              .map((s) => int.tryParse(s) ?? -1)
                              .toSet()
                              .toList()
                            ..sort((a, b) => b.compareTo(a));
                      if (offsets.length != 3 ||
                          offsets.first > 28 ||
                          offsets.last < 0) {
                        FolioToast.error(
                          context,
                          'Choose three different days from 0 through 28.',
                        );
                        return;
                      }
                      await ref.read(settingsServiceProvider).saveDays(offsets);
                      service.days = offsets;
                      if (!context.mounted) return;
                      await ref
                          .read(folioRepositoryProvider)
                          .syncReminders(enabled: true);
                      if (mounted) setState(() {});
                    },
                  ),
                if (settings.remindersEnabled)
                  _SettingsActionRow(
                    icon: LucideIcons.bell,
                    title: 'Test alert',
                    subtitle: 'Show a private reminder',
                    onTap: () =>
                        ref.read(notificationServiceProvider).testAlert(),
                  ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('Backup & Data'),
            _SettingsCard(
              children: [
                _SettingsActionRow(
                  enabled: !_busy,
                  icon: LucideIcons.upload,
                  title: 'Export Vault Backup',
                  subtitle: 'Save an encrypted backup file',
                  onTap: () => _exportBackup(context),
                ),
                const _InsetDivider(),
                _SettingsActionRow(
                  enabled: !_busy,
                  icon: LucideIcons.download,
                  title: 'Restore Vault Backup',
                  subtitle: 'Import from an encrypted backup',
                  onTap: () => _restoreBackup(context),
                ),
                const _InsetDivider(),
                _SettingsActionRow(
                  enabled: !_busy,
                  icon: LucideIcons.sparkles,
                  title: 'Load Demo Data',
                  subtitle: 'Explore a separate, temporary vault',
                  onTap: () => _loadSampleData(context),
                ),
                const _InsetDivider(),
                _SettingsActionRow(
                  enabled: !_busy,
                  icon: LucideIcons.trash2,
                  iconColor: context.folioError,
                  titleColor: context.folioError,
                  showChevron: false,
                  title: 'Erase All Data',
                  subtitle: 'Remove all saved accounts & bills',
                  onTap: () => _clearAllData(context),
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.lg),

            const _SectionHeader('Updates'),
            _SettingsCard(
              children: [
                _SettingsActionRow(
                  enabled: !_checkingUpdates,
                  icon: LucideIcons.arrowDownToLine,
                  title: 'Check for Updates',
                  subtitle: _deviceAbi != null
                      ? '$_currentVersionLabel \u00B7 $_deviceAbi'
                      : _currentVersionLabel,
                  trailing: _checkingUpdates
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: () => _checkForUpdates(context),
                ),
                ExpansionTile(
                  title: const Text('Manual update history'),
                  subtitle: const Text(
                    'GitHub sees connection metadata including your IP address when you check or download.',
                  ),
                  children: [
                    FutureBuilder<List<String>>(
                      future: ref.read(settingsServiceProvider).updateEvents(),
                      builder: (ctx, snapshot) {
                        if (snapshot.hasError) {
                          return const ListTile(
                            title: Text('History unavailable'),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const LinearProgressIndicator();
                        }
                        if (snapshot.data!.isEmpty) {
                          return const ListTile(
                            title: Text('No recent checks or downloads'),
                          );
                        }
                        return Column(
                          children: [
                            for (final line in snapshot.data!)
                              ListTile(
                                title: Text(
                                  line,
                                  style: Theme.of(ctx)
                                      .textTheme
                                      .bodySmall
                                      ?.tabular,
                                ),
                              ),
                            TextButton(
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(settingsServiceProvider)
                                      .clearUpdateEvents();
                                  if (mounted) setState(() {});
                                } catch (_) {
                                  if (ctx.mounted) {
                                    FolioToast.error(
                                      ctx,
                                      'Could not clear history',
                                    );
                                  }
                                }
                              },
                              child: const Text('Clear update history'),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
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
                          color: context.folioSuccess.withValues(alpha: 0.28),
                          width: FolioBorders.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 15,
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
                          size: 15,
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
                'Folio $_currentVersionLabel \u00B7 Offline First',
                style: TextStyle(
                  color: context.folioTextSecondary,
                  fontSize: 11.5,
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
          '\u2022 You stay in control of every update.',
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

    final granted = await ref
        .read(platformChannelProvider)
        .requestSmsPermission();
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

  Future<void> _checkForUpdates(BuildContext context) async {
    HapticFeedback.lightImpact();
    setState(() {
      _checkingUpdates = true;
      _upToDateMessage = null;
      _updateError = null;
    });
    final history = ref.read(settingsServiceProvider);
    try {
      final result = await ref.read(appUpdateServiceProvider).checkForUpdates();
      await history.recordUpdate(
        result.status == CheckUpdateStatus.upToDate
            ? UpdateEvent.current
            : UpdateEvent.available,
      );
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
      await history.recordUpdate(UpdateEvent.failed);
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
      FolioToast.info(context, 'No new bank alerts found.');
    } else {
      final updates = ref.read(pendingSmsUpdatesProvider).updates;
      await SmsReviewSheet.show(context, updates: updates);
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    final passphrase = await _promptPassphrase(
      context,
      title: 'Encrypt Backup',
      subtitle: 'Choose a passphrase to encrypt your backup file. Folio cannot recover lost passphrases.',
      confirmMode: true,
    );
    if (passphrase == null || !context.mounted) return;

    setState(() => _busy = true);
    try {
      final snapshot = await ref.read(folioRepositoryProvider).exportSnapshot();
      final encrypted = await ref
          .read(backupCryptoServiceProvider)
          .encryptPayload(payload: snapshot, passphrase: passphrase);
      if(!context.mounted)return;
      final verified=await ref.read(backupCryptoServiceProvider).decryptPayload(
        encryptedEnvelope:encrypted,passphrase:passphrase);
      SnapshotValidation.check(verified);
      if(!context.mounted)return;
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 10)
          .replaceAll('-', '');
      final saved = await ref
          .read(platformChannelProvider)
          .saveBackupFile(
            suggestedName: 'folio_backup_$stamp.folio',
            content: encrypted,
          );
      if (!context.mounted) return;
      if (saved) {
        FolioToast.success(context, 'Encrypted backup checked and exported.');
        try{await ref.read(settingsServiceProvider).rememberBackup4();}catch(_){
          // The export already succeeded.
        }
      } else {
        FolioToast.info(context, 'Backup export cancelled.');
      }
    } on UnsupportedError catch (e) {
      if (context.mounted) {
        FolioToast.warning(context, e.message ?? 'Unsupported platform.');
      }
    } catch (_) {
      if (context.mounted) {
        FolioToast.error(context, 'Could not verify or save the encrypted backup.');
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
      subtitle: 'Enter your backup passphrase. Existing data will be replaced.',
      confirmMode: false,
    );
    if (passphrase == null || !context.mounted) {
      if (mounted) setState(() => _busy = false);
      return;
    }

    try {
      final payload = await ref
          .read(backupCryptoServiceProvider)
          .decryptPayload(encryptedEnvelope: rawFile, passphrase: passphrase);
      SnapshotValidation.check(payload);
      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Replace this vault?'),
          content: Text(
            'Backup from ${payload["exportedAt"]}\n${payload["creditCards"].length} cards, ${payload["bankAccounts"].length} banks, ${payload["loans"].length} loans. Existing records will be replaced. Export a backup first to keep them.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await ref.read(appSettingsProvider.notifier).setSmsSyncEnabled(false);
      await ref
          .read(folioRepositoryProvider)
          .importSnapshot(
            payload,
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
      if (!mounted) return;
      ref.invalidate(pendingSmsUpdatesProvider);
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

  Future<void> _loadSampleData(BuildContext context) => DemoVault.show(context);

  Future<void> _clearAllData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Erase All Data?'),
        content: const Text(
          'This permanently removes all saved cards, loans, bank accounts, statements, and reminders on this device.',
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
            child: const Text('Erase All'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    HapticFeedback.heavyImpact();
    setState(() => _busy = true);
    try {
      await ref.read(appSettingsProvider.notifier).setSmsSyncEnabled(false);
      await ref.read(settingsServiceProvider).clearUpdateEvents();
      if (!mounted) return;
      await ref.read(folioRepositoryProvider).clearAllData();
      if (!mounted) return;
      ref.invalidate(pendingSmsUpdatesProvider);
      await ref.read(appSettingsProvider.notifier).deleteImapCredentials();
      if (!mounted) return;
      await ref.read(appSettingsProvider.notifier).setSmsSyncEnabled(false);
      if (!mounted) return;
      ref.read(selectedCardIdProvider.notifier).select(null);
      if (context.mounted) {
        FolioToast.warning(context, 'All saved data erased.');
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

class _SettingsIconBadge extends StatelessWidget {
  const _SettingsIconBadge({required this.icon, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? context.folioTextPrimary;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color != null
            ? color!.withValues(alpha: context.isDark ? 0.14 : 0.10)
            : context.folioSurface2,
        borderRadius: BorderRadius.circular(FolioRadius.iconBox),
        border: Border.all(
          color: color != null
              ? color!.withValues(alpha: context.isDark ? 0.25 : 0.18)
              : context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Center(child: Icon(icon, size: 17, color: resolved)),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onChanged(!value);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FolioSpacing.md - 2,
          vertical: FolioSpacing.sm + 1,
        ),
        child: Row(
          children: [
            _SettingsIconBadge(icon: icon),
            const SizedBox(width: FolioSpacing.sm + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: context.folioTextPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: context.folioTextSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FolioSpacing.sm),
            FolioBubbleSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  const _SettingsActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
    this.trailing,
    this.showChevron = true,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;
  final Widget? trailing;
  final bool showChevron;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FolioSpacing.md - 2,
            vertical: FolioSpacing.sm + 1,
          ),
          child: Row(
            children: [
              _SettingsIconBadge(icon: icon, color: iconColor),
              const SizedBox(width: FolioSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: titleColor ?? context.folioTextPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 1.5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: context.folioTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 1.3,
                      ).tabular,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FolioSpacing.xs),
              if (trailing != null)
                trailing!
              else if (showChevron)
                Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: context.folioTextSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsetDivider extends StatelessWidget {
  const _InsetDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 62,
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
      padding: const EdgeInsets.only(left: 6, bottom: FolioSpacing.xs),
      child: Text(
        title,
        style: TextStyle(
          color: context.folioTextSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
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
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.card),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
        boxShadow: context.folioCardShadow,
      ),
      child: Column(children: children),
    );
  }
}
