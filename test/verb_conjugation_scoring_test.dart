import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_scoring.dart';

VerbConjugationEntry _entry({
  String base = 'go',
  String past = 'went',
  String pp = 'gone',
  String baseExampleEn = 'I go to school every day.',
  String pastExampleEn = 'I went to school yesterday.',
  String ppExampleEn = 'She has gone already.',
}) {
  return VerbConjugationEntry(
    base: base,
    past: past,
    pastParticiple: pp,
    presentParticiple: '${base}ing',
    baseKo: '가다',
    pastKo: '갔다',
    ppKo: '간',
    ingKo: '가는',
    baseExampleEn: baseExampleEn,
    baseExampleKo: '나는 매일 학교에 간다.',
    pastExampleEn: pastExampleEn,
    pastExampleKo: '나는 어제 학교에 갔다.',
    ppExampleEn: ppExampleEn,
    ppExampleKo: '그녀는 이미 가 버렸다.',
  );
}

void main() {
  group('VerbConjugationScoring', () {
    test('대소문자·양끝 공백·마침표를 무시한다', () {
      expect(VerbConjugationScoring.matches(' Gone. ', 'gone'), isTrue);
      expect(VerbConjugationScoring.matches('WENT', 'went'), isTrue);
      expect(VerbConjugationScoring.matches('  Go  ', 'go'), isTrue);
    });

    test('인식 후보 중 하나라도 정답이면 정답이다', () {
      expect(
        VerbConjugationScoring.matchesAny(
          ['gue', 'qone', 'gone', 'cone'],
          'gone',
        ),
        isTrue,
      );
      expect(
        VerbConjugationScoring.matchesAny(['gue', 'qone', 'cone'], 'gone'),
        isFalse,
      );
    });

    test('learned/learnt, dreamed/dreamt 복수 정답을 허용한다', () {
      expect(VerbConjugationScoring.matches('learnt', 'learned'), isTrue);
      expect(VerbConjugationScoring.matches('learned', 'learnt'), isTrue);
      expect(VerbConjugationScoring.matches('dreamt', 'dreamed'), isTrue);
      expect(VerbConjugationScoring.matches('dreamed', 'dreamt'), isTrue);
    });

    test('got/gotten 은 과거분사에서만 서로 허용한다', () {
      expect(
        VerbConjugationScoring.matches(
          'gotten',
          'got',
          slot: VerbFormSlot.pastParticiple,
        ),
        isTrue,
      );
      expect(
        VerbConjugationScoring.matches(
          'got',
          'gotten',
          slot: VerbFormSlot.pastParticiple,
        ),
        isTrue,
      );
      expect(
        VerbConjugationScoring.matches(
          'gotten',
          'got',
          slot: VerbFormSlot.past,
        ),
        isFalse,
      );
    });

    test('원형 fit 에는 fitted 를 허용하지 않고, 과거·분사에는 허용한다', () {
      expect(
        VerbConjugationScoring.matches('fitted', 'fit', slot: VerbFormSlot.base),
        isFalse,
      );
      expect(
        VerbConjugationScoring.matches('fitted', 'fit', slot: VerbFormSlot.past),
        isTrue,
      );
    });

    test('필기 혼동 l/I, 0/o 는 같은 길이에서만 허용한다', () {
      expect(
        VerbConjugationScoring.matches('Iight', 'light'),
        isTrue,
      );
      expect(
        VerbConjugationScoring.matches('g0ne', 'gone'),
        isTrue,
      );
      expect(
        VerbConjugationScoring.matches('went', 'gone'),
        isFalse,
      );
      expect(
        VerbConjugationScoring.matches('go', 'gone'),
        isFalse,
      );
    });

    test('세 칸을 칸마다 채점하고, 모두 맞아야 종합 정답이다', () {
      final answers = ['get', 'got', 'gotten'];
      final allOk = VerbConjugationScoring.scoreTriple(
        [
          ['GET'],
          ['got.'],
          ['got', 'gotten'],
        ],
        answers,
      );
      expect(allOk, [true, true, true]);
      expect(
        VerbConjugationScoring.matchesTriple(
          [
            ['GET'],
            ['got.'],
            ['got'],
          ],
          answers,
        ),
        isTrue,
      );
      expect(
        VerbConjugationScoring.matchesTriple(
          [
            ['get'],
            ['gotten'],
            ['gotten'],
          ],
          answers,
        ),
        isFalse,
      );
    });
  });

  group('문항 유형', () {
    test('하나만 묻는 문항은 나머지 두 형태를 보여 준다', () {
      final entry = _entry();
      final prompt = VerbSingleFormPrompt.fromEntry(
        entry,
        VerbFormSlot.past,
      );
      expect(prompt.askedSlot, VerbFormSlot.past);
      expect(prompt.answer, 'went');
      expect(prompt.revealed[VerbFormSlot.base], 'go');
      expect(prompt.revealed[VerbFormSlot.pastParticiple], 'gone');
      expect(prompt.revealed.containsKey(VerbFormSlot.past), isFalse);
      expect(prompt.sentence.contains('went'), isFalse);
      expect(prompt.sentence.contains('_____'), isTrue);
      expect(prompt.accepted, contains('went'));
    });

    test('순차 입력 문항은 원형·과거·과거분사 세 칸을 순서대로 둔다', () {
      final prompt = VerbSequentialTriplePrompt.fromEntry(
        _entry(base: 'learn', past: 'learned', pp: 'learned'),
      );
      expect(prompt.answers, ['learn', 'learned', 'learned']);
      expect(prompt.labels, ['원형', '과거', '과거분사']);
      expect(prompt.acceptedAt(1), containsAll(['learned', 'learnt']));
      expect(
        prompt.matchesAll([
          ['learn'],
          ['learnt'],
          ['learned.'],
        ]),
        isTrue,
      );
      expect(
        prompt.score([
          ['learn'],
          ['learning'],
          ['learned'],
        ]),
        [true, false, true],
      );
    });
  });
}
