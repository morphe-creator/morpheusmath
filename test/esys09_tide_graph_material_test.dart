import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('조석 자료형·실전의 새 그래프가 앱 실제 번들과 화면으로 연결된다', (t) async {
    final model = await t.runAsync(() async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return loadPhysics22Unit(
        rootBundle,
        'ESYS22-09',
        manifest.listAssets().toSet(),
      );
    });
    for (final (stage, suffix, letter, expected) in [
      (PracticeStage.evidence, 'TIDE-D', 'A', 2),
      (PracticeStage.practicalTwo, 'TIDE-F', 'B', 1),
    ]) {
      final q = model!.bank.questions.singleWhere((q) => q.id == suffix);
      expect(q.answerIndex, expected);
      final image = model.bank.sources[q.sourceId]!.image!;
      expect(image, endsWith('tide_$letter.webp'));
      expect(
        (await t.runAsync(() => rootBundle.load(image)))!.lengthInBytes,
        greaterThan(1000),
      );
      final item = model
          .items(stage, round: 0)
          .singleWhere((item) => item.id.endsWith(suffix));
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(builder: item.material!),
            ),
          ),
        ),
      );
      await t.pump();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == image,
        ),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    }
  });
}
