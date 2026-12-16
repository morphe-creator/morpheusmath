import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/math_script/math_script.dart';

void main() {
  group('식 파서', () {
    test('다항식 · 분수 · 곱셈 생략', () {
      final f = parseExpr('x^4 - 4/3x^3');
      expect(f.eval(1), closeTo(-1 / 3, 1e-12));
      expect(f.eval(2), closeTo(16 - 32 / 3, 1e-12));
      expect(parseExpr('4x^2(x-1)').eval(2), closeTo(16, 1e-12));
      expect(parseExpr('x²−1').eval(3), closeTo(8, 1e-12));
      expect(parseExpr('-x^2').eval(3), closeTo(-9, 1e-12));
      expect(parseExpr('2^-1').eval(0), closeTo(0.5, 1e-12));
      expect(parseExpr('x^(1/2)').eval(4), closeTo(2, 1e-12));
      expect(parseExpr('(x-1)^2/2').eval(3), closeTo(2, 1e-12));
    });

    test('도함수: (x^4-4/3x^3)\' = 4x^2(x-1)', () {
      final f = parseExpr('x^4 - 4/3x^3');
      final d = f.derivative();
      final g = parseExpr('4x^2(x-1)');
      for (final x in [-2.0, -0.5, 0.0, 0.7, 1.0, 3.0]) {
        expect(d.eval(x), closeTo(g.eval(x), 1e-9), reason: 'x=$x');
      }
      expect(parseExpr('(x+1)/(x-2)').derivative().eval(0), closeTo(-3 / 4, 1e-12));
    });

    test('함수 참조 f, f\'', () {
      final ctx = ExprContext({'f': parseExpr('x^2')});
      expect(parseExpr("f'(3)").eval(0, ctx), closeTo(6, 1e-12));
      expect(parseExpr("f'").eval(2, ctx), closeTo(4, 1e-12));
      expect(parseExpr('f(2)+1').eval(0, ctx), closeTo(5, 1e-12));
    });

    test('오류', () {
      for (final bad in ['x^', '(x+1', 'x+*2', '', '3 \$ x', 'y^2', '한글']) {
        expect(() => parseExpr(bad), throwsA(isA<ExprError>()), reason: bad);
      }
      expect(() => parseExprChecked('f(x)'), throwsA(isA<ExprError>()));
    });
  });

  group('수식 조판 조각', () {
    test('위첨자 · 분수', () {
      final p = parseMathText('f(x)=x^4-{4/3}x^{-1}');
      expect(p.whereType<MathSup>().map((e) => e.text), ['4', '-1']);
      final fr = p.whereType<MathFrac>().single;
      expect((fr.num, fr.den), ('4', '3'));
      expect(mathToPlain('x^2+{1/3}'), 'x²+1/3');
    });
  });

  group('대본 검사기', () {
    test('정상 대본 · 왼쪽 상태가 이어진다', () {
      final s = parseMathScript('''
제목: t
쪽: 하나
호롱: 시작해요.
왼쪽: 새로 | 설명
구간: -2~2
그래프: y = x^2 - 1
질문: 점을 찍을까요?
호롱: 찍어요.
점: (1, 0) | 근
호롱: 끝.
''');
      expect(s.issues, isEmpty);
      final st = s.pages.single.steps;
      expect(st[0].left.curves.length, 1);
      expect(st[0].left.caption, '설명');
      expect(st[1].left.points, isEmpty);
      expect(st[2].left.points.length, 1);
      expect(st[3].left.points.length, 1);
    });

    test('오류 목록: 식, 구간 밖 점, 모르는 줄, 보기', () {
      final s = parseMathScript('''
제목: t
호롱: 안녕
구간: -1~1
그래프: y = x^
점: (5, 0)
강조: x=9
이상한줄: 뭐
그냥 글
음영: f<0
질문: 고르세요
① 가
② 나
정답: ③
카드사용: C-없음
호롱: 다음
→ 반응
''');
      final msgs = s.issues.map((e) => e.toString()).join('\n');
      expect(msgs, contains('그래프 줄'));
      expect(msgs, contains('밖에 있어요'));
      expect(msgs, contains("알 수 없는 줄 이름 '이상한줄'"));
      expect(msgs, contains('알 수 없는 줄:'));
      expect(msgs, contains('함수 f'));
      expect(msgs, contains('보기 범위'));
      expect(msgs, contains('정의되지 않은 카드'));
      expect(msgs, contains('→ 줄은 보기'));
      expect(s.ok, isFalse);
    });

    test('점이 곡선 위가 아니면 경고, 구간 줄 없으면 경고', () {
      final s = parseMathScript('''
제목: t
호롱: 안녕
그래프: y = x^2
점: (1, 5)
''');
      expect(s.ok, isTrue);
      expect(s.warningCount, 2);
    });

    test('보기 + 반응 + 정답 뒤 칠판', () {
      final s = parseMathScript(File('assets/math_script/0725_stage2_sample.txt')
          .readAsStringSync());
      expect(s.issues, isEmpty, reason: s.issues.join('\n'));
      final q = s.pages.single.steps.last;
      expect(q.choices.length, 3);
      expect(q.answer, 1);
      expect(q.choices[1].reaction, contains('맞아요'));
      expect(q.afterLeft!.points.length, 1);
      expect(q.left.points, isEmpty);
    });

    test('카드 재사용', () {
      final s = parseMathScript('''
제목: t
카드: C-중근 | 양쪽 부호가 같으면 중근
카드사용: C-중근
카드사용: C-중근
''');
      expect(s.issues, isEmpty);
      expect(s.pages.single.steps.map((e) => e.text).toSet(), {'양쪽 부호가 같으면 중근'});
    });
  });

  group('0725 1단계 샘플', () {
    final text = File('assets/math_script/0725_stage1_demo.txt').readAsStringSync();
    final s = parseMathScript(text);

    test('오류 · 경고 없음', () {
      expect(s.issues, isEmpty, reason: s.issues.join('\n'));
      expect(s.pages.length, 7);
    });

    test('풀이 수치가 대본 그래프와 일치(f\'=4x²(x−1), 최솟값 (1,−1/3), ㄱ참 ㄴ거짓 ㄷ참, ③)', () {
      final f = parseExpr('x^4 - 4/3x^3');
      final fp = f.derivative();
      expect(fp.eval(2), closeTo(4 * 4 * 1, 1e-12));
      expect(fp.eval(1), 0);
      expect(fp.eval(0), 0);
      // ㄱ: x=0 앞뒤 f' 부호가 같다(둘 다 음수)
      expect(fp.eval(-0.1) < 0 && fp.eval(0.1) < 0, isTrue);
      // ㄴ: 최솟값이 -1/3 < 0
      expect(f.eval(1), closeTo(-1 / 3, 1e-12));
      // ㄷ: 실근 0, 4/3 (서로 다른 2개)
      expect(f.eval(0), 0);
      expect(f.eval(4 / 3), closeTo(0, 1e-12));
      // α^4 = 1 → α = 1 (f(α) = -α^4/3 = -1/3)
      for (final a in [0.5, 1.0, 2.0]) {
        final fa = a * a * a * a - 4 / 3 * a * a * a * a;
        expect(fa, closeTo(-a * a * a * a / 3, 1e-12));
      }
      expect(s.finalAnswer, '③');
      // 마지막 쪽 칠판이 위 식과 같은 것을 그린다
      final last = s.pages.last.steps.last.left;
      expect(last.curves.single.expr.eval(1), closeTo(-1 / 3, 1e-12));
      // 점 (1, -1/3) 이 α=1 쪽 칠판에 있다
      final a1 = s.pages[5].steps.last.left;
      expect(a1.points.any((p) => p.x == 1 && (p.y + 1 / 3).abs() < 1e-12), isTrue);
    });

    test('7단계 칠판 순서(점 → 음영 → x=0 강조 → 비교 → f\' · α 점선 → 4모양 → α=1)', () {
      LeftState lastOf(int i) => s.pages[i].steps.last.left;
      expect(lastOf(0).points.length, 1); // ㈎ 점
      expect(lastOf(1).shades.isNotEmpty, isTrue); // ㈏ 음영
      expect(lastOf(2).marks.first.value, 0); // x=0 강조
      expect(lastOf(2).curves.length, 2); // 부호변화 vs 중근
      expect(lastOf(3).marks.any((m) => m.dashed && m.label == 'α'), isTrue); // α 점선
      expect(s.pages[4].steps[0].left.curves.length, 4); // 후보 4모양
      expect(s.pages[4].steps[2].left.curves.length, 3); // ④ 탈락
      expect(s.pages[4].steps[4].left.curves.length, 2); // ③ 탈락
      expect(lastOf(4).curves.single.bold, isTrue); // ② 만 굵게
      expect(lastOf(5).marks.any((m) => m.value == 1), isTrue); // α=1
    });

    test('모든 대사가 한 번씩 그려진다(그래프 범위 계산 포함)', () {
      for (final p in s.pages) {
        for (final st in p.steps) {
          final v = resolveGraphView(st.left);
          expect(v.xMax > v.xMin && v.yMax > v.yMin, isTrue);
          for (final sh in st.left.shades) {
            shadeRuns(sh, st.left, v);
          }
        }
      }
    });
  });
}
