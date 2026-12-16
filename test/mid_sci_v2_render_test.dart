// 중등 과학(새 23단원) 전 단원 · 전 화면 렌더: 2개 화면 크기 × 글자 100/130% → 넘침·예외 0.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';

import 'mid_sci_v2_test_helpers.dart';

void main() {
  setUpAll(loadMidSciV2Fonts);
  for (final u in allUnits) {
    for (final size in midSciV2Sizes) {
      for (final sc in midSciV2Scales) {
        testWidgets('${u.badge} ${u.title} · ${size.width.toInt()}×${size.height.toInt()} · 글자 ${(sc * 100).round()}%', (tester) async {
          final fails = <String>[];
          var count = 0;
          for (final e in midSciV2ScreensOf(u).entries) {
            await pumpMidSciV2(tester, e.value, size, sc);
            count++;
            final ex = tester.takeException();
            if (ex != null) fails.add('${e.key}: ${ex.toString().split('\n').first}');
          }
          tester.view.resetPhysicalSize();
          expect(count, greaterThan(80));
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }
  }
}
