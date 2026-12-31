import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_synthetic_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_pass_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 2026-12-30: 고1 유형별 풀이 학습의 예제가 조건과 구할 것을 모두 담은 문제 문장인지,
/// 조립제법 걸음과 표가 한 칸씩 순서대로 쌓이는지, 왼쪽 맨 위에 「문제」가 보이는지 확인한다.
const _units = ['h1-polynomial', 'h1-equation', 'h1-counting', 'h1-matrix'];

ElemTwoPassTxt _read(String unit) => parseElemTwoPassTxt(
  File('docs/elementary_concepts/$unit.guide.txt').readAsStringSync(),
);

List<String> _cells(String part) =>
    part.trim().isEmpty ? <String>[] : part.split(',').map((c) => c.trim()).toList();

num _num(String s) {
  final t = s.replaceAll('−', '-').trim();
  if (t.contains('/')) {
    final p = t.split('/');
    return num.parse(p[0]) / num.parse(p[1]);
  }
  return num.parse(t);
}

void main() {
  test('고1 유형별 풀이 학습 60유형의 예제는 완전한 문제 문장이다', () {
    var count = 0;
    for (final unit in _units) {
      final txt = _read(unit);
      expect(txt.issues, isEmpty, reason: txt.issues.join('\n'));
      for (final g in txt.guides) {
        final ex = g.pass.workedExample;
        expect(ex, isNotNull, reason: '$unit ${g.id}');
        final p = ex!.prompt.trim();
        count++;
        expect(
          RegExp(r'(구하시오|하시오|나타내시오|판별하시오|구하여라)\.?(\s*\([^)]*\))?$').hasMatch(p),
          isTrue,
          reason: '$unit ${g.id}: 구할 것이 드러나는 문장으로 끝나야 해요 → $p',
        );
        expect(p.length, greaterThanOrEqualTo(14), reason: '$unit ${g.id}: $p');
        expect(p.contains('답은'), isFalse, reason: '$unit ${g.id}: 답을 미리 쓰지 않아요');
      }
    }
    expect(count, 60);
  });

  test('고1 유형별 풀이 학습의 모든 걸음은 보기에 정답이 있고 설명 원고가 있다', () {
    for (final unit in _units) {
      for (final g in _read(unit).guides) {
        for (var i = 0; i < g.pass.steps.length; i++) {
          final s = g.pass.steps[i];
          expect(s.answer, inInclusiveRange(0, s.choices.length - 1),
              reason: '$unit ${g.id} 걸음 ${i + 1}');
          expect(s.choices.toSet().length, s.choices.length,
              reason: '$unit ${g.id} 걸음 ${i + 1}: 보기가 겹쳐요');
          expect((s.explain ?? '').trim(), isNotEmpty,
              reason: '$unit ${g.id} 걸음 ${i + 1}: 설명 원고가 없으면 「답은 ~이에요」로 풀이 없이 답해요');
          expect(s.ask.contains('왼쪽 수'), isFalse,
              reason: '$unit ${g.id} 걸음 ${i + 1}: 「왼쪽 수」 대신 「세로줄 왼쪽」처럼 무엇을 묻는지 써요');
        }
      }
    }
  });

  test('DIV-1 · DIV-2 조립제법은 한 칸씩 쌓이고 표의 값이 계산과 맞는다', () {
    final txt = _read('h1-polynomial');
    for (final id in ['DIV-1', 'DIV-2']) {
      final steps = txt.must(id).steps;
      expect(steps.length, greaterThanOrEqualTo(9), reason: id);
      List<String>? coef;
      num? left;
      var tables = 0;
      for (var i = 0; i < steps.length; i++) {
        final b = steps[i].board;
        if (!b.startsWith(kElemSyntheticBoardPrefix)) continue;
        tables++;
        final parts = b.substring(kElemSyntheticBoardPrefix.length).split('|');
        expect(parts.length, 4, reason: '$id 걸음 ${i + 1}: $b');
        left = _num(parts[0]);
        final c = _cells(parts[1]);
        final p = _cells(parts[2]);
        final s = _cells(parts[3]);
        if (c.isEmpty) continue;
        coef = c;
        final n = c.length;
        expect(p.length, lessThanOrEqualTo(n), reason: '$id 걸음 ${i + 1}');
        expect(s.length, lessThanOrEqualTo(n), reason: '$id 걸음 ${i + 1}');
        if (p.isNotEmpty) expect(p.first, '', reason: '$id: 곱한 수 줄 첫 칸은 비어요');
        for (var k = 0; k < s.length; k++) {
          if (k == 0) {
            expect(_num(s[0]), _num(c[0]), reason: '$id: 첫 계수는 그대로 내려요');
          } else {
            expect(k < p.length && p[k].isNotEmpty, isTrue,
                reason: '$id 걸음 ${i + 1}: 합 $k번째 칸 위에 곱한 수가 없어요');
            expect(_num(p[k]), closeTo(left * _num(s[k - 1]), 1e-9),
                reason: '$id 걸음 ${i + 1}: 곱한 수 $k번째 칸');
            expect(_num(s[k]), closeTo(_num(c[k]) + _num(p[k]), 1e-9),
                reason: '$id 걸음 ${i + 1}: 합 $k번째 칸');
          }
        }
        // 한 걸음에 한 칸씩만 늘어난다.
        if (i > 0 && steps[i - 1].board.startsWith(kElemSyntheticBoardPrefix)) {
          final prev = steps[i - 1].board
              .substring(kElemSyntheticBoardPrefix.length)
              .split('|');
          final filled = (List<String> r) => r.where((x) => x.isNotEmpty).length;
          final before = filled(_cells(prev[1])) + filled(_cells(prev[2])) + filled(_cells(prev[3]));
          final now = filled(c) + filled(p) + filled(s);
          expect(now - before, inInclusiveRange(0, n),
              reason: '$id 걸음 ${i + 1}: 표가 거꾸로 가거나 한꺼번에 채워져요');
        }
      }
      expect(tables, greaterThanOrEqualTo(7), reason: '$id: 조립제법 표 걸음');
      expect(coef, isNotNull);
    }
    final d1 = txt.must('DIV-1');
    expect(d1.workedExample!.prompt, contains('x³ − 3x² + 5x − 1'));
    expect(d1.workedExample!.prompt, contains('x − 2'));
    expect(d1.steps.last.choices[d1.steps.last.answer], '몫 x² − x + 3, 나머지 5');
    expect(d1.steps[8].board, '조립제법표: 2 | 1, −3, 5, −1 | , 2, −2, 6 | 1, −1, 3, 5');
    final d2 = txt.must('DIV-2');
    expect(d2.steps[6].board, '조립제법표: 2/3 | 3, 4, −1 | , 2, 4 | 3, 6, 3');
    expect(d2.steps.last.choices[d2.steps.last.answer], '몫 x + 2, 나머지 3');
    expect(d2.steps[7].explain, contains('(3x − 2)(x + 2)'));
  });

  const capture = String.fromEnvironment('GUIDE_CAPTURE_DIR');

  Future<void> fonts(WidgetTester t) async {
    await t.runAsync(() async {
      final regular = ByteData.sublistView(
        File('assets/fonts/worksheet/GothicA1-Regular.ttf').readAsBytesSync(),
      );
      final bold = ByteData.sublistView(
        File('assets/fonts/worksheet/GothicA1-Bold.ttf').readAsBytesSync(),
      );
      for (final name in ['Roboto', 'Noto Sans KR']) {
        final loader = FontLoader(name)
          ..addFont(Future.value(regular))
          ..addFont(Future.value(bold));
        await loader.load();
      }
      final icons = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(
          File(r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf')
              .readAsBytesSync(),
        )));
      await icons.load();
    });
  }

  Future<void> save(WidgetTester t, String name) async {
    final dir = Platform.environment['GUIDE_CAPTURE_DIR'] ?? capture;
    if (dir.isEmpty) return;
    await t.runAsync(() async {
      final boundary = t.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('guide-capture')),
      );
      final image = await boundary.toImage(pixelRatio: 2);
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      Directory(dir).createSync(recursive: true);
      File('$dir/$name.png').writeAsBytesSync(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      );
      image.dispose();
    });
  }

  Future<void> tapKey(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    expect(f, findsOneWidget, reason: key);
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  for (final (unit, id) in [
    ('h1-polynomial', 'DIV-1'),
    ('h1-polynomial', 'DIV-2'),
    ('h1-matrix', 'MAT-2'),
  ]) {
    testWidgets('$id 가로 화면: 왼쪽 맨 위 「문제」에 문제 전문이 모든 단계에 보인다', (t) async {
      SharedPreferences.setMockInitialValues({});
      await fonts(t);
      t.view.physicalSize = const Size(844, 390);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final guide = _read(unit).must(id);
      final prompt = guide.workedExample!.prompt.trim();
      await t.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('guide-capture'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: ElemTwoPassView(
                problem: const ElemProblem(
                  prompt: '직접 풀 문제',
                  answer: '1',
                  explanation: '해설',
                ),
                guide: guide,
                explainFirst: true,
                onDone: () {},
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final problem = find.byKey(const ValueKey('elem-twopass-problem'));
      void checkProblem(String where) {
        expect(find.text('문제'), findsOneWidget, reason: '$id $where');
        expect(problem, findsOneWidget, reason: '$id $where');
        final texts = find.descendant(of: problem, matching: find.byType(Text));
        final rich = find.descendant(of: problem, matching: find.byType(RichText));
        final shown = [
          ...texts.evaluate().map((e) => (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText() ?? ''),
          ...rich.evaluate().map((e) => (e.widget as RichText).text.toPlainText()),
        ].join(' ');
        expect(shown.replaceAll(' ', ''), contains(prompt.replaceAll(' ', '').substring(0, 8)),
            reason: '$id $where: 왼쪽 문제 칸 → $shown');
        expect(t.takeException(), isNull, reason: '$id $where');
      }

      checkProblem('시작');
      expect(find.textContaining('오늘 같이 풀어 볼 문제는'), findsNothing);
      await save(t, '${id}_0_start');
      await tapKey(t, 'elem-twopass-explain');
      checkProblem('설명 1단계');
      for (var s = 1; s < guide.steps.length; s++) {
        await tapKey(t, 'elem-twopass-explain-next');
        checkProblem('설명 ${s + 1}단계');
        if (id != 'MAT-2' && (s == 4 || s == guide.steps.length - 2)) {
          await save(t, '${id}_explain_${s + 1}');
        }
      }
      await tapKey(t, 'elem-twopass-explain-next');
      checkProblem('설명 정리');
      await tapKey(t, 'elem-twopass-start');
      checkProblem('같이 풀기 1단계');
      await save(t, '${id}_together_1');
      for (var s = 0; s < guide.steps.length; s++) {
        final btn = find.byKey(
          ValueKey('elem-twopass-choice-${guide.steps[s].answer}'),
        );
        await t.ensureVisible(btn);
        await t.tap(btn);
        await t.pumpAndSettle();
        await tapKey(t, 'elem-twopass-next');
        checkProblem('같이 풀기 ${s + 2}');
      }
      if (id == 'MAT-2') await save(t, '${id}_together_end');
    });
  }
}
