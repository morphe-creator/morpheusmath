// 2026-12-04 품질 점검 보강 검증: 단원별 핵심 용어 카드 + 과목별 누락 논점(개념 · 실전) 포함 여부
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart';
import 'package:morpheusmath/features/social/high_v2/units/soc_kit.dart' show kGlossHead;

Iterable<String> _screenTexts(ScreenSpec s) sync* {
  for (final b in s.blocks) {
    if (b is BubbleB) yield* b.paras;
    if (b is AnswerB) yield b.text;
    if (b is CardB) yield* b.lines.map((e) => e.text);
  }
  for (final m in s.materials) {
    if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
    if (m is PassageSpec) yield* [for (final e in m.entries) ...[e.$1, e.$2], ?m.title];
    if (m is FlowSpec) yield* [for (final n in m.nodes) ...[n.label, ?n.sub], ?m.title];
  }
}

Iterable<String> _mockTexts(UnitSpec u) sync* {
  for (final it in u.mock) {
    yield* [it.title, it.stem, it.bubble, it.trap, ...it.steps, ...it.choices, for (final b in it.boxes) ...[b.text, b.reason]];
    for (final m in it.materials) {
      if (m is TableSpec) yield* [for (final r in m.rows) ...r];
      if (m is PassageSpec) yield* [for (final e in m.entries) e.$2];
    }
  }
}

String _allText(UnitSpec u) => [
      for (final s in [...u.concept, ...u.deep, for (final st in u.steps) ...st.dialogue]) ..._screenTexts(s),
      for (final st in u.steps) ...() {
        final i = st.rule.build(st.rule.defaults);
        return [i.stem, i.solutionBubble, i.trapNote];
      }(),
      ..._mockTexts(u),
    ].join('\n');

List<(String, String)> _glossTerms(UnitSpec u) => [
      for (final s in u.concept)
        for (final m in s.materials)
          if (m is TableSpec && m.rows.isNotEmpty && m.rows.first.join('|') == kGlossHead.join('|'))
            for (final r in m.rows.skip(1)) (r[0], r[1]),
    ];

void main() {
  test('핵심 용어 카드: 전 과목 전 단원 5~8개, 개념대화 바로 앞 (통합사회 10단원 포함)', () {
    for (final u in allUnits) {
      final idx = [for (var i = 0; i < u.concept.length; i++) if (u.concept[i].materials.any((m) => m is TableSpec && m.rows.first.join('|') == kGlossHead.join('|'))) i];
      expect(idx, [u.concept.length - 2], reason: '${u.badge} 용어 카드 = 개념대화 바로 앞 한 화면');
      final terms = _glossTerms(u);
      expect(terms.length, inInclusiveRange(5, 8), reason: '${u.badge} 용어 5~8개');
      expect(terms.map((e) => e.$1).toSet().length, terms.length, reason: '${u.badge} 용어 중복');
      for (final t in terms) {
        expect(t.$1.trim(), isNotEmpty);
        expect(t.$2.length, inInclusiveRange(8, 42), reason: '${u.badge} "${t.$1}" 풀이는 쉬운 한 줄 (8~42자)');
      }
      final g = u.concept[idx.single];
      expect(g.blocks.whereType<CardB>().single.lines.length, inInclusiveRange(2, 3), reason: '${u.badge} 기억 요령 2~3줄');
      expect(u.concept[idx.single - 1].actions.single.single.label, contains('개념학습 이어서'), reason: '${u.badge} 용어 카드 앞 화면 버튼');
    }
  });

  test('감사 지적 전문 용어는 모두 용어 카드에서 풀이', () {
    const need = {
      SubjArea.ethics: ['정언 명령', '가언 명령', '무지의 베일', '차등의 원칙', '질적 쾌락주의', '응보주의', '공리주의 형벌관', '사단', '돈오점수', '무위자연', '이기호발', '기발이승일도'],
      SubjArea.soccul: ['독립 변수', '종속 변수', '연구 윤리', '조작적 정의', '지니 계수', '로렌츠 곡선', '10분위 분배율', '상대적 빈곤', '절대적 빈곤', '용광로', '샐러드 볼', '정보 격차', '문화 지체'],
      SubjArea.polilaw: ['과잉 금지 원칙', '침해의 최소성', '법익의 균형성', '기속력', '준연동형', '병립형', '뒤베르제 법칙', '유류분', '이익 집단', '시민 단체', '재심', '항소', '국민 참여 재판'],
      SubjArea.econ: ['가격 탄력성', 'GDP 디플레이터', '마찰적 실업', '구조적 실업', '경기적 실업', '독점', '과점', '독점적 경쟁', '교역 조건', '관세', '소비자 잉여', '생산자 잉여', '안전성', '유동성', '수익성', '분산 투자'],
    };
    for (final e in need.entries) {
      final terms = [for (final u in allUnits.where((u) => u.area == e.key)) ..._glossTerms(u).map((t) => t.$1)].join('|');
      expect([for (final w in e.value) if (!terms.contains(w)) w], isEmpty, reason: '${e.key.label} 용어 카드 누락');
    }
  });

  test('과목별 누락 핵심 논점: 개념 자료와 실전 문항에 모두 등장', () {
    const need = {
      SubjArea.ethics: ['맹자', '순자', '퇴계', '율곡', '원효', '지눌', '노자', '장자', '벤담', '밀', '질적', '가언 명령', '정언 명령'],
      SubjArea.soccul: ['독립 변수', '연구 윤리', '지니 계수', '로렌츠 곡선', '상대적 빈곤', '절대적 빈곤', '용광로', '샐러드 볼', '정보 격차', '문화 지체'],
      SubjArea.polilaw: ['준연동형', '병립형', '뒤베르제', '침해의 최소성', '기속력', '이익 집단', '시민 단체', '항소', '상고', '재심', '국민 참여 재판', '유류분'],
      SubjArea.econ: ['안전성', '유동성', '수익성', '과점', '독점적 경쟁', '탄력성', '디플레이터', '마찰적', '구조적', '경기적', '관세', '소비자 잉여', '교역 조건', '복리'],
    };
    for (final e in need.entries) {
      final us = allUnits.where((u) => u.area == e.key).toList();
      final all = us.map(_allText).join('\n');
      final mocks = [for (final u in us) ..._mockTexts(u)].join('\n');
      final concept = [for (final u in us) for (final s in u.concept) ..._screenTexts(s)].join('\n');
      final miss = [
        for (final w in e.value) ...[
          if (!all.contains(w)) '전체:$w',
          if (!concept.contains(w)) '개념:$w',
          if (!mocks.contains(w)) '실전:$w',
        ],
      ];
      expect(miss, isEmpty, reason: '${e.key.label} 누락 논점');
    }
  });

  test('보강 단원 · 보강 문항 수', () {
    UnitSpec u(String b) => allUnits.firstWhere((e) => e.badge == b);
    expect(u('생윤1-07').title, contains('동양 윤리'));
    expect(u('정법1-07').title, contains('정치 과정'));
    expect(u('경제1-07').title, contains('금융'));
    final mockCount = {for (final a in socialAreas) a: allUnits.where((e) => e.area == a).fold<int>(0, (s, e) => s + e.mock.length)};
    expect(mockCount[SubjArea.tongsa]!, greaterThanOrEqualTo(26), reason: '통합사회 실전 문항 보강 (6단원 12 + 04 · 05 보강 4 + 신규 4단원 10)');
    for (final a in [SubjArea.ethics, SubjArea.soccul, SubjArea.polilaw, SubjArea.econ]) {
      expect(mockCount[a]!, greaterThanOrEqualTo(18), reason: '${a.label} 실전 문항 보강');
    }
  });
}
