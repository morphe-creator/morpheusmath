import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_korean_example_mask.dart';
import 'package:morpheusmath/features/duel/data/duel_korean_vocabulary_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DuelKoreanExampleMask', () {
    test('사전형 정답이 그대로 있으면 그 자리만 빈칸으로 바꾼다', () {
      expect(
        DuelKoreanExampleMask.mask('학교', '나는 학교에서 공부했다.'),
        '나는 ＿＿에서 공부했다.',
      );
      expect(
        DuelKoreanExampleMask.mask('행복', '이 글에서는 ‘행복’의 뜻과 쓰임을 살펴본다.'),
        '이 글에서는 ‘＿＿’의 뜻과 쓰임을 살펴본다.',
      );
    });

    test('활용형에서는 어간만 가리고 어미·조사는 남긴다', () {
      expect(
        DuelKoreanExampleMask.mask('설레다', '마음이 설레는 봄날이었다.'),
        '마음이 ＿＿는 봄날이었다.',
      );
      expect(
        DuelKoreanExampleMask.mask('아름답다', '아름다운 경치를 보았다.'),
        '＿＿운 경치를 보았다.',
      );
      expect(
        DuelKoreanExampleMask.mask('공부하다', '동생은 공부하는 중이었다.'),
        '동생은 ＿＿는 중이었다.',
      );
    });

    test('르 불규칙 활용도 어간을 가린다', () {
      expect(DuelKoreanExampleMask.mask('오르다', '계단을 올랐어요.'), '계단을 ＿＿어요.');
    });

    test('정답이 없고 어간도 없으면 예문을 그대로 둔다', () {
      expect(
        DuelKoreanExampleMask.mask('설레다', '봄바람이 가볍게 불었다.'),
        '봄바람이 가볍게 불었다.',
      );
    });

    test('한 글자 정답이 다른 낱말 안에 남아 있으면 예문을 숨긴다', () {
      expect(DuelKoreanExampleMask.mask('힘', '힘겹게 힘이 솟았다.'), isNull);
    });

    test('한 글자 정답이 조사만 붙으면 그 자리만 가린다', () {
      expect(DuelKoreanExampleMask.mask('힘', '힘이 솟았다.'), '＿＿이 솟았다.');
    });

    test('한 글자 어간 용언의 활용형도 가린다', () {
      expect(DuelKoreanExampleMask.mask('가다', '친구가 학교에 갔다.'), '친구가 학교에 ＿＿다.');
    });

    test('뜻 풀이에 나온 정답도 같은 방식으로 가린다', () {
      expect(DuelKoreanExampleMask.mask('산초', '산초나무의 열매'), '＿＿나무의 열매');
    });
  });

  test('모든 국어 어휘 대결 예문에 정답과 어간이 보이지 않는다', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final roots = await DuelStageTrees.forSubject(HomeworkSubject.koreanVocab);
    final stageIds = [for (final root in roots) ...root.leafIds];
    expect(stageIds, isNotEmpty);

    var questions = 0;
    var withExample = 0;
    var hidden = 0;
    var meaningLeaks = 0;
    for (final stageId in stageIds) {
      final built = DuelKoreanVocabularyQuestionFactory.build(
        stageId: stageId,
        entries: entries,
        rng: Random(1),
      );
      for (final question in built) {
        questions += 1;
        final answer = question.options[question.correctIndex];
        final example = _exampleOf(question);
        if (example == null) {
          hidden += 1;
        } else {
          withExample += 1;
          expect(
            DuelKoreanExampleMask.leaks(answer, example),
            isFalse,
            reason: '${question.id} / $answer / $example',
          );
        }
        final meaningLine = question.prompt.split('\n').last;
        final maskedMeaning = DuelKoreanExampleMask.mask(answer, meaningLine);
        if (maskedMeaning != null) {
          expect(
            DuelKoreanExampleMask.leaks(answer, meaningLine),
            isFalse,
            reason: '${question.id} / $answer / $meaningLine',
          );
        } else if (DuelKoreanExampleMask.leaks(answer, meaningLine)) {
          meaningLeaks += 1;
        }
      }
    }

    // 점검 수치. 회귀 때 가린 문항이 사라지지 않았는지 확인한다.
    // ignore: avoid_print
    print(
      '국어 어휘 대결 $questions문항 · 예문 표시 $withExample · 예문 숨김 $hidden · '
      '뜻 칸 부분일치(가리지 않음) $meaningLeaks',
    );
    expect(questions, greaterThan(0));
    expect(withExample, greaterThan(0));
  });

  test('국어 문법 대결 문항의 예문 칸에도 정답이 보이지 않는다', () async {
    final roots = await DuelStageTrees.forSubject(HomeworkSubject.korean);
    final stageIds = [for (final root in roots) ...root.leafIds];
    var scanned = 0;
    var withExample = 0;
    for (final stageId in stageIds) {
      final questions = DuelQuestionFactory.build(
        subject: HomeworkSubject.korean,
        stageIds: [stageId],
        count: 1000,
        seed: 11,
      );
      for (final question in questions) {
        scanned += 1;
        final example = _exampleOf(question);
        if (example == null) continue;
        withExample += 1;
        final answer = question.options[question.correctIndex];
        expect(
          DuelKoreanExampleMask.leaks(answer, example),
          isFalse,
          reason: '${question.id} / $answer / $example',
        );
      }
    }
    // ignore: avoid_print
    print('국어 문법 대결 $scanned문항 · 예문 칸 $withExample');
  });
}

String? _exampleOf(DuelQuestion question) {
  final chunks = <String>[
    ...question.sentence.split('\n'),
    ...question.prompt.split('\n'),
  ];
  for (final line in chunks) {
    final trimmed = line.trim();
    if (trimmed.startsWith('예문:')) {
      return trimmed.substring('예문:'.length).trim();
    }
    if (trimmed.startsWith('예문：')) {
      return trimmed.substring('예문：'.length).trim();
    }
  }
  return null;
}
