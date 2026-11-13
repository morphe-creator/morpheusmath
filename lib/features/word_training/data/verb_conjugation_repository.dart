import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';

final verbConjugationRepository = VerbConjugationRepository();

class VerbConjugationRepository {
  List<VerbConjugationTheme>? _cache;

  void clearCache() => _cache = null;

  Future<List<VerbConjugationTheme>> loadThemes() async {
    if (_cache != null) return _cache!;
    try {
      final raw =
          await rootBundle.loadString('assets/words/verb_conjugation.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final themes = (json['themes'] as List? ?? [])
          .map((e) => VerbConjugationTheme.fromJson(
                (e as Map).cast<String, dynamic>(),
              ))
          .where((t) => t.id.isNotEmpty && t.entries.isNotEmpty)
          .toList();
      _cache = themes;
      return themes;
    } catch (_) {
      _cache = [];
      return [];
    }
  }

  Future<VerbConjugationTheme?> themeById(String id) async {
    final themes = await loadThemes();
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }
}
