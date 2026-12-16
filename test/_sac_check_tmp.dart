// 임시 검사기(SAC-01 검수용). flutter test --no-pub test/_sac_check_tmp.dart 로만 실행. 지워도 되는 파일.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  const dirs = {'assets/social/int1/', 'assets/social/int2/', 'assets/social/eth/', 'assets/social/sac/'};
  test('concept txt check', () {
    final files = <String>[
      for (final id in ['THT-01', 'THT-02', 'THT-03', 'THT-04', 'THT-05', 'SAC-01']) 'docs/social_concept_drafts/$id.txt',
      r'C:\Users\janghwi\AppData\Local\Temp\sac_before\SAC-01_before_fixpath.txt',
    ];
    for (final f in files) {
      final file = File(f);
      if (!file.existsSync()) {
        // ignore: avoid_print
        print('[개념] $f 없음');
        continue;
      }
      final raw = file.readAsStringSync();
      final r = convertSocialConceptTxt(raw, assetExists: (p) => File(p).existsSync(), assetDirs: dirs);
      // ignore: avoid_print
      print('[개념] ${file.uri.pathSegments.last} bytes=${file.lengthSync()} steps=${r.steps} prompts=${r.prompts} figures=${r.figures} recap=${r.recapItems} errors=${r.errorCount} warnings=${r.warningCount}');
      for (final i in r.issues) {
        // ignore: avoid_print
        print('   $i');
      }
    }
  });
  test('practice txt check', () {
    for (final id in ['THT-01', 'THT-02', 'THT-03', 'THT-04', 'THT-05', 'SAC-01']) {
      final f = File('docs/social_concept_drafts/$id.practice.txt');
      try {
        final bank = parsePracticeTxt(f.readAsStringSync(), expectedUnit: id);
        final w = reviewPracticeBank(bank);
        // ignore: avoid_print
        print('[연습] $id bytes=${f.lengthSync()} parse=OK warnings=${w.length}');
        for (final x in w) {
          // ignore: avoid_print
          print('   경고: $x');
        }
      } catch (e) {
        // ignore: avoid_print
        print('[연습] $id parse 실패: $e');
      }
    }
  });
}
