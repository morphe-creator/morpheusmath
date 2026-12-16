// T-231 수학 모의시험: 범위 · 난이도 매핑 · 문항 변환 · O/X 5지선다 묶음 · 앱 시험 문항.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_math.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('학년 탭 · 대단원 · 소단원(레벨) 구성', () {
    final groups = MathRangeCatalog.groups();
    expect(groups.length, greaterThan(5));
    for (final g in groups) {
      for (final u in g.units) {
        expect(u.topics, isNotEmpty, reason: u.id);
        expect(u.topics.toSet().length, u.topics.length, reason: '소단원 이름 중복 ${u.id}');
        expect(u.sources.length, u.topics.length);
      }
    }
  });

  test('난이도 매핑: 기본 칸 3등분 · 심화 = 어려움', () {
    final u = MathRangeCatalog.groups().expand((g) => g.units).firstWhere((u) => u.topics.length >= 3);
    final diff = MathRangeCatalog.difficultyOf(u.id);
    final levels = MathRangeCatalog.levelsOf(u.id);
    expect(diff[levels.first.id], WorksheetDifficulty.easy);
    for (final l in levels) {
      if (l.isAdvanced) expect(diff[l.id], WorksheetDifficulty.hard);
    }
  });

  test('문항 변환: 객관식 · O/X · 주관식', () {
    final mc = mathProblemToWorksheet(
      const MathProblem(question: '2의 3제곱은?\n1. 5\n2. 6\n3. 8\n4. 9', answer: '3', explanation: '2³=8'),
      levelId: 'T', topic: 't', difficulty: WorksheetDifficulty.easy,
    )!;
    expect(mc.choices, ['5', '6', '8', '9']);
    expect(mc.answerIndex, 2);
    expect(mc.stem, '2의 3제곱은?');
    final ox = mathProblemToWorksheet(
      const MathProblem(question: '17은 15 이상인가요? (O/X)', answer: 'O', explanation: 'x', isOxQuiz: true),
      levelId: 'T', topic: 't', difficulty: WorksheetDifficulty.easy,
    )!;
    expect(ox.choices, ['O', 'X']);
    expect(ox.answerIndex, 0);
    final sa = mathProblemToWorksheet(const MathProblem(question: '3+4=?', answer: '7', explanation: ''), levelId: 'T', topic: 't', difficulty: WorksheetDifficulty.easy)!;
    expect(sa.isChoice, isFalse);
    expect(sa.answerText, '7');
  });

  test('O/X 는 5지선다(옳은 것 / 옳지 않은 것)로 묶고 단독 O/X 는 없다', () {
    WorksheetProblem ox(int n, bool yes) => mathProblemToWorksheet(
          MathProblem(question: '$n은 10 이상인가요? (O/X)', answer: yes ? 'O' : 'X', explanation: '설명$n', isOxQuiz: true),
          levelId: 'T', topic: 't', difficulty: WorksheetDifficulty.easy,
        )!;
    final list = [for (var i = 0; i < 5; i++) ox(i, i == 0), for (var i = 10; i < 15; i++) ox(i, i != 10), ox(30, true)];
    final out = bundleOxForWord(list, seed: 1);
    expect(out.length, 2);
    for (final p in out) {
      expect(p.isOxQuiz, isFalse);
      expect(p.question, anyOf(startsWith('다음 중 옳은 것은?'), startsWith('다음 중 옳지 않은 것은?')));
      expect(RegExp(r'^[1-5]\. ', multiLine: true).allMatches(p.question).length, 5);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
    }
  });

  test('실제 레벨 문항: 범위 → 앱 문항 · Word 문항 (수식 표기 유지)', () {
    final unit = MathRangeCatalog.groups().expand((g) => g.units).firstWhere((u) => u.id.startsWith('math:elementary3'));
    final range = WorksheetRange.build(WorksheetRangeSelection([unit]));
    final picked = range.pickWithUnits(range.initialCounts(20), seed: 4);
    expect(picked, isNotEmpty);
    final items = mathExamItems(picked, 10);
    expect(items, isNotEmpty);
    expect(items.every((i) => i.math && i.area.isNotEmpty && i.subArea != null), isTrue);
    final word = mathWordProblems([for (final (w, _) in picked) w], 10, seed: 4);
    expect(word, isNotEmpty);
    expect(word.every((p) => !p.isOxQuiz), isTrue);
  });
}
