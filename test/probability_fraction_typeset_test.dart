import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/probability_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_theory_p1.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_question_text.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_chat_view.dart';

/// 확률 단원 슬래시 표기(5/12, 1−5/8=3/8)가 기존 MathExpressionDisplay
/// 가로 분수선(_StackedFraction)으로 조판되는지 확인한다.
void main() {
  test('5/12와 1−5/8=3/8은 분자·분모로 분리된다', () {
    final simple = MathExpressionDisplay.debugSplitFirstFraction('5/12이다');
    expect(simple, isNotNull);
    expect(simple!.num, '5');
    expect(simple.den, '12');
    expect(simple.suffix, '이다');

    final compound = MathExpressionDisplay.debugSplitFirstFraction(
      '1−5/8=3/8이다.',
    );
    expect(compound, isNotNull);
    expect(compound!.prefix, '1−');
    expect(compound.num, '5');
    expect(compound.den, '8');
    expect(compound.suffix, '=3/8이다.');
    final rhs = MathExpressionDisplay.debugSplitFirstFraction(compound.suffix);
    expect(rhs, isNotNull);
    expect(rhs!.num, '3');
    expect(rhs.den, '8');
  });

  testWidgets('퀴즈 발문·보기 버튼·해설·대화 말풍선·총정리 카드에서 분수가 쌓인다', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.reset);

    const style = TextStyle(fontSize: 16, color: Colors.black);

    Future<void> pump(Widget child, {bool expand = false}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: expand
                ? SizedBox(width: 420, height: 800, child: child)
                : SingleChildScrollView(child: child),
          ),
        ),
      );
      await tester.pump();
    }

    // 발문 (QuizQuestionText → BoxAwareMathText)
    await pump(const QuizQuestionText(text: '빨간 공이 나올 확률은 5/12이다.', scrollable: false));
    expect(_stackedFractionFinder, findsWidgets);
    expect(_rawSlashTexts(tester), isEmpty);
    expect(find.text('5/12'), findsNothing);
    expect(find.text('5/12이다.'), findsNothing);

    // 보기 버튼 (QuizChoicePanel → BoxAwareMathText)
    await pump(
      SizedBox(
        width: 420,
        child: QuizChoicePanel(
          optionCount: 5,
          enabled: true,
          onSelected: (_) {},
          options: const ['5/12', '1/2', '1/3', '7/12', '3/8'],
        ),
      ),
    );
    expect(_stackedFractionFinder, findsWidgets);
    expect(_rawSlashTexts(tester), isEmpty);
    expect(find.text('5/12'), findsNothing);
    expect(find.text('3/8'), findsNothing);

    // 해설 탭과 같은 BoxAwareMathText
    await pump(
      const BoxAwareMathText(text: '1−5/8=3/8이다.', style: style),
    );
    expect(_stackedFractionFinder, findsNWidgets(2));
    expect(_rawSlashTexts(tester), isEmpty);
    expect(find.textContaining('5/8'), findsNothing);
    expect(find.textContaining('3/8'), findsNothing);

    // 대화 말풍선 + 전체 개념 총정리 KEY 카드
    const chat = TheoryChatPage(
      title: '전체 개념 총정리',
      turns: [
        TheoryChatTurn(
          TheoryChatTurnKind.student,
          '맞히지 못할 확률은 1−5/8인가요?',
        ),
        TheoryChatTurn(
          TheoryChatTurnKind.teacher,
          '맞아요. 1−5/8=3/8이에요.',
        ),
        TheoryChatTurn(
          TheoryChatTurnKind.key,
          '나오지 않을 확률은 1에서 나올 확률을 뺀 값이에요. 예: 1−5/8=3/8.',
          title: '기억할 것',
        ),
      ],
    );
    await pump(const TheoryChatView(page: chat), expand: true);
    expect(find.text('전체 개념 총정리'), findsOneWidget);
    expect(find.text('기억할 것'), findsOneWidget);
    expect(_stackedFractionFinder, findsWidgets);
    expect(_rawSlashTexts(tester), isEmpty);
    expect(find.textContaining('5/8'), findsNothing);
    expect(find.textContaining('3/8'), findsNothing);
  });

  testWidgets('확률 1~14단원 이론·고정 문항의 분수는 가로 분수선이고 슬래시가 남지 않는다', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.reset);

    const style = TextStyle(fontSize: 16, color: Colors.black);
    final hits = <String>[];
    var stackedSeen = 0;

    Future<void> scan(String where, String body) async {
      final lines = body.split('\n');
      for (var n = 0; n < lines.length; n++) {
        final line = lines[n];
        if (!line.contains('/')) continue;
        if (line.contains('assets/') ||
            line.startsWith('popup:') ||
            line.startsWith('asset:')) {
          continue;
        }
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BoxAwareMathText(text: line, style: style),
            ),
          ),
        );
        await tester.pump();
        final raw = _rawSlashTexts(tester);
        if (raw.isNotEmpty) {
          hits.add('$where L$n «$line» → ${raw.join(' | ')}');
        }
        if (_fractionPattern.hasMatch(line) &&
            tester.widgetList(_stackedFractionFinder).isNotEmpty) {
          stackedSeen++;
        } else if (_fractionPattern.hasMatch(line)) {
          hits.add('$where L$n «$line» → stacked fraction missing');
        }
      }
    }

    const ids = [
      'M-PR-01',
      'M-PR-03',
      'M-PR-04',
      'M-PR-05',
      'M-PR-18',
      'M-PR-06',
      'M-PR-19',
      'M-PR-07',
      'M-PR-10',
      'M-PR-11',
      'M-PR-14',
      'M-PR-16',
      'M-PR-15',
      'M-PR-17',
    ];
    for (final id in ids) {
      final pages = ProbabilityTheoryP1.pagesFor(id);
      for (var i = 0; i < pages.length; i++) {
        final page = pages[i];
        final chat = TheoryChatPage.tryParse(page);
        if (chat != null) {
          await scan('$id theory$i title', chat.title);
          for (final t in chat.turns) {
            if (t.kind == TheoryChatTurnKind.figure) continue;
            await scan('$id theory$i ${t.kind.name} title', t.title);
            await scan('$id theory$i ${t.kind.name}', t.text);
          }
          continue;
        }
        final mc = TheoryMcPage.tryParse(page);
        if (mc != null) {
          await scan('$id mc$i stem', mc.stem);
          for (var k = 0; k < mc.options.length; k++) {
            await scan('$id mc$i opt$k', mc.options[k]);
          }
          await scan('$id mc$i expl', mc.explanation);
        }
      }
      final bank = ProbabilityFixedP1.forLevel(id);
      for (var i = 0; i < bank.length; i++) {
        final p = bank[i];
        await scan('$id q$i stem', p.question);
        await scan('$id q$i expl', p.explanation);
        if (p.answer.contains('/')) {
          await scan('$id q$i ans', p.answer);
        }
      }
    }

    expect(hits, isEmpty, reason: hits.join('\n'));
    expect(stackedSeen, greaterThan(40));
  });
}

final _fractionPattern = RegExp(r'(?:\d|[A-Za-z]|\)|−)\s*/\s*(?:\d|[A-Za-z]|\()');

Finder get _stackedFractionFinder => find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_StackedFraction',
    );

List<String> _rawSlashTexts(WidgetTester tester) {
  final raw = <String>[];
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final data = text.data;
    if (data != null && data.contains('/')) raw.add(data);
    final span = text.textSpan;
    if (span != null) {
      span.visitChildren((child) {
        if (child is TextSpan && (child.text?.contains('/') ?? false)) {
          raw.add(child.text!);
        }
        return true;
      });
      if (span is TextSpan && (span.text?.contains('/') ?? false)) {
        raw.add(span.text!);
      }
    }
  }
  return raw;
}