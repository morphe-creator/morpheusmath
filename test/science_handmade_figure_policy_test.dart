import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 손으로 쓴 물리·화학·생명·지구·힘·카트 문항의 그림 규칙을 지킨다.
/// - 장면 삽화(캐릭터 그림)는 문제 화면에 붙이지 않는다(그림이 필요하면 그래프·번호 도식·표만).
/// - 정답을 글자로 적어 둔 그림은 쓰지 않는다(글자를 뺀 그림으로 바꾸거나 그림을 뺀다).
/// 실행: flutter test test/science_handmade_figure_policy_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// 문제 풀이에 필요한 자료를 담은 그림(그래프·번호만 붙은 도식)만 허용한다.
  /// 이름 규칙: *_numbers(번호 도식), vt_/st_/vi_ 그래프, *_plain(글자 뺀 도식·그래프) 등.
  final allowedImage = RegExp(
    r'(_numbers\.webp$|_plain(_numbers)?\.webp$|/vt_[a-z0-9_]+\.webp$|/st_[a-z0-9_]+\.webp$|/vi_ohm2\.webp$|/arrow_many\.webp$|/eclipse_align_numbers\.webp$|/prop_[a-z_]+_numbers\.webp$)',
  );

  /// 정답이 글자로 적혀 있어 쓰지 않기로 한 그림.
  const revealing = {
    'energy_bars.webp',
    'gravity_mass_weight.webp',
    'pressure_area_numbers.webp',
    'arrow_gravity_ground.webp',
    'conservation_webs.webp',
    'conservation_corridor.webp',
    'heat_bimetal.webp',
    'inquiry_mixed.webp',
    'state_particles_numbers.webp',
    'heat_particles.webp',
    'planet_types.webp',
    'boyle_pv.webp',
    'charles_vt.webp',
  };

  List<SciencePredictItem> all() {
    final seen = <String, SciencePredictItem>{};
    for (final level in PhysicsForest.allLevels) {
      if (ScienceHigh1Json.isHigh1Level(level.id)) continue;
      for (final i in PhysicsCurriculumPractice.forLevelId(level.id, seed: 1)) {
        seen.putIfAbsent(i.id, () => i);
      }
      final topic = PhysicsForest.topicIdOf(level.id);
      final pack = ScienceMemoryPacks.forTopic(topic, seed: 1);
      for (final i in pack?.quizzes ?? const <SciencePredictItem>[]) {
        seen.putIfAbsent(i.id, () => i);
      }
    }
    return seen.values.toList();
  }

  test('장면 삽화(sceneAsset)는 두 번째 그래프로 쓰는 1문항만 남는다', () {
    final withScene = all().where((i) => i.sceneAsset != null).toList();
    expect(withScene.map((i) => i.id), ['P-ME-C2-05-P-G3']);
    expect(withScene.single.sceneAsset, contains('/st_quad.webp'));
  });

  test('남아 있는 그림은 모두 허용 목록 안이고 정답을 적어 둔 그림이 없다', () {
    final bad = <String>[];
    var withImage = 0;
    for (final i in all()) {
      final img = i.imageAsset;
      if (img == null) continue;
      withImage++;
      final name = img.split('/').last;
      if (!allowedImage.hasMatch(img) || revealing.contains(name)) {
        bad.add('${i.id} $img');
      }
    }
    expect(bad, isEmpty);
    expect(withImage, greaterThan(100));
  });

  test('그림이 없는 문항의 질문에는 「그림에서」「그림처럼」이 남아 있지 않다', () {
    final bad = <String>[];
    for (final i in all()) {
      if (i.imageAsset != null || i.sceneAsset != null) continue;
      if (RegExp(r'그림(에서|처럼)').hasMatch(i.question)) {
        bad.add('${i.id}: ${i.question}');
      }
    }
    expect(bad, isEmpty);
  });

  test('그림으로 쓰는 파일이 모두 앱 번들에 있다', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    final missing = <String>[];
    for (final i in all()) {
      for (final a in [i.imageAsset, i.sceneAsset]) {
        if (a != null && !assets.contains(a)) missing.add('${i.id} $a');
      }
    }
    expect(missing, isEmpty);
  });

  test('본문으로 옮긴 문항은 글자만으로 정답을 가를 수 있다(질문에 필요한 조건이 있다)', () {
    final byId = {for (final i in all()) i.id: i};
    for (final id in [
      'P-ME-C1-07-P-G2',
      'P-ME-C1-07-P-1',
      'P-ME-EN-04-P-G1',
      'P-ME-C1-02-P-25',
      'P-FL-02-P-25',
      'B-CONS-01-P-27',
      'P-TH-03-P-25',
    ]) {
      final i = byId[id]!;
      expect(i.imageAsset, isNull, reason: id);
      expect(i.sceneAsset, isNull, reason: id);
      expect(i.question.length, greaterThan(20), reason: id);
    }
    expect(byId['P-ME-C1-07-P-G2']!.question, contains('12 N'));
    expect(byId['P-ME-C1-07-P-G2']!.question, contains('4 N'));
  });
}
