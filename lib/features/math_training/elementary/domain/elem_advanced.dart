/// 초등 수학 대단원 「심화 난이도 사다리」 공용 틀(가로 확장 맵).
///
/// 코스 맵의 대단원 줄에서 `[기본 소단원들] → [응용 Lv 2] → [심화 Lv 3] → [최상위 Lv 4] → [대단원 평가]`
/// 순서로 오른쪽에 노드를 잇는다.
/// - **Lv 1(기본)**은 기존 소단원 단계([ElemTree.stages]) 그대로다. stage id · 진도 키 · 별 기록 · 하늘 별을 바꾸지 않는다.
///   그 대단원의 1순환 소단원을 모두 통과하면 「기본 통과」다([ElemAdvanced.basicPassed]).
/// - **Lv 2~4**는 [ElemTree.stages]에 넣지 않는 별도 단계다. 저장 id는 `<기준 트리id>/adv<레벨>`
///   (예: `초5-혼합-01/adv3`)라서 기존 `elem_course_v1:stage:` 키와 겹치지 않는다.
/// - 기본 통과 → Lv 2 → Lv 3 → Lv 4 순서로 열린다(개발자 계정은 모두 바로 열 수 있다).
///   대단원 평가는 기본 통과로 열린다(`elem_unit_exam.dart`).
/// - Lv 3 · Lv 4를 처음 통과하면 별빛 결정(+1 · +2)을 받는다([ElemAdvancedLevel.crystalReward]).
/// - 레벨 노드를 누르면 ① 개념정리(호롱이 풀이 요령) ② 문제풀이를 골라 들어간다.
///   원고는 마크다운 글([ElemAdvancedGuide.parse])로 단원별 데이터 파일에 둔다.
///
/// 다른 대단원에 붙일 때: 생성기 + 원고로 [ElemAdvancedLadder]를 만들고 `elem_advanced_registry.dart`에 등록한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// 난이도 사다리의 칸.
enum ElemAdvancedLevel {
  basic(1, '기본', '기존 기본 유형'),
  applied(2, '응용', '기본+응용 · 쎈 B 수준'),
  deep(3, '심화', '최상위S · 쎈 C 수준'),
  top(4, '최상위', '최상위 · 사고력 수준'),

  /// 확장 칸(아직 등록된 사다리 없음). 사다리에 Step만 추가하면 맵에 이어 붙는다.
  /// 저장 id는 `<기준 트리id>/adv5` · `/adv6`이라 기존 Lv 2~4 기록과 겹치지 않는다.
  challenge(5, '도전', '모의 4점 후반 · 경시 맛보기'),
  master(6, '마스터', '경시 · 킬러 수준');

  const ElemAdvancedLevel(this.number, this.labelKo, this.bookLevelKo);

  final int number;
  final String labelKo;

  /// 상위 문제집 기준 난이도 설명(안내용).
  final String bookLevelKo;

  /// `Lv 3 심화`처럼 짧게.
  String get badge => 'Lv $number $labelKo';

  /// 학년에 따른 표시 이름. 고등(grade >= 10)은 응용 → 심화 Lv1 → 심화 Lv2 → 최상위.
  String labelForGrade(int grade) {
    if (grade < 10) return labelKo;
    return switch (this) {
      ElemAdvancedLevel.deep => '심화 Lv1',
      ElemAdvancedLevel.top => '심화 Lv2',
      ElemAdvancedLevel.challenge => '최상위',
      _ => labelKo,
    };
  }

  /// 학년에 따른 난이도 설명(안내용).
  String bookLevelForGrade(int grade) {
    if (grade < 10) return bookLevelKo;
    return switch (this) {
      ElemAdvancedLevel.applied => '내신 기본+응용 · 쎈 B 수준',
      ElemAdvancedLevel.deep => '내신 1등급 · 모의고사 3~4점 초반',
      ElemAdvancedLevel.top => '모의고사 준킬러 · 쎈 C 수준',
      ElemAdvancedLevel.challenge => '모의고사 변별력(21·22·30번) · 블랙라벨 3단계 수준',
      _ => bookLevelKo,
    };
  }

  /// 학년에 따른 배지 문자열.
  String badgeForGrade(int grade) {
    if (grade < 10) return badge;
    return switch (this) {
      ElemAdvancedLevel.deep => '심화 Lv1',
      ElemAdvancedLevel.top => '심화 Lv2',
      ElemAdvancedLevel.challenge => 'Lv 5 최상위',
      _ => badge,
    };
  }

  /// 처음 통과하면 받는 별빛 결정.
  int get crystalReward => switch (this) {
        ElemAdvancedLevel.deep => 1,
        ElemAdvancedLevel.top => 2,
        ElemAdvancedLevel.challenge => 2,
        ElemAdvancedLevel.master => 3,
        _ => 0,
      };

  /// 지금 정의된 가장 높은 레벨 번호. 저장 id 해석 상한으로 쓴다.
  static int get maxNumber => values.last.number;

  static ElemAdvancedLevel? of(int number) {
    for (final l in values) {
      if (l.number == number) return l;
    }
    return null;
  }
}

/// 생성 문항 하나 + 검증용 사실.
///
/// [facts]는 정답을 넣은 식이 성립해야 하는 관계(`좌변 = 우변`, `<`, `>`, `<=`, `>=`, `!=`)다.
/// [bound]가 있으면 정답이 그 식들 값 중 가장 큰 값([boundMax] true) 또는 가장 작은 값이어야 한다.
/// 테스트가 독립 계산기로 이 값을 다시 계산해 문항이 수학적으로 맞는지 확인한다.
class ElemAdvancedItem {
  const ElemAdvancedItem(
    this.problem, {
    this.facts = const [],
    this.bound = const [],
    this.boundMax = true,
  });

  final ElemProblem problem;
  final List<String> facts;
  final List<String> bound;
  final bool boundMax;
}

typedef ElemAdvancedGen = ElemAdvancedItem Function(Random random, int index);

/// 사다리 한 칸(Lv 2~4)의 단계 정의.
class ElemAdvancedStep {
  const ElemAdvancedStep({
    required this.level,
    required this.title,
    required this.summary,
    required this.typeTitles,
    required this.seconds,
    required this.gen,
    this.guideSource = '',
    this.displayDifficulty,
    this.directTypeReview = false,
  });

  final ElemAdvancedLevel level;

  /// 칸 제목(예: 「괄호 두 곳 · 약속 기호 · 조건 문장제」).
  final String title;

  /// 한 줄 설명.
  final String summary;

  /// 이 칸에 섞여 나오는 유형 이름(안내용).
  final List<String> typeTitles;

  /// 통과 평균 시간(초). 심화는 생각할 시간이 필요해 넉넉하게 둔다.
  final double seconds;
  final ElemAdvancedGen gen;

  /// 호롱이 풀이 요령 원고(마크다운). 비어 있으면 바로 문제로 들어간다.
  final String guideSource;

  /// 표시 전용 난도. 레벨 식별자와 보상/진도는 기존 enum을 유지한다.
  final String? displayDifficulty;

  /// 승인된 단일 유형 시범: 별도 유형정리와 기존 레벨 문제풀이를 연결한다.
  final bool directTypeReview;

  String badgeForGrade(int grade) => displayDifficulty ?? level.badgeForGrade(grade);

  List<ElemScreen> get guideScreens => directTypeReview
      ? ElemAdvancedGuide.parseTypeReview(guideSource)
      : ElemAdvancedGuide.parse(guideSource);
}

/// 사다리 옆가지 노드(선택 학습). 레벨 사다리의 해금 순서를 막지 않는다.
///
/// 저장 id는 `<기준 트리id>/br-<key>`(예: `고1-집합-01/br-venn3`)라서 `/adv<N>` · `/exam-` 키와 겹치지 않는다.
/// [afterLevel] 칸을 통과하면 열린다(1이면 기본 통과). 맵 표시는 사다리 Step과 같은 틀을 쓰도록 남겨 둔다.
class ElemAdvancedBranch {
  const ElemAdvancedBranch({
    required this.key,
    required this.afterLevel,
    required this.title,
    required this.summary,
    required this.seconds,
    required this.gen,
    this.guideSource = '',
  });

  /// 영문 소문자 · 숫자 · 하이픈만 쓴다(저장 id 일부).
  final String key;
  final int afterLevel;
  final String title;
  final String summary;
  final double seconds;
  final ElemAdvancedGen gen;
  final String guideSource;

  List<ElemScreen> get guideScreens => ElemAdvancedGuide.parse(guideSource);
}

/// 대단원 하나의 심화 사다리(Lv 2~4, 필요하면 Lv 5~6 · 옆가지까지).
class ElemAdvancedLadder {
  const ElemAdvancedLadder({
    required this.unitId,
    required this.treeId,
    required this.steps,
    this.branches = const [],
  });

  /// 이 사다리가 붙는 대단원 id(코스 맵의 줄).
  final String unitId;

  /// 저장 id 기준 소단원 id(학년 판정 · 저장 키 앞부분). 예: `초5-혼합-01`.
  final String treeId;

  /// Lv 2 · 3 · 4 (· 5 · 6) 순서. 새 칸은 끝에 추가만 한다.
  final List<ElemAdvancedStep> steps;

  /// 옆가지(선택 학습). 진도 · 해금에 영향을 주지 않는다.
  final List<ElemAdvancedBranch> branches;

  ElemAdvancedBranch? branch(String key) {
    for (final b in branches) {
      if (b.key == key) return b;
    }
    return null;
  }

  ElemAdvancedStep? step(int level) {
    for (final s in steps) {
      if (s.level.number == level) return s;
    }
    return null;
  }

  /// 사다리에 보이는 레벨 번호(1 포함).
  List<int> get levels => [1, for (final s in steps) s.level.number];

  int get maxLevel => steps.isEmpty ? 1 : steps.last.level.number;
}

/// 저장 id · 해금 · 연습 트리 만들기.
abstract final class ElemAdvanced {
  static const String idInfix = '/adv';

  /// 옆가지 저장 id 접두. 예: `고1-집합-01/br-venn3`.
  static const String branchInfix = '/br-';

  static final RegExp _branchKey = RegExp(r'^[a-z0-9][a-z0-9-]*$');

  /// Lv 2~ 단계의 저장 id. 예: `초5-혼합-01/adv2`.
  static String stageId(String treeId, int level) => '$treeId$idInfix$level';

  /// 심화 단계 id면 (트리 id, 레벨), 아니면 null.
  /// 레벨은 2 ~ [ElemAdvancedLevel.maxNumber]만 받는다(기존 `adv2~4` 해석은 그대로).
  static (String, int)? parseStageId(String id) {
    final at = id.lastIndexOf(idInfix);
    if (at <= 0) return null;
    final rest = id.substring(at + idInfix.length);
    if (!RegExp(r'^\d+$').hasMatch(rest)) return null;
    final level = int.tryParse(rest);
    if (level == null || level < 2 || level > ElemAdvancedLevel.maxNumber) return null;
    return (id.substring(0, at), level);
  }

  /// 옆가지 저장 id.
  static String branchStageId(String treeId, String key) {
    assert(_branchKey.hasMatch(key), '옆가지 key는 영문 소문자 · 숫자 · 하이픈만: $key');
    return '$treeId$branchInfix$key';
  }

  /// 옆가지 id면 (트리 id, key), 아니면 null.
  static (String, String)? parseBranchStageId(String id) {
    final at = id.lastIndexOf(branchInfix);
    if (at <= 0) return null;
    final key = id.substring(at + branchInfix.length);
    if (!_branchKey.hasMatch(key)) return null;
    return (id.substring(0, at), key);
  }

  /// 옆가지가 열렸는지: [ElemAdvancedBranch.afterLevel] 칸을 통과하면 열린다.
  static bool branchUnlocked(
    ElemUnit unit,
    ElemAdvancedLadder ladder,
    ElemAdvancedBranch branch,
    bool Function(String stageId) passed, {
    bool admin = false,
  }) =>
      admin || levelPassed(unit, ladder, branch.afterLevel, passed);

  /// 옆가지 연습 트리(저장 id는 [branchStageId]).
  static ElemTree treeForBranch(ElemTree base, ElemAdvancedBranch branch) {
    final id = branchStageId(base.id, branch.key);
    return ElemTree(
      id: id,
      title: base.title,
      cycle: base.cycle,
      achievementCodes: base.achievementCodes,
      summary: branch.summary,
      screens: const [],
      stages: [
        ElemStage(
          id: id,
          kind: ElemStageKind.applied,
          title: branch.title,
          seconds: branch.seconds,
          typeId: id,
          gen: (random, index) => branch.gen(random, index).problem,
        ),
      ],
    );
  }

  /// Lv 1(기본): 대단원의 1순환 소단원 단계를 모두 통과했는지. 진도는 이것만 본다(심화는 진도를 막지 않는다).
  static bool basicPassed(ElemUnit unit, bool Function(String stageId) passed) =>
      unit.trees.isNotEmpty &&
      unit.trees.every((t) => t.stages.isNotEmpty && t.stages.every((s) => passed(s.id)));

  /// [level] 칸을 통과했는지(1은 기본 통과).
  static bool levelPassed(
    ElemUnit unit,
    ElemAdvancedLadder ladder,
    int level,
    bool Function(String stageId) passed,
  ) =>
      level <= 1 ? basicPassed(unit, passed) : passed(stageId(ladder.treeId, level));

  /// [level] 칸이 열렸는지. Lv 1은 늘 열려 있고, Lv N은 Lv N-1을 통과해야 열린다.
  /// 개발자 계정([admin])은 모두 열린다.
  static bool unlocked(
    ElemUnit unit,
    ElemAdvancedLadder ladder,
    int level,
    bool Function(String stageId) passed, {
    bool admin = false,
  }) {
    if (admin || level <= 1) return true;
    return levelPassed(unit, ladder, level - 1, passed);
  }

  /// 연습 화면에 그대로 넘길 한 단계짜리 트리(저장 id는 [stageId]).
  static ElemTree treeFor(ElemTree base, ElemAdvancedStep step) {
    final id = stageId(base.id, step.level.number);
    final stage = ElemStage(
      id: id,
      kind: ElemStageKind.applied,
      title: step.directTypeReview ? step.title : '${step.level.badge} · ${step.title}',
      seconds: step.seconds,
      typeId: id,
      gen: (random, index) => step.gen(random, index).problem,
    );
    return ElemTree(
      id: id,
      title: base.title,
      cycle: base.cycle,
      achievementCodes: base.achievementCodes,
      summary: step.summary,
      screens: const [],
      stages: [stage],
    );
  }
}

/// 호롱이 풀이 요령 원고(마크다운)를 개념 화면([ElemScreen])으로 바꾼다.
///
/// ```text
/// ## 접근 전략            ← 쪽 하나(제목)
/// 핵심: 거꾸로 풀 때는 순서도 연산도 반대로   ← 왼쪽 고정 핵심(첫 쪽부터 모든 쪽에 보인다)
/// 호롱: 대사…            ← 호롱이(선생님) 말풍선
/// 학생: 대사…            ← 학생 말풍선
/// 문제: 대표 예제 문장…   ← 말풍선 없는 본문
/// 요점: …                ← 빨간 「핵심 문답」 상자
/// 주의: …                ← 초록 「왜 그럴까?」 상자(자주 하는 실수)
/// 기억: …                ← 노란 「기억할 것」 상자
/// ```
/// `#`로 시작하는 줄 중 `##`가 아닌 줄과 빈 줄, `@`로 시작하는 메타 줄은 건너뛴다.
abstract final class ElemAdvancedGuide {
  /// 승인된 스텝 원고 전용. 질문의 정오답은 화면 내부 확인일 뿐 저장하지 않는다.
  /// 기존 마크다운 파서는 그대로 유지한다.
  static List<ElemScreen> parseTypeReview(String raw) {
    final pages = <ElemScreen>[];
    String? title;
    var lines = <ElemLine>[];
    List<String>? choices;
    String? answer;
    var reveal = <String>[];
    void flush() {
      if (title == null) return;
      ElemCheck? check;
      if (choices != null || answer != null) {
        final index = choices?.indexOf(answer ?? '') ?? -1;
        if (index < 0 || reveal.isEmpty) {
          throw FormatException('Invalid type review check: $title');
        }
        check = ElemCheck(
          choices: List.unmodifiable(choices!),
          answerIndex: index,
          reveal: reveal.join('\n'),
        );
      }
      pages.add(ElemScreen(
        title: title,
        lines: List.unmodifiable(lines),
        check: check,
        figureOpen: false,
      ));
      lines = <ElemLine>[];
      choices = null;
      answer = null;
      reveal = <String>[];
    }

    for (final rawLine in raw.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      if (RegExp(r'^스텝 \d+\.').hasMatch(line)) {
        flush();
        title = line;
      } else if (line.startsWith('질문:')) {
        lines.add(tea(line.substring('질문:'.length).trim()));
      } else if (line.startsWith('보기:')) {
        choices = line.substring('보기:'.length).split(' / ').map((s) => s.trim()).toList();
      } else if (line.startsWith('정답:')) {
        answer = line.substring('정답:'.length).trim();
      } else if (line.startsWith('호롱:')) {
        final text = line.substring('호롱:'.length).trim();
        if (answer != null) {
          reveal.add(text);
        } else {
          lines.add(tea(text));
        }
      } else if (line.startsWith('학생:')) {
        lines.add(stu(line.substring('학생:'.length).trim()));
      } else {
        throw FormatException('Unrecognized type review line: $line');
      }
    }
    flush();
    return List.unmodifiable(pages);
  }

  static List<ElemScreen> parse(String raw) {
    if (raw.trim().isEmpty) return const [];
    final keyPoints = <String>[];
    final pages = <(String, List<ElemLine>)>[];
    String? title;
    var lines = <ElemLine>[];
    void flush() {
      if (title != null && lines.isNotEmpty) pages.add((title, lines));
      lines = <ElemLine>[];
    }

    for (final rawLine in raw.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('@')) continue;
      if (line.startsWith('## ')) {
        flush();
        title = line.substring(3).trim();
        continue;
      }
      if (line.startsWith('#')) continue;
      final m = _tag.firstMatch(line);
      if (m == null) {
        if (title != null) lines.add(intro(line));
        continue;
      }
      final tag = m[1]!;
      final text = m[2]!.trim();
      if (text.isEmpty) continue;
      if (tag == '핵심') {
        keyPoints.add(text);
        continue;
      }
      title ??= '풀이 요령';
      final l = switch (tag) {
        '호롱' || '호롱이' || '선생님' => tea(text),
        '학생' => stu(text),
        '요점' => coreBox(text),
        '주의' || '왜' => whyBox(text),
        '기억' => rememberBox(text),
        _ => intro(text),
      };
      lines.add(l);
    }
    flush();
    return [
      for (final (t, ls) in pages) ElemScreen(title: t, lines: ls, keyPoints: List.unmodifiable(keyPoints), figureOpen: false),
    ];
  }

  static final _tag = RegExp(r'^(호롱이|호롱|선생님|학생|문제|핵심|요점|주의|왜|기억)\s*[:：]\s*(.*)$');
}
