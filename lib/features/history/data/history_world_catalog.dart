import 'package:morpheusmath/features/history/data/history_world_area1_units.dart';
import 'package:morpheusmath/features/history/data/history_world_area2_units.dart';
import 'package:morpheusmath/features/history/data/history_world_area3_units.dart';
import 'package:morpheusmath/features/history/data/history_world_area4_units.dart';
import 'package:morpheusmath/features/history/data/history_world_area5_units.dart';
import 'package:morpheusmath/features/history/data/history_world_area6_units.dart';
import 'package:morpheusmath/features/history/data/history_world_area7_units.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

/// 중등 세계사(2022 개정 중학교 역사① 세계사) 트리. 통합사회 틀을 그대로 쓴다.
///
/// 7개 대단원(영역) · 55개 단원. 단원 아이디는 `HST3-[대][중][소]`.
/// 지금은 뼈대다. 본문·문제는 대단원별 파일(history_world_area*_units.dart)에서
/// 단원마다 채운다. 번호(`number`)는 맵 순서이며 1·2번이 무료다.
const historyWorldIdPrefix = 'HST3-';

/// 역사학습소에서 보이는 이름.
const historyWorldLabelKo = '중등 세계사';

const historyWorldMapSubtitle = '중등 세계사 · 2022 개정 중학교 역사① 세계사';

SocialIntegratedArea _area({
  required String id,
  required String title,
  required int accentValue,
  required List<SocialIntegratedUnit> units,
}) {
  final first = units.first.number;
  final last = units.last.number;
  return SocialIntegratedArea(
    id: id,
    title: title,
    subtitle: first == last ? '$first단원' : '$first~$last단원',
    accentValue: accentValue,
    units: units,
  );
}

final List<SocialIntegratedArea> historyWorldAreas = [
  _area(
    id: 'HST3-A1',
    title: historyWorldArea1Title,
    accentValue: 0xFF6D4C41,
    units: historyWorldArea1Units,
  ),
  _area(
    id: 'HST3-A2',
    title: historyWorldArea2Title,
    accentValue: 0xFF8A6A2F,
    units: historyWorldArea2Units,
  ),
  _area(
    id: 'HST3-A3',
    title: historyWorldArea3Title,
    accentValue: 0xFF1E4D8C,
    units: historyWorldArea3Units,
  ),
  _area(
    id: 'HST3-A4',
    title: historyWorldArea4Title,
    accentValue: 0xFF1F6F62,
    units: historyWorldArea4Units,
  ),
  _area(
    id: 'HST3-A5',
    title: historyWorldArea5Title,
    accentValue: 0xFF8C3A2F,
    units: historyWorldArea5Units,
  ),
  _area(
    id: 'HST3-A6',
    title: historyWorldArea6Title,
    accentValue: 0xFF5B3A8C,
    units: historyWorldArea6Units,
  ),
  _area(
    id: 'HST3-A7',
    title: historyWorldArea7Title,
    accentValue: 0xFF2F6B3A,
    units: historyWorldArea7Units,
  ),
];

List<SocialIntegratedUnit> get historyWorldUnits => [
  for (final area in historyWorldAreas) ...area.units,
];

SocialIntegratedUnit? historyWorldById(String id) {
  if (!id.startsWith(historyWorldIdPrefix)) return null;
  for (final unit in historyWorldUnits) {
    if (unit.id == id) return unit;
  }
  return null;
}

/// 맵 순서의 다음 단원. 마지막이면 null.
SocialIntegratedUnit? historyWorldNext(String id) {
  final units = historyWorldUnits;
  final index = units.indexWhere((unit) => unit.id == id);
  if (index < 0 || index + 1 >= units.length) return null;
  return units[index + 1];
}