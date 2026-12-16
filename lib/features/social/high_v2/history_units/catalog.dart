// 고등 역사 선택 2과목 × 6단원 (동아시아사 · 세계사).
// 새 단원은 데이터 파일을 만들고 여기 한 줄만 추가한다. 화면(UI) 코드는 공용 템플릿 그대로.
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/eastasia/ea01.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/eastasia/ea02.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/eastasia/ea03.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/eastasia/ea04.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/eastasia/ea05.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/eastasia/ea06.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/worldhist/wh01.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/worldhist/wh02.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/worldhist/wh03.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/worldhist/wh04.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/worldhist/wh05.dart';
import 'package:morpheusmath/features/social/high_v2/history_units/worldhist/wh06.dart';

final List<UnitSpec> eastasiaUnits = [eastasia01, eastasia02, eastasia03, eastasia04, eastasia05, eastasia06];
final List<UnitSpec> worldhistUnits = [worldhist01, worldhist02, worldhist03, worldhist04, worldhist05, worldhist06];

final List<UnitSpec> allUnits = [...eastasiaUnits, ...worldhistUnits];

/// 이 카탈로그가 다루는 과목(공용 SubjArea 중 역사 선택 2과목)
const List<SubjArea> historyAreas = [SubjArea.eastasia, SubjArea.worldhist];
