import 'dart:math';

import 'package:morpheusmath/features/english/domain/ai_bank_question_resolver.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/insertion_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/reorder_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/passage_correction_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/word_arrangement_quiz_utils.dart';

/// 실전 종합 시험 — 다지문·균등 배분·지문당 유형 제한·문맥 연쇄(순서→문법).
class PracticalExamBuilder {
  PracticalExamBuilder._();

  static const maxPerPassage = 3;
  static const minQuestions = 10;
  static const maxQuestions = 30;

  static const _typeLabels = <String, String>{
    'title': '주제 찾기',
    'title_ko': '주제 찾기 (한글)',
    'title_en': '주제 찾기 (영어)',
    'grammar': '문법 오류 찾기',
    'content_ko': '내용 일치 (한글)',
    'content_en': '내용 일치 (영어)',
    'vocab_transform': '어휘 변형 찾기',
    'reorder': '문장순서배열',
    'insertion': '문장삽입형',
    'word_arrangement': '작문배열',
  };

  /// content_ko / content_en 은 동일 유형군.
  static String typeFamily(String type) {
    if (type == 'content_ko' || type == 'content_en') return 'content_inference';
    return type;
  }

  static List<int> distributeEven(int total, int passageCount, {int maxEach = maxPerPassage}) {
    if (passageCount <= 0) return [];
    final quotas = List<int>.filled(passageCount, 0);
    var remaining = total;
    while (remaining > 0) {
      var progressed = false;
      for (var i = 0; i < passageCount && remaining > 0; i++) {
        if (quotas[i] < maxEach) {
          quotas[i]++;
          remaining--;
          progressed = true;
        }
      }
      if (!progressed) break;
    }
    return quotas;
  }

  static List<Map<String, dynamic>> build({
    required List<EnglishPassage> passages,
    required int totalQuestions,
    Random? random,
  }) {
    if (passages.isEmpty) return [];
    final rnd = random ?? Random();
    final maxPossible = passages.length * maxPerPassage;
    final clamped = totalQuestions
        .clamp(1, maxQuestions)
        .clamp(1, maxPossible > 0 ? maxPossible : 1);
    final quotas = distributeEven(clamped, passages.length);

    final all = <Map<String, dynamic>>[];
    for (var pi = 0; pi < passages.length; pi++) {
      final quota = quotas[pi];
      if (quota <= 0) continue;
      all.addAll(_buildForPassage(passages[pi], quota, rnd, passageOrder: pi));
    }

    return all;
  }

  static List<Map<String, dynamic>> _buildForPassage(
    EnglishPassage passage,
    int quota,
    Random rnd, {
    required int passageOrder,
  }) {
    final ctx = _PassageExamContext(passage.sentences);
    final available = _availableTypes(passage);
    final pickedTypes = _pickTypes(available, quota, rnd);

    final questions = <Map<String, dynamic>>[];
    for (var ti = 0; ti < pickedTypes.length; ti++) {
      final type = pickedTypes[ti];
      final built = _buildQuestion(
        passage: passage,
        type: type,
        ctx: ctx,
        rnd: rnd,
        typeIndex: ti,
        passageOrder: passageOrder,
      );
      if (built != null) {
        questions.add(built);
      }
    }
    return questions;
  }

  static List<String> _availableTypes(EnglishPassage passage) {
    final sentences = passage.sentences;
    final banks = passage.aiProblemBanks ?? {};
    final types = <String>[];

    for (final titleKey in ['title_ko', 'title_en', 'title']) {
      if (AiProblemBankUtils.hasBankData(titleKey, banks[titleKey])) {
        types.add(titleKey);
      }
    }
    if (AiProblemBankUtils.hasBankData('content_ko', banks['content_ko'])) {
      types.add('content_ko');
    }
    if (AiProblemBankUtils.hasBankData('content_en', banks['content_en'])) {
      types.add('content_en');
    }
    if (GrammarQuizUtils.hasBankData(banks['grammar'], sentences)) types.add('grammar');
    if (VocabTransformQuizUtils.hasBankData(banks['vocab_transform'], sentences)) {
      types.add('vocab_transform');
    }
    if (sentences.length >= 4) types.add('reorder');
    if (sentences.length >= 5) types.add('insertion');
    if (sentences.any(WordArrangementQuizUtils.isEligibleSentence)) {
      types.add('word_arrangement');
    }
    return types;
  }

  static List<String> _pickTypes(List<String> available, int quota, Random rnd) {
    if (available.isEmpty || quota <= 0) return [];

    const chainPriority = [
      'reorder',
      'grammar',
      'insertion',
      'vocab_transform',
      'title_ko',
      'title_en',
      'title',
      'content_ko',
      'content_en',
      'word_arrangement',
    ];

    final sorted = <String>[
      for (final t in chainPriority)
        if (available.contains(t)) t,
      for (final t in available)
        if (!chainPriority.contains(t)) t,
    ];

    final picked = <String>[];
    final usedFamilies = <String>{};

    for (final t in sorted) {
      if (picked.length >= quota) break;
      final family = typeFamily(t);
      if (usedFamilies.contains(family)) continue;

      if (family == 'content_inference') {
        final ko = available.contains('content_ko');
        final en = available.contains('content_en');
        if (ko && en) {
          final chosen = rnd.nextBool() ? 'content_ko' : 'content_en';
          picked.add(chosen);
          usedFamilies.add(family);
        } else if (ko) {
          picked.add('content_ko');
          usedFamilies.add(family);
        } else if (en) {
          picked.add('content_en');
          usedFamilies.add(family);
        }
        continue;
      }

      picked.add(t);
      usedFamilies.add(family);
    }

    return picked;
  }

  static Map<String, dynamic>? _buildQuestion({
    required EnglishPassage passage,
    required String type,
    required _PassageExamContext ctx,
    required Random rnd,
    required int typeIndex,
    required int passageOrder,
  }) {
    final sentences = ctx.activeSentences;
    final banks = passage.aiProblemBanks ?? {};
    Map<String, dynamic>? raw;

    switch (type) {
      case 'title':
      case 'title_ko':
      case 'title_en':
        raw = AiBankQuestionResolver.pickRandom(type, banks[type], rnd);
        break;
      case 'content_ko':
      case 'content_en':
        raw = AiBankQuestionResolver.pickRandom(type, banks[type], rnd);
        break;
      case 'grammar':
        raw = _pickGrammar(ctx, banks['grammar'], rnd);
        break;
      case 'vocab_transform':
        raw = _pickVocab(ctx, banks['vocab_transform'], rnd);
        break;
      case 'reorder':
        raw = _pickReorder(ctx, rnd);
        break;
      case 'insertion':
        raw = _pickInsertion(ctx, rnd);
        break;
      case 'word_arrangement':
        raw = WordArrangementQuizUtils.pickForSentences(sentences, random: rnd);
        break;
    }

    if (raw == null) return null;

    final compositeType = (raw['_compositeType'] ?? type).toString();
    final label = (raw['_typeLabel'] ?? _typeLabels[type] ?? type).toString();
    final examId = '${passage.id}_${passageOrder}_${typeIndex}_$compositeType';

    return {
      ...raw,
      '_compositeType': compositeType,
      '_typeLabel': label,
      '_passageId': passage.id,
      '_passageTitle': passage.title,
      '_passageSnapshot': _snapshot(passage, ctx),
      '_examQuestionId': examId,
    };
  }

  static Map<String, dynamic> _snapshot(EnglishPassage passage, _PassageExamContext ctx) {
    return {
      'id': passage.id,
      'title': passage.title,
      'text': ctx.activeText,
      'level': passage.level,
      if (passage.koreanTranslations != null)
        'koreanTranslations': passage.koreanTranslations,
    };
  }

  static Map<String, dynamic>? _pickGrammar(
    _PassageExamContext ctx,
    dynamic bank,
    Random rnd,
  ) {
    final pool = GrammarQuizUtils.poolFromBank(bank);
    if (rnd.nextInt(4) == 0) {
      final descriptive = PassageCorrectionQuizUtils.buildFromGrammarPool(
        ctx.activeSentences,
        pool,
        random: rnd,
      );
      if (descriptive != null) {
        return Map<String, dynamic>.from(descriptive);
      }
    }

    final built = GrammarQuizUtils.buildQuestions(
      ctx.activeSentences,
      {'pool': pool},
      maxCount: GrammarQuizUtils.quizCountForPassage(ctx.activeSentences),
      random: rnd,
    );
    if (built.isEmpty) return null;
    final q = Map<String, dynamic>.from(built.first);
    q['_compositeType'] = 'grammar';
    q['_typeLabel'] = _typeLabels['grammar']!;
    return q;
  }

  static Map<String, dynamic>? _pickVocab(
    _PassageExamContext ctx,
    dynamic bank,
    Random rnd,
  ) {
    if (rnd.nextInt(4) == 0) {
      final descriptive = PassageCorrectionQuizUtils.buildFromVocabBank(
        ctx.activeSentences,
        bank,
        random: rnd,
      );
      if (descriptive != null) {
        return Map<String, dynamic>.from(descriptive);
      }
    }

    final built = VocabTransformQuizUtils.buildQuestions(
      ctx.activeSentences,
      bank,
      maxCount: VocabTransformQuizUtils.quizCountForPassage(ctx.activeSentences),
      random: rnd,
    );
    if (built.isEmpty) return null;
    final q = Map<String, dynamic>.from(built.first);
    q['_compositeType'] = 'vocab_transform';
    q['_typeLabel'] = _typeLabels['vocab_transform']!;
    return q;
  }

  static Map<String, dynamic>? _pickReorder(_PassageExamContext ctx, Random rnd) {
    final sentences = ctx.activeSentences;
    if (sentences.length < 4) return null;

    final maxStart = sentences.length - ReorderQuizUtils.blockSize;
    final start = rnd.nextInt(maxStart + 1);
    final slice = sentences.sublist(start, start + ReorderQuizUtils.blockSize);
    final mc = ReorderQuizUtils.buildMcQuestionAt(sentences, start, random: rnd);
    ctx.applyReorder(start, slice);

    return {
      '_compositeType': 'reorder',
      '_typeLabel': _typeLabels['reorder']!,
      ...mc,
      '_reorderStart': start,
    };
  }

  static Map<String, dynamic>? _pickInsertion(_PassageExamContext ctx, Random rnd) {
    final sentences = ctx.activeSentences;
    if (sentences.length < 5) return null;

    final maxStart = sentences.length - 5;
    final start = rnd.nextInt(maxStart + 1);
    final block = sentences.sublist(start, start + 5);
    final removeIndex = 1 + rnd.nextInt(4);
    final item = InsertionQuizUtils.buildFromBlock(block, removeIndex: removeIndex);

    return {
      '_compositeType': 'insertion',
      '_typeLabel': _typeLabels['insertion']!,
      'insertSentence': item.insertSentence,
      'displayPassage': item.displayPassage,
      'question': item.question,
      'options': item.options,
      'correctIndex': item.correctIndex,
      'explanation': item.explanation,
    };
  }
}

class _PassageExamContext {
  _PassageExamContext(List<String> original) : activeSentences = List<String>.from(original);

  List<String> activeSentences;

  String get activeText => activeSentences.join(' ');

  void applyReorder(int start, List<String> correctSlice) {
    for (var i = 0; i < correctSlice.length; i++) {
      activeSentences[start + i] = correctSlice[i];
    }
  }
}