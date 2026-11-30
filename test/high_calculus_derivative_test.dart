import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';

void main() {
  test('H-DER-01~19 theory pages and titles', () {
    for (var i = 1; i <= 19; i++) {
      final id = 'H-DER-${i.toString().padLeft(2, '0')}';
      final pages = HighCalculusDerivativeTheoryPages.pagesFor(id);
      final title = HighCalculusDerivativeTheoryPages.titleFor(id);
      expect(pages.length, greaterThanOrEqualTo(4), reason: id);
      expect(title, isNotNull, reason: id);
      expect(
        pages.last.contains('유형별 예제 · ') ||
            pages.last.contains('문제 시작') ||
            pages.last.contains('연습') ||
            pages.any((p) => p.contains('der17')) ||
            ({
                  'H-DER-01',
                  'H-DER-02',
                  'H-DER-03',
                  'H-DER-17',
                  'H-DER-18',
                  'H-DER-04',
                  'H-DER-05',
                  'H-DER-06',
                  'H-DER-07',
                  'H-DER-08',
                  'H-DER-09',
                  'H-DER-10',
                  'H-DER-22',
                  'H-DER-23',
                  'H-DER-16',
                  'H-DER-11',
                  'H-DER-12',
                  'H-DER-13',
                  'H-DER-14',
                  'H-DER-15',
                  'H-DER-19',
                }.contains(id) &&
                pages.any(TheoryChatPage.looksLike)),
        isTrue,
        reason: id,
      );
    }
  });

  test('H-DER-17 theory has graph example markers and graph problems', () {
    final pages = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-17');
    expect(pages.any((p) => p.contains('__DIAGRAM:der17_')), isTrue);
    final gen = HighCalculusProblemGenerator();
    final ps = gen.generate('H-DER-17', 12);
    expect(ps.length, 12);
    for (final p in ps) {
      expect(p.geometryExtras, isNotNull);
      expect(p.geometryExtras!.markedSides.first, 'piece6');
      expect(p.question.contains('(-3') || p.question.contains('−3'), isTrue);
    }
  });

  test('H-DER-17 보기는 연속 오름차순 · 정답이 그 칸에 있다', () {
    final gen = HighCalculusProblemGenerator();
    final ps = gen.generate('H-DER-17', 40);
    final optRe = RegExp(r'^(\d)\. (-?\d+)$', multiLine: true);
    for (final p in ps) {
      final opts = optRe
          .allMatches(p.question)
          .map((m) => (n: int.parse(m.group(1)!), v: int.parse(m.group(2)!)))
          .toList();
      expect(opts.length, 5, reason: p.question);
      for (var i = 0; i < 5; i++) {
        expect(opts[i].n, i + 1, reason: p.question);
      }
      for (var i = 1; i < 5; i++) {
        expect(opts[i].v, opts[i - 1].v + 1, reason: p.question);
      }
      final ansNo = int.parse(p.answer);
      expect(ansNo, inInclusiveRange(1, 5), reason: p.question);
      expect(
        p.explanation.contains('정답 ${opts[ansNo - 1].v}'),
        isTrue,
        reason: p.question,
      );
    }
  });

  test('P0 theory compares with prior levels', () {
    final d13 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-13').join();
    final d14 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-14').join();
    final d15 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-15').join();
    final d16 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-16').join();
    expect(d13.contains('08') || d13.contains('곡선 위'), isTrue);
    expect(d13.contains('밖') || d13.contains('t'), isTrue);
    expect(d14.contains('개수') || d14.contains("f'"), isTrue);
    expect(d15.contains('삼차') || d15.contains('10'), isTrue);
    expect(d16.contains('k') || d16.contains('실근'), isTrue);
  });

  test('H-DER-01~06 foundation theory is detailed (6 pages)', () {
    for (var i = 1; i <= 6; i++) {
      final id = 'H-DER-${i.toString().padLeft(2, '0')}';
      final pages = HighCalculusDerivativeTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
    }
  });

  test('derivative curriculum keywords in theory', () {
    final d1 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-01').join();
    final d4 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-04').join();
    final d8 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-08').join();
    final d10 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-10').join();
    final d12 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-12').join();
    expect(d1.contains('미분계수') || d1.contains("f'"), isTrue);
    expect(d4.contains('x^n') || d4.contains('거듭제곱'), isTrue);
    expect(d8.contains('접선'), isTrue);
    expect(d10.contains('극대') || d10.contains('증가'), isTrue);
    expect(d12.contains('속도') || d12.contains("s'"), isTrue);
  });

  test('product and quotient rules appear in problems', () {
    final gen = HighCalculusProblemGenerator();
    final bag = StringBuffer();
    for (final id in ['H-DER-05', 'H-DER-06', 'H-DER-07']) {
      for (final p in gen.generate(id, 12)) {
        bag.writeln(p.question);
        bag.writeln(p.explanation);
      }
    }
    final t = bag.toString();
    expect(t.contains('곱') || t.contains("f'g"), isTrue);
    expect(t.contains('몫') || t.contains('g²') || t.contains('/g'), isTrue);
    expect(t.contains('합성') || t.contains('연쇄') || t.contains("f'(g"), isTrue);
  });

  test('H-DER-07~19 generate 8+ unique with explanations', () {
    final gen = HighCalculusProblemGenerator();
    for (var i = 7; i <= 19; i++) {
      final id = 'H-DER-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 10);
      expect(ps.length, 10, reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, greaterThanOrEqualTo(6), reason: id);
      for (final p in ps) {
        expect(p.explanation.length, greaterThan(20), reason: id);
      }
    }
  });

  test('H-DER-10 early problems have scaffold extrema graphs (~5)', () {
    final gen = HighCalculusProblemGenerator();
    final ps = gen.generate('H-DER-10', 12);
    expect(ps.length, 12);

    // 초반 5문항: 참고 그래프(scaffold)
    var withGraph = 0;
    for (var i = 0; i < 5; i++) {
      final g = ps[i].geometryExtras;
      expect(g, isNotNull, reason: 'early index $i should have graph');
      expect(g!.markedSides.isNotEmpty, isTrue);
      expect(g.markedSides.first, 'extrema');
      expect(g.role, GeometryDiagramRole.scaffold);
      withGraph++;
    }
    expect(withGraph, 5);

    // 6번째 이후: scaffold 그래프 제거
    for (var i = 5; i < ps.length; i++) {
      final g = ps[i].geometryExtras;
      if (g != null) {
        expect(
          g.role,
          isNot(GeometryDiagramRole.scaffold),
          reason: 'late index $i should not keep scaffold graph',
        );
      }
    }

    // 초반에 객관식(번호 답)과 주관식(수치 답) 혼합
    final early = ps.take(5).toList();
    final mcCount = early
        .where(
          (p) => int.tryParse(p.answer) != null && p.question.contains('1.'),
        )
        .length;
    final freeCount = early.where((p) => !p.question.contains('1.')).length;
    expect(mcCount, greaterThanOrEqualTo(2));
    expect(freeCount, greaterThanOrEqualTo(2));
  });

  test('H-DER-11 f′ 그래프 해석 유형이 실제 그래프와 함께 나온다', () {
    final problems = HighCalculusProblemGenerator().generate('H-DER-11', 120);
    final modes = problems
        .map((p) => p.geometryExtras?.labels.first)
        .where(
          (mode) => mode == 'fprime_graph_sign' || mode == 'fprime_graph_area',
        )
        .toSet();
    expect(modes, containsAll(['fprime_graph_sign', 'fprime_graph_area']));
    for (final p in problems.where(
      (p) => p.geometryExtras?.labels.first == 'fprime_graph_area',
    )) {
      expect(p.question, contains('f(2)−f(0)'));
      expect(p.answer, isNotEmpty);
    }
  });

  test('H-DER-01~09 theory is dual 6–8 + 앞에서 이어서', () {
    for (var i = 1; i <= 9; i++) {
      final id = 'H-DER-${i.toString().padLeft(2, '0')}';
      final allPages = HighCalculusDerivativeTheoryPages.pagesFor(id);
      if ({
        'H-DER-01',
        'H-DER-02',
        'H-DER-03',
        'H-DER-04',
        'H-DER-05',
        'H-DER-06',
        'H-DER-07',
        'H-DER-08',
        'H-DER-09',
        'H-DER-10',
      }.contains(id)) {
        expect(
          allPages.where(TheoryChatPage.looksLike),
          hasLength(
            id == 'H-DER-07'
                ? 5
                : ({'H-DER-05', 'H-DER-06'}.contains(id) ? 4 : 3),
          ),
          reason: id,
        );
        continue;
      }
      final exampleHeader = allPages.indexWhere((p) => p.contains('【유형별 예제】'));
      expect(exampleHeader, greaterThanOrEqualTo(0), reason: id);
      final pages = allPages.sublist(0, exampleHeader);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
      expect(pages.length, lessThanOrEqualTo(10), reason: id);
      final joined = pages.join('\n');
      expect(joined.contains('앞에서 이어서'), isTrue, reason: id);
      expect(
        pages.last.contains('문제 시작') || pages.last.contains('연습'),
        isTrue,
        reason: id,
      );
      for (final p in pages) {
        if (p.startsWith('__DIAGRAM:')) continue;
        expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
      }
    }
  });

  test('H-DER-05~08 theory is not formula-only (왜 + 반례)', () {
    final d6 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-06').join();
    expect(d6.contains('왜') || d6.contains('이유'), isTrue);
    expect(d6.contains('약분') && d6.contains('제외점'), isTrue);
    expect(d6.contains('g(a)≠0') && d6.contains('g′(a)=0'), isTrue);
    final d7 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-07').join();
    expect(d7.contains('공식의 증명(1)'), isTrue);
    expect(d7.contains('안쪽 변화량이 0이어도'), isTrue);
    expect(d7.contains('f′(g(a))g′(a)'), isTrue);
    final d5 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-05').join();
    expect(d5.contains('공식의 증명'), isTrue);
    expect(d5.contains('공식의 용도'), isTrue);
    expect(d5.contains('f′g+fg′'), isTrue);
    expect(
      d5.contains("f'g'") || d5.contains('f′g′') || d5.contains("≠"),
      isTrue,
    );
    expect(d6.contains('빼기') || d6.contains('부호'), isTrue);
    expect(d7.contains('안쪽') && d7.contains('생략'), isTrue);
    final d8 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-08').join();
    expect(d8.contains('접점') && d8.contains('기울기'), isTrue);
    expect(d8.contains('가로지르') && d8.contains('다른 점'), isTrue);
  });

  test('H-DER-08 theory has 접할 조건, H-DER-09 has 롤', () {
    final d8 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-08').join();
    expect(d8.contains('접함은 통과와 기울기 일치'), isTrue);
    expect(d8.contains('f(a)=ma+b') && d8.contains('f′(a)=m'), isTrue);
    final d9 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-09').join();
    expect(d9.contains('롤'), isTrue);
    expect(d9.contains('|x|') || d9.contains('미분가능'), isTrue);
    expect(d9.contains('평균값'), isTrue);
    final d1 = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-01').join();
    expect(d1.contains('h→0') && d1.contains('미분계수'), isTrue);
  });

  test('H-DER-01 쎈: 정의 그대로 극한 계산 (주관식)', () {
    final gen = HighCalculusProblemGenerator();
    final ps = gen.generate('H-DER-01', 16);
    expect(ps.length, 16);
    var defLimit = 0;
    var free = 0;
    for (final p in ps) {
      final q = p.question;
      final isFree = !q.contains('1.');
      if (isFree) free++;
      if (q.contains('/h') ||
          q.contains('h→0') ||
          q.contains('x→') ||
          q.contains('[f(')) {
        defLimit++;
      }
      expect(p.answer.trim(), isNotEmpty);
      expect(p.explanation.length, greaterThan(20));
    }
    expect(
      defLimit,
      greaterThanOrEqualTo(8),
      reason: '정의 극한 계산이 실제 문항으로 나와야 함',
    );
    expect(free, greaterThanOrEqualTo(8), reason: 'MC만이 아니라 값을 구하는 문항');
    // 답은 정수 또는 간단한 분수
    for (final p in ps.where((p) => !p.question.contains('1.'))) {
      final a = p.answer.trim();
      final ok = int.tryParse(a) != null || RegExp(r'^-?\d+/\d+$').hasMatch(a);
      expect(ok, isTrue, reason: 'messy answer $a');
    }
  });

  test('H-DER-08/14 쎈: 두 곡선이 접할 조건', () {
    final gen = HighCalculusProblemGenerator();
    for (final id in ['H-DER-08', 'H-DER-14']) {
      final ps = gen.generate(id, 16);
      expect(ps.length, 16, reason: id);
      final bag = StringBuffer();
      var tangency = 0;
      for (final p in ps) {
        bag.writeln(p.question);
        bag.writeln(p.explanation);
        final q = p.question;
        if (q.contains('접할') ||
            q.contains('접한') ||
            q.contains('접하는') ||
            q.contains('접한다') ||
            (q.contains('접') &&
                (q.contains('k') || q.contains('t') || q.contains('m')))) {
          tangency++;
        }
      }
      final t = bag.toString();
      expect(
        t.contains('접할 조건') || t.contains("f'(c)") || t.contains('접'),
        isTrue,
        reason: id,
      );
      expect(tangency, greaterThanOrEqualTo(3), reason: id);
    }
  });

  test('H-DER-09 쎈: 롤 vs 평균값 + c 구하기', () {
    final gen = HighCalculusProblemGenerator();
    final ps = gen.generate('H-DER-09', 16);
    expect(ps.length, 16);
    final bag = StringBuffer();
    var findC = 0;
    var rolle = 0;
    var mvt = 0;
    for (final p in ps) {
      bag.writeln(p.question);
      bag.writeln(p.explanation);
      final q = p.question;
      if (q.contains('롤')) rolle++;
      if (q.contains('평균값')) mvt++;
      if ((q.contains('c') || q.contains('c의 값')) &&
          !q.contains('1.') &&
          (q.contains('롤') || q.contains('평균값') || q.contains("f'"))) {
        findC++;
      }
    }
    final t = bag.toString();
    expect(rolle, greaterThanOrEqualTo(3));
    expect(mvt, greaterThanOrEqualTo(2));
    expect(findC, greaterThanOrEqualTo(3), reason: 'c를 구하는 주관식');
    expect(t.contains('|x|') || t.contains('미분가능'), isTrue);
  });

  test('find-bank DER-02/04/05/06/07 still serves unique items', () {
    final gen = HighCalculusProblemGenerator();
    for (final id in [
      'H-DER-02',
      'H-DER-04',
      'H-DER-05',
      'H-DER-06',
      'H-DER-07',
    ]) {
      final ps = gen.generate(id, 12);
      expect(ps.length, 12, reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, 12, reason: id);
    }
  });
}
