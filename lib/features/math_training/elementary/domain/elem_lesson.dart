/// 칠판형 스텝 개념 수업의 자료 구조.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_solve_aid.dart';

/// 트리 하나의 스텝 수업.
class ElemLessonPlan {
  const ElemLessonPlan({
    required this.unitId,
    required this.treeId,
    required this.title,
    required this.steps,
    this.supplements = const [],
    this.supplementAfter,
  });

  final String unitId;
  final String treeId;
  final String title;
  final List<ElemConceptStep> steps;

  /// 본편 옆에 붙는 보충학습 페이지. 본편 [steps]·화면 수에는 넣지 않는다.
  final List<ElemConceptStep> supplements;

  /// 본편 Step 번호(인트로를 뺀 1부터)부터 「보충학습」 단추를 보여 준다. 없으면 마지막 Step.
  final int? supplementAfter;

  bool get hasSupplement => supplements.isNotEmpty;

  /// 본편·보충 어딘가에 소수로 입력하는 물음이 있으면 개념 숫자판에 소수점 키를 둔다.
  /// (물음마다 켜고 끄면 「이번 답은 소수」라는 힌트가 되므로 트리 단위로 정한다.)
  bool get usesDecimalKey => [...steps, ...supplements].any((s) => s.beats.any((b) {
        final p = b.prompt;
        return p != null && !p.isChoice && !p.isFraction && p.answer.contains('.');
      }));

  /// 검사·목록용 화면. 한 스텝이 한 장이고, 모두 같은 [lessonPlan]을 가리킨다.
  List<ElemScreen> toScreens() => [
        for (final step in steps)
          ElemScreen(
            title: step.title,
            lines: [
              for (final beat in step.beats)
                if (beat.speech.isNotEmpty) ElemLine(beat.student ? ElemLineKind.student : ElemLineKind.teacher, beat.speech),
            ],
            figure: step.beats.map((b) => b.figure).whereType<ElemFigure>().firstOrNull,
            figures: [for (final b in step.beats) ?b.figure],
            figureOpen: true,
            lessonPlan: this,
          ),
      ];
}

/// 하단 Step 하나에 해당하는 수업 단위.
class ElemConceptStep {
  const ElemConceptStep({
    required this.title,
    required this.beats,
    this.type = 'dialogue',
    this.fields = const {},
  });

  final String title;
  final List<ElemStepBeat> beats;

  /// 페이지 형식 이름(`ElemPageTypes`). 모르는 값이면 화면에서 dialogue 로 그린다.
  final String type;

  /// 형식 전용 내용. 예: 인트로의 `question`, `unitTitle`.
  final Map<String, String> fields;

  bool get isIntro => type == 'intro';

  bool get isSupplement => type == 'supplement';
}

/// 다음 버튼을 한 번 누를 때 보여 주는 한 장면(대사·칠판·입력).
class ElemStepBeat {
  const ElemStepBeat({
    this.speech = '',
    this.student = false,
    this.boardExpr = '',
    this.boardWork = '',
    this.boardRule = '',
    this.figure,
    this.prompt,
  });

  final String speech;
  final bool student;
  final String boardExpr;
  final String boardWork;
  final String boardRule;
  final ElemFigure? figure;
  final ElemStepPrompt? prompt;
}

/// 중간답 입력 또는 보기 선택.
class ElemStepPrompt {
  const ElemStepPrompt({
    required this.question,
    required this.answer,
    this.choices = const [],
    this.hint = '',
    this.reveal = '',
    this.reactions = const {},
    this.boardFill = '',
    this.maxTries = 3,
    this.aid,
  });

  final String question;
  final String answer;
  final List<String> choices;
  final String hint;
  final String reveal;
  final Map<String, String> reactions;
  final String boardFill;
  final int maxTries;

  /// 풀이 도움 자료(예제 · 참고 칸 · 힌트 그림). 없으면 기존 물음 그대로.
  final ElemSolveAid? aid;

  bool get isChoice => choices.isNotEmpty;

  static const openChoiceMarker = '자유선택';
  bool get isOpenChoice =>
      isChoice && answer == openChoiceMarker && !choices.contains(answer);

  String get solvedReveal => reveal.isNotEmpty ? reveal : '정답은 $answer 이야.';

  /// 정답이 `3/4`(분수) 또는 `1 1/2`(대분수) 꼴이고 보기가 없으면 분수 입력판을 쓴다.
  bool get isFraction => !isChoice && _fraction.hasMatch(answer.trim());

  static final _fraction = RegExp(r'^(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)$');

  bool accepts(String raw) {
    if (isOpenChoice) return choices.contains(raw.trim());
    if (isFraction) {
      final a = _fraction.firstMatch(answer.trim())!;
      final b = _fraction.firstMatch(raw.trim());
      if (b == null) return false;
      int n(RegExpMatch m, int i) => int.parse(m[i] ?? '0');
      return n(a, 1) == n(b, 1) && n(a, 2) == n(b, 2) && n(a, 3) == n(b, 3);
    }
    final a = _norm(answer), v = _norm(raw);
    if (a == v) return true;
    // 소수는 0.50 과 0.5 처럼 값이 같으면 맞힌 것으로 본다.
    if (a.contains('.') || v.contains('.')) {
      final x = double.tryParse(a), y = double.tryParse(v);
      return x != null && y != null && (x - y).abs() < 1e-9;
    }
    return false;
  }

  static String _norm(String s) =>
      s.replaceAll('−', '-').replaceAll(' ', '').replaceAll(',', '').trim();
}
