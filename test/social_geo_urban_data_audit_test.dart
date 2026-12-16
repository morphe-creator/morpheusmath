import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (id, course, qids) in [
    ('KGT-02', '한국지리 탐구', ['GEO02D', 'GEO02F']),
    ('KGT-13', '한국지리 탐구', ['GEO13D', 'GEO13F']),
    ('UFT-05', '도시의 미래 탐구', ['CITY05D', 'CITY05F']),
    ('UFT-02', '도시의 미래 탐구', ['CITY02D', 'CITY02F']),
  ]) {
    test('$id 새 자료는 앱과 학습지 후보에 함께 들어간다', () async {
      final bank = parsePracticeTxt(
        File(
          'assets/social/electives_2022/$id.practice.txt',
        ).readAsStringSync(),
        expectedUnit: id,
      );
      final unit = await loadSocialElectiveUnit(rootBundle, course, id);
      for (final (index, qid) in qids.indexed) {
        final question = bank.questions.singleWhere((q) => q.id == qid);
        final source = bank.sources[question.sourceId]!;
        final stage = index == 0
            ? PracticeStage.evidence
            : PracticeStage.practicalTwo;
        expect(question.stage, stage);
        expect(source.rows, isNotEmpty);
        final item = unit.items(stage).singleWhere((i) => i.id == '$id-$qid');
        expect(item.material, isNotNull);
        expect(item.correctOption, question.answerIndex);
        final printOptions = electiveSocialExamProblems(bank);
        expect(
          printOptions.any(
            (w) => w.sourceLabel.contains(qid) && w.materials.isNotEmpty,
          ),
          isTrue,
        );
      }
      expect(
        bank.questions.singleWhere((q) => q.id == qids.first).sourceId,
        isNot(bank.questions.singleWhere((q) => q.id == qids.last).sourceId),
      );
    });
  }
}
