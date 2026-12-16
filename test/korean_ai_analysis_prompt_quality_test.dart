import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/domain/korean_prompts.dart';
import 'package:morpheusmath/features/korean/domain/korean_question_builder.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

KoreanPassage _samplePassage() {
  return const KoreanPassage(
    id: 'test_ko',
    title: '광합성 과정과 C3 식물',
    text:
        '식물은 광합성을 통하여 생장에 필요한 포도당을 생산한다. '
        '기온이 높거나 날씨가 건조할 때 기공을 열면 체내의 수분이 지나치게 배출되므로 식물은 기공을 열지 않는다. '
        '이로 인해 (포도당의 생산이 어려워)지면 식물은 잘 생장하지 못한다. '
        'C4 식물의 비율은 전체 생물량의 5%에 불과하다. 그러나 이들의 광합성량은 전체 광합성량의 23%에 달한다.',
    passageKind: KoreanPassageKind.nonfiction,
  );
}

void main() {
  final passage = _samplePassage();

  test('주제 프롬프트는 발문을 나누고 주제 문항은 1개만 요청한다', () {
    final prompt = KoreanPrompts.themeQuestionPrompt(
      passage: passage,
      difficulty: GradeBand.high,
    );
    expect(prompt.contains('이 발문은 1문항만 허용합니다'), isTrue);
    expect(prompt.contains('이 글의 제목으로 가장 적절한 것은?'), isTrue);
    expect(prompt.contains('이 글의 중심 내용으로 가장 적절한 것은?'), isTrue);
    expect(prompt.contains('핵심 질문으로 가장 적절한 것은?'), isTrue);
    expect(prompt.contains('문항 순서대로 0,1,2,3,4를 채우지 마세요'), isTrue);
    expect(prompt.contains('문제 5개를 만드세요'), isFalse);
  });

  test('내용 일치 후보 프롬프트는 왜곡 유형과 문장 번호를 요구한다', () {
    final prompt = KoreanPrompts.contentCandidatePrompt(
      passage: passage,
      difficulty: GradeBand.high,
    );
    expect(prompt.contains('distortion'), isTrue);
    expect(prompt.contains('전혀'), isTrue);
    expect(prompt.contains('문장 목록'), isTrue);
    expect(prompt.contains('지문 원문은 수정하지 마세요'), isTrue);
    expect(prompt.contains('명확히 어긋나는 진술이어야 합니다'), isFalse);
  });

  test('빈칸·보기 적용·구조 프롬프트가 지문과 문장 목록을 포함한다', () {
    final blank = KoreanPrompts.blankInferencePrompt(
      passage: passage,
      difficulty: GradeBand.high,
    );
    final viewpoint = KoreanPrompts.viewpointPrompt(
      passage: passage,
      difficulty: GradeBand.high,
    );
    final structure = KoreanPrompts.structurePrompt(
      passage: passage,
      difficulty: GradeBand.high,
    );
    for (final prompt in [blank, viewpoint, structure]) {
      expect(prompt.contains('문장 목록'), isTrue);
      expect(prompt.contains('sourceFidelityGuide') || prompt.contains('지문 원문은 수정하지 마세요'), isTrue);
    }
  });

  test('rebalanceCorrectPositions는 문항 순서대로 0부터 채우지 않는다', () {
    final questions = [
      for (var i = 0; i < 5; i++)
        {
          'question': 'q$i',
          'options': ['a', 'b', 'c', 'd', 'e'],
          'correctIndex': 0,
        },
    ];
    final seen = <String>{};
    var foundNonSequential = false;
    for (var seed = 0; seed < 20; seed++) {
      final out = KoreanQuestionBuilder.rebalanceCorrectPositions(
        questions,
        random: Random(seed),
      );
      final indexes = [
        for (final q in out) q['correctIndex'] as int,
      ];
      expect(indexes.toSet(), equals({0, 1, 2, 3, 4}));
      for (final q in out) {
        final i = q['correctIndex'] as int;
        expect((q['options'] as List)[i], 'a');
      }
      seen.add(indexes.join(','));
      if (indexes.toString() != [0, 1, 2, 3, 4].toString()) {
        foundNonSequential = true;
      }
    }
    expect(foundNonSequential, isTrue);
    expect(seen.length, greaterThan(1));
  });

  test('shuffleQuestionOptions는 정답 문장을 유지한 채 위치를 바꾼다', () {
    final original = {
      'question': 'q',
      'options': ['가', '나', '다', '라', '마'],
      'correctIndex': 2,
      'optionRationales': ['1', '2', '정', '4', '5'],
    };
    final shuffled = KoreanQuestionBuilder.shuffleSingleQuestionOptions(
      original,
      random: Random(3),
    );
    final index = shuffled['correctIndex'] as int;
    expect((shuffled['options'] as List)[index], '다');
    expect((shuffled['optionRationales'] as List)[index], '정');
  });

  test('지문의 깨진 괄호를 보기 문장에 재생산하면 잡는다', () {
    const typo = '이로 인해 (포도당의 생산이 어려워)지면 식물은 잘 생장하지 못한다.';
    expect(
      KoreanQuestionBuilder.copiesSourceGlitch(typo, passage.text),
      isTrue,
    );
    expect(
      KoreanQuestionBuilder.copiesSourceGlitch(
        '고온과 건조한 날씨에는 포도당 생산이 어려워진다.',
        passage.text,
      ),
      isFalse,
    );
  });

  test('근거 문장 번호가 틀리면 실제 문장 번호로 고친다', () {
    const quote = '전체 생물량의 5%에 불과하다';
    final resolved = KoreanQuestionBuilder.resolveSegmentIndex(
      sourceText: passage.text,
      quote: quote,
      claimedIndex: 1,
    );
    expect(resolved, isNotNull);
    expect(resolved, isNot(1));
    final segments = KoreanSentenceUtils.split(
      passage.text,
      KoreanPassageKind.nonfiction,
    );
    expect(segments[resolved! - 1].contains(quote), isTrue);
  });

  test('비문학 수능 핵심 유형은 일치·추론·보기 적용·문맥 어휘이다', () {
    expect(
      KoreanExamProblemCatalog.recommendedNonfictionTypeIds,
      {'content_match', 'inference', 'viewpoint', 'context_vocab'},
    );
    final types = KoreanExamProblemCatalog.forPassage(
      KoreanPassageKind.nonfiction,
    ).map((t) => t.id).toList();
    expect(types.indexOf('viewpoint'), lessThan(types.indexOf('structure')));
    expect(types.indexOf('structure'), lessThan(types.indexOf('gist')));
  });
}
