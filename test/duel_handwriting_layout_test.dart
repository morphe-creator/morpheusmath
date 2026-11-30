import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_pane_ratio.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_layout.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_answer_mode_badge.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_choice_view.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_handwriting_pane.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_waiting_stage.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

final _now = DateTime(2026, 11, 15, 14, 0);

/// 대전 화면처럼 44 높이 머리줄 + 12 여백 안에 본문을 둔다.
Widget _playFrame(Widget body) => MaterialApp(
  home: Scaffold(
    backgroundColor: DuelTheme.bg,
    appBar: AppBar(toolbarHeight: 44, title: const Text('대전 중')),
    body: SafeArea(
      child: Padding(padding: const EdgeInsets.all(12), child: body),
    ),
  ),
);

Widget _box(Widget child) => Container(
  padding: const EdgeInsets.all(12),
  decoration: DuelTheme.arenaBox(),
  child: child,
);

Widget _hwArena({bool ink = true}) => DuelHandwritingArena(
  gap: 12,
  question: _box(
    const SingleChildScrollView(
      child: Text(
        '어떤 일을 할 때 마음을 단단히 먹고 끝까지 해내려는 굳은 뜻',
        style: TextStyle(color: Colors.white, fontSize: 18),
      ),
    ),
  ),
  pad: _box(
    DuelHandwritingPane(
      korean: true,
      enabled: true,
      inkAvailable: ink,
      onSubmit: (_) {},
    ),
  ),
);

const _historyOptions = [
  '고려 광종이 노비안검법을 실시하여 호족 세력을 약화시켰다.',
  '조선 세종이 집현전을 설치하고 훈민정음을 창제하였다.',
  '신라 진흥왕이 한강 유역을 차지하고 순수비를 세웠다.',
  '고구려 광개토 대왕이 요동을 포함한 넓은 영토를 차지하였다.',
];

Widget _historyRow(HomeworkSubject subject) {
  final (qf, cf) = DuelPaneRatio.questionChoices(subject);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: qf,
        child: KeyedSubtree(
          key: const Key('ratio-question'),
          child: _box(
            const SingleChildScrollView(
              child: Text(
                '다음 중 삼국 시대의 사실로 옳은 것은?',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        flex: cf,
        child: KeyedSubtree(
          key: const Key('ratio-choices'),
          child: _box(
            SingleChildScrollView(
              child: DuelChoiceView(
                options: _historyOptions,
                correctIndex: 2,
                style: DuelChoiceStyle.practiceBook,
                selected: null,
                answered: false,
                onSelect: (_) {},
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _stage(DuelAnswerMode mode, {int capacity = 2}) => MaterialApp(
  home: Scaffold(
    body: DuelWaitingStage(
      title: '영어 단어 · 친구 대결',
      slots: duelLobbySlots(
        members: [
          DuelMember(
            uid: 'u0',
            displayName: '학생0',
            status: DuelMemberStatus.joined,
            joinedAt: _now,
          ),
        ],
        hostUid: 'u0',
        capacity: capacity,
      ),
      hostUid: 'u0',
      myUid: 'u0',
      rules: const [
        DuelStageRule('20', '문항'),
        DuelStageRule('5분', '제한 시간'),
        DuelStageRule('1/2', '인원'),
        DuelStageRule('1개', '노랑 별'),
      ],
      hint: '한 명이 더 들어오면 준비할 수 있어요',
      readyLabel: '준비',
      answerMode: mode,
      closesAt: _now.add(const Duration(minutes: 4)),
      closeWindow: const Duration(minutes: 5),
      clock: () => _now,
    ),
  ),
);

Future<void> _at(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(child);
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  group('필기 칸 크기 규칙', () {
    test('발문 2 : 필기 3, 너비 200~760, 발문 110 이상', () {
      // 1280 태블릿: (1256-12)*0.6
      expect(DuelHandwritingLayout.sideWidth(1256, 12), closeTo(746.4, 0.1));
      // 740 폰 가로: (716-12)*0.6
      expect(DuelHandwritingLayout.sideWidth(716, 12), closeTo(422.4, 0.1));
      // 아주 넓으면 760에서 멈춘다.
      expect(DuelHandwritingLayout.sideWidth(1600, 12), 760);
      // 360 세로 폰: 2:3이면 194라 최소 200을 지킨다.
      expect(DuelHandwritingLayout.sideWidth(336, 12), 200);
      // 더 좁아도 발문 110은 남긴다.
      expect(DuelHandwritingLayout.sideWidth(300, 12), closeTo(178, 0.1));
    });

    test('높이: 넓은 칸은 높이 ≤ 너비, 좁은 칸은 340까지', () {
      expect(DuelHandwritingLayout.sideHeight(900, 746), 420);
      expect(DuelHandwritingLayout.sideHeight(280, 422), 280);
      expect(DuelHandwritingLayout.sideHeight(660, 200), 340);
      expect(DuelHandwritingLayout.sideHeight(300, 200), 300);
    });
  });

  group('필기 칸은 어느 화면에서도 오른쪽(위아래로 쌓지 않음)', () {
    const sizes = <String, Size>{
      '폰 세로 360': Size(360, 740),
      '폰 세로 390': Size(390, 844),
      '폰 가로 360': Size(740, 360),
      '폰 가로 작은': Size(640, 360),
      '폰 가로 낮은': Size(740, 300),
      '폰 가로 큰': Size(915, 412),
      '태블릿 가로': Size(1280, 800),
      '태블릿 세로': Size(800, 1280),
      '큰 태블릿': Size(1366, 1024),
    };
    sizes.forEach((name, size) {
      for (final ink in [true, false]) {
        testWidgets('$name ${size.width}x${size.height} ink=$ink', (
          tester,
        ) async {
          await _at(tester, size, _playFrame(_hwArena(ink: ink)));
          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('duel-hw-arena-side')), findsOneWidget);
          final q = tester.getRect(find.byKey(const Key('duel-hw-question-box')));
          final box = tester.getRect(find.byKey(const Key('duel-hw-pad-box')));
          // 발문은 왼쪽, 필기 칸은 오른쪽(같은 줄).
          expect(box.left, greaterThan(q.right));
          expect(box.top, lessThan(q.bottom));
          expect(box.width, lessThanOrEqualTo(DuelHandwritingLayout.maxPadWidth));
          expect(box.width, greaterThanOrEqualTo(DuelHandwritingLayout.minPadWidth));
          expect(q.width, greaterThanOrEqualTo(DuelHandwritingLayout.minQuestionWidth));
          expect(box.height, lessThanOrEqualTo(DuelHandwritingLayout.maxPaneHeight));
          if (size.width >= 560 &&
              box.width < DuelHandwritingLayout.maxPadWidth - 0.5) {
            // 역사 대결처럼 발문 2 : 필기 3(아주 넓은 화면은 760에서 멈춘다).
            expect(box.width / q.width, closeTo(1.5, 0.03));
          }
          if (ink) {
            final pad = tester.getSize(find.byType(AnswerInkPad));
            expect(pad.width, greaterThanOrEqualTo(170));
            expect(pad.height, greaterThanOrEqualTo(80));
            if (size.width >= 560) {
              // 넓은 화면은 낱말 한 줄을 쓰기 좋은 가로로 긴 칸.
              expect(pad.width / pad.height, greaterThan(1.2));
            } else {
              // 세로 폰도 납작하지 않게 쓸 만한 높이.
              expect(pad.height, greaterThanOrEqualTo(140));
            }
          }
          expect(find.byKey(const Key('duel-hw-submit')), findsOneWidget);
          expect(find.byKey(const Key('duel-hw-field')), findsOneWidget);
        });
      }
    });

    testWidgets('세로 폰은 단추를 아이콘만 남기고 그대로 누를 수 있다', (tester) async {
      await _at(tester, const Size(360, 740), _playFrame(_hwArena()));
      expect(find.byKey(const Key('duel-hw-recognize')), findsOneWidget);
      expect(find.byKey(const Key('duel-hw-clear')), findsOneWidget);
      expect(find.byKey(const Key('duel-hw-toggle')), findsOneWidget);
      await tester.tap(find.byKey(const Key('duel-hw-toggle')));
      await tester.pump();
      expect(find.byKey(const Key('duel-hw-keyboard-mode')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('역사 대결 발문 2 : 보기 3', () {
    test('역사만 2:3, 다른 과목은 11:10', () {
      expect(DuelPaneRatio.questionChoices(HomeworkSubject.history), (2, 3));
      for (final s in HomeworkSubject.values) {
        if (s == HomeworkSubject.history) continue;
        expect(DuelPaneRatio.questionChoices(s), (11, 10), reason: s.name);
      }
    });

    for (final size in const [
      Size(640, 360),
      Size(740, 360),
      Size(915, 412),
      Size(1024, 600),
      Size(1280, 800),
    ]) {
      testWidgets('${size.width}x${size.height} 넘치지 않고 보기 칸이 1.5배', (
        tester,
      ) async {
        await _at(tester, size, _playFrame(_historyRow(HomeworkSubject.history)));
        expect(tester.takeException(), isNull);
        final q = tester.getSize(find.byKey(const Key('ratio-question'))).width;
        final c = tester.getSize(find.byKey(const Key('ratio-choices'))).width;
        expect(c / q, closeTo(1.5, 0.02));
      });
    }

    testWidgets('국어는 예전 11:10 그대로', (tester) async {
      await _at(
        tester,
        const Size(1024, 600),
        _playFrame(_historyRow(HomeworkSubject.koreanVocab)),
      );
      final q = tester.getSize(find.byKey(const Key('ratio-question'))).width;
      final c = tester.getSize(find.byKey(const Key('ratio-choices'))).width;
      expect(q / c, closeTo(1.1, 0.02));
    });
  });

  group('「필기 입력」 배지', () {
    testWidgets('객관식 배지는 아무것도 그리지 않는다', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DuelAnswerModeBadge(mode: DuelAnswerMode.choice),
          ),
        ),
      );
      expect(find.byKey(const Key('duel-answer-mode-badge')), findsNothing);
      expect(find.text('객관식'), findsNothing);
    });

    for (final size in const [
      Size(360, 740),
      Size(640, 360),
      Size(740, 360),
      Size(1024, 600),
      Size(1280, 800),
    ]) {
      for (final cap in [2, 4, 8]) {
        testWidgets('대기실 ${size.width}x${size.height} 정원 $cap', (
          tester,
        ) async {
          await _at(tester, size, _stage(DuelAnswerMode.handwriting, capacity: cap));
          expect(tester.takeException(), isNull);
          final badge = find.descendant(
            of: find.byKey(const Key('duel-stage-topbar')),
            matching: find.byKey(const Key('duel-answer-mode-badge')),
          );
          expect(badge, findsOneWidget);
          expect(find.text('필기 입력'), findsOneWidget);
          // 시간 막대도 그대로 보인다.
          expect(find.byKey(const Key('duel-stage-timebar')), findsOneWidget);
          expect(
            tester.getSize(find.byKey(const Key('duel-stage-timebar'))).width,
            greaterThan(20),
          );
        });
      }
    }

    testWidgets('객관식 방 대기실에는 배지가 없다', (tester) async {
      await _at(tester, const Size(1024, 600), _stage(DuelAnswerMode.choice));
      expect(find.byKey(const Key('duel-answer-mode-badge')), findsNothing);
      expect(find.text('필기 입력'), findsNothing);
    });
  });
}
