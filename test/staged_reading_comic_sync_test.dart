import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_narrated_comic.dart';

void main() {
  test('철학 1~3단계 36편에 삽화가 있고 낭독 중 네 장면이 모두 도달된다', () {
    final units = StagedReadingCatalog.allUnits
        .where(
          (unit) =>
              unit.field == 'philosophy' &&
              !unit.isExam &&
              (unit.stage >= 1 && unit.stage <= 3),
        )
        .toList();
    expect(units, hasLength(36));
    final incompleteUnits = <String, Set<int>>{};

    for (final unit in units) {
      final asset = stagedReadingComicAsset(unit);
      expect(asset, isNotNull, reason: unit.id);
      expect(File(asset!).existsSync(), isTrue, reason: '$asset · ${unit.id}');

      final scenes = <int>{};
      final storySpans = philosophySpokenSpans(
        unit,
      ).where((span) => span.source == 'story');
      for (final span in storySpans) {
        scenes.add(
          stagedReadingComicScene(
            unit,
            PhilosophyPassageHighlight(
              source: span.source,
              paragraphIndex: span.paragraphIndex,
              start: span.start,
              end: span.end,
            ),
          ),
        );
      }
      if (!scenes.containsAll(<int>[0, 1, 2, 3])) {
        incompleteUnits[unit.id] = scenes;
      }
    }
    expect(incompleteUnits, isEmpty, reason: '$incompleteUnits');
  });

  testWidgets('전체화면 만화는 원래 밝기 그림과 하단 자막을 표시한다', (tester) async {
    final unit = StagedReadingCatalog.byId('SR-philosophy-S1-01')!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: StagedReadingNarratedComic(unit: unit, fullScreen: true),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('1/4'), findsOneWidget);
    expect(find.text(unit.storyParagraphs.first), findsOneWidget);
    expect(find.text(unit.storyParagraphs[1]), findsNothing);
    expect(find.byType(Opacity), findsNothing);
    final image = tester.getRect(
      find.byKey(const ValueKey('staged-reading-comic-SR-philosophy-S1-01-0')),
    );
    final caption = tester.getRect(
      find.byKey(const ValueKey('staged-reading-comic-caption-pane')),
    );
    final sceneLabel = tester.getRect(
      find.byKey(const ValueKey('staged-reading-comic-scene-label')),
    );
    expect(caption.top, greaterThanOrEqualTo(image.bottom));
    expect(sceneLabel.right, lessThanOrEqualTo(image.left));
    final captionText = tester.getRect(find.text(unit.storyParagraphs.first));
    expect(caption.contains(captionText.center), isTrue);
    expect(tester.takeException(), isNull);
  });
}
