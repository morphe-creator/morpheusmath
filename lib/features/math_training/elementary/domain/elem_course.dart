/// 초등 수학 「단원 소개 → 개념정리 → 유형 예제 → 연산 반복 → 문장제 3단계」 틀.
///
/// 구조
/// - [ElemGradeCourse] 학년 하나 = 대단원([ElemUnit]) 목록.
/// - [ElemUnit] 대단원 하나 = 1순환(기초 연산) 트리 여러 개 + 2순환(응용·심화) 트리 하나.
/// - [ElemTree] 트리 하나 = 개념 화면 + 유형 예제 + 연습 단계([ElemStage]) 목록.
/// - [ElemStage] 한 회 10·20·30문항 중 고르고, 90%(9·18·27개) 이상 맞히고 평균 시간이 [ElemStage.seconds] 이하면 통과.
///
/// 2순환은 1순환 개념을 다시 강의하지 않는다. 짧은 떠올리기 화면 뒤에
/// □ 앞·거꾸로·세 수 섞기·두 단계 문장제·시간 단축 같은 응용 단계가 온다.
/// 유형 ID([ElemStage.typeId])와 성취기준 코드는 진단평가·학습계획과 같이 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_choice_order.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

/// 중등(`중1-…`) · 고등(`고1-…`) 트리 id인지. 문제 틀(왼쪽 카드 · 5지선다)과 읽어주기 표기를 같이 쓴다.
bool elemUpperTreeId(String id) => id.startsWith('중') || id.startsWith('고');

/// 순환. 1순환 = 기초 연산, 2순환 = 대단원 응용·심화 연산.
enum ElemCycle {
  foundation(1, '기초'),
  applied(2, '응용·심화');

  const ElemCycle(this.number, this.labelKo);

  final int number;
  final String labelKo;
}

/// 개념 화면 한 줄의 종류.
enum ElemLineKind {
  /// 단원 소개 본문(말풍선 없음).
  intro,

  /// 학생 말풍선(왼쪽).
  student,

  /// 선생님 말풍선(오른쪽).
  teacher,

  /// 빨간 상자 「핵심 문답」.
  core,

  /// 초록 상자 「왜 그럴까?」.
  why,

  /// 노란 상자 「기억할 것」.
  remember,
}

class ElemLine {
  const ElemLine(this.kind, this.text);

  final ElemLineKind kind;
  final String text;
}

ElemLine intro(String t) => ElemLine(ElemLineKind.intro, t);
ElemLine stu(String t) => ElemLine(ElemLineKind.student, t);
ElemLine tea(String t) => ElemLine(ElemLineKind.teacher, t);
ElemLine coreBox(String t) => ElemLine(ElemLineKind.core, t);
ElemLine whyBox(String t) => ElemLine(ElemLineKind.why, t);
ElemLine rememberBox(String t) => ElemLine(ElemLineKind.remember, t);

/// 화면 안의 짧은 점검. 보기를 고르면 [reveal] 줄(선생님)이 나타난다.
class ElemCheck {
  const ElemCheck({
    required this.choices,
    required this.answerIndex,
    required this.reveal,
  });

  final List<String> choices;
  final int answerIndex;
  final String reveal;
}

/// 개념 화면 한 장(또는 유형 예제 한 장).
class ElemScreen {
  const ElemScreen({
    this.title = '',
    required this.lines,
    this.figure,
    this.figures = const [],
    this.keyPoints = const [],
    this.check,
    this.figureOpen = true,
    this.lessonPlan,
  });

  final String title;
  final List<ElemLine> lines;
  final ElemFigure? figure;

  /// 그림1 · 그림2처럼 여러 장을 둘 때. 비어 있으면 [figure]만 쓴다.
  final List<ElemFigure> figures;

  /// 비어 있지 않으면 개념 화면 왼쪽에 고정되는 핵심.
  final List<String> keyPoints;
  final ElemCheck? check;

  /// 옆 패널에 그림을 처음부터 펼칠지.
  final bool figureOpen;

  /// 칠판형 스텝 수업([ElemLessonPlan]). 순환 import를 피하려고 자료형은 [Object]다.
  final Object? lessonPlan;

  List<ElemFigure> get allFigures => figures.isNotEmpty ? figures : [?figure];
}

/// 연습 단계 종류.
enum ElemStageKind {
  compute('연산 반복'),
  wordPicture('문장제 1단계 · 그림'),
  wordHint('문장제 2단계 · 힌트'),
  wordText('문장제 3단계 · 문장만'),
  recall('떠올리기'),
  applied('응용·심화'),

  /// 소단원 총괄평가: 그 소단원의 유형을 섞어 한 회로 묻는다([ElemFinalAssessment]).
  finalAssessment('소단원 총괄평가'),

  /// 개념 이해(고등): 계산 없이 정의 · 함정 · 반례를 묻는 O/X(잘 모르겠다 포함) · 5지선다 단계.
  /// 일반 연습 단계와 똑같이 통과 · 등급 · 오답노트 · 숙제에 기록된다.
  conceptCheck('개념 이해');

  const ElemStageKind(this.labelKo);

  final String labelKo;

  bool get isWord =>
      this == wordPicture || this == wordHint || this == wordText;
}

/// 문제 그림을 둘 자리(중등 문제 틀).
/// [left]: 왼쪽 문제 카드 안([문제 | 도형] 단추로 바꿔 봄). [right]: 오른쪽 위 그림 · 아래 연습장.
/// 학생은 문제를 푸는 동안 「도형 ⇄」 단추로 자리를 바꿀 수 있다(필기는 그대로 남는다).
enum ElemFigurePlacement { left, right }

/// 문항 하나. [choices] 가 있으면 보기 고르기, 없으면 숫자 입력.
class ElemProblem {
  const ElemProblem({
    required this.prompt,
    required this.answer,
    required this.explanation,
    this.choices,
    this.figure,
    this.signed = false,
    this.choiceFigures,
    this.solutionFigure,
    this.figurePlacement = ElemFigurePlacement.left,
    this.ox = false,
    this.twoPass,
    this.choiceFeedback,
    this.misconceptionTags,
  })  : assert(choiceFigures == null || (choices != null && choiceFigures.length == choices.length)),
        assert(!ox || choices != null);

  /// O/X 3지 문항의 보기 글. 순서는 늘 O · X · 잘 모르겠다(섞지 않는다).
  static const String oxO = 'O';
  static const String oxX = 'X';
  static const String oxUnsure = '잘 모르겠다';
  static const List<String> oxChoices = [oxO, oxX, oxUnsure];

  final String prompt;
  final String answer;
  final String explanation;
  final List<String>? choices;
  final ElemFigure? figure;

  /// 음수가 답일 수 있는 문항(중등). 숫자판에 - 키를 보여 준다.
  final bool signed;

  /// 그림 객관식: [choices] 와 같은 순서의 보기 그림. 있으면 보기 단추에 글 대신 그림을 그린다
  /// ([choices] 글은 정답 비교 · 중복 판정 · 풀이에만 쓰고 학생 화면 단추에는 보이지 않는다).
  final List<ElemFigure>? choiceFigures;

  /// 채점 뒤 풀이와 함께 보여 주는 해설 그림(보조선 · 수선 · 중간 길이 등 풀이 단서).
  /// 문제 그림 [figure] 에는 문제 글에 주어진 것만 두고, 풀이 단서는 여기에 둔다. 중복 판정 [key] 에는 넣지 않는다.
  final ElemFigure? solutionFigure;

  /// 문제 그림의 처음 자리. 원고에서 정하지 않으면 왼쪽. 중복 판정 [key] 에는 넣지 않는다.
  final ElemFigurePlacement figurePlacement;

  /// O/X 3지(O · X · 잘 모르겠다) 문항인지. 「잘 모르겠다」는 정답과 같지 않으므로 늘 오답이다.
  final bool ox;

  /// 난도가 오른 문제의 호롱이 「두 번 풀이」 안내(먼저 유형 설명 → 학생과 한 걸음씩 → 직접 풀이). 없으면 바로 문제.
  /// 중복 판정 [key] 에는 넣지 않는다.
  final ElemTwoPass? twoPass;

  /// 보기별 호롱이 피드백(보기 글 → 왜 맞/틀렸는지). 없으면 기본 대응(정답/오답 + 해설).
  /// 공용 답변 대응 모듈(lib/templates/response)이 읽는다. 중복 판정 [key] 에는 넣지 않는다.
  final Map<String, String>? choiceFeedback;

  /// 보기별 오개념 태그(보기 글 → 태그). 약점 기록에 쓴다. 중복 판정 [key] 에는 넣지 않는다.
  final Map<String, String>? misconceptionTags;

  /// 두 번 풀이 안내를 붙인 같은 문항.
  ElemProblem withTwoPass(ElemTwoPass? guide) => ElemProblem(
        prompt: prompt,
        answer: answer,
        explanation: explanation,
        choices: choices,
        figure: figure,
        signed: signed,
        choiceFigures: choiceFigures,
        solutionFigure: solutionFigure,
        figurePlacement: figurePlacement,
        ox: ox,
        twoPass: guide,
        choiceFeedback: choiceFeedback,
        misconceptionTags: misconceptionTags,
      );

  bool get isOx => ox;

  /// 학생이 「잘 모르겠다」를 골랐는지.
  bool isUnsure(String input) => ox && input == oxUnsure;

  /// 해설 그림을 붙인 같은 문항.
  ElemProblem withSolution(ElemFigure? solution) => ElemProblem(
        prompt: prompt,
        answer: answer,
        explanation: explanation,
        choices: choices,
        figure: figure,
        signed: signed,
        choiceFigures: choiceFigures,
        solutionFigure: solution,
        figurePlacement: figurePlacement,
        ox: ox,
        twoPass: twoPass,
        choiceFeedback: choiceFeedback,
        misconceptionTags: misconceptionTags,
      );

  /// 그림 자리만 바꾼 같은 문항.
  ElemProblem withFigurePlacement(ElemFigurePlacement placement) => ElemProblem(
        prompt: prompt,
        answer: answer,
        explanation: explanation,
        choices: choices,
        figure: figure,
        signed: signed,
        choiceFigures: choiceFigures,
        solutionFigure: solutionFigure,
        figurePlacement: placement,
        ox: ox,
        twoPass: twoPass,
        choiceFeedback: choiceFeedback,
        misconceptionTags: misconceptionTags,
      );

  bool get isChoice => choices != null;

  /// 같은 문항인지 가리는 키: 문제 · 답 · 보기 묶음 · 그림이 모두 같으면 같은 문항.
  String get key =>
      '$prompt|$answer|${choices == null ? '' : ([...choices!]..sort()).join(',')}|${elemFigureKey(figure)}';

  /// 학생 눈에 같은 문항인지 가리는 키.
  ///
  /// [key]는 보기 묶음까지 비교해서, 글 · 답 · 그림이 똑같고 오답 보기만 다르게 섞인 문항
  /// (예: 「2/10 + 8/10 = ?」의 오답 보기만 다른 두 문항)을 서로 다른 문항으로 통과시킨다.
  /// 그 문항이 한 세션에 두 번 나오면 학생에게는 같은 문제이므로, 한 세션 안의 중복 판정에는 이 키를 쓴다
  /// ([ElemSessionDedup]).
  ///
  /// - 문제 글에 숫자가 있거나 문제 그림이 있으면 그 글 · 그림이 문제를 정한다. 보기는 오답 후보일 뿐이므로
  ///   글 · 답 · 그림 (· 그림 보기)이 같으면 같은 문항이다.
  /// - 「더 큰 수는?」처럼 글만으로는 문제가 정해지지 않으면 보기가 문제 내용이므로 [key]와 같다.
  String get sessionKey {
    final promptDefines = figure != null || _hasDigit.hasMatch(prompt);
    if (!promptDefines) return key;
    final cf = choiceFigures;
    return '${prompt.trim()}|${answer.trim()}|${elemFigureKey(figure)}'
        '|${cf == null ? '' : ([for (final f in cf) elemFigureKey(f)]..sort()).join(',')}';
  }

  static final RegExp _hasDigit = RegExp(r'\d');
  /// 숫자 말고 더 필요한 자판: 소수 답이면 '.', 분수 답이면 '/'.
  List<String> get extraKeys => [
        if (answer.contains('.')) '.',
        if (answer.contains('/')) '/',
        if (signed || answer.startsWith('-') || answer.contains('−')) '-',
        if (answer.contains('π') || answer.toLowerCase().contains('pi')) 'π',
        if (choices == null && answer.contains('√')) '√',
      ];

  /// 입력할 수 있는 최대 글자 수(큰 수·소수·분수는 길게).
  int get inputLimit => answer.length > 4 || extraKeys.isNotEmpty ? 9 : 4;

  /// 정답이 `3/4` 또는 `-3/4` 꼴이면 분수 입력판을 쓴다.
  bool get isFraction {
    final a = answer.trim().replaceAll('−', '-');
    return choices == null && _fraction.hasMatch(a);
  }

  static final _fraction = RegExp(r'^(-)?(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)$');

  /// 24π, 24pi, 24*π 를 같은 표기로 본다. 3.14 로 바꾼 값은 받지 않는다.
  static String _normPi(String s) => s
      .replaceAll('−', '-')
      .replaceAll(' ', '')
      .replaceAll('*', '')
      .replaceAll(RegExp(r'[pP][iI]'), 'π');

  /// 근호 답(중3): `2√{3}` · `2√3` · `2 √ 3` 을 같게 보고, 계수 1 은 생략해도 된다(`1√5` = `√5`).
  static String _normRadical(String s) => s
      .replaceAll(RegExp(r'[{}\s]'), '')
      .replaceAll('−', '-')
      .replaceAllMapped(RegExp(r'(^|[-+])1√'), (m) => '${m[1]}√');

  /// 소수는 0.50 과 0.5 처럼 값이 같으면 맞힌 것으로 본다.
  /// 빼기 기호 − 와 - 는 같은 것으로 본다. 분수는 분자·분모·부호가 같으면 맞힌다.
  bool isCorrect(String input) {
    final v = input.trim().replaceAll('−', '-');
    final a = answer.trim().replaceAll('−', '-');
    if (v == a) return true;
    final vp = _normPi(v), ap = _normPi(a);
    if (vp == ap) return true;
    if (a.contains('√') || v.contains('√')) return _normRadical(a) == _normRadical(v);
    final ma = _fraction.firstMatch(a);
    final mb = _fraction.firstMatch(v);
    if (ma != null && mb != null) {
      int n(RegExpMatch m, int i) => int.parse(m[i] ?? '0');
      return ma[1] == mb[1] && n(ma, 2) == n(mb, 2) && n(ma, 3) == n(mb, 3) && n(ma, 4) == n(mb, 4);
    }
    if (a.contains('.') || v.contains('.')) {
      final x = double.tryParse(a);
      final y = double.tryParse(v);
      return x != null && y != null && (x - y).abs() < 1e-9;
    }
    return false;
  }

}

/// 숫자판 한 번 누름을 입력 글에 붙인다. 소수점은 한 번만 들어가고,
/// 맨 앞(또는 − 바로 뒤)에서 누르면 `0.`으로 시작한다. 그 밖의 키는 그대로 붙인다.
String elemTypeKey(String input, String key) {
  // 근호는 한 번만, 수 앞에 붙인다(`2√` 다음에 근호 안의 수를 친다).
  if (key == '√') return input.contains('√') ? input : input + key;
  if (key != '.') return input + key;
  if (input.contains('.')) return input;
  if (input.isEmpty || input == '-' || input == '−') return '${input}0.';
  return '$input.';
}

/// 숫자판으로 친 근호 답 `2√3` 을 화면 표기 `2√{3}` 으로 바꾼다(근호 안 수 위에 가로 막대가 그려지게).
/// 근호가 없으면 그대로 돌려준다.
String elemRadicalInput(String input) => input.replaceAllMapped(RegExp(r'√(\d+)'), (m) => '√{${m[1]}}');

/// 소수를 깔끔하게 적는다: 끝의 0과 점을 떼고, 부동소수 오차를 없앤다.
String elemDec(num v, {int digits = 3}) {
  var s = v.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s == '-0' ? '0' : s;
}

/// 한 세션(한 회) 안에서 같은 문항이 다시 나오지 않게 하는 판정기.
///
/// - 완전히 같은 문항([ElemProblem.key])은 어떤 경우에도 다시 받지 않는다.
/// - 학생 눈에 같은 문항([ElemProblem.sessionKey]: 글 · 답 · 그림이 같고 오답 보기만 다른 것)은
///   기본으로 한 번만 받는다. 생성기 가짓수가 모자라 어쩔 수 없을 때만 [tryAdd]의 `maxShown`을
///   2, 3 … 으로 올려, 같은 문항을 가능한 한 적게(고르게) 되풀이한다.
class ElemSessionDedup {
  final Set<String> _keys = <String>{};
  final Map<String, int> _shown = <String, int>{};

  /// 이 문항(학생 눈에 같은 것 포함)이 지금까지 몇 번 들어갔는지.
  int shownCount(ElemProblem p) => _shown[p.sessionKey] ?? 0;

  /// 받아들이면 true. [maxShown] 번째까지는 학생 눈에 같은 문항도 받는다(기본 1 = 겹침 없음).
  bool tryAdd(ElemProblem p, {int maxShown = 1}) {
    final vk = p.sessionKey;
    final shown = _shown[vk] ?? 0;
    if (shown >= maxShown) return false;
    if (!_keys.add(p.key)) return false;
    _shown[vk] = shown + 1;
    return true;
  }
}

typedef ElemGen = ElemProblem Function(Random random, int index);
/// 연습 단계 하나(한 회 [questionCount] 문항).
class ElemStage {
  const ElemStage({
    required this.id,
    required this.kind,
    required this.title,
    required this.seconds,
    required this.typeId,
    required this.gen,
    this.questionCount = 10,
    this.passCorrect = 9,
    this.maxUniqueQuestions,
  });

  final String id;
  final ElemStageKind kind;
  final String title;

  /// 통과 평균 시간(초).
  final double seconds;

  /// 진단평가·학습계획과 같이 쓰는 유형 ID.
  final String typeId;
  final ElemGen gen;
  final int questionCount;
  final int passCorrect;

  /// 고정 문항 은행에 한하여 한 회의 중복 없는 최대 문항 수를 제한한다.
  final int? maxUniqueQuestions;

  /// 한 회에 고를 수 있는 문항 수.
  static const List<int> countOptions = [10, 20, 30];

  /// 겹치지 않게 한 회 문항을 만든다([count] 기본 [questionCount], 최대 30).
  ///
  /// 생성기에는 `번호 % 10`을 넘겨 10문항 안의 유형 섞임(짝수 번 식 고르기 등)이
  /// 20·30문항에서도 같은 비율로 되풀이되게 한다. 한 번호에서 새 문항이 잘 안 나오면
  /// 다음 번호의 유형으로 넘어가 채운다.
  ///
  /// 중복 판정은 [ElemSessionDedup]이 한다. 글 · 답 · 그림이 같은 문항은(오답 보기 순서 · 구성만
  /// 달라도) 같은 문항으로 보고 다시 넣지 않는다. 생성기 가짓수가 요청 문항 수보다 적어 1단계로
  /// 다 못 채우면, 같은 문항을 2번째 · 3번째로 최소한만 되풀이해 채운다(재시도 상한이 있어 무한 반복 없음).
  /// 그래도 모자라면 모자란 대로 돌려준다.
  List<ElemProblem> buildSet(Random random, {int? count}) {
    final requested = count ?? questionCount;
    final capacity = maxUniqueQuestions;
    final n = capacity != null && requested > capacity ? capacity : requested;
    final out = <ElemProblem>[];
    final dedup = ElemSessionDedup();
    var shift = 0;
    var misses = 0;
    var stall = 0;
    var tries = 0;
    // 1단계: 학생 눈에 같은 문항이 없게.
    while (out.length < n && tries < n * 200 && stall < 400) {
      tries++;
      // 실수 보기는 오름차순(연속 정수 보기는 좌우로 밀어 정답 번호를 고르게) — elem_choice_order.dart
      final p = elemOrderChoices(gen(random, (out.length + shift) % 10), choiceSeed: nextHardDbChoiceSeed());
      if (!dedup.tryAdd(p)) {
        misses++;
        stall++;
        if (misses >= 25) {
          shift++;
          misses = 0;
        }
        continue;
      }
      misses = 0;
      stall = 0;
      out.add(p);
    }
    // 유한 고정 은행은 정해진 개수보다 적더라도 중복을 보충하지 않는다.
    if (capacity != null) return out;
    // 2단계: 가짓수 부족. 같은 문항을 많아야 2번, 3번 … 순으로 가장 적게 되풀이한다.
    for (var maxShown = 2; out.length < n && maxShown <= n; maxShown++) {
      final before = out.length;
      var t = 0;
      while (out.length < n && t < n * 40) {
        t++;
        final p = elemOrderChoices(gen(random, (out.length + shift + t) % 10), choiceSeed: nextHardDbChoiceSeed());
        if (dedup.tryAdd(p, maxShown: maxShown)) out.add(p);
      }
      // 한 칸도 못 늘렸으면 생성기가 완전히 같은 문항만 내는 것이라 더 올려도 소용없다.
      if (out.length == before) break;
    }
    return out;
  }
}

class ElemTree {
  const ElemTree({
    required this.id,
    required this.title,
    required this.cycle,
    required this.achievementCodes,
    required this.summary,
    required this.screens,
    required this.stages,
    this.examples = const [],
    this.legacyLevelIds = const [],
  });

  final String id;
  final String title;
  final ElemCycle cycle;
  final List<String> achievementCodes;

  /// 목록에 보이는 한 줄 설명.
  final String summary;

  /// 1순환: 단원 소개 + 개념정리. 2순환: 짧은 떠올리기.
  final List<ElemScreen> screens;
  final List<ElemScreen> examples;
  final List<ElemStage> stages;

  /// 기존 연산학습소에서 같은 유형을 더 연습할 수 있는 레벨 ID.
  final List<String> legacyLevelIds;

  List<String> get typeIds => [for (final s in stages) s.typeId];
}

class ElemUnit {
  const ElemUnit({
    required this.id,
    required this.grade,
    required this.term,
    required this.title,
    required this.achievementCodes,
    required this.trees,
    required this.applied,
  });

  final String id;
  final int grade;
  final int term;
  final String title;
  final List<String> achievementCodes;

  /// 1순환 트리(권장 순서).
  final List<ElemTree> trees;

  /// 2순환(대단원 응용·심화) 트리. 1순환을 마친 뒤 연다.
  final ElemTree applied;

  List<ElemTree> treesFor(ElemCycle cycle) =>
      cycle == ElemCycle.foundation ? trees : [applied];

  List<ElemTree> get allTrees => [...trees, applied];
}

class ElemGradeCourse {
  const ElemGradeCourse({required this.grade, required this.units});

  final int grade;
  final List<ElemUnit> units;

  List<ElemUnit> unitsForTerm(int term) =>
      [for (final u in units) if (u.term == term) u];

  ElemTree? treeById(String id) {
    for (final u in units) {
      for (final t in u.allTrees) {
        if (t.id == id) return t;
      }
    }
    return null;
  }

  ElemUnit? unitOfTree(String id) {
    for (final u in units) {
      if (u.allTrees.any((t) => t.id == id)) return u;
    }
    return null;
  }
}

/// 한 회 결과 판정.
enum ElemVerdict {
  /// 90% 이상 + 시간 안.
  passed,

  /// 정확하지만 조금 느림 → 같은 단계 한 번 더.
  accurateButSlow,

  /// 같은 단계 다시.
  retry,

  /// 많이 틀림 → 한 단계 아래(그림이 더 있는 단계)로.
  stepDown,
}

abstract final class ElemPassPolicy {
  /// 통과에 필요한 개수: 전체의 90%(올림). 10 → 9, 20 → 18, 30 → 27.
  static int needFor(int total) => (total * 9 + 9) ~/ 10;

  /// 이보다 적게 맞히면 한 단계 아래를 권한다: 전체의 60%(올림). 10 → 6.
  static int stepDownFor(int total) => (total * 6 + 9) ~/ 10;

  static ElemVerdict judge({
    required int correct,
    required int total,
    required double averageSeconds,
    required ElemStage stage,
    bool hasLowerStage = false,
  }) {
    if (correct >= needFor(total)) {
      return averageSeconds <= stage.seconds
          ? ElemVerdict.passed
          : ElemVerdict.accurateButSlow;
    }
    if (hasLowerStage && correct < stepDownFor(total)) return ElemVerdict.stepDown;
    return ElemVerdict.retry;
  }
}
