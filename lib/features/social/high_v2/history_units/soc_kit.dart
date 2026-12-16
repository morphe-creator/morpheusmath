// ════════════════════════════════════════════════════════════════════
//  사회 과목 단원 원고 도구 (UI 코드 아님)
//  한 단원 = 개념(쉬운 예 → 개념학습 → 개념대화) → Step 1 · 2(설명 2화면 → 확인 질문 2화면 → 변형 풀이)
//          → [게임] → 실전(합답형 + 자료 결합) → 심화(모의고사 참고 유형)
//  난이도: 개념 · Step = 내신 · 핵심 원리 중심 / 실전 · 심화 = 학력평가 · 모의고사 참고 유형
// ════════════════════════════════════════════════════════════════════
import 'package:morpheusmath/features/social/high_v2/units/kit.dart';

export 'package:morpheusmath/features/social/high_v2/units/kit.dart';

/// 설명 화면 원고: a = 일상 · 원리 문단, b = 자료 짚기 문단, s = 폰 가로용 압축, key = 핵심 정리 카드(2줄 이내)
typedef Ex = ({String a, String b, String s, List<String> key});
Ex ex(String a, String b, String s, [List<String> key = const []]) => (a: a, b: b, s: s, key: key);

/// 확인 질문 원고: ask → reply(학생 답) → ok(확인) + trap(흔한 함정 · 보기별 해설), s = 폰 가로용 압축
typedef Ck = ({String ask, String reply, String ok, String trap, String s});
Ck ck(String ask, String reply, String ok, String trap, String s) => (ask: ask, reply: reply, ok: ok, trap: trap, s: s);

Color _dark(Color c) => Color.lerp(c, const Color(0xFF000000), .28)!;

List<ScreenSpec> _dialogue(SubjArea area, List<MaterialSpec> q, List<MaterialSpec> sol, Ex e1, Ex e2, Ck c1, Ck c2, {List<MaterialSpec>? q2}) {
  final tone = area.color, keyC = _dark(area.color);
  return [
    dataExplain(q, explain: e1.a, more: [e1.b], explainShort: e1.s, key: e1.key, tone: tone, keyColor: keyC, go: '자료를 하나씩 짚어 볼게요  ›', tab: 0),
    dataExplain(sol, explain: e2.a, more: [e2.b], explainShort: e2.s, key: e2.key, tone: tone, keyColor: keyC, tab: 1),
    dataCheck(sol, ask: c1.ask, reply: c1.reply, confirm: c1.ok, more: [c1.trap], confirmShort: c1.s, ack: '이해했어요 ✓', go: '한 문제 더 확인할게요  ›', tab: 1),
    dataCheck(q2 ?? q, ask: c2.ask, reply: c2.reply, confirm: c2.ok, more: [c2.trap], confirmShort: c2.s, tab: 0),
  ];
}

/// 분류형 Step: 지문(자료 1) + 진술 표(자료 2) → "해당 분류만 있는 대로" 변형 (주제 × 대상 분류 × 배열)
StepSpec clsStep({
  required SubjArea area,
  required String title,
  required String kind,
  IconData icon = Icons.fact_check_rounded,
  required String hint,
  required List<String> cats,
  required List<CaseTopic> topics,
  required String head,
  required String catHead,
  String passageKind = '사례',
  required String stem,
  required String bubble,
  required String trap,
  List<String>? hints,
  required Ex e1,
  required Ex e2,
  required Ck c1,
  required Ck c2,
}) {
  List<MaterialSpec> mats(int t, {bool sol = false}) =>
      classifyMats(topics[t], cats, statementHead: head, catHead: catHead, passageKind: passageKind, sol: sol, hi: sol ? const {0, 1, 2, 3} : const {}, caption: sol ? '$head마다 $catHead 하나씩' : null);
  return StepSpec(
    title: title,
    kind: kind,
    icon: icon,
    hint: hint,
    dialogue: _dialogue(area, mats(0), mats(0, sol: true), e1, e2, c1, c2, q2: mats(1)),
    rule: classifyRule(cats: cats, topics: topics, stem: stem, statementHead: head, passageKind: passageKind, catHead: catHead, bubble: bubble, trapDefault: trap, hints: hints),
  );
}

/// 수치형 Step: 같은 자료 묶음 q(문제용) / sol(풀이 표시) 로 설명 · 확인 후 rule 로 수치 변형
StepSpec numStep({
  required SubjArea area,
  required String title,
  required String kind,
  IconData icon = Icons.calculate_rounded,
  required String hint,
  required List<MaterialSpec> q,
  required List<MaterialSpec> sol,
  required Ex e1,
  required Ex e2,
  required Ck c1,
  required Ck c2,
  required VariantRule rule,
}) =>
    StepSpec(title: title, kind: kind, icon: icon, hint: hint, dialogue: _dialogue(area, q, sol, e1, e2, c1, c2), rule: rule);

/// 단원 하나를 데이터로 조립한다.
UnitSpec socUnit({
  required SubjArea area,
  required String badge,
  required String title,
  required String conceptTitle,
  required String conceptHint,
  required String deepLabel,
  required List<(IconData, String)> tiles,
  required String tilesCap,
  required String exExplain,
  required String exShort,
  required String exSay,
  required String exReply,
  required String exThen,
  required List<MaterialSpec> learn,
  required String learnIntro,
  required List<String> learnPoints,
  required List<MaterialSpec> talkMat,
  required String talkAsk,
  required String talkReply,
  required String talkConfirm,
  required String talkSummary,
  required StepSpec s1,
  required StepSpec s2,
  required List<MockItem> mock,
  required String deepTitle,
  required String deepHint,
  required List<MaterialSpec> deepMat,
  required String deepSay,
  required List<String> deepLines,
  GameSpec? game,
  List<(String, String)> terms = const [],
  String termsIntro = '옛이야기를 듣듯 이 단원의 **핵심 용어**부터 하나씩 풀어 볼게요.',
  List<String> termsPoints = const [],
}) =>
    UnitSpec(
      area: area,
      badge: badge,
      title: title,
      conceptTitle: conceptTitle,
      conceptHint: conceptHint,
      deepLabel: deepLabel,
      game: game,
      concept: [
        exampleScreen([IconSceneSpec(tiles, caption: tilesCap)], explain: exExplain, explainShort: exShort, say: exSay, reply: exReply, then: exThen),
        learnScreen(learn, intro: learnIntro, points: learnPoints, tone: area.color, more: terms.isNotEmpty),
        if (terms.isNotEmpty) termScreen(terms, intro: termsIntro, points: termsPoints, tone: area.color),
        talkScreen(talkMat, ask: talkAsk, reply: talkReply, confirm: talkConfirm, summary: talkSummary),
      ],
      steps: [s1, s2],
      mock: mock,
      practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
      deepTitle: deepTitle,
      deepHint: deepHint,
      deep: [
        deepScreen(deepMat, say: deepSay, formula: [for (final l in deepLines) ln(l, size: 21, bold: true, center: true, color: _dark(area.color))], tone: area.color, subject: '모의고사형'),
      ],
    );

/// 핵심 용어 정리 카드 화면 (개념학습 2): 용어 4개씩 표 한 장 → 2장 이상이면 좌측 탭 전환
const kTermHead = ['용어', '뜻 · 예'];

List<TableSpec> termTables(List<(String, String)> terms) {
  final n = (terms.length / 4).ceil();
  final per = (terms.length / n).ceil();
  return [
    for (var k = 0; k < n; k++)
      tb([
        kTermHead,
        for (final t in terms.skip(k * per).take(per)) [t.$1, t.$2],
      ], flex: [3, 8], dense: true, cap: n == 1 ? '핵심 용어 카드' : '핵심 용어 카드 ${'①②③'[k]}'),
  ];
}

ScreenSpec termScreen(List<(String, String)> terms, {required String intro, List<String> points = const [], Color tone = kGreen}) => ScreenSpec(
      materials: termTables(terms),
      blocks: [
        BubbleB(['**핵심 용어** · $intro']),
        if (points.isNotEmpty) CardB([for (final p in points) ln('· $p', size: 20)], tone: tone),
      ],
      actions: const [
        [ActionS('개념대화로 확인하기  ›', kind: Act.primary)],
      ],
    );

/// 표 짧게 쓰기
TableSpec tb(List<List<String>> rows, {List<int>? flex, bool dense = false, Map<int, Color> hi = const {}, String? cap}) => TableSpec(rows, colFlex: flex, dense: dense, hiRows: hi, caption: cap);

/// 지문 짧게 쓰기
PassageSpec ps(List<(String, String)> e, {String kind = '지문', String? title, Map<int, Color> hi = const {}}) => PassageSpec(e, kind: kind, title: title, hi: hi);
