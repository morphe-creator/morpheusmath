/// 중등 사회 과목 레지스트리.
///
/// 2단계: 사회①(2022 개정, 지리·문화·인구 중심) 10단원 + 사회②(2022 개정, 인권·헌법·정치·경제·법·사회·국제 사회) 10단원
/// = 20단원 모두 오픈. 단원마다 개념 5단계 + 32문항(O/X 16 + ①~⑤ 5지선다 16) + 단원 끝 인터랙션 1종.
/// 「거상」 스타일 대형 교역 시뮬레이션은 별도 「사회 통합 시뮬레이션룸」에서 다룬다(사회② 7단원은 맛보기).
library;

import 'package:morpheusmath/features/social/middle/data/mid_social_soc1_units.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_soc2_units.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';

class MidSocialCourses {
  MidSocialCourses._();

  static const MidSocialCourse soc1 = MidSocialCourse(
    course: 1,
    grade: 7,
    title: '사회①',
    subtitle: '2022 개정 교육과정 · 세계와 위치, 기후, 지형, 우리나라 자연환경, 자연재해, 문화, 세계화, 인구, 도시와 자원',
    units: [
      midSoc1Unit01,
      midSoc1Unit02,
      midSoc1Unit03,
      midSoc1Unit04,
      midSoc1Unit05,
      midSoc1Unit06,
      midSoc1Unit07,
      midSoc1Unit08,
      midSoc1Unit09,
      midSoc1Unit10,
    ],
  );

  static const MidSocialCourse soc2 = MidSocialCourse(
    course: 2,
    grade: 8,
    title: '사회②',
    subtitle: '2022 개정 교육과정 · 인권과 헌법, 국가 기관, 정치 참여, 경제와 시장, 국민 경제, 환율, 법, 사회 집단, 국제 사회',
    units: [
      midSoc2Unit01,
      midSoc2Unit02,
      midSoc2Unit03,
      midSoc2Unit04,
      midSoc2Unit05,
      midSoc2Unit06,
      midSoc2Unit07,
      midSoc2Unit08,
      midSoc2Unit09,
      midSoc2Unit10,
    ],
  );

  static const List<MidSocialCourse> all = [soc1, soc2];

  static MidSocialCourse? byCourse(int course) {
    for (final c in all) {
      if (c.course == course) return c;
    }
    return null;
  }

  static MidSocialUnit? unitById(String id) {
    for (final c in all) {
      for (final u in c.units) {
        if (u.id == id) return u;
      }
    }
    return null;
  }
}
