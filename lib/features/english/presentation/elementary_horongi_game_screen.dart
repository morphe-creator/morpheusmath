import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/quiz_sound_service.dart';
import '../../../core/services/word_tts_service.dart';

/// Optional practice after a stage; nothing here affects the lesson result.
class ElementaryHorongiGameScreen extends ConsumerStatefulWidget {
  const ElementaryHorongiGameScreen({required this.grade, super.key})
    : assert(grade >= 1 && grade <= 6);

  final int grade;

  static const portrait = 'assets/english_reading/game_horongi.webp';

  @override
  ConsumerState<ElementaryHorongiGameScreen> createState() =>
      _ElementaryHorongiGameScreenState();
}

class _ElementaryHorongiGameScreenState
    extends ConsumerState<ElementaryHorongiGameScreen> {
  static const _paper = Color(0xFFFFFBF1);
  static const _note = Color(0xFFF5F0E1);
  static const _ink = Color(0xFF243449);
  static const _muted = Color(0xFF4F5D54);
  static const _accent = Color(0xFF2F583C);
  static const _line = Color(0xFFD4C9AF);
  static const _instructions = 'Find Horongi. Tap him three times!';
  static const _spots = [
    _HidingSpot(.25, .36, 'tree', '나무', Icons.park_rounded),
    _HidingSpot(.75, .46, 'bush', '덤불', Icons.grass_rounded),
    _HidingSpot(.48, .73, 'rock', '바위', Icons.terrain_rounded),
    _HidingSpot(.80, .75, 'log', '통나무', Icons.forest_rounded),
    _HidingSpot(.22, .69, 'flowers', '꽃밭', Icons.local_florist_rounded),
  ];
  static const _routes = [
    [0, 1, 2],
    [1, 0, 2],
    [2, 1, 3],
    [1, 4, 0],
    [3, 4, 1],
    [4, 2, 3],
  ];

  int _hits = 0;
  int _attempt = 0;
  bool _slow = false;
  bool _sound = true;
  bool _speaking = false;
  WordTtsService? _tts;
  String? _foundLine;

  bool get _done => _hits == 3;
  _HidingSpot get _spot => _spots[_routes[widget.grade - 1][_hits]];
  bool get _reduced =>
      _slow ||
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  Future<void> _readDirections() async {
    if (_speaking) return;
    setState(() => _speaking = true);
    final voice = _tts ?? ref.read<WordTtsService>(wordTtsServiceProvider);
    _tts = voice;
    try {
      await voice.speakEnglish(_instructions);
    } catch (_) {
      // The same directions stay visible when no system English voice exists.
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _stopSpeech() async {
    try {
      await _tts?.stop();
    } catch (_) {
      // Some platforms do not offer speech.
    }
  }

  @override
  void dispose() {
    unawaited(_stopSpeech());
    super.dispose();
  }

  void _hit(int round) {
    if (_done || round != _hits) return;
    final spot = _spot;
    setState(() {
      _foundLine = spot.english == 'flowers'
          ? 'You found me behind the flowers!'
          : 'You found me behind the ${spot.english}!';
      _hits += 1;
    });
    if (_sound) {
      final effects = ref.read(quizSoundServiceProvider);
      unawaited(_done ? effects.playCorrect() : effects.playStarTap());
    }
  }

  void _reset() {
    setState(() {
      _hits = 0;
      _attempt += 1;
      _foundLine = null;
    });
  }

  Widget _board() => LayoutBuilder(
    builder: (context, box) {
      const targetSize = 80.0;
      final currentRound = _hits;
      final currentSpot = _done ? null : _spot;
      return Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _GardenPainter())),
          for (final spot in _spots)
            if (spot != currentSpot)
              Positioned(
                left: box.maxWidth * spot.x - 32,
                top: box.maxHeight * spot.y - 8,
                child: ExcludeSemantics(child: spot.art),
              ),
          if (currentSpot != null)
            Positioned(
              left: box.maxWidth * currentSpot.x - targetSize / 2,
              top: box.maxHeight * currentSpot.y - 49,
              width: targetSize,
              height: targetSize,
              child: Semantics(
                button: true,
                label: '호롱이 찾기: ${currentSpot.korean} 뒤',
                child: InkResponse(
                  key: const ValueKey('horongi-target'),
                  onTap: () => _hit(currentRound),
                  radius: 36,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.hardEdge,
                    children: [
                      TweenAnimationBuilder<double>(
                        key: ValueKey('peek-$_attempt-$currentRound'),
                        duration: _reduced
                            ? Duration.zero
                            : Duration(milliseconds: 480 - widget.grade * 45),
                        curve: Curves.easeOutCubic,
                        tween: Tween<double>(begin: _reduced ? 0 : 24, end: 0),
                        builder: (context, offset, child) =>
                            Transform.translate(
                              offset: Offset(0, offset),
                              child: child,
                            ),
                        child: const _Portrait(),
                      ),
                      Positioned(top: 41, child: currentSpot.art),
                    ],
                  ),
                ),
              ),
            ),
          if (_done)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xEDF7F9EE),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          duration: _reduced
                              ? Duration.zero
                              : const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          tween: Tween<double>(
                            begin: _reduced ? 1 : .7,
                            end: 1,
                          ),
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: const _Portrait(),
                        ),
                        const Text(
                          'You found me three times!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _ink,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          '호롱이를 세 번 찾았어요!',
                          style: TextStyle(color: _ink),
                        ),
                        TextButton(
                          key: const ValueKey('horongi-reset'),
                          onPressed: _reset,
                          style: TextButton.styleFrom(foregroundColor: _accent),
                          child: const Text('Play again · 다시 하기'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _missionHeader() => Container(
    key: const ValueKey('horongi-mission-header'),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    decoration: const BoxDecoration(
      color: _note,
      border: Border(bottom: BorderSide(color: _line)),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            '호롱이가 보이면 눌러요. 세 번 찾으면 성공!',
            style: TextStyle(
              color: _ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          liveRegion: true,
          label: '세 번 중 $_hits번 찾았어요.',
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var step = 0; step < 3; step++)
                  Icon(
                    step < _hits
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 15,
                    color: const Color(0xFF8B600F),
                  ),
                const SizedBox(width: 5),
                Text(
                  '$_hits / 3',
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        title: const Text('호롱이 숨바꼭질'),
        foregroundColor: _ink,
        iconTheme: const IconThemeData(color: _ink),
        titleTextStyle:
            (Theme.of(context).appBarTheme.titleTextStyle ??
                    Theme.of(context).textTheme.titleLarge ??
                    const TextStyle(fontSize: 20))
                .copyWith(color: _ink),
        backgroundColor: _paper,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: LayoutBuilder(
              builder: (context, box) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _missionHeader(),
                  Flexible(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      shrinkWrap: true,
                      children: [
                        const Text(
                          _instructions,
                          style: TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            key: const ValueKey('horongi-directions-tts'),
                            onPressed: _speaking ? null : _readDirections,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _accent,
                              disabledForegroundColor: _muted,
                              side: const BorderSide(color: _accent),
                            ),
                            icon: const Icon(Icons.volume_up_rounded),
                            label: Text(
                              _speaking ? '영어 안내 듣는 중' : 'Listen · 영어 안내 듣기',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            height: (box.maxHeight - 112)
                                .clamp(160.0, 270.0)
                                .toDouble(),
                            child: _board(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _foundLine ?? 'Take your time. · 천천히 찾아도 괜찮아요.',
                          style: const TextStyle(color: _muted, height: 1.4),
                        ),
                        SwitchListTile(
                          key: const ValueKey('horongi-motion'),
                          value: _reduced,
                          onChanged:
                              MediaQuery.disableAnimationsOf(context) ||
                                  MediaQuery.accessibleNavigationOf(context)
                              ? null
                              : (value) => setState(() => _slow = value),
                          title: const Text(
                            '움직임 줄이기',
                            style: TextStyle(color: _ink),
                          ),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                        SwitchListTile(
                          key: const ValueKey('horongi-sound'),
                          value: _sound,
                          onChanged: (value) => setState(() => _sound = value),
                          title: const Text(
                            '찾기 효과음',
                            style: TextStyle(color: _ink),
                          ),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ],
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

class _Portrait extends StatelessWidget {
  const _Portrait();

  @override
  Widget build(BuildContext context) => Image.asset(
    ElementaryHorongiGameScreen.portrait,
    height: 61,
    width: 61,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const Icon(
      Icons.emoji_nature_rounded,
      size: 53,
      color: Color(0xFF5F5137),
    ),
  );
}

class _HidingSpot {
  const _HidingSpot(this.x, this.y, this.english, this.korean, this.icon);
  final double x, y;
  final String english, korean;
  final IconData icon;

  Widget get art => Container(
    height: 34,
    width: 64,
    decoration: BoxDecoration(
      color: const Color(0xFFD3DEC2),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFF83986C)),
    ),
    child: Icon(icon, size: 26, color: const Color(0xFF516E45)),
  );
}

class _GardenPainter extends CustomPainter {
  const _GardenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEDF5ED), Color(0xFFE1EACB)],
        ).createShader(bounds),
    );
    final path = Path()
      ..moveTo(-20, size.height * .73)
      ..quadraticBezierTo(
        size.width * .36,
        size.height * .88,
        size.width + 22,
        size.height * .46,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF6EBD5)
        ..strokeWidth = 28
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_GardenPainter oldDelegate) => false;
}
