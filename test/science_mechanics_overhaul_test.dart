import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

void main() {
  test('힘역학 뒷부분은 연습 뒤에 심화 노드가 있다', () {
    final ids = PhysicsForest.zones
        .where((z) => PhysicsDomain.physics.zoneIds.contains(z.id))
        .expand((z) => z.levels.map((l) => l.id))
        .toList();
    expect(ids.contains('P-ME-C1-06-A'), isTrue);
    expect(ids.contains('P-ME-C1-07-A'), isTrue);
    expect(ids.contains('P-ME-C2-03-A'), isTrue);
    expect(ids.contains('P-ME-C2-04-A'), isTrue);
    expect(ids.contains('P-ME-C2-05-A'), isTrue);
    expect(ids.contains('P-ME-C2-06-A'), isTrue);
    expect(ids.contains('P-ME-EN-01-A'), isTrue);
    expect(ids.contains('P-ME-P1-01-A'), isTrue);
    expect(ids.contains('P-ME-C1-01-A'), isFalse);
  });

  test('심화 은행이 비어 있지 않다', () {
    for (final id in [
      'P-ME-C1-06-A',
      'P-ME-C2-02-A',
      'P-ME-C2-03-A',
      'P-ME-C2-04-A',
      'P-ME-C2-05-A',
      'P-ME-C2-06-A',
      'P-ME-EN-01-A',
      'P-ME-P1-03-A',
      'P-FL-03-A',
    ]) {
      final ps = PhysicsCurriculumPractice.forLevelId(id);
      expect(ps.length, greaterThanOrEqualTo(3), reason: id);
      expect(ps.every((p) => p.choices.length >= 3), isTrue, reason: id);
    }
  });

  test('등속 연습은 s=t² 등가속 그래프를 쓰지 않는다', () {
    final ps = PhysicsCurriculumPractice.forLevelId('P-ME-C2-02-P');
    for (final p in ps) {
      expect(p.question.contains('s=t²'), isFalse, reason: p.question);
      expect(p.imageAsset, isNot('assets/science/practice/st_quad.webp'));
    }
    expect(ps.any((p) => p.imageAsset == 'assets/science/practice/st_linear.webp'), isTrue);
  });

  test('힘의 종류 개념은 요약으로 끝나고 삽화가 있다', () {
    for (final id in [
      'P-ME-C1-01',
      'P-ME-C1-02',
      'P-ME-C1-03',
      'P-ME-C1-04',
      'P-ME-C1-05',
    ]) {
      final pages = PhysicsCurriculumPages.forTopic(id);
      expect(pages, isNotEmpty, reason: id);
      expect(pages.last.title, '요약', reason: id);
      expect(pages.any((p) => p.illustAsset != null), isTrue, reason: id);
    }
  });

  test('힘의 종류 연습이 8문항 이상이다', () {
    for (final id in [
      'P-ME-C1-01-P',
      'P-ME-C1-02-P',
      'P-ME-C1-03-P',
      'P-ME-C1-04-P',
      'P-ME-C1-05-P',
    ]) {
      expect(PhysicsCurriculumPractice.forLevelId(id).length, greaterThanOrEqualTo(20),
          reason: id);
    }
  });

  test('x-t·v-t 그래프 섬이 등가속 옆에 심겼다', () {
    final motion = PhysicsForest.zones.firstWhere((z) => z.id == 'motion');
    final ids = motion.levels.map((l) => l.id).toList();
    expect(ids, containsAll([
      'P-ME-C2-05-T',
      'P-ME-C2-05-P',
      'P-ME-C2-05-A',
      'P-ME-C2-06-T',
      'P-ME-C2-06-P',
      'P-ME-C2-06-A',
    ]));
    expect(ids.indexOf('P-ME-C2-03-A'), lessThan(ids.indexOf('P-ME-C2-05-T')));
    expect(ids.indexOf('P-ME-C2-06-A'), lessThan(ids.indexOf('P-ME-C2-04-T')));
    expect(PhysicsForest.nextPlayableId('P-ME-C2-03-A'), 'P-ME-C2-05-T');
    expect(PhysicsForest.nextPlayableId('P-ME-C2-05-T'), 'P-ME-C2-05-P');
    expect(PhysicsForest.nextPlayableId('P-ME-C2-05-P'), 'P-ME-C2-05-A');
    expect(PhysicsForest.nextPlayableId('P-ME-C2-06-T'), 'P-ME-C2-06-P');
    expect(PhysicsForest.byId('P-ME-C2-05-T')!.titleKo.contains('고1'), isFalse);
    expect(PhysicsForest.byId('P-ME-C2-06-T')!.titleKo.contains('고2'), isFalse);
  });

  test('x-t·v-t 개념 DualPane과 연습·심화가 있다', () {
    for (final id in ['P-ME-C2-05', 'P-ME-C2-06']) {
      final pages = PhysicsCurriculumPages.forTopic(id);
      expect(pages, isNotEmpty, reason: id);
      expect(pages.last.title, '요약', reason: id);
      expect(pages.first.story.contains('F=ma'), isFalse, reason: id);
      expect(
        pages.every((p) => !p.story.contains('은설') && !p.story.contains('흑설') && !p.points.contains('은설') && !p.points.contains('흑설')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.motionGraph != null), isTrue, reason: id);
      expect(pages.any((p) => p.illustAsset != null), isTrue, reason: id);
      final ps = PhysicsCurriculumPractice.forTopic(id);
      expect(ps.length, greaterThanOrEqualTo(4), reason: id);
      expect(ps.every((p) => !p.question.contains('은설') && !p.question.contains('흑설') && !p.why.contains('은설') && !p.why.contains('흑설')), isTrue, reason: id);
      final adv = PhysicsCurriculumPractice.forLevelId('$id-A');
      expect(adv.length, greaterThanOrEqualTo(3), reason: id);
      final pack = ScienceMemoryPacks.forTopic(id);
      expect(pack, isNotNull, reason: id);
      expect(pack!.quizzes.length, greaterThanOrEqualTo(3), reason: id);
    }
    final xt = PhysicsCurriculumPractice.forTopic('P-ME-C2-05');
    expect(xt.any((p) => p.imageAsset == 'assets/science/practice/st_linear.webp'), isTrue);
    expect(xt.any((p) => p.imageAsset == 'assets/science/practice/st_accel.webp'), isTrue);
    final g2 = xt.firstWhere((p) => p.id == 'P-ME-C2-05-P-G2');
    expect(g2.choices[g2.correctIndex].contains('ㄱ, ㄴ, ㄷ'), isFalse);
    expect(g2.question.contains('세로 값'), isTrue);
    expect(xt.any((p) => p.id == 'P-ME-C2-05-P-G3'), isTrue);
    expect(xt.any((p) => p.id == 'P-ME-C2-05-P-G4' && p.imageAsset == 'assets/science/practice/st_accel.webp'), isTrue);
    final vt = PhysicsCurriculumPractice.forTopic('P-ME-C2-06');
    expect(vt.any((p) => p.imageAsset == 'assets/science/practice/vt_uniform.webp'), isTrue);
    expect(vt.any((p) => p.imageAsset == 'assets/science/practice/vt_a2.webp'), isTrue);
    expect(vt.any((p) => p.imageAsset == 'assets/science/practice/vt_fall_g10.webp'), isFalse);
    final g4 = vt.firstWhere((p) => p.id == 'P-ME-C2-06-P-G4');
    expect(g4.question.contains('직사각형') || g4.why.contains('16'), isTrue);
    expect(g4.choices.any((c) => c.contains('144')), isTrue);
    expect(vt.any((p) => p.id == 'P-ME-C2-06-P-5' && p.imageAsset == 'assets/science/practice/vt_uniform.webp'), isTrue);
    expect(vt.any((p) => p.id == 'P-ME-C2-06-P-6' && p.imageAsset == 'assets/science/practice/vt_a2.webp'), isTrue);
    final xtPages = PhysicsCurriculumPages.forTopic('P-ME-C2-05');
    expect(xtPages.any((p) => p.title.contains('기울기')), isTrue);
    expect(xtPages.any((p) => p.motionGraph?.kind == ScienceMotionGraphKind.xt), isTrue);
    final curve = xtPages.firstWhere((p) => p.title.contains('휘는'));
    expect(curve.illustAsset, 'assets/science/practice/st_accel.webp');
    expect(curve.motionGraph?.acceleration, 2);
    final vtPages = PhysicsCurriculumPages.forTopic('P-ME-C2-06');
    expect(vtPages.any((p) => p.title.contains('넓이')), isTrue);
    expect(vtPages.any((p) => p.motionGraph?.kind == ScienceMotionGraphKind.vt), isTrue);
    expect(vtPages.any((p) => p.story.contains('16') && p.story.contains('64')), isTrue);
    final vtAdv = PhysicsCurriculumPractice.forLevelId('P-ME-C2-06-A');
    expect(vtAdv.any((p) => p.imageAsset == 'assets/science/practice/vt_fall_g10.webp'), isFalse);
    final a3 = vtAdv.firstWhere((p) => p.id == 'P-ME-C2-06-A-3');
    expect(a3.choices[a3.correctIndex].contains('ㄱ, ㄴ, ㄷ'), isFalse);
    final xtAdv = PhysicsCurriculumPractice.forLevelId('P-ME-C2-05-A');
    expect(xtAdv.any((p) => p.id == 'P-ME-C2-05-A-5' && p.imageAsset == 'assets/science/practice/st_accel.webp'), isTrue);
    expect(xt.any((p) => p.id == 'P-ME-C2-05-P-3' && p.imageAsset == 'assets/science/practice/st_quad.webp'), isTrue);
    expect(xt.any((p) => p.id == 'P-ME-C2-05-P-2' && p.imageAsset == 'assets/science/practice/st_rest.webp'), isTrue);
    final p4 = xt.firstWhere((p) => p.id == 'P-ME-C2-05-P-4');
    expect(p4.question.contains('32'), isTrue);
    expect(p4.question.contains('40'), isFalse);
    expect(xtPages.any((p) => p.title.contains('곧은 오름') && p.motionGraph?.initialVelocity == 8), isTrue);
    expect(xtPages.any((p) => p.title.contains('평평') && p.motionGraph?.initialVelocity == 0 && p.motionGraph?.acceleration == 0), isTrue);
    expect(vt.any((p) => p.id == 'P-ME-C2-06-P-G3' && p.imageAsset == 'assets/science/practice/vt_then_coast.webp'), isTrue);
    expect(vtPages.any((p) => p.illustAsset == 'assets/science/practice/vt_then_coast.webp' && p.motionGraph == null), isTrue);
    final a2 = vtAdv.firstWhere((p) => p.id == 'P-ME-C2-06-A-2');
    expect(a2.question.contains('8 m/s'), isTrue);
    expect(a2.question.contains('6 m/s'), isFalse);
    expect(a3.imageAsset, 'assets/science/practice/vt_then_coast.webp');
    for (final p in [...xt, ...vt, ...xtAdv, ...vtAdv]) {
      expect(p.question.contains('감속'), isFalse, reason: p.id);
      expect(p.imageAsset, isNot('assets/science/practice/vt_fall_g10.webp'), reason: p.id);
    }
  });

}
