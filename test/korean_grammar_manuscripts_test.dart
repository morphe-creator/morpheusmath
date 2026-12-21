import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_manuscripts.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';

void main() {
  test('모든 단원·총괄평가에 Word 원고 경로가 있다', () {
    expect(koreanGrammarManuscriptRelPaths.length, 43);
    expect(
      koreanGrammarManuscriptAssetPath('KG-PH-02-T'),
      'docs/korean_grammar/applied_manuscripts/KG-PH/KG-PH-02_자음의_체계_내용정리.docx',
    );
    expect(
      koreanGrammarManuscriptAssetPath('KG-PH-R1-P')!.contains('총괄평가_1세트'),
      isTrue,
    );
    expect(
      koreanGrammarManuscriptAssetPath('KG-ST-06-T'),
      'docs/korean_grammar/applied_manuscripts/KG-ST/KG-ST-06_인용_표현_내용정리.docx',
    );
    expect(
      koreanGrammarManuscriptAssetPath('KG-ST-06-P'),
      koreanGrammarManuscriptAssetPath('KG-ST-06-T'),
    );
  });

  test('반영 원고 43개가 앱 자산으로 열린다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final entry in koreanGrammarManuscriptRelPaths.entries) {
      final path = '$koreanGrammarManuscriptAssetDir/${entry.value}';
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1000), reason: path);
      final head = data.buffer.asUint8List(data.offsetInBytes, 2);
      expect(head[0], 0x50, reason: path);
      expect(head[1], 0x4B, reason: path);
    }
  });

  test('복원된 연습 선지는 다섯 개이고 메타 문장이 없다', () {
    const topics = [
      'KG-PH-01',
      'KG-PH-02',
      'KG-PH-03',
      'KG-PH-04',
      'KG-PH-05',
      'KG-PH-06',
      'KG-WD-01',
      'KG-WD-02',
      'KG-WD-03',
      'KG-WD-04',
      'KG-WD-05',
      'KG-WD-06',
      'KG-WD-07',
      'KG-WD-08',
      'KG-ST-01',
      'KG-ST-02',
      'KG-ST-03',
      'KG-ST-04',
      'KG-ST-05',
      'KG-ST-06',
      'KG-DC-01',
      'KG-DC-02',
      'KG-DC-03',
      'KG-OR-01',
      'KG-OR-02',
      'KG-OR-03',
      'KG-OR-04',
      'KG-HS-01',
      'KG-HS-02',
      'KG-HS-03',
      'KG-HS-04',
      'KG-PH-R1',
      'KG-PH-R2',
      'KG-WD-R1',
      'KG-WD-R2',
      'KG-ST-R1',
      'KG-ST-R2',
      'KG-DC-R1',
      'KG-DC-R2',
      'KG-OR-R1',
      'KG-OR-R2',
      'KG-HS-R1',
      'KG-HS-R2',
    ];
    var total = 0;
    final seenIds = <String>{};
    for (final topic in topics) {
      final items = KoreanGrammarPractice.forTopic(topic);
      expect(items, isNotEmpty, reason: topic);
      total += items.length;
      for (final item in items) {
        expect(seenIds.add(item.id), isTrue, reason: item.id);
        expect(item.question.trim(), isNotEmpty, reason: item.id);
        expect(item.question.trim().endsWith('<보기>'), isFalse, reason: item.id);
        expect(item.choices.length, 5, reason: item.id);
        expect(item.correctIndex, inInclusiveRange(0, 4), reason: item.id);
        expect(item.why.trim(), isNotEmpty, reason: item.id);
        for (final choice in item.choices) {
          expect(choice.trim(), isNotEmpty, reason: item.id);
          expect(choice.contains('핵심 조건이 아니다'), isFalse, reason: item.id);
          expect(choice.contains('설명하려는 태도'), isFalse, reason: item.id);
        }
      }
    }
    // 기존 문항 원고에 이미 있던 43개 주제의 전체 문항 수.
    expect(total, 662);
  });
}
