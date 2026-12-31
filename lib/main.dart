import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:morpheusmath/app.dart';
import 'package:morpheusmath/core/constants/ad_config.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/admob_service.dart';
import 'package:morpheusmath/core/services/device_session_gate.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/iap_service.dart';
import 'package:morpheusmath/core/services/push_notification_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/history/data/history_record_migration.dart';
import 'package:morpheusmath/features/history/data/history_unlock_key_migration.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_share_bootstrap.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _configureQuizAudio() async {
  debugPrint(
    'main._configureQuizAudio: platform=${Platform.operatingSystem}, '
    'kIsWeb=$kIsWeb (just_audio - no special context needed for assets)',
  );
  // just_audio manages audio sessions internally for mobile/desktop.
  // For advanced mobile config, could add 'audio_session' package later.
}

/// Android 12 이하에서도 갤러리 선택을 시스템 Photo Picker로 강제.
/// (13+ 는 image_picker_android 기본이 Photo Picker)
/// → READ_MEDIA_IMAGES 없이 사용자가 고른 이미지만 접근.
void _configureAndroidPhotoPicker() {
  if (kIsWeb) return;
  if (!Platform.isAndroid) return;
  final impl = ImagePickerPlatform.instance;
  if (impl is ImagePickerAndroid) {
    impl.useAndroidPhotoPicker = true;
  }
}

/// Runs [step] with a timeout; logs and swallows any error so startup proceeds.
Future<void> _guardedStep(
  String name,
  Future<Object?> Function() step, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    await step().timeout(timeout);
  } catch (e, st) {
    debugPrint('main.startup[$name] failed/timeout: $e\n$st');
  }
}

/// SharedPreferences with timeout + retry.
///
/// Do not fall back to an in-memory store here. That makes the app appear to
/// work while silently discarding progress, profile settings, and offline
/// study data when the process ends. A storage initialization failure must be
/// visible so the release build can be fixed without risking user data.
Future<SharedPreferences> _obtainPrefs() async {
  for (var attempt = 1; attempt <= 2; attempt++) {
    try {
      return await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 6),
      );
    } catch (e, st) {
      debugPrint('main.SharedPreferences attempt $attempt: $e\n$st');
    }
  }
  throw StateError(
    'SharedPreferences 초기화에 실패했습니다. '
    '데이터 보호를 위해 메모리 저장소로 대체하지 않습니다.',
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint(
      'FlutterError: ${details.exceptionAsString()}\n${details.stack}',
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught: $error\n$stack');
    return true;
  };

  _configureAndroidPhotoPicker();
  try {
    await _configureQuizAudio();
  } catch (e, st) {
    debugPrint('main._configureQuizAudio: $e\n$st');
  }

  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    // Android 15+ enforces edge-to-edge. Keep the safe viewport and use the
    // native WindowInsetsController for immersive mode, since Android 16 bars.
    if (!kIsWeb && Platform.isAndroid) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
      );
      await const MethodChannel('mophe/system_ui')
          .invokeMethod<void>('enterImmersive')
          .timeout(const Duration(seconds: 3));
    } else {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  } catch (e, st) {
    debugPrint('main.SystemChrome: $e\n$st');
  }

  // Startup guard: every pre-runApp step is time-boxed and caught so the
  // native splash can never hang forever (release/R8/plugin failures).
  final prefs = await _obtainPrefs();
  FamilyAccessPolicy.load(prefs);
  if (!FamilyAccessPolicy.hasSelection) {
    runApp(FamilyAgeSelectionScreen(onSelected: (band) async {
      await FamilyAccessPolicy.select(prefs, band);
      await _initializeAndRun(prefs);
    }));
    return;
  }
  await _initializeAndRun(prefs);
}

Future<void> _initializeAndRun(SharedPreferences prefs) async {
  if (!kIsWeb && Platform.isAndroid) {
    try {
      final confirmed = await const MethodChannel('mophe/family_push_gate')
          .invokeMethod<bool>('reconcile').timeout(const Duration(seconds: 3));
      if (confirmed != true) debugPrint('Native familial push gate not confirmed');
    } catch (_) {
      debugPrint('Native familial push gate unavailable');
    }
  }
  if (FamilyAccessPolicy.onlineAllowed) {
    await _guardedStep(
      'FirebaseBootstrap',
      FirebaseBootstrap.ensureInitialized,
      timeout: const Duration(seconds: 8),
    );
    if (FirebaseBootstrap.isReady) {
      try {
        FamilyAccessPolicy.noteCurrentUid(FirebaseAuth.instance.currentUser?.uid);
      } catch (_) {}
    }
  }
  await _guardedStep(
    'ProfileRepository.migrate',
    () => ProfileRepository(prefs).migrateIfNeeded(),
  );
  // 업데이트 후 로컬 플래그가 없어도 로그인 계정에 닉네임이 있으면 온보딩 생략.
  if (FirebaseBootstrap.isReady) {
    await _guardedStep(
      'ProfileRepository.restoreFromCloud',
      () => ProfileRepository(prefs).restoreFromCloudIfNeeded(),
      timeout: const Duration(seconds: 8),
    );
  }
  await _guardedStep(
    'HistoryRecordMigration',
    () => HistoryRecordMigration.runIfNeeded(prefs),
  );
  await _guardedStep(
    'HistoryUnlockKeyMigration',
    () => HistoryUnlockKeyMigration.runIfNeeded(prefs),
  );
  await _guardedStep(
    'SettingsRepository.locale',
    () => SettingsRepository(prefs).ensureDefaultLocale(),
  );

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const _Bootstrap(child: MorpheusApp()),
    ),
  );
}

/// AdMob·Google 세션을 앱 기동 직후 비동기 초기화.
class _Bootstrap extends ConsumerStatefulWidget {
  const _Bootstrap({required this.child});

  final Widget child;

  @override
  ConsumerState<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends ConsumerState<_Bootstrap>
    with WidgetsBindingObserver {
  late final DeviceSessionGate _deviceGate = DeviceSessionGate(
    check: () => ref.read(cloudSyncServiceProvider).checkActiveDevice(),
    showMismatchDialog: () async {
      var dialogContext = rootNavigatorKey.currentContext;
      if (dialogContext == null) {
        // 시작 직후라 화면이 아직 없으면 첫 프레임을 기다린 뒤 한 번 더 본다.
        await WidgetsBinding.instance.endOfFrame.timeout(
          const Duration(seconds: 3),
          onTimeout: () {},
        );
        dialogContext = rootNavigatorKey.currentContext;
      }
      if (dialogContext == null || !dialogContext.mounted) return false;
      await showDeviceMismatchDialog(dialogContext);
      return true;
    },
    pushPasses: () async {
      await ref.read(cloudSyncServiceProvider).pushTreePasses();
    },
    signOut: () => ref.read(googleAuthServiceProvider).signOut(),
  );

  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();
    if (!FamilyAccessPolicy.onlineAllowed) {
      // Fail closed for reward paths; keep saved star/progress data intact.
      // 동의 직후 앱을 다시 켜지 않아도 로그인 여부를 다시 판단한다.
      GamificationRepository.signedInCheck = () {
        if (!FamilyAccessPolicy.coreOnlineAllowed || !FirebaseBootstrap.isReady) {
          return false;
        }
        return FirebaseAuth.instance.currentUser != null;
      };
      Future.microtask(() {
        if (mounted) ref.read(authRestoreFinishedProvider.notifier).markFinished();
      });
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    // 로그아웃 시 기기 선점 해제 연결을 앱 시작 때부터 등록해 둔다.
    ref.read(cloudSyncServiceProvider);
    _subscribeAuthChanges();
    Future.microtask(() async {
      // 광고·결제 초기화를 기다리지 않고 세션 복원을 바로 시작한다.
      // 앱 업데이트 직후 currentUser가 잠시 null이어도 로비 경고가 먼저 뜨지 않게 한다.
      final restoreFuture = _restoreAuthSession();
      try {
        if (AdConfig.isMobileAdsSupported) {
          await ref
              .read(adMobServiceProvider)
              .initialize()
              .timeout(const Duration(seconds: 10));
        }
      } catch (e, st) {
        debugPrint('_Bootstrap.AdMob: $e\n$st');
      }
      try {
        if (IapConfig.isStorePlatform) {
          // 구매 콜백을 복원보다 먼저 붙인다. 안 그러면 별이 지급되기 전에 결제가 완료된다.
          ref.read(shopServiceProvider);
          await ref
              .read(iapServiceProvider)
              .initialize()
              .timeout(const Duration(seconds: 10));
        }
      } catch (e, st) {
        debugPrint('_Bootstrap.IAP: $e\n$st');
      }
      await restoreFuture;
    });
  }

  void _subscribeAuthChanges() {
    if (!FirebaseBootstrap.isReady) return;
    _authSub = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (!mounted) return;
      ref.invalidate(googleAccountProvider);
    });
  }

  Future<void> _restoreAuthSession() async {
    try {
      await ref
          .read(googleAuthServiceProvider)
          .restoreSession()
          .timeout(const Duration(seconds: 10));
      if (ref.read(googleAuthServiceProvider).isSignedIn) {
        // 오프라인이면 서버 쓰기가 끝나지 않으므로 오래 기다리지 않는다(이후 초기화는 계속한다).
        try {
          await ref
              .read(cloudSyncServiceProvider)
              .onSignedIn()
              .timeout(const Duration(seconds: 10));
        } on TimeoutException {
          debugPrint('_Bootstrap.onSignedIn: timeout (offline?)');
        }
        // 기기 확인은 다이얼로그를 기다리지 않고 판정만 받는다.
        // 다른 기기에 밀려난 계정이면 푸시 등록을 건너뛴다.
        final proceed = await _deviceGate.startupCheck(
          isMounted: () => mounted,
          isSignedIn: () => ref.read(googleAuthServiceProvider).isSignedIn,
          onSignedOut: () {
            if (mounted) ref.invalidate(googleAccountProvider);
          },
        );
        if (proceed) {
          await PushNotificationService.initializeForCurrentUser().timeout(
            const Duration(seconds: 10),
          );
        }
        // 선생님·보호자 오답 체크용: 이 기기의 오답을 공유 사본으로 올린다.
        unawaited(
          WrongCheckShareBootstrap.run(ref.read(sharedPreferencesProvider)),
        );
      }
    } catch (e, st) {
      debugPrint('_Bootstrap.Google: $e\n$st');
    } finally {
      if (mounted) {
        ref.read(authRestoreFinishedProvider.notifier).markFinished();
        // ignore: unused_result
        ref.invalidate(googleAccountProvider);
      }
    }
  }

  /// 확인 중이거나 다이얼로그가 떠 있으면 [DeviceSessionGate]가 겹친 호출을 무시한다.
  Future<void> _checkDeviceSession({bool force = false}) async {
    if (!mounted) return;
    final signedOut = await _deviceGate.run(
      force: force,
      isMounted: () => mounted,
    );
    if (signedOut && mounted) ref.invalidate(googleAccountProvider);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!FamilyAccessPolicy.onlineAllowed) return;
    // 다시 열리면 오프라인 동안 쌓인 별 사용·지급을 서버에 보낸다.
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'resume'),
      );
      unawaited(
        WrongCheckShareBootstrap.run(ref.read(sharedPreferencesProvider)),
      );
      unawaited(_checkDeviceSession());
    }
    // 백그라운드로 갈 때 대기 중인 별·진도 푸시를 한 번에 올림 (매 사용 전송 대신).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(
        ref
            .read(cloudSyncServiceProvider)
            .flushPushNow(reason: 'lifecycle-$state'),
      );
      unawaited(
        WrongCheckShareBootstrap.run(ref.read(sharedPreferencesProvider)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
