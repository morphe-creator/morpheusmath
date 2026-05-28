import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

class MiddleQuestionRepository {
  MiddleQuestionRepository({AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _cache = <String, List<MathProblem>>{};

  String _assetPathForLevel(String levelId) {
    if (levelId.startsWith('H-')) {
      return 'assets/questions/high/$levelId.json';
    }
    return 'assets/questions/middle/$levelId.json';
  }

  Future<List<MathProblem>> loadProblems(String levelId) async {
    if (_cache.containsKey(levelId)) {
      return _cache[levelId]!;
    }
    try {
      final assetPath = _assetPathForLevel(levelId);
      final raw = await _bundle.loadString(assetPath);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final prefix = json['answerPrefix'] as String? ?? '';
      final symbols = (json['symbols'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [];
      final items = json['problems'] as List<dynamic>;
      final problems = items
          .map(
            (item) => _parseProblem(
              item as Map<String, dynamic>,
              answerPrefix: prefix,
              symbols: symbols,
            ),
          )
          .toList();
      _cache[levelId] = problems;
      return problems;
    } catch (_) {
      _cache[levelId] = const [];
      return const [];
    }
  }

  List<MathProblem> sampleFromPool(List<MathProblem> pool, int count) {
    if (pool.isEmpty) return const [];
    if (pool.length >= count) {
      final shuffled = List<MathProblem>.from(pool)..shuffle();
      return shuffled.take(count).toList();
    }
    final result = <MathProblem>[];
    final shuffled = List<MathProblem>.from(pool)..shuffle();
    while (result.length < count) {
      result.add(shuffled[result.length % shuffled.length]);
    }
    return result;
  }

  MathProblem _parseProblem(
    Map<String, dynamic> item, {
    required String answerPrefix,
    required List<String> symbols,
  }) {
    return MathProblem(
      question: item['question'] as String,
      answer: item['answer'] as String,
      explanation: item['explanation'] as String? ?? '',
      hint: item['hint'] as String?,
      symbols: symbols,
      answerPrefix: answerPrefix.isEmpty ? null : answerPrefix,
    );
  }
}
