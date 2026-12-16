/// 초등 사회 학년별 코스 레지스트리 (초등 과학 `ElemScienceCourses`와 같은 구조).
///
/// 초3~초6 전 학년 오픈(학년마다 6단원 · 단원마다 개념 5단계 + 32문항 + 단원 끝 인터랙션).
/// 초5 2학기 한국사(고조선~조선)와 초6 1학기 근현대사는 연표 순서 맞추기 모듈을 그대로 재사용한다.
library;

import 'package:morpheusmath/features/social/elementary/data/elem_social_g3_units.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_g4_units.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_g5_units.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_g6_units.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

class ElemSocialCourses {
  ElemSocialCourses._();

  static const ElemSocialCourse grade3 = ElemSocialCourse(
    grade: 3,
    title: '초3 사회',
    subtitle: '2022 개정 교육과정 · 우리 고장, 고장 이야기, 교통·통신, 환경과 삶, 시대와 삶, 가족',
    units: [g3SocUnit1, g3SocUnit2, g3SocUnit3, g3SocUnit4, g3SocUnit5, g3SocUnit6],
  );

  static const ElemSocialCourse grade4 = ElemSocialCourse(
    grade: 4,
    title: '초4 사회',
    subtitle: '2022 개정 교육과정 · 지도, 지역의 역사, 공공기관, 촌락과 도시, 생산과 교환, 사회 변화',
    units: [g4SocUnit1, g4SocUnit2, g4SocUnit3, g4SocUnit4, g4SocUnit5, g4SocUnit6],
  );

  static const ElemSocialCourse grade5 = ElemSocialCourse(
    grade: 5,
    title: '초5 사회',
    subtitle: '2022 개정 교육과정 · 1학기 국토와 인권·법, 2학기 한국사(고조선~조선)',
    units: [g5SocUnit1, g5SocUnit2, g5SocUnit3, g5SocUnit4, g5SocUnit5, g5SocUnit6],
  );

  static const ElemSocialCourse grade6 = ElemSocialCourse(
    grade: 6,
    title: '초6 사회',
    subtitle: '2022 개정 교육과정 · 1학기 근현대사·민주주의·경제, 2학기 세계와 지구촌',
    units: [g6SocUnit1, g6SocUnit2, g6SocUnit3, g6SocUnit4, g6SocUnit5, g6SocUnit6],
  );

  static const List<ElemSocialCourse> all = [grade3, grade4, grade5, grade6];

  static ElemSocialCourse? byGrade(int grade) {
    for (final c in all) {
      if (c.grade == grade) return c;
    }
    return null;
  }

  static ElemSocialUnit? unitById(String id) {
    for (final c in all) {
      for (final u in c.units) {
        if (u.id == id) return u;
      }
    }
    return null;
  }
}
