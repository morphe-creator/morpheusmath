import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1.dart';
import 'package:morpheusmath/features/entrance_exam/data/horong_story_scene_unlocks.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode2.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode2_script.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_scene_gate.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_daily_mission_box_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_owl_badge.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_progress_store.dart';

/// 호롱 스토리 화면 전용 배경음(스토리 화면에서만 루프).
abstract final class HorongStoryBgm {
  static const asset = 'assets/sound/horong_story_bgm.mp3';
}

/// 호롱 이야기 읽기 화면. [episodeNumber] 1(기본)은 1화, 2는 2화이다.
/// 삽화 위에 짧은 묶음을 얹는 동화책·비주얼노벨 읽기 화면.
///
/// 2화는 1화를 끝까지 읽어야 열린다(개발자 계정은 바로 열림).
///
/// 배경 그림이 바뀌는 지점마다 호롱의 구슬 1개로 다음 장면을 연다(첫 장면은 무료,
/// 한 번 연 장면은 다시 볼 때 무료).
class EntranceStoryEpisode1Screen extends ConsumerStatefulWidget {
  const EntranceStoryEpisode1Screen({super.key, this.episodeNumber = 1});

  /// 1 또는 2.
  final int episodeNumber;

  @override
  ConsumerState<EntranceStoryEpisode1Screen> createState() =>
      _EntranceStoryEpisode1ScreenState();
}

class _EntranceStoryEpisode1ScreenState
    extends ConsumerState<EntranceStoryEpisode1Screen>
    with SingleTickerProviderStateMixin {
  static const _panelFill = Color(0xE0241810);
  static const _cream = Color(0xFFF6E8D0);
  static const _creamSoft = Color(0xFFDCCBB0);
  static const _gold = Color(0xFFC49646);
  static const _goldDeep = Color(0xFF8C6A2E);
  static const _artToggleDuration = Duration(milliseconds: 200);

  bool get _isEp2 => widget.episodeNumber == 2;

  String get _storyId =>
      _isEp2 ? horongStoryEpisode2StoryId : horongStoryEpisode1StoryId;

  String get _beatKey => _isEp2
      ? StorageKeys.horongStoryEpisode2Beat
      : StorageKeys.horongStoryEpisode1Beat;

  HorongStorySceneArt _artOf(String id) => _isEp2
      ? horongStoryEpisode2SceneArtById(id)
      : horongStorySceneArtById(id);

  late final List<HorongStoryBeat> _beats = _isEp2
      ? buildHorongStoryEpisode2Beats()
      : buildHorongStoryEpisode1Beats();
  late final List<HorongStorySceneSegment> _segments =
      horongStorySceneSegments(_beats);
  var _index = 0;

  /// 지금 열지 묻는 장면 번호(없으면 null).
  int? _gateSegment;
  var _unlocking = false;

  /// 1화에서 2화로 넘어가는 중이면 앱 기본 배경음으로 되돌리지 않는다.
  var _handoff = false;
  var _visibleChars = 0;
  var _typed = false;
  var _artOnly = false;
  var _restored = false;
  late final SharedPreferences _prefs;
  late final AnimationController _typeWriter;

  HorongStoryBeat get _beat => _beats[_index.clamp(0, _beats.length - 1)];

  bool get _isLast => _index >= _beats.length - 1;

  int _segmentOf(int beat) => horongStorySegmentIndexOfBeat(_segments, beat);

  bool _isSegmentOpen(int segment) => ref
      .read(horongStorySceneUnlockControllerProvider)
      .isOpen(_storyId, segment);

  /// 다음 묶음으로 넘어가면 아직 열지 않은 새 장면에 들어가는지.
  bool get _nextNeedsUnlock {
    if (_isLast) return false;
    final next = _segmentOf(_index + 1);
    return next != _segmentOf(_index) && !_isSegmentOpen(next);
  }

  @override
  void initState() {
    super.initState();
    _prefs = ref.read(sharedPreferencesProvider);
    _typeWriter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _typeWriter.addListener(_onTypeTick);
    _typeWriter.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _visibleChars = _beat.typableLength;
          _typed = true;
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
    Future.microtask(() {
      if (mounted) _syncStoryBgm();
    });
  }

  @override
  void dispose() {
    _typeWriter.removeListener(_onTypeTick);
    _typeWriter.dispose();
    _saveBeat();
    if (!_handoff) _restoreAppBgm();
    super.dispose();
  }

  /// 스토리 전용 배경음을 설정(켜기/끄기·볼륨)에 맞춰 루프한다.
  void _syncStoryBgm() {
    try {
      final sound = ref.read(quizSoundServiceProvider);
      unawaited(sound.setBackgroundVolume(ref.read(backgroundMusicVolumeProvider)));
      if (ref.read(backgroundMusicEnabledProvider)) {
        unawaited(sound.startBackground(asset: HorongStoryBgm.asset));
      } else {
        unawaited(sound.stopBackground());
      }
    } catch (e) {
      debugPrint('EntranceStoryEpisode1Screen._syncStoryBgm skipped: $e');
    }
  }

  /// 화면을 떠나면 앱 기본 배경음으로 되돌린다.
  void _restoreAppBgm() {
    try {
      final sound = ref.read(quizSoundServiceProvider);
      if (ref.read(backgroundMusicEnabledProvider)) {
        unawaited(sound.startBackground());
      } else {
        unawaited(sound.stopBackground());
      }
    } catch (_) {}
  }

  void _onTypeTick() {
    if (!mounted) return;
    final total = _beat.typableLength;
    final n = (_typeWriter.value * total).round().clamp(0, total);
    setState(() {
      _visibleChars = n;
      if (_typeWriter.isCompleted) {
        _typed = true;
      }
    });
  }

  void _restore() {
    if (!mounted || _restored) return;
    _restored = true;
    final saved = _prefs.getInt(_beatKey);
    // 아직 열지 않은 장면 안에 저장돼 있으면 열린 곳까지만 이어 본다.
    final reachable = horongStoryLastReachableBeat(_segments, _isSegmentOpen);
    final raw = saved == null ? null : math.min(saved, reachable);
    if (raw != null && raw > 0 && raw < _beats.length) {
      setState(() {
        _index = raw;
        _typed = true;
        _visibleChars = _beat.typableLength;
      });
      return;
    }
    _startTyping();
  }

  void _saveBeat() {
    unawaited(_prefs.setInt(_beatKey, _index));
  }

  void _startTyping({bool instantly = false}) {
    _typeWriter.stop();
    final total = _beat.typableLength;
    if (instantly || horongStoryInstantTyping || total == 0) {
      _typeWriter.value = 1;
      setState(() {
        _visibleChars = total;
        _typed = true;
      });
      return;
    }
    setState(() {
      _visibleChars = 0;
      _typed = false;
    });
    _typeWriter.duration = Duration(
      milliseconds: (total * 26).clamp(280, 7000),
    );
    _typeWriter.forward(from: 0);
  }

  void _showAll() {
    _typeWriter.stop();
    _typeWriter.value = 1;
    setState(() {
      _visibleChars = _beat.typableLength;
      _typed = true;
    });
  }

  void _goTo(int index, {required bool type}) {
    final next = index.clamp(0, _beats.length - 1);
    setState(() {
      _index = next;
      _artOnly = false;
    });
    _saveBeat();
    _startTyping(instantly: !type);
  }

  void _onAdvance() {
    if (!_typed) {
      _showAll();
      return;
    }
    if (_isLast) {
      unawaited(_finishStory());
      return;
    }
    if (_nextNeedsUnlock) {
      if (ref.read(horongOrbAdminBypassProvider)) {
        unawaited(_unlockNextAsAdmin(_segmentOf(_index + 1)));
        return;
      }
      setState(() => _gateSegment = _segmentOf(_index + 1));
      return;
    }
    _goTo(_index + 1, type: true);
  }

  /// 끝까지 읽었다고 기록한다. 1화는 이어서 2화로, 2화는 화면을 닫는다.
  Future<void> _finishStory() async {
    _saveBeat();
    await MemoryProgressStore(_prefs).markCompleted(
      _storyId,
      beatIndex: _index,
    );
    if (!mounted) return;
    if (!_isEp2) {
      _handoff = true;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const EntranceStoryEpisode1Screen(episodeNumber: 2),
        ),
      );
      return;
    }
    Navigator.of(context).maybePop();
  }

  /// 개발자 계정은 해금 카드 없이 바로 다음 장면으로 넘어간다(구슬은 쓰지 않음).
  Future<void> _unlockNextAsAdmin(int segment) async {
    if (_unlocking) return;
    setState(() => _unlocking = true);
    final result = await ref
        .read(horongStorySceneUnlockControllerProvider.notifier)
        .unlockWithOrb(_storyId, segment);
    if (!mounted) return;
    setState(() => _unlocking = false);
    if (result == HorongStorySceneUnlockResult.notEnoughOrbs) {
      setState(() => _gateSegment = segment);
      return;
    }
    _goTo(_segments[segment].startBeat, type: true);
  }

  void _closeGate() {
    if (_gateSegment == null) return;
    setState(() => _gateSegment = null);
  }

  Future<void> _unlockGate() async {
    final segment = _gateSegment;
    if (segment == null || _unlocking) return;
    setState(() => _unlocking = true);
    final result = await ref
        .read(horongStorySceneUnlockControllerProvider.notifier)
        .unlockWithOrb(_storyId, segment);
    if (!mounted) return;
    setState(() => _unlocking = false);
    if (result == HorongStorySceneUnlockResult.notEnoughOrbs) {
      // 잔액이 바뀌어 부족 안내 카드로 다시 그려진다.
      return;
    }
    setState(() => _gateSegment = null);
    _goTo(_segments[segment].startBeat, type: true);
  }

  Future<void> _openMissionBox() async {
    await openHorongDailyMissionBox(context);
  }

  void _onPrevious() {
    if (_index <= 0) return;
    _goTo(_index - 1, type: false);
  }

  void _enterArtOnly() {
    if (_artOnly) return;
    setState(() => _artOnly = true);
  }

  void _exitArtOnly() {
    if (!_artOnly) return;
    setState(() => _artOnly = false);
  }

  double _bodySize(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wideTablet = size.width >= 840 && size.width > size.height;
    return wideTablet ? 24 : 19;
  }

  bool _useSidePanel(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= 800 && size.width > size.height;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(backgroundMusicEnabledProvider, (prev, next) {
      _syncStoryBgm();
    });
    ref.listen<double>(backgroundMusicVolumeProvider, (prev, next) {
      unawaited(ref.read(quizSoundServiceProvider).setBackgroundVolume(next));
    });
    final entranceOpen = ref
        .watch(entranceExamControllerProvider)
        .storyEpisode1Unlocked;
    final unlocked = _isEp2
        ? (ref.watch(horongOrbAdminBypassProvider) ||
              MemoryProgressStore(_prefs)
                  .of(horongStoryEpisode1StoryId)
                  .completed)
        : entranceOpen;
    ref.watch(horongStorySceneUnlockControllerProvider);
    return Scaffold(
      backgroundColor: const Color(0xFF1A120C),
      body: unlocked ? _buildReader(context) : _buildLocked(context),
    );
  }

  Widget _buildLocked(BuildContext context) {
    final art = _artOf(_isEp2 ? 'scene01_study_daydream' : 'scene01_intro');
    final side = _useSidePanel(context);
    final panel = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: _panelShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HorongOwlBadge(size: 64),
            const SizedBox(height: 16),
            Text(
              _isEp2
                  ? '아직 이야기 2화가 열리지 않았어. 1화를 끝까지 읽으면 열어 줄게.'
                  : '아직 이야기 1화가 열리지 않았어. 입학 진단을 한 과목만 끝내면 열어 줄게.',
              style: TextStyle(
                color: _cream,
                height: 1.7,
                fontSize: _bodySize(context),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: _goldButtonStyle(),
                child: const Text('닫기'),
              ),
            ),
          ],
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        _SceneBackdrop(art: art),
        SafeArea(
          child: Stack(
            children: [
              _backButton(),
              if (side)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: panel,
                  ),
                )
              else
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: panel,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReader(BuildContext context) {
    final art = _artOf(_beat.sceneId);
    final side = _useSidePanel(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: _artOnly
              ? _artToggleDuration
              : const Duration(milliseconds: 380),
          child: KeyedSubtree(
            key: ValueKey<String>(
              '${_beat.sceneId}-${_artOnly ? 'contain' : 'cover'}',
            ),
            child: _SceneBackdrop(art: art, contain: _artOnly),
          ),
        ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: _artToggleDuration,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              );
            },
            child: _artOnly
                ? GestureDetector(
                    key: const Key('horong-art-only'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _exitArtOnly,
                    child: const SizedBox.expand(),
                  )
                : SafeArea(
                    key: const ValueKey<String>('horong-reader-chrome'),
                    child: side
                        ? _wideLayout(context)
                        : _narrowLayout(context),
                  ),
          ),
        ),
        if (_artOnly) SafeArea(child: _backButton()),
        if (_gateSegment != null) Positioned.fill(child: _gateOverlay(context)),
      ],
    );
  }

  Widget _gateOverlay(BuildContext context) {
    final balance = ref.watch(horongOrbControllerProvider).balance;
    const cost = HorongOrbCosts.storyScene;
    final enough = balance >= cost;
    final segment = _gateSegment ?? 0;
    final body = _bodySize(context);
    return Stack(
      key: const Key('horong-story-gate'),
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _unlocking ? null : _closeGate,
          child: const ColoredBox(color: Color(0xB3000000)),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9EC),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFD4BE91),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HorongOwlBadge(size: 54),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    enough ? '다음 장면 열기' : '구슬이 조금 모자라요',
                                    style: TextStyle(
                                      color: const Color(0xFF2F2A21),
                                      fontWeight: FontWeight.w900,
                                      fontSize: body * 0.95,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    enough
                                        ? '여기서부터 새로운 장면이야. 호롱의 구슬 1개로 다음 이야기를 열어 볼래?'
                                        : '호롱의 구슬이 부족해요. 오늘의 미션에서 모아 오면 다음 장면을 열 수 있어요!',
                                    key: Key(
                                      enough
                                          ? 'horong-story-gate-ask'
                                          : 'horong-story-gate-short',
                                    ),
                                    style: TextStyle(
                                      color: const Color(0xFF4A4234),
                                      height: 1.55,
                                      fontSize: body * 0.74,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4EAD6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const HorongOrbDot(size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${segment + 1}번째 장면 · 호롱의 구슬 $cost개',
                                        style: const TextStyle(
                                          color: Color(0xFF2F2A21),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '지금 가진 구슬 $balance개',
                                  key: const Key('horong-story-gate-balance'),
                                  style: TextStyle(
                                    color: enough
                                        ? const Color(0xFF665D4D)
                                        : const Color(0xFFB04A2E),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  '한 번 연 장면은 언제든 다시 무료로 볼 수 있어요.',
                                  style: TextStyle(
                                    color: Color(0xFF8A7F6B),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                key: const Key('horong-story-gate-later'),
                                onPressed: _unlocking ? null : _closeGate,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF665D4D),
                                  side: const BorderSide(
                                    color: Color(0xFFD4BE91),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                child: Text(enough ? '나중에' : '닫기'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: enough
                                  ? FilledButton(
                                      key: const Key('horong-story-gate-unlock'),
                                      onPressed: _unlocking ? null : _unlockGate,
                                      style: _goldButtonStyle(),
                                      child: Text('구슬 $cost개로 열기'),
                                    )
                                  : FilledButton(
                                      key: const Key(
                                        'horong-story-gate-mission',
                                      ),
                                      onPressed: _openMissionBox,
                                      style: _goldButtonStyle(),
                                      child: const Text('오늘의 미션함 가기'),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _wideLayout(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final panelWidth = math.max(360.0, width * 0.38);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            key: const Key('horong-art-surface'),
            behavior: HitTestBehavior.translucent,
            onTap: _enterArtOnly,
          ),
        ),
        _backButton(),
        _artHintButton(alignment: Alignment.bottomLeft),
        Positioned(
          top: 8,
          right: 16,
          bottom: 12,
          width: panelWidth,
          child: _storyPanel(context),
        ),
      ],
    );
  }

  Widget _narrowLayout(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final panelHeight = math.min(height * 0.52, math.max(280.0, height * 0.44));
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  key: const Key('horong-art-surface'),
                  behavior: HitTestBehavior.translucent,
                  onTap: _enterArtOnly,
                ),
              ),
              _backButton(),
              _artHintButton(alignment: Alignment.bottomRight),
            ],
          ),
        ),
        SizedBox(
          height: panelHeight,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: _storyPanel(context),
          ),
        ),
      ],
    );
  }

  Widget _artHintButton({required Alignment alignment}) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: Material(
          color: const Color(0x66000000),
          shape: const CircleBorder(),
          child: IconButton(
            key: const Key('horong-art-hint'),
            tooltip: '그림만 보기',
            visualDensity: VisualDensity.compact,
            onPressed: _enterArtOnly,
            icon: const Icon(
              Icons.fullscreen_rounded,
              color: _creamSoft,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  Widget _storyPanel(BuildContext context) {
    final body = _bodySize(context);
    final titleSize = body + 2;
    final headingSize = body + 8;
    return _panelShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  horongStoryKeepWords(
                    _isEp2 ? horongStoryEpisode2.title : horongStoryEpisode1.title,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _cream,
                    fontWeight: FontWeight.w800,
                    fontSize: titleSize,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _OrbChip(
                balance: ref.watch(horongOrbControllerProvider).balance,
                fontSize: body * 0.68,
                adminFree: ref.watch(horongOrbAdminBypassProvider),
              ),
              const SizedBox(width: 8),
              Text(
                '${_index + 1} / ${_beats.length}',
                style: TextStyle(
                  color: _creamSoft,
                  fontSize: body * 0.7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: (_index + 1) / _beats.length,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              color: _gold,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _onAdvance,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 8),
                child: _beatBody(
                  context,
                  bodySize: body,
                  headingSize: headingSize,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _index > 0 ? _onPrevious : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF3E3228),
                    disabledBackgroundColor: const Color(0xFF2A221C),
                    disabledForegroundColor: _creamSoft.withValues(alpha: 0.35),
                    foregroundColor: _creamSoft,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: body * 0.85,
                    ),
                  ),
                  child: const Text('이전'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _onAdvance,
                  style: _goldButtonStyle(fontSize: body * 0.85),
                  child: Text(
                    _isLast && _typed
                        ? (_isEp2 ? '닫기' : '2화 보기')
                        : (_typed &&
                                _nextNeedsUnlock &&
                                !ref.watch(horongOrbAdminBypassProvider)
                            ? '다음 장면 열기'
                            : '다음'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _beatBody(
    BuildContext context, {
    required double bodySize,
    required double headingSize,
  }) {
    var remaining = _visibleChars;
    final children = <Widget>[];

    final heading = _beat.chapterHeading;
    if (heading != null && heading.isNotEmpty) {
      final shown = remaining <= 0 && !_typed
          ? ''
          : heading.substring(0, math.min(remaining, heading.length));
      remaining -= heading.length;
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 22, top: 8),
          child: Text(
            horongStoryKeepWords(shown),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _gold,
              fontWeight: FontWeight.w800,
              fontSize: headingSize,
              height: 1.45,
            ),
          ),
        ),
      );
    }

    for (final line in _beat.lines) {
      if (remaining <= 0 && !_typed) {
        break;
      }
      final shown = remaining >= line.text.length
          ? line.text
          : line.text.substring(0, math.max(0, remaining));
      remaining -= line.text.length;
      children.add(
        _StyledLine(
          kind: line.kind,
          text: shown,
          bodySize: bodySize,
          cream: _cream,
          creamSoft: _creamSoft,
          gold: _gold,
        ),
      );
    }

    if (children.isEmpty) {
      return const SizedBox(height: 24);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _backButton() {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 0, 0),
        child: Material(
          color: const Color(0x99000000),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: '닫기',
            onPressed: () {
              _saveBeat();
              Navigator.of(context).maybePop();
            },
            icon: const Icon(Icons.arrow_back_rounded, color: _cream),
          ),
        ),
      ),
    );
  }

  Widget _panelShell({required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _panelFill,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _goldDeep.withValues(alpha: 0.45)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
        child: child,
      ),
    );
  }

  ButtonStyle _goldButtonStyle({double fontSize = 16}) {
    return FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: const Color(0xFF2A1A0C),
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: fontSize),
    );
  }
}

class _SceneBackdrop extends StatelessWidget {
  const _SceneBackdrop({required this.art, this.contain = false});

  final HorongStorySceneArt art;
  final bool contain;

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            art.fallbackColor,
            Color.lerp(art.fallbackColor, const Color(0xFF1A120C), 0.45)!,
          ],
        ),
      ),
    );
    if (!art.hasAsset || horongStoryInstantTyping) {
      return KeyedSubtree(
        key: Key(contain ? 'horong-art-contain' : 'horong-art-cover'),
        child: fallback,
      );
    }
    final cover = Image.asset(
      art.assetPath!,
      fit: BoxFit.cover,
      alignment: const Alignment(-0.35, 0),
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stack) => fallback,
    );
    if (!contain) {
      return Stack(
        key: const Key('horong-art-cover'),
        fit: StackFit.expand,
        children: [
          fallback,
          cover,
        ],
      );
    }
    return Stack(
      key: const Key('horong-art-contain'),
      fit: StackFit.expand,
      children: [
        fallback,
        cover,
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: const ColoredBox(color: Color(0x99000000)),
          ),
        ),
        Image.asset(
          art.assetPath!,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stack) => fallback,
        ),
      ],
    );
  }
}

/// 호롱의 구슬 모양 점(미션함 구슬 막대와 같은 색).
class HorongOrbDot extends StatelessWidget {
  const HorongOrbDot({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFBFE6FF),
            Color(0xFF6AA8E8),
            Color(0xFF3A5FA8),
          ],
          stops: [0, 0.3, 0.6, 1],
        ),
      ),
    );
  }
}

/// 읽기 패널 위쪽의 보유 구슬 표시.
class _OrbChip extends StatelessWidget {
  const _OrbChip({
    required this.balance,
    required this.fontSize,
    this.adminFree = false,
  });

  final int balance;
  final double fontSize;
  final bool adminFree;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: adminFree
          ? '호롱의 구슬 $balance개 · 개발자 계정은 구슬 없이 장면을 열 수 있어요'
          : '호롱의 구슬 $balance개 · 새 장면마다 1개',
      child: DecoratedBox(
        key: const Key('horong-story-orb-chip'),
        decoration: BoxDecoration(
          color: const Color(0x331B2033),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0x88E7B65A)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 3, 10, 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HorongOrbDot(size: fontSize + 2),
              const SizedBox(width: 5),
              Text(
                adminFree ? '구슬 $balance · 개발자 무료' : '구슬 $balance',
                style: TextStyle(
                  color: const Color(0xFFF6EED4),
                  fontWeight: FontWeight.w800,
                  fontSize: fontSize,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StyledLine extends StatelessWidget {
  const _StyledLine({
    required this.kind,
    required this.text,
    required this.bodySize,
    required this.cream,
    required this.creamSoft,
    required this.gold,
  });

  final HorongStoryLineKind kind;
  final String text;
  final double bodySize;
  final Color cream;
  final Color creamSoft;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    final isSound = kind == HorongStoryLineKind.sound;
    final isThought = kind == HorongStoryLineKind.thought;
    final isAside = kind == HorongStoryLineKind.aside;
    final isDialogue = kind == HorongStoryLineKind.dialogue;
    final color = (isThought || isAside) ? creamSoft : (isSound ? gold : cream);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDialogue || isThought ? 10 : 0,
        isSound ? 10 : 0,
        isDialogue || isThought ? 4 : 0,
        isSound ? 12 : 16,
      ),
      child: Text(
        horongStoryKeepWords(text),
        textAlign: isSound ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          color: color,
          fontSize: isSound
              ? bodySize + 6
              : (isAside ? bodySize * 0.92 : bodySize),
          height: isSound ? 1.35 : 1.9,
          fontWeight: isSound ? FontWeight.w800 : FontWeight.w500,
          fontStyle: (isThought || isAside)
              ? FontStyle.italic
              : FontStyle.normal,
        ),
      ),
    );
  }
}
