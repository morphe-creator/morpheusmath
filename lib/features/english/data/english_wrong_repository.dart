import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 영어문제 제작소(지문 순서배열 등) 오답 기록
/// 3단계: 결과 보고 후 틀린 문제 → 오답노트 연결
final englishWrongRefreshProvider =
    NotifierProvider<EnglishWrongRefreshNotifier, int>(
  EnglishWrongRefreshNotifier.new,
);

class EnglishWrongRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

final englishWrongRepositoryProvider = Provider<EnglishWrongRepository>(
  (ref) => EnglishWrongRepository(ref.watch(sharedPreferencesProvider)),
);

/// 한 개의 순서배열 오답 항목
class EnglishReorderWrongRecord {
  const EnglishReorderWrongRecord({
    required this.id,
    required this.passageTitle,
    required this.sentences, // 원래 4개 문장 (정답 순서)
    required this.userOrder, // 사용자가 선택한 순서 (문장 문자열 리스트)
    this.timestamp,
  });

  final String id;
  final String passageTitle;
  final List<String> sentences; // correct order
  final List<String> userOrder;
  final DateTime? timestamp;

  String get key => '$passageTitle::${sentences.join("|").hashCode}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'passageTitle': passageTitle,
        'sentences': sentences,
        'userOrder': userOrder,
        'timestamp': timestamp?.toIso8601String(),
      };

  static EnglishReorderWrongRecord? fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final title = json['passageTitle'] as String?;
    final sents = (json['sentences'] as List?)?.cast<String>();
    final user = (json['userOrder'] as List?)?.cast<String>();
    if (id == null || title == null || sents == null || user == null) return null;
    final tsStr = json['timestamp'] as String?;
    return EnglishReorderWrongRecord(
      id: id,
      passageTitle: title,
      sentences: sents,
      userOrder: user,
      timestamp: tsStr != null ? DateTime.tryParse(tsStr) : null,
    );
  }

  /// 사용자 순서가 정답과 다른지
  bool get isWrong => !_listEquals(userOrder, sentences);

  static bool _listEquals(List a, List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class EnglishWrongRepository {
  EnglishWrongRepository(this._prefs);

  final SharedPreferences _prefs;

  List<EnglishReorderWrongRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.englishWrongPool);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .map((e) => EnglishReorderWrongRecord.fromJson(e as Map<String, dynamic>))
          .whereType<EnglishReorderWrongRecord>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(List<EnglishReorderWrongRecord> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.englishWrongPool, encoded);
  }

  /// 결과에서 틀린 항목들을 오답노트에 추가 (중복 방지: key 기준)
  Future<void> addWrongs(List<EnglishReorderWrongRecord> wrongs) async {
    if (wrongs.isEmpty) return;
    final current = loadAll();
    final existingKeys = current.map((r) => r.key).toSet();
    for (final w in wrongs) {
      if (!existingKeys.contains(w.key)) {
        current.add(w);
      }
    }
    // 최근 100개 제한
    if (current.length > 100) {
      current.removeRange(0, current.length - 100);
    }
    await _saveAll(current);
  }

  Future<void> remove(String id) async {
    final current = loadAll();
    current.removeWhere((r) => r.id == id);
    await _saveAll(current);
  }

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.englishWrongPool);
  }
}
