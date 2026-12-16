import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_analysis_mode.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/insertion_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/reorder_quiz_utils.dart';
import 'package:morpheusmath/features/english/presentation/english_ai_question_screen.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/korean/data/korean_ai_client.dart';
import 'package:morpheusmath/features/korean/data/korean_exam_wrong_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_passage_repository.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_format.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_set_builder.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/domain/korean_passage_markup.dart';
import 'package:morpheusmath/features/korean/domain/korean_passage_structure.dart';
import 'package:morpheusmath/features/korean/domain/korean_prompts.dart';
import 'package:morpheusmath/features/korean/domain/korean_question_builder.dart';
import 'package:morpheusmath/features/korean/presentation/korean_passage_analysis_screen.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/korean_studio_help_texts.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class KoreanPassageProductionScreen extends ConsumerStatefulWidget {
  const KoreanPassageProductionScreen({super.key, required this.passage});

  final KoreanPassage passage;

  @override
  ConsumerState<KoreanPassageProductionScreen> createState() =>
      _KoreanPassageProductionScreenState();
}

class _KoreanPassageProductionScreenState
    extends ConsumerState<KoreanPassageProductionScreen> {
  late KoreanPassage _passage;
  bool _busy = false;
  final _difficulty = GradeBand.high;
  PassageAnalysisMode _analysisMode = PassageAnalysisMode.precise;

  @override
  void initState() {
    super.initState();
    _passage = widget.passage;
    if (_passage.passageKind != KoreanPassageKind.nonfiction) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('비문학 분석실은 비문학 지문만 지원합니다.'),
          ),
        );
        Navigator.of(context).pop();
      });
    }
  }

  void _reload() {
    final list = ref.read(koreanPassageRepositoryProvider).loadSaved();
    final found = list.where((p) => p.id == _passage.id).firstOrNull;
    if (found != null) setState(() => _passage = found);
  }

  Future<void> _persistBanks(Map<String, dynamic> banks) async {
    final updated = _passage.copyWith(aiProblemBanks: banks);
    await ref.read(koreanPassageRepositoryProvider).updatePassage(updated);
    setState(() => _passage = updated);
  }

  List<Map<String, dynamic>> _questionsFromBank(KoreanExamProblemType type) {
    if (type.id == 'content_match') return _buildContentMatchRound();
    final banks = _passage.aiProblemBanks ?? {};
    final keys = _bankKeysFor(type);
    for (final key in keys) {
      final bank = banks[key];
      if (bank is Map) {
        final qs = (bank['questions'] as List? ?? []).cast<Map<String, dynamic>>();
        if (qs.isNotEmpty) return qs.map(Map<String, dynamic>.from).toList();
      }
    }
    return [];
  }

  List<String> _bankKeysFor(KoreanExamProblemType type) {
    if (type.id == 'content_match') return ['content_match', 'content'];
    if (type.id == 'theme') return ['theme'];
    return [type.bankKey];
  }

  bool _hasBank(KoreanExamProblemType type) {
    if (type.id == 'content_match') {
      return _contentCandidates('match').isNotEmpty &&
          _contentCandidates('mismatch').isNotEmpty;
    }
    return _questionsFromBank(type).isNotEmpty;
  }

  Map<String, dynamic>? get _contentBank {
    final bank = _passage.aiProblemBanks?['content_match'];
    return bank is Map ? Map<String, dynamic>.from(bank) : null;
  }

  List<Map<String, dynamic>> _contentCandidates(String key) {
    final raw = _contentBank?[key];
    if (raw is! List) return [];
    return raw.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  int get _contentExpansionCount =>
      (_contentBank?['expansionCount'] as num?)?.toInt() ?? 0;

  int get _generatedAiTypeCount => KoreanExamProblemCatalog
      .aiTypesFor(_passage.passageKind)
      .where(_hasBank)
      .length;

  /// Stamp passage/exam ids so KoreanExamWrongRepository can store per-passage.
  List<Map<String, dynamic>> _stampForWrongTracking(
    List<Map<String, dynamic>> questions, {
    String prefix = 'ko',
  }) {
    var qi = 0;
    final out = <Map<String, dynamic>>[];
    for (final q in questions) {
      final copy = Map<String, dynamic>.from(q);
      final type =
          (copy['_compositeType'] ?? copy['_typeLabel'] ?? 'q').toString();
      copy['_passageId'] ??= _passage.id;
      copy['_passageTitle'] ??= _passage.title;
      copy['_examQuestionId'] ??= '${_passage.id}_${prefix}_${qi++}_$type';
      final snapshot = copy['_passageSnapshot'];
      if (snapshot is! Map ||
          (snapshot['text'] ?? '').toString().trim().isEmpty) {
        copy['_passageSnapshot'] = _passageSnapshot();
      }
      out.add(copy);
    }
    return out;
  }

  Map<String, dynamic> _passageSnapshot() => {
        'id': _passage.id,
        'title': _passage.title,
        'text': _passage.text,
        'level': 'korean',
      };

  Map<String, dynamic> _restorePassageForRetry(
    Map<String, dynamic> question,
  ) {
    final copy = Map<String, dynamic>.from(question);
    copy['_passageId'] ??= _passage.id;
    copy['_passageTitle'] ??= _passage.title;
    final snapshot = copy['_passageSnapshot'];
    if (snapshot is! Map ||
        (snapshot['text'] ?? '').toString().trim().isEmpty) {
      copy['_passageSnapshot'] = _passageSnapshot();
    }
    return copy;
  }

  Future<void> _openQuiz({
    required String title,
    required List<Map<String, dynamic>> questions,
    String prefix = 'ko',
    KoreanQuizSessionMode mode = KoreanQuizSessionMode.practice,
    bool showSetTimer = false,
    String questionType = 'composite',
  }) async {
    final shuffled = KoreanQuestionBuilder.shuffleQuestionOptions(questions);
    final stamped = _stampForWrongTracking(shuffled, prefix: prefix);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnglishAIQuestionScreen(
          title: title,
          passage: _englishBridge(),
          questions: stamped,
          questionType: questionType,
          trackWrongAnswers: true,
          useKoreanWrongPool: true,
          forcePassageSplitLayout: true,
          inlinePassageActions: true,
          doubleTapToConfirm: mode != KoreanQuizSessionMode.exam,
          koreanQuizSessionMode: mode,
          showSetTimer: showSetTimer,
        ),
      ),
    );
    if (mounted) {
      ref.read(koreanWrongRefreshProvider.notifier).refresh();
      setState(() {});
    }
  }

  Future<void> _onTypeTap(KoreanExamProblemType type) async {
    switch (type.source) {
      case KoreanProblemSource.analysis:
        final mode = await showPassageAnalysisModeDialog(context);
        if (mode == null) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => KoreanPassageAnalysisScreen(
              passage: _passage,
              analysisMode: mode,
            ),
          ),
        );
        _reload();
      case KoreanProblemSource.ai:
        if (_hasBank(type)) {
          await _showAiActionSheet(type);
        } else {
          await _generateAiType(type);
        }
      case KoreanProblemSource.rule:
        await _launchRuleType(type);
      case KoreanProblemSource.session:
        await _launchComposite();
    }
  }

  Future<void> _showAiActionSheet(KoreanExamProblemType type) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_arrow, color: Colors.tealAccent),
              title: Text('${type.labelKo} 풀이', style: const TextStyle(color: Colors.white)),
              subtitle: Text(type.examStem, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              onTap: () => Navigator.pop(ctx, 'play'),
            ),
            ListTile(
              leading: const Icon(Icons.refresh, color: Colors.amberAccent),
              title: Text(
                type.id == 'content_match' ? '후보 6+6 추가 생성 (AI)' : '문제 재생성 (AI)',
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () => Navigator.pop(ctx, 'regen'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'play') {
      await _launchAiPractice(type);
    } else {
      await _generateAiType(type);
    }
  }


  Future<bool> _ensureReadyAnalysis() async {
    final reason = KoreanTypeSelector.blockReason(_passage.aiProblemBanks);
    if (reason == null) return true;
    if (!mounted) return false;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('지문 분석이 먼저 필요합니다'),
        content: Text(reason),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('분석하러 가기'),
          ),
        ],
      ),
    );
    if (go == true && mounted) {
      await _openPassageAnalysis();
      _reload();
    }
    return KoreanTypeSelector.blockReason(_passage.aiProblemBanks) == null;
  }

  Future<void> _generateAiType(KoreanExamProblemType type) async {
    if (type.id == 'content_match' && _contentExpansionCount >= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('내용 일치·불일치 후보 추가 생성은 최대 2회까지 가능합니다.')),
      );
      return;
    }
    if (!await _ensureReadyAnalysis()) return;
    final structure = KoreanPassageStructure.fromBanks(_passage.aiProblemBanks);
    if (structure == null) return;
    final effectiveId = KoreanTypeSelector.resolve(type.id, structure);
    final effectiveType =
        KoreanExamProblemCatalog.byId(effectiveId) ?? type;
    if (effectiveType.id != type.id && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${type.labelKo}은(는) 이 지문 구조에 맞지 않아 ${effectiveType.labelKo}으로 대신 출제합니다.',
          ),
        ),
      );
    }
    final mode = await showPassageAnalysisModeDialog(
      context,
      initial: _analysisMode,
    );
    if (!mounted || mode == null) return;
    _analysisMode = mode;
    final provider = mode.provider;
    final apiReady = await ensureCloudApiKeyFor(context, ref, provider);
    if (!mounted || !apiReady) return;
    final apiKey = callableCloudApiKey(ref, provider);
    if (apiKey == null) return;
    final starsReady = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.koreanAiProblemTypeGenerate,
      actionLabel: '${type.labelKo} AI 문제 생성',
      kind: StarKind.yellow,
      category: StarLedgerCategory.koAiGenerate,
      contentId: '${_passage.id}:${type.id}',
      requireConfirm: true,
    );
    if (!mounted || !starsReady) return;

    var workType = effectiveType;
    setState(() => _busy = true);
    var generated = false;
    if (mode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    try {
      final raw = await KoreanAiClient.generate(
        provider: provider,
        apiKey: apiKey,
        prompt: workType.id == 'content_match'
            ? KoreanPrompts.contentCandidatePrompt(
                passage: _passage,
                difficulty: _difficulty,
                existingMatch: _contentCandidates('match'),
                existingMismatch: _contentCandidates('mismatch'),
                additionalCount: _contentCandidates('match').isEmpty ? 10 : 6,
              )
            : KoreanPrompts.promptForType(
                typeId: workType.id,
                passage: _passage,
                difficulty: _difficulty,
              ),
      );
      if (workType.id == 'content_match') {
        final existingMatch = _contentCandidates('match');
        final existingMismatch = _contentCandidates('mismatch');
        final additionalCount = existingMatch.isEmpty ? 10 : 6;
        final parsed = KoreanQuestionBuilder.fromContentCandidateResponse(
          data: KoreanQuestionBuilder.parseJson(raw),
          sourceText: _passage.text,
          minimumCount: additionalCount,
        );
        final mergedMatch = _mergeContentCandidates(
          existingMatch,
          parsed['match']!,
        );
        final mergedMismatch = _mergeContentCandidates(
          existingMismatch,
          parsed['mismatch']!,
        );
        final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
        banks['content_match'] = {
          'schemaVersion': 3,
          'promptVersion': 'korean-content-candidates-v2',
          'analysisMode': _analysisMode.name,
          'aiProvider': provider.name,
          'sourceFingerprint': _sourceFingerprint(_passage.text),
          'generatedAt': DateTime.now().toIso8601String(),
          'expansionCount': existingMatch.isEmpty ? 0 : _contentExpansionCount + 1,
          'match': mergedMatch,
          'mismatch': mergedMismatch,
          'matchCandidateCount': mergedMatch.length,
          'mismatchCandidateCount': mergedMismatch.length,
          'qualityWarningQuestionCount': [
            ...mergedMatch,
            ...mergedMismatch,
          ].where((q) => (q['_qualityWarnings'] as List?)?.isNotEmpty == true).length,
        };
        await _persistBanks(banks);
        generated = true;
        return;
      }
      final data = KoreanQuestionBuilder.parseJson(raw);
      var questions = KoreanQuestionBuilder.fromAiResponse(
        data: data,
        type: workType,
        sourceText: _passage.text,
      );
      questions = KoreanTypeSelector.retainValidQuestions(
        questions: questions,
        structure: structure,
        typeId: workType.id,
      );
      if (questions.isEmpty &&
          KoreanPassageStructure.structureSensitiveTypeIds.contains(workType.id)) {
        final fallbackId = KoreanTypeSelector.resolve(
          'viewpoint_compare',
          structure,
        ) == workType.id
            ? 'inference'
            : KoreanTypeSelector.resolve('viewpoint_compare', structure);
        final fallbackType =
            KoreanExamProblemCatalog.byId(fallbackId) ??
                KoreanExamProblemCatalog.inference;
        if (fallbackType.id != workType.id) {
          workType = fallbackType;
          final retryRaw = await KoreanAiClient.generate(
            provider: provider,
            apiKey: apiKey,
            prompt: KoreanPrompts.promptForType(
              typeId: workType.id,
              passage: _passage,
              difficulty: _difficulty,
            ),
          );
          questions = KoreanQuestionBuilder.fromAiResponse(
            data: KoreanQuestionBuilder.parseJson(retryRaw),
            type: workType,
            sourceText: _passage.text,
          );
          questions = KoreanTypeSelector.retainValidQuestions(
            questions: questions,
            structure: structure,
            typeId: workType.id,
          );
        }
      }
      if (questions.isEmpty) {
        throw StateError(
          '${type.labelKo}: 분석 결과와 맞지 않거나 유효한 문항이 없습니다. 분석을 확인한 뒤 다시 생성해 주세요.',
        );
      }

      questions = KoreanQuestionBuilder.rebalanceCorrectPositions(questions);
      final lengthOutliers =
          KoreanQuestionBuilder.correctOptionLengthOutliers(
            questions,
            lenient: workType.id == 'vocabulary' || workType.id == 'context_vocab',
          );
      final hardLengthOutliers = (workType.id == 'vocabulary' || workType.id == 'context_vocab')
          ? const <int>[]
          : lengthOutliers;
      if (hardLengthOutliers.isNotEmpty) {
        throw StateError(
          '${workType.labelKo}: 정답 선택지 길이가 지나치게 긴 문항이 '
              '${hardLengthOutliers.length}개 있습니다. 재생성해 주세요.',
        );
      }
      final positionHistogram =
          KoreanQuestionBuilder.correctIndexHistogram(questions);
      final qualityWarningCount = questions
          .where((q) => (q['_qualityWarnings'] as List?)?.isNotEmpty == true)
          .length;

      final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
      banks[workType.bankKey] = {
        'schemaVersion': 3,
        'promptVersion': 'korean-question-v4',
        'analysisMode': _analysisMode.name,
        'aiProvider': provider.name,
        'sourceFingerprint': _sourceFingerprint(_passage.text),
        'generatedAt': DateTime.now().toIso8601String(),
        'qualityStatus': lengthOutliers.isEmpty && qualityWarningCount == 0
            ? 'static_validated'
            : 'static_validated_with_warnings',
        'answerPositionHistogram': positionHistogram,
        'correctOptionLengthOutlierCount': lengthOutliers.length,
        'qualityWarningQuestionCount': qualityWarningCount,
        'targetCount': questions.length,
        'validCount': questions.length,
        'questions': questions,
      };
      await _persistBanks(banks);
      generated = true;
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(context, e, provider: provider);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      if (generated &&
          mounted &&
          mode == PassageAnalysisMode.precise) {
        showPreciseAnalysisFallbackSnackBarIfNeeded(context);
      }
      if (generated && mounted) await _launchAiPractice(workType);
    }
  }

  List<Map<String, dynamic>> _mergeContentCandidates(
    List<Map<String, dynamic>> existing,
    List<Map<String, dynamic>> incoming,
  ) {
    final result = existing.map(Map<String, dynamic>.from).toList();
    final seen = result
        .map((e) => (e['text'] ?? '').toString().replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    for (final candidate in incoming) {
      final text = (candidate['text'] ?? '')
          .toString()
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (text.isEmpty || !seen.add(text)) continue;
      result.add(Map<String, dynamic>.from(candidate));
    }
    return result;
  }

  String _sourceFingerprint(String text) =>
      text.replaceAll(RegExp(r'\s+'), ' ').trim().hashCode.toRadixString(16);

  Future<void> _onCompositeGenerationTap() async {
    final count = _generatedAiTypeCount;
    final missingCore = KoreanExamProblemCatalog.aiTypesFor(_passage.passageKind)
        .where(
          (type) =>
              KoreanExamProblemCatalog.isRecommendedNonfiction(type) &&
              !_hasBank(type),
        )
        .map((type) => type.labelKo)
        .toList();
    if (count < 5) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('통합문제 생성 조건'),
          content: Text(
            '통합문제는 서로 다른 문제 유형을 5개 이상 만든 뒤 사용할 수 있습니다.\n\n'
            '현재 작성된 유형: $count개\n필요한 유형: 5개'
            '${missingCore.isEmpty ? '' : '\n아직 없는 수능 핵심 유형: ${missingCore.join(', ')}'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('확인'),
            ),
          ],
        ),
      );
      return;
    }

    final start = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('통합문제 생성'),
        content: Text(
          '작성된 $count개 유형을 섞어 통합문제를 구성합니다.\n'
          '생성된 문제를 모의고사처럼 풀 수 있습니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('시작'),
          ),
        ],
      ),
    );
    if (start == true && mounted) {
      await _launchComposite();
    }
  }

  Future<void> _launchAiPractice(KoreanExamProblemType type) async {
    if (type.id == 'content_match') {
      final questions = _buildContentMatchRound();
      if (questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('내용 일치·불일치 후보가 부족합니다. 먼저 후보를 생성해 주세요.')),
        );
        return;
      }
      await _openQuiz(
        title: '국어 내용 일치·불일치',
        questions: questions,
        prefix: 'content_match',
      );
      return;
    }
    final questions = _questionsFromBank(type);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${type.labelKo}: 저장된 문제가 없습니다.')),
      );
      return;
    }
    await _openQuiz(
      title: '국어 ${type.labelKo}',
      questions: questions,
      prefix: type.id,
    );
  }

  /// 후보 사용 횟수가 적은 보기를 우선 사용해 4개 일치 + 4개 불일치 문제를 만든다.
  /// 후보가 모두 소진되면 같은 최소 사용 횟수 후보 중에서 다시 랜덤 재사용한다.
  List<Map<String, dynamic>> _buildContentMatchRound() {
    final match = _contentCandidates('match');
    final mismatch = _contentCandidates('mismatch');
    // 한 문제는 반대 풀에서 정답을 제외한 보기 4개를 가져오므로
    // 양쪽 후보가 각각 최소 4개는 있어야 5지선다가 안전하게 구성된다.
    if (match.length < 4 || mismatch.length < 4) return [];

    final random = Random();
    final usage = <String, int>{};
    final questionModes = <bool>[
      true,
      true,
      true,
      true,
      false,
      false,
      false,
      false,
    ]..shuffle(random);

    Map<String, dynamic> pick(
      List<Map<String, dynamic>> pool, {
      Set<String> excluded = const {},
    }) {
      final candidates = pool
          .where((c) => !excluded.contains((c['id'] ?? c['text']).toString()))
          .toList()
        ..shuffle(random);
      candidates.sort((a, b) {
        final usageCmp = (usage[(a['id'] ?? a['text']).toString()] ?? 0)
            .compareTo(usage[(b['id'] ?? b['text']).toString()] ?? 0);
        if (usageCmp != 0) return usageCmp;
        return KoreanQuestionBuilder.qualityPenalty(a)
            .compareTo(KoreanQuestionBuilder.qualityPenalty(b));
      });
      final selected = candidates.first;
      final id = (selected['id'] ?? selected['text']).toString();
      usage[id] = (usage[id] ?? 0) + 1;
      return selected;
    }

    final questions = <Map<String, dynamic>>[];
    for (var qi = 0; qi < questionModes.length; qi++) {
      final asksForMatch = questionModes[qi];
      final correctPool = asksForMatch ? match : mismatch;
      final distractorPool = asksForMatch ? mismatch : match;
      final correct = pick(correctPool);
      final used = <String>{(correct['id'] ?? correct['text']).toString()};
      final options = <Map<String, dynamic>>[correct];
      while (options.length < 5) {
        final candidate = pick(distractorPool, excluded: used);
        final id = (candidate['id'] ?? candidate['text']).toString();
        used.add(id);
        options.add(candidate);
      }
      options.shuffle(random);
      final correctIndex = options.indexOf(correct);
      final modeLabel = asksForMatch ? '일치' : '불일치';
      final evQuote = (correct['evidence'] ?? '').toString().trim();
      final evIndex = (correct['segmentIndex'] as num?)?.toInt();
      questions.add({
        'question': asksForMatch
            ? '윗글의 내용과 일치하는 것은?'
            : '윗글의 내용과 일치하지 않는 것은?',
        'options': options.map((e) => e['text'].toString()).toList(),
        'correctIndex': correctIndex,
        'explanation': _contentQuestionExplanation(
          correct,
          modeLabel: modeLabel,
        ),
        'optionRationales': options
            .map((e) => _contentOptionExplanation(e, isCorrect: e == correct))
            .toList(),
        'choiceReasons': options
            .map(
              (e) => KoreanEvidenceLocator.oneLine(
                _contentOptionExplanation(e, isCorrect: e == correct),
              ),
            )
            .toList(),
        if (evQuote.isNotEmpty)
          'evidence': [
            {
              if (evIndex != null) 'segmentIndex': evIndex,
              'quote': evQuote,
            },
          ],
        if (evIndex != null && evIndex > 0) 'evidenceSentenceIndex': evIndex,
        '_contentMode': modeLabel,
        '_compositeType': 'content_match',
        '_typeLabel': '내용 일치·불일치',
      });
    }
    return questions;
  }

  String _contentQuestionExplanation(
    Map<String, dynamic> candidate, {
    required String modeLabel,
  }) {
    final evidence = (candidate['evidence'] ?? '').toString().trim();
    final reason = (candidate['reason'] ?? '').toString().trim();
    final correction = (candidate['correction'] ?? '').toString().trim();
    final parts = <String>['[$modeLabel] ${reason.isEmpty ? '지문 근거를 확인하세요.' : reason}'];
    if (evidence.isNotEmpty) parts.add('근거: $evidence');
    if (correction.isNotEmpty) parts.add('올바른 내용: $correction');
    return parts.join('\n');
  }

  String _contentOptionExplanation(
    Map<String, dynamic> candidate, {
    required bool isCorrect,
  }) {
    final reason = (candidate['reason'] ?? '').toString().trim();
    final evidence = (candidate['evidence'] ?? '').toString().trim();
    final correction = (candidate['correction'] ?? '').toString().trim();
    if (isCorrect && correction.isNotEmpty) {
      return '$reason\n올바른 내용: $correction';
    }
    if (evidence.isNotEmpty) return '$reason\n근거: $evidence';
    return reason;
  }

  Future<void> _launchRuleType(KoreanExamProblemType type) async {
    final segs = _passage.segments;
    List<Map<String, dynamic>> questions;

    if (type.id == 'reorder') {
      if (segs.length < 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('순서 배열: 문장이 4개 이상 필요합니다.')),
        );
        return;
      }
      questions = ReorderQuizUtils.generateCompositeMaps(segs, maxCount: 3)
          .map((q) => {...q, '_typeLabel': type.labelKo})
          .toList();
    } else if (type.id == 'insertion') {
      if (segs.length < 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('문장 삽입: 5문장 이상 필요합니다.')),
        );
        return;
      }
      questions = InsertionQuizUtils.generateCompositeMaps(segs, maxCount: 2)
          .map((q) => {...q, '_typeLabel': type.labelKo})
          .toList();
    } else {
      return;
    }

    await _openQuiz(
      title: '국어 ${type.labelKo}',
      questions: questions,
      prefix: type.id,
    );
  }

  Future<KoreanQuizSessionMode?> _pickQuizMode() async {
    return showDialog<KoreanQuizSessionMode>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('풀이 방식'),
        content: const Text(
          '연습 모드는 한 문제씩 바로 채점합니다. 순서 배열·문장 삽입이 있으면 함께 나옵니다.\n\n'
          '실전 모드는 수능형 세트를 끝까지 푼 뒤 한꺼번에 채점합니다. 시간이 표시되며, 순서 배열·문장 삽입은 빠집니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, KoreanQuizSessionMode.practice),
            child: const Text('연습 모드'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, KoreanQuizSessionMode.exam),
            child: const Text('실전 모드'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchComposite() async {
    final mode = await _pickQuizMode();
    if (mode == null || !mounted) return;
    if (mode == KoreanQuizSessionMode.exam) {
      await _launchExamSet();
    } else {
      await _launchPracticeComposite();
    }
  }

  Future<void> _launchExamSet() async {
    final banks = <String, List<Map<String, dynamic>>>{};
    for (final type in KoreanExamProblemCatalog.aiTypesFor(_passage.passageKind)) {
      final qs = _questionsFromBank(type);
      if (qs.isEmpty) continue;
      banks[type.id] = qs;
    }
    final plan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: _passage.text,
      mode: KoreanQuizSessionMode.exam,
    );
    if (plan.questions.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '수능형 세트를 만들려면 내용 일치, 추론, 보기 적용, 문맥 어휘 가운데 문제를 더 만들어 주세요.',
          ),
        ),
      );
      return;
    }
    await _openQuiz(
      title: '국어 수능형 실전',
      questions: plan.questions,
      prefix: 'exam',
      mode: KoreanQuizSessionMode.exam,
      showSetTimer: true,
      questionType: 'practical_exam',
    );
  }

  Future<void> _launchPracticeComposite() async {
    final kind = _passage.passageKind;
    final aiTypes = KoreanExamProblemCatalog.aiTypesFor(kind);
    final picked = <Map<String, dynamic>>[];
    final rnd = Random();

    for (final type in aiTypes) {
      final qs = _questionsFromBank(type);
      if (qs.isNotEmpty) {
        picked.add(Map<String, dynamic>.from(qs[rnd.nextInt(qs.length)]));
      }
    }

    final segs = _passage.segments;
    if (kind != KoreanPassageKind.poetry && segs.length >= 4) {
      final reorder = ReorderQuizUtils.generateCompositeMaps(segs, maxCount: 1);
      if (reorder.isNotEmpty) {
        picked.add({...reorder.first, '_typeLabel': KoreanExamProblemCatalog.reorder.labelKo});
      }
    }
    if (kind != KoreanPassageKind.poetry && segs.length >= 5) {
      final insertion = InsertionQuizUtils.generateCompositeMaps(segs, maxCount: 1);
      if (insertion.isNotEmpty) {
        picked.add({...insertion.first, '_typeLabel': KoreanExamProblemCatalog.insertion.labelKo});
      }
    }

    if (picked.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('종합 풀이: AI 문제를 2유형 이상 먼저 생성하세요.'),
        ),
      );
      return;
    }

    picked.shuffle(rnd);
    final session = picked.take(min(6, picked.length)).toList();

    await _openQuiz(
      title: '국어 종합 유형 (연습)',
      questions: session,
      prefix: 'composite',
      mode: KoreanQuizSessionMode.practice,
    );
  }

  EnglishPassage _englishBridge() {
    return EnglishPassage(
      id: _passage.id,
      title: _passage.title,
      text: _passage.text,
      level: 'korean',
    );
  }

  String _wrongItemLabel(KoreanExamWrongRecord r) {
    final q = r.question;
    final typeLabel =
        (q['_typeLabel'] ?? q['_compositeType'] ?? '').toString().trim();
    final stem = (q['question'] ?? q['prompt'] ?? '')
        .toString()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final truncated =
        stem.length > 48 ? '${stem.substring(0, 48)}…' : stem;
    if (typeLabel.isNotEmpty && truncated.isNotEmpty) {
      return '$typeLabel · $truncated';
    }
    if (typeLabel.isNotEmpty) return typeLabel;
    if (truncated.isNotEmpty) return truncated;
    return r.examQuestionId;
  }

  Future<void> _showPassageWrongNoteSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(koreanExamWrongRepositoryProvider);
    final records = repo.loadForPassage(_passage.id);
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wrongNoteEmpty)),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final sheetL10n = AppLocalizations.of(ctx)!;
        return CosmicDialogShell(
          title: '${sheetL10n.retryWrong} (${records.length})',
          accentColor: Colors.amberAccent,
          maxWidth: 520,
          showCloseButton: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '최근에 틀린 문제를 확인하고 원하는 방식으로 다시 학습할 수 있습니다.',
                style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < records.length; i++) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _wrongItemLabel(records[records.length - 1 - i]),
                          style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i != records.length - 1) const SizedBox(height: 7),
              ],
            ],
          ),
          actions: [
            TextButton.icon(
              style: CosmicDialogShell.cancelButtonStyle.copyWith(
                foregroundColor: WidgetStatePropertyAll(Colors.redAccent),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _clearPassageWrongNote();
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(sheetL10n.clearWrongNote),
            ),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _openPassageAnalysis();
              },
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(sheetL10n.passageLearning),
            ),
            FilledButton.icon(
              style: CosmicDialogShell.primaryButtonStyle(Colors.amberAccent),
              onPressed: () {
                Navigator.pop(ctx);
                _retryPassageWrongAnswers();
              },
              icon: const Icon(Icons.replay),
              label: Text(sheetL10n.retryWrongOnly),
            ),
          ],
        );
      },
    );
  }

  Future<void> _retryPassageWrongAnswers() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(koreanExamWrongRepositoryProvider);
    final questions = repo
        .questionsForRetryForPassage(_passage.id)
        .map(_restorePassageForRetry)
        .toList();
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wrongNoteEmpty)),
      );
      return;
    }

    await _openQuiz(
      title: l10n.retryWrongOnly,
      questions: questions,
      prefix: 'retry',
    );
  }

  Future<void> _openPassageAnalysis() async {
    final mode = await showPassageAnalysisModeDialog(context);
    if (mode == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KoreanPassageAnalysisScreen(
          passage: _passage,
          analysisMode: mode,
        ),
      ),
    );
    _reload();
  }

  Future<void> _clearPassageWrongNote() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(koreanExamWrongRepositoryProvider);
    final count = repo.loadForPassage(_passage.id).length;
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wrongNoteEmpty)),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearWrongNoteTitle),
        content: Text(l10n.clearWrongNoteConfirm(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clearWrongNote),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await repo.clearForPassage(_passage.id);
    ref.read(koreanWrongRefreshProvider.notifier).refresh();
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clearWrongNoteDone)),
      );
    }
  }

  String? _subtitleFor(KoreanExamProblemType type) {
    if (type.source == KoreanProblemSource.analysis) {
      final bank = _passage.aiProblemBanks?['analysis'];
      if (bank is Map) {
        final hasSegments = (bank['segmentAnalyses'] as Map?)?.isNotEmpty == true;
        final summary = bank['passageSummary'];
        final hasQuestionHooks = hasSegments &&
            (bank['segmentAnalyses'] as Map).values.any((item) {
              if (item is! Map) return false;
              return (item['questionHooks'] as List?)?.isNotEmpty == true;
            });
        final hasValidSummary = summary is Map &&
            (summary['overallSummary'] ?? '').toString().trim().isNotEmpty;
        if (hasQuestionHooks && hasValidSummary) {
          return 'AI 분석 완료 · 문제화 포인트 있음';
        }
        if (hasValidSummary) return 'AI 분석 완료 · 내용 확인 가능';
        if (hasSegments) return '문장 분석 있음 · 전체 요약 없음';
      }
      return 'AI 분석 생성';
    }
    if (type.source == KoreanProblemSource.ai) {
      final recommended = KoreanExamProblemCatalog.isRecommendedNonfiction(type);
      if (_hasBank(type)) {
        return recommended ? '수능 핵심 · 문제 있음 · 탭: 풀이/재생성' : '문제 있음 · 탭: 풀이/재생성';
      }
      return recommended
          ? '수능 핵심 · AI 문제 생성 (수능·내신형)'
          : 'AI 문제 생성 (수능·내신형)';
    }
    if (type.source == KoreanProblemSource.rule) {
      return type.examStem;
    }
    if (type.source == KoreanProblemSource.session) {
      return '연습 모드와 수능형 실전 모드로 풀이';
    }
    return type.subtitle;
  }

  Color? _colorFor(KoreanExamProblemType type) {
    if (type.source == KoreanProblemSource.analysis) return Colors.cyanAccent;
    if (type.source == KoreanProblemSource.session) return Colors.amberAccent;
    if (type.source == KoreanProblemSource.rule) return Colors.lightGreenAccent;
    if (_hasBank(type)) return Colors.greenAccent;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(koreanWrongRefreshProvider);
    final wrongCount = ref
        .read(koreanExamWrongRepositoryProvider)
        .loadForPassage(_passage.id)
        .length;

    final types = KoreanExamProblemCatalog.forPassage(_passage.passageKind);
    final kindLabel = _passage.passageKind.labelKo;
    final segmentUnit = _passage.passageKind == KoreanPassageKind.poetry ? '행' : '문장';

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_passage.title),
          actions: [
            if (wrongCount > 0)
              Badge(
                label: Text('$wrongCount'),
                child: IconButton(
                  tooltip: l10n.retryWrong,
                  icon: const Icon(Icons.replay, color: Colors.redAccent),
                  onPressed: _showPassageWrongNoteSheet,
                ),
              ),
            Chip(
              label: Text(kindLabel),
              backgroundColor: Colors.teal.withValues(alpha: 0.35),
            ),
            const StudioHelpButton(content: KoreanStudioHelpTexts.production),
            const EnglishLearningSettingsButton(),
            const SizedBox(width: 8),
          ],
        ),
        body: _busy
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: responsivePadding(context),
                children: [
                  Text(
                    '$kindLabel · ${_passage.segments.length}$segmentUnit',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '수능·내신 독해 출제 유형',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    KoreanStudioHelpTexts.productionHint,
                    style: TextStyle(color: Colors.amberAccent, fontSize: 12, height: 1.35),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '작성된 유형을 섞어 통합문제로 풀기',
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _onCompositeGenerationTap,
                        icon: const Icon(Icons.grid_view, size: 16),
                        label: const Text('통합문제 생성'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.amberAccent,
                          side: const BorderSide(color: Colors.amberAccent),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...types.map(
                    (type) => _ActionTile(
                      icon: type.icon,
                      label: type.labelKo,
                      subtitle: _subtitleFor(type),
                      color: _colorFor(type),
                      onTap: () => _onTypeTap(type),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withValues(alpha: 0.32),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.tealAccent),
        title: Text(
          label,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(color: Colors.white54, fontSize: 12))
            : null,
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: onTap,
      ),
    );
  }
}
