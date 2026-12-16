// 2026-12-04 전수 점검 · 보강 도구 (순수 데이터 조립, UI 코드 아님)
//  · 핵심 용어 카드 : 개념대화 바로 앞에 6~8개(2탭) 용어 표 + 기억 요령
//  · 호롱이 길잡이 : 실전 문항마다 ① 유형 → ② 첫 접근 → ③ 자료 해석 을 문제 앞에서 먼저 짚는다
//  · 모의고사형 심화 : 단원 범위 안의 복합 자료 해석 · 2단계 추론 문항을 실전 끝에 덧붙여 난이도를 점진적으로 올린다
// 기존 단원 원고 파일은 건드리지 않고 catalog 에서 enrich() 로 감싼다.
import '../kit.dart';

/// 단원별 핵심 용어: terms = (용어, 학생 눈높이 한 줄 풀이) 6~8개, tips = 헷갈리는 짝 · 기억 요령 2~3줄
typedef Gloss = ({List<(String, String)> terms, List<String> tips});
Gloss gloss(List<(String, String)> terms, List<String> tips) => (terms: terms, tips: tips);

/// 용어 표의 머리줄 (테스트 · 학습지 추출에서 용어 카드를 찾는 표식)
const kGlossHead = ['핵심 용어', '쉬운 풀이'];

/// 용어 표 2탭: 절반씩 나눠(3~4개씩) 작은 화면에서도 풀이가 잘리지 않게 한다.
List<TableSpec> glossaryTables(Gloss g) {
  final per = (g.terms.length / 2).ceil();
  return [
    for (var k = 0; k < 2; k++)
      TableSpec([
        kGlossHead,
        for (final t in g.terms.skip(k * per).take(per)) [t.$1, t.$2],
      ], colFlex: const [3, 7], dense: true, caption: '핵심 용어 정리 ${k + 1}/2'),
  ];
}

/// 개념학습 마지막 화면: 핵심 용어 정리 카드 (표 2탭 + 기억 요령)
ScreenSpec glossaryScreen(Gloss g, {required Color tone}) =>
    learnScreen(glossaryTables(g), intro: '**핵심 용어 정리** · 선지에 용어만 나와도 뜻이 바로 떠오르게 해요.', points: g.tips, tone: tone, size: 19);

/// 실전 문항 길잡이 (내신 실전)
MockGuide gd(String type, String approach, String read) => MockGuide(type: type, approach: approach, read: read);

/// 모의고사형 심화 문항 길잡이
MockGuide hardGd(String type, String approach, String read) => MockGuide(type: type, approach: approach, read: read, level: '모의고사형 심화');

/// 단원 보강 묶음
class UnitPlus {
  const UnitPlus({required this.gloss, required this.guides, required this.hard});
  final Gloss gloss;
  final List<MockGuide> guides; // 기존 실전 문항 순서대로
  final List<MockItem> hard; // 모의고사형 심화 (guide 필수)
}

ScreenSpec _asMore(ScreenSpec s) => ScreenSpec(
      materials: s.materials,
      scene: s.scene,
      leftBanner: s.leftBanner,
      chips: s.chips,
      blocks: s.blocks,
      actions: [
        for (final row in s.actions)
          [for (final a in row) a.label.contains('개념대화로 확인하기') ? ActionS('개념학습 이어서  ›', kind: a.kind) : a],
      ],
    );

/// 기존 단원 + 보강 → 새 단원 (원고 파일 비침습)
UnitSpec enrich(UnitSpec u, UnitPlus p) {
  assert(p.guides.length == u.mock.length, '${u.badge} 길잡이 수 = 실전 문항 수');
  final n = u.concept.length;
  return UnitSpec(
    area: u.area,
    badge: u.badge,
    title: u.title,
    conceptTitle: u.conceptTitle,
    conceptHint: u.conceptHint,
    concept: [
      for (var i = 0; i < n - 1; i++) i == n - 2 ? _asMore(u.concept[i]) : u.concept[i],
      glossaryScreen(p.gloss, tone: u.area.color),
      u.concept[n - 1],
    ],
    steps: u.steps,
    practiceTool: u.practiceTool,
    deepTitle: u.deepTitle,
    deepHint: u.deepHint,
    deep: u.deep,
    mock: [
      for (var i = 0; i < u.mock.length; i++) u.mock[i].withGuide(p.guides[i]),
      ...p.hard,
    ],
    deepLabel: u.deepLabel,
    lab: u.lab, // 역학과 에너지: Step 1 뒤 인터랙션 실험실 유지
  );
}
