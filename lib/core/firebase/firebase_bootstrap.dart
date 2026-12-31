import 'package:firebase_core/firebase_core.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/firebase_options.dart';

/// Firebase 초기화 상태 (앱 전역).
abstract final class FirebaseBootstrap {
  static bool _ready = false;
  static String? _lastError;

  static bool get isReady => FamilyAccessPolicy.coreOnlineAllowed && _ready;

  /// Firebase 앱이 초기화되었는지. 동의 연결·로그아웃처럼 계정 관리에는
  /// 데이터 업로드 정책([isReady])과 별도로 쓴다.
  static bool get isInitialized => _ready;
  static String? get lastError => _lastError;

  /// 설정이 없으면 false 반환 (앱은 로컬 모드로 계속 동작).
  static Future<bool> ensureInitialized() async {
    if (!FamilyAccessPolicy.coreOnlineAllowed) return false;
    return _initInternal();
  }

  /// 보호자가 동의 화면에서 직접 메일 발송·상태 확인을 요청할 때만 Firebase 앱을 준비한다.
  /// [isReady]는 보호자 동의가 확인되어 [FamilyAccessPolicy.coreOnlineAllowed]가 열리기 전까지 false를 유지한다.
  static Future<bool> ensureInitializedForParentalConsent() => _initInternal();

  static Future<bool> _initInternal() async {
    if (_ready) return true;
    if (!DefaultFirebaseOptions.isConfigured) {
      _lastError =
          'Firebase 옵션 미설정 — flutterfire configure 또는 firebase_options.dart 교체 필요';
      debugPrint('FirebaseBootstrap: $_lastError');
      return false;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _ready = true;
      _lastError = null;
      debugPrint('FirebaseBootstrap: ready');
      return true;
    } on FirebaseException catch (e, st) {
      if (e.code == 'duplicate-app') {
        _ready = true;
        _lastError = null;
        return true;
      }
      _lastError = e.toString();
      debugPrint('FirebaseBootstrap init failed: $e\n$st');
      return false;
    } catch (e, st) {
      if (Firebase.apps.isNotEmpty) {
        _ready = true;
        _lastError = null;
        return true;
      }
      _lastError = e.toString();
      debugPrint('FirebaseBootstrap init failed: $e\n$st');
      return false;
    }
  }
}
