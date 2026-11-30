import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/force_kinds_cycle1.dart';
import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_integrated2.dart';
import 'package:morpheusmath/features/science/data/science_lab_forest.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/data/science_middle1.dart';
import 'package:morpheusmath/features/science/data/science_subject_forest.dart';

void main() {
  test('큰 갈래는 물리·화학·생명·지구과학·기타다', () {
    expect(PhysicsDomain.physics.titleKo, '물리');
    expect(PhysicsDomain.chemistry.titleKo, '화학');
    expect(PhysicsDomain.biology.titleKo, '생명');
    expect(PhysicsDomain.earth.titleKo, '지구과학');
    expect(PhysicsDomain.general.titleKo, '기타');
    expect(PhysicsDomain.general.zoneIds, [
      'middle1-u01',
      'society',
      for (var u = 1; u <= 7; u++) 'integrated-science2-u0$u',
    ]);
    // 고1 통합과학2 구역은 모두 큰 갈래에 걸려 있어야 지도(갈래 보기)에 나온다.
    final domainZoneIds = {
      for (final d in PhysicsDomain.values) ...d.zoneIds,
    };
    for (final zone in ScienceIntegrated2.zones) {
      expect(domainZoneIds, contains(zone.id), reason: zone.id);
    }
    expect(PhysicsDomain.physics.zoneIds, contains('force-kinds'));
    expect(PhysicsDomain.physics.zoneIds, contains('heat'));
    expect(PhysicsDomain.physics.zoneIds, contains('density'));
    expect(PhysicsDomain.physics.zoneIds, contains('thermo'));
    expect(
      PhysicsDomain.physics.zoneIds.indexOf('heat'),
      lessThan(PhysicsDomain.physics.zoneIds.indexOf('motion')),
    );
    final ids = PhysicsForest.allLevels.map((l) => l.id).toSet();
    for (final id in [
      'C-MOT-01-T',
      'C-MOT-01-P',
      'C-ST-01-T',
      'C-ST-02-T',
      'C-ST-02-P',
      'C-PROP-01-P',
      'C-ATOM-01-T',
      'C-RXN-01-P',
      'B-CELL-01-T',
      'B-DIV-01-T',
      'B-DIV-01-P',
      'B-CONS-01-T',
      'B-CONS-01-P',
      'B-PLANT-01-P',
      'B-ANIMAL-01-T',
      'B-NERVE-01-P',
      'B-GENE-01-T',
      'E-SUN-01-T',
      'E-SUN-02-T',
      'E-SUN-02-P',
      'E-SUN-03-T',
      'E-SUN-03-P',
      'E-GEO-01-P',
      'E-STAR-01-T',
      'E-WEATHER-01-P',
      'E-OCEAN-01-T',
      'S-INQ-01-T',
      'S-INQ-01-P',
      'S-LIFE-01-T',
    ]) {
      expect(ids.contains(id), isTrue, reason: id);
    }
  });

  test('중1 주제는 개념 다음 연습, 그다음 실전으로 이어진다', () {
    expect(PhysicsForest.nextPlayableId('E-SUN-01-T'), 'E-SUN-01-P');
    expect(PhysicsForest.nextCtaLabel('E-SUN-01-T'), '연습하기');
    expect(PhysicsForest.nextPlayableId('E-SUN-01-P'), 'E-SUN-01-X');
    expect(PhysicsForest.nextCtaLabel('E-SUN-01-P'), '실전 풀기');
    expect(
      PhysicsCurriculumPractice.forLevelId('E-SUN-01-P').length,
      greaterThanOrEqualTo(20),
    );
  });

  test('중1 연습은 주제당 20~40문항이고 보기 4개다', () {
    const ids = [
      'S-INQ-01',
      'S-LIFE-01',
      'B-CELL-01',
      'B-DIV-01',
      'B-CONS-01',
      'C-MOT-01',
      'C-ST-01',
      'C-ST-02',
      'P-TH-01',
      'P-TH-02',
      'P-TH-03',
      'P-ME-C1-01',
      'P-ME-C1-02',
      'P-ME-C1-03',
      'P-ME-C1-04',
      'P-ME-C1-05',
      'P-ME-C1-06',
      'P-ME-C1-07',
      'P-FL-02',
      'P-FL-04',
      'P-FL-05',
      'E-SUN-01',
      'E-SUN-02',
      'E-SUN-03',
    ];
    for (final id in ids) {
      final ps = PhysicsCurriculumPractice.forTopic(id);
      expect(ps.length, greaterThanOrEqualTo(20), reason: id);
      expect(ps.length, lessThanOrEqualTo(40), reason: id);
      expect(ps.every((p) => p.choices.length == 4), isTrue, reason: id);
      expect(
        ps.map((p) => p.id).toSet().length,
        ps.length,
        reason: '$id unique',
      );
    }
  });

  test('신규 단원은 DualPane 요약과 연습 4문항 이상', () {
    for (final id in [
      'C-MOT-01',
      'C-ST-01',
      'C-ST-02',
      'C-PROP-01',
      'C-ATOM-01',
      'C-RXN-01',
      'B-CELL-01',
      'B-DIV-01',
      'B-CONS-01',
      'B-PLANT-01',
      'B-ANIMAL-01',
      'B-NERVE-01',
      'B-GENE-01',
      'E-SUN-01',
      'E-SUN-02',
      'E-SUN-03',
      'E-GEO-01',
      'E-STAR-01',
      'E-WEATHER-01',
      'E-OCEAN-01',
      'S-INQ-01',
      'S-LIFE-01',
    ]) {
      final pages = PhysicsCurriculumPages.forTopic(id);
      expect(pages, isNotEmpty, reason: id);
      expect(pages.last.title, '요약', reason: id);
      final ps = PhysicsCurriculumPractice.forTopic(id);
      expect(ps.length, greaterThanOrEqualTo(4), reason: id);
    }
  });

  test('핵심 기억 팩에 공식·예시·퀴즈가 있다', () {
    for (final id in [
      'P-ME-C1-01',
      'P-ME-C1-02',
      'P-ME-C1-07',
      'P-ME-EN-04',
      'P-FL-03',
      'P-EM-03',
      'P-WV-02',
      'P-TH-02',
      'C-ATOM-01',
      'B-PLANT-01',
      'E-SUN-01',
    ]) {
      final pack = ScienceMemoryPacks.forTopic(id);
      expect(pack, isNotNull, reason: id);
      expect(pack!.formulas, isNotEmpty, reason: id);
      expect(pack.examples, isNotEmpty, reason: id);
      expect(pack.mustRemember, isNotEmpty, reason: id);
      expect(pack.quizzes.length, greaterThanOrEqualTo(3), reason: id);
    }
  });

  test('중1 힘·열 기억 팩에 교육과정이 빼는 식이 없다', () {
    final gravity = ScienceMemoryPacks.forTopic('P-ME-C1-02')!;
    expect(gravity.formulas.any((f) => f.contains('W = mg')), isTrue);
    expect(gravity.formulas.any((f) => f.contains('F = ma')), isFalse);
    final heat = ScienceMemoryPacks.forTopic('P-TH-01')!;
    expect(heat.mustRemember.any((m) => m.contains('Q=cmΔT')), isTrue);
    final ohm = ScienceMemoryPacks.forTopic('P-EM-03')!;
    expect(ohm.mustRemember.any((m) => m.contains('합성저항')), isTrue);
  });

  test('중력 연습에 W=mg 족보 유형이 있다', () {
    final ps = PhysicsCurriculumPractice.forLevelId('P-ME-C1-02-P');
    expect(ps.length, greaterThanOrEqualTo(10));
    expect(ps.any((p) => p.question.contains('g=10')), isTrue);
  });

  test('중1 1단원 탐구·문명은 DualPane과 에이크만 기출을 갖는다', () {
    final inquiry = PhysicsCurriculumPages.forTopic('S-INQ-01');
    expect(inquiry.length, greaterThanOrEqualTo(7));
    expect(inquiry.last.title, '요약');
    expect(inquiry.any((p) => p.points.contains('가설')), isTrue);
    expect(inquiry.any((p) => p.story.contains('에이크만')), isTrue);
    expect(inquiry.any((p) => p.points.contains('독립')), isTrue);
    expect(inquiry.any((p) => p.points.contains('통제')), isTrue);
    expect(inquiry.any((p) => p.story.contains('가리')), isTrue);
    final inquiryPs = PhysicsCurriculumPractice.forTopic('S-INQ-01');
    expect(inquiryPs.length, greaterThanOrEqualTo(10));
    expect(inquiryPs.any((p) => p.question.contains('독립 변인')), isTrue);
    expect(inquiryPs.any((p) => p.question.contains('종속 변인')), isTrue);
    expect(inquiryPs.any((p) => p.question.contains('같이 바꿨')), isTrue);
    expect(inquiry.any((p) => p.points.contains('관찰')), isTrue);
    expect(
      inquiry.any((p) => p.story.contains('여러 번') || p.points.contains('여러 번')),
      isTrue,
    );
    expect(
      inquiryPs.any(
        (p) => p.imageAsset == 'assets/science/practice/inquiry_numbers.webp',
      ),
      isTrue,
    );
    expect(inquiryPs.any((p) => p.question.contains('18마리')), isTrue);
    expect(inquiryPs.any((p) => p.question.contains('세 번 반복')), isTrue);

    final civ = PhysicsCurriculumPages.forTopic('S-LIFE-01');
    expect(civ.any((p) => p.points.contains('태양 중심설')), isTrue);
    expect(civ.any((p) => p.points.contains('암모니아')), isTrue);
    final civPs = PhysicsCurriculumPractice.forTopic('S-LIFE-01');
    expect(civPs.length, greaterThanOrEqualTo(20));
    expect(civPs.any((p) => p.question.contains('지속가능')), isTrue);
    expect(
      civPs.any((p) => p.choices.any((choice) => choice.contains('자원 사용'))),
      isTrue,
    );
    expect(
      civ.any((p) => p.story.contains('일회용') || p.points.contains('일회용')),
      isTrue,
    );
    expect(
      civ.any((p) => p.tables.any((t) => t.headers.contains('함께 볼 영향'))),
      isTrue,
    );

    final pack = ScienceMemoryPacks.forTopic('S-INQ-01');
    expect(pack, isNotNull);
    expect(pack!.quizzes.length, greaterThanOrEqualTo(3));
  });

  test('중1 2단원 세포·다양성·보전은 DualPane과 이유 문항을 갖는다', () {
    final cell = PhysicsCurriculumPages.forTopic('B-CELL-01');
    expect(cell.last.title, '요약');
    expect(cell.any((p) => p.points.contains('마이토콘드리아')), isTrue);
    expect(cell.any((p) => p.story.contains('일을 나누')), isTrue);
    expect(cell.any((p) => p.points.contains('조직계')), isTrue);
    expect(cell.any((p) => p.points.contains('세포 → 조직 → 조직계')), isTrue);
    expect(cell.any((p) => p.points.contains('표피')), isTrue);
    expect(cell.any((p) => p.story.contains('일부 동물')), isTrue);
    expect(
      cell.any((p) => p.story.contains('한 줄의 일') || p.story.contains('관통해')),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('B-CELL-01').any(
        (p) =>
            p.imageAsset ==
            'assets/science/practice/cell_animal_plant_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('B-CELL-01').length,
      greaterThanOrEqualTo(20),
    );

    final div = PhysicsCurriculumPages.forTopic('B-DIV-01');
    expect(div.any((p) => p.points.contains('변이')), isTrue);
    expect(div.any((p) => p.points.contains('올드필드')), isTrue);
    expect(div.any((p) => p.points.contains('5계')), isTrue);
    expect(div.any((p) => p.story.contains('원생생물')), isTrue);
    expect(div.any((p) => p.story.contains('유글레나')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('B-DIV-01').any(
        (p) =>
            p.imageAsset ==
            'assets/science/practice/diversity_5kingdoms_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('B-DIV-01').length,
      greaterThanOrEqualTo(20),
    );

    final cons = PhysicsCurriculumPages.forTopic('B-CONS-01');
    expect(cons.any((p) => p.story.contains('먹이그물')), isTrue);
    expect(cons.any((p) => p.points.contains('생태 통로')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('B-CONS-01').any(
        (p) => p.imageAsset == 'assets/science/practice/conservation_webs.webp',
      ),
      isFalse,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('B-CONS-01').length,
      greaterThanOrEqualTo(20),
    );
  });

  test('중1 3단원 온도와 열은 DualPane과 세 길·비열 문항을 갖는다', () {
    final t = PhysicsCurriculumPages.forTopic('P-TH-01');
    expect(t.last.title, '요약');
    expect(t.any((p) => p.story.contains('뒤집힌')), isTrue);
    expect(t.any((p) => p.points.contains('열평형')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('P-TH-01').any(
        (p) => p.imageAsset == 'assets/science/practice/heat_particles_plain.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('P-TH-01').length,
      greaterThanOrEqualTo(20),
    );

    final m = PhysicsCurriculumPages.forTopic('P-TH-02');
    expect(m.any((p) => p.points.contains('전도')), isTrue);
    expect(m.any((p) => p.points.contains('대류')), isTrue);
    expect(m.any((p) => p.points.contains('복사')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('P-TH-02').any(
        (p) =>
            p.imageAsset ==
            'assets/science/practice/heat_three_paths_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('P-TH-02').length,
      greaterThanOrEqualTo(20),
    );

    final e = PhysicsCurriculumPages.forTopic('P-TH-03');
    expect(e.any((p) => p.points.contains('비열')), isTrue);
    expect(e.any((p) => p.story.contains('Q=cmΔT')), isTrue);
    expect(e.any((p) => p.points.contains('바이메탈')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic(
        'P-TH-03',
      ).any((p) => p.imageAsset == 'assets/science/practice/heat_bimetal.webp'),
      isFalse,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('P-TH-03').length,
      greaterThanOrEqualTo(20),
    );
  });

  test('중1 4단원 입자·상태·열은 DualPane과 이유 문항을 갖는다', () {
    final mot = PhysicsCurriculumPages.forTopic('C-MOT-01');
    expect(mot.last.title, '요약');
    expect(mot.any((p) => p.points.contains('확산')), isTrue);
    expect(mot.any((p) => p.story.contains('젓')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('C-MOT-01').length,
      greaterThanOrEqualTo(20),
    );

    final st = PhysicsCurriculumPages.forTopic('C-ST-01');
    expect(st.any((p) => p.points.contains('승화')), isTrue);
    expect(st.any((p) => p.story.contains('배열')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('C-ST-01').any(
        (p) =>
            p.imageAsset ==
            'assets/science/practice/state_particles_plain_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('C-ST-01').length,
      greaterThanOrEqualTo(20),
    );

    final heat = PhysicsCurriculumPages.forTopic('C-ST-02');
    expect(heat.any((p) => p.story.contains('배열을 풀어')), isTrue);
    expect(heat.any((p) => p.points.contains('흡수')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('C-ST-02').any(
        (p) =>
            p.imageAsset == 'assets/science/practice/heating_curve_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('C-ST-02').length,
      greaterThanOrEqualTo(20),
    );
  });

  test('중1 7단원 태양계·지구 운동·달 운동은 DualPane과 장면 문항을 갖는다', () {
    final sun = PhysicsCurriculumPages.forTopic('E-SUN-01');
    expect(sun.last.title, '요약');
    expect(sun.any((p) => p.points.contains('지구형')), isTrue);
    expect(sun.any((p) => p.points.contains('흑점')), isTrue);
    expect(sun.any((p) => p.story.contains('왜소')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic(
        'E-SUN-01',
      ).any((p) => p.imageAsset == 'assets/science/practice/planet_types_plain.webp'),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('E-SUN-01').length,
      greaterThanOrEqualTo(20),
    );

    final spin = PhysicsCurriculumPages.forTopic('E-SUN-02');
    expect(spin.last.title, '요약');
    expect(spin.any((p) => p.points.contains('일주')), isTrue);
    expect(spin.any((p) => p.story.contains('공전')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic(
        'E-SUN-02',
      ).any((p) => p.question.contains('별자리')),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('E-SUN-02').length,
      greaterThanOrEqualTo(20),
    );

    final moon = PhysicsCurriculumPages.forTopic('E-SUN-03');
    expect(moon.last.title, '요약');
    expect(moon.any((p) => p.points.contains('태양-달-지구')), isTrue);
    expect(moon.any((p) => p.points.contains('태양-지구-달')), isTrue);
    expect(moon.any((p) => p.story.contains('삭')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('E-SUN-03').any(
        (p) =>
            p.imageAsset == 'assets/science/practice/moon_phases_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('E-SUN-03').any(
        (p) =>
            p.imageAsset == 'assets/science/practice/eclipse_align_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('E-SUN-03').length,
      greaterThanOrEqualTo(20),
    );
    expect(
      PhysicsCurriculumPractice.forTopic(
        'E-SUN-03',
      ).every((p) => p.choices.length >= 4),
      isTrue,
    );

    expect(ScienceMemoryPacks.forTopic('E-SUN-02'), isNotNull);
    expect(ScienceMemoryPacks.forTopic('E-SUN-03'), isNotNull);
  });

  test('중1 6단원 압력·보일·샤를은 DualPane과 장면 문항을 갖는다', () {
    final p = PhysicsCurriculumPages.forTopic('P-FL-02');
    expect(p.last.title, '요약');
    expect(
      p.any((x) => x.points.contains('입자 충돌') || x.points.contains('벽을 치면')),
      isTrue,
    );
    expect(p.any((x) => x.story.contains('못')), isTrue);
    expect(p.any((x) => x.story.contains('축구공')), isTrue);
    final pps = PhysicsCurriculumPractice.forTopic('P-FL-02');
    expect(pps.length, greaterThanOrEqualTo(20));
    expect(pps.every((x) => x.choices.length >= 4), isTrue);
    expect(pps.any((x) => x.question.contains('못')), isTrue);
    expect(
      pps.any(
        (x) =>
            x.imageAsset == 'assets/science/practice/pressure_area_numbers.webp',
      ),
      isFalse,
    );

    final boyle = PhysicsCurriculumPages.forTopic('P-FL-04');
    expect(boyle.last.title, '요약');
    expect(boyle.any((x) => x.points.contains('보일')), isTrue);
    expect(boyle.any((x) => x.story.contains('과자봉지')), isTrue);
    expect(boyle.any((x) => x.points.contains('PV=일정')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('P-FL-04').length,
      greaterThanOrEqualTo(20),
    );
    expect(
      PhysicsCurriculumPractice.forTopic(
        'P-FL-04',
      ).any((x) => x.question.contains('과자봉지')),
      isTrue,
    );

    final charles = PhysicsCurriculumPages.forTopic('P-FL-05');
    expect(charles.last.title, '요약');
    expect(charles.any((x) => x.points.contains('샤를')), isTrue);
    expect(charles.any((x) => x.story.contains('풍선')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('P-FL-05').length,
      greaterThanOrEqualTo(20),
    );
    expect(boyle.any((x) => x.points.contains('가로 = 부피')), isTrue);
    expect(charles.any((x) => x.points.contains('가로 = 온도')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic(
        'P-FL-04',
      ).any((x) => x.imageAsset == 'assets/science/practice/boyle_pv_plain.webp'),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic(
        'P-FL-05',
      ).any((x) => x.imageAsset == 'assets/science/practice/charles_vt_plain.webp'),
      isTrue,
    );

    final ids = PhysicsForest.allLevels.map((l) => l.id).toSet();
    expect(ids.contains('P-FL-05-T'), isTrue);
    expect(ids.contains('P-FL-05-P'), isTrue);

    final gasPack = ScienceMemoryPacks.forTopic('P-FL-04')!;
    expect(gasPack.mustRemember.any((m) => m.contains('PV=일정')), isTrue);
    expect(ScienceMemoryPacks.forTopic('P-FL-05'), isNotNull);
  });

  test('중1 5단원 알짜힘은 나란·수직·비스듬을 DualPane으로 갖는다', () {
    final ids = ForceKindsCycle1.levels.map((l) => l.id).toList();
    expect(ids.indexOf('P-ME-C1-05-T'), lessThan(ids.indexOf('P-ME-C1-07-T')));
    expect(ids.indexOf('P-ME-C1-07-T'), lessThan(ids.indexOf('P-ME-C1-02-T')));
    expect(ids.indexOf('P-ME-C1-02-T'), lessThan(ids.indexOf('P-ME-C1-06-T')));

    final net = PhysicsCurriculumPages.forTopic('P-ME-C1-06');
    expect(net.last.title, '요약');
    expect(net.any((p) => p.points.contains('나란')), isTrue);
    expect(net.any((p) => p.points.contains('수직')), isTrue);
    expect(net.any((p) => p.story.contains('F=ma')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('P-ME-C1-06').any(
        (p) =>
            p.imageAsset ==
            'assets/science/practice/net_force_three_numbers.webp',
      ),
      isTrue,
    );
    expect(
      PhysicsCurriculumPractice.forTopic('P-ME-C1-06').length,
      greaterThanOrEqualTo(20),
    );

    final grav = PhysicsCurriculumPages.forTopic('P-ME-C1-02');
    expect(grav.any((p) => p.points.contains('W = mg') || p.story.contains('W = mg')), isTrue);
    expect(grav.any((p) => p.points.contains('달의 질량이 작아')), isTrue);
    expect(grav.any((p) => p.story.contains('떨어진다는 개념이 없어')), isTrue);
    expect(grav.any((p) => p.points.contains('중력가속도')), isTrue);
    expect(grav.last.story.contains('질량과 무게를 혼동하지'), isTrue);
    final gPack = ScienceMemoryPacks.forTopic('P-ME-C1-02')!;
    expect(gPack.mustRemember.any((m) => m.contains('혼동하지 않는다')), isTrue);
    expect(gPack.examples.any((e) => e.contains('5 N')), isTrue);
    expect(
      PhysicsCurriculumPractice.forTopic('P-ME-C1-02').any(
        (p) =>
            p.imageAsset == 'assets/science/practice/gravity_mass_weight.webp',
      ),
      isFalse,
    );

    final compose = PhysicsCurriculumPages.forTopic('P-ME-C1-07');
    expect(compose.any((p) => p.points.contains('한 줄')), isTrue);
  });

  test('중2 물질의 특성은 DualPane이 두껍고 연습이 20~40이다', () {
    final pages = PhysicsCurriculumPages.forTopic('C-PROP-01');
    expect(pages.length, greaterThanOrEqualTo(10));
    expect(pages.last.title, '요약');
    expect(pages.any((p) => p.story.contains('이 별')), isFalse);
    expect(pages.any((p) => p.points.contains('밀도')), isTrue);
    expect(pages.any((p) => p.points.contains('용해도')), isTrue);
    expect(pages.any((p) => p.story.contains('균일')), isTrue);
    expect(pages.any((p) => p.story.contains('압력밥솥')), isTrue);
    expect(pages.any((p) => p.story.contains('잠수')), isTrue);
    expect(pages.any((p) => p.story.contains('재결정')), isTrue);
    expect(pages.any((p) => p.story.contains('분별 깔때기')), isTrue);
    expect(pages.any((p) => p.story.contains('그 물질만의 차이')), isTrue);
    expect(
      pages.any(
        (p) => p.illustAsset == 'assets/science/practice/prop_heat_curves.webp',
      ),
      isTrue,
    );
    final ps = PhysicsCurriculumPractice.forTopic('C-PROP-01');
    expect(ps.length, greaterThanOrEqualTo(20));
    expect(ps.length, lessThanOrEqualTo(40));
    expect(ps.every((p) => p.choices.length == 4), isTrue);
    expect(
      ps.any(
        (p) =>
            p.imageAsset == 'assets/science/practice/prop_funnel_numbers.webp',
      ),
      isTrue,
    );
    expect(ps.any((p) => p.id == 'C-PROP-01-P-39'), isTrue);
    final pack = ScienceMemoryPacks.forTopic('C-PROP-01')!;
    expect(pack.formulas.any((f) => f.contains('밀도')), isTrue);
    expect(pack.mustRemember.any((m) => m.contains('\uBD84\uB9AC')), isTrue);
    expect(pack.quizzes.length, greaterThanOrEqualTo(3));
  });

  test('중2 물질의 구성은 본줄과 추가 확인(불꽃·앙금)을 갖는다', () {
    final pages = PhysicsCurriculumPages.forTopic('C-ATOM-01');
    expect(pages.length, greaterThanOrEqualTo(10));
    expect(pages.last.title, '요약');
    expect(pages.any((p) => p.story.contains('이 별')), isFalse);
    expect(pages.any((p) => p.points.contains('양성자')), isTrue);
    expect(pages.any((p) => p.points.contains('주기율표')), isTrue);
    expect(pages.any((p) => p.story.contains('18족')), isTrue);
    expect(
      pages.any((p) => p.title.contains('추가 학습') && p.story.contains('불꽃')),
      isTrue,
    );
    expect(
      pages.any((p) => p.title.contains('추가 학습') && p.points.contains('앙금')),
      isTrue,
    );
    expect(pages.any((p) => p.points.contains('질량수')), isTrue);
    final ps = PhysicsCurriculumPractice.forTopic('C-ATOM-01');
    expect(ps.length, greaterThanOrEqualTo(20));
    expect(ps.length, lessThanOrEqualTo(40));
    expect(ps.every((p) => p.choices.length == 4), isTrue);
    expect(
      ps.any(
        (p) => p.imageAsset == 'assets/science/practice/atom_flame_numbers.webp',
      ),
      isTrue,
    );
    expect(ps.any((p) => p.question.contains('추가 학습')), isTrue);
    final pack = ScienceMemoryPacks.forTopic('C-ATOM-01')!;
    expect(pack.mustRemember.any((m) => m.contains('추가')), isTrue);
    expect(pack.mustRemember.any((m) => m.contains('질량수')), isTrue);
  });

  test('중2 식물과 에너지는 광합성·호흡·저장을 갖고 증산을 뺀다', () {
    final pages = PhysicsCurriculumPages.forTopic('B-PLANT-01');
    expect(pages.length, greaterThanOrEqualTo(7));
    expect(pages.last.title, '요약');
    expect(pages.any((p) => p.story.contains('이 별')), isFalse);
    expect(pages.any((p) => p.points.contains('엽록체')), isTrue);
    expect(pages.any((p) => p.story.contains('마이토콘드리아')), isTrue);
    expect(pages.any((p) => p.points.contains('체관')), isTrue);
    expect(
      pages.any((p) => p.title.contains('더 알아보기') && p.story.contains('증산')),
      isTrue,
    );
    final ps = PhysicsCurriculumPractice.forTopic('B-PLANT-01');
    expect(ps.length, greaterThanOrEqualTo(20));
    expect(ps.length, lessThanOrEqualTo(40));
    expect(ps.every((p) => p.choices.length == 4), isTrue);
    expect(
      ps.any(
        (p) => p.imageAsset == 'assets/science/practice/plant_gas_numbers.webp',
      ),
      isTrue,
    );
    expect(ps.any((p) => p.choices.contains('증산 작용')), isTrue);
    final pack = ScienceMemoryPacks.forTopic('B-PLANT-01')!;
    expect(pack.formulas.any((f) => f.contains('체관')), isTrue);
    expect(pack.mustRemember.any((m) => m.contains('마이토콘드리아')), isTrue);
  });

  test('중2 동물과 에너지는 네 계를 세포호흡으로 잇는다', () {
    final pages = PhysicsCurriculumPages.forTopic('B-ANIMAL-01');
    expect(pages.length, greaterThanOrEqualTo(10));
    expect(pages.last.title, '요약');
    expect(pages.any((p) => p.story.contains('이 별')), isFalse);
    expect(pages.any((p) => p.points.contains('아밀레이스')), isTrue);
    expect(pages.any((p) => p.points.contains('폐순환')), isTrue);
    expect(pages.any((p) => p.story.contains('세포호흡')), isTrue);
    expect(pages.any((p) => p.points.contains('중1')), isTrue);
    final ps = PhysicsCurriculumPractice.forTopic('B-ANIMAL-01');
    expect(ps.length, greaterThanOrEqualTo(20));
    expect(ps.length, lessThanOrEqualTo(40));
    expect(ps.every((p) => p.choices.length == 4), isTrue);
    expect(
      ps.any(
        (p) =>
            p.imageAsset ==
            'assets/science/practice/animal_circuit_numbers.webp',
      ),
      isTrue,
    );
    final pack = ScienceMemoryPacks.forTopic('B-ANIMAL-01')!;
    expect(pack.mustRemember.any((m) => m.contains('동맥혈')), isTrue);
  });

  test('각 갈래에서 중1 개념이 앞에 모인다', () {
    expect(ScienceMiddle1.ofId('P-ME-C1-01-T'), isTrue);
    expect(ScienceMiddle1.ofId('P-TH-03-P'), isTrue);
    expect(ScienceMiddle1.ofId('P-FL-05-T'), isTrue);
    expect(ScienceMiddle1.ofId('P-FL-03-T'), isTrue);
    expect(ScienceMiddle1.ofId('P-TH-P1-01-T'), isFalse);
    expect(ScienceMiddle1.ofId('P-FL-01-T'), isTrue);
    expect(ScienceMiddle1.ofId('P-FL-01-A'), isTrue);
    expect(ScienceMiddle1.ofId('C-ST-02-P'), isTrue);
    expect(ScienceMiddle1.ofId('C-PROP-01-T'), isFalse);
    expect(ScienceMiddle1.ofId('B-CONS-01-P'), isTrue);
    expect(ScienceMiddle1.ofId('B-PLANT-01-T'), isFalse);
    expect(ScienceMiddle1.ofId('E-SUN-03-T'), isTrue);
    expect(ScienceMiddle1.ofId('E-GEO-01-T'), isFalse);
    expect(ScienceMiddle1.ofId('S-LIFE-01-P'), isTrue);

    for (final domain in PhysicsDomain.values) {
      final byId = {for (final zone in PhysicsForest.zones) zone.id: zone};
      final levels = [for (final id in domain.zoneIds) ...?byId[id]?.levels];
      final firstLater = levels.indexWhere((l) => !ScienceMiddle1.ofLevel(l));
      if (firstLater < 0) {
        expect(
          levels.every(ScienceMiddle1.ofLevel),
          isTrue,
          reason: domain.name,
        );
        continue;
      }
      expect(
        levels.take(firstLater).every(ScienceMiddle1.ofLevel),
        isTrue,
        reason: domain.name,
      );
      expect(
        levels.skip(firstLater).any(ScienceMiddle1.ofLevel),
        isFalse,
        reason: '${domain.name} 중1이 선 뒤에 남아 있다',
      );
    }
  });

  test('학습소 맵에는 실험 별이 없고 실험소에 모인다', () {
    expect(
      PhysicsForest.learningZones.every(
        (z) => z.levels.every((l) => !l.isLab),
      ),
      isTrue,
    );
    final labIds = PhysicsForest.labLevels.map((l) => l.id).toSet();
    expect(labIds, contains(ForceMechanicsCycle2.labId));
    expect(labIds, contains(PhysicsForest.fallLabId));
    expect(labIds, contains(PhysicsForest.boatLabId));
    expect(labIds, contains(PhysicsForest.pileLabId));
    expect(labIds, contains(PhysicsForest.gasLabId));
    expect(labIds, contains(PhysicsForest.mirrorLabId));
    expect(labIds, contains(PhysicsForest.lensLabId));
    expect(labIds, contains(ScienceSubjectForest.neutralizationLabId));
    expect(labIds, contains(ScienceSubjectForest.redoxLabId));
    expect(labIds, contains(ScienceSubjectForest.flameLabId));
    expect(labIds, contains(PhysicsForest.heatLabId));
    expect(labIds, contains(PhysicsForest.expandLabId));
    expect(labIds, contains(PhysicsForest.pressureLabId));
    expect(labIds, contains(PhysicsForest.chargeLabId));
    expect(labIds, contains(PhysicsForest.circuitLabId));
    expect(labIds, contains(PhysicsForest.magnetLabId));
    expect(labIds, contains(PhysicsForest.projectileLabId));
    expect(labIds.length, 17);
    final mapIds = ScienceLabForest.zones
        .expand((z) => z.levels.map((l) => l.id))
        .toSet();
    expect(mapIds, labIds);
    expect(ScienceLabForest.zonesFor(PhysicsDomain.physics).length, 6);
    expect(ScienceLabForest.zonesFor(PhysicsDomain.chemistry).length, 3);
    expect(
      ScienceLabForest.zonesFor(PhysicsDomain.chemistry)
          .expand((z) => z.levels.map((l) => l.id))
          .toSet(),
      {
        ScienceSubjectForest.neutralizationLabId,
        ScienceSubjectForest.redoxLabId,
        ScienceSubjectForest.flameLabId,
      },
    );
    expect(PhysicsForest.nextPlayableId(ForceMechanicsCycle2.theoryId),
        ForceMechanicsCycle2.practiceId);
    expect(PhysicsForest.nextPlayableId('P-ME-C2-04-T'), 'P-ME-C2-04-P');
  });

  test('2022 용어 마이토콘드리아를 쓴다', () {
    final pages = PhysicsCurriculumPages.forTopic('B-CELL-01');
    expect(pages.any((p) => p.points.contains('마이토콘드리아')), isTrue);
  });

  test('힘의 표시는 방향·지면·남는 힘·뉴턴 단위를 갖는다', () {
    final pages = PhysicsCurriculumPages.forTopic('P-ME-C1-05');
    expect(pages.any((p) => p.points.contains('방향이 다르면 다른 힘')), isTrue);
    expect(pages.any((p) => p.points.contains('끝이 다르면 다른 힘')), isFalse);
    expect(pages.any((p) => p.story.contains('지면이 우리를 밀고')), isTrue);
    expect(pages.any((p) => p.story.contains('바닥이 없으면')), isTrue);
    expect(pages.any((p) => p.story.contains('시작과 끝점을 연결')), isTrue);
    expect(pages.last.story.contains('힘의 단위는 N'), isTrue);
    expect(pages.last.story.contains('숫자 단위는 N'), isFalse);
    expect(pages.last.story.contains('뉴턴'), isTrue);
    expect(
      pages.every((p) => p.illustAsset != null && p.illustAsset!.isNotEmpty),
      isTrue,
    );
    final pack = ScienceMemoryPacks.forTopic('P-ME-C1-05')!;
    expect(pack.examples.any((e) => e.contains('남는 힘은 8 N')), isTrue);
    expect(pack.examples.any((e) => e.contains('남는 손 8')), isFalse);
    final ps = PhysicsCurriculumPractice.forTopic('P-ME-C1-05');
    expect(ps.any((p) => p.choices.any((c) => c.contains('지면이 반대'))), isTrue);
    expect(ps.any((p) => p.why.contains('뉴턴의 업적')), isTrue);
  });

  test('힘의 합성 보기는 정답만 화살표·방향을 갖지 않는다', () {
    bool hasArrow(String c) => c.contains('→') || c.contains('←');
    bool hasDirWord(String c) =>
        c.contains('오른쪽') || c.contains('왼쪽') || RegExp(r'(앞|뒤)').hasMatch(c);
    bool bareNewton(String c) =>
        RegExp(r'^\d+(\.\d+)?\s*N$').hasMatch(c.trim());

    for (final p in PhysicsCurriculumPractice.forTopic('P-ME-C1-07')) {
      final arrows = p.choices.where(hasArrow).length;
      if (arrows > 0) {
        expect(
          arrows,
          p.choices.length,
          reason: '${p.id} 화살표는 모든 보기에 있거나 없어야 한다',
        );
      }
      final dirs = p.choices.where(hasDirWord).length;
      final bares = p.choices.where(bareNewton).length;
      expect(
        dirs > 0 && bares > 0,
        isFalse,
        reason: '${p.id} 정답만 방향을 붙이면 답이 보인다',
      );
    }
    final first = PhysicsCurriculumPractice.forTopic(
      'P-ME-C1-07',
    ).firstWhere((p) => p.id == 'P-ME-C1-07-P-G1');
    expect(first.choices.every(hasArrow), isTrue);
    final pages = PhysicsCurriculumPages.forTopic('P-ME-C1-07');
    expect(
      pages.every((p) => p.illustAsset != null && p.illustAsset!.isNotEmpty),
      isTrue,
    );
  });

  test('작용·반작용 연습은 손바닥이 아픈 이유를 묻는다', () {
    final ps = PhysicsCurriculumPractice.forTopic('P-ME-C1-01');
    final box = ps.firstWhere((p) => p.id == 'P-ME-C1-01-P-4');
    expect(box.question, '은설이 상자를 밀 때, 손바닥이 아픈 이유는?');
    expect(box.choices[box.correctIndex], '상자가 손을 밀기 때문이다');
    expect(box.question.contains('장면은?'), isFalse);
    final wall = ps.firstWhere((p) => p.id == 'P-ME-C1-01-P-13');
    expect(wall.question, contains('손바닥이 아픈 이유는?'));
    expect(wall.choices[wall.correctIndex], '벽도 손을 밀기 때문이다');
  });
}
