import 'package:folio/core/motion/folio_transitions.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/notification_service.dart';
import '../../data/db/app_database.dart';
import '../../data/db/sample_data.dart';
import '../../data/providers/folio_providers.dart';
import 'home_shell.dart';

class _DemoSettings extends AppSettingsNotifier {
  @override
  AppSettingsState build() =>
      const AppSettingsState(remindersEnabled: false, biometricEnabled: false);
}

class _SilentNotifications extends NotificationService {
  @override
  Future<void> scheduleCard(
    CreditCardEntry card, {
    required bool enabled,
  }) async {}
  @override
  Future<void> scheduleLoan(LoanEntry loan, {required bool enabled}) async {}
  @override
  Future<void> cancelCard(int cardId) async {}
  @override
  Future<void> cancelLoan(int loanId) async {}
}

/// Separate navigator and provider container keep all modal edits in RAM.
class DemoVault extends StatefulWidget {
  const DemoVault({super.key, this.profile});
  final String? profile;
  static Future<void> profileScreen(
    BuildContext context,
    String profile,
  ) async {
    final vault = await AppDatabase.openEncrypted(profile: profile);
    if (!context.mounted) {
      await vault.close();
      return;
    }
    await Navigator.push(
      context,
      FolioSmoothRoute<void>(builder: (_) => _Profile(vault, profile)),
    );
  }

  static Future<void> show(BuildContext context) => Navigator.push(
    context,
    FolioSmoothRoute<void>(builder: (_) => const DemoVault()),
  );
  @override
  State<DemoVault> createState() => _DemoState();
}

class _Profile extends DemoVault {
  const _Profile(this.db, String name) : super(profile: name);
  final AppDatabase db;
}

class _DemoState extends State<DemoVault> {
  late final db = widget is _Profile
      ? (widget as _Profile).db
      : AppDatabase.forTesting(NativeDatabase.memory());
  late final ready = widget is _Profile
      ? db.customSelect("SELECT 1").get()
      : db.transaction(() => SampleData.seed(db));
  late final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      demoModeProvider.overrideWithValue(widget is! _Profile),
      appSettingsProvider.overrideWith(_DemoSettings.new),
      notificationServiceProvider.overrideWithValue(_SilentNotifications()),
    ],
  );
  @override
  void dispose() {
    container.dispose();
    db.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.profile == null ? 'Demo vault' : '${widget.profile} profile',
      ),
      leading: const CloseButton(),
    ),
    body: FutureBuilder(
      future: ready,
      builder: (_, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Unable to open demo vault.'));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: Theme.of(context),
            home: HomeShell(demo: true, profile: widget.profile ?? "Demo"),
          ),
        );
      },
    ),
  );
}
