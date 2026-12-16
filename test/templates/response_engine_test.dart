// 공용 답변 대응 모듈(lib/templates/response): 대응 방식 5가지 · 공통 흐름 · 약점 기록 · 연속 정답 · 보상 자리.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/templates/response/response.dart';

void main() {
  group('수치 입력 읽기', () {
    test('정수 · 소수 · 분수 · 대분수 · 단위 · 부호', () {
      expect(NumericValue.parse('6/4')!.value, 1.5);
      expect(NumericValue.parse('1 1/2')!.value, 1.5);
      expect(NumericValue.parse('−3')!.value, -3);
      expect(NumericValue.parse('.5')!.value, 0.5);
      final cm = NumericValue.parse('12 cm')!;
      expect(cm.value, 12);
      expect(cm.unit, 'cm');
      expect(NumericValue.parse('abc'), isNull);
      expect(NumericValue.parse('1/0'), isNull);
      expect(NumericValue.parse('1 5'), isNull);
    });
  });

  group('수치 입력 대응', () {
    const spec = NumericResponse(
      answer: '3/2',
      unit: 'cm',
      hints: ['약분해 볼까요?'],
      explanation: '6÷4 = 3/2',
      wrongValues: {'2/3': WrongNote('호롱: 나누는 순서가 바뀌었어요.', tag: 'div-order')},
    );

    test('6/4 · 1.5 · 1.5cm 는 같은 값이라 정답, 단위가 빠지면 「단위까지」 안내', () {
      final e = ResponseEngine();
      final a = e.respond('q1', spec, const TextInput('6/4 cm'));
      expect(a.verdict, ResponseVerdict.correct);
      expect(a.mark, ResponseMark.circle);
      expect(a.feedback, contains('같은 값'));
      final b = e.respond('q2', spec, const TextInput('1.5'));
      expect(b.isCorrect, isTrue);
      expect(b.feedback, contains('단위'));
    });

    test('단위를 꼭 써야 하면 단위 누락은 오답(unit-missing), 다른 단위도 오답', () {
      const strict = NumericResponse(answer: '5', unit: 'kg', requireUnit: true);
      final e = ResponseEngine();
      expect(e.respond('a', strict, const TextInput('5')).tag, 'unit-missing');
      expect(e.respond('b', strict, const TextInput('5 g')).tag, 'unit-wrong');
      expect(e.respond('c', strict, const TextInput('5KG')).isCorrect, isTrue);
    });

    test('부호 실수 · 흔한 오답값 · 읽을 수 없는 입력', () {
      final e = ResponseEngine();
      expect(e.respond('a', spec, const TextInput('-1.5')).tag, 'sign');
      final w = e.respond('b', spec, const TextInput('4/6'));
      expect(w.tag, 'div-order');
      expect(w.feedback, contains('순서'));
      final u = e.respond('c', spec, const TextInput('모름요'));
      expect(u.verdict, ResponseVerdict.unreadable);
      expect(e.wrongTriesOf('c'), 0);
    });
  });

  group('공통 흐름: 힌트 → 재시도 → 해설/보충', () {
    test('첫 오답은 힌트+재시도, 재시도 후 정답은 세모, 두 번 틀리면 해설', () {
      const spec = BasicResponse(answer: '7', hints: ['5 + 2 를 다시 세어 봐요'], explanation: '5 + 2 = 7');
      final e = ResponseEngine();
      final w = e.respond('q', spec, const TextInput('6'));
      expect(w.verdict, ResponseVerdict.wrong);
      expect(w.mark, ResponseMark.slash);
      expect(w.next, ResponseNext.retryWithHint);
      expect(w.hint, '5 + 2 를 다시 세어 봐요');
      final r = e.respond('q', spec, const TextInput('7'));
      expect(r.verdict, ResponseVerdict.correctAfterRetry);
      expect(r.mark, ResponseMark.triangle);
      e.respond('p', spec, const TextInput('1'));
      expect(e.respond('p', spec, const TextInput('2')).next, ResponseNext.explain);
    });

    test('같은 오개념으로 두 번 틀리면 보충 설명으로', () {
      const spec = ChoiceResponse(
        options: [ChoiceOption('A', ok: true), ChoiceOption('B', why: 'B는 부피만 봤어요', tag: 'volume-only')],
        remedial: '밀도 = 질량 ÷ 부피',
        maxTries: 1,
      );
      final e = ResponseEngine();
      expect(e.respond('x', spec, const ChoicePick(1)).next, ResponseNext.explain);
      final second = e.respond('y', spec, const ChoicePick(1));
      expect(second.next, ResponseNext.remedial);
      expect(second.feedback, 'B는 부피만 봤어요');
    });
  });

  group('O/X + 몰라요', () {
    test('몰라요는 오답과 따로 기록하고 시도 횟수에 넣지 않으며 힌트로 간다', () {
      final sink = MemoryWeaknessSink();
      final e = ResponseEngine(weakness: sink);
      const spec = OxResponse(truth: true, hints: ['열은 높은 곳에서 낮은 곳으로'], typeId: 'heat', wrongWhy: '호롱: 반대로 생각했어요.');
      final d = e.respond('ox1', spec, const DontKnow());
      expect(d.verdict, ResponseVerdict.dontKnow);
      expect(d.mark, ResponseMark.question);
      expect(d.next, ResponseNext.retryWithHint);
      expect(e.wrongTriesOf('ox1'), 0);
      final w = e.respond('ox1', spec, const OxPick(false));
      expect(w.feedback, '호롱: 반대로 생각했어요.');
      expect(sink.count(kind: WeaknessKind.dontKnow), 1);
      expect(sink.count(kind: WeaknessKind.wrong, typeId: 'heat'), 1);
    });
  });

  group('객관식 · ㄱㄴㄷ', () {
    test('보기별 피드백과 오개념 태그, ㄱㄴㄷ 조합은 진술별 이유를 만든다', () {
      const spec = ChoiceResponse(
        options: [
          ChoiceOption('ㄱ', combo: {'ㄱ'}),
          ChoiceOption('ㄱ, ㄴ', ok: true, combo: {'ㄱ', 'ㄴ'}, why: '둘 다 옳아요'),
          ChoiceOption('ㄱ, ㄷ', combo: {'ㄱ', 'ㄷ'}, tag: 'mix-up'),
        ],
        bogi: [
          BogiStatement('ㄱ', '...', truth: true),
          BogiStatement('ㄴ', '...', truth: true, why: '압력이 같아요.'),
          BogiStatement('ㄷ', '...', truth: false, why: '온도는 그대로예요.'),
        ],
      );
      final e = ResponseEngine();
      final w = e.respond('g', spec, const ChoicePick(2));
      expect(w.tag, 'mix-up');
      expect(w.feedback, contains('ㄴ도 옳아요. 압력이 같아요.'));
      expect(w.feedback, contains('ㄷ은(는) 옳지 않아요. 온도는 그대로예요.'));
      expect(e.respond('g', spec, const ChoicePick(1)).feedback, '둘 다 옳아요');
    });
  });

  group('단계별 풀이', () {
    test('틀린 첫 단계의 힌트만 보여 준다', () {
      const spec = StepsResponse(steps: [
        SolutionStep('통분', '6/12', hint: '분모를 12로'),
        SolutionStep('더하기', '10/12', hint: '분자끼리 더해요', tag: 'add-den'),
      ]);
      final e = ResponseEngine();
      final w = e.respond('s', spec, const StepInputs(['1/3', '10/12']));
      expect(w.wrongStep, 0);
      expect(w.hint, '분모를 12로');
      final w2 = e.respond('t', spec, const StepInputs(['6/12', '10/24']));
      expect(w2.wrongStep, 1);
      expect(w2.tag, 'add-den');
      expect(w2.hint, '분자끼리 더해요');
      expect(e.respond('u', spec, const StepInputs(['0.5', '5/6'])).isCorrect, isTrue);
    });
  });

  group('연속 정답 · 질문 버튼 · 보상 자리', () {
    test('3·5연속 콤보, 5연속이면 다음 유형 제안, 보상 콜백이 판정마다 불린다', () {
      final events = <ResponseEvent>[];
      final e = ResponseEngine(onResult: events.add);
      const spec = BasicResponse(answer: '1');
      final outs = [for (var i = 0; i < 5; i++) e.respond('i$i', spec, const TextInput('1'))];
      expect(outs[1].combo, 0);
      expect(outs[2].combo, 3);
      expect(outs[4].combo, 5);
      expect(outs[3].suggestNextType, isFalse);
      expect(outs[4].suggestNextType, isTrue);
      expect(events.length, 5);
      expect(e.respond('w', spec, const TextInput('2')).streak, 0);
    });

    test('보상 콜백이 예외를 던져도 판정은 이어진다', () {
      final e = ResponseEngine(onResult: (_) => throw StateError('x'));
      expect(e.respond('a', const BasicResponse(answer: '1'), const TextInput('1')).isCorrect, isTrue);
    });

    test('질문 버튼: 미리 쓴 답변 우선, 없으면 해설 · 힌트', () {
      final e = ResponseEngine();
      const spec = BasicResponse(answer: '1', explanation: '해설', hints: ['힌트'], ask: {AskKind.example: '예: 사과 1개'});
      expect(e.answerAsk(spec, AskKind.example), '예: 사과 1개');
      expect(e.answerAsk(spec, AskKind.why), '해설');
      expect(e.answerAsk(spec, AskKind.again), '힌트');
      expect(AskKind.values.map((k) => k.label), ['왜 그래요?', '다시 설명해 줘요', '예시 보여 줘요']);
    });
  });

  group('데이터로 고르기', () {
    test('fromMap: mode 이름으로 대응 방식을 고르고, 없으면 basic, 모르는 이름은 거절', () {
      expect(ResponseSpec.fromMap({'answer': '3'}).mode, 'basic');
      final n = ResponseSpec.fromMap({
        'mode': 'numeric',
        'answer': '1.5',
        'unit': 'm',
        'wrongValues': {'15': {'feedback': '소수점 자리', 'tag': 'decimal'}},
        'ask': {'why': '왜냐하면'},
      });
      expect(n, isA<NumericResponse>());
      expect(ResponseEngine().respond('n', n, const TextInput('15')).tag, 'decimal');
      expect(n.ask[AskKind.why], '왜냐하면');
      expect(ResponseSpec.fromMap({'mode': 'ox', 'truth': true}), isA<OxResponse>());
      expect(() => ResponseSpec.fromMap({'mode': 'custom_unit_code'}), throwsArgumentError);
      expect(ResponseSpec.modes, ['basic', 'ox', 'choice', 'numeric', 'steps']);
    });
  });

  group('수학 ElemProblem 연결', () {
    test('O/X 3지 · 보기별 피드백 칸 · 수치 답', () {
      const ox = ElemProblem(prompt: 'p', answer: ElemProblem.oxX, explanation: 'e', choices: ElemProblem.oxChoices, ox: true);
      final e = ResponseEngine();
      expect(e.respond('o', responseSpecFromElem(ox), studentAnswerFromElem(ox, ElemProblem.oxUnsure)).verdict, ResponseVerdict.dontKnow);
      expect(e.respond('o2', responseSpecFromElem(ox), studentAnswerFromElem(ox, 'X')).isCorrect, isTrue);

      const mc = ElemProblem(
        prompt: '2/4 와 같은 수',
        answer: '1/2',
        explanation: '약분',
        choices: ['1/2', '2/8'],
        choiceFeedback: {'2/8': '분모만 곱했어요'},
        misconceptionTags: {'2/8': 'den-only'},
      );
      final w = e.respond('m', responseSpecFromElem(mc), studentAnswerFromElem(mc, '2/8'));
      expect(w.feedback, '분모만 곱했어요');
      expect(w.tag, 'den-only');
      expect(mc.withTwoPass(null).choiceFeedback, mc.choiceFeedback);
      expect(mc.withSolution(null).misconceptionTags, mc.misconceptionTags);

      const numP = ElemProblem(prompt: '6÷4', answer: '3/2', explanation: 'e');
      expect(responseSpecFromElem(numP), isA<NumericResponse>());
      expect(e.respond('n', responseSpecFromElem(numP), studentAnswerFromElem(numP, '1.5')).isCorrect, isTrue);
    });
  });
}
