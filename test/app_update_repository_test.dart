import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/app_update_repository.dart';

void main() {
  group('AppVersion', () {
    test('버전이 같으면 빌드 번호가 큰 앱을 최신으로 판단한다', () {
      final installed = AppVersion.parse('0.1.6', 38);
      final released = AppVersion.parse('0.1.6', 39);

      expect(installed.compareTo(released), lessThan(0));
    });

    test('빌드 번호보다 주·부·패치 버전을 먼저 비교한다', () {
      final installed = AppVersion.parse('0.1.6', 99);
      final released = AppVersion.parse('0.2.0', 1);

      expect(installed.compareTo(released), lessThan(0));
    });

    test('두 자리 이상의 버전도 숫자로 비교한다', () {
      final older = AppVersion.parse('1.9.9', 100);
      final newer = AppVersion.parse('1.10.0', 1);

      expect(older.compareTo(newer), lessThan(0));
    });

    test('0.1.6+38 형식은 버전 0.1.6과 빌드 38로 나눈다', () {
      final parsed = AppVersion.parse('0.1.6+38');

      expect(parsed.versionString, '0.1.6');
      expect(parsed.build, 38);
      expect(parsed.compareTo(AppVersion.parse('0.1.6', 38)), 0);
    });

    test('인자 빌드가 0이면 문자열의 +빌드를 쓴다', () {
      final parsed = AppVersion.parse('0.1.6+38', 0);

      expect(parsed.versionString, '0.1.6');
      expect(parsed.build, 38);
    });

    test('명시적 빌드 번호가 있으면 문자열 +빌드보다 인자를 우선한다', () {
      final parsed = AppVersion.parse('0.1.6+38', 39);

      expect(parsed.versionString, '0.1.6');
      expect(parsed.build, 39);
    });
  });

  test('안내 키는 정규화한 버전과 빌드 번호로 만든다', () {
    const update = AppUpdateInfo(latestVersion: '0.1.7', latestBuild: 39);

    expect(update.noticeKey, '0.1.7+39');
  });
}
