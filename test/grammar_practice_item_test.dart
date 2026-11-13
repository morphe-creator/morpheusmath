import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_early_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('작문 카드가 기본 정답 어순을 그대로 드러내지 않는다', () {
    const item = GrammarPracticeItem.compose(
      id: 'safe-shuffle',
      prompt: '문장을 만드세요.',
      correctWords: ['I', 'can', 'swim'],
      distractors: ['am', 'to', 'swims'],
      explanation: 'can 뒤에는 동사원형을 쓴다.',
    );

    for (var seed = 0; seed < 200; seed++) {
      final order = item.shuffledPoolOrder(Random(seed));
      expect(
        item.poolOrderShowsAcceptedAnswer(order),
        isFalse,
        reason: 'seed=$seed, ${order.map((i) => item.poolWords[i]).join(' / ')}',
      );
      expect(order.toSet().length, item.poolWords.length);
    }
  });

  test('작문 카드가 대체 인정 정답의 어순도 드러내지 않는다', () {
    const item = GrammarPracticeItem.compose(
      id: 'safe-alternate-shuffle',
      prompt: '문장을 만드세요.',
      correctWords: ['The', 'boy', 'who', 'runs'],
      acceptedVariants: [
        ['The', 'boy', 'that', 'runs'],
      ],
      distractors: ['which', 'run'],
      explanation: '사람 관계대명사는 who 또는 that을 쓸 수 있다.',
    );

    for (var seed = 0; seed < 200; seed++) {
      final order = item.shuffledPoolOrder(Random(seed));
      expect(item.poolOrderShowsAcceptedAnswer(order), isFalse, reason: 'seed=$seed');
    }
  });

  test('전체 영어 문법 작문 뱅크가 정답 어순을 노출하지 않는다', () {
    var seed = 1000;
    for (final level in grammarBasicUnit1Levels.where((level) => level.isPractice)) {
      for (final item in practiceBankFor(level.id).where((item) => item.isBuild)) {
        final order = item.shuffledPoolOrder(Random(seed++));
        expect(
          item.poolOrderShowsAcceptedAnswer(order),
          isFalse,
          reason: '${level.id} / ${item.id}',
        );
        expect(order.toSet().length, item.poolWords.length, reason: item.id);
      }
    }
  });

  test('사람 관계대명사는 who와 that을 모두 정답으로 받고 오답은 which/where만 둔다', () {
    final item = gRelPerson(
      't-rel-p',
      '달리고 있는 그 소년은 내 남동생이다.',
      ['The', 'boy', 'who', 'is', 'running', 'is', 'my', 'brother'],
      '관계절.',
    );
    expect(
      item.acceptsBuilt(['The', 'boy', 'who', 'is', 'running', 'is', 'my', 'brother']),
      isTrue,
    );
    expect(
      item.acceptsBuilt(['The', 'boy', 'that', 'is', 'running', 'is', 'my', 'brother']),
      isTrue,
    );
    expect(item.poolWords.contains('who'), isTrue);
    expect(item.poolWords.contains('that'), isTrue);
    expect(item.distractors, ['which', 'where']);
    expect(item.distractors.contains('that'), isFalse);
    final right = item.solutionText(
      builtWords: ['The', 'boy', 'that', 'is', 'running', 'is', 'my', 'brother'],
    );
    expect(right, contains('정답과 같아요'));
  });

  test('사물 관계대명사는 which와 that을 모두 정답으로 받고 오답은 who/where만 둔다', () {
    final item = gRelThing(
      't-rel-t',
      '내가 산 그 책은 재미있다.',
      ['The', 'book', 'that', 'I', 'bought', 'is', 'interesting'],
      '관계절.',
    );
    expect(
      item.acceptsBuilt(['The', 'book', 'that', 'I', 'bought', 'is', 'interesting']),
      isTrue,
    );
    expect(
      item.acceptsBuilt(['The', 'book', 'which', 'I', 'bought', 'is', 'interesting']),
      isTrue,
    );
    expect(item.poolWords.contains('which'), isTrue);
    expect(item.distractors, ['who', 'where']);
  });

  test('gCompose prompt는 지시만, 한글 뜻은 koreanGloss', () {
    final item = gCompose(
      't-c1',
      '고양이들이 잔다.',
      ['Cats', 'sleep'],
      '핵심만 있는 문장.',
    );

    expect(item.prompt, '한글로 주어진 말을 영어 문장으로 만드세요.');
    expect(item.prompt.contains('고양이들'), isFalse);
    expect(item.koreanGloss, '고양이들이 잔다.');
    expect(item.hasKoreanGloss, isTrue);

    final solution = item.solutionText();
    expect(solution.contains('왜') || solution.contains('뜻'), isTrue);
    expect(solution, contains('Cats sleep'));
  });

  test('gComplete도 한글 뜻을 prompt에서 분리한다', () {
    final item = gComplete(
      't-k1',
      '그들은 공원에서 논다.',
      ['They', 'play', 'in', 'the', 'park'],
      ['on', 'at'],
      'in the park는 장소.',
    );

    expect(item.prompt, '알맞은 말을 골라 문장을 완성하세요.');
    expect(item.prompt.contains('공원'), isFalse);
    expect(item.koreanGloss, '그들은 공원에서 논다.');
  });

  test('koreanGloss가 비면 빈 박스를 그리지 않는다', () {
    const item = GrammarPracticeItem.compose(
      id: 'empty-gloss',
      prompt: '한글로 주어진 말을 영어 문장으로 만드세요.',
      correctWords: ['Cats', 'sleep'],
      explanation: '핵심만.',
    );
    expect(item.koreanGloss, isEmpty);
    expect(item.hasKoreanGloss, isFalse);
  });

  test('builtLabel은 번호 없이 단어만 돌려 문장처럼 이어진다', () {
    expect(builtLabel(0, 'Cats'), 'Cats');
    expect(builtLabel(1, 'sleep'), 'sleep');
    expect(builtLabel(0, 'Birds'), isNot(contains('1.')));
    expect(builtLabel(2, 'fly'), isNot(contains('3.')));

    final sentence = [
      for (var i = 0; i < 3; i++) builtLabel(i, ['Birds', 'fly', 'high'][i]),
    ].join(' ');
    expect(sentence, 'Birds fly high');
    expect(sentence.contains(RegExp(r'\d+\.')), isFalse);
  });

  test('solutionText는 초보자 템플릿과 부드러운 비교를 쓴다', () {
    final item = gCompose(
      't-c2',
      '새들이 난다.',
      ['Birds', 'fly'],
      '핵심 Birds–fly.',
    );
    final wrong = item.solutionText(builtWords: ['fly', 'Birds']);
    expect(wrong, contains('한글 뜻'));
    expect(wrong, contains('정답 문장'));
    expect(wrong, contains('왜 이 어순/문법인가'));
    expect(wrong, contains('만든 문장'));
    expect(wrong, contains('조금 달라요'));

    final right = item.solutionText(builtWords: ['Birds', 'fly']);
    expect(right, contains('정답과 같아요'));
  });

  test('grammarExplain은 한 줄이 아니라 역할과 읽는 법을 말한다', () {
    final why = grammarExplain('a pen은 정해지지 않은 하나입니다.', '나는 펜이 하나 필요합니다.');
    expect(why.contains('해설:') && why.contains('해석:'), isFalse);
    expect(why, contains('문법이 하는 일'));
    expect(why.trim().split('\n').length, greaterThanOrEqualTo(2));
  });

  test('00 트랙 첫 문항은 지시와 한글 뜻이 분리되고 해설이 두껍다', () {
    final item = b00PracticeBank.first;
    expect(item.prompt.contains('\n'), isFalse);
    expect(item.koreanGloss, isNotEmpty);
    expect(item.explanation.trim().split('.').length, greaterThan(1));
  });

  test('시제 작문만 한글 분류 힌트를 쓰고 영어 정답은 문제에 없다', () {
    final tense = gCompose(
      't-tense',
      '그녀는 지금 요리하고 있다.',
      ['She', 'is', 'cooking', 'now'],
      '지금 장면.',
      tenseHint: '현재진행',
    );
    expect(tense.prompt, '한글로 주어진 말을 영어 문장으로 만드세요.');
    expect(tense.koreanGloss, '그녀는 지금 요리하고 있다.  〔현재진행〕');
    expect(tense.prompt.contains('cooking'), isFalse);
    expect(tense.koreanGloss.contains('is cooking'), isFalse);

    final passive = gCompose(
      't-pass',
      '그 방은 어제 청소되었습니다.',
      ['The', 'room', 'was', 'cleaned', 'yesterday'],
      '과거 수동.',
    );
    expect(passive.prompt.contains('was'), isFalse);
    expect(passive.koreanGloss, '그 방은 어제 청소되었습니다.');
    expect(passive.koreanGloss.contains('was cleaned'), isFalse);
  });

  test('모든 작문 문항은 영어 정답을 문제 칸에 넣지 않는다', () {
    const tenseIds = {
      'E-GR-B-08-P',
      'E-GR-B-08B-P',
      'E-GR-B-09-P',
      'E-GR-B-10-P',
      'E-GR-B-10B-P',
      'E-GR-B-11-P',
      'E-GR-B-11B-P',
      'E-GR-B-11C-P',
      'E-GR-B-11D-P',
    };
    for (final level in grammarBasicUnit1Levels.where((l) => l.isPractice)) {
      for (final item in practiceBankFor(level.id)) {
        if (item.kind != GrammarPracticeKind.compose) continue;
        expect(
          item.prompt,
          '한글로 주어진 말을 영어 문장으로 만드세요.',
          reason: item.id,
        );
        final answer = item.correctWords.join(' ');
        expect(
          item.koreanGloss.contains(answer),
          isFalse,
          reason: '${item.id} gloss=$answer',
        );
        expect(item.prompt.contains(answer), isFalse, reason: item.id);
        if (!tenseIds.contains(level.id)) {
          expect(
            item.koreanGloss.contains('〔'),
            isFalse,
            reason: '${item.id} 시제 힌트는 시제 단원만',
          );
        }
      }
    }
    final p27 = practiceBankFor('E-GR-B-14B-P')
        .firstWhere((item) => item.id == 'b14b-w27');
    expect(p27.koreanGloss, '그 방은 청소되고 있습니다.');
    expect(p27.koreanGloss.contains('is being'), isFalse);
  });
}
