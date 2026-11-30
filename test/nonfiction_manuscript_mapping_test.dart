import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_manuscript_files.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

void main() {
  test('비문학 61단원 모두 서버 원고 경로가 있다', () {
    expect(nonfictionManuscripts, hasLength(61));
    expect(
      {for (final file in nonfictionManuscripts) file.unitId},
      {for (final unit in NonfictionCatalog.units) unit.id},
    );
    for (final unit in NonfictionCatalog.units) {
      final pdf = nonfictionManuscriptContent(unit.id, 'pdf');
      final word = nonfictionManuscriptContent(unit.id, 'docx');
      expect(pdf, isNotNull, reason: unit.id);
      expect(word, isNotNull, reason: unit.id);
      final branch = unit.tradition == NonfictionTradition.eastern
          ? 'eastern'
          : 'western';
      expect(
        pdf!.remotePath,
        'content/nonfiction/$branch/${unit.id}/${unit.id}_unit.pdf',
      );
      expect(
        word!.remotePath,
        'content/nonfiction/$branch/${unit.id}/${unit.id}_unit.docx',
      );
      expect(pdf.recordId, '${unit.id}_unit_pdf');
      expect(word.isWord, isTrue);
      expect(pdf.displayName, endsWith('.pdf'));
      expect(word.displayName, endsWith('.docx'));
    }
    expect(
      nonfictionManuscriptContent('PH-AN-03', 'docx')!.displayName,
      '고대-3_소크라테스.docx',
    );
    expect(
      nonfictionManuscriptContent('PH-EA-01', 'docx')!.displayName,
      '동양고대-1_공자.docx',
    );
  });
}
