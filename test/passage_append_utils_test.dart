import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';

void main() {
  group('PassageAppendUtils', () {
    test('별 비용은 추가 10문장당 1개', () {
      expect(PassageAppendUtils.starCostForAdded(0), 0);
      expect(PassageAppendUtils.starCostForAdded(1), 1);
      expect(PassageAppendUtils.starCostForAdded(10), 1);
      expect(PassageAppendUtils.starCostForAdded(11), 2);
      expect(PassageAppendUtils.starCostForAdded(20), 2);
      expect(PassageAppendUtils.starCostForAdded(21), 3);
      expect(PassageAppendUtils.starCostForAdded(30), 3);
      expect(StarEconomy.passageAppendStarCost(15), 2);
    });

    test('첫 입력(기존 없음)은 별 없이 30문장으로 자른다', () {
      final incoming = List.generate(35, (i) => 'Sentence $i is here.').join(' ');
      final result = PassageAppendUtils.append(
        existingText: '',
        incomingText: incoming,
      );
      expect(result.previousCount, 0);
      expect(result.totalCount, 30);
      expect(result.addedCount, 30);
      expect(result.truncatedCount, 5);
      expect(result.starCost, 0);
    });

    test('기존 지문 뒤에 이어붙이고 추가 문장만큼 별을 받는다', () {
      const existing =
          'First sentence is ready. Second sentence is also ready.';
      const incoming = 'Third sentence arrives now. Fourth sentence follows it.';
      final result = PassageAppendUtils.append(
        existingText: existing,
        incomingText: incoming,
      );
      expect(result.previousCount, 2);
      expect(result.addedCount, 2);
      expect(result.totalCount, 4);
      expect(result.truncatedCount, 0);
      expect(result.starCost, 1);
      expect(result.sentences[0], 'First sentence is ready.');
      expect(result.sentences[2], 'Third sentence arrives now.');
    });

    test('페이지가 문장 중간에서 끊기면 한 문장으로 합친다', () {
      final result = PassageAppendUtils.append(
        existingText: 'The experiment was',
        incomingText: 'successful after all.',
      );
      expect(result.totalCount, 1);
      expect(result.sentences.single, 'The experiment was successful after all.');
      expect(result.addedCount, 0);
      expect(result.starCost, 0);
    });

    test('하이픈으로 끊긴 단어는 붙여 잇는다', () {
      final result = PassageAppendUtils.append(
        existingText: 'The experi-',
        incomingText: 'ment was successful.',
      );
      expect(result.sentences.single, 'The experiment was successful.');
    });

    test('이미 30문장이면 추가하지 않는다', () {
      final existing = List.generate(30, (i) => 'Kept sentence number $i.').join(' ');
      final result = PassageAppendUtils.append(
        existingText: existing,
        incomingText: 'This extra page should be dropped.',
      );
      expect(result.totalCount, 30);
      expect(result.addedCount, 0);
      expect(result.starCost, 0);
      expect(result.truncatedCount, 1);
    });

    test('28문장에 10문장을 붙이면 2문장만 남고 별 1개', () {
      final existing =
          List.generate(28, (i) => 'Existing sentence number $i.').join(' ');
      final incoming =
          List.generate(10, (i) => 'Incoming sentence number $i.').join(' ');
      final result = PassageAppendUtils.append(
        existingText: existing,
        incomingText: incoming,
      );
      expect(result.previousCount, 28);
      expect(result.addedCount, 2);
      expect(result.totalCount, 30);
      expect(result.truncatedCount, 8);
      expect(result.starCost, 1);
    });

    test('11문장 추가는 별 2개', () {
      final existing = 'One short opener.';
      final incoming =
          List.generate(11, (i) => 'Added sentence number $i.').join(' ');
      final result = PassageAppendUtils.append(
        existingText: existing,
        incomingText: incoming,
      );
      expect(result.addedCount, 11);
      expect(result.starCost, 2);
    });

    test('firstChangedIndex는 합쳐진 마지막 문장부터 표시한다', () {
      const before = ['The experiment was', 'Unused later.'];
      const after = ['The experiment was successful after all.'];
      expect(PassageAppendUtils.firstChangedIndex(before, after), 0);
    });

    test('뒤에만 붙으면 firstChangedIndex는 기존 길이다', () {
      const before = ['One is here.', 'Two is here.'];
      const after = ['One is here.', 'Two is here.', 'Three is here.'];
      expect(PassageAppendUtils.firstChangedIndex(before, after), 2);
    });

    test('trimBanksAfterAppend는 바뀐 인덱스부터 분석을 지운다', () {
      final banks = {
        'analysis': {
          'passageSummary': {'overallSummary': 'old'},
          'sentenceAnalyses': {
            '0': {'vocab': <String>['a']},
            '1': {'vocab': <String>['b']},
            '2': {'vocab': <String>['c']},
          },
        },
      };
      final trimmed = PassageAppendUtils.trimBanksAfterAppend(
        banks: banks,
        changedFrom: 2,
      );
      final analysis = trimmed['analysis'] as Map;
      expect(analysis.containsKey('passageSummary'), isFalse);
      final sentences = analysis['sentenceAnalyses'] as Map;
      expect(sentences.keys, ['0', '1']);
    });

    test('문제 생산은 앞 15문장만 자른다', () {
      final all = List.generate(22, (i) => 'Sentence number $i is ready.');
      final prod = PassageAppendUtils.productionSentences(all);
      expect(prod.length, PassageAppendUtils.recommendedSentences);
      expect(prod.first, all.first);
      expect(prod.last, all[14]);
      expect(PassageAppendUtils.exceedsRecommended(15), isFalse);
      expect(PassageAppendUtils.exceedsRecommended(16), isTrue);
    });

    test('EnglishPassage.splitSentences는 getter와 같다', () {
      const text = 'Hello there. How are you? I am fine!';
      expect(
        EnglishPassage.splitSentences(text),
        const EnglishPassage(id: 'x', title: 't', text: text).sentences,
      );
    });
  });
}
