import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../core/network/network_policy_guard.dart';
import '../../core/ui/folio_toast.dart';
import '../../data/providers/folio_providers.dart';

class PrivacyPanel extends ConsumerStatefulWidget {
  const PrivacyPanel({super.key});
  @override
  ConsumerState<PrivacyPanel> createState() => _PrivacyPanelState();
}

class _PrivacyPanelState extends ConsumerState<PrivacyPanel> {
  bool retrying = false;
  late final lastBackup = ref.read(settingsServiceProvider).lastBackup4();

  Future<({int evidence, int rules, int review, int suppressed, int history})?>
  _counts() async {
    try {
      final db = ref.read(appDatabaseProvider);
      final row = await db.customSelect(
        "SELECT "
        "(SELECT COUNT(*) FROM standard_records WHERE kind='evidence') AS ev, "
        "(SELECT COUNT(*) FROM standard_records WHERE kind IN ('billerRule4','rule','alias')) AS ru, "
        "(SELECT COUNT(*) FROM sync_review_items) AS rv, "
        "(SELECT COUNT(*) FROM processed_sms_keys WHERE status IN ('dismissed','reverted')) AS su, "
        "(SELECT COUNT(*) FROM payment_history WHERE is_reverted=0) AS hi",
      ).getSingle();
      return (
        evidence: row.read<int>('ev'),
        rules: row.read<int>('ru'),
        review: row.read<int>('rv'),
        suppressed: row.read<int>('su'),
        history: row.read<int>('hi'),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appSettingsProvider);
    final alerts = ref.read(notificationServiceProvider);
    final events = NetworkPolicyGuard.recent;
    final failed = alerts.failedSlots.length;
    return ExpansionTile(
      title: const Text('Device privacy and reminders'),
      subtitle: Text(
        'SMS sync ${config.smsSyncEnabled ? "on" : "off"} \u00B7 ${events.length} recent update requests',
      ),
      children: [
        ListTile(
          title: const Text('Local vault'),
          subtitle: Text(
            'Device authentication ${config.biometricEnabled ? "on" : "off"} \u00B7 Screenshots ${config.allowScreenshots ? "allowed" : "blocked"}',
          ),
        ),
        FutureBuilder<String?>(
          future: lastBackup,
          builder: (ctx, snapshot) {
            final at = DateTime.tryParse(snapshot.data ?? '');
            return ListTile(
              title: const Text('Last recorded backup export'),
              subtitle: Text(
                at == null
                    ? 'No recent export recorded'
                    : DateFormat.yMMMd().add_jm().format(at),
              ),
            );
          },
        ),
        FutureBuilder(
          future: _counts(),
          builder: (ctx, snapshot) {
            final c = snapshot.data;
            if (c == null) return const SizedBox.shrink();
            return ListTile(
              title: const Text('Stored data categories'),
              subtitle: Text(
                'Evidence: ${c.evidence} \u00B7 Rules: ${c.rules} \u00B7 Review: ${c.review} \u00B7 Suppressions: ${c.suppressed} \u00B7 Payments: ${c.history}. Removing suppressions allows older alerts to be rediscovered.',
              ),
            );
          },
        ),
        ListTile(
          title: const Text('Reminder scheduling'),
          subtitle: Text(
            !config.remindersEnabled
                ? 'Off or permission disabled'
                : failed > 0
                ? '$failed scheduling errors'
                : alerts.next == null
                ? 'No upcoming reminder recorded in this session'
                : 'Next requested ${DateFormat.yMMMd().add_jm().format(alerts.next!)}'
                      '${alerts.lastScheduledAt != null ? ' \u00B7 Last attempt ${DateFormat.Hm().format(alerts.lastScheduledAt!)}' : ''}',
          ),
        ),
        if (config.remindersEnabled && failed > 0)
          TextButton(
            onPressed: retrying
                ? null
                : () async {
                    setState(() => retrying = true);
                    try {
                      await ref
                          .read(folioRepositoryProvider)
                          .syncReminders(enabled: true);
                    } catch (_) {
                      if (context.mounted) {
                        FolioToast.error(
                          context,
                          'Check notification permission.',
                        );
                      }
                    } finally {
                      if (mounted) setState(() => retrying = false);
                    }
                  },
            child: const Text('Retry scheduling'),
          ),
        const ListTile(
          title: Text('Updater requests this session'),
          subtitle: Text(
            'Shows the last 20 attempted update connections. Excludes external payment and file apps. No addresses or filenames are saved to disk.',
          ),
        ),
        for (final e in events)
          ListTile(
            title: Text(e.host),
            subtitle: Text('${DateFormat.Hm().format(e.at)} \u00B7 ${e.action}'),
          ),
        if (events.isNotEmpty)
          TextButton(
            onPressed: () => setState(NetworkPolicyGuard.clearRecent),
            child: const Text('Clear session list'),
          ),
      ],
    );
  }
}
