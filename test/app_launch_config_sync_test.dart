// 버전·브랜드 표기 동기화 가드.
// pubspec.yaml이 버전 정본이고, 앱 설정과 README가 같은 값을 써야 해요.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';

void main() {
  test('앱 설정 버전이 pubspec.yaml과 같아요', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match =
        RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)', multiLine: true)
            .firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml version 형식을 확인해 주세요');
    expect(AppLaunchConfig.appVersion, match!.group(1));
    expect(AppLaunchConfig.buildNumber, int.parse(match.group(2)!));
    expect(AppLaunchConfig.versionLabel, '${match.group(1)}+${match.group(2)}');
  });

  test('브랜드 표기는 모페스쿨/Morpheschool로 통일돼요', () {
    expect(AppLaunchConfig.storeDisplayNameKo, '모페스쿨');
    expect(AppLaunchConfig.storeDisplayNameEn, 'Morpheschool');
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('모르페우스 훈련소'), isFalse);
    expect(pubspec.contains('모페스쿨(Morpheschool)'), isTrue);
  });
}
