/// ① 지도 찍기·탐험 (재사용 표준 모듈).
///
/// 지도 위 표시(ㄱ·ㄴ·ㄷ…)를 눌러 설명에 맞는 곳을 찾는다.
/// - 표시의 이름(라벨)은 맞히기 전에는 보이지 않는다(정답 노출 금지).
/// - 틀리면 감점 없이 도움말을 보여 주고 다시 찾게 한다.
/// - 맞히면 칭찬·설명과 함께 그 자리 이름이 나타난다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_art.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_webp_slot.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_common.dart';

const _letters = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅅ', 'ㅇ'];

class ElemSocMapTapBoard extends StatefulWidget {
  const ElemSocMapTapBoard({super.key, required this.spec, required this.accent, this.onFinished, this.onExit, this.onSpeak});

  final ElemSocMapTapSpec spec;
  final int accent;
  final ElemSocFinished? onFinished;
  final VoidCallback? onExit;
  final ElemSocSpeak? onSpeak;

  @override
  State<ElemSocMapTapBoard> createState() => _ElemSocMapTapBoardState();
}

class _ElemSocMapTapBoardState extends State<ElemSocMapTapBoard> {

  void _say(String text, {bool narrator = false}) =>
      widget.onSpeak?.call(text, narrator: narrator);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say('${widget.spec.intro} ${_t.prompt}');
    });
  }

  var _task = 0;
  var _mistakes = 0;
  final _found = <String>{};
  String? _wrong;
  var _solved = false;
  var _done = false;

  ElemSocMapTask get _t => widget.spec.tasks[_task];

  void _tap(ElemSocMapMarker m) {
    if (_solved || _done) return;
    setState(() {
      if (m.id == _t.answer) {
        _solved = true;
        _wrong = null;
        _found.add(m.id);
      } else {
        _wrong = m.id;
        _mistakes++;
      }
    });
    if (_solved) {
      _say(_t.feedback, narrator: true);
    } else if (_wrong != null) {
      _say('다른 곳을 찾아볼까요? ${_t.hint}', narrator: true);
    }
  }

  void _next() {
    if (_task + 1 >= widget.spec.tasks.length) {
      setState(() => _done = true);
      widget.onFinished?.call(elemSocStarsForMistakes(_mistakes));
      _say('탐험 성공! 모든 곳을 찾았어요. ${widget.spec.wrapUp}', narrator: true);
      return;
    }
    setState(() {
      _task++;
      _solved = false;
      _wrong = null;
    });
    _say(_t.prompt);
  }

  void _retry() {
    setState(() {
      _task = 0;
      _mistakes = 0;
      _found.clear();
      _wrong = null;
      _solved = false;
      _done = false;
    });
    _say('${widget.spec.intro} ${_t.prompt}');
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return StudySplit(
      left: _map(spec),
      right: StudyTextPane.right(
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElemSocMission(title: spec.title, text: spec.intro, accent: widget.accent),
              const SizedBox(height: 10),
              if (_done)
                ElemSocResultPanel(
                  title: '탐험 성공! 모든 곳을 찾았어요',
                  message: spec.wrapUp,
                  stars: elemSocStarsForMistakes(_mistakes),
                  accent: widget.accent,
                  onRetry: _retry,
                  onDone: widget.onExit ?? () => Navigator.of(context).maybePop(),
                )
              else ...[
                Text('찾기 ${_task + 1} / ${spec.tasks.length}',
                    key: const ValueKey('elem-soc-map-progress'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: StudyColors.inkSoft)),
                const SizedBox(height: 6),
                ElemSocPanel(
                  child: ElemSocBody(_t.prompt, bold: true, size: 19, key: const ValueKey('elem-soc-map-prompt')),
                ),
                const SizedBox(height: 10),
                if (_solved)
                  ElemSocFeedback(key: const ValueKey('elem-soc-map-good'), tone: ElemSocFeedbackTone.good, text: _t.feedback)
                else if (_wrong != null)
                  ElemSocFeedback(
                    key: const ValueKey('elem-soc-map-hint'),
                    tone: ElemSocFeedbackTone.hint,
                    title: '다른 곳을 찾아볼까요?',
                    text: _t.hint,
                  )
                else
                  const ElemSocBody('지도에서 알맞은 표시를 눌러 봐요.', size: 15, color: StudyColors.inkSoft),
                if (_solved) ...[
                  const SizedBox(height: 10),
                  ElemSocButton(
                    key: const ValueKey('elem-soc-map-next'),
                    label: _task + 1 >= spec.tasks.length ? '탐험 마치기' : '다음 장소 찾기',
                    leading: '▶',
                    accent: widget.accent,
                    onTap: _next,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _map(ElemSocMapTapSpec spec) {
    return ClipRRect(
      key: const ValueKey('elem-soc-map'),
      borderRadius: BorderRadius.circular(20),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          final d = (h < 220 || w < 260) ? 36.0 : 44.0;
          return Stack(
            children: [
              Positioned.fill(
                child: ElemSocialWebpOr(
                  slotId: spec.slotId,
                  fallback: CustomPaint(painter: ElemSocMapPainter(spec.scene)),
                ),
              ),
              for (var i = 0; i < spec.markers.length; i++) ..._marker(spec.markers[i], i, w, h, d),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _marker(ElemSocMapMarker m, int i, double w, double h, double d) {
    final found = _found.contains(m.id);
    final wrong = _wrong == m.id;
    final left = (m.x * w - d / 2).clamp(0.0, w - d);
    final top = (m.y * h - d / 2).clamp(0.0, h - d);
    final fill = found ? ElemSocColors.goodInk : (wrong ? ElemSocColors.badInk : ElemSocColors.fill(widget.accent));
    return [
      Positioned(
        left: left,
        top: top,
        width: d,
        height: d,
        child: Semantics(
          button: true,
          label: '표시 ${_letters[i % _letters.length]}',
          child: Material(
            color: fill,
            shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 3)),
            elevation: 3,
            child: InkWell(
              key: ValueKey('elem-soc-map-marker-${m.id}'),
              customBorder: const CircleBorder(),
              onTap: () => _tap(m),
              child: Center(
                child: Text(
                  found ? '✓' : _letters[i % _letters.length],
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(color: studyOnFill(fill), fontSize: d * 0.42, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ),
      ),
      if (found)
        Positioned(
          left: (m.x * w - 60).clamp(0.0, (w - 120).clamp(0.0, w)),
          top: (top + d + 2).clamp(0.0, (h - 26).clamp(0.0, h)),
          width: 120,
          child: IgnorePointer(
            child: Center(
              child: Container(
                key: ValueKey('elem-soc-map-label-${m.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  m.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: StudyColors.ink),
                ),
              ),
            ),
          ),
        ),
    ];
  }
}
