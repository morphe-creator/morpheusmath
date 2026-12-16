// 2026-12-04 보강 검증: 용어 카드(단원당 5 ~ 8개) · 표현 정정 3건 · 누락 핵심 논점 보강
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/catalog.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/soc_kit.dart' show kTermHead;

UnitSpec _u(String b) => allUnits.firstWhere((u) => u.badge == b);

Iterable<String> _screenTexts(ScreenSpec s) sync* {
  for (final b in s.blocks) {
    if (b is BubbleB) yield* [...b.paras, ...?b.short];
    if (b is AnswerB) yield b.text;
    if (b is CardB) yield* b.lines.map((e) => e.text);
  }
  for (final m in s.materials) {
    if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
    if (m is PassageSpec) yield* [for (final e in m.entries) ...[e.$1, e.$2], ?m.title];
  }
}

/// 단원 전체 원고 (개념 · Step 설명/확인 · 변형 기본값 · 실전 · 심화)
String _all(UnitSpec u) => [
      for (final s in [...u.concept, ...u.deep, for (final st in u.steps) ...st.dialogue]) ..._screenTexts(s),
      for (final it in u.mock) ...[
        it.stem, it.bubble, it.trap, ...it.steps, ...it.choices,
        for (final b in it.boxes) ...[b.text, b.reason],
        for (final m in [...it.materials, ...it.solutionMaterials]) ..._screenTexts(ScreenSpec(materials: [m])),
      ],
    ].join('\n');

/// 용어 카드 화면 = '**핵심 용어**' 로 시작하는 개념 화면
ScreenSpec? _termScreen(UnitSpec u) {
  for (final s in u.concept) {
    final b = s.blocks.whereType<BubbleB>();
    if (b.isNotEmpty && b.first.paras.first.startsWith('**핵심 용어**')) return s;
  }
  return null;
}

List<(String, String)> _terms(UnitSpec u) => [
      for (final m in _termScreen(u)!.materials.whereType<TableSpec>())
        for (final r in m.rows.skip(1)) (r[0], r[1]),
    ];

void main() {
  test('모든 단원: 개념학습 뒤 핵심 용어 카드 5 ~ 8개 (쉬운 예 → 개념학습 → 용어 카드 → 개념대화)', () {
    for (final u in allUnits) {
      final ts = _termScreen(u);
      expect(ts, isNotNull, reason: '${u.badge} 용어 카드 화면');
      expect(u.concept.length, 4, reason: '${u.badge} 개념 4화면');
      expect(u.concept.indexOf(ts!), 2, reason: '${u.badge} 용어 카드 = 개념학습 다음 · 개념대화 앞');
      final tabs = ts.materials.whereType<TableSpec>().toList();
      expect(tabs, isNotEmpty);
      for (final t in tabs) {
        expect(t.rows.first, kTermHead, reason: '${u.badge} 용어 표 머리');
        expect(t.rows.length - 1, inInclusiveRange(1, 4), reason: '${u.badge} 표 한 장에 용어 4개 이하(폰 가로 잘림 방지)');
        expect(t.isCleanForQuestion, isTrue, reason: '${u.badge} 용어 표는 강조 줄 없이 흰 바탕 표');
      }
      final terms = _terms(u);
      expect(terms.length, inInclusiveRange(5, 8), reason: '${u.badge} 용어 5 ~ 8개');
      expect(terms.map((e) => e.$1).toSet().length, terms.length, reason: '${u.badge} 용어 중복 금지');
      for (final (t, d) in terms) {
        expect(d.length, inInclusiveRange(15, 44), reason: '${u.badge} "$t" 뜻풀이 길이(학생 눈높이 한두 줄)');
        expect(d.endsWith('.'), isTrue, reason: '${u.badge} "$t" 뜻풀이는 문장으로 끝맺기');
      }
      expect(ts.actions.single.single.label, contains('개념대화'), reason: '${u.badge} 용어 카드 → 개념대화');
      expect(u.concept[1].actions.single.single.label, contains('개념학습 이어서'), reason: '${u.badge} 개념학습 → 용어 카드');
    }
  });

  test('감사 지적 용어가 용어 카드에 풀이되어 있다', () {
    const need = {
      '동아1-03': ['해금', '감합 무역', '조공', '책봉', '화이관'],
      '동아1-04': ['일조편법', '지정은제', '대동법', '정묘호란', '병자호란'],
      '동아1-05': ['중체서용', '영사 재판권', '최혜국 대우'],
      '동아1-06': ['5 · 4 운동', '국공 합작', '문화 대혁명', '개혁 · 개방', '도쿄 재판'],
      '세사1-02': ['군현제', '12표법', '폴리스', '스파르타', '도편 추방제'],
      '세사1-03': ['봉건제', '농노', '카노사의 굴욕'],
      '세사1-04': ['왕권신수설', '중상주의', '명예혁명', '권리 장전'],
      '세사1-05': ['나폴레옹 법전', '대륙 봉쇄령', '빈 체제', '철혈 정책'],
      '세사1-06': ['베르사유 체제', '민족 자결주의', '볼셰비키', '신경제 정책', '시오니즘', '유럽 연합'],
    };
    need.forEach((b, ws) {
      final names = _terms(_u(b)).map((e) => e.$1).toSet();
      for (final w in ws) {
        expect(names.contains(w), isTrue, reason: '$b 용어 카드에 "$w"');
      }
    });
  });

  test('표현 정정 3건', () {
    final ea04 = _all(_u('동아1-04'));
    expect(ea04.contains('후금(청)'), isFalse, reason: '후금(청) 압축 표현 삭제');
    expect(ea04, contains('정묘호란(1627년)'));
    expect(ea04, contains('병자호란(1636년)'));
    expect(_terms(_u('동아1-04')).firstWhere((e) => e.$1 == '정묘호란').$2, allOf(contains('1627'), contains('후금'), contains('형제')));
    expect(_terms(_u('동아1-04')).firstWhere((e) => e.$1 == '병자호란').$2, allOf(contains('1636'), contains('청'), contains('군신')));

    final wh04 = _all(_u('세사1-04'));
    expect(wh04.contains('권리 장전은 1688년'), isFalse, reason: '권리 장전을 1688년 문서로 읽히는 표현 금지');
    expect(RegExp(r'권리 장전[^\n]{0,12}1688').hasMatch(wh04), isFalse);
    expect(wh04, contains('1689년'));
    expect(_terms(_u('세사1-04')).firstWhere((e) => e.$1 == '권리 장전').$2, contains('1689'));
    expect(_terms(_u('세사1-04')).firstWhere((e) => e.$1 == '명예혁명').$2, contains('1688'));

    final wh06 = _all(_u('세사1-06'));
    expect(wh06.contains('패전국의 식민지에만'), isFalse, reason: '민족 자결주의 적용 범위 정정');
    expect(wh06, contains('승전국의 식민지에는 적용되지 않았다'));
    expect(wh06, contains('동유럽'));
  });

  test('정묘호란 연표 반영: 동아1-04 연표 Step 에 1627년이 1608 ~ 1636 사이에 들어간다', () {
    final st = _u('동아1-04').steps[1];
    final inst = st.rule.build(st.rule.defaults);
    final rows = [for (final m in inst.questionMaterials.whereType<TableSpec>()) ...m.rows];
    final years = [for (final r in rows.skip(1)) r[0]];
    expect(years, containsAllInOrder(['1608년', '1627년', '1636년']));
    expect(inst.correct, 52, reason: '기본 변형 = 임진 전쟁(1592) → 청 베이징 점령(1644) 52년 유지');
  });

  test('누락 핵심 시험 논점 보강 (개념 표 + 실전 문항)', () {
    const need = {
      '동아1-04': ['정묘호란', '병자호란', '형제 관계', '군신 관계', '삼전도'],
      '동아1-06': ['5 · 4 운동', '제1차 국공 합작', '제2차 국공 합작', '중화 인민 공화국 수립', '문화 대혁명', '개혁 · 개방', '덩샤오핑', '극동 국제 군사 재판', '천황'],
      '세사1-02': ['아테네', '스파르타', '헬로트', '델로스 동맹', '펠로폰네소스'],
      '세사1-05': ['나폴레옹 법전', '대륙 봉쇄령', '빈 체제', '비스마르크', '가리발디', '독일 제국', '이탈리아 왕국'],
      '세사1-06': ['레닌', '신경제 정책', '소련', '팔레스타인', '이스라엘', '오슬로 협정', '유럽 연합', '마스트리흐트'],
    };
    need.forEach((b, ws) {
      final t = _all(_u(b));
      for (final w in ws) {
        expect(t, contains(w), reason: '$b 에 "$w"');
      }
    });
    // 실전 문항 수: 기존 2 + 보강 (동아1-04 +1 · 동아1-06 +3 · 세사1-02 +1 · 세사1-05 +2 · 세사1-06 +2)
    const nMock = {'동아1-04': 3, '동아1-06': 5, '세사1-02': 3, '세사1-05': 4, '세사1-06': 4};
    for (final u in allUnits) {
      expect(u.mock.length, nMock[u.badge] ?? 2, reason: '${u.badge} 실전 문항 수');
    }
    // 개념학습 보강 표(좌측 탭 2개)
    for (final b in nMock.keys) {
      expect(_u(b).concept[1].materials.whereType<TableSpec>().length, 2, reason: '$b 개념학습 보강 표');
    }
  });

  test('보강 실전 문항의 정답 위치가 한쪽으로 쏠리지 않는다', () {
    final combos = <String>{};
    for (final b in ['동아1-04', '동아1-06', '세사1-02', '세사1-05', '세사1-06']) {
      final u = _u(b);
      for (final it in u.mock.skip(2)) {
        if (it.form == MockForm.combo) combos.add([for (final x in it.boxes) x.truth ? 'O' : 'X'].join());
      }
    }
    expect(combos.length, greaterThanOrEqualTo(3), reason: '합답형 참 · 거짓 조합 다양성');
  });
}
