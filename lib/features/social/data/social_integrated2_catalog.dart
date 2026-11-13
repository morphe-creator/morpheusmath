import 'package:morpheusmath/features/social/data/social_integrated_unit07b.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit02.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit03.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit04.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit05.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit06.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit07.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit08.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit09.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit10.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit11.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit12.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit13.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit14.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit15.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit16.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit1.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

/// 통합사회2 입력 자리. 2022 개정 다섯 영역을 17단원으로 나눈다.
///
/// 1단원부터 17단원까지 개념 정리와 문항이 있다. 비어 있는 단원은 없다.
class SocialIntegratedArea {
  const SocialIntegratedArea({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.accentValue,
    required this.units,
  });

  final String id;
  final String title;
  final String subtitle;
  final int accentValue;
  final List<SocialIntegratedUnit> units;
}

const _rights = '인권 보장과 헌법';
const _justice = '사회정의와 불평등';
const _market = '시장경제와 지속가능발전';
const _peace = '세계화와 평화';
const _future = '미래와 지속가능한 삶';

final List<SocialIntegratedArea> socialIntegrated2Areas = [
  SocialIntegratedArea(
    id: 'INT2-A1',
    title: _rights,
    subtitle: '1–3단원',
    accentValue: 0xFF1E4D8C,
    units: [
      socialIntegratedUnit1,
      socialIntegratedUnit02,
      socialIntegratedUnit03,
    ],
  ),
  SocialIntegratedArea(
    id: 'INT2-A2',
    title: _justice,
    subtitle: '4–6단원',
    accentValue: 0xFF8C3A2F,
    units: [
      socialIntegratedUnit04,
      socialIntegratedUnit05,
      socialIntegratedUnit06,
    ],
  ),
  SocialIntegratedArea(
    id: 'INT2-A3',
    title: _market,
    subtitle: '7–10단원',
    accentValue: 0xFF8A6A2F,
    units: [
      socialIntegratedUnit07,
      socialIntegratedUnit07b,
      socialIntegratedUnit08,
      socialIntegratedUnit09,
    ],
  ),
  SocialIntegratedArea(
    id: 'INT2-A4',
    title: _peace,
    subtitle: '11–14단원',
    accentValue: 0xFF1F6F62,
    units: [
      socialIntegratedUnit10,
      socialIntegratedUnit11,
      socialIntegratedUnit12,
      socialIntegratedUnit13,
    ],
  ),
  SocialIntegratedArea(
    id: 'INT2-A5',
    title: _future,
    subtitle: '15–17단원',
    accentValue: 0xFF2F6B3A,
    units: [
      socialIntegratedUnit14,
      socialIntegratedUnit15,
      socialIntegratedUnit16,
    ],
  ),
];

List<SocialIntegratedUnit> get socialIntegrated2Units => [
  for (final area in socialIntegrated2Areas) ...area.units,
];

SocialIntegratedUnit? socialIntegrated2ById(String id) {
  for (final unit in socialIntegrated2Units) {
    if (unit.id == id) return unit;
  }
  return null;
}

/// 맵 순서의 다음 단원. 마지막이면 null.
SocialIntegratedUnit? socialIntegrated2Next(String id) {
  final units = socialIntegrated2Units;
  final index = units.indexWhere((unit) => unit.id == id);
  if (index < 0 || index + 1 >= units.length) return null;
  return units[index + 1];
}
