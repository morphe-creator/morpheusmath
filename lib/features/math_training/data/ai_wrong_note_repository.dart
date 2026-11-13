import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final aiWrongNoteRefreshProvider =
    NotifierProvider<AiWrongNoteRefreshNotifier, int>(
  AiWrongNoteRefreshNotifier.new,
);

class AiWrongNoteRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

final aiWrongNoteRepositoryProvider = Provider<AiWrongNoteRepository>(
  (ref) => AiWrongNoteRepository(ref.watch(sharedPreferencesProvider)),
);

class AiWrongNoteRepository {
  AiWrongNoteRepository(this._prefs);

  final SharedPreferences _prefs;

  List<AiPhotoWrongNote> loadAll() {
    final raw = _prefs.getString(StorageKeys.aiWrongNotePool);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      final items = list
          .whereType<Map>()
          .map((e) => AiPhotoWrongNote.fromJson(Map<String, dynamic>.from(e)))
          .whereType<AiPhotoWrongNote>()
          .toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<AiPhotoWrongNote> items) async {
    await _prefs.setString(
      StorageKeys.aiWrongNotePool,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  AiPhotoWrongNote? findById(String id) {
    for (final n in loadAll()) {
      if (n.id == id) return n;
    }
    return null;
  }

  Future<void> upsert(AiPhotoWrongNote note) async {
    final items = loadAll();
    final i = items.indexWhere((e) => e.id == note.id);
    if (i < 0) {
      items.add(note);
    } else {
      items[i] = note;
    }
    await _save(items);
  }

  Future<void> deleteById(String id) async {
    final items = loadAll();
    final hit = items.where((e) => e.id == id);
    for (final n in hit) {
      await _deleteImageFile(n.imagePath);
    }
    items.removeWhere((e) => e.id == id);
    await _save(items);
  }

  Future<void> deleteMany(Iterable<String> ids) async {
    final set = ids.toSet();
    final items = loadAll();
    for (final n in items.where((e) => set.contains(e.id))) {
      await _deleteImageFile(n.imagePath);
    }
    items.removeWhere((e) => set.contains(e.id));
    await _save(items);
  }

  List<AiPhotoWrongNote> filtered({
    required WrongNoteListFilter filter,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    return loadAll()
        .where(
          (r) => filter.matches(
            difficulty: r.difficulty,
            cause: r.cause,
            createdAt: r.createdAt,
            now: n,
          ),
        )
        .toList();
  }

  Future<String> saveImageBytes({
    required String noteId,
    required List<int> bytes,
    String ext = 'jpg',
  }) async {
    final dir = await _dir();
    final file = File('${dir.path}${Platform.pathSeparator}$noteId.$ext');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(
      '${docs.path}${Platform.pathSeparator}ai_wrong_notes',
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _deleteImageFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
