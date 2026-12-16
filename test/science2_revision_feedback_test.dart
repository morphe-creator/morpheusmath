import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SCI2-06 concept and recap keep the same modeled mass change', () async {
    final concept = await rootBundle.loadString(
      '${science2FinalDirectory}SCI2-06.txt',
    );
    final recap = await rootBundle.loadString(
      finalScienceSummaryPath('SCI2-06'),
    );
    for (final text in [concept, recap]) {
      expect(text, contains('Zn + Cu²⁺ → Zn²⁺ + Cu'));
      expect(text, contains('몰수는 같지만 몰 질량은 달라요'));
      expect(text, contains('생성된 구리가 모두 판에 붙는다고 가정'));
      expect(text, contains('약 1.944 g'));
      expect(text, contains('약 0.056 g 감소'));
      expect(text, isNot(contains('구리 2 g이 붙었어요')));
    }
  });

  test(
    'SCI2-18 AI total accuracy addresses the mistaken denominator',
    () async {
      final assessment = await loadScience2Assessment(rootBundle, 'SCI2-18');
      final first = assessment.evidence.first;
      expect(first.correctOption, 3);
      expect(first.optionFeedback[2], contains('95%는 밝은 곳에서만'));
      expect(first.optionFeedback[2], contains('200장 중 165장'));
      expect(first.optionFeedback[2], contains('82.5%'));
      expect(first.optionFeedback.toSet(), hasLength(5));
    },
  );
}
