import 'dart:ui' show ImmutableBuffer, instantiateImageCodecWithSize;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_course_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/review_infographics.dart';

void main() {
  for (final (grade, course) in [(1, 1), (2, 2), (3, 2)]) {
    for (final size in [const Size(1280, 720), const Size(390, 760)]) {
      testWidgets('사회 입구 → 중$grade $size → 기존 사회①·②', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SubjectLabEntryScreen(kind: SubjectLabKind.social),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final card = find.byKey(ValueKey('subject-lab-social-중$grade 사회'));
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(
          tester
              .widget<MidSocialCourseScreen>(find.byType(MidSocialCourseScreen))
              .entryGrade,
          grade,
        );
        expect(
          find.byKey(ValueKey('mid-soc-unit-ms$course-01')),
          findsOneWidget,
        );
        expect(find.text('학교 진도에 맞는 교재를 사회①·②에서 골라요.'), findsOneWidget);
        final another = course == 1 ? 2 : 1;
        await tester.tap(find.byKey(ValueKey('mid-soc-course-$another')));
        await tester.pump(const Duration(milliseconds: 150));
        expect(
          find.byKey(ValueKey('mid-soc-unit-ms$another-01')),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('뒤로'));
        await tester.pumpAndSettle();
        expect(find.byType(SubjectLabEntryScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
  test('선별한 복습 WebP 10개가 앱에서 디코딩된다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(midScienceReviewFigures, hasLength(10));
    for (final figure in midScienceReviewFigures.values) {
      final bytes = await rootBundle.load(figure.asset);
      expect(bytes.lengthInBytes, greaterThan(0), reason: figure.asset);
      final buffer = await ImmutableBuffer.fromUint8List(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final codec = await instantiateImageCodecWithSize(buffer);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThanOrEqualTo(1000));
      frame.image.dispose();
      codec.dispose();
    }
  });

  for (final (grade, firstIndex) in [(1, 0), (2, 7), (3, 15)]) {
    for (final size in [const Size(1280, 720), const Size(390, 760)]) {
      testWidgets('과학 입구 → 중$grade $size', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final card = find.byKey(ValueKey('subject-lab-science-중$grade 과학'));
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.byType(MidSciV2HomeScreen), findsOneWidget);
        expect(find.byKey(ValueKey('msciGrid$grade')), findsOneWidget);
        expect(find.byKey(ValueKey('msciUnit$firstIndex')), findsOneWidget);
        if (grade == 1 && size.width > 1000) {
          await tester.tap(find.byKey(const ValueKey('msciUnit0')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('msciReviewFigure')));
          await tester.pumpAndSettle();
          expect(find.byType(InteractiveViewer), findsOneWidget);
          expect(
            find.text(midScienceReviewFigures['mid_sci_v2_u01']!.caption),
            findsOneWidget,
          );
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('backBtn')));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const ValueKey('msciHomeBack')));
        await tester.pumpAndSettle();
        expect(find.byType(SubjectLabEntryScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final kind in SubjectLabKind.values) {
    for (final size in [
      const Size(1280, 720),
      const Size(390, 760),
      const Size(800, 360),
    ]) {
      testWidgets('${kind.name} $size: 준비 중 카드와 세로 스크롤', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(home: SubjectLabEntryScreen(kind: kind)),
        );
        await tester.pumpAndSettle();
        final first = find.byKey(
          ValueKey('subject-lab-${kind.name}-중1 ${kind.label}'),
        );
        expect(first, findsOneWidget);

        expect(find.text('이어서 하기'), findsNothing);

        final last = kind == SubjectLabKind.science
            ? '융합과학 탐구'
            : '기후변화와 지속가능한 세계';
        final scroll = find.byKey(ValueKey('subject-lab-scroll-${kind.name}'));
        await tester.scrollUntilVisible(
          find.text(last),
          260,
          scrollable: find.descendant(
            of: scroll,
            matching: find.byType(Scrollable),
          ),
        );
        await tester.ensureVisible(find.text(last));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(scroll).contains(tester.getCenter(find.text(last))),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('${kind.name} 교실 칠판 → 새 중고등 입구 → 뒤로', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (_) async => null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final room = kind == SubjectLabKind.science
          ? const ClassroomHubScreen.science()
          : const ClassroomHubScreen.social();
      await tester.pumpWidget(ProviderScope(child: MaterialApp(home: room)));
      await tester.pump();
      await tester.tap(find.text('중고등 ${kind.label}학습소'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SubjectLabEntryScreen>(find.byType(SubjectLabEntryScreen))
            .kind,
        kind,
      );
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.text('이전 ${kind.label}학습소'), findsNothing);
      if (kind == SubjectLabKind.science) {
        expect(find.text('과학학습소'), findsNothing);
        expect(find.text('과학실험소'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
