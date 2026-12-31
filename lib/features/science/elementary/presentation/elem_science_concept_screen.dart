/// 개념 탐색: 일상 장면 그림 + 호롱이의 짧은 대화 + 핵심 정리.
/// 화면이 넘어갈 때마다 자동으로 읽어 준다.
///
/// 과목 공용 학습 템플릿([StudyShell])을 쓴다: 위 막대의 설정(⚙️)에서
/// 글씨 크기·음향을 조절하고, 오른쪽 글 칸은 아래 내용이 있으면 ▼로 알려 준다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_hidden_object.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';

class ElemScienceConceptScreen extends ConsumerStatefulWidget {
  const ElemScienceConceptScreen({
    super.key,
    required this.unit,
    this.onFinished,
    this.layout = StudyTemplateLayout.lowerGrades,
  });

  final ElemScienceUnit unit;

  /// 공용 학습 템플릿 배치. 초1·초2는 저학년 배치, 초3부터는
  /// `StudyTemplateLayout.forGrade(grade)`를 넘긴다.
  final StudyTemplateLayout layout;

  /// 마지막 장에서 「미니게임 하러 가기」를 누르면 부른다.
  final VoidCallback? onFinished;

  @override
  ConsumerState<ElemScienceConceptScreen> createState() => _ElemScienceConceptScreenState();
}

class _ElemScienceConceptScreenState extends ConsumerState<ElemScienceConceptScreen> with ElemSciSpeech {
  var _index = 0;
  var _huntPhase = 0;
  var _huntIndex = 0;
  List<ElemScienceStep> get _huntSteps => widget.unit.steps
      .where((step) => !step.showLabels && elemSciHiddenObjectFor(step.id) != null)
      .toList(growable: false);
  ElemScienceStep get _huntStep => _huntSteps[_huntIndex];

  String get _huntPrompt {
    final name = elemSciHiddenObjectFor(_huntStep.id)!.name;
    return '그럼 재미 삼아 숨겨진 물건을 찾아볼까?! 이번엔 그림 속 $name 찾기야!';
  }

  void _finishLesson() {
    stopSpeech();
    if (_huntSteps.isEmpty) {
      widget.onFinished?.call();
      return;
    }
    setState(() { _huntPhase = 1; _huntIndex = 0; });
    sayAfterFrame(_huntPrompt);
  }

  void _leaveHunt() {
    stopSpeech();
    widget.onFinished?.call();
  }

  void _nextHunt() {
    stopSpeech();
    if (_huntIndex + 1 >= _huntSteps.length) {
      _leaveHunt();
      return;
    }
    setState(() { _huntIndex++; _huntPhase = 1; });
    sayAfterFrame(_huntPrompt);
  }

  ElemScienceStep get _step => widget.unit.steps[_index];
  Color get _accent => Color(widget.unit.accent);
  bool get _last => _index == widget.unit.steps.length - 1;

  @override
  void initState() {
    super.initState();
    sayAfterFrame(_step.spokenText);
  }

  @override
  void dispose() {
    disposeSpeech();
    super.dispose();
  }

  void _go(int delta) {
    final next = (_index + delta).clamp(0, widget.unit.steps.length - 1);
    if (next == _index) return;
    stopSpeech();
    setState(() => _index = next);
    sayAfterFrame(_step.spokenText);
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    final step = _huntPhase == 0 ? _step : _huntStep;
    return StudyShell(
      layout: widget.layout,
      background: ElemSciColors.paper,
      title: '${widget.unit.number}단원 개념 탐색',
      subtitle: widget.unit.title,
      accent: _accent,
      // 과학 크롬의 고대비 단추 규칙(elemSciButtonFill/elemSciOnFill)을 그대로 쓴다.
      replayFill: elemSciButtonFill(_accent),
      backKey: const ValueKey('elem-sci-back'),
      replayKey: const ValueKey('elem-sci-replay'),
      onReplay: () => unawaited(say(_huntPhase == 0 ? step.spokenText : _huntPrompt, force: true)),
      header: _dots(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        // 가로 화면: 왼쪽 장면 그림 / 오른쪽 호롱이 설명 + 핵심 + 이전·다음.
        child: StudySplit(
          left: _sceneSide(step),
          right: _huntPhase == 0 ? _talkSide(step) : _huntTalk(),
        ),
      ),
    );
  }

  Widget _switcher({required Widget child}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(anim),
          child: child,
        ),
      ),
      child: child,
    );
  }

  /// 왼쪽: 장면 번호 배지 + 일상 장면 그림 카드.
  Widget _sceneSide(ElemScienceStep step) {
    final hidden = _huntPhase == 2 && !step.showLabels ? elemSciHiddenObjectFor(step.id) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ElemSciBadge(
            key: const ValueKey('elem-sci-concept-badge'),
            label: _huntPhase == 0 ? '${widget.unit.emoji} 장면 ${_index + 1} / ${widget.unit.steps.length}' : '🔎 숨은 물건 찾기 ${_huntIndex + 1} / ${_huntSteps.length}',
            color: _accent,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _switcher(
            // 개념 장면은 단원별 실제 WebP 그림을 먼저 쓰고, 파일이 없을 때만 기존 그림으로 돌아가요.
            // 이름표(showLabels)가 필요한 장면은 그림 위 글자가 중요하므로 기존 그림을 그대로 써요.
            child: step.showLabels
                ? ElemSciArtView(key: ValueKey('art-${step.id}'), art: step.art, showLabels: true)
                : hidden != null
                ? ElemSciHiddenObjectPanel(
                    key: ValueKey('hunt-${step.id}'),
                    asset: hidden.asset,
                    targetName: hidden.name,
                    target: hidden.target,
                    fallback: ElemSciArtView(art: step.art),
                    correctSound: () => ref.read(quizSoundServiceProvider).playCorrect(),
                  )
                : ElemSciWebpOr(
                    key: ValueKey('art-${step.id}'),
                    slotId: step.id,
                    fit: BoxFit.contain,
                    fallback: ElemSciArtView(art: step.art),
                  ),
          ),
        ),
      ],
    );
  }

  /// 오른쪽: 호롱이 대화·핵심 정리(스크롤 + ▼ 안내) 아래에 이전/다음 단추.
  Widget _talkSide(ElemScienceStep step) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _switcher(
            // 설정의 글씨 크기는 글 칸(호롱이 대화·핵심 정리)에만 적용한다. 그림·단추는 그대로.
            child: StudyTextPane.right(
              key: ValueKey(step.id),
              child: StudyScrollPane(child: _talk(step)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _nav(),
      ],
    );
  }

  Widget _nav() {
    return Row(
      children: [
        ElemSciBigButton(
          key: const ValueKey('elem-sci-concept-prev'),
          label: '이전',
          icon: Icons.chevron_left_rounded,
          color: const Color(0xFF8D8A94),
          onPressed: _index == 0 ? null : () => _go(-1),
        ),
        const SizedBox(width: 8),
        // 좁은 세로 화면에서도 넘치지 않게, 자리가 모자랄 때만 오른쪽 단추를 살짝 줄인다.
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: _last
                  ? ElemSciBigButton(
                      key: const ValueKey('elem-sci-concept-finish'),
                      label: _huntSteps.isEmpty ? '미니게임 하러 가기' : '학습 마치기',
                      icon: Icons.sports_esports_rounded,
                      color: _accent,
                      onPressed: _finishLesson,
                    )
                  : ElemSciBigButton(
                      key: const ValueKey('elem-sci-concept-next'),
                      label: '다음',
                      icon: Icons.chevron_right_rounded,
                      color: _accent,
                      onPressed: () => _go(1),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _huntTalk() {
    final name = elemSciHiddenObjectFor(_huntStep.id)!.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: StudyTextPane.right(
            child: StudyScrollPane(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('학습 끝! 그림 놀이', style: TextStyle(color: _accent,
                    fontSize: 24, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  ElemSciBubble(
                    child: Text(_huntPrompt,
                      key: const ValueKey('elem-sci-hunt-invitation'),
                      style: const TextStyle(color: ElemSciColors.ink, fontSize: 21,
                        height: 1.4, fontWeight: FontWeight.w700)),
                  ),
                  if (_huntPhase == 2)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text('그림을 잘 살펴보고 $name 위치를 눌러 봐!',
                        style: const TextStyle(color: ElemSciColors.ink, fontSize: 18))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 4,
          children: [
            ElemSciBigButton(
              key: const ValueKey('elem-sci-hunt-decline'),
              label: '그냥 넘어갈래',
              icon: Icons.skip_next_rounded,
              color: const Color(0xFF8D8A94),
              onPressed: _leaveHunt,
            ),
            ElemSciBigButton(
              key: ValueKey(_huntPhase == 1 ? 'elem-sci-hunt-start' : 'elem-sci-hunt-continue'),
              label: _huntPhase == 1 ? '찾아볼래!' : '다음으로',
              icon: _huntPhase == 1 ? Icons.search_rounded : Icons.chevron_right_rounded,
              color: _accent,
              onPressed: _huntPhase == 1 ? () => setState(() => _huntPhase = 2) : _nextHunt,
            ),
          ],
        ),
      ],
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < widget.unit.steps.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == _index ? 26 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: i <= _index ? _accent : const Color(0xFFE0DCD4),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
      ],
    );
  }

  Widget _talk(ElemScienceStep step) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          step.title,
          key: const ValueKey('elem-sci-concept-title'),
          style: TextStyle(color: _accent, fontSize: 26, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        ElemSciBubble(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in step.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(
                    line,
                    style: const TextStyle(color: ElemSciColors.ink, fontSize: 21, height: 1.4, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ElemSciPop(
          key: ValueKey('point-${step.id}'),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFB300), width: 2.5),
            ),
            child: Row(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    step.point,
                    style: const TextStyle(color: Color(0xFF5D4037), fontSize: 20, fontWeight: FontWeight.w900, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
