import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main(){
  for (var n=7;n<=17;n++){
    final id='THH-${n.toString().padLeft(2,"0")}';
    test('$id 형식과 문항',(){
      const dir='docs/tech_home_pilot/batch_03_high';
      final raw=File('$dir/$id.txt').readAsStringSync().replaceFirst('@교과 기술·가정','@교과 사회');
      final parsed=convertSocialConceptTxt(raw,knownUnitIds:{id},assetExists:(p)=>File(p).existsSync());
      expect(parsed.ok,isTrue,reason:parsed.issues.join(' / '));
      expect(parsed.prompts,3);
      expect(parsed.figures,3);
      expect(parsed.recapItems,2);
      final bank=parsePracticeTxt(File('$dir/practice_v2/$id.practice.txt').readAsStringSync(),expectedUnit:id);
      expect(bank.questions.length,3);
      expect(bank.statements.length,10); final ten=bank.draw(PracticeStage.ox,10,round:0); expect(ten.length,10); expect(ten.where((x)=>x.truth).length,5);
    });
  }
}
