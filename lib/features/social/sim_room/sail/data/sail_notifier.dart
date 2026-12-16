/// 휴대폰 알림 연결부.
///
/// 엔진이 만든 [SailNotice] 목록(도착 정산·하루 1회 선단 보고·시즌 종료)을
/// 통째로 바꿔 예약해요. 프로젝트에 로컬 알림 패키지가 아직 없어서
/// 기본 구현은 앱 안 알림함([SailInAppNotifier])이에요.
/// `flutter_local_notifications`를 넣으면 MANIFEST의 어댑터
/// (`extras/sail_local_notifier.dart.txt`)로 바꿔 끼우기만 하면 돼요.
library;

import '../domain/sail_models.dart';

abstract class SailNotifier {
  /// 기존 예약을 모두 지우고 [notices]로 다시 예약해요.
  Future<void> replaceAll(List<SailNotice> notices);

  Future<void> cancelAll();

  /// OS 알림을 실제로 울릴 수 있는지(설정 화면 안내용).
  bool get deliversToDevice;
}

/// 앱 안 알림함: 예약 목록을 들고 있다가, 시각이 지난 것을 화면 배너로 보여 줘요.
class SailInAppNotifier implements SailNotifier {
  List<SailNotice> scheduled = const [];

  @override
  Future<void> replaceAll(List<SailNotice> notices) async {
    scheduled = List.unmodifiable(notices);
  }

  @override
  Future<void> cancelAll() async {
    scheduled = const [];
  }

  @override
  bool get deliversToDevice => false;
}
