/// 초등 과학 학년별 코스 레지스트리.
///
/// 초1~초6이 모두 열려 있다. 새 학년은 같은 [ElemScienceCourse] 형식으로 `units`를 채워
/// [all]에 이어 붙이면 학년 탭에 바로 열린다.
library;

import 'package:morpheusmath/features/science/elementary/data/elem_science_g1_units_a.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g1_units_b.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g2_units_a.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g2_units_b.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g3_units_a.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g3_units_b.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g4_units_a.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g4_units_b.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g5_units_a.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g5_units_b.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g6_units_a.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g6_units_b.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

class ElemScienceCourses {
  ElemScienceCourses._();

  static final ElemScienceCourse grade1 = ElemScienceCourse(
    grade: 1,
    title: '초1 기초 과학',
    subtitle: '슬기로운 생활과 함께 · 초3 과학 기초 다지기',
    units: [
      g1Unit1Senses,
      g1Unit2Seasons,
      g1Unit3Living,
      g1Unit4Materials,
      g1Unit5LightSound,
      g1Unit6DayNight,
    ],
  );

  static final ElemScienceCourse grade2 = ElemScienceCourse(
    grade: 2,
    title: '초2 기초 과학',
    subtitle: '슬기로운 생활과 함께 · 초3 과학 기초 다지기',
    units: [
      g2Unit1Magnet,
      g2Unit2Push,
      g2Unit3Water,
      g2Unit4Plant,
      g2Unit5Habitat,
      g2Unit6Grow,
    ],
  );

  static final ElemScienceCourse grade3 = ElemScienceCourse(
    grade: 3,
    title: '초3 과학',
    subtitle: '2022 개정 교육과정 · 힘, 동물, 식물, 한살이, 물질, 소리',
    units: [
      g3Unit1Force,
      g3Unit2Animal,
      g3Unit3Plant,
      g3Unit4Life,
      g3Unit5Matter,
      g3Unit6Sound,
    ],
  );

  static final ElemScienceCourse grade4 = ElemScienceCourse(
    grade: 4,
    title: '초4 과학',
    subtitle: '2022 개정 교육과정 · 자석, 물의 상태, 땅, 작은 생물, 밤하늘, 생태계',
    units: [
      g4Unit1Magnet,
      g4Unit2Water,
      g4Unit3Earth,
      g4Unit4Micro,
      g4Unit5Sky,
      g4Unit6Eco,
    ],
  );

  static final ElemScienceCourse grade5 = ElemScienceCourse(
    grade: 5,
    title: '초5 과학',
    subtitle: '2022 개정 교육과정 · 열, 태양계, 용해, 날씨, 운동, 산과 염기',
    units: [
      g5Unit1Heat,
      g5Unit2Solar,
      g5Unit3Solution,
      g5Unit4Weather,
      g5Unit5Motion,
      g5Unit6AcidBase,
    ],
  );

  static final ElemScienceCourse grade6 = ElemScienceCourse(
    grade: 6,
    title: '초6 과학',
    subtitle: '2022 개정 교육과정 · 지구와 달, 기체, 식물, 빛과 렌즈, 전기, 연소와 소화',
    units: [
      g6Unit1EarthMoon,
      g6Unit2Gas,
      g6Unit3Plant,
      g6Unit4Lens,
      g6Unit5Electric,
      g6Unit6Fire,
    ],
  );

  static final List<ElemScienceCourse> all = [
    grade1,
    grade2,
    grade3,
    grade4,
    grade5,
    grade6,
  ];

  static ElemScienceCourse? byGrade(int grade) {
    for (final c in all) {
      if (c.grade == grade) return c;
    }
    return null;
  }

  static ElemScienceUnit? unitById(String id) {
    for (final c in all) {
      for (final u in c.units) {
        if (u.id == id) return u;
      }
    }
    return null;
  }
}
