/// 모페스쿨 공용 학습지(Word · PDF) 표준 모델.
///
/// 과목마다 화면 데이터 구조는 다르지만, 학습지로 뽑을 때는 모두 이 표준 모델로 옮긴다.
/// - 글자 마크업: `**굵게**`, `$수식$`(안쪽 `^{}` · `_{}` · `\frac{}{}` · `\sqrt{}` · `\text{}`).
/// - 개념 파트는 [ConceptBlock] 목록(요약용 · 설명용 두 갈래), 문제 파트는 [ProblemSource] 목록.
library;

import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Widget;

/// 문서 유형: 요약 Word/PDF · 설명 Word/PDF
enum WorksheetDocType {
  summary('요약'),
  explanation('설명');

  const WorksheetDocType(this.label);
  final String label;
}

/// 출력 구성: 개념만 · 개념+문제 · 문제만
enum WorksheetComposition {
  conceptOnly('개념만'),
  conceptAndProblems('개념+문제'),
  problemsOnly('문제만');

  const WorksheetComposition(this.label);
  final String label;
  bool get hasConcept => this != problemsOnly;
  bool get hasProblems => this != conceptOnly;
}

/// 출력 포맷
enum WorksheetFormat {
  docx('Word', 'docx'),
  pdf('PDF', 'pdf');

  const WorksheetFormat(this.label, this.ext);
  final String label, ext;
}

/// 문항 세부 유형: 개념 확인 · 실전 객관식 · 서술형
enum WorksheetProblemKind {
  conceptCheck('개념 확인'),
  practice('실전 객관식'),
  essay('서술형');

  const WorksheetProblemKind(this.label);
  final String label;
}

/// 문항 난이도 (시험 범위 생성기 필터). 데이터에 태그가 없으면 유형 · 출처로 추정한다(worksheet_range.dart).
enum WorksheetDifficulty {
  easy('쉬움'),
  normal('보통'),
  hard('어려움');

  const WorksheetDifficulty(this.label);
  final String label;
}

// ───────────────────────── 개념 파트 블록 ─────────────────────────

sealed class ConceptBlock {
  const ConceptBlock();
}

/// 소제목 (level 1 = 큰 제목 띠, 2 = 작은 제목)
class ConceptHeading extends ConceptBlock {
  const ConceptHeading(this.text, {this.level = 1});
  final String text;
  final int level;
}

class ConceptParagraph extends ConceptBlock {
  const ConceptParagraph(this.text);
  final String text;
}

/// 글머리(①②…) 목록
class ConceptBullets extends ConceptBlock {
  const ConceptBullets(this.items, {this.numbered = true});
  final List<String> items;
  final bool numbered;
}

/// 표: rows[0] = 머리줄. 열별 정렬은 렌더러가 내용으로 판단한다(헤더 · 라벨 · 수치 가운데 / 문장 왼쪽).
class ConceptTable extends ConceptBlock {
  const ConceptTable(this.rows, {this.caption, this.colFlex});
  final List<List<String>> rows;
  final String? caption;
  final List<int>? colFlex;
}

/// 핵심 용어 카드 (용어, 쉬운 풀이) + 기억 요령
class ConceptTermCards extends ConceptBlock {
  const ConceptTermCards(this.terms, {this.tips = const []});
  final List<(String, String)> terms;
  final List<String> tips;
}

enum DialogueSpeaker { horong, student }

/// 호롱이 ↔ 학생 대화 흐름 (설명형 전용)
class ConceptDialogue extends ConceptBlock {
  const ConceptDialogue(this.turns);
  final List<(DialogueSpeaker, String)> turns;
}

/// 개념 파트 그림 (문제 자료와 같은 래스터 경로)
class ConceptFigure extends ConceptBlock {
  const ConceptFigure(this.figure);
  final ProblemMaterial figure; // MaterialFigure → (내보내기 직전) MaterialImage
}

/// 강조 상자 (핵심 정리 · 공식 · 일상 예시)
class ConceptKeyBox extends ConceptBlock {
  const ConceptKeyBox(this.lines, {this.title});
  final List<String> lines;
  final String? title;
}

// ───────────────── 대화 · 삽화 · 확인 물음 · 키프레임 (2026-12-14) ─────────────────

/// 호롱이 ↔ 학생 대화 한 턴 (기존 [ConceptDialogue.turns] 원소와 같은 꼴)
typedef ConceptDialogueTurn = (DialogueSpeaker, String);

/// 삽화(도식) + 호롱이 · 학생 대화를 한 장면으로 묶는다. 인쇄할 때 그림과 대화가 떨어지지 않게 한 덩어리로 놓는다.
/// [figure] 는 [MaterialFigure](내보내기 직전 PNG 로 바뀜) 또는 [MaterialImage]. 그림이 없으면 대화만 찍는다.
class ConceptScene extends ConceptBlock {
  const ConceptScene({this.figure, this.turns = const [], this.caption});
  final ProblemMaterial? figure;
  final List<ConceptDialogueTurn> turns;

  /// 그림 아래 한 줄 설명
  final String? caption;

  ConceptScene withFigure(ProblemMaterial? f) => ConceptScene(figure: f, turns: turns, caption: caption);
}

/// 개념 중간 확인 물음 (호롱이가 묻고 학생이 고른다).
/// 학생용(정답 없음)은 물음 · 보기 · 답 칸, 정답 · 해설 포함이면 정답과 호롱이 반응을 찍는다.
class ConceptQuestion extends ConceptBlock {
  const ConceptQuestion(this.ask, {this.choices = const [], this.answerIndex, this.answerText, this.reaction = const [], this.figure, this.lead});
  final String ask;
  final List<String> choices;
  final int? answerIndex;

  /// 보기가 없는 물음의 모범 답 (보기가 있으면 [answerIndex] 로 만든다)
  final String? answerText;

  /// 정답 뒤 호롱이 반응 · 해설
  final List<String> reaction;
  final ProblemMaterial? figure;

  /// 물음 앞 호롱이 안내 (자료 읽는 법 등)
  final String? lead;

  bool get hasAnswer => (answerIndex != null && answerIndex! >= 0 && answerIndex! < choices.length) || (answerText ?? '').trim().isNotEmpty;

  /// 정답 표기 (예: `② 증발`)
  String get answerLabel {
    if (answerIndex != null && answerIndex! >= 0 && answerIndex! < choices.length) return '${circled(answerIndex! + 1)} ${choices[answerIndex!]}';
    return answerText ?? '';
  }

  ConceptQuestion withFigure(ProblemMaterial? f) =>
      ConceptQuestion(ask, choices: choices, answerIndex: answerIndex, answerText: answerText, reaction: reaction, figure: f, lead: lead);
}

/// 키프레임 한 컷: 그림(없으면 글자 칸) + 단계 캡션
class FigureStripCut {
  const FigureStripCut({this.figure, required this.label, this.detail});
  final ProblemMaterial? figure;

  /// 단계 캡션 (예: `① 온도 20 °C · 액체`)
  final String label;

  /// 그림이 없을 때 칸 안에 쓰는 설명
  final String? detail;

  FigureStripCut withFigure(ProblemMaterial? f) => FigureStripCut(figure: f, label: label, detail: detail);
}

/// 과학 애니메이션 · 실험 조작을 진행값 2~3컷으로 멈춰 가로 한 줄에 나란히 놓는다 (인쇄용 정지 표현).
class ConceptFigureStrip extends ConceptBlock {
  const ConceptFigureStrip(this.cuts, {this.title, this.note = kFigureStripNote});
  final List<FigureStripCut> cuts;
  final String? title;

  /// 아래 안내 (null 이면 생략)
  final String? note;
}

const kFigureStripNote = '앱에서 직접 움직이며 확인해 보세요';

// ───────────────────────── 문제 파트 ─────────────────────────

sealed class ProblemMaterial {
  const ProblemMaterial();
}

class MaterialTable extends ProblemMaterial {
  const MaterialTable(this.rows, {this.caption});
  final List<List<String>> rows;
  final String? caption;
}

/// 지문 · 사례 · 대화 (라벨, 본문)
class MaterialPassage extends ProblemMaterial {
  const MaterialPassage(this.entries, {this.title});
  final List<(String, String)> entries;
  final String? title;
}

/// 그림 자료 (그래프 · 스펙트럼 · 주기율표 …) — 내보내기 직전에 [WorksheetFigureRasterizer] 가 PNG 로 바꾼다.
/// [build] 는 앱 화면과 똑같은 자료 카드 위젯(예: 템플릿 `MaterialCard(m)`)을 만든다.
class MaterialFigure extends ProblemMaterial {
  const MaterialFigure(this.key, this.build, {this.aspect = 5 / 4, this.caption, this.altText});
  final String key;
  final Widget Function() build;

  /// 가로 : 세로
  final double aspect;
  final String? caption;

  /// 그림을 못 그렸을 때(래스터라이저 없음 · 실패) 개념 파트에 대신 쓰는 글 (없으면 그림을 뺀다)
  final String? altText;
}

/// 래스터화된 그림 (PNG)
class MaterialImage extends ProblemMaterial {
  const MaterialImage(this.png, this.pxWidth, this.pxHeight, {this.caption});
  final Uint8List png;
  final int pxWidth, pxHeight;
  final String? caption;
  double get aspect => pxWidth / pxHeight;
}

/// <보기> ㄱ · ㄴ · ㄷ
class MaterialBogi extends ProblemMaterial {
  const MaterialBogi(this.items, {this.title = '보기', this.labels});
  final List<String> items;
  final String title;
  final List<String>? labels;

  String labelAt(int index, {String fallback = 'ㄱㄴㄷㄹㅁ'}) =>
      labels?[index] ?? fallback[index % fallback.length];
}

/// 학습지 문항 하나.
class WorksheetProblem {
  const WorksheetProblem({
    required this.kind,
    required this.stem,
    this.materials = const [],
    this.choices = const [],
    this.answerIndex,
    this.answerText,
    this.explanation = const [],
    this.trap,
    this.sourceLabel = '',
    String? dedupeKey,
    this.topic,
    this.difficulty,
    this.groupId,
    this.groupLead,
  }) : _key = dedupeKey;

  final WorksheetProblemKind kind;
  final String stem;
  final List<ProblemMaterial> materials;

  /// 객관식 보기 (서술형은 비움)
  final List<String> choices;
  final int? answerIndex;

  /// 서술형 모범 답안 (객관식은 null → 보기에서 만든다)
  final String? answerText;
  final List<String> explanation;
  final String? trap;

  /// 출처 표식 (예: `Step 1 · 수치 변형`, `Lv3 심화`)
  final String sourceLabel;
  final String? _key;

  /// 소단원 · 소개념 이름 (단원 [WorksheetUnitSpec.topics] 중 하나, 없으면 대단원 공통 문항)
  final String? topic;

  /// 데이터가 정한 난이도 (없으면 추정)
  final WorksheetDifficulty? difficulty;

  /// 같은 값이면 항상 함께, 연속 번호로 출제되는 묶음.
  final String? groupId;

  /// 묶음 머리말. 번호는 렌더러가 붙인다. 예: '다음 자료를 보고 물음에 답하시오.'
  final String? groupLead;

  WorksheetProblem withMaterials(List<ProblemMaterial> ms) => WorksheetProblem(
        kind: kind,
        stem: stem,
        materials: ms,
        choices: choices,
        answerIndex: answerIndex,
        answerText: answerText,
        explanation: explanation,
        trap: trap,
        sourceLabel: sourceLabel,
        dedupeKey: dedupeKey,
        topic: topic,
        difficulty: difficulty,
        groupId: groupId,
        groupLead: groupLead,
      );

  bool get hasFigure => materials.any((m) => m is MaterialFigure);

  /// 중복 판정 키: 같은 문제 글 + 같은 보기면 같은 문항으로 본다.
  String get dedupeKey => _key ?? '$stem|${choices.join('/')}';

  bool get isChoice => choices.isNotEmpty;

  /// 정답 표기 (예: `③ 25 %`, 서술형은 모범 답안)
  String get answerLabel {
    if (isChoice && answerIndex != null) {
      return '${circled(answerIndex! + 1)} ${choices[answerIndex!]}';
    }
    return answerText ?? '';
  }
}

const _circ = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨', '⑩'];
String circled(int n) => n >= 1 && n <= _circ.length ? _circ[n - 1] : '($n)';

/// 문항 공급원: 고정 풀 또는 변형 생성기.
abstract class ProblemSource {
  const ProblemSource({required this.kind, required this.label, this.topic, this.difficulty});

  /// 공급원 전체의 난이도 (문항에 따로 없을 때 범위 생성기가 쓴다. 없으면 유형으로 추정)
  final WorksheetDifficulty? difficulty;

  /// 공급원 전체가 한 소단원에 속하면 그 이름 (문항의 [WorksheetProblem.topic] 이 우선)
  final String? topic;
  final WorksheetProblemKind kind;
  final String label;

  /// 서로 다른 문항을 몇 개까지 만들 수 있는지 (생성기는 서로 다른 변형 수)
  int get capacity;

  /// 변형 생성기 여부 (수치 · 유형 변형으로 새 문항을 만든다)
  bool get isDynamic;

  /// [index] 번째 문항 (0 ≤ index < capacity). 생성기는 [seed] 로 변형 순서를 섞는다.
  WorksheetProblem problemAt(int index, {int seed = 0});
}

class FixedProblemSource extends ProblemSource {
  const FixedProblemSource({required super.kind, required super.label, required this.problems, super.topic});
  final List<WorksheetProblem> problems;
  @override
  int get capacity => problems.length;
  @override
  bool get isDynamic => false;
  @override
  WorksheetProblem problemAt(int index, {int seed = 0}) => problems[index];
}

/// 변형 생성기 공급원. [variantCount] 는 실제로 만들 수 있는 서로 다른 변형 수(어댑터가 계산).
class GeneratedProblemSource extends ProblemSource {
  GeneratedProblemSource({
    required super.kind,
    required super.label,
    required this.variantCount,
    required this.build,
    super.topic,
    super.difficulty,
  });
  final int variantCount;
  final WorksheetProblem Function(int index, int seed) build;
  @override
  int get capacity => variantCount;
  @override
  bool get isDynamic => true;
  @override
  WorksheetProblem problemAt(int index, {int seed = 0}) => build(index, seed);
}

/// 과목 묶음 (목록 · 설정 화면 그룹)
class WorksheetCourse {
  const WorksheetCourse({required this.id, required this.label, required this.gradeLabel, required this.themeColor});
  final String id;
  final String label;

  /// 예: `고1`, `중1`, `초3`
  final String gradeLabel;

  /// 과목 테마색 ARGB (표 테두리 · 제목 띠)
  final int themeColor;
}

/// 학습지 표준 단원 스펙.
class WorksheetUnitSpec {
  WorksheetUnitSpec({
    required this.id,
    required this.badge,
    required this.title,
    required this.course,
    this.subtitle = '',
    required this.summary,
    required this.explanation,
    required this.sources,
    this.notes = const [],
    this.topics = const [],
  });

  /// 기존 앱 저장 기준 단원 id (예: `통사1-08`, `mid_sci_v2_u03`, `m1-num`)
  final String id;
  final String badge;
  final String title;
  final String subtitle;
  final WorksheetCourse course;

  /// 요약형 개념 (핵심 표 · 원리 · 용어 카드)
  final List<ConceptBlock> summary;

  /// 설명형 개념 (호롱이 일상 예시 · 풀이 · 대화)
  final List<ConceptBlock> explanation;
  final List<ProblemSource> sources;

  /// 어댑터 점검 메모 (예: 그래프 자료 문항 제외 수)
  final List<String> notes;

  /// 소단원 · 소개념 목록 (시험 범위 세부 선택용, 비면 대단원 단위로만 고른다)
  final List<String> topics;

  int get themeColor => course.themeColor;
  List<ConceptBlock> conceptFor(WorksheetDocType t) => t == WorksheetDocType.summary ? summary : explanation;

  /// 문항 공급원을 바꾼 사본 (자기완결성 걸러내기 등)
  WorksheetUnitSpec withSources(List<ProblemSource> srcs, {List<String>? notes}) => WorksheetUnitSpec(
        id: id,
        badge: badge,
        title: title,
        course: course,
        subtitle: subtitle,
        summary: summary,
        explanation: explanation,
        sources: srcs,
        notes: notes ?? this.notes,
        topics: topics,
      );

  /// 개념 블록을 바꾼 사본 (그림 래스터화 결과 반영용)
  WorksheetUnitSpec withConcept(WorksheetDocType t, List<ConceptBlock> blocks) => WorksheetUnitSpec(
        id: id,
        badge: badge,
        title: title,
        course: course,
        subtitle: subtitle,
        summary: t == WorksheetDocType.summary ? blocks : summary,
        explanation: t == WorksheetDocType.explanation ? blocks : explanation,
        sources: sources,
        notes: notes,
        topics: topics,
      );
}
