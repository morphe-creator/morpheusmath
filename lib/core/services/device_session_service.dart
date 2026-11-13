import 'dart:math';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DeviceSessionDecision { ignore, claim, ok, retryClaim, kick }

/// 서버의 활성 기기 값과 이 설치의 상태를 비교하는 순수 판정 함수.
DeviceSessionDecision decideDeviceSession({
  required String? serverId,
  required String localId,
  required String? claimPendingForUid,
  required String uid,
  required bool reachable,
}) {
  if (!reachable) return DeviceSessionDecision.ignore;
  final remote = serverId?.trim() ?? '';
  if (remote.isEmpty) return DeviceSessionDecision.claim;
  if (remote == localId) return DeviceSessionDecision.ok;
  if (claimPendingForUid == uid) return DeviceSessionDecision.retryClaim;
  return DeviceSessionDecision.kick;
}

/// 앱 설치마다 유지되는 무작위 ID. 계정·하드웨어 식별자는 사용하지 않는다.
abstract final class DeviceIdentity {
  static Future<String> getOrCreate(SharedPreferences prefs) async {
    final existing = prefs.getString(StorageKeys.deviceInstallId)?.trim();
    if (existing != null && existing.isNotEmpty) return existing;
    final created = _uuidV4();
    await prefs.setString(StorageKeys.deviceInstallId, created);
    return created;
  }

  static String _uuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
