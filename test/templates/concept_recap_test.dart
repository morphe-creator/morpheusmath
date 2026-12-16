// 마지막 정리(되묻기 정리) 템플릿: 파서 · 사회 txt 변환 · 화면.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';

const _recapBlock = '''## 마지막 정리
정리그림: assets/social/eth/ETH-22_F99.webp | 사회 갈등과 소통 윤리 최종정리
호롱: 짧은 질문으로 정리해 볼게요.
되묻기: 갈등은 무조건 없애야 할까요?
보기: O | X
정답: X
핵심: 갈등은 사회를 바꾸는 계기가 될 수 있어요.
되묻기: 좋은 담론의 조건은?
핵심: 누구나 자유롭게 참여하고 비판할 수 있어야 해요.''';

const _doc = '''# 시험
@교과 생활과 윤리
@unit ETH-22
@tree 고2-생활과윤리-22
@title 시험 원고

## Step 1 시작
호롱: 안녕하세요.
물음: 맞는 것은?
보기: 가 | 나
정답: 가

$_recapBlock
''';

void main() {
  test('되묻기 · 보기 · 핵심 · 정리그림을 읽는다', () {
    final split = splitConceptRecap(_doc);
    expect(split.recap, isNotNull);
    expect(split.body.contains('마지막 정리'), isFalse);
    final r = parseConceptRecap(split.recap!, firstLineNo: split.recapStartLine);
    expect(r.issues, isEmpty);
    final recap = r.recap!;
    expect(recap.intro, ['짧은 질문으로 정리해 볼게요.']);
    expect(recap.items, hasLength(2));
    expect(recap.items[0].choices, ['O', 'X']);
    expect(recap.items[0].answer, 'X');
    expect(recap.items[1].hasChoices, isFalse);
    expect(recap.imagePath, 'assets/social/eth/ETH-22_F99.webp');
    expect(ConceptRecap.countsTowardRewards, isFalse);
  });

  test('잘못 쓴 마지막 정리는 줄 번호와 함께 알린다', () {
    final r = parseConceptRecap([
      '되묻기: 정답이 보기에 없음',
      '보기: O | X',
      '정답: 세모',
      '물음: 본편 물음 태그',
      '되묻기: 핵심 없음',
    ], firstLineNo: 10);
    expect(r.ok, isFalse);
    final text = r.issues.join('\n');
    expect(text, contains('10번째 줄: 정답'));
    expect(text, contains('13번째 줄'));
    expect(text, contains('「핵심:」'));
    expect(text, contains('정리그림'));
  });

  test('사회 txt 변환: 되묻기는 본편 물음 수에 넣지 않고 원고 끝에 남긴다', () {
    final r = convertSocialConceptTxt(_doc, knownUnitIds: {'ETH-22'});
    expect(r.issues.where((i) => i.error), isEmpty, reason: r.issues.join('\n'));
    expect(r.prompts, 1);
    expect(r.recapItems, 2);
    expect(r.steps, 1);
    expect(r.converted, contains('## 마지막 정리'));
    expect(conceptRecapFromSource(r.converted)!.items, hasLength(2));

    final bad = convertSocialConceptTxt(_doc.replaceFirst('핵심: 갈등은', '설명: 갈등은'), knownUnitIds: {'ETH-22'});
    expect(bad.ok, isFalse);
  });

  test('생활과 윤리 24단원 원고에 마지막 정리가 있다', () {
    for (var n = 1; n <= 24; n++) {
      final id = 'ETH-${n.toString().padLeft(2, '0')}';
      final recap = socialConceptRecap(id);
      expect(recap, isNotNull, reason: id);
      expect(recap!.imagePath, 'assets/social/eth/${id}_F99.webp', reason: id);
      expect(socialConceptPlan(id)!.steps.every((s) => !s.title.contains('최종정리')), isTrue, reason: id);
    }
  });

  testWidgets('되묻기 → 탭 → 핵심 → 정리 그림 → 마치기 (보상 없이)', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final recap = conceptRecapFromSource(_doc)!;
    var finished = 0;
    await tester.pumpWidget(MaterialApp(
      home: ConceptRecapView(
        title: '시험',
        recap: recap,
        onFinish: () => finished++,
        imageBuilder: (_, path) => Text('그림 $path'),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recap-question-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('recap-point-0')), findsNothing);
    expect(find.byKey(const ValueKey('recap-question-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('recap-choice-0-0'))); // 오답 O
    await tester.pumpAndSettle();
    expect(find.textContaining('정답은 「X」'), findsOneWidget);
    expect(find.byKey(const ValueKey('recap-point-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('recap-choice-0-1')), findsNothing); // 재시도 없음

    await tester.tap(find.byKey(const ValueKey('recap-think-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recap-point-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('recap-figure')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('recap-open-figure')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recap-figure')), findsOneWidget);
    expect(find.text('그림 assets/social/eth/ETH-22_F99.webp'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recap-finish')));
    await tester.pumpAndSettle();
    expect(finished, 1);
    expect(tester.takeException(), isNull);
  });
}
