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
      final board = (json['blackboardPages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[];
      final defaultOx = json['isOxQuiz'] as bool? ?? false;
      final defaultMcGrid =
          json['multipleChoiceGridLayout'] as bool? ?? false;
      final items = json['problems'] as List<dynamic>;
      var problems = items
          .map(
            (item) => _parseProblem(
              item as Map<String, dynamic>,
              answerPrefix: prefix,
              symbols: symbols,
              blackboardPages: board,
              defaultIsOxQuiz: defaultOx,
              defaultMultipleChoiceGridLayout: defaultMcGrid,
            ),
          )
          .toList();
      // 합·곱(H-PR) 도입: 회장·부회장(복수 직책) 유형은 조합·순열과 혼동 → 제외
      if (levelId.startsWith('H-PR-')) {
        problems = problems
            .where(
              (p) =>
                  !p.question.contains('회장') && !p.question.contains('부회장'),
            )
            .toList();
      }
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
    List<String> blackboardPages = const [],
    bool defaultIsOxQuiz = false,
    bool defaultMultipleChoiceGridLayout = false,
  }) {
    final isOx = (item['isOxQuiz'] as bool?) ?? defaultIsOxQuiz;
    final itemBoard = (item['blackboardPages'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    final pages = itemBoard.isNotEmpty ? itemBoard : blackboardPages;
    final mcGrid = (item['multipleChoiceGridLayout'] as bool?) ??
        defaultMultipleChoiceGridLayout;
    return MathProblem(
      question: _sanitizeQuestionStem(item['question'] as String),
      answer: item['answer'] as String,
      explanation: item['explanation'] as String? ?? '',
      hint: item['hint'] as String?,
      symbols: symbols,
      answerPrefix: answerPrefix.isEmpty ? null : answerPrefix,
      isOxQuiz: isOx,
      blackboardPages: pages,
      multipleChoiceGridLayout: mcGrid,
    );
  }

  /// 빈칸은 '?' 만 사용. 문항 끝의 '? =' / '?=' 제거.
  static String _sanitizeQuestionStem(String raw) {
    var s = raw.trimRight();
    s = s.replaceAll(RegExp(r'\?\s*=\s*$'), '?');
    // 문장 중간·끝에 붙은 단독 ' =' 꼬리 정리 (…수는? =)
    s = s.replaceAll(RegExp(r'\?\s+=\s*$'), '?');
    return s;
  }
}
