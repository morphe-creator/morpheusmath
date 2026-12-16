import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  for (final (id, correct, fifth) in [
    ('THT-02', 2, 'A'),
    ('THT-05', 4, 'BC'),
  ]) {
    test('$id F11은 다섯 보기가 서로 다른 벤 영역에 대응한다', () {
      final raw = File(
        'assets/social/electives_2022/$id.practice.txt',
      ).readAsStringSync();
      final bank = parsePracticeTxt(raw, expectedUnit: id);
      final q = bank.questions.singleWhere((item) => item.id == 'F11');
      final regions = bank.sources[q.sourceId]!.venn!.regions;
      expect(q.options.map((o) => o.split(':').first), [
        'ㄱ',
        'ㄴ',
        'ㄷ',
        'ㄹ',
        'ㅁ',
      ]);
      expect(regions.keys, ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ']);
      expect(regions.values.toSet().length, 5);
      expect(regions['ㅁ'], fifth);
      expect(q.answerIndex, correct - 1);
      expect(q.prompt, contains('ㄱ~ㅁ'));
      expect(q.explanation, contains('⑤'));
    });
  }
}
