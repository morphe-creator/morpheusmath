import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/core/widgets/update_notice_gate.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_invite_prompt_listener.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class MorpheusApp extends ConsumerStatefulWidget {
  const MorpheusApp({super.key});

  static const supportedLocales = [
    Locale('ko'),
    Locale('en'),
    Locale('ja'),
    Locale('zh'),
  ];

  @override
  ConsumerState<MorpheusApp> createState() => _MorpheusAppState();
}

class _MorpheusAppState extends ConsumerState<MorpheusApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 앱 실행과 동시에 배경음 재생 시작 (전체 앱 세션 동안 유지)
    Future.microtask(() async {
      if (!mounted) return;
      try {
        final enabled = ref.read(backgroundMusicEnabledProvider);
        final sound = ref.read(quizSoundServiceProvider);
        await sound.setBackgroundVolume(ref.read(backgroundMusicVolumeProvider));
        await sound.setSfxEnabled(ref.read(soundEffectsEnabledProvider));
        await sound.setSfxVolume(ref.read(soundEffectsVolumeProvider));
        if (enabled) {
          await sound.startBackground();
        }
      } catch (e, st) {
        debugPrint('MorpheusApp.startBackground: $e\n$st');
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 화면 꺼짐·홈·앱 전환·종료: 배경음 정지
    // 복귀(resumed): 설정 ON 이면 재개
    final soundService = ref.read(quizSoundServiceProvider);
    unawaited(soundService.handleAppLifecycle(state));
    // 설정이 꺼져 있으면 resume 시에도 재생되지 않도록 desired 동기화
    if (state == AppLifecycleState.resumed) {
      final enabled = ref.read(backgroundMusicEnabledProvider);
      if (!enabled) {
        unawaited(soundService.stopBackground());
      }
    }
  }

  @override
  void dispose() {
    // 앱 종료 시 배경음 확실히 중지
    try {
      unawaited(ref.read(quizSoundServiceProvider).stopBackground());
    } catch (_) {}
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final localeCode = ref.watch(localeCodeProvider);

    return MaterialApp.router(
      title: AppLaunchConfig.storeDisplayNameEn,
      theme: AppTheme.dark,
      locale: localeCode != null ? Locale(localeCode) : null,
      localeListResolutionCallback: (locales, supported) {
        if (localeCode != null) {
          return Locale(localeCode);
        }
        for (final locale in locales ?? const <Locale>[]) {
          for (final supported in MorpheusApp.supportedLocales) {
            if (supported.languageCode == locale.languageCode) {
              return supported;
            }
          }
        }
        return const Locale('ko');
      },
      supportedLocales: MorpheusApp.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => UpdateNoticeGate(
        // 4층 블록게임 친구 대전 초대: 앱 어디에 있든 받는다.
        child: PvpInvitePromptListener(
          navigatorKey: rootNavigatorKey,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
