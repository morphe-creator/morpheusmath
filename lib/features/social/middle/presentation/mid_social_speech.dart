/// 중등 사회 소리 내어 읽기 연결점.
///
/// 기본은 소리 없는 [MidSocialSilentSpeaker]다. PC 앱에서는 기존 낭독 서비스(예: 과학의
/// `elemSciSpeakerProvider`)를 감싼 구현으로 [midSocialSpeakerProvider]를 덮어쓰면 된다.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class MidSocialSpeaker {
  Future<void> speak(String text);
  Future<void> stop();
}

class MidSocialSilentSpeaker implements MidSocialSpeaker {
  const MidSocialSilentSpeaker();

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

final midSocialSpeakerProvider = Provider<MidSocialSpeaker>((ref) => const MidSocialSilentSpeaker());
