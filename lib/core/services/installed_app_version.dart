import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 지금 설치된 앱의 실제 버전 라벨(`versionName+buildNumber`).
///
/// 앱 안에 적어 둔 숫자가 아니라 설치된 패키지 정보(pubspec `version`에서 만들어진 값)를
/// 실행 중에 읽는다. 읽지 못하면 [AppLaunchConfig.versionLabel]로 대신한다.
Future<String> readInstalledVersionLabel() async {
  try {
    final info = await PackageInfo.fromPlatform();
    final name = info.version.trim();
    if (name.isEmpty) return AppLaunchConfig.versionLabel;
    final build = info.buildNumber.trim();
    return build.isEmpty ? name : '$name+$build';
  } on Object {
    return AppLaunchConfig.versionLabel;
  }
}

final installedVersionLabelProvider = FutureProvider<String>(
  (ref) => readInstalledVersionLabel(),
);
