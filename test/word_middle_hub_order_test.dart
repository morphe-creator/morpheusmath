import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

WordTheme _t(String id, {String? pos}) => WordTheme(
      id: id,
      gradeBand: GradeBand.middle,
      nameKo: id,
      nameEn: id,
      words: const [],
      themePos: pos,
    );

void main() {
  test('middle hub: POS before prefix/suffix', () {
    final list = [
      _t('middle_prefix_re'),
      _t('middle_suffix_er'),
      _t('middle_conjunction_coordinating', pos: 'conjunction'),
      _t('middle_preposition_place', pos: 'preposition'),
      _t('middle_conjunctive_adverb', pos: 'adverb'),
      _t('middle_emotion_verbs', pos: 'verb'),
      _t('middle_some_topic'),
    ]..sort(WordTheme.compareMiddle);

    final ids = list.map((t) => t.id).toList();
    final conj = ids.indexOf('middle_conjunction_coordinating');
    final prep = ids.indexOf('middle_preposition_place');
    final adv = ids.indexOf('middle_conjunctive_adverb');
    final emotion = ids.indexOf('middle_emotion_verbs');
    final topic = ids.indexOf('middle_some_topic');
    final prefix = ids.indexOf('middle_prefix_re');
    final suffix = ids.indexOf('middle_suffix_er');

    expect(emotion, lessThan(conj));
    expect(conj, lessThan(prep));
    expect(adv, lessThan(topic));
    expect(prep, lessThan(topic));
    expect(topic, lessThan(prefix));
    expect(prefix, lessThan(suffix));
  });
}
