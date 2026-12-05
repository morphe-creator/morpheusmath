// 앞 단원 6개 개념 고치기(retro, 2026-12-05) 공통 점검: 진입 O/X · 갈림 등록 · 두 번 풀이 설명 · 금지어.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/branch.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_style.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u03_math/g1u03_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u03_math/g1u03_prereq.g.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u05_math/g1u05_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1u05_math/g1u05_prereq.g.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u08_math/g2u08_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u08_math/g2u08_prereq.g.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u11_math/g2u11_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u11_math/g2u11_prereq.g.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u14_math/g2u14_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u14_math/g2u14_prereq.g.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u21_math/g3u21_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u21_math/g3u21_prereq.g.dart';

class _U {
  const _U(this.name, this.sources, this.plan, this.style, this.prereq);
  final String name;
  final Map<String, String> sources;
  final ElemLessonPlan Function(String) plan;
  final MathStyleSpec style;
  final MathPrereq prereq;
}

void main() {
  final units = [
    _U('g2u08', g2u08Sources, g2u08Plan, g2u08MathStyle, g2u08Prereq),
    _U('g2u11', g2u11Sources, g2u11Plan, g2u11MathStyle, g2u11Prereq),
    _U('g1u05', g1u05Sources, g1u05Plan, g1u05MathStyle, g1u05Prereq),
    _U('g3u21', g3u21Sources, g3u21Plan, g3u21MathStyle, g3u21Prereq),
    _U('g2u14', g2u14Sources, g2u14Plan, g2u14MathStyle, g2u14Prereq),
    _U('g1u03', g1u03Sources, g1u03Plan, g1u03MathStyle, g1u03Prereq),
  ];
  final branchRe = RegExp(r'ext:msci_branch:(\w+)');
  for (final u in units) {
    group(u.name, () {
      test('진입 O/X: 10개 이하 · 단원 틀에 연결 · 개념 id 일치 · 복습 글', () {
        final p = u.prereq;
        expect(identical(u.style.prereq, p), isTrue);
        expect(p.items.length, inInclusiveRange(1, 10));
        final ids = {for (final c in p.concepts) c.id};
        for (final it in p.items) {
          expect(ids, contains(it.conceptId), reason: it.statement);
          expect(it.explain.trim(), isNotEmpty, reason: it.statement);
        }
        for (final c in p.concepts) {
          expect(c.review, isNotEmpty, reason: c.id);
        }
      });

      test('두 번 풀이: 걸음마다 1회차 설명 글', () {
        final tps = [for (final n in u.style.nodes) if (n.twoPass != null) n.twoPass!];
        expect(tps, isNotEmpty);
        for (final tp in tps) {
          for (final st in tp.guide.steps) {
            expect((st.explain ?? '').trim(), isNotEmpty, reason: st.ask);
          }
        }
      });

      test('갈림: 원고 속 id가 모두 등록되고 짧은 흐름이 열린다(단원에 2개 이상)', () {
        for (final raw in u.sources.values) {
          u.plan(raw);
        }
        final ids = <String>{for (final raw in u.sources.values) for (final m in branchRe.allMatches(raw)) m.group(1)!};
        expect(ids.length, greaterThanOrEqualTo(2));
        for (final id in ids) {
          final b = midSciBranch(id);
          expect(b, isNotNull, reason: id);
          expect(b!.plan().steps, isNotEmpty, reason: id);
        }
      });

      test('갈림 흐름: 첫 대사부터 그림이 있다(왼쪽 판이 비지 않는다) · 그림은 모두 등록됨', () {
        for (final raw in u.sources.values) {
          u.plan(raw);
        }
        final ids = <String>{for (final raw in u.sources.values) for (final m in branchRe.allMatches(raw)) m.group(1)!};
        for (final id in ids) {
          final beats = midSciBranch(id)!.plan().steps.expand((s) => s.beats).toList();
          expect(beats.first.figure, isNotNull, reason: '$id 첫 대사에 그림');
          for (final b in beats) {
            final f = b.figure;
            if (f is ElemExternalFigure) expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
          }
        }
      });

      test('금지어 · 호롱만 말함 · 앞 학년 연결 한 줄', () {
        var link = false;
        for (final e in u.sources.entries) {
          expect(e.value.contains('장면'), isFalse, reason: e.key);
          for (final line in e.value.split('\n')) {
            expect(RegExp(r'^(학생|선생님)\s*:').hasMatch(line.trim()), isFalse, reason: '${e.key}: $line');
          }
          if (RegExp(r'(중[123]|초등)[^\n]{0,80}(배운|배웠)').hasMatch(e.value)) link = true;
        }
        expect(link, isTrue, reason: '앞 학년 개념 연결');
      });
    });
  }

  testWidgets('갈림 그림 14종(모든 인자): 여러 칸 크기에서 예외 없이 그려진다', (t) async {
    for (final u in units) {
      for (final raw in u.sources.values) {
        u.plan(raw);
      }
    }
    final figs = <String, ElemExternalFigure>{};
    for (final u in units) {
      for (final raw in u.sources.values) {
        final p = u.plan(raw);
        for (final b in p.steps.expand((s) => s.beats)) {
          final f = b.figure;
          if (f is ElemExternalFigure && f.name.contains('_br_')) figs['${f.name}:${f.args.join(',')}'] = f;
        }
      }
      for (final id in {for (final raw in u.sources.values) for (final m in branchRe.allMatches(raw)) m.group(1)!}) {
        for (final b in midSciBranch(id)!.plan().steps.expand((s) => s.beats)) {
          final f = b.figure;
          if (f is ElemExternalFigure && f.name.contains('_br_')) figs['${f.name}:${f.args.join(',')}'] = f;
        }
      }
    }
    expect({for (final k in figs.keys) k.split(':').first}.length, 14);
    for (final e in figs.entries) {
      for (final size in const [Size(420, 300), Size(300, 170), Size(640, 480)]) {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        await t.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (c) => ElemExternalFigures.build(c, e.value)))));
        await t.pump();
        expect(t.takeException(), isNull, reason: '${e.key} $size');
      }
    }
    t.view.resetPhysicalSize();
  });
}
