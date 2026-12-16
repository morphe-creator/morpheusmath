// 고등 사회 5과목 (통합사회 10 · 생활과 윤리 7 · 사회·문화 6 · 정치와 법 7 · 경제 7 = 37단원).
// 07 단원(생윤 동양 윤리 · 정법 정치 과정과 사법 제도 · 경제 금융 생활)은 2026-12-04 품질 점검 보강 단원.
// 통사1-07 ~ 10(문화 변동 · 사회 정의와 복지 · 국제 분쟁과 평화 · 인구와 자원)은 2026-12-04 통합사회 확장 단원.
// 새 단원은 데이터 파일을 만들고 여기 한 줄만 추가한다. 화면(UI) 코드는 공용 템플릿 그대로.
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/units/s0_tongsa.dart';
import 'package:morpheusmath/features/social/high_v2/units/s1_ethics.dart';
import 'package:morpheusmath/features/social/high_v2/units/s2_soccul.dart';
import 'package:morpheusmath/features/social/high_v2/units/s3_polilaw.dart';
import 'package:morpheusmath/features/social/high_v2/units/s4_econ.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t02.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t03.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t04.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t05.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t06.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t07.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t08.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t09.dart';
import 'package:morpheusmath/features/social/high_v2/units/tongsa/t10.dart';
import 'package:morpheusmath/features/social/high_v2/units/ethics/h02.dart';
import 'package:morpheusmath/features/social/high_v2/units/ethics/h03.dart';
import 'package:morpheusmath/features/social/high_v2/units/ethics/h04.dart';
import 'package:morpheusmath/features/social/high_v2/units/ethics/h05.dart';
import 'package:morpheusmath/features/social/high_v2/units/ethics/h06.dart';
import 'package:morpheusmath/features/social/high_v2/units/ethics/h07.dart';
import 'package:morpheusmath/features/social/high_v2/units/soccul/c02.dart';
import 'package:morpheusmath/features/social/high_v2/units/soccul/c03.dart';
import 'package:morpheusmath/features/social/high_v2/units/soccul/c04.dart';
import 'package:morpheusmath/features/social/high_v2/units/soccul/c05.dart';
import 'package:morpheusmath/features/social/high_v2/units/soccul/c06.dart';
import 'package:morpheusmath/features/social/high_v2/units/polilaw/p02.dart';
import 'package:morpheusmath/features/social/high_v2/units/polilaw/p03.dart';
import 'package:morpheusmath/features/social/high_v2/units/polilaw/p04.dart';
import 'package:morpheusmath/features/social/high_v2/units/polilaw/p05.dart';
import 'package:morpheusmath/features/social/high_v2/units/polilaw/p06.dart';
import 'package:morpheusmath/features/social/high_v2/units/polilaw/p07.dart';
import 'package:morpheusmath/features/social/high_v2/units/econ/e02.dart';
import 'package:morpheusmath/features/social/high_v2/units/econ/e03.dart';
import 'package:morpheusmath/features/social/high_v2/units/econ/e04.dart';
import 'package:morpheusmath/features/social/high_v2/units/econ/e05.dart';
import 'package:morpheusmath/features/social/high_v2/units/econ/e06.dart';
import 'package:morpheusmath/features/social/high_v2/units/econ/e07.dart';

final List<UnitSpec> tongsaUnits = [tongsaUnit, tongsa02, tongsa03, tongsa04, tongsa05, tongsa06, tongsa07, tongsa08, tongsa09, tongsa10];
final List<UnitSpec> ethicsUnits = [ethicsUnit, ethics02, ethics03, ethics04, ethics05, ethics06, ethics07];
final List<UnitSpec> socculUnits = [socculUnit, soccul02, soccul03, soccul04, soccul05, soccul06];
final List<UnitSpec> polilawUnits = [polilawUnit, polilaw02, polilaw03, polilaw04, polilaw05, polilaw06, polilaw07];
final List<UnitSpec> econUnits = [econUnit, econ02, econ03, econ04, econ05, econ06, econ07];

final List<UnitSpec> allUnits = [...tongsaUnits, ...ethicsUnits, ...socculUnits, ...polilawUnits, ...econUnits];

/// 이 카탈로그가 다루는 과목(공용 SubjArea 중 사회 5과목)
const List<SubjArea> socialAreas = [SubjArea.tongsa, SubjArea.ethics, SubjArea.soccul, SubjArea.polilaw, SubjArea.econ];
