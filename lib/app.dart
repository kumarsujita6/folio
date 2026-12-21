import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/services/biometric_lock_service.dart';
import 'core/theme/folio_theme.dart';
import 'data/providers/folio_providers.dart';
import 'features/lock/screens/lock_screen.dart';
import 'features/shell/home_shell.dart';

/// Root widget applying AMOLED dark/light themes and the biometric gate with
/// automatic 30-second background re-lock.
class FolioApp extends ConsumerStatefulWidget {
  const FolioApp({super.key});

  @override
  ConsumerState<FolioApp> createState() => _FolioAppState();
}

class _FolioAppState extends ConsumerState<FolioApp>
    with WidgetsBindingObserver {
  bool _isLocked = false;
  bool _initialLockChecked = false;
  bool _authenticating = false;
  String? _authError;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_checkInitialLock);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _checkInitialLock() async {
    final settingsService = ref.read(settingsServiceProvider);
    final bioEnabled = await settingsService.readBiometricEnabled();
    final supported =
        await ref.read(biometricLockServiceProvider).isDeviceSupported();

    if (!mounted) return;
    if (bioEnabled && supported) {
      setState(() {
        _isLocked = true;
        _initialLockChecked = true;
      });
      await _attemptUnlock();
    } else {
      setState(() {
        _isLocked = false;
        _initialLockChecked = true;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final settings = ref.read(appSettingsProvider);
      final shouldLock = BiometricLockService.shouldRelock(
        backgroundedAt: _backgroundedAt,
        resumedAt: DateTime.now(),
        lockEnabled: settings.biometricEnabled,
      );
      _backgroundedAt = null;
      if (shouldLock) {
        _lockIfSupported();
      }
    }
  }

  Future<void> _lockIfSupported() async {
    final supported =
        await ref.read(biometricLockServiceProvider).isDeviceSupported();
    if (!supported || !mounted) return;
    setState(() {
      _isLocked = true;
      _authError = null;
    });
    await _attemptUnlock();
  }

  Future<void> _attemptUnlock() async {
    if (_authenticating) return;
    setState(() {
      _authenticating = true;
      _authError = null;
    });

    final result = await ref.read(biometricLockServiceProvider).authenticate();
    if (!mounted) return;

    switch (result) {
      case AuthAttemptStatus.authenticated:
      case AuthAttemptStatus.deviceUnsupported:
        setState(() {
          _isLocked = false;
          _authenticating = false;
          _authError = null;
        });
      case AuthAttemptStatus.failed:
        setState(() {
          _isLocked = true;
          _authenticating = false;
          _authError = 'Authentication cancelled or failed. Try again.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp(
      title: 'Folio',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: FolioTheme.light(),
      darkTheme: FolioTheme.dark(),
      home: !_initialLockChecked
          ? const Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : (_isLocked
              ? LockScreen(
                  authenticating: _authenticating,
                  errorMessage: _authError,
                  onUnlockTap: _attemptUnlock,
                )
              : const HomeShell()),
    );
  }
}
