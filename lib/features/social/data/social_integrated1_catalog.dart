import 'package:morpheusmath/features/social/data/social_integrated1_unit01.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit02.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit03.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit04.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit05.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit06.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit07.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit08.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit09.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit10.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit11.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_unit12.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

/// 통합사회1 입력 자리. 2022 개정 다섯 영역을 12단원으로 나눈다.
///
/// 1단원부터 12단원까지 개념 정리와 문항이 있다. 비어 있는 단원은 없다.
const _inquiry = '통합적 관점';
const _happiness = '행복';
const _nature = '자연환경과 인간';
const _culture = '문화와 다양성';
const _space = '생활공간과 사회';

final List<SocialIntegratedArea> socialIntegrated1Areas = [
  SocialIntegratedArea(
    id: 'INT1-A1',
    title: _inquiry,
    subtitle: '1단원',
    accentValue: 0xFF1E4D8C,
    units: [socialIntegrated1Unit01],
  ),
  SocialIntegratedArea(
    id: 'INT1-A2',
    title: _happiness,
    subtitle: '2–3단원',
    accentValue: 0xFF8C3A2F,
    units: [socialIntegrated1Unit02, socialIntegrated1Unit03],
  ),
  SocialIntegratedArea(
    id: 'INT1-A3',
    title: _nature,
    subtitle: '4–6단원',
    accentValue: 0xFF8A6A2F,
    units: [
      socialIntegrated1Unit04,
      socialIntegrated1Unit05,
      socialIntegrated1Unit06,
    ],
  ),
  SocialIntegratedArea(
    id: 'INT1-A4',
    title: _culture,
    subtitle: '7–9단원',
    accentValue: 0xFF1F6F62,
    units: [
      socialIntegrated1Unit07,
      socialIntegrated1Unit08,
      socialIntegrated1Unit09,
    ],
  ),
  SocialIntegratedArea(
    id: 'INT1-A5',
    title: _space,
    subtitle: '10–12단원',
    accentValue: 0xFF2F6B3A,
    units: [
      socialIntegrated1Unit10,
      socialIntegrated1Unit11,
      socialIntegrated1Unit12,
    ],
  ),
];

List<SocialIntegratedUnit> get socialIntegrated1Units => [
  for (final area in socialIntegrated1Areas) ...area.units,
];

SocialIntegratedUnit? socialIntegrated1ById(String id) {
  for (final unit in socialIntegrated1Units) {
    if (unit.id == id) return unit;
  }
  return null;
}

/// 맵 순서의 다음 단원. 마지막이면 null.
SocialIntegratedUnit? socialIntegrated1Next(String id) {
  final units = socialIntegrated1Units;
  final index = units.indexWhere((unit) => unit.id == id);
  if (index < 0 || index + 1 >= units.length) return null;
  return units[index + 1];
}
