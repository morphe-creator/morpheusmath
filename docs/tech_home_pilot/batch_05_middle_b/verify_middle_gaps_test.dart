import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  for (var n=27;n<=30;n++) {
    final id='THM-$n';
    const folder='docs/tech_home_pilot/batch_05_middle_b';
    test('$id 대화와 네 단계 문제 및 요약 검증', () {
      final converted=convertSocialConceptTxt(File('$folder/$id.txt').readAsStringSync().replaceFirst('@교과 기술·가정','@교과 사회'), knownUnitIds:{id},assetExists:(p)=>File(p).existsSync());
      expect(converted.ok,isTrue,reason:converted.issues.join(' | '));
      expect(converted.prompts,3);
      expect(converted.recapItems,2);
      final b=parsePracticeTxt(File('$folder/$id.practice.txt').readAsStringSync(),expectedUnit:id);
      expect(b.questions.length,3);
      expect(b.statements.length,10);
      expect(b.draw(PracticeStage.ox,10,round:2).where((q)=>q.truth).length,5);
      expect(b.pool(PracticeStage.practicalTwo).single.sourceId,'S3');
    });
  }
}