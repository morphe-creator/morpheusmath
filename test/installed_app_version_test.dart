import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('설치된 패키지의 versionName+buildNumber를 그대로 읽는다', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Morpheschool',
      packageName: AppLaunchConfig.packageId,
      version: '9.8.7',
      buildNumber: '123',
      buildSignature: '',
    );
    expect(await readInstalledVersionLabel(), '9.8.7+123');
  });

  test('빌드 번호가 비어 있으면 버전 이름만 보인다', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Morpheschool',
      packageName: AppLaunchConfig.packageId,
      version: '1.2.3',
      buildNumber: '',
      buildSignature: '',
    );
    expect(await readInstalledVersionLabel(), '1.2.3');
  });

  test('버전 이름이 비어 있으면 AppLaunchConfig 값으로 대신한다', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Morpheschool',
      packageName: AppLaunchConfig.packageId,
      version: '',
      buildNumber: '5',
      buildSignature: '',
    );
    expect(await readInstalledVersionLabel(), AppLaunchConfig.versionLabel);
  });
}
