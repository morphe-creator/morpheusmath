import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_manuscripts.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_manuscript_files.dart';

void main() {
  test('영문법 서버 경로: 원고 93개 모두', () {
    expect(grammarManuscriptFamilies.length, 93);
    for (final fam in grammarManuscriptFamilies) {
      final f = grammarManuscriptContent(fam, 'pdf')!;
      expect(
        f.remotePath,
        'content/english_grammar/egr/$fam/${fam}_concept.pdf',
      );
      expect(f.recordId, '${fam}_concept_pdf');
    }
    expect(grammarManuscriptContent('E-GR-B-00', 'docx')!.isWord, isTrue);
  });

  // 사회 원고는 다시 다듬는 중이라 서버에서 내렸다(앱에 든 파일 사용).

  test('비문학 원고 서버 경로: 49단원 PDF·Word', () {
    expect(nonfictionManuscripts, hasLength(49));
    final pdf = nonfictionManuscriptContent('PH-AN-01', 'pdf')!;
    expect(
      pdf.remotePath,
      'content/nonfiction/western/PH-AN-01/PH-AN-01_unit.pdf',
    );
    expect(nonfictionManuscriptContent('PH-AN-01', 'docx')!.isWord, isTrue);
    expect(
      nonfictionManuscriptContent('PH-EA-01', 'pdf')!.remotePath,
      'content/nonfiction/eastern/PH-EA-01/PH-EA-01_unit.pdf',
    );
  });
}
