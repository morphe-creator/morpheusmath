import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

const diagram = '${eq22PreviewAssets}EQ22-05_C2_motor_generator.webp';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'both authored courses load the same motor-generator comparison',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();
      final integrated = await loadScienceTxtCatalog(rootBundle);
      final common = integrated.plans.singleWhere((p) => p.unitId == 'SCI2-14');
      final eq = (await loadPhysics22Unit(rootBundle, 'EQ22-05', assets)).plan;
      for (final course in [common, eq]) {
        final comparison = course.steps.singleWhere(
          (step) => step.beats.any(
            (beat) =>
                beat.figure is ElemExternalFigure &&
                (beat.figure as ElemExternalFigure).args.contains(diagram),
          ),
        );
        final question = comparison.beats.singleWhere((b) => b.prompt != null);
        expect(question.prompt!.answer, '자기장 속에서 코일 전류가 받는 자기력');
        expect(
          question.prompt!.reactions.keys,
          containsAll(question.prompt!.choices),
        );
      }
      expect(
        integrated.experimentDesigns,
        contains((
          unit: 'SCI2-14',
          step: 4,
          title: '발전기의 원리',
          model: 'physics.induction',
        )),
      );
      final art = await rootBundle.load(diagram);
      final codec = await ui.instantiateImageCodec(
        art.buffer.asUint8List(art.offsetInBytes, art.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 1080);
      expect(frame.image.height, 690);
      frame.image.dispose();
      codec.dispose();
    },
  );

  test('both practice banks distinguish induced voltage from torque', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final eq = await loadPhysics22Unit(
      rootBundle,
      'EQ22-05',
      manifest.listAssets().toSet(),
    );
    final e = eq
        .items(PracticeStage.practicalTwo)
        .singleWhere((item) => item.id == 'EQ22-05-R205');
    expect(e.correctOption, 0);
    expect(e.options.first, contains('가 발전기·전자기 유도'));
    expect(e.explanation, contains('자기장 속 코일의 양쪽에 힘'));
    final sci = await loadScience2Assessment(rootBundle, 'SCI2-14');
    final item = sci.first.singleWhere((q) => q.id == 'SCI2-14-P1-03');
    expect(item.material, isNotNull);
    expect(item.correctOption, 1);
    expect(item.options[1], '가: 전자기 유도 / 나: 전류가 받는 자기력');
    expect(item.optionFeedback.toSet().length, 5);
  });
}
