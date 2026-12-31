import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local, account-specific review queue. Per-question keys isolate updates.
class StudyWrongNoteStore {
  StudyWrongNoteStore(this.prefs, String account)
    : _prefix = 'study_wrong_v1.${_encode(account)}.';
  final SharedPreferences prefs;
  final String _prefix;
  static final changed = ValueNotifier<int>(0);
  static String _encode(String value) => base64Url.encode(utf8.encode(value));

  static Future<StudyWrongNoteStore> open() async {
    String? uid;
    try {
      if (FamilyAccessPolicy.onlineAllowed) uid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      // Firebase is optional in local guest mode and widget tests.
    }
    return StudyWrongNoteStore(
      await SharedPreferences.getInstance(),
      uid ?? 'local-guest',
    );
  }

  String _scope(String subject) => '$_prefix${_encode(subject)}.';
  String _key(String subject, String id) => '${_scope(subject)}${_encode(id)}';

  List<Map<String, dynamic>> pending(String subject) {
    final prefix = _scope(subject);
    final entries = <Map<String, dynamic>>[];
    for (final k in prefs.getKeys()) {
      if (!k.startsWith(prefix)) continue;
      try {
        final e = jsonDecode(prefs.getString(k)!) as Map<String, dynamic>;
        if ((e['streak'] as int) < 3) entries.add(e);
      } catch (_) {
        // One malformed entry does not prevent access to the rest.
      }
    }
    entries.sort((a, b) => (b['at'] as int).compareTo(a['at'] as int));
    return entries;
  }

  Future<void> wrong(String subject, Map<String, dynamic> question) async {
    final key = _key(subject, question['id'] as String);
    final previous = prefs.getString(key);
    String? material;
    if (question['material'] == null && previous != null) {
      try {
        final old = jsonDecode(previous) as Map;
        if (old['prompt'] == question['prompt'])
          material = old['material'] as String?;
      } catch (_) {}
    }
    final saved = await prefs.setString(
      key,
      jsonEncode({
        ...question,
        if (material != null) 'material': material,
        'streak': 0,
        'at': DateTime.now().millisecondsSinceEpoch,
      }),
    );
    if (!saved) throw StateError('Could not save wrong answer');
    changed.value++;
  }

  Future<int> review(String subject, String id, {required bool correct}) async {
    final key = _key(subject, id);
    final raw = prefs.getString(key);
    if (raw == null) return 3;
    final q = jsonDecode(raw) as Map<String, dynamic>;
    final previous = q['streak'] as int;
    if (previous >= 3) return previous;
    final next = correct ? previous + 1 : 0;
    final saved = next >= 3
        ? await prefs.remove(key)
        : await prefs.setString(key, jsonEncode({...q, 'streak': next}));
    if (!saved) throw StateError('Could not save review answer');
    changed.value++;
    return next;
  }
}

/// Captures only the question's source panel, not other app UI.
Future<String?> studyWrongMaterial(GlobalKey key) async {
  try {
    final target = key.currentContext?.findRenderObject();
    if (target is! RenderRepaintBoundary ||
        !target.hasSize ||
        target.size.isEmpty)
      return null;
    final size = target.size;
    final scale = math.min(
      2.0,
      math.min(1200 / size.width, 2400 / size.height),
    );
    final image = await target.toImage(pixelRatio: scale);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null || data.lengthInBytes > 600000) return null;
      return base64Encode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  } catch (_) {
    return null;
  }
}
