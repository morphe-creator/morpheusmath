// 중등 과학(새 23단원) · 단원 데이터 규칙 검사 (UI 없이): 노드 구성 · 5지선다 · 문제 그림 단서 0 · 조판 표기 · 금지 요소
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';

/// 수식 밖에 A^2 같은 위첨자 표기, 3/4 같은 슬래시 분수가 있으면 안 됨
List<String> markupProblems(String s) {
  final out = <String>[];
  if ('\$'.allMatches(s).length.isOdd) out.add('수식 \$ 짝이 맞지 않음');
  final parts = s.split('\$');
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    final inMath = i.isOdd;
    if (RegExp(r'\d\s*/\s*\d').hasMatch(p)) out.add('슬래시 분수');
    if (!inMath && p.contains('^')) out.add('수식 밖 ^');
    if (inMath && RegExp(r'\^[^{]').hasMatch(p)) out.add('^ 뒤 중괄호 없음');
  }
  return out;
}

/// 문제 자료의 내용 서명 (변형마다 자료나 묻는 것이 달라야 함)
String sig(MaterialSpec m) => switch (m) {
      TableSpec() => m.rows.map((r) => r.join(',')).join('/'),
      BarSpec() => m.bars.map((b) => b.value).join(','),
      GraphSpec() => m.shapes.map((s) => switch (s) { GLine() => s.pts.toString(), GDots() => s.pts.toString() }).join('|'),
      _ => m.runtimeType.toString(),
    };

List<num> _leadingNums(List<String> cs) {
  final r = <num>[];
  for (final c in cs) {
    final m = RegExp(r'^(\d+(?:\.\d+)?)\s*(km|cm|mm|mL|mA|m|Hz|Ω|pc|Wh|W|V|%|회|년|°C|°|kg|g|N|kcal|kPa|기압|배|초|분|시간|일|종|개|마리)$').firstMatch(c);
    if (m == null) return [];
    r.add(num.parse(m.group(1)!));
  }
  return r;
}

void main() {
  for (final u in allUnits) {
    group('${u.badge} ${u.title}', () {
      final texts = <String>[];
      test('노드 구성: 개념학습(일상 예시 먼저) → 개념대화 → Step 1~3 → 인터랙션 · 심화', () {
        expect(u.study.length, greaterThanOrEqualTo(3));
        expect(u.study.first.tag, StudyTag.example, reason: '개념학습은 일상 예시부터');
        for (final s in u.study) {
          expect(s.steps.length, inInclusiveRange(2, 4), reason: '짧은 스텝 2~4줄');
          for (final st in s.steps) {
            expect(st.length, lessThanOrEqualTo(120), reason: '스텝 한 줄이 너무 김: $st');
          }
          texts..add(s.headline)..addAll(s.steps);
        }
        expect(u.dialogue.length, greaterThanOrEqualTo(4));
        expect(u.steps.length, 3);
        expect(u.interactions, isNotEmpty);
        expect(u.deep, isNotEmpty);
      });

      test('개념대화 · 자료 소통: 정답 범위 · 보기 중복 없음 · 수 보기 오름차순', () {
        final all = <(List<String>, int, String)>[
          for (final t in u.dialogue) (t.choices, t.correct, t.ask),
          for (final s in u.steps) for (final t in s.talks) (t.choices, t.correct, t.ask),
          for (final d in u.deep) if (d.ask != null) (d.choices, d.correct, d.ask!),
        ];
        for (final (cs, c, ask) in all) {
          expect(cs.length, inInclusiveRange(2, 5), reason: ask);
          expect(c, inInclusiveRange(0, cs.length - 1), reason: ask);
          expect(cs.toSet().length, cs.length, reason: '보기 중복: $ask');
          final ns = _leadingNums(cs);
          if (ns.isNotEmpty) expect(ns, [...ns]..sort(), reason: '수 보기 오름차순: $ask');
          texts..add(ask)..addAll(cs);
        }
        for (final t in u.dialogue) {
          for (var i = 0; i < t.choices.length; i++) {
            texts.add(t.reactionFor(i));
          }
        }
        for (final s in u.steps) {
          for (final t in s.talks) {
            texts..add(t.explain)..addAll(t.hints.values);
            if (t.lead != null) texts.add(t.lead!);
            expect(t.lead, isNotNull, reason: '전 단원 자료 소통은 설명 우선(lead) 필수: ${t.ask}');
            expect(t.lead!.trim().length, greaterThan(20), reason: 'lead가 너무 짧음: ${t.ask}');
            if (t.keyPoint != null) texts.add(t.keyPoint!);
          }
        }
      });

      for (var si = 0; si < u.steps.length; si++) {
        test('Step ${si + 1} 변형 풀이 전수: 5지 · 양수 · 중복 없음 · 오름차순 · 정답 포함 · 깔끔한 수 · 문제 그림 단서 0 · 해설 그림 표시', () {
          final st = u.steps[si];
          final pool = st.rule.all();
          expect(pool.length, greaterThanOrEqualTo(6), reason: '변형 문제가 6개 이상');
          expect(pool.any((p) => p.keys.every((k) => p[k] == st.rule.defaults[k])), isTrue, reason: '기본값도 유효해야 함');
          final stems = <String>{};
          for (final p in pool) {
            final inst = st.rule.build(p);
            final o = buildOptions(inst);
            expect(o.length, 5);
            expect(o.toSet().length, 5);
            expect(o.every((x) => x > 0), isTrue);
            expect(o, [...o]..sort());
            expect(o.contains(inst.correct), isTrue);
            if (inst.unit == '%') expect(o.every((x) => x <= 100), isTrue, reason: '비율 보기는 100 % 이하 $p');
            for (final x in o) {
              expect(x == x.roundToDouble() || (x * 10) == (x * 10).roundToDouble(), isTrue, reason: '깔끔한 숫자: $x');
            }
            expect(inst.questionMaterials.every((m) => m.isCleanForQuestion), isTrue, reason: '문제 그림에 강조·보조선·라벨 금지 $p');
            expect(inst.solutionMaterials.any((m) => !m.isCleanForQuestion), isTrue, reason: '해설 그림에는 표시가 있어야 함 $p');
            stems.add('${inst.stem}|${inst.correct}|${inst.questionMaterials.map(sig).join(';')}');
            texts..add(inst.stem)..add(inst.trap)..addAll(inst.solution.map((e) => e.text));
          }
          expect(stems.length, pool.length, reason: '변형마다 문제가 달라야 함');
        });
      }

      test('조판 표기: 수식 밖 ^ 금지 · 슬래시 분수 금지 · \$ 짝', () {
        for (final d in u.deep) {
          texts..add(d.headline)..add(d.answerNote);
          for (final (a, b) in d.cards) {
            texts..add(a)..add(b);
          }
        }
        final bad = <String>[];
        for (final t in texts) {
          final p = markupProblems(t);
          if (p.isNotEmpty) bad.add('$p ← $t');
        }
        expect(bad, isEmpty, reason: bad.join('\n'));
        expect(texts.length, greaterThan(100));
      });

      test('WebP 에셋: 모두 존재 · 150KB 이하 · 확장자 .webp', () {
        final assets = {for (final s in u.study) s.image.asset, for (final t in u.dialogue) t.image.asset, for (final d in u.deep) d.image.asset};
        for (final a in assets) {
          expect(a.endsWith('.webp'), isTrue, reason: a);
          final f = File(a);
          expect(f.existsSync(), isTrue, reason: a);
          expect(f.lengthSync(), lessThanOrEqualTo(150 * 1024), reason: a);
        }
      });
    });
  }

  test('금지 요소: 은설/흑설 말풍선 · 고양이 귀 없음 (소스 전체)', () {
    for (final f in Directory('lib/features/science/mid_sci_v2').listSync(recursive: true).whereType<File>()) {
      final s = f.readAsStringSync();
      for (final w in ['은설', '흑설', '고양이 귀', 'cat_ear', 'catEar']) {
        expect(s.contains(w), isFalse, reason: '${f.path} 에 $w');
      }
    }
  });
}
