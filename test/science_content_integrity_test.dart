import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/force_kinds_pages.dart';
import 'package:morpheusmath/features/science/data/force_kinds_practice.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/data/science_subject_pages.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await ScienceHigh1Json.loadAll();
    await ScienceMiddle1Json.loadAll();
  });

  test('과학 맵 노드는 고유하고 모든 학습 노드가 콘텐츠에 연결된다', () async {
    final levels = PhysicsForest.allLevels;
    final ids = levels.map((level) => level.id).toList();
    expect(ids.toSet().length, ids.length);

    for (final level in levels.where((level) => level.playable && !level.isLab)) {
      // 역학과 에너지(P-EY-*)는 자체 카탈로그로 연결된다(physics_ey_theory_structure_test).
      if (MechEnergyCatalog.isEyLevel(level.id)) {
        expect(
            MechEnergyCatalog.unitFor(level.id) ??
                MechEnergyCatalog.mockFor(level.id),
            isNotNull,
            reason: level.id);
        continue;
      }
      final topicId = PhysicsForest.topicIdOf(level.id);
      final pages = PhysicsCurriculumPages.forTopic(topicId);
      expect(pages, isNotEmpty, reason: '${level.id} has no concept pages');

      expect(
        pages.every((page) =>
            page.title.trim().isNotEmpty &&
            page.points.trim().isNotEmpty &&
            page.story.trim().isNotEmpty),
        isTrue,
        reason: '${level.id} has an incomplete concept page',
      );

      if (level.isQuiz) {
        final items = PhysicsCurriculumPractice.forLevelId(level.id);
        expect(items, isNotEmpty, reason: '${level.id} has no practice items');
      }
    }
  });

  test('과학 연습문항은 정답·보기·해설을 갖는다', () {
    for (final level in PhysicsForest.allLevels
        .where((level) => level.playable && level.isQuiz)) {
      final items = PhysicsCurriculumPractice.forLevelId(level.id);
      final itemIds = <String>{};
      for (final item in items) {
        expect(itemIds.add(item.id), isTrue, reason: '${level.id}: ${item.id}');
        expect(item.question.trim(), isNotEmpty, reason: item.id);
        expect(item.why.trim(), isNotEmpty, reason: item.id);
        expect(item.choices.length, greaterThanOrEqualTo(3), reason: item.id);
        expect(item.correctIndex, inInclusiveRange(0, item.choices.length - 1),
            reason: item.id);
        expect(item.choices.every((choice) => choice.trim().isNotEmpty), isTrue,
            reason: item.id);
        expect(item.choices.toSet().length, item.choices.length,
            reason: '${item.id}: duplicate choices');
      }
    }
  });

  test('중등 과학 핵심 용어는 교과서 표현을 따른다', () {
    final gravityPages = ForceKindsPages.forTopic('P-ME-C1-02');
    final gravityText = gravityPages
        .map((page) => '${page.points}\n${page.story}\n${page.glossary ?? ''}')
        .join('\n');
    expect(gravityText, isNot(contains('중력을 발견한 뉴턴')));
    expect(gravityText, contains('무게는 중력에 따라 달라진다'));

    final forceText = ForceKindsPages.forTopic('P-ME-C1-05')
        .map((page) => '${page.points}\n${page.story}\n${page.glossary ?? ''}')
        .join('\n');
    expect(forceText, contains('만유인력 법칙'));

    final practiceText = ForceKindsPractice.arrows
        .map((item) => '${item.question}\n${item.why}\n${item.choices.join(' ')}')
        .join('\n');
    expect(practiceText, isNot(contains('중력을 발견한 뉴턴')));

    final packText = ScienceMemoryPacks.forTopic('P-ME-C1-02')!.mustRemember.join('\n');
    expect(packText, contains('중력에 따라'));

    final plantPages = ScienceSubjectPages.forTopic('B-PLANT-01');
    expect(
      plantPages.any((page) => page.points.contains('식물 종류에 따라')),
      isTrue,
    );
    final respirationPage = plantPages.firstWhere(
      (page) => page.title.contains('호흡은 밤낮'),
    );
    expect(respirationPage.points, contains('식물 세포도 밤낮 호흡'));
    expect(respirationPage.points, isNot(contains('살아있는 모든 세포, 마이토콘드리아')));

    final diversityPages = ScienceSubjectPages.forTopic('B-DIV-01');
    final protistPage = diversityPages.firstWhere(
      (page) => page.title.contains('원생생물'),
    );
    expect(protistPage.story, contains('대부분 한 세포'));
    expect(protistPage.story, isNot(contains('핵이 있는 한 세포로')));

    final animalPack = ScienceMemoryPacks.forTopic('B-ANIMAL-01')!;
    expect(animalPack.examples.join('\n'), contains('폐동맥에는 정맥혈'));
    expect(animalPack.examples.join('\n'), contains('가열하면 황적색'));

    final propertiesPack = ScienceMemoryPacks.forTopic('C-PROP-01')!;
    expect(propertiesPack.examples.join('\n'), contains('밀도가 큰 아래층'));
    expect(propertiesPack.examples.join('\n'), isNot(contains('(아래를 먼저)')));

    final atomPages = ScienceSubjectPages.forTopic('C-ATOM-01');
    final precipitatePage = atomPages.firstWhere(
      (page) => page.title.contains('앙금'),
    );
    expect(precipitatePage.points, contains('잘 녹지 않는 화합물'));
    expect(precipitatePage.points, isNot(contains('양이온과 음이온이 만나 물에 안 녹고')));

    final ionPage = atomPages.firstWhere(
      (page) => page.title.contains('극을 찾아간다'),
    );
    expect(ionPage.points, contains('파란 구리 이온이 (−)극으로 이동'));
    expect(ionPage.points, isNot(contains('구리 이온의 파란 색이')));
  });
}
