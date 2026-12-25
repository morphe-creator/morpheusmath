import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('humanities ethics 12 units load, shuffle cleanly, and keep pairs apart', () async {
    const course = '인문학과 윤리';
    expect(isSocialElectiveAvailable(course), isTrue);
    final chapters = await loadSocialElectiveCatalog(rootBundle, course);
    expect(chapters.map((c) => c.id), [
      for (var i = 1; i <= 12; i++) 'HUE-${i.toString().padLeft(2, '0')}',
    ]);

    final shuffledAnswerCounts = List<int>.filled(5, 0);
    var orderChangedStages = 0;
    var optionOrderChangedQuestions = 0;
    var totalPracticalQuestions = 0;

    for (final chapter in chapters) {
      final unit = await loadSocialElectiveUnit(rootBundle, course, chapter.id);
      expect(unit.plan.unitId, chapter.id);
      final image = await rootBundle.load(unit.recap!.imagePath);
      expect(image.lengthInBytes, greaterThan(1000));

      // Bank counts: 24 OX + 24 evidence + 10 F = 58 statements
      expect(unit.bank.statementPool(PracticeStage.ox).length, 24, reason: '${chapter.id} ox bank');
      expect(unit.bank.statementPool(PracticeStage.evidence).length, 24, reason: '${chapter.id} ev bank');

      // Check errorPhrase/correction validity on all X statements
      for (final s in unit.bank.statements.values) {
        if (!s.truth) {
          expect(s.errorPhrase, isNotNull, reason: '${chapter.id} ${s.id}');
          expect(s.correction, isNotNull, reason: '${chapter.id} ${s.id}');
          expect(s.correction, isNot(s.errorPhrase), reason: '${chapter.id} ${s.id}');
          final idx = s.text.indexOf(s.errorPhrase!);
          expect(idx, greaterThanOrEqualTo(0), reason: '${chapter.id} ${s.id}');
          expect(s.text.indexOf(s.errorPhrase!, idx + 1), -1, reason: '${chapter.id} ${s.id}');
        }
      }

      final counts = <String, int>{};
      for (final stage in PracticeStage.values) {
        final r0 = unit.items(stage, round: 0);
        final r0Again = unit.items(stage, round: 0);
        expect(r0.map((e) => e.id).toList(), orderedEquals(r0Again.map((e) => e.id).toList()),
            reason: '${chapter.id} ${stage.name} deterministic order');
        counts[stage.name] = r0.length;
        expect(r0, isNotEmpty, reason: '${chapter.id} ${stage.name}');

        if (stage == PracticeStage.ox) {
          expect(r0.length, 10, reason: '${chapter.id} ox');
          expect(r0.where((e) => e.isTrue).length, 5, reason: '${chapter.id} ox 5:5');
          // No paired statements in same round
          final groups = r0.map((e) => unit.bank.pairGroupOf(e.id.split('-').last)).toSet();
          expect(groups.length, r0.length, reason: '${chapter.id} ox no pairs in same round');
        }
        if (stage == PracticeStage.evidence) {
          expect(r0.length, 12, reason: '${chapter.id} evidence');
          expect(r0.where((e) => e.isTrue).length, 6, reason: '${chapter.id} evidence 6:6');
          final groups = r0.map((e) => unit.bank.pairGroupOf(e.id.split('-').last)).toSet();
          expect(groups.length, r0.length, reason: '${chapter.id} evidence no pairs in same round');
          final r1 = unit.items(stage, round: 1);
          if (r0.map((e) => e.id).join(',') != r1.map((e) => e.id).join(',')) {
            orderChangedStages++;
          }
        }
        if (stage == PracticeStage.practicalOne || stage == PracticeStage.practicalTwo) {
          expect(
            r0.every((item) => !item.wholeStatementOx && item.correctOption != null && item.options.length == 5),
            isTrue,
            reason: '${chapter.id} ${stage.name} 실전에 OX가 섞이면 안 돼요',
          );
          final byId = {for (final q in unit.bank.pool(stage)) '${unit.bank.unitId}-${q.id}': q};
          final r1 = unit.items(stage, round: 1);
          if (r0.map((e) => e.id).join(',') != r1.map((e) => e.id).join(',')) {
            orderChangedStages++;
          }
          final r0ById = {for (final item in r0) item.id: item};
          final r1ById = {for (final item in r1) item.id: item};
          for (final id in r0ById.keys) {
            totalPracticalQuestions++;
            if (r0ById[id]!.options.join('|') != r1ById[id]!.options.join('|')) {
              optionOrderChangedQuestions++;
            }
          }
          // Check 20 rounds for exact answer preservation and balanced distribution
          for (var round = 0; round < 20; round++) {
            final items = unit.items(stage, round: round);
            for (final item in items) {
              final orig = byId[item.id]!;
              expect(item.options[item.correctOption!], orig.options[orig.answerIndex!],
                  reason: '${item.id} round=$round answer text mismatch');
              shuffledAnswerCounts[item.correctOption!]++;
            }
          }
        }
      }
      // ignore: avoid_print
      print('${chapter.id} ${chapter.title} $counts recap=${unit.recap!.items.length}');
    }

    expect(orderChangedStages, greaterThanOrEqualTo(30));
    expect(optionOrderChangedQuestions, greaterThan((totalPracticalQuestions * 0.9).floor()));
    final totalShuffled = shuffledAnswerCounts.reduce((a, b) => a + b);
    // ignore: avoid_print
    print('Shuffled answer index dist (20 rounds): $shuffledAnswerCounts (total=$totalShuffled)');
    for (var i = 0; i < 5; i++) {
      final ratio = shuffledAnswerCounts[i] / totalShuffled;
      expect(ratio, inInclusiveRange(0.17, 0.23), reason: 'slot ${i + 1} ratio=$ratio');
    }
  });

  test('parsePracticeTxt rejects paired statements in same bogi', () {
    const raw = '''
@unit TST-01
@concept자료 -

@진술 X01
진술: 갑은 이성을 중시한다.
정답: O
해설: 예시.

@진술 X02
진술: 갑은 이성을 중시하지 않는다.
정답: X
짝: X01
오류구절: 중시하지 않는다
교정: 중시한다
해설: 예시.

@진술 X03
진술: 을은 절제를 중시한다.
정답: O
해설: 예시.

@문항 P01
단계: 실전1
자료: -
질문: 옳은 것만을 〈보기〉에서 고른 것은?
ㄱ: X01
ㄴ: X02
ㄷ: X03
보기: ㄱ
보기: ㄴ
보기: ㄱ, ㄴ
보기: ㄱ, ㄷ
보기: ㄴ, ㄷ
정답: 4
해설: 예시.
''';
    expect(() => parsePracticeTxt(raw), throwsFormatException);
  });
}
