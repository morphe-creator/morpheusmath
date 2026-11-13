import 'package:morpheusmath/features/english/domain/direct_reading_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';

/// 직독직해·문장분석 데이터 출처
enum AnalysisChunkSource {
  /// DB에 AI가 생성한 유효 직독직해
  ai,
  /// DB 없음/불량 — 로컬 규칙으로 분할 보정
  localFallback,
  /// 문장 분석 자체 없음
  missing,
}

class SentenceAnalysisStatus {
  const SentenceAnalysisStatus({
    required this.index,
    required this.hasSentenceAnalysis,
    required this.hasVocab,
    required this.hasGrammar,
    required this.directReadingSource,
    required this.needsAiSupplement,
    required this.usableForMemorization,
  });

  final int index;
  final bool hasSentenceAnalysis;
  final bool hasVocab;
  final bool hasGrammar;
  final AnalysisChunkSource directReadingSource;
  final bool needsAiSupplement;
  final bool usableForMemorization;
}

class AnalysisSupplementPlan {
  const AnalysisSupplementPlan({
    required this.sentenceStatuses,
    required this.sentenceIndicesNeedingAi,
    required this.summaryNeedsAi,
    required this.cachedSentenceCount,
    required this.aiDirectReadingCount,
    required this.localFallbackCount,
  });

  final List<SentenceAnalysisStatus> sentenceStatuses;
  final List<int> sentenceIndicesNeedingAi;
  final bool summaryNeedsAi;
  final int cachedSentenceCount;
  final int aiDirectReadingCount;
  final int localFallbackCount;

  bool get hasGaps => sentenceIndicesNeedingAi.isNotEmpty || summaryNeedsAi;
  int get supplementCallEstimate => sentenceIndicesNeedingAi.length + (summaryNeedsAi ? 1 : 0);
}

class AnalysisDataUtils {
  static Map<int, Map<String, dynamic>> loadSentenceAnalyses(EnglishPassage passage) {
    final raw = passage.aiProblemBanks?['analysis'];
    if (raw is! Map) return {};
    final sentenceMap = raw['sentenceAnalyses'];
    if (sentenceMap is! Map) return {};
    final out = <int, Map<String, dynamic>>{};
    for (final entry in sentenceMap.entries) {
      final idx = int.tryParse(entry.key.toString());
      if (idx != null && entry.value is Map) {
        out[idx] = Map<String, dynamic>.from(entry.value as Map);
      }
    }
    return out;
  }

  static bool rawHasAiQualityDirectReading(String sentence, List<dynamic> raw) {
    if (raw.isEmpty) return false;
    var valid = 0;
    for (final item in raw) {
      if (item is! Map) continue;
      final chunk = (item['chunk'] ?? '').toString();
      final trans = (item['translation'] ?? '').toString();
      if (DirectReadingUtils.isPlaceholderChunk(chunk, trans)) continue;
      if (DirectReadingUtils.isWholeSentenceChunk(chunk, sentence)) continue;
      valid++;
    }
    return valid >= 2;
  }

  static bool _hasNonEmptyList(Map<String, dynamic>? analysis, String key) {
    if (analysis == null) return false;
    final list = analysis[key];
    return list is List && list.isNotEmpty;
  }

  static AnalysisChunkSource directReadingSourceFor(
    String sentence,
    Map<String, dynamic>? analysis, {
    String? koreanSentence,
  }) {
    if (analysis == null) return AnalysisChunkSource.missing;
    final raw = analysis['directReading'] as List? ?? [];
    if (rawHasAiQualityDirectReading(sentence, raw)) {
      return AnalysisChunkSource.ai;
    }
    final normalized = DirectReadingUtils.normalizeChunks(
      sentence,
      raw,
      koreanSentence: koreanSentence,
    );
    if (normalized.length >= 2) return AnalysisChunkSource.localFallback;
    return AnalysisChunkSource.missing;
  }

  static bool sentenceNeedsAiSupplement(
    int index,
    String sentence,
    Map<int, Map<String, dynamic>> analyses, {
    String? koreanSentence,
  }) {
    final analysis = analyses[index];
    if (analysis == null || analysis.isEmpty) return true;

    final source = directReadingSourceFor(sentence, analysis, koreanSentence: koreanSentence);
    if (source != AnalysisChunkSource.ai) return true;

    if (!_hasNonEmptyList(analysis, 'vocab') && !_hasNonEmptyList(analysis, 'grammar')) {
      return true;
    }
    return false;
  }

  static bool summaryNeedsAi(Map<String, dynamic>? analysisBank) {
    if (analysisBank == null) return true;
    final summary = analysisBank['passageSummary'];
    if (summary is! Map || summary.isEmpty) return true;
    final overall = (summary['overallSummary'] ?? '').toString().trim();
    return overall.isEmpty;
  }

  static AnalysisSupplementPlan buildSupplementPlan({
    required List<String> sentences,
    required List<String> koreanTranslations,
    required Map<int, Map<String, dynamic>> analyses,
    Map<String, dynamic>? analysisBank,
  }) {
    final statuses = <SentenceAnalysisStatus>[];
    final needsAi = <int>[];

    var aiDr = 0;
    var localDr = 0;
    var cached = 0;

    for (var i = 0; i < sentences.length; i++) {
      final ko = i < koreanTranslations.length ? koreanTranslations[i] : null;
      final analysis = analyses[i];
      final hasAnalysis = analysis != null && analysis.isNotEmpty;
      if (hasAnalysis) cached++;

      final drSource = directReadingSourceFor(
        sentences[i],
        analysis,
        koreanSentence: ko?.trim().isNotEmpty == true ? ko : null,
      );
      if (drSource == AnalysisChunkSource.ai) aiDr++;
      if (drSource == AnalysisChunkSource.localFallback) localDr++;

      final needs = sentenceNeedsAiSupplement(i, sentences[i], analyses, koreanSentence: ko);
      if (needs) needsAi.add(i);

      final usable = DirectReadingUtils.hasUsableChunks(
        sentences[i],
        analysis?['directReading'] as List? ?? [],
        koreanSentence: ko?.trim().isNotEmpty == true ? ko : null,
      );

      statuses.add(SentenceAnalysisStatus(
        index: i,
        hasSentenceAnalysis: hasAnalysis,
        hasVocab: _hasNonEmptyList(analysis, 'vocab'),
        hasGrammar: _hasNonEmptyList(analysis, 'grammar'),
        directReadingSource: drSource,
        needsAiSupplement: needs,
        usableForMemorization: usable,
      ));
    }

    return AnalysisSupplementPlan(
      sentenceStatuses: statuses,
      sentenceIndicesNeedingAi: needsAi,
      summaryNeedsAi: summaryNeedsAi(analysisBank),
      cachedSentenceCount: cached,
      aiDirectReadingCount: aiDr,
      localFallbackCount: localDr,
    );
  }

  /// 모든 문장 분석과 정리요약이 갖춰져 추가로 AI를 부를 필요가 없으면 true.
  ///
  /// 문장마다 분석이 있고, 직독직해가 AI 품질(실제 구/절 2개 이상, 자리 표시·통문장 아님)이며,
  /// 어휘 또는 문법 중 하나 이상이 있어야 한다. 정리요약은 overallSummary가 비어 있지 않아야 한다.
  /// 일부만 있으면 [AnalysisSupplementPlan.hasGaps]가 true가 되어 보충 흐름을 탄다.
  static bool isAnalysisComplete({
    required List<String> sentences,
    required List<String> koreanTranslations,
    required Map<int, Map<String, dynamic>> analyses,
    Map<String, dynamic>? analysisBank,
  }) {
    if (sentences.isEmpty) return false;
    return !buildSupplementPlan(
      sentences: sentences,
      koreanTranslations: koreanTranslations,
      analyses: analyses,
      analysisBank: analysisBank,
    ).hasGaps;
  }

  /// [passage]의 저장된 분석 뱅크가 현재 문장 목록 기준으로 완성됐는지.
  static bool isPassageAnalysisComplete(
    EnglishPassage passage, {
    List<String>? sentences,
    List<String>? koreanTranslations,
  }) {
    final sents = sentences ?? passage.sentences;
    final ko = koreanTranslations ?? passage.koreanTranslations ?? const <String>[];
    return isAnalysisComplete(
      sentences: sents,
      koreanTranslations: ko,
      analyses: loadNormalizedAnalyses(
        passage,
        sentences: sents,
        koreanTranslations: ko,
      ),
      analysisBank: passage.aiProblemBanks?['analysis'] as Map<String, dynamic>?,
    );
  }

  /// DB 로드 후 직독직해 정규화까지 적용한 분석 맵
  static Map<int, Map<String, dynamic>> loadNormalizedAnalyses(
    EnglishPassage passage, {
    List<String>? sentences,
    List<String>? koreanTranslations,
  }) {
    final sents = sentences ?? passage.sentences;
    final koList = koreanTranslations ?? passage.koreanTranslations ?? [];
    final raw = loadSentenceAnalyses(passage);
    final out = <int, Map<String, dynamic>>{};

    for (final entry in raw.entries) {
      final idx = entry.key;
      if (idx < 0 || idx >= sents.length) {
        out[idx] = entry.value;
        continue;
      }
      final m = Map<String, dynamic>.from(entry.value);
      final ko = idx < koList.length ? koList[idx] : null;
      final rawDr = m['directReading'] as List? ?? [];
      m['directReading'] = DirectReadingUtils.normalizeChunks(
        sents[idx],
        rawDr,
        koreanSentence: ko?.trim().isNotEmpty == true ? ko : null,
      );
      out[idx] = m;
    }
    return out;
  }

  static bool passageHasMemorizationData(
    EnglishPassage passage, {
    List<String>? sentences,
    List<String>? koreanTranslations,
  }) {
    final sents = sentences ?? passage.sentences;
    if (sents.isEmpty) return false;
    final koList = koreanTranslations ?? passage.koreanTranslations ?? [];
    final analyses = loadSentenceAnalyses(passage);

    for (var i = 0; i < sents.length; i++) {
      final ko = i < koList.length ? koList[i] : null;
      final dr = analyses[i]?['directReading'] as List? ?? [];
      if (DirectReadingUtils.hasUsableChunks(sents[i], dr, koreanSentence: ko)) {
        return true;
      }
    }
    return sents.any((s) => _splitableSentence(s));
  }

  static bool _splitableSentence(String s) =>
      s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length >= 2;

  static String sourceLabel(AnalysisChunkSource source) => switch (source) {
        AnalysisChunkSource.ai => 'AI',
        AnalysisChunkSource.localFallback => '로컬 보정',
        AnalysisChunkSource.missing => '없음',
      };
}