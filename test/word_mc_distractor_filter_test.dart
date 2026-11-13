import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/word_mc_distractor_filter.dart';

void main() {
  group('WordMcDistractorFilter', () {
    late WordMcDistractorFilter filter;

    setUp(() {
      filter = WordMcDistractorFilter();
      filter.rebuildFromGroups([
        (
          essentialEn: 'although',
          synonymEns: ['though', 'even though'],
        ),
        (
          essentialEn: 'though',
          synonymEns: ['although'],
        ),
        (
          essentialEn: 'even though',
          synonymEns: ['although'],
        ),
        (
          essentialEn: 'because',
          synonymEns: ['since', 'as'],
        ),
        (
          essentialEn: 'however',
          synonymEns: ['nevertheless'],
        ),
        (
          essentialEn: 'decrease',
          synonymEns: ['decline', 'reduce', 'diminish'],
        ),
      ]);
    });

    test('though 객관식 오답에 although / even though 제외', () {
      final banned = filter.bannedEnglish(
        correctEn: 'though',
        correctKo: '~이지만, 그래도',
        themeWords: const [
          (en: 'although', ko: '비록 ~이지만'),
          (en: 'even though', ko: '비록 ~일지라도'),
          (en: 'whether', ko: '~인지 아닌지'),
          (en: 'whereas', ko: '반면에'),
        ],
      );
      expect(banned, contains('although'));
      expect(banned, contains('even though'));
      expect(banned, isNot(contains('whether')));
      expect(banned, isNot(contains('whereas')));

      expect(
        filter.isAllowedDistractor(
          correctEn: 'though',
          candidateEn: 'although',
          correctKo: '~이지만, 그래도',
          candidateKo: '비록 ~이지만',
        ),
        isFalse,
      );
      expect(
        filter.isAllowedDistractor(
          correctEn: 'though',
          candidateEn: 'whether',
          correctKo: '~이지만, 그래도',
          candidateKo: '~인지 아닌지',
        ),
        isTrue,
      );
    });

    test('동일 한글 뜻 thank / be grateful for 상호 제외', () {
      final banned = filter.bannedEnglish(
        correctEn: 'thank',
        correctKo: '감사하다',
        themeWords: const [
          (en: 'thank', ko: '감사하다'),
          (en: 'be grateful for', ko: '감사하다'),
          (en: 'danger', ko: '위험'),
        ],
      );
      expect(banned, contains('be grateful for'));
      expect(banned, isNot(contains('danger')));
    });

    test('because 클러스터에 since·as 포함', () {
      final banned = filter.bannedEnglish(correctEn: 'because');
      expect(banned, containsAll(['since', 'as']));
    });

    test('decrease 클러스터 decline·reduce·diminish', () {
      final banned = filter.bannedEnglish(correctEn: 'decrease');
      expect(banned, containsAll(['decline', 'reduce', 'diminish']));
    });

    test('구 확장 though ⊂ even though', () {
      expect(
        WordMcDistractorFilter.isPhraseVariant('though', 'even though'),
        isTrue,
      );
      expect(
        WordMcDistractorFilter.isPhraseVariant('go', 'went'),
        isFalse,
      );
    });
  });
}
