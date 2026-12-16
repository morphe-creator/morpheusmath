import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  test('ECO-01 concept and 62-item bank are valid, with independent fresh-source exam', () {
    final root = 'docs/social_pilots/eco01/';
    final transcript = convertSocialConceptTxt(
      File('${root}ECO-01_희소성과기회비용.txt').readAsStringSync(),
      knownUnitIds: const {'ECO-01'},
    );
    expect(transcript.issues.where((x) => x.error), isEmpty);
    expect(transcript.prompts, 4);
    final b = parsePracticeTxt(File('${root}ECO-01.practice.txt').readAsStringSync(), expectedUnit: 'ECO-01');
    final ox = b.statementPool(PracticeStage.ox);
    final e = b.statementPool(PracticeStage.evidence);
    final p = b.pool(PracticeStage.practicalOne);
    final f = b.pool(PracticeStage.practicalTwo);
    expect(ox.length, 30);
    expect(ox.where((q) => q.truth).length, 15);
    expect(e.length, 12);
    expect(e.where((q) => q.truth).length, 6);
    expect(p.length, 10);
    expect(f.length, 10);
    expect(f.map((q) => q.sourceId).toSet().length, 6);
    for (final exam in [p, f]) {
      for (var i = 0; i < 5; i++) {
        expect(exam.where((q) => q.answerIndex == i).length, 2);
      }
    }
    expect(reviewPracticeBank(b), isEmpty);
  });

  test('SAC-01 differentiates respondent counts and addresses questionnaire option design', () {
    final root = 'docs/social_pilots/sac01/';
    final transcriptSource = File('${root}SAC-01_자료수집방법_기출대응개정.txt').readAsStringSync();
    final transcript = convertSocialConceptTxt(
      transcriptSource,
      knownUnitIds: const {'SAC-01'},
      assetExists: (s) => File(s).existsSync(),
      assetDirs: const {'assets/social/sac/'},
    );
    expect(transcript.issues.where((x) => x.error), isEmpty);
    expect(transcript.prompts, 4);
    expect(transcriptSource, contains('불편하다고 답한 학생 수는 B학년이 더 적어요.'));
    final b = parsePracticeTxt(
      File('${root}SAC-01.practice.reviewed_v3_20261211.txt').readAsStringSync(),
      expectedUnit: 'SAC-01',
    );
    final f = b.pool(PracticeStage.practicalTwo).toList();
    expect(f.length, 10);
    final q = f.singleWhere((x) => x.id == 'F14');
    expect(q.sourceId, 'R5');
    expect(q.answerIndex, 4);
    expect(q.explanation, contains('20분이 두 보기에'));
    expect(q.explanation, contains('기타 선택지'));
    expect(reviewPracticeBank(b), isEmpty);
  });
}
