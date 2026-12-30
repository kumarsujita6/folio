import 'package:folio/core/motion/folio_transitions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/services/biometric_lock_service.dart';
import 'core/ui/privacy_curtain.dart';
import 'core/services/platform_channel_service.dart';
import 'core/theme/folio_theme.dart';
import 'core/ui/folio_toast.dart';
import 'data/providers/folio_providers.dart';
import 'features/lock/screens/lock_screen.dart';
import 'features/shell/home_shell.dart';
import 'features/cards/screens/card_detail_screen.dart';
import 'features/loans/screens/loan_detail_screen.dart';
import 'features/statements/statement_import_coordinator.dart';

/// Root widget applying AMOLED dark/light themes, the biometric gate with
/// automatic 30-second background re-lock, and Share-to-Folio PDF intent intake.
class FolioApp extends ConsumerStatefulWidget {
  const FolioApp({super.key});

  @override
  ConsumerState<FolioApp> createState() => _FolioAppState();
}

class _FolioAppState extends ConsumerState<FolioApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  late final PlatformChannelService _platform;
  late final ValueNotifier<String?> _reminderTarget;
  bool _isLocked = false;
  bool _initialLockChecked = false;
  bool _authenticating = false;
  String? _authError;
  DateTime? _backgroundedAt;

  // Holds a shared PDF in memory only until biometric unlock completes.
  IncomingPdfPayload? _pendingPdf;
  bool _processingPendingPdf = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reminderTarget = ref.read(notificationServiceProvider).target;
    _reminderTarget.addListener(_routeReminder);
    _platform = ref.read(platformChannelProvider);
    _platform.setPdfSharedHandler(_pullSharedPdf);
    Future.microtask(_initializeAppState);
  }

  @override
  void dispose() {
    _platform.setPdfSharedHandler(null);
    _pendingPdf?.clear();
    _pendingPdf = null;
    WidgetsBinding.instance.removeObserver(this);
    _reminderTarget.removeListener(_routeReminder);
    super.dispose();
  }

  void _routeReminder() {
    if (!mounted ||
        _isLocked ||
        !_initialLockChecked ||
        _backgroundedAt != null) {
      return;
    }
    final target = _reminderTarget;
    final value = target.value;
    if (value == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _isLocked ||
          _backgroundedAt != null ||
          target.value != value) {
        return;
      }
      final id = int.tryParse(value.split(':').last);
      target.value = null;
      if (id != null) {
        _navigatorKey.currentState?.push(
          FolioSmoothRoute<void>(
            builder: (_) => value.startsWith('card:')
                ? CardDetailScreen(cardId: id)
                : LoanDetailScreen(loanId: id),
          ),
        );
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _initializeAppState() async {
    await _checkInitialLock();
    _routeReminder();
  }

  Future<void> _pullSharedPdf({bool openImmediately = true}) async {
    if (!mounted ||
        !_initialLockChecked ||
        _isLocked ||
        _backgroundedAt != null) {
      return;
    }
    final incoming = await _platform.consumePendingPdf();
    if (!mounted) {
      incoming?.clear();
      return;
    }
    if (incoming == null) {
      if (openImmediately) _maybeOpenPendingPdf();
      return;
    }
    _pendingPdf?.clear();
    _pendingPdf = incoming;
    if (openImmediately) {
      _maybeOpenPendingPdf();
    }
  }

  void _maybeOpenPendingPdf() {
    if (!mounted || !_initialLockChecked || _isLocked) return;
    if (_backgroundedAt != null ||
        _pendingPdf == null ||
        _processingPendingPdf) {
      return;
    }

    final payload = _pendingPdf!;
    _pendingPdf = null;
    _processingPendingPdf = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ctx = _navigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) {
        payload.clear();
        _processingPendingPdf = false;
        return;
      }
      if (_isLocked || _backgroundedAt != null) {
        if (_pendingPdf == null) {
          _pendingPdf = payload;
        } else {
          payload.clear();
        }
        _processingPendingPdf = false;
        return;
      }
      try {
        await StatementImportCoordinator.processPayload(
          ctx,
          ref,
          payload: payload,
        );
      } finally {
        _processingPendingPdf = false;
      }
    });
  }

  Future<void> _maybeAutoScanSms() async {
    if (!mounted || !_initialLockChecked || _isLocked) return;
    final settingsService = ref.read(settingsServiceProvider);
    final enabled = await settingsService.readSmsSyncEnabled();
    final autoScan = await settingsService.readSmsAutoScanOnOpen();
    if (!enabled || !autoScan || !mounted) return;

    final result = await ref
        .read(pendingSmsUpdatesProvider.notifier)
        .scanInboxWithResult(forceManual: false);
    if (!mounted) return;
    final toastMsg = result.autoAppliedMessage;
    if (toastMsg != null && toastMsg.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _navigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          FolioToast.info(ctx, toastMsg);
        }
      });
    }
  }

  Future<void> _checkInitialLock() async {
    final settingsService = ref.read(settingsServiceProvider);
    bool bioEnabled = true;
    try {
      bioEnabled = await settingsService.readBiometricEnabled();
      immediateLock.value = await settingsService.immediate();
    } catch (_) {
      bioEnabled = true;
    }
    if (!mounted) return;
    if (bioEnabled) {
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
      _pullSharedPdf();
      _maybeOpenPendingPdf();
      Future.microtask(_maybeAutoScanSms);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed) {
      final settings = ref.read(appSettingsProvider);
      final shouldLock = BiometricLockService.shouldRelock(
        backgroundedAt: _backgroundedAt,
        resumedAt: DateTime.now(),
        lockEnabled: settings.biometricEnabled,
      );
      _backgroundedAt = null;
      if (_isLocked || !_initialLockChecked) return;
      if (mounted) setState(() {});
      if (shouldLock || (immediateLock.value && settings.biometricEnabled)) {
        _lockIfSupported();
      } else {
        _routeReminder();
        _pullSharedPdf();
        Future.microtask(_maybeAutoScanSms);
      }
    }
  }

  Future<void> _lockIfSupported() async {
    if (!mounted) return;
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
        setState(() {
          _isLocked = false;
          _authenticating = false;
          _authError = null;
        });
        _routeReminder();
        _pullSharedPdf();
        _maybeOpenPendingPdf();
        Future.microtask(_maybeAutoScanSms);
      case AuthAttemptStatus.deviceUnsupported:
      case AuthAttemptStatus.missingCredentials:
      case AuthAttemptStatus.lockedOut:
      case AuthAttemptStatus.cancelled:
      case AuthAttemptStatus.failed:
        setState(() {
          _isLocked = true;
          _authenticating = false;
          _authError = switch (result) {
            AuthAttemptStatus.lockedOut =>
              'Unlock your device with its screen lock, then retry.',
            AuthAttemptStatus.deviceUnsupported ||
            AuthAttemptStatus.missingCredentials => 'Set up or restore your Android screen lock in Settings, then retry. Your vault has not been reset.',
            AuthAttemptStatus.cancelled => 'Cancelled. Tap to try again.',
            _ =>
              'Authentication unavailable. Check your device lock and retry.',
          };
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);

    return ValueListenableBuilder<bool>(
      valueListenable:graphite4,
      builder:(context,graphite,_)=>MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Folio',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: FolioTheme.light(),
      darkTheme: graphite?FolioTheme.dark().copyWith(scaffoldBackgroundColor:const Color(0xFF101113),
        canvasColor:const Color(0xFF101113),cardColor:const Color(0xFF1C1D21)):FolioTheme.dark(),
      builder: (context, child) => ValueListenableBuilder<bool>(
        valueListenable: hiddenVault,
        builder: (context, hidden, _) => Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage:
                  hidden ||
                  _backgroundedAt != null ||
                  _isLocked ||
                  !_initialLockChecked,
              child: ExcludeFocus(
                excluding: _isLocked,
                child:ValueListenableBuilder<bool>(valueListenable:reduceMotion4,builder:(ctx,reduce,_){
                  final current=MediaQuery.of(ctx);
                  return MediaQuery(data:current.copyWith(disableAnimations:reduce||current.disableAnimations),
                    child:TickerMode(enabled:!_isLocked && !hidden,child:child!));
                }),
              ),
            ),
            if (_backgroundedAt != null)
              const ColoredBox(color: Colors.black)
            else if (hidden && !_isLocked && _initialLockChecked)
              Material(
                child: Center(
                  child: FilledButton(
                    onPressed: () => hiddenVault.value = false,
                    child: const Text('Show financial details'),
                  ),
                ),
              )
            else if (!_initialLockChecked)
              const ColoredBox(color: Colors.black)
            else if (_isLocked)
              LockScreen(
                authenticating: _authenticating,
                errorMessage: _authError,
                onUnlockTap: _attemptUnlock,
              ),
          ],
        ),
      ),
      home: !_initialLockChecked || _isLocked
          ? const SizedBox.shrink()
          : const HomeShell(),
    ));
  }
}
