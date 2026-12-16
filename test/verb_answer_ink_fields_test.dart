import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/verb_answer_ink_fields.dart';

void main() {
  testWidgets('획 끝과 인식 뒤에도 손글씨가 남고 다음 칸과 구분된다', (tester) async {
    final keys = List.generate(3, (_) => GlobalKey<AnswerInkPadState>());
    final picked = ValueNotifier(0);
    addTearDown(picked.dispose);
    final reads = <int, List<String>>{};
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 320,
            height: 180,
            child: ValueListenableBuilder(
              valueListenable: picked,
              builder: (_, slot, _) => VerbAnswerInkFields(
                padKeys: keys,
                activeSlot: slot,
                recognizeCandidatesOverride: (_, _) async => [
                  ++calls == 1 ? 'go' : 'went',
                ],
                onCandidates: (i, values) => reads[i] = values,
                onEdited: (i) => reads.remove(i),
                onStateChanged: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byKey(keys[0]), const Offset(55, 34));
    await tester.pump(const Duration(seconds: 2));
    expect(calls, 0);
    expect(keys[0].currentState!.hasInk, isTrue);
    expect(find.byKey(keys[0]), findsOneWidget);
    await keys[0].currentState!.recognizeNow();
    await tester.pump();
    expect(reads[0], ['go']);
    expect(keys[0].currentState!.hasInk, isTrue);

    picked.value = 1;
    await tester.pump();
    expect(keys[1].currentState!.hasInk, isFalse);
    await tester.drag(find.byKey(keys[1]), const Offset(-45, 37));
    await keys[1].currentState!.recognizeNow();
    await tester.pump();
    expect(reads[1], ['went']);
    expect(keys[0].currentState!.hasInk, isTrue);
    expect(keys[1].currentState!.hasInk, isTrue);

    picked.value = 0;
    await tester.pump();
    keys[0].currentState!.clear();
    await tester.pump();
    expect(keys[0].currentState!.hasInk, isFalse);
    expect(reads[0], isNull);
    expect(keys[1].currentState!.hasInk, isTrue);
    expect(reads[1], ['went']);
  });

  testWidgets('인식 중 새 획을 그리면 이전 답 후보를 적용하지 않는다', (tester) async {
    final keys = [GlobalKey<AnswerInkPadState>()];
    final answer = Completer<List<String>>();
    final reads = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 320,
            height: 180,
            child: VerbAnswerInkFields(
              padKeys: keys,
              activeSlot: 0,
              onCandidates: (_, r) => reads.addAll(r),
              onStateChanged: () {},
              onEdited: (_) {},
              recognizeCandidatesOverride: (_, _) => answer.future,
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byKey(keys[0]), const Offset(50, 25));
    final task = keys[0].currentState!.recognizeNow();
    await tester.drag(find.byKey(keys[0]), const Offset(-45, 26));
    answer.complete(['partial']);
    await task;
    await tester.pump();
    expect(reads, isEmpty);
    expect(keys[0].currentState!.hasInk, isTrue);
    expect(keys[0].currentState!.recognizing, isFalse);
  });
}
