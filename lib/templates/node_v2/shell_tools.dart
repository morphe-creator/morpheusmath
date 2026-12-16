// ════════════════════════════════════════════════════════════════════
//  앱 셸 도구
//   · SoundToggles : 신규 중·고등 과목은 읽어주기(TTS) 없이 배경음악(BGM) · 효과음(SFX)만 따로 켜고 끈다.
//   · ScratchScope / ScratchPad : 하단 「연습장」 버튼으로 왼쪽 자료 패널을 손글씨 필기판으로 바꿨다 되돌린다.
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_pen_menu.dart';
import 'node_common.dart';

/// BGM · 효과음 설정. 앱에서는 고등 선택과학 홈이 앱 설정(배경음 · 효과음)과 연결한다
/// (`app/high_sci_v2_sound.dart` — 값을 앱 설정에서 읽어 오고, 누르면 [onBgm] · [onSfx] 로 저장 · 재생 반영).
class SoundPrefs {
  static final bgm = ValueNotifier<bool>(true);
  static final sfx = ValueNotifier<bool>(true);

  /// 토글을 눌렀을 때 앱 설정에 반영(없으면 화면 안 상태만 바뀐다)
  static ValueChanged<bool>? onBgm;
  static ValueChanged<bool>? onSfx;
}

class SoundToggles extends StatelessWidget {
  const SoundToggles({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _toggle(
        const ValueKey('bgmToggle'),
        SoundPrefs.bgm,
        Icons.music_note_rounded,
        Icons.music_off_rounded,
      ),
      SizedBox(width: u(6)),
      _toggle(
        const ValueKey('sfxToggle'),
        SoundPrefs.sfx,
        Icons.graphic_eq_rounded,
        Icons.volume_off_rounded,
      ),
    ],
  );

  Widget _toggle(Key key, ValueNotifier<bool> v, IconData on, IconData off) =>
      ValueListenableBuilder<bool>(
        valueListenable: v,
        builder: (c, isOn, _) => GestureDetector(
          key: key,
          onTap: () {
            v.value = !v.value;
            (identical(v, SoundPrefs.bgm) ? SoundPrefs.onBgm : SoundPrefs.onSfx)
                ?.call(v.value);
          },
          child: Container(
            width: u(40),
            height: u(40),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOn
                  ? accentOf(c).withValues(alpha: .12)
                  : const Color(0xFFF1EFF0),
              border: Border.all(
                color: isOn ? accentOf(c) : const Color(0xFFD9CFCF),
                width: 2,
              ),
            ),
            child: Icon(
              isOn ? on : off,
              size: u(22),
              color: isOn ? accentOf(c) : kGrey,
            ),
          ),
        ),
      );
}

/// 화면 하나(노드)마다 연습장 켜짐 상태를 따로 가진다.
class ScratchScope extends StatefulWidget {
  const ScratchScope({
    super.key,
    required this.child,
    this.initiallyOn = false,
  });
  final Widget child;
  final bool initiallyOn;
  static ValueNotifier<bool>? of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<_ScratchInherited>()?.on;
  @override
  State<ScratchScope> createState() => _ScratchScopeState();
}

class _ScratchScopeState extends State<ScratchScope> {
  late final on = ValueNotifier<bool>(widget.initiallyOn);
  final ink = _ScratchInk();
  @override
  void dispose() {
    on.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ScratchInherited(on: on, ink: ink, child: widget.child);
}

class _ScratchInherited extends InheritedWidget {
  const _ScratchInherited({
    required this.on,
    required this.ink,
    required super.child,
  });
  final ValueNotifier<bool> on;
  final _ScratchInk ink;
  @override
  bool updateShouldNotify(_ScratchInherited old) => old.on != on;
}

/// 손글씨 필기판: 모눈 종이 + 손가락 필기 + 지우기 + 자료로 돌아가기
class ScratchPad extends StatefulWidget {
  const ScratchPad({super.key});
  @override
  State<ScratchPad> createState() => _ScratchPadState();
}

typedef _ScratchStroke = ({StudyPen pen, List<Offset> points});

class _ScratchInk {
  StudyPen pen = StudyPen.black;
  final strokes = <_ScratchStroke>[];
}

class _ScratchPadState extends State<ScratchPad> {
  _ScratchInk get ink =>
      context.getInheritedWidgetOfExactType<_ScratchInherited>()?.ink ?? _local;
  final _local = _ScratchInk();

  @override
  Widget build(BuildContext context) {
    final accent = accentOf(context);
    return Container(
      key: const ValueKey('scratchPad'),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFA),
        borderRadius: BorderRadius.circular(u(18)),
        border: Border.all(color: accent, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(u(16)),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: u(12),
                vertical: u(compact ? 3 : 6),
              ),
              color: accent.withValues(alpha: .08),
              child: LayoutBuilder(
                builder: (context, limits) {
                  final showTitle = limits.maxWidth >= 220;
                  final toolWidth = (limits.maxWidth / 3).clamp(0.0, 44.0);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (showTitle)
                        Expanded(
                          child: Text(
                            '연습장',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      SizedBox(
                        width: toolWidth,
                        child: StudyPenMenu(
                          key: const ValueKey('scratchPen'),
                          value: ink.pen,
                          onChanged: (value) => setState(() => ink.pen = value),
                        ),
                      ),
                      SizedBox(
                        width: toolWidth,
                        child: _tool(
                          const ValueKey('scratchClear'),
                          Icons.delete_sweep_rounded,
                          '지우기',
                          () => setState(ink.strokes.clear),
                        ),
                      ),
                      SizedBox(
                        width: toolWidth,
                        child: _tool(
                          const ValueKey('scratchBack'),
                          Icons.insert_chart_outlined_rounded,
                          '자료 보기',
                          () => ScratchScope.of(context)?.value = false,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Expanded(
              child: GestureDetector(
                key: const ValueKey('scratchCanvas'),
                onTapUp: (d) => setState(
                  () => ink.strokes.add((
                    pen: ink.pen,
                    points: [d.localPosition],
                  )),
                ),
                onPanStart: (d) => setState(
                  () => ink.strokes.add((
                    pen: ink.pen,
                    points: [d.localPosition],
                  )),
                ),
                onPanUpdate: (d) {
                  if (ink.strokes.isNotEmpty)
                    setState(
                      () => ink.strokes.last.points.add(d.localPosition),
                    );
                },
                child: CustomPaint(
                  painter: _InkPainter(ink.strokes),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tool(Key key, IconData icon, String label, VoidCallback action) =>
      IconButton(
        key: key,
        tooltip: label,
        constraints: const BoxConstraints(minHeight: 36),
        padding: EdgeInsets.zero,
        onPressed: action,
        icon: Icon(icon, size: 18, color: kInk),
      );
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes);
  final List<_ScratchStroke> strokes;
  @override
  void paint(Canvas c, Size s) {
    final grid = Paint()
      ..color = const Color(0xFFEDE6DF)
      ..strokeWidth = 1;
    final step = u(28);
    for (var x = step; x < s.width; x += step) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), grid);
    }
    for (var y = step; y < s.height; y += step) {
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    final ink = Paint()
      ..strokeWidth = u(3)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      final st = stroke.points;
      ink.color = stroke.pen.ink;
      if (st.length == 1) {
        c.drawCircle(st.first, u(1.6), ink..style = PaintingStyle.fill);
        ink.style = PaintingStyle.stroke;
        continue;
      }
      final p = Path()..moveTo(st.first.dx, st.first.dy);
      for (final o in st.skip(1)) {
        p.lineTo(o.dx, o.dy);
      }
      c.drawPath(p, ink);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}
