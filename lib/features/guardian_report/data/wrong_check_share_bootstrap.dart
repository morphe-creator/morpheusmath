import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_share_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱 시작·복귀 때 학생 기기의 오답을 서버 공유 사본으로 올리고,
/// 보호자의 오답 열람 요청이 있으면 학생에게 허용 여부를 묻는다.
///
/// 실패해도 앱의 다른 동작을 막지 않는다. 보안 규칙이 배포되기 전에는
/// 권한 오류가 조용히 무시된다.
class WrongCheckShareBootstrap {
  static bool _busy = false;
  static bool _promptOpen = false;
  static DateTime? _lastRun;

  static Future<void> run(SharedPreferences prefs) async {
    if (_busy || !FirebaseBootstrap.isReady) return;
    final last = _lastRun;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 2)) {
      return;
    }
    String? uid;
    try {
      uid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      uid = null;
    }
    if (uid == null || uid.isEmpty) return;
    _busy = true;
    _lastRun = DateTime.now();
    try {
      final db = FirebaseFirestore.instance;
      await WrongCheckShareUploader(db: db, prefs: prefs, uid: uid)
          .uploadIfChanged();
      final grants = WrongCheckViewerGrants(db: db, uid: uid);
      final laterUntil = prefs.getInt(_laterKey(uid)) ?? 0;
      if (DateTime.now().millisecondsSinceEpoch < laterUntil) return;
      final pending = await grants.pendingRequests();
      if (pending.isNotEmpty) {
        unawaited(_askStudent(grants, pending, prefs, uid));
      }
    } catch (e) {
      debugPrint('WrongCheckShareBootstrap: $e');
    } finally {
      _busy = false;
    }
  }

  static String _laterKey(String uid) => 'wrong_check_viewer_prompt_later_v1.$uid';

  static Future<void> _askStudent(
    WrongCheckViewerGrants grants,
    List<WrongCheckViewerRequest> pending,
    SharedPreferences prefs,
    String uid,
  ) async {
    if (_promptOpen) return;
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    _promptOpen = true;
    try {
      for (final r in pending) {
        if (!context.mounted) break;
        final name = r.viewerName.trim().isEmpty ? '보호자' : r.viewerName.trim();
        final allow = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            key: const ValueKey('wrong-check-guardian-request-dialog'),
            title: const Text('보호자 오답 열람 요청'),
            content: Text(
              '$name 계정이 내가 틀린 문제를 볼 수 있게 허용해 달라고 요청했어요.\n'
              '허용하면 이 보호자만 내 오답 목록을 볼 수 있고, 나중에 다시 막을 수 있어요.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('나중에'),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(null),
                child: const Text('거절'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('허용'),
              ),
            ],
          ),
        );
        if (allow == 'later' || allow == null) {
          await prefs.setInt(
            _laterKey(uid),
            DateTime.now().add(const Duration(hours: 12)).millisecondsSinceEpoch,
          );
          break;
        }
        if (allow == 'allow') {
          await grants.approve(r);
        } else if (allow == 'decline') {
          await grants.decline(r);
        }
        // '나중에'나 바깥을 눌러 닫으면 요청을 남겨 다음 실행 때 다시 묻는다.
      }
    } finally {
      _promptOpen = false;
    }
  }
}
