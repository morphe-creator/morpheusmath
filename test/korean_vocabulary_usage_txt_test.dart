import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/korean_nonfiction_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_usage.dart';
import 'package:morpheusmath/features/korean/presentation/korean_nonfiction_term_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_sense_block.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_sense_lessons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all nonfiction IDs and 20 specific senses resolve from editable TXT',
    () async {
      final text = await rootBundle.loadString(KoreanVocabularyUsage.asset);
      final usage = KoreanVocabularyUsage.parse(text);
      expect(
        usage.nonfiction.keys,
        unorderedEquals(KoreanNonfictionVocabulary.all.map((term) => term.id)),
      );
      expect(usage.nonfiction, hasLength(119));
      expect(usage.senses, hasLength(20));
      final entries = await KoreanVocabularyTrainingRepository.load();
      for (final item in usage.senses.entries) {
        final (key, n) = item.key;
        final matching = entries.where(
          (e) => '${e.word}|${e.homonymNumber}' == key,
        );
        expect(matching, isNotEmpty, reason: '$key #$n');
        final lesson = matching.first.senseLessons[n - 1];
        expect(lesson.example, item.value, reason: '$key #$n');
        expect(lesson.gloss, isNotEmpty);
      }
      expect(
        KoreanNonfictionVocabulary.byId('econ-sunk').stageId,
        'kv:nfic:econ-sunk',
      );
    },
  );

  test('BOM, tab columns and duplicate rejection', () {
    final parsed = KoreanVocabularyUsage.parse(
      '\uFEFF# 주석\r\nn\tecon-sunk\t0\t환불되지 않는 표는 매몰비용이다.',
    );
    expect(parsed.nonfiction['econ-sunk'], contains('매몰비용'));
    expect(
      () => KoreanVocabularyUsage.parse(
        'n\tecon-sunk\t0\t하나\nn\tecon-sunk\t0\t둘',
      ),
      throwsFormatException,
    );
    expect(
      () => KoreanVocabularyUsage.parse('t\t좋다|0\t0\t예문'),
      throwsFormatException,
    );
    expect(KoreanVocabularyUsage.visible('이 글에서는 ‘수요’의 뜻과 쓰임을 살펴본다.'), isNull);
    expect(KoreanVocabularyUsage.visible('시험을 끝낸 뒤에 결과를 발표했다.'), isNotNull);
  });

  testWidgets('nonfiction shows edited example at the learning entry point', (
    tester,
  ) async {
    final usage = (await tester.runAsync(KoreanVocabularyUsage.load))!;
    await tester.pumpWidget(
      MaterialApp(
        home: KoreanNonfictionTermScreen(
          term: KoreanNonfictionVocabulary.byId('econ-sunk'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('어휘 사용 예시'), findsOneWidget);
    expect(find.text(usage.nonfiction['econ-sunk']!), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-nfic-start')), findsOneWidget);
  });

  testWidgets('definition-only placeholder does not render a fake example', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KoreanVocabularySenseBlock(
            lessons: [
              KoreanVocabularySenseLesson(
                gloss: '한번 지출해서 되찾을 수 없는 비용.',
                example: '이 글에서는 ‘매몰비용’의 뜻과 쓰임을 살펴본다.',
              ),
            ],
            titleColor: Colors.black,
            bodyColor: Colors.black,
          ),
        ),
      ),
    );
    expect(find.text('한번 지출해서 되찾을 수 없는 비용.'), findsOneWidget);
    expect(find.text('예문'), findsNothing);
  });
}
