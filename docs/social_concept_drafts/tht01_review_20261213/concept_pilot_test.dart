import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
const pilot = 'docs/social_concept_drafts/tht01_review_20261213';
void main() {
  test('윤리와 사상 첫 차시 원고와 요약 그림 계약', () {
    final raw = File('$pilot/THT-01.txt').readAsStringSync();
    final result = convertSocialConceptTxt(raw, knownUnitIds: {'THT-01'}, assetExists: (key) => File('$pilot/$key').existsSync());
    expect(result.ok, isTrue, reason: result.issues.join('\n'));
    expect(result.steps, 9); // 인트로 + 본편 8단계
    expect(result.prompts, 10);
    expect(result.recapItems, 7);
    expect(result.route.label, '윤리와 사상');
    expect(result.converted, contains('THT-01_F99.webp'));
    expect(ElemConceptMarkdown.parseDocument(splitConceptRecap(result.converted).body).single.plan!.unitId, 'THT-01');
  });
}


