/// 3~6학년 단원을 짧게 쓰기 위한 도구: 글자 답 문항, 분수·소수 표기,
/// 개념 화면 묶음, 문장제 세 단계(짝수 번째는 식 고르기), 응용 트리.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
export 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart' show appliedStages;

const ElemStageKind kCompute = ElemStageKind.compute;
const String kDiv = '÷';

String divide(int a, int b) => '$a $kDiv $b';
String timesS(Object a, Object b) => '$a $kTimes $b';
String plusS(Object a, Object b) => '$a + $b';
String minusS(Object a, Object b) => '$a $kMinus $b';

/// 글자 답(소수·분수·큰 수) 입력 문항.
ElemProblem strQ(String prompt, String answer, String explanation, {ElemFigure? figure}) =>
    ElemProblem(prompt: prompt, answer: answer, explanation: explanation, figure: figure);

/// 분수 표기 a/b.
String fr(int n, int d) => '$n/$d';

/// 대분수 표기: 1과 2/3, 2와 1/3.
String mixed(int whole, int n, int d) => n == 0 ? '$whole' : (whole == 0 ? fr(n, d) : '${waGwa(whole)} ${fr(n, d)}');

/// 가분수 n/d 를 대분수로.
String toMixed(int n, int d) => mixed(n ~/ d, n % d, d);

int gcdInt(int a, int b) => b == 0 ? a.abs() : gcdInt(b, a % b);
int lcmInt(int a, int b) => a ~/ gcdInt(a, b) * b;

/// 기약분수 표기(분모가 1이면 자연수).
String frS(int n, int d) {
  final g = gcdInt(n, d);
  final a = n ~/ g, b = d ~/ g;
  return b == 1 ? '$a' : fr(a, b);
}

/// 기약분수를 대분수로(진분수면 그대로).
String frMixedS(int n, int d) {
  final g = gcdInt(n, d);
  final a = n ~/ g, b = d ~/ g;
  if (b == 1) return '$a';
  return a > b ? mixed(a ~/ b, a % b, b) : fr(a, b);
}

/// 소수 표기(정수 [v] 를 10^[places] 으로 나눈 값).
String dec(int v, int places) => elemDec(v / pow(10, places), digits: places);

/// 가까운 수 보기(정수).
List<String> nearInts(int answer, List<int> deltas, {int min = 0}) => [
      for (final d in deltas)
        if (answer + d >= min && d != 0) '${answer + d}',
    ];

/// 수 답을 보기로 고르는 문항.
ElemProblem pickNum(Random r, String prompt, int answer, List<int> deltas, String explanation,
        {ElemFigure? figure, int count = 3}) =>
    choiceQ(r, prompt, '$answer', nearInts(answer, deltas)..shuffle(r), explanation, figure: figure, count: count);

/// 말 답(뜻 고르기) 문항.
ElemProblem pickWord(Random r, String prompt, String answer, List<String> pool, String explanation,
        {ElemFigure? figure, int count = 3}) =>
    choiceQ(r, prompt, answer, ([...pool]..remove(answer))..shuffle(r), explanation, figure: figure, count: count);


/// 중등 객관식: 보기 5개. 부족한 칸은 계산으로 만든 오답(부호 실수, 나누기 빠짐 등)으로 채운다.
/// 예/아니요·유리/무리처럼 판단형 답은 지어 넣지 않는다.
ElemProblem midChoiceQ(Random r, String prompt, String answer, Iterable<String> wrong, String explanation,
        {ElemFigure? figure}) =>
    choiceQ(r, prompt, answer, wrong, explanation, figure: figure, count: 5, padComputed: true);

/// 그림 객관식 5개. [wrong] 이 부족하고 답이 판단형이면 있는 보기만 쓴다.
ElemProblem midFigureChoiceQ(Random r, String prompt, String answer, Iterable<String> wrong,
        ElemFigure Function(String choice) figureOf, String explanation,
        {ElemFigure? figure}) =>
    figureChoiceQ(r, prompt, answer, wrong, figureOf, explanation, figure: figure, count: 5, padComputed: false);

ElemProblem midPickNum(Random r, String prompt, int answer, List<int> deltas, String explanation,
        {ElemFigure? figure}) =>
    midChoiceQ(r, prompt, '$answer', nearInts(answer, deltas)..shuffle(r), explanation, figure: figure);

// ───────────────────────── 개념 화면 ─────────────────────────

ElemScreen introScreen(String text, {ElemFigure? figure}) =>
    ElemScreen(title: '단원 소개', lines: [ElemLine(ElemLineKind.intro, text)], figure: figure);

ElemScreen talk(String title, String student, String teacher, {String? why, ElemFigure? figure}) => ElemScreen(
      title: title,
      lines: [
        ElemLine(ElemLineKind.student, student),
        ElemLine(ElemLineKind.teacher, teacher),
        if (why != null) ElemLine(ElemLineKind.why, why),
      ],
      figure: figure,
      figureOpen: figure != null,
    );

ElemScreen coreScreen(String core, String remember) => ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [ElemLine(ElemLineKind.core, core), ElemLine(ElemLineKind.remember, remember)],
      figureOpen: false,
    );

ElemScreen checkScreen(String question, List<String> choices, int answerIndex, String reveal, {ElemFigure? figure}) =>
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, question)],
      figure: figure,
      figureOpen: figure != null,
      check: ElemCheck(choices: choices, answerIndex: answerIndex, reveal: reveal),
    );

/// 1순환 트리 하나: 소개 → 설명 화면들 → 핵심 → 점검.
/// 개념 원고(docs/elementary_concepts)에 같은 트리 ID가 있으면 원고 화면이 우선한다.
ElemTree conceptTree({
  required String id,
  required String title,
  required List<String> codes,
  required String summary,
  List<String> legacy = const [],
  required ElemScreen intro,
  required List<ElemScreen> teach,
  required ElemScreen core,
  required ElemScreen check,
  required List<ElemStage> stages,
  ElemCycle cycle = ElemCycle.foundation,
}) =>
    ElemTree(
      id: id,
      title: title,
      cycle: cycle,
      achievementCodes: codes,
      summary: summary,
      legacyLevelIds: legacy,
      screens: _manuscriptOr(id, [intro, ...teach, core, check]),
      stages: stages,
    );

List<ElemScreen> _manuscriptOr(String id, List<ElemScreen> fallback) {
  ElemConceptBook.ensureRegistered();
  return ElemConceptBook.screensFor(id) ?? fallback;
}

/// 개념 원고(@tree ID)에서 화면을 읽어 오는 1순환 트리. 연습 단계는 그대로 둔다.
ElemTree manuscriptTree({
  required String id,
  required String title,
  required List<String> codes,
  required String summary,
  List<String> legacy = const [],
  required List<ElemStage> stages,
  ElemCycle cycle = ElemCycle.foundation,
}) {
  ElemConceptBook.ensureRegistered();
  return ElemTree(
    id: id,
    title: title,
    cycle: cycle,
    achievementCodes: codes,
    summary: summary,
    legacyLevelIds: legacy,
    screens: ElemConceptBook.mustScreens(id),
    stages: stages,
  );
}

/// 2순환(응용·심화) 트리.
ElemTree appliedTree({
  required String id,
  required String title,
  required List<String> codes,
  required String summary,
  List<String> legacy = const [],
  required String remember,
  required String core,
  ElemFigure? figure,
  required String typePrefix,
  required List<String> titles,
  required ElemGen blank,
  required ElemGen reverse,
  required ElemGen mix,
  required ElemGen twoStep,
  required ElemGen speed,
  double speedSeconds = 6,
}) =>
    ElemTree(
      id: id,
      title: title,
      cycle: ElemCycle.applied,
      achievementCodes: codes,
      summary: summary,
      legacyLevelIds: legacy,
      screens: [
        ElemScreen(
          title: '떠올리기',
          lines: [ElemLine(ElemLineKind.remember, remember), ElemLine(ElemLineKind.core, core)],
          figure: figure,
          figureOpen: figure != null,
        ),
      ],
      stages: appliedStages(
        treeId: id,
        typePrefix: typePrefix,
        titles: titles,
        blank: blank,
        reverse: reverse,
        mixThree: mix,
        twoStep: twoStep,
        speed: speed,
        speedSeconds: speedSeconds,
      ),
    );

// ───────────────────────── 문장제 ─────────────────────────

/// 문장제 한 장면: 문제 · 답 · 풀이 · 알맞은 식 · 틀린 식 · 그림 · 힌트.
class WordSpec {
  const WordSpec({
    required this.prompt,
    required this.answer,
    required this.explanation,
    required this.expr,
    required this.wrongExprs,
    this.figure,
    this.hint = '',
  });

  final String prompt;
  final String answer;
  final String explanation;
  final String expr;
  final List<String> wrongExprs;
  final ElemFigure? figure;
  final String hint;
}

ElemProblem wordFrom(Random r, int index, ElemStageKind kind, WordSpec w) {
  final fig = kind == ElemStageKind.wordText ? null : w.figure;
  final hint = kind == ElemStageKind.wordHint && w.hint.isNotEmpty ? '\n(힌트: ${w.hint})' : '';
  if (index.isEven) {
    return midChoiceQ(r, '${w.prompt}$hint\n알맞은 식은?', w.expr, [...w.wrongExprs]..shuffle(r),
        '${w.expr} → ${w.explanation}', figure: fig);
  }
  return strQ('${w.prompt}$hint', w.answer, w.explanation, figure: fig);
}

/// 문장제 세 단계(그림 → 힌트 → 문장만). 짝수 번째 문항은 식 고르기.
List<ElemStage> upperWordStages(String treeId, String typePrefix, WordSpec Function(Random r, int i) make,
        {double base = 12, bool picture = true}) =>
    [
      for (final (k, kind) in [if (picture) ElemStageKind.wordPicture, ElemStageKind.wordHint, ElemStageKind.wordText].indexed)
        ElemStage(
          id: '$treeId/word${k + 1}',
          kind: kind,
          title: kind.labelKo,
          seconds: base + 2.0 * k,
          typeId: '$typePrefix-W${k + 1}',
          gen: (r, i) => wordFrom(r, i, kind, make(r, i)),
        ),
    ];
