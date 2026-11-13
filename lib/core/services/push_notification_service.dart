import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';

/// FCM 권한과 기기 토큰을 로그인 계정에 연결한다.
///
/// 실제 알림 발송은 Cloud Functions가 assignments 변경을 감지해 처리한다.
class PushNotificationService {
  PushNotificationService._();

  static StreamSubscription<String>? _tokenSubscription;
  static String? _boundUid;

  static Future<void> initializeForCurrentUser() async {
    if (!FirebaseBootstrap.isReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (_boundUid == user.uid) return;

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      await _saveToken(user.uid, await messaging.getToken());
      await _tokenSubscription?.cancel();
      _tokenSubscription = messaging.onTokenRefresh.listen(
        (token) => _saveToken(user.uid, token),
      );
      _boundUid = user.uid;
    } catch (e, st) {
      // 푸시 설정 실패가 학습 기능을 막지 않도록 한다.
      debugPrint('PushNotificationService.initialize: $e\n$st');
    }
  }

  static Future<void> _saveToken(String uid, String? token) async {
    if (token == null || token.isEmpty) return;
    final id = token.hashCode.toRadixString(16);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('fcmTokens')
        .doc(id)
        .set({
          'token': token,
          'platform': defaultTargetPlatform.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }
}
