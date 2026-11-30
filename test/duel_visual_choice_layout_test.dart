import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_choice_view.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_visual_choice_layout.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 대결 화면과 같은 틀: 앱바 47 + 좌우 칸. 왼쪽은 발문·보기, 오른쪽은 자료.
Widget _arena({
  required String prompt,
  required List<String> options,
  required DuelChoiceStyle style,
  int leftFlex = 1,
  int rightFlex = 1,
  bool dense = false,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('ko'),
    home: Scaffold(
      backgroundColor: const Color(0xFF101828),
      appBar: AppBar(
        toolbarHeight: 44,
        title: const Text('대전 중'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(3),
          child: SizedBox(height: 3),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: leftFlex,
                child: Container(
                  key: const Key('left-pane'),
                  padding: const EdgeInsets.all(12),
                  child: DuelVisualChoiceColumn(
                    stem: Text(
                      prompt,
                      key: const Key('stem-text'),
                      style: const TextStyle(fontSize: 17, height: 1.45),
                    ),
                    choices: DuelChoiceView(
                      key: const Key('choices'),
                      options: options,
                      correctIndex: 0,
                      style: style,
                      selected: null,
                      answered: false,
                      onSelect: (_) {},
                      dense: dense,
                    ),
                    confirm: const SizedBox(
                      key: Key('confirm'),
                      width: 120,
                      height: 40,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: rightFlex,
                child: const ColoredBox(
                  key: Key('visual'),
                  color: Colors.white10,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Size size, Widget app) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(app);
  await tester.pump();
}

void _expectRule(WidgetTester tester, Size size) {
  final stem = tester.getRect(find.byKey(const Key('duel-visual-stem')));
  final choices = tester.getRect(find.byKey(const Key('choices')));
  final confirm = tester.getRect(find.byKey(const Key('confirm')));
  final visual = tester.getRect(find.byKey(const Key('visual')));
  // 자료는 오른쪽.
  expect(visual.left, greaterThan(choices.right));
  // 보기는 발문 바로 아래.
  expect(choices.top, greaterThanOrEqualTo(stem.bottom - 0.5));
  expect(choices.top - stem.bottom, lessThan(24));
  // 보기 전체가 화면 안에 있고, 스크롤 없이 보인다.
  expect(choices.bottom, lessThanOrEqualTo(confirm.top + 0.5));
  expect(choices.bottom, lessThanOrEqualTo(size.height));
  final scroll = tester.state<ScrollableState>(
    find.descendant(
      of: find.byKey(const Key('duel-visual-choices')),
      matching: find.byType(Scrollable),
    ),
  );
  expect(scroll.position.maxScrollExtent, 0, reason: '보기는 스크롤 없이 다 보여야 한다');
  expect(tester.takeException(), isNull);
}

const _short = '그림의 삼각형에서 x의 값은?';
final _long =
    '오른쪽 그림은 어떤 지역의 기후 그래프이다. ' * 8 + '이 지역의 기후에 대한 설명으로 옳은 것은?';
const _mathOptions = ['30°', '45°', '60°', '90°'];
const _longOptions = [
  '여름에 비가 많이 내리고 겨울은 건조하다',
  '일 년 내내 기온이 높고 비가 고르게 내린다',
  '연교차가 작고 사계절 내내 서늘하다',
  '겨울에 비가 많고 여름은 덥고 건조하다',
];

void main() {
  const phone = Size(780, 360);
  const tablet = Size(1280, 800);

  for (final entry in {'폰 가로': phone, '태블릿 가로': tablet}.entries) {
    testWidgets('${entry.key}: 수학 도형 문항은 자료 오른쪽, 보기 발문 아래', (tester) async {
      await _pump(
        tester,
        entry.value,
        _arena(
          prompt: _short,
          options: _mathOptions,
          style: DuelChoiceStyle.quizPanel,
        ),
      );
      _expectRule(tester, entry.value);
    });

    testWidgets('${entry.key}: 그림 자료 + 긴 발문 + 긴 보기도 보기가 밀려나지 않는다', (
      tester,
    ) async {
      await _pump(
        tester,
        entry.value,
        _arena(
          prompt: _long,
          options: _longOptions,
          style: DuelChoiceStyle.practiceBook,
          // 대결 화면 그림 문항과 같은 비율(폰 3:2, 태블릿 10:11).
          leftFlex: entry.value == phone ? 3 : 10,
          rightFlex: entry.value == phone ? 2 : 11,
          dense: entry.value == phone,
        ),
      );
      _expectRule(tester, entry.value);
    });
  }
}
