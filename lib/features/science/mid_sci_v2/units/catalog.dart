// 중등 과학 단원 목록 — 새 단원은 데이터 파일을 만들고 여기에 한 줄 추가.
// 순서: 2022 개정 성취기준 순 (과학 1 → 과학 2 → 과학 3)
import '../template/spec.dart';
import 'earth_crust_unit.dart';
import 'g1_u01_sustainable.dart';
import 'g1_u02_living.dart';
import 'g1_u03_heat.dart';
import 'g1_u04_states.dart';
import 'g1_u05_force.dart';
import 'g1_u06_gas.dart';
import 'g1_u07_solar.dart';
import 'g2_u08_properties.dart';
import 'g2_u10_light_wave.dart';
import 'g2_u11_atoms_ions.dart';
import 'g2_u12_plants.dart';
import 'g2_u13_animals.dart';
import 'g2_u14_electricity.dart';
import 'g2_u15_stars.dart';
import 'g3_u16_reaction.dart';
import 'g3_u17_weather.dart';
import 'g3_u18_ocean.dart';
import 'g3_u19_motion.dart';
import 'g3_u20_stimulus.dart';
import 'g3_u21_heredity.dart';
import 'g3_u22_disaster.dart';
import 'g3_u23_future.dart';

final List<UnitSpec> allUnits = [
  // 과학 1 (중1)
  g1u01, g1u02, g1u03, g1u04, g1u05, g1u06, g1u07,
  // 과학 2 (중2)
  g2u08, earthCrustUnit, g2u10, g2u11, g2u12, g2u13, g2u14, g2u15,
  // 과학 3 (중3)
  g3u16, g3u17, g3u18, g3u19, g3u20, g3u21, g3u22, g3u23,
];
