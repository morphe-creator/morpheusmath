import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/tech_home/tech_home_recap_note.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';

void main() {
  const title = '빗물 알림을 여러 기술로 설계하기';
  const footnote = '비 오는 날 통행 안내 · 가상 자료를 같은 조건 안에서 비교';

  for (final size in [const Size(360, 800), const Size(1024, 540)]) {
    testWidgets('노트: 배경과 글씨 대비 및 설명 줄바꿈 ${size.width}', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.4)),
              child: ConceptRecapView(
                title: title,
                recap: const ConceptRecap(
                  intro: ['시험 자료를 확인해 봐요.'],
                  imageCaption: '판단 순서',
                  imagePath: 'assets/tech_home/THM-22_F99.png',
                  items: [
                    ConceptRecapItem(
                      question: '무엇부터 할까요?',
                      point: '먼저 목적을 확인해요.',
                    ),
                  ],
                ),
                imageBuilder: techHomeRecapFigureBuilder('THM-22', title),
                onBack: () {},
                onFinish: () {},
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final bar = t.widget<AppBar>(find.byType(AppBar));
      expect(bar.titleTextStyle!.color, const Color(0xFF1A2332));
      expect(bar.iconTheme!.color, bar.titleTextStyle!.color);
      final ink = bar.titleTextStyle!.color!.computeLuminance();
      final paper = bar.backgroundColor!.computeLuminance();
      expect((paper + .05) / (ink + .05), greaterThanOrEqualTo(4.5));

      final think = find.byKey(const ValueKey('recap-think-0'));
      await t.ensureVisible(think);
      await t.tap(think);
      await t.pumpAndSettle();
      final open = find.byKey(const ValueKey('recap-open-figure'));
      await t.ensureVisible(open);
      await t.tap(open);
      await t.pumpAndSettle();
      final note = find.byKey(const ValueKey('tech-home-recap-note'));
      expect(note, findsOneWidget);
      await t.ensureVisible(find.text(footnote));
      await t.pumpAndSettle();
      final body = t.widget<Text>(find.text(footnote));
      expect(body.softWrap, isNot(false));
      expect(body.maxLines, isNull);
      expect(find.text('새 조건 재시험'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  test('노트가 아닌 나머지 자료는 기존 그림을 유지한다', () {
    expect(techHomeRecapFigureBuilder('THH-11', '공학의 변화와 설계의 판단'), isNull);
    expect(
      techHomeRecapFigureBuilder('THH-01', '일상이 모여 생활문화가 되는 과정'),
      isNotNull,
    );
  });
}
