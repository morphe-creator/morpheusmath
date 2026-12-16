// 모든 단원 × 모든 Step: 수치 변형 전수 검증 + 문제 그림 단서 금지 검증
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart';
import 'social_option_logic.dart';

Iterable<Map<String, int>> _all(List<ParamRange> ps, [int i = 0, Map<String, int> cur = const {}]) sync* {
  if (i == ps.length) {
    yield cur;
    return;
  }
  for (var x = ps[i].min; x <= ps[i].max; x += ps[i].step) {
    yield* _all(ps, i + 1, {...cur, ps[i].name: x});
  }
}

void main() {
  test('단원 카탈로그 구조 (통합사회 10 · 사회·문화 6 · 생윤 · 정법 · 경제 7단원 = 37단원, 게임 10종)', () {
    final badges = allUnits.map((u) => u.badge).toList();
    expect(badges.toSet().length, badges.length, reason: '배지 중복 금지');
    expect(allUnits.length, 37, reason: '통사 10 + 생윤 7 + 사문 6 + 정법 7 + 경제 7');
    const nUnits = {SubjArea.tongsa: 10, SubjArea.ethics: 7, SubjArea.soccul: 6, SubjArea.polilaw: 7, SubjArea.econ: 7};
    for (final a in socialAreas) {
      final us = allUnits.where((u) => u.area == a).toList();
      expect(us.map((u) => u.badge.substring(u.badge.length - 2)).toList(), [for (var i = 1; i <= nUnits[a]!; i++) i.toString().padLeft(2, '0')], reason: '${a.label} 01~${nUnits[a]} 순서');
      final g = us.where((u) => u.game != null).toList();
      expect(g.length, 2, reason: '${a.label} 인터랙션 게임 2개');
      expect(g.every((u) => u != us.first && u != us.last), isTrue, reason: '${a.label} 게임은 중간 단원');
    }
    expect(allUnits.where((u) => u.game != null).map((u) => u.game!.title).toSet().length, 10, reason: '서로 다른 게임 10종');
    for (final u in allUnits) {
      expect(u.concept.length, inInclusiveRange(3, 5), reason: '${u.badge} 개념 노드 = 쉬운 예 → 개념학습(1~2) → [핵심 용어] → 개념대화');
      expect(conceptPhaseOf(0, u.concept.length), 0);
      expect(conceptPhaseOf(u.concept.length - 1, u.concept.length), 2);
      expect(u.steps.length, 2, reason: '${u.badge} Step 1 · 2');
      expect(u.deep, isNotEmpty, reason: '${u.badge} 심화(확장) 노드');
      expect(u.deepLabel, isNotNull, reason: '${u.badge} 확장 띠');
      expect(u.steps.map((s) => s.kind).toSet().length, 2, reason: '${u.badge} Step 자료 종류 다양성');
      expect(u.mock.length, greaterThanOrEqualTo(2), reason: '${u.badge} 실전 2문항 이상');
      expect(u.mock.map((e) => e.form).toSet(), MockForm.values.toSet(), reason: '${u.badge} 실전 = 합답형 + 자료 결합');
      expect(u.practiceTool.any((a) => a.label == '연습장'), isTrue, reason: '${u.badge} 연습장 필기 토글');
    }
  });

  test('설명 우선 → 확인 질문: 설명(질문 없음) 2화면 이상 → 확인 질문 2화면 이상, 깊이 있는 대화', () {
    for (final u in allUnits) {
      final first = u.concept.first.blocks;
      expect(first.whereType<BubbleB>().first.paras.length, 2, reason: '${u.badge} 개념 첫 화면 = 설명 먼저 + 질문');
      expect(first.whereType<BubbleB>().first.paras.join().length, greaterThan(150), reason: '${u.badge} 개념 첫 화면 일상 장면 설명');
      for (var si = 0; si < u.steps.length; si++) {
        final d = u.steps[si].dialogue;
        final ctx = '${u.badge} Step ${si + 1}';
        final nExp = d.takeWhile((e) => e.blocks.whereType<AnswerB>().isEmpty).length;
        expect(nExp, greaterThanOrEqualTo(2), reason: '$ctx 설명 화면 2개 이상(일상 장면 → 자료 짚기)');
        final checks = d.skip(nExp).toList();
        expect(checks.length, greaterThanOrEqualTo(2), reason: '$ctx 확인 질문 2개 이상(핵심 + 흔한 함정)');
        expect(checks.every((e) => e.blocks.whereType<AnswerB>().length == 1), isTrue, reason: '$ctx 확인 질문마다 학생 답 하나');
        expect(d[nExp - 1].actions.single.single.label, contains('이해했는지 확인해 볼게요'), reason: '$ctx 마지막 설명 화면 버튼');
        for (var i = 0; i < nExp; i++) {
          expect(d[i].actions.single.single.kind, Act.primary, reason: '$ctx 설명 $i 버튼');
          final bb = d[i].blocks.whereType<BubbleB>().first;
          expect(bb.paras.length, 2, reason: '$ctx 설명 $i = 일상 · 원리 문단 + 자료 짚기 문단');
          expect(bb.paras.join().length, greaterThan(150), reason: '$ctx 설명 $i 충분한 설명');
          expect(bb.short, isNotNull, reason: '$ctx 설명 $i 폰 가로용 압축 설명');
        }
        for (final c in checks) {
          final conf = c.blocks.whereType<BubbleB>().last;
          expect(conf.paras.length, 2, reason: '$ctx 확인 = 확인 + 흔한 함정 · 보기별 해설');
          expect(conf.paras.join().length, greaterThan(110), reason: '$ctx 확인 해설 충분');
        }
        expect(d.map((e) => e.materials.length).toSet().length, 1, reason: '$ctx 같은 자료 묶음');
        expect(d.map((e) => e.tab).toSet().length, greaterThanOrEqualTo(2), reason: '$ctx 설명 중 자료 탭을 옮기며 짚기');
      }
    }
  });

  test('조판 규칙: 유니코드 첨자·½·√·날 ^ 금지, 수식은 \$..\$ 로', () {
    final bad = RegExp('[₀-₉⁰-⁹²³½√]');
    Iterable<String> texts(ScreenSpec s) sync* {
      for (final b in s.blocks) {
        if (b is BubbleB) yield* [...b.paras, ...?b.short];
        if (b is AnswerB) yield b.text;
        if (b is CardB) yield* b.lines.map((e) => e.text);
      }
      for (final m in s.materials) {
        if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
        if (m is FlowSpec) yield* [for (final n in m.nodes) ...[n.label, ?n.sub], ...m.edges, ?m.title];
        if (m is BarSpec) yield* [for (final b in m.bars) b.label, ?m.caption];
        if (m is GraphSpec) yield* [for (final l in m.labels) l.text, ?m.caption];
      }
    }
    for (final u in allUnits) {
      final all = <String>[
        for (final s in [...u.concept, ...u.deep, for (final st in u.steps) ...st.dialogue]) ...texts(s),
        for (final it in u.mock) ...[it.stem, it.bubble, it.trap, ...it.steps, ...it.choices, for (final b in it.boxes) ...[b.text, b.reason]],
        for (final st in u.steps) ...[() {
          final i = st.rule.build(st.rule.defaults);
          return [i.stem, i.solutionBubble, i.trapNote, ...i.solutionSteps.map((e) => e.text), ...texts(ScreenSpec(materials: [...i.questionMaterials, ...i.solutionMaterials]))];
        }()].expand((e) => e),
      ];
      for (final t in all) {
        expect(bad.hasMatch(t), isFalse, reason: '${u.badge} 유니코드 첨자/근호 금지: "$t"');
        final outside = t.split(r'$').asMap().entries.where((e) => e.key.isEven).map((e) => e.value).join();
        expect(outside.contains('^'), isFalse, reason: '${u.badge} 수식 밖 ^ 금지: "$t"');
        expect('\$'.allMatches(t).length.isEven, isTrue, reason: '${u.badge} \$ 짝: "$t"');
      }
    }
  });

  test('실전(수능·모의고사형) 문항 논리', () {
    for (final u in allUnits) {
      for (var i = 0; i < u.mock.length; i++) {
        checkMockLogic(u.mock[i], '${u.badge} 실전 ${i + 1}');
      }
    }
  });

  for (final u in allUnits) {
    for (var si = 0; si < u.steps.length; si++) {
      test('${u.badge} Step ${si + 1} 변형 전수 검증', () {
        final r = u.steps[si].rule;
        expect(r.valid(r.defaults), isTrue, reason: '기본값 유효');
        var n = 0;
        for (final p in _all(r.params)) {
          if (!r.valid(p)) continue;
          final inst = r.build(p);
          expect(inst.questionMaterials.every((m) => m.isCleanForQuestion), isTrue, reason: '$p 문제 그림 단서 금지');
          expect(inst.solutionMaterials.any((m) => !m.isCleanForQuestion), isTrue, reason: '$p 해설 그림에는 풀이 표시가 있어야 함');
          expect(inst.stem.contains('^'), isFalse, reason: '$p 발문에 날 ^ 표기 금지');
          if (inst.choices != null) {
            checkChoiceLogic(inst, '$p');
            n++;
            continue;
          }
          n++;
          checkNumericLogic(inst, '$p');
          final opts = buildOptions(inst);
          expect(opts.length, 5, reason: '$p');
          expect(opts.toSet().length, 5, reason: '$p 중복 보기');
          expect([...opts]..sort(), opts, reason: '$p 오름차순');
          expect(opts.every((o) => o > 0), isTrue, reason: '$p 양수 보기');
          expect(opts.contains(inst.correct), isTrue, reason: '$p 정답 포함');
          expect(inst.correct, greaterThan(0), reason: '$p');
          expect(inst.solutionSteps, isNotEmpty);
        }
        expect(n, greaterThanOrEqualTo(16), reason: '유효 변형 수');
        // ignore: avoid_print
        print('${u.badge} Step ${si + 1}: 변형 $n개');
      });
    }
  }
}
