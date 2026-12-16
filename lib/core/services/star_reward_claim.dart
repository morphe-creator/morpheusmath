import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';

/// 서버가 적어 준 로그인·로비 별 보상.
class StarRewardGrant {
  const StarRewardGrant({
    required this.status,
    required this.kind,
    required this.amount,
    required this.redStars,
    required this.blueStars,
    required this.yellowStars,
    required this.redKnown,
    required this.blueKnown,
    required this.yellowKnown,
    this.slots = const [],
    this.hiddenStarCount = 0,
    this.activeRoomId,
  });

  final String status;
  final StarKind kind;
  final int amount;
  final int redStars;
  final int blueStars;
  final int yellowStars;

  /// 서버 progress에 그 색 숫자가 있었는지. 없으면 0으로 덮어쓰지 않는다.
  final bool redKnown;
  final bool blueKnown;
  final bool yellowKnown;

  /// 현재 방에서 줍을 수 있는 활성 별의 slot.
  final List<int> slots;

  /// Number of uncollected stars across the school (0–5).
  final int hiddenStarCount;

  /// 현재 활성 별이 배치된 방 ID.
  final String? activeRoomId;

  bool get granted => status == 'granted';

  bool knownFor(StarKind kind) => switch (kind) {
    StarKind.red => redKnown,
    StarKind.blue => blueKnown,
    StarKind.yellow => yellowKnown,
  };
}

/// `claimStarReward` 호출. 실패하면 별을 기기에 넣지 않는다.
class StarRewardClaim {
  static const claims = {
    'daily-login',
    'lobby-hour',
    'lobby-status',
    'lobby-pick',
  };

  Future<StarRewardGrant> claim(
    String claim, {
    int? slot,
    String? roomId,
  }) async {
    if (!FirebaseBootstrap.isReady ||
        FirebaseAuth.instance.currentUser == null) {
      throw StateError('로그인과 Firebase 연결이 필요합니다.');
    }
    if (!claims.contains(claim)) {
      throw ArgumentError('별 보상 종류가 올바르지 않습니다.');
    }
    if (claim == 'lobby-pick' && slot == null) {
      throw ArgumentError('줍는 별 위치가 필요합니다.');
    }
    final callable = FirebaseFunctions.instanceFor(
      region: PurchaseRecorder.region,
    ).httpsCallable('claimStarReward');
    final response = await callable.call(<String, Object>{
      'claim': claim,
      'slot': ?slot,
      'roomId': ?roomId,
      if (claim == 'lobby-status' || claim == 'lobby-pick')
        'lobbySlotsVersion': 2,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'appVersion': const String.fromEnvironment('APP_VERSION'),
    });
    final data = response.data;
    if (data is! Map) {
      throw StateError('별 보상 응답이 비어 있습니다.');
    }
    final map = Map<Object?, Object?>.from(data);
    final kind = switch (map['kind']) {
      'yellow' => StarKind.yellow,
      'red' => StarKind.red,
      _ => StarKind.blue,
    };
    final rawSlots = map['slots'];
    final parsedSlots = rawSlots is List
        ? [
            for (final v in rawSlots)
              if (v is num) v.toInt(),
          ]
        : const <int>[];
    return StarRewardGrant(
      status: (map['status'] ?? '').toString(),
      kind: kind,
      amount: _count(map['amount']),
      redStars: _count(map['redStars']),
      blueStars: _count(map['blueStars']),
      yellowStars: _count(map['yellowStars']),
      redKnown: map['redKnown'] == true,
      blueKnown: map['blueKnown'] == true,
      yellowKnown: map['yellowKnown'] == true,
      slots: parsedSlots,
      hiddenStarCount: _count(map['hiddenStarCount']) > 0
          ? _count(map['hiddenStarCount'])
          : parsedSlots.length,
      activeRoomId: map['activeRoomId'] is String
          ? map['activeRoomId'] as String
          : null,
    );
  }

  int _count(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}
