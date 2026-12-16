// 고등 한국사 · 한국지리 · 세계지리 3과목 × 6단원 (호롱이 이야기 · 체험 버전, T-170).
// 기존 앱 중 · 고등 한국사(연표 · 암기 · 문항 · 모의시험)는 그대로 두고 여기서는 새 단원만 나란히 연결한다.
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korhist/k01.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korhist/k02.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korhist/k03.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korhist/k04.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korhist/k05.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korhist/k06.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korgeo/g01.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korgeo/g02.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korgeo/g03.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korgeo/g04.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korgeo/g05.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/korgeo/g06.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/worldgeo/w01.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/worldgeo/w02.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/worldgeo/w03.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/worldgeo/w04.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/worldgeo/w05.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/worldgeo/w06.dart';

final List<UnitSpec> korhistUnits = [korhist01, korhist02, korhist03, korhist04, korhist05, korhist06];
final List<UnitSpec> korgeoUnits = [korgeo01, korgeo02, korgeo03, korgeo04, korgeo05, korgeo06];
final List<UnitSpec> worldgeoUnits = [worldgeo01, worldgeo02, worldgeo03, worldgeo04, worldgeo05, worldgeo06];

final List<UnitSpec> allUnits = [...korhistUnits, ...korgeoUnits, ...worldgeoUnits];

/// 이 카탈로그가 다루는 과목(공용 SubjArea 중 한국사 · 한국지리 · 세계지리)
const List<SubjArea> histGeoAreas = [SubjArea.korhist, SubjArea.korgeo, SubjArea.worldgeo];
