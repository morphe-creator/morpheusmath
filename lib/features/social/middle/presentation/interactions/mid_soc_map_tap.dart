/// ① 지도 찍기·탐험 (재사용 표준 모듈).
///
/// 지도 위 표시(ㄱ·ㄴ·ㄷ…)를 눌러 설명에 맞는 곳을 찾는다.
/// - 표시의 이름(라벨)은 맞히기 전에는 보이지 않는다(정답 노출 금지).
/// - 틀리면 감점 없이 도움말을 보여 주고 다시 찾게 한다.
/// - 맞히면 칭찬·설명과 함께 그 자리 이름이 나타난다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_art.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_webp_slot.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_common.dart';

const _letters = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅅ', 'ㅇ'];

class MidSocMapTapBoard extends StatefulWidget {
  const MidSocMapTapBoard({super.key, required this.spec, required this.accent, this.onFinished, this.onExit});

  final MidSocMapTapSpec spec;
  final int accent;
  final MidSocFinished? onFinished;
  final VoidCallback? onExit;

  @override
  State<MidSocMapTapBoard> createState() => _MidSocMapTapBoardState();
}

class _MidSocMapTapBoardState extends State<MidSocMapTapBoard> {
  var _task = 0;
  var _mistakes = 0;
  final _found = <String>{};
  String? _wrong;
  var _solved = false;
  var _done = false;

  MidSocMapTask get _t => widget.spec.tasks[_task];

  void _tap(MidSocMapMarker m) {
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
  }

  void _next() {
    if (_task + 1 >= widget.spec.tasks.length) {
      setState(() => _done = true);
      widget.onFinished?.call(midSocStarsForMistakes(_mistakes));
      return;
    }
    setState(() {
      _task++;
      _solved = false;
      _wrong = null;
    });
  }

  void _retry() => setState(() {
    _task = 0;
    _mistakes = 0;
    _found.clear();
    _wrong = null;
    _solved = false;
    _done = false;
  });

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return StudySplit(
      left: LayoutBuilder(
        builder: (context, c) {
          // 지도는 그림 비율 그대로(표시점 좌표가 어긋나지 않게), 아래 '찾은 곳' 띠와 함께 가운데 정렬.
          final aspect = mapAspect(spec.scene);
          // 아래 띠 높이(44) + 간격(10)을 정확히 비워 둬 어떤 화면에서도 넘치지 않게.
          const reserve = 54.0;
          var h = (c.maxHeight - reserve).clamp(0.0, double.infinity);
          var w = h * aspect;
          if (w > c.maxWidth) {
            w = c.maxWidth;
            h = w / aspect;
          }
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: w, height: h, child: _map(spec)),
              const SizedBox(height: 10),
              _foundStrip(spec),
            ],
          );
        },
      ),
      right: StudyTextPane.right(
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MidSocMission(title: spec.title, text: spec.intro, accent: widget.accent),
              const SizedBox(height: 10),
              if (_done)
                MidSocResultPanel(
                  title: '탐험 성공! 모든 곳을 찾았어요',
                  message: spec.wrapUp,
                  stars: midSocStarsForMistakes(_mistakes),
                  accent: widget.accent,
                  onRetry: _retry,
                  onDone: widget.onExit ?? () => Navigator.of(context).maybePop(),
                )
              else ...[
                Text(
                  '찾기 ${_task + 1} / ${spec.tasks.length}',
                  key: const ValueKey('mid-soc-map-progress'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: StudyColors.inkSoft),
                ),
                const SizedBox(height: 6),
                MidSocPanel(
                  child: MidSocBody(_t.prompt, bold: true, size: 19, key: const ValueKey('mid-soc-map-prompt')),
                ),
                const SizedBox(height: 10),
                if (_solved)
                  MidSocFeedback(
                    key: const ValueKey('mid-soc-map-good'),
                    tone: MidSocFeedbackTone.good,
                    text: _t.feedback,
                  )
                else if (_wrong != null)
                  MidSocFeedback(
                    key: const ValueKey('mid-soc-map-hint'),
                    tone: MidSocFeedbackTone.hint,
                    title: '다른 곳을 찾아볼까요?',
                    text: _t.hint,
                  )
                else
                  const MidSocBody('지도에서 알맞은 표시를 눌러 봐요.', size: 15, color: StudyColors.inkSoft),
                if (_solved) ...[
                  const SizedBox(height: 10),
                  MidSocButton(
                    key: const ValueKey('mid-soc-map-next'),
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

  /// 지도 아래 '찾은 곳' 띠: 표시 글자와, 찾은 곳만 이름을 보여 줘요(정답 노출 없음).
  Widget _foundStrip(MidSocMapTapSpec spec) {
    return Container(
      key: const ValueKey('mid-soc-map-found'),
      width: double.infinity,
      height: 44,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3DED3)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Text(
              '찾은 곳 ${_found.length}/${spec.tasks.length}',
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: StudyColors.inkSoft),
            ),
            for (var i = 0; i < spec.markers.length; i++)
              if (_found.contains(spec.markers[i].id))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: MidSocColors.goodInk, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    '${_letters[i % _letters.length]} ${spec.markers[i].label}',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ),
          ].expand((w) => [w, const SizedBox(width: 8)]).toList(),
        ),
      ),
    );
  }

  /// 지도 그림(WebP)의 가로:세로 비율. 표시점 좌표(0~1)는 이 비율 상자 기준이에요.
  static double mapAspect(MidSocScene scene) => scene == MidSocScene.koreaMap ? 0.7 : 1.6;

  Widget _map(MidSocMapTapSpec spec) {
    return Center(
      child: SizedBox.expand(
        child: ClipRRect(
          key: const ValueKey('mid-soc-map'),
          borderRadius: BorderRadius.circular(20),
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final h = c.maxHeight;
              final d = (h < 220 || w < 260) ? 30.0 : (h < 300 ? 34.0 : (h < 450 ? 38.0 : 44.0));
              return Stack(
                children: [
                  Positioned.fill(
                    child: MidSocialWebpOr(
                      slotId: spec.slotId,
                      fit: BoxFit.fill,
                      fallback: CustomPaint(painter: MidSocMapPainter(spec.scene)),
                    ),
                  ),
                  for (var i = 0; i < spec.markers.length; i++) ..._marker(spec.markers[i], i, w, h, d),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _marker(MidSocMapMarker m, int i, double w, double h, double d) {
    final found = _found.contains(m.id);
    final wrong = _wrong == m.id;
    final left = (m.x * w - d / 2).clamp(0.0, w - d);
    final top = (m.y * h - d / 2).clamp(0.0, h - d);
    final fill = found ? MidSocColors.goodInk : (wrong ? MidSocColors.badInk : MidSocColors.fill(widget.accent));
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
              key: ValueKey('mid-soc-map-marker-${m.id}'),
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
                key: ValueKey('mid-soc-map-label-${m.id}'),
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
