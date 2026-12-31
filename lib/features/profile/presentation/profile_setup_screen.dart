import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/widgets/apple_sign_in_button.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:morpheusmath/features/intro/presentation/google_sign_in_probe_sheet.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

/// 시안 A(교문·캠퍼스 연동 블러) 프로필 설정 톤.
abstract final class _SetupLook {
  static const gold = Color(0xFFE8C170);
  static const goldDeep = Color(0xFFD4A853);
  static const goldSoft = Color(0xFFF0D58A);
  static const goldBorder = Color(0x59E8C170);
  static const goldInk = Color(0xFF2A1C0A);
  static const cream = Color(0xFFF6E7C1);
  static const glassFill = Color(0x94121624);
  static const navy = Color(0xFF121624);
  static const fallbackBg = Color(0xFF1B2436);
  static const entranceAsset =
      'assets/image/intro/school_entrance_nogate.webp';

  static const pillRadius = 20.0;
  static const panelRadius = 20.0;
  static const cardRadius = 12.0;

  static List<Shadow> titleGlow({double intensity = 1}) => [
        Shadow(
          color: const Color(0xFFFFB347).withValues(alpha: 0.55 * intensity),
          blurRadius: 12,
          offset: const Offset(0, 2),
        ),
        Shadow(
          color: Colors.black.withValues(alpha: 0.35 * intensity),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];
}

/// 첫 설치 온보딩: 구글 → 캐릭터 → 액자+배경 → 닉네임.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({
    super.key,
    this.testMode = false,
    this.editMode = false,
  });

  /// 개발자 계정에서 초기 온보딩 배치를 다시 확인할 때 사용한다.
  /// 저장된 프로필은 유지하고, 완료 후에는 현재 화면으로 돌아온다.
  final bool testMode;

  /// 이미 설정을 마친 사용자가 캐릭터·액자만 다시 고를 때 사용한다.
  /// 이 경우 구글 로그인 단계를 다시 보여 주지 않는다.
  final bool editMode;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

enum _SetupStep { google, character, look, nickname }

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  late _SetupStep _step;
  String _characterId = ProfileCatalog.defaultCharacterId;
  String _backgroundId = ProfileCatalog.defaultBackgroundId;
  String _frameId = ProfileCatalog.defaultFrameId;
  late final TextEditingController _nameCtrl;
  bool _busy = false;
  GoogleSignInResult? _googleFailure;
  final _composeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _step = widget.editMode || !FamilyAccessPolicy.onlineAllowed
        ? _SetupStep.character : _SetupStep.google;
    _nameCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final prefs = ref.read(sharedPreferencesProvider);
      final repo = ref.read(profileRepositoryProvider);
      setState(() {
        _characterId = repo.effectiveCharacterId;
        _backgroundId = repo.effectiveBackgroundId;
        _frameId = repo.effectiveFrameId;
        _nameCtrl.text = prefs.getString(StorageKeys.customDisplayName) ?? '';
        if (widget.editMode || !FamilyAccessPolicy.onlineAllowed || ref.read(googleAuthServiceProvider).isSignedIn) {
          _step = _SetupStep.character;
        }
      });
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  /// 진행 표시와 '뒤로'가 실제 방문 가능한 단계와 항상 같게 맞춘다.
  /// editMode에서는 구글 로그인 단계를 빼 문서화된 동작을 지킨다.
  List<_SetupStep> get _visibleSteps {
    if (widget.editMode || !FamilyAccessPolicy.onlineAllowed) {
      return const [
        _SetupStep.character,
        _SetupStep.look,
        _SetupStep.nickname,
      ];
    }
    return const [
      _SetupStep.google,
      _SetupStep.character,
      _SetupStep.look,
      _SetupStep.nickname,
    ];
  }

  String _labelForStep(_SetupStep step) {
    return switch (step) {
      _SetupStep.google =>
        GoogleAuthService.isAppleSignInAvailable ? '로그인' : '구글 로그인',
      _SetupStep.character => '캐릭터',
      _SetupStep.look => '배경·액자',
      _SetupStep.nickname => '닉네임',
    };
  }

  String get _backdropAsset {
    if (_step == _SetupStep.google || _step == _SetupStep.character) {
      return _SetupLook.entranceAsset;
    }
    final path = ProfileCatalog.backgroundById(_backgroundId)?.assetPath;
    if (path == null || path.isEmpty) return _SetupLook.entranceAsset;
    return path;
  }

  String get _characterLabel {
    return ProfileCatalog.characterById(_characterId)?.labelKo ?? '';
  }

  String get _campusThumbPath {
    return ProfileCatalog.backgroundById(_backgroundId)?.assetPath ??
        ProfileCatalog.backgrounds.first.assetPath;
  }

  Future<void> _signInGoogle() => _signInWith(
    () => ref.read(googleAuthServiceProvider).signIn(),
    apple: false,
  );

  Future<void> _signInApple() => _signInWith(
    () => ref.read(googleAuthServiceProvider).signInWithApple(),
    apple: true,
  );

  /// Google·Apple 공통 로그인 처리. 성공 뒤 흐름(프로필 복원·클라우드 동기화·아이디코드)은 같다.
  Future<void> _signInWith(
    Future<GoogleSignInResult> Function() run, {
    required bool apple,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await run();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _googleFailure = result.success || apple ? null : result;
    });
    ref.invalidate(googleAccountProvider);
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.canceled
                ? '로그인이 취소되었어요.'
                 : (apple || _showGoogleDiagnostics
                      ? (result.errorMessage ??
                          (apple ? 'Apple 로그인에 실패했어요.' : '구글 로그인에 실패했어요.'))
                      : _googleFailureSummary(result)),
          ),
        ),
      );
      return;
    }
    // 서버에 이 계정의 닉네임·프로필 모양이 있으면 먼저 기기에 적용한다
    // (아래 동기화가 빈 기기 값으로 서버 값을 건드리기 전에). 오프라인이면 그대로 진행.
    final restored = widget.testMode
        ? false
        : await ref.read(profileRepositoryProvider).restoreAfterSignIn();
    try {
      await ref.read(cloudSyncServiceProvider).onSignedIn(claimDevice: true);
      if (mounted) {
        await resolveProgressOwnerConflictIfNeeded(context, ref);
      }
      await ref.read(cloudSyncServiceProvider).ensureUserProfile();
    } catch (_) {}
    if (!mounted) return;
    if (restored) {
      context.go(AppRoutes.intro);
      return;
    }
    setState(() => _step = _SetupStep.character);
  }

  Future<void> _finish() async {
    if (_busy) return;
    final err = validateCustomDisplayName(_nameCtrl.text);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('따뜻한 닉네임을 알려 주세요 (2~16자).')));
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(profileRepositoryProvider);
    await repo.saveCharacterId(_characterId);
    await repo.saveBackgroundId(_backgroundId);
    await repo.saveFrameId(_frameId);

    String? syncErr;
    if (FamilyAccessPolicy.onlineAllowed) {
      syncErr = await ref.read(cloudSyncServiceProvider).saveCustomDisplayName(_nameCtrl.text);
    } else {
      await ref.read(sharedPreferencesProvider).setString(StorageKeys.customDisplayName, _nameCtrl.text.trim());
    }
    if (syncErr != null && mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(syncErr)));
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 50));
    final bytes = await ProfileComposerExporter.capture(_composeKey);
    if (bytes != null) await repo.saveComposedBytes(bytes);
    await repo.markSetupComplete();
    if (FamilyAccessPolicy.onlineAllowed) {
      await ref.read(cloudSyncServiceProvider).saveProfileLook();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (widget.testMode) {
      Navigator.of(context).pop();
    } else {
      context.go(AppRoutes.intro);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(googleAccountProvider);
    return Scaffold(
      backgroundColor: _SetupLook.fallbackBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: _BlurredCampusBackdrop(assetPath: _backdropAsset),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _GoldBokehPainter()),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final landscape =
                    constraints.maxWidth >= constraints.maxHeight * 1.12;
                final horizontalPad = math.min(
                  24.0,
                  constraints.maxWidth * 0.035,
                );
                final verticalPad = math.min(
                  12.0,
                  constraints.maxHeight * 0.035,
                );
                final titleSize = math.min(
                  22.0,
                  math.max(17.0, constraints.maxHeight * 0.075),
                );
                // 우측 하단 버전 라벨과 버튼이 겹치지 않도록 아래를 비워 둔다.
                final bottomReserve = math.max(
                  22.0,
                  math.min(28.0, constraints.maxHeight * 0.06),
                );
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    verticalPad,
                    horizontalPad,
                    bottomReserve,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildStepPills(),
                      SizedBox(
                        height: math.min(8.0, constraints.maxHeight * 0.022),
                      ),
                      Text(
                        _titleForStep(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _SetupLook.cream,
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          height: 1.2,
                          fontFamilyFallback: AppTypography.fontFallback,
                          shadows: _SetupLook.titleGlow(),
                        ),
                      ),
                      SizedBox(
                        height: math.min(4.0, constraints.maxHeight * 0.016),
                      ),
                      Text(
                        _subtitleForStep(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: math.min(
                            13.0,
                            math.max(10.0, constraints.maxHeight * 0.043),
                          ),
                          fontFamilyFallback: AppTypography.fontFallback,
                        ),
                      ),
                      SizedBox(
                        height: math.min(12.0, constraints.maxHeight * 0.035),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: child,
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(_step),
                            child: _buildBody(account, landscape),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: math.min(8.0, constraints.maxHeight * 0.025),
                      ),
                      _navRow(),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            right: 12,
            bottom: 8,
            child: SafeArea(
              child: IgnorePointer(
                child: Text(
                  ref.watch(installedVersionLabelProvider).value ?? '',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.45),
                    fontFamilyFallback: AppTypography.fontFallback,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepPills() {
    final steps = _visibleSteps;
    final currentIndex = steps.indexOf(_step);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _StepPill(
              index: i,
              label: _labelForStep(steps[i]),
              state: currentIndex < 0
                  ? _StepPillState.upcoming
                  : i < currentIndex
                      ? _StepPillState.completed
                      : i == currentIndex
                          ? _StepPillState.active
                          : _StepPillState.upcoming,
            ),
          ],
        ],
      ),
    );
  }

  String _titleForStep() {
    switch (_step) {
      case _SetupStep.google:
        return '어서 와요, 모페스쿨에!';
      case _SetupStep.character:
        return '나는 누가와 닮았을까?';
      case _SetupStep.look:
        return '액자와 배경을 꾸며 봐요';
      case _SetupStep.nickname:
        return '어떻게 불러 드릴까요?';
    }
  }

  String _subtitleForStep() {
    switch (_step) {
      case _SetupStep.google:
        return GoogleAuthService.isAppleSignInAvailable
            ? '로그인하면 진도와 별이 안전하게 따라와요.'
            : '구글로 로그인하면 진도와 별이 안전하게 따라와요.';
      case _SetupStep.character:
        return '왼쪽에서 내 모습을 확인하고, 오른쪽으로 밀어 친구를 골라 주세요.';
      case _SetupStep.look:
        return '옆으로 밀어 액자와 배경을 골라 보세요.';
      case _SetupStep.nickname:
        return '2~16자 닉네임. 설정에서 언제든 바꿀 수 있어요.';
    }
  }

  Widget _buildBody(GoogleAccountSnapshot? account, bool landscape) {
    switch (_step) {
      case _SetupStep.google:
        return _buildGoogleStep(account);
      case _SetupStep.character:
      case _SetupStep.look:
      case _SetupStep.nickname:
        return LayoutBuilder(
          builder: (context, constraints) {
            return _splitPreviewAndPanel(
              constraints: constraints,
              landscape: landscape,
              // 캡처는 닉네임 단계에서만 한다. AnimatedSwitcher 전환 중
              // look·nickname 미리보기가 동시에 켜져 GlobalKey가 겹치지 않게.
              capture: _step == _SetupStep.nickname,
              panel: _buildStepPanel(constraints),
            );
          },
        );
    }
  }

  /// 개발 빌드이거나 개발자 계정이면 기존 상세 진단을 그대로 보여 준다.
  bool get _showGoogleDiagnostics =>
      kDebugMode ||
      AdminConfig.isAdminFromPrefs(ref.read(sharedPreferencesProvider));

  String _googleFailureSummary(GoogleSignInResult result) {
    if (result.canceled) return '로그인이 취소되었어요.';
    if (result.errorCode == 'LOCAL_ONLY') {
      return '이 학습 모드에서는 온라인 로그인을 이용할 수 없어요.';
    }
    return '구글 로그인에 실패했어요. 네트워크 연결을 확인하고 다시 시도해 주세요.';
  }

  Widget _buildGoogleStep(GoogleAccountSnapshot? account) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: _FrostedPanel(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _SchoolCrestBadge(),
                  const SizedBox(height: 20),
                  if (account != null)
                    Text(
                      '${account.displayName}\n${account.email}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  const SizedBox(height: 22),
                  _GoldCtaButton(
                    onPressed: _busy ? null : _signInGoogle,
                    icon: Icons.login,
                    label: _busy ? '연결 중…' : '구글로 시작하기',
                  ),
                  if (GoogleAuthService.isAppleSignInAvailable) ...[
                    const SizedBox(height: 12),
                    AppleSignInButton(onPressed: _busy ? null : _signInApple),
                  ],
                   if (_googleFailure != null) ...[
                     const SizedBox(height: 18),
                     if (_showGoogleDiagnostics) ...[
                       GoogleSignInDiagnosticBody(result: _googleFailure),
                       const SizedBox(height: 8),
                       TextButton(
                         onPressed: () => GoogleSignInProbeSheet.show(
                           context,
                           result: _googleFailure,
                         ),
                         child: const Text(
                           '자세히 점검·복사',
                           style: TextStyle(color: _SetupLook.gold),
                         ),
                       ),
                     ] else
                       Text(
                         _googleFailureSummary(_googleFailure!),
                         textAlign: TextAlign.center,
                         style: const TextStyle(color: Colors.white70),
                       ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepPanel(BoxConstraints constraints) {
    return switch (_step) {
      _SetupStep.character => _buildCharacterChoices(constraints),
      _SetupStep.look => _buildLookChoices(constraints),
      _SetupStep.nickname => _buildNicknameField(),
      _SetupStep.google => const SizedBox.shrink(),
    };
  }

  Widget _splitPreviewAndPanel({
    required BoxConstraints constraints,
    required bool landscape,
    required Widget panel,
    required bool capture,
  }) {
    final wide = landscape || constraints.maxWidth >= 560;
    final preview = _heroPreview(
      maxWidth: wide
          ? math.min(230.0, constraints.maxWidth * 0.36)
          : constraints.maxWidth,
      maxHeight: wide
          ? constraints.maxHeight
          : math.min(280.0, constraints.maxHeight * 0.42),
      capture: capture,
    );
    final glass = _FrostedPanel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: panel,
      ),
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: preview.blockWidth,
            child: Center(child: preview),
          ),
          const SizedBox(width: 16),
          Expanded(child: glass),
        ],
      );
    }
    return Column(
      children: [
        SizedBox(height: preview.blockHeight, child: Center(child: preview)),
        const SizedBox(height: 12),
        Expanded(child: glass),
      ],
    );
  }

  _HeroPreview _heroPreview({
    required double maxWidth,
    required double maxHeight,
    required bool capture,
  }) {
    return _HeroPreview(
      composeKey: capture ? _composeKey : null,
      characterId: _characterId,
      backgroundId: _backgroundId,
      frameId: _frameId,
      nameLabel: _characterLabel,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  Widget _buildCharacterChoices(BoxConstraints constraints) {
    final items = ProfileCatalog.characters;
    final selectedIndex = items.indexWhere((c) => c.id == _characterId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                '캐릭터 선택',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${selectedIndex >= 0 ? selectedIndex + 1 : '-'} / ${items.length}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, gridConstraints) {
              final columns = gridConstraints.maxWidth >= 360 ? 3 : 2;
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.78,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final c = items[i];
                  final selected = c.id == _characterId;
                  return _GoldChoiceCard(
                    selected: selected,
                    label: c.labelKo,
                    onTap: () => setState(() => _characterId = c.id),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          _campusThumbPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const ColoredBox(
                            color: Color(0xFF2A3A55),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Image.asset(
                            c.assetPath,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                            errorBuilder: (_, _, _) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLookChoices(BoxConstraints constraints) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final wide = constraints.maxWidth >= 360;
    final maxH = constraints.maxHeight;
    final thumbH = (maxH * (wide ? 0.34 : 0.28)).clamp(56.0, 112.0);
    final labelH = 16.0 * textScale + 8;
    final captionH = 16.0 * textScale + 6;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _lookRow(
            title: '액자 고르기',
            items: ProfileCatalog.frames,
            selectedId: _frameId,
            isFrame: true,
            thumbH: thumbH,
            labelH: labelH,
            captionH: captionH,
          ),
          const SizedBox(height: 8),
          _lookRow(
            title: '배경 고르기',
            items: ProfileCatalog.backgrounds,
            selectedId: _backgroundId,
            isFrame: false,
            thumbH: thumbH,
            labelH: labelH,
            captionH: captionH,
          ),
        ],
      ),
    );
  }

  Widget _buildNicknameField() {
    return Center(
      child: TextField(
        controller: _nameCtrl,
        maxLength: 16,
        style: const TextStyle(
          color: Colors.white,
          fontFamilyFallback: AppTypography.fontFallback,
        ),
        cursorColor: _SetupLook.gold,
        decoration: InputDecoration(
          labelText: '닉네임',
          labelStyle: TextStyle(
            color: _SetupLook.gold.withValues(alpha: 0.85),
          ),
          filled: true,
          fillColor: const Color(0x66121624),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _SetupLook.goldBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _SetupLook.gold, width: 1.6),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          counterStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }

  /// 액자/배경 한 줄 가로 목록. 썸네일은 (배경 + 액자) 미리보기.
  Widget _lookRow({
    required String title,
    required List<ProfileAssetItem> items,
    required String selectedId,
    required bool isFrame,
    required double thumbH,
    required double labelH,
    required double captionH,
  }) {
    final currentBg =
        ProfileCatalog.backgroundById(_backgroundId) ??
        ProfileCatalog.backgrounds.first;
    final currentFrame =
        ProfileCatalog.frameById(_frameId) ?? ProfileCatalog.frames.first;
    final itemW = math.max(64.0, thumbH * 0.8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: labelH,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '$title · 옆으로 밀어 보기',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SizedBox(
          height: thumbH + captionH + 8,
          child: ListView.separated(
            key: ValueKey(isFrame ? 'look_frame_list' : 'look_background_list'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 4, top: 4, bottom: 2),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final item = items[i];
              final selected = item.id == selectedId;
              final bgPath = isFrame ? currentBg.assetPath : item.assetPath;
              final framePath = isFrame
                  ? item.assetPath
                  : currentFrame.assetPath;
              return SizedBox(
                key: ValueKey(
                  isFrame
                      ? 'look_frame_${item.id}'
                      : 'look_background_${item.id}',
                ),
                width: itemW,
                child: _GoldChoiceCard(
                  selected: selected,
                  label: item.labelKo,
                  compactLabel: true,
                  onTap: () => setState(() {
                    if (isFrame) {
                      _frameId = item.id;
                    } else {
                      _backgroundId = item.id;
                    }
                  }),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                    child: Center(
                      child: AspectRatio(
                      aspectRatio: ProfileComposer.aspectRatio,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            bgPath,
                            fit: BoxFit.cover,
                            cacheWidth: 160,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: Color(0xFF2A3A55),
                            ),
                          ),
                          Image.asset(
                            framePath,
                            fit: BoxFit.fill,
                            cacheWidth: 160,
                            errorBuilder: (_, _, _) =>
                                const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _navRow() {
    final steps = _visibleSteps;
    final idx = steps.indexOf(_step);
    final canBack = idx > 0;
    return Row(
      children: [
        if (canBack)
          TextButton(
            onPressed: _busy
                ? null
                : () {
                    setState(() {
                      _step = steps[idx - 1];
                    });
                  },
            child: const Text(
              '뒤로',
              style: TextStyle(color: Color(0xCCF6E7C1)),
            ),
          ),
        const Spacer(),
        _GoldCtaButton(
          onPressed: _busy
              ? null
              : () {
                  switch (_step) {
                    case _SetupStep.google:
                      if (ref.read(googleAuthServiceProvider).isSignedIn) {
                        setState(() => _step = _SetupStep.character);
                      } else {
                        _signInGoogle();
                      }
                    case _SetupStep.character:
                      setState(() => _step = _SetupStep.look);
                    case _SetupStep.look:
                      setState(() => _step = _SetupStep.nickname);
                    case _SetupStep.nickname:
                      _finish();
                  }
                },
          label: _step == _SetupStep.nickname
              ? (_busy ? '저장 중…' : '로비로 출발!')
              : '다음',
        ),
      ],
    );
  }
}

class _BlurredCampusBackdrop extends StatelessWidget {
  const _BlurredCampusBackdrop({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 480),
          switchInCurve: Curves.easeInOut,
          switchOutCurve: Curves.easeInOut,
          transitionBuilder: (child, anim) =>
              FadeTransition(opacity: anim, child: child),
          child: KeyedSubtree(
            key: ValueKey(assetPath),
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Transform.scale(
                scale: 1.08,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: _SetupLook.fallbackBg,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xCC0B1020),
                Color(0x99121624),
                Color(0xB3141C30),
                Color(0xE6080C18),
              ],
              stops: [0, 0.32, 0.68, 1],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: [
                Color(0x00000000),
                Color(0x99080C18),
              ],
              stops: [0.45, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _GoldBokehPainter extends CustomPainter {
  const _GoldBokehPainter();

  static const _motes = <(double, double, double, double)>[
    (0.07, 0.16, 2.4, 0.55),
    (0.16, 0.74, 1.7, 0.40),
    (0.78, 0.12, 2.2, 0.50),
    (0.92, 0.36, 1.5, 0.35),
    (0.87, 0.80, 2.6, 0.45),
    (0.11, 0.46, 1.3, 0.30),
    (0.64, 0.07, 1.6, 0.42),
    (0.41, 0.11, 1.1, 0.28),
    (0.95, 0.62, 1.4, 0.32),
    (0.04, 0.88, 1.9, 0.38),
    (0.28, 0.92, 1.2, 0.26),
    (0.54, 0.86, 1.5, 0.30),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final mote in _motes) {
      final cx = mote.$1 * size.width;
      final cy = mote.$2 * size.height;
      final r = mote.$3;
      final a = mote.$4;
      canvas.drawCircle(
        Offset(cx, cy),
        r * 3.2,
        Paint()
          ..color = _SetupLook.gold.withValues(alpha: 0.22 * a)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()..color = const Color(0xFFF8E7B0).withValues(alpha: 0.85 * a),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum _StepPillState { completed, active, upcoming }

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.index,
    required this.label,
    required this.state,
  });

  final int index;
  final String label;
  final _StepPillState state;

  @override
  Widget build(BuildContext context) {
    final active = state == _StepPillState.active;
    final completed = state == _StepPillState.completed;
    final fg = active
        ? _SetupLook.goldInk
        : completed
            ? _SetupLook.gold
            : Colors.white.withValues(alpha: 0.72);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_SetupLook.pillRadius),
        gradient: active
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_SetupLook.goldSoft, _SetupLook.goldDeep],
              )
            : null,
        color: active
            ? null
            : completed
                ? const Color(0x33E8C170)
                : Colors.white.withValues(alpha: 0.14),
        border: Border.all(
          color: active || completed
              ? _SetupLook.gold.withValues(alpha: active ? 0.95 : 0.55)
              : Colors.white.withValues(alpha: 0.18),
        ),
        boxShadow: active
            ? const [
                BoxShadow(
                  color: Color(0x66E8C170),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (completed) ...[
            const Icon(Icons.check, size: 12, color: _SetupLook.gold),
            const SizedBox(width: 4),
          ],
          Text(
            '${index + 1} $label',
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              fontFamilyFallback: AppTypography.fontFallback,
            ),
          ),
        ],
      ),
    );
  }
}

class _FrostedPanel extends StatelessWidget {
  const _FrostedPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_SetupLook.panelRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_SetupLook.panelRadius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _SetupLook.glassFill,
            borderRadius: BorderRadius.circular(_SetupLook.panelRadius),
            border: Border.all(color: _SetupLook.goldBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _HeroPreview extends StatelessWidget {
  const _HeroPreview({
    required this.characterId,
    required this.backgroundId,
    required this.frameId,
    required this.nameLabel,
    required this.maxWidth,
    required this.maxHeight,
    this.composeKey,
  });

  final GlobalKey? composeKey;
  final String characterId;
  final String backgroundId;
  final String frameId;
  final String nameLabel;
  final double maxWidth;
  final double maxHeight;

  static const _nameplateH = 30.0;
  static const _gap = 8.0;

  bool get _showNameplate => maxHeight >= 140;

  double get _portraitH {
    final reserved = _showNameplate ? _nameplateH + _gap : 0;
    final available = math.max(72.0, maxHeight - reserved);
    final byWidth = maxWidth / ProfileComposer.aspectRatio;
    return math.min(320.0, math.min(available, byWidth));
  }

  double get blockWidth =>
      math.min(maxWidth, _portraitH * ProfileComposer.aspectRatio + 16);
  double get blockHeight =>
      math.min(maxHeight, _portraitH + (_showNameplate ? _nameplateH + _gap : 0));

  @override
  Widget build(BuildContext context) {
    final h = _portraitH;
    final w = h * ProfileComposer.aspectRatio;
    final composer = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      child: ProfileComposer.fromIds(
        key: ValueKey('preview-$characterId-$backgroundId-$frameId'),
        characterId: characterId,
        backgroundId: backgroundId,
        frameId: frameId,
        borderRadius: BorderRadius.circular(10),
      ),
    );
    final framed = SizedBox(
      width: w,
      height: h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99E8C170),
              blurRadius: 26,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: composeKey == null
            ? composer
            : RepaintBoundary(key: composeKey, child: composer),
      ),
    );
    final plate = !_showNameplate || nameLabel.isEmpty
        ? null
        : Container(
            height: _nameplateH,
            constraints: BoxConstraints(maxWidth: math.max(w, 120)),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xE612121C),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _SetupLook.goldBorder),
            ),
            child: Text(
              '$nameLabel · 모페스쿨 신입생',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _SetupLook.cream,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                fontFamilyFallback: AppTypography.fontFallback,
              ),
            ),
          );
    return SizedBox(
      width: blockWidth,
      height: blockHeight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          framed,
          if (plate != null) ...[
            const SizedBox(height: _gap),
            plate,
          ],
        ],
      ),
    );
  }
}

class _SchoolCrestBadge extends StatelessWidget {
  const _SchoolCrestBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _SetupLook.gold, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66E8C170),
            blurRadius: 22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _SetupLook.entranceAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: _SetupLook.navy,
                child: Icon(
                  Icons.school_rounded,
                  size: 56,
                  color: _SetupLook.gold,
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x22000000), Color(0x66000000)],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'MORPHEUS',
                  style: TextStyle(
                    color: _SetupLook.cream.withValues(alpha: 0.95),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    shadows: _SetupLook.titleGlow(intensity: 0.8),
                    fontFamilyFallback: AppTypography.fontFallback,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldChoiceCard extends StatelessWidget {
  const _GoldChoiceCard({
    required this.selected,
    required this.label,
    required this.onTap,
    required this.child,
    this.compactLabel = false,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool compactLabel;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.04 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_SetupLook.cardRadius),
          child: Ink(
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0x33E8C170)
                  : Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(_SetupLook.cardRadius),
              border: Border.all(
                color: selected ? _SetupLook.gold : Colors.white24,
                width: selected ? 2 : 1,
              ),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x66E8C170),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(child: child),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 4,
                        right: 4,
                        bottom: compactLabel ? 4 : 7,
                        top: 2,
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? _SetupLook.gold : Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamilyFallback: AppTypography.fontFallback,
                        ),
                      ),
                    ),
                  ],
                ),
                if (selected)
                  const Positioned(
                    top: 5,
                    right: 5,
                    child: _GoldCheckBadge(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldCheckBadge extends StatelessWidget {
  const _GoldCheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: _SetupLook.gold,
        boxShadow: [
          BoxShadow(color: Color(0x88E8C170), blurRadius: 6),
        ],
      ),
      child: const Icon(Icons.check, size: 12, color: _SetupLook.goldInk),
    );
  }
}

class _GoldCtaButton extends StatelessWidget {
  const _GoldCtaButton({
    required this.label,
    this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: enabled
                ? const [
                    _SetupLook.goldSoft,
                    _SetupLook.gold,
                    _SetupLook.goldDeep,
                  ]
                : const [Color(0x66E8C170), Color(0x66D4A853)],
          ),
          boxShadow: enabled
              ? const [
                  BoxShadow(
                    color: Color(0x66E8C170),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: _SetupLook.goldInk),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      color: _SetupLook.goldInk,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      height: 1.15,
                      fontFamilyFallback: AppTypography.fontFallback,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
