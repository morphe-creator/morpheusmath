import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_manuscripts.dart';

void main() {
  test('영문법 서버 경로: 원고 91개 모두', () {
    expect(grammarManuscriptFamilies.length, 91);
    for (final fam in grammarManuscriptFamilies) {
      final f = grammarManuscriptContent(fam, 'pdf')!;
      expect(f.remotePath, 'content/english_grammar/egr/$fam/${fam}_concept.pdf');
      expect(f.recordId, '${fam}_concept_pdf');
    }
    expect(grammarManuscriptContent('E-GR-B-00', 'docx')!.isWord, isTrue);
  });

  // 사회 원고는 다시 다듬는 중이라 서버에서 내렸다(앱에 든 파일 사용).
}
