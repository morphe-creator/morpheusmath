import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('verb_conjugation.json', () {
    late List<VerbConjugationTheme> themes;

    setUpAll(() async {
      final raw =
          await rootBundle.loadString('assets/words/verb_conjugation.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      themes = (json['themes'] as List)
          .map((e) => VerbConjugationTheme.fromJson(
                (e as Map).cast<String, dynamic>(),
              ))
          .toList();
    });

    test('AAA1~3 / ABB1~3 / ABC1~3 / ABA / AAC 테마 존재', () {
      final ids = themes.map((t) => t.id).toSet();
      expect(
        ids,
        containsAll([
          'verb_conj_aaa1',
          'verb_conj_aaa2',
          'verb_conj_aaa3',
          'verb_conj_abb1',
          'verb_conj_abb2',
          'verb_conj_abb3',
          'verb_conj_abc1',
          'verb_conj_abc2',
          'verb_conj_abc3',
          'verb_conj_aba',
          'verb_conj_aac',
        ]),
      );
      expect(themes.map((t) => t.pattern).toSet(), {
        VerbConjugationPattern.aaa,
        VerbConjugationPattern.abb,
        VerbConjugationPattern.abc,
        VerbConjugationPattern.aba,
        VerbConjugationPattern.aac,
      });
    });

    test('단어 수 합리 범위 (AAC 소수 허용)', () {
      for (final t in themes) {
        if (t.pattern == VerbConjugationPattern.aac) {
          expect(t.count, greaterThanOrEqualTo(1), reason: t.id);
          expect(t.count, lessThanOrEqualTo(10), reason: t.id);
          continue;
        }
        if (t.pattern == VerbConjugationPattern.aba) {
          expect(t.count, inInclusiveRange(3, 15), reason: t.id);
          continue;
        }
        expect(
          t.count,
          inInclusiveRange(12, 30),
          reason: '${t.id} count=${t.count}',
        );
      }
    });

    test('패턴 규칙', () {
      for (final t in themes) {
        for (final v in t.entries) {
          final b = v.base.toLowerCase();
          final p = v.past.toLowerCase();
          final r = v.pastParticiple.toLowerCase();
          switch (t.pattern) {
            case VerbConjugationPattern.aaa:
              expect(b, p, reason: '${t.id}/${v.base}');
              expect(p, r, reason: '${t.id}/${v.base}');
            case VerbConjugationPattern.abb:
              expect(p, r, reason: '${t.id}/${v.base}');
              expect(b, isNot(p), reason: '${t.id}/${v.base}');
            case VerbConjugationPattern.abc:
              expect({b, p, r}.length, 3, reason: v.tripleEn);
            case VerbConjugationPattern.aba:
              expect(b, r, reason: '${t.id}/${v.base}');
              expect(b, isNot(p), reason: '${t.id}/${v.base}');
            case VerbConjugationPattern.aac:
              expect(b, p, reason: '${t.id}/${v.base}');
              expect(b, isNot(r), reason: '${t.id}/${v.base}');
          }
        }
      }
    });

    test('핵심 추가 어휘 포함', () {
      final all = themes.expand((t) => t.entries.map((e) => e.base)).toSet();
      for (final w in [
        'fall',
        'lie',
        'awake',
        'stink',
        'wind',
        'grind',
        'shine',
        'slide',
        'spin',
        'swing',
        'sting',
        'sling',
        'come',
        'become',
        'run',
        'beat',
      ]) {
        expect(all, contains(w), reason: w);
      }
    });

    test('전체 레벨 간 base 중복 없음', () {
      final seen = <String, String>{};
      for (final t in themes) {
        for (final v in t.entries) {
          final key = v.base.toLowerCase();
          expect(seen.containsKey(key), isFalse,
              reason: '$key in ${t.id} and ${seen[key]}');
          seen[key] = t.id;
        }
      }
    });

    test('예문·뜻·현재분사 필드 비어 있지 않음', () {
      for (final t in themes) {
        for (final v in t.entries) {
          expect(v.baseKo, isNotEmpty, reason: v.base);
          expect(v.pastKo, isNotEmpty, reason: v.base);
          expect(v.ppKo, isNotEmpty, reason: v.base);
          expect(v.ingKo, isNotEmpty, reason: v.base);
          expect(v.presentParticiple, isNotEmpty, reason: v.base);
          expect(v.baseExampleEn, isNotEmpty, reason: v.base);
          expect(v.baseExampleKo, isNotEmpty, reason: v.base);
          expect(v.pastExampleEn, isNotEmpty, reason: v.base);
          expect(v.ppExampleEn, isNotEmpty, reason: v.base);
        }
      }
    });
  });
}
