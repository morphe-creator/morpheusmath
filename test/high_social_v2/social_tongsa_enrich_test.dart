// 2026-12-04 통합사회 확장 검증: 6 → 10단원 · 전 단원 핵심 용어 카드 · 누락 논점(개념 + 실전) · 한자 표기 금지
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart';
import 'package:morpheusmath/features/social/high_v2/units/soc_kit.dart' show kGlossHead;

bool _isGloss(MaterialSpec m) => m is TableSpec && m.rows.isNotEmpty && m.rows.first.join('|') == kGlossHead.join('|');

Iterable<String> _screenTexts(ScreenSpec s) sync* {
  for (final b in s.blocks) {
    if (b is BubbleB) yield* [...b.paras, ...?b.short];
    if (b is AnswerB) yield b.text;
    if (b is CardB) yield* b.lines.map((e) => e.text);
  }
  for (final m in s.materials) {
    if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
    if (m is PassageSpec) yield* [for (final e in m.entries) ...[e.$1, e.$2], ?m.title];
    if (m is FlowSpec) yield* [for (final n in m.nodes) ...[n.label, ?n.sub], ?m.title];
    if (m is BarSpec) yield* [for (final b in m.bars) b.label, ?m.caption];
  }
}

Iterable<String> _mockTexts(UnitSpec u) sync* {
  for (final it in u.mock) {
    yield* [it.title, it.stem, it.bubble, it.trap, ...it.steps, ...it.choices, for (final b in it.boxes) ...[b.text, b.reason]];
    for (final m in [...it.materials, ...it.solutionMaterials]) {
      if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
      if (m is PassageSpec) yield* [for (final e in m.entries) e.$2, ?m.title];
    }
  }
}

List<String> _glossTerms(UnitSpec u) => [
      for (final s in u.concept)
        for (final m in s.materials)
          if (_isGloss(m)) for (final r in (m as TableSpec).rows.skip(1)) r[0],
    ];

String _concept(UnitSpec u) => [for (final s in u.concept) ..._screenTexts(s)].join('\n');
String _mocks(UnitSpec u) => _mockTexts(u).join('\n');
String _all(UnitSpec u) => [
      _concept(u),
      _mocks(u),
      for (final s in [...u.deep, for (final st in u.steps) ...st.dialogue]) ..._screenTexts(s),
      for (final st in u.steps) ...() {
        final i = st.rule.build(st.rule.defaults);
        return [i.stem, i.solutionBubble, i.trapNote, ...i.solutionSteps.map((e) => e.text)];
      }(),
    ].join('\n');

void main() {
  final ts = allUnits.where((u) => u.area == SubjArea.tongsa).toList();
  UnitSpec u(String b) => ts.firstWhere((e) => e.badge == b);

  test('통합사회 10단원 구성 (01 ~ 10) · 신규 07 ~ 10 주제', () {
    expect(ts.map((e) => e.badge).toList(), [for (var i = 1; i <= 10; i++) '통사1-${i.toString().padLeft(2, '0')}']);
    expect(allUnits.length, 37);
    expect(u('통사1-07').title, contains('문화 변동'));
    expect(u('통사1-08').title, contains('복지'));
    expect(u('통사1-09').title, contains('평화'));
    expect(u('통사1-10').title, contains('인구'));
    for (final b in ['통사1-07', '통사1-08', '통사1-09', '통사1-10']) {
      final x = u(b);
      expect(x.concept.length, 4, reason: '$b 쉬운 예 → 개념학습 → 용어 카드 → 개념대화');
      expect(x.steps.length, 2);
      expect(x.mock.length, inInclusiveRange(2, 3), reason: '$b 평가원형 실전 2 ~ 3문항');
      expect(x.deep, isNotEmpty, reason: '$b 심화');
      expect(x.game, isNull, reason: '$b 게임은 03 · 05 그대로');
    }
  });

  test('통합사회 10단원 전체 핵심 용어 카드 5 ~ 8개 · 4개씩 탭 · 개념대화 바로 앞', () {
    for (final x in ts) {
      final idx = [for (var i = 0; i < x.concept.length; i++) if (x.concept[i].materials.any(_isGloss)) i];
      expect(idx, [x.concept.length - 2], reason: '${x.badge} 용어 카드 위치');
      final tabs = x.concept[idx.single].materials.where(_isGloss).cast<TableSpec>().toList();
      expect(tabs.length, 2, reason: '${x.badge} 용어 7 ~ 8개 → 4개씩 2탭');
      expect(tabs.every((t) => t.rows.length - 1 <= 4), isTrue, reason: '${x.badge} 탭당 4개 이하');
      final terms = _glossTerms(x);
      expect(terms.length, inInclusiveRange(5, 8));
      expect(terms.toSet().length, terms.length, reason: '${x.badge} 용어 중복');
    }
  });

  test('통합사회 필수 용어가 용어 카드에 모두 있음 (기존 앱 용어 이식)', () {
    const need = {
      '통사1-01': ['통합적 관점', '시간적 관점', '윤리적 관점', '삶의 질'],
      '통사1-02': ['환경 결정론', '생태 중심주의', '지속 가능 발전', '파리 협정'],
      '통사1-03': ['도시화율', '역도시화', '빨대 효과', '젠트리피케이션'],
      '통사1-04': ['과잉 금지 원칙', '침해의 최소성', '기본권 충돌', '헌법 소원', '국가 인권 위원회'],
      '통사1-05': ['기회비용', '외부 효과', '자유방임주의', '수정 자본주의', '신자유주의', 'FTA · WTO'],
      '통사1-06': ['문화 상대주의', '자문화 중심주의', '보편 윤리'],
      '통사1-07': ['문화권', '발견', '발명', '직접 전파', '간접 전파', '자극 전파', '문화 접변', '문화 지체'],
      '통사1-08': ['형식적 · 실질적 평등', '무지의 베일', '차등의 원칙', '사회 보험', '공공 부조', '공간 불평등'],
      '통사1-09': ['소극적 평화', '적극적 평화', '구조적 폭력', '문화적 폭력', '난민', '공적 개발 원조', '안전 보장 이사회', '정전 협정'],
      '통사1-10': ['인구 변천 모형', '초고령 사회', '유소년 부양비', '노년 부양비', '노령화 지수', '가채 연수', '지속 가능 발전 목표'],
    };
    for (final e in need.entries) {
      final terms = _glossTerms(u(e.key));
      expect([for (final w in e.value) if (!terms.contains(w)) w], isEmpty, reason: '${e.key} 용어 카드 누락');
    }
  });

  test('누락 핵심 논점: 개념 자료와 실전 문항에 모두 등장', () {
    const need = {
      '통사1-04': ['침해의 최소성', '헌법 소원', '국가 인권 위원회'],
      '통사1-05': ['기회비용', '케인스', '신자유주의', '대공황'],
      '통사1-07': ['발명', '간접 전파', '자극 전파', '동화', '병존', '융합'],
      '통사1-08': ['롤스', '노직', '무지의 베일', '사회 보험', '공공 부조', '사회 서비스', '공간 불평등'],
      '통사1-09': ['소극적 평화', '적극적 평화', '구조적 폭력', '거부권', '정전 협정', '7·4'],
      '통사1-10': ['고령화 사회', '초고령 사회', '노년 부양비', '노령화 지수', '가채 연수', '신재생'],
    };
    for (final e in need.entries) {
      final x = u(e.key);
      final c = _concept(x), m = _mocks(x), all = _all(x);
      final miss = [
        for (final w in e.value) ...[
          if (!all.contains(w)) '전체:$w',
          if (!c.contains(w)) '개념:$w',
          if (!m.contains(w)) '실전:$w',
        ],
      ];
      expect(miss, isEmpty, reason: '${e.key} 누락 논점');
    }
    // 그 밖의 요청 논점은 단원 어딘가(개념 · Step · 실전 · 심화)에 있어야 한다
    const extra = {
      '통사1-04': ['목적의 정당성', '수단의 적합성', '법익의 균형성', '기본권 충돌'],
      '통사1-05': ['외부 효과', '애덤 스미스', 'FTA', 'WTO', '수정 자본주의'],
      '통사1-07': ['발견', '직접 전파', '문화 지체', '문화 상대주의', '문화권'],
      '통사1-08': ['형식적 평등', '실질적 평등', '차등의 원칙', '균형 발전'],
      '통사1-09': ['직접적 폭력', '문화적 폭력', '난민', 'ODA', '안전 보장 이사회', '세계 시민', '평화 체제'],
      '통사1-10': ['인구 변천', '고령 사회', '유소년 부양비', '지속 가능 발전', 'SDGs', '저출산'],
    };
    for (final e in extra.entries) {
      final all = _all(u(e.key));
      expect([for (final w in e.value) if (!all.contains(w)) w], isEmpty, reason: '${e.key} 요청 논점');
    }
  });

  test('통합사회 실전 문항 수 · 04 · 05 보강 문항', () {
    final n = ts.fold<int>(0, (s, e) => s + e.mock.length);
    expect(n, greaterThanOrEqualTo(26));
    expect(u('통사1-04').mock.length, 4, reason: '04 = 기존 2 + 과잉 금지 · 권리 구제 2');
    expect(u('통사1-05').mock.length, 4, reason: '05 = 기존 2 + 자본주의 전개 · 기회비용 2');
  });

  test('새 원고에 한자 표기 없음 (GothicA1 깨짐 방지)', () {
    final han = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF\uF900-\uFAFF]');
    for (final x in ts) {
      final hits = _all(x).split('\n').where(han.hasMatch).toList();
      expect(hits, isEmpty, reason: '${x.badge} 한자: ${hits.join(' / ')}');
    }
  });
}
