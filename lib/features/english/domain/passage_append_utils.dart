import 'dart:math';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/passage_text_normalize.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';

/// 교과서처럼 페이지가 나뉜 지문을 뒤에 이어 붙일 때 쓰는 한도·별 비용.
class PassageAppendResult {
  const PassageAppendResult({
    required this.combinedText,
    required this.sentences,
    required this.previousCount,
    required this.addedCount,
    required this.truncatedCount,
    required this.starCost,
  });

  final String combinedText;
  final List<String> sentences;
  final int previousCount;
  final int addedCount;
  final int truncatedCount;
  final int starCost;

  int get totalCount => sentences.length;
  bool get atCapacity => totalCount >= PassageAppendUtils.maxSentences;
}

class PassageAppendUtils {
  PassageAppendUtils._();

  static const maxSentences = StarEconomy.passageMaxSentences;
  static const recommendedSentences = StarEconomy.passageRecommendedSentences;
  static const sentencesPerStar = StarEconomy.passageAppendSentencesPerStar;

  static int starCostForAdded(int addedSentences) =>
      StarEconomy.passageAppendStarCost(addedSentences);

  static int remainingSlots(int currentCount) =>
      max(0, maxSentences - currentCount);

  static String textFromSentences(
    List<String> sentences, {
    bool keepMarkers = false,
  }) {
    final parts =
        sentences.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    return keepMarkers ? parts.join(' // ') : parts.join(' ');
  }

  /// 문제 생산에 쓰는 앞 [recommendedSentences]문장.
  static List<String> productionSentences(List<String> all) {
    if (all.length <= recommendedSentences) return List<String>.from(all);
    return all.sublist(0, recommendedSentences);
  }

  static String productionText(List<String> all) =>
      textFromSentences(productionSentences(all));

  static bool exceedsRecommended(int count) => count > recommendedSentences;

  /// 페이지가 문장 중간에서 끊긴 경우를 위해 하이픈은 붙이고, 그 외는 공백으로 잇는다.
  static String joinPassageTexts(String existing, String incoming) {
    final a = PassageTextNormalize.normalize(existing).trim();
    final b = PassageTextNormalize.normalize(incoming).trim();
    if (a.isEmpty) return b;
    if (b.isEmpty) return a;
    if (a.endsWith('-')) {
      return PassageTextNormalize.normalize('${a.substring(0, a.length - 1)}$b');
    }
    return PassageTextNormalize.normalize('$a $b');
  }

  /// [incomingText]를 뒤에 붙인 뒤 최대 [maxSentences]로 자른다.
  /// 기존 지문이 비어 있으면 첫 입력이라 별은 쓰지 않는다.
  static PassageAppendResult append({
    required String existingText,
    required String incomingText,
  }) {
    final existingNorm = PassageTextNormalize.normalize(existingText).trim();
    final incomingNorm = PassageTextNormalize.normalize(incomingText).trim();
    final existingMarked = EnglishPassage.hasSentenceMarkers(existingNorm);
    final incomingMarked = EnglishPassage.hasSentenceMarkers(incomingNorm);
    final keepMarkers = existingMarked || incomingMarked;
    final previous = EnglishPassage.splitSentences(existingNorm);

    if (incomingNorm.isEmpty) {
      final capped = _capSentences(previous);
      return PassageAppendResult(
        combinedText: textFromSentences(
          capped.sentences,
          keepMarkers: keepMarkers,
        ),
        sentences: capped.sentences,
        previousCount: previous.length,
        addedCount: 0,
        truncatedCount: capped.truncated,
        starCost: 0,
      );
    }

    if (previous.length >= maxSentences) {
      final capped = previous.take(maxSentences).toList();
      return PassageAppendResult(
        combinedText: textFromSentences(capped, keepMarkers: keepMarkers),
        sentences: capped,
        previousCount: previous.length,
        addedCount: 0,
        truncatedCount: EnglishPassage.splitSentences(incomingNorm).length,
        starCost: 0,
      );
    }

    final List<String> merged;
    if (keepMarkers) {
      // AI `//` 경계를 유지. OCR 쪽은 기존 마침표 분리 결과를 한 문장으로 고정한다.
      merged = [
        ...previous,
        ...EnglishPassage.splitSentences(incomingNorm),
      ];
    } else {
      merged = EnglishPassage.splitSentences(
        joinPassageTexts(existingNorm, incomingNorm),
      );
    }
    final capped = _capSentences(merged);
    final previousKept = min(previous.length, maxSentences);
    final added = max(0, capped.sentences.length - previousKept);
    final charge = previousKept > 0 ? starCostForAdded(added) : 0;

    return PassageAppendResult(
      combinedText: textFromSentences(
        capped.sentences,
        keepMarkers: keepMarkers,
      ),
      sentences: capped.sentences,
      previousCount: previous.length,
      addedCount: added,
      truncatedCount: capped.truncated,
      starCost: charge,
    );
  }

  /// OCR 첫 입력·덮어쓰기: 이어붙이지 않고 30문장만 남긴다. 별 없음.
  static PassageAppendResult replace(String incomingText) => append(
        existingText: '',
        incomingText: incomingText,
      );

  /// 이어붙인 뒤 내용이 달라지기 시작한 문장 인덱스.
  /// 페이지 경계에서 마지막 문장이 합쳐지면 그 인덱스부터 분석을 버린다.
  /// 이어붙인 뒤 바뀐 문장부터 분석·요약을 지운다. 앞쪽 문장 분석은 유지.
  static Map<String, dynamic> trimBanksAfterAppend({
    required Map<String, dynamic> banks,
    required int? changedFrom,
  }) {
    if (changedFrom == null) return banks;
    final next = Map<String, dynamic>.from(banks);
    final analysis = next['analysis'];
    if (analysis is! Map) return next;

    final analysisCopy = Map<String, dynamic>.from(analysis);
    analysisCopy.remove('passageSummary');
    final sentenceMap = analysisCopy['sentenceAnalyses'];
    if (sentenceMap is Map) {
      final kept = <String, dynamic>{};
      for (final e in sentenceMap.entries) {
        final idx = int.tryParse(e.key.toString());
        if (idx != null && idx < changedFrom) {
          kept[e.key.toString()] = e.value;
        }
      }
      analysisCopy['sentenceAnalyses'] = kept;
    }
    next['analysis'] = analysisCopy;
    return next;
  }

  static int? firstChangedIndex(List<String> before, List<String> after) {
    final n = min(before.length, after.length);
    for (var i = 0; i < n; i++) {
      if (before[i].trim() != after[i].trim()) return i;
    }
    if (after.length != before.length) return n;
    return null;
  }

  static ({List<String> sentences, int truncated}) _capSentences(
    List<String> sentences,
  ) {
    if (sentences.length <= maxSentences) {
      return (sentences: sentences, truncated: 0);
    }
    return (
      sentences: sentences.sublist(0, maxSentences),
      truncated: sentences.length - maxSentences,
    );
  }
}
