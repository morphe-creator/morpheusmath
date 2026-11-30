import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 입학시험 요약을 기존 진도 푸시 경로에 태운다. 저장소가 cloud_sync를 직접 부르면 순환 참조가 된다.
void scheduleEntranceExamCloudPush(WidgetRef ref) {
  ref.read(cloudSyncServiceProvider).schedulePush();
}
