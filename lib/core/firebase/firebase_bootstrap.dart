import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/firebase_options.dart';

/// Firebase 초기화 상태 (앱 전역).
abstract final class FirebaseBootstrap {
  static bool _ready = false;
  static String? _lastError;

  static bool get isReady => _ready;
  static String? get lastError => _lastError;

  /// 설정이 없으면 false 반환 (앱은 로컬 모드로 계속 동작).
  static Future<bool> ensureInitialized() async {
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
