import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_owl_badge.dart';

/// 호롱 이야기 1화. 삽화 위에 짧은 묶음을 얹는 동화책·비주얼노벨 읽기 화면.
class EntranceStoryEpisode1Screen extends ConsumerStatefulWidget {
  const EntranceStoryEpisode1Screen({super.key});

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

  final _beats = buildHorongStoryEpisode1Beats();
  var _index = 0;
  var _visibleChars = 0;
  var _typed = false;
  var _artOnly = false;
  var _restored = false;
  late final SharedPreferences _prefs;
  late final AnimationController _typeWriter;

  HorongStoryBeat get _beat => _beats[_index.clamp(0, _beats.length - 1)];

  bool get _isLast => _index >= _beats.length - 1;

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
  }

  @override
  void dispose() {
    _typeWriter.removeListener(_onTypeTick);
    _typeWriter.dispose();
    _saveBeat();
    super.dispose();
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
    final raw = _prefs.getInt(StorageKeys.horongStoryEpisode1Beat);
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
    unawaited(_prefs.setInt(StorageKeys.horongStoryEpisode1Beat, _index));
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
      _saveBeat();
      Navigator.of(context).maybePop();
      return;
    }
    _goTo(_index + 1, type: true);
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
    final unlocked = ref
        .watch(entranceExamControllerProvider)
        .storyEpisode1Unlocked;
    return Scaffold(
      backgroundColor: const Color(0xFF1A120C),
      body: unlocked ? _buildReader(context) : _buildLocked(context),
    );
  }

  Widget _buildLocked(BuildContext context) {
    final art = horongStorySceneArtById('scene01_intro');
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
              '아직 이야기 1화가 열리지 않았어. 입학 진단을 한 과목만 끝내면 열어 줄게.',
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
    final art = horongStorySceneArtById(_beat.sceneId);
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
                  horongStoryKeepWords(horongStoryEpisode1.title),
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
                  child: Text(_isLast && _typed ? '닫기' : '다음'),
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
