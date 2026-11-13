import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:morpheusmath/features/intro/presentation/google_sign_in_probe_sheet.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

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
  _SetupStep _step = _SetupStep.google;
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
        if (widget.editMode || ref.read(googleAuthServiceProvider).isSignedIn) {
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

  Future<void> _signInGoogle() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref.read(googleAuthServiceProvider).signIn();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _googleFailure = result.success ? null : result;
    });
    ref.invalidate(googleAccountProvider);
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.errorMessage ?? '구글 로그인에 실패했어요.')),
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

    final syncErr = await ref
        .read(cloudSyncServiceProvider)
        .saveCustomDisplayName(_nameCtrl.text);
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
    await ref.read(cloudSyncServiceProvider).saveProfileLook();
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
      backgroundColor: const Color(0xFF1B2436),
      body: Stack(
        children: [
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
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    verticalPad,
                    horizontalPad,
                    math.min(10.0, constraints.maxHeight * 0.025),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _titleForStep(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(
                        height: math.min(5.0, constraints.maxHeight * 0.018),
                      ),
                      Text(
                        _subtitleForStep(),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: math.min(
                            13.0,
                            math.max(10.0, constraints.maxHeight * 0.043),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: math.min(12.0, constraints.maxHeight * 0.035),
                      ),
                      Expanded(child: _buildBody(account, landscape)),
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
                  ),
                ),
              ),
            ),
          ),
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
        return '구글로 로그인하면 진도와 별이 안전하게 따라와요.';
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
        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.school_outlined,
                  size: 72,
                  color: Colors.white70,
                ),
                const SizedBox(height: 20),
                if (account != null)
                  Text(
                    '${account.displayName}\n${account.email}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _busy ? null : _signInGoogle,
                  icon: const Icon(Icons.login),
                  label: Text(_busy ? '연결 중…' : '구글로 시작하기'),
                ),
                if (_googleFailure != null) ...[
                  const SizedBox(height: 18),
                  GoogleSignInDiagnosticBody(result: _googleFailure),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => GoogleSignInProbeSheet.show(
                      context,
                      result: _googleFailure,
                    ),
                    child: const Text('자세히 점검·복사'),
                  ),
                ],
              ],
            ),
          ),
        );
      case _SetupStep.character:
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = landscape || constraints.maxWidth >= 560;
            final preview = Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '현재 프로필',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Center(
                      child: ProfileComposer.fromIds(
                        characterId: _characterId,
                        backgroundId: _backgroundId,
                        frameId: _frameId,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ProfileCatalog.characters
                        .firstWhere((c) => c.id == _characterId)
                        .labelKo,
                    style: const TextStyle(
                      color: Colors.tealAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
            final choices = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '캐릭터 선택 · 오른쪽으로 밀어 보기',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 4),
                    itemCount: ProfileCatalog.characters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final c = ProfileCatalog.characters[i];
                      final selected = c.id == _characterId;
                      return SizedBox(
                        width: 124,
                        child: InkWell(
                          onTap: () => setState(() => _characterId = c.id),
                          borderRadius: BorderRadius.circular(12),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.tealAccent.withValues(alpha: 0.25)
                                  : Colors.white10,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? Colors.tealAccent
                                    : Colors.white24,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Image.asset(
                                      c.assetPath,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 9),
                                  child: Text(
                                    c.labelKo,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 190, child: preview),
                  const SizedBox(width: 14),
                  Expanded(child: choices),
                ],
              );
            }
            return Column(
              children: [
                SizedBox(height: 190, child: preview),
                const SizedBox(height: 14),
                Expanded(child: choices),
              ],
            );
          },
        );
      case _SetupStep.look:
        return LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1.0);
            final wide = landscape || constraints.maxWidth >= 560;
            final maxH = constraints.maxHeight;
            // 액자·배경 각각 한 줄 가로 목록 (캐릭터 고르기와 같은 방식).
            final thumbH = (maxH * (wide ? 0.27 : 0.17)).clamp(56.0, 112.0);
            final labelH = 16.0 * textScale + 8;
            final captionH = 13.0 * textScale + 6;
            final rowBlockH = labelH + thumbH + captionH + 8;
            final lookPreview = RepaintBoundary(
              key: _composeKey,
              child: ProfileComposer.fromIds(
                characterId: _characterId,
                backgroundId: _backgroundId,
                frameId: _frameId,
              ),
            );
            final rows = Column(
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
            );
            if (wide) {
              final previewW = math.min(
                220.0,
                math.min(constraints.maxWidth * 0.34, maxH * 2 / 3),
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: previewW,
                    child: Center(child: lookPreview),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: SingleChildScrollView(child: rows)),
                ],
              );
            }
            // 미리보기는 남는 높이만큼. 아주 작은 화면이면 최소 크기를 두고 세로 스크롤.
            const minPreviewH = 110.0;
            final previewH = math.min(
              260.0,
              math.max(minPreviewH, maxH - rowBlockH * 2 - 8 - 8),
            );
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: previewH,
                    child: Center(child: lookPreview),
                  ),
                  const SizedBox(height: 8),
                  rows,
                ],
              ),
            );
          },
        );
      case _SetupStep.nickname:
        return LayoutBuilder(
          builder: (context, constraints) {
            final preview = RepaintBoundary(
              key: _composeKey,
              child: ProfileComposer.fromIds(
                characterId: _characterId,
                backgroundId: _backgroundId,
                frameId: _frameId,
              ),
            );
            final field = TextField(
              controller: _nameCtrl,
              maxLength: 16,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: '닉네임',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            if (landscape || constraints.maxWidth >= 560) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: math.min(210.0, constraints.maxWidth * 0.32),
                    height: math.min(220.0, constraints.maxHeight * 0.82),
                    child: Center(child: preview),
                  ),
                  const SizedBox(width: 20),
                  Expanded(child: field),
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 170, child: Center(child: preview)),
                  const SizedBox(height: 10),
                  field,
                ],
              ),
            );
          },
        );
    }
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
            padding: const EdgeInsets.only(right: 4),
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
                child: InkWell(
                  onTap: () => setState(() {
                    if (isFrame) {
                      _frameId = item.id;
                    } else {
                      _backgroundId = item.id;
                    }
                  }),
                  borderRadius: BorderRadius.circular(10),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.tealAccent.withValues(alpha: 0.25)
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? Colors.tealAccent : Colors.white24,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
                      child: Column(
                        children: [
                          SizedBox(
                            height: thumbH,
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
                                      errorBuilder: (_, _, _) =>
                                          const ColoredBox(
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
                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.labelKo,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.tealAccent
                                        : Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
    final canBack = _step != _SetupStep.google;
    return Row(
      children: [
        if (canBack)
          TextButton(
            onPressed: _busy
                ? null
                : () {
                    setState(() {
                      _step = switch (_step) {
                        _SetupStep.character => _SetupStep.google,
                        _SetupStep.look => _SetupStep.character,
                        _SetupStep.nickname => _SetupStep.look,
                        _SetupStep.google => _SetupStep.google,
                      };
                    });
                  },
            child: const Text('뒤로', style: TextStyle(color: Colors.white70)),
          ),
        const Spacer(),
        FilledButton(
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
          child: Text(
            _step == _SetupStep.nickname ? (_busy ? '저장 중…' : '로비로 출발!') : '다음',
          ),
        ),
      ],
    );
  }
}
