import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/analysis_data_utils.dart';
import 'package:morpheusmath/features/english/domain/direct_reading_repeat_player.dart';
import 'package:morpheusmath/features/english/domain/english_ai_json_utils.dart';
import 'package:morpheusmath/features/english/domain/direct_reading_utils.dart';
import 'package:morpheusmath/features/english/domain/analysis_difficulty.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/passage_ai_retry_policy.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/english/domain/translation_provider.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/passage_analysis_mode.dart';
import 'package:morpheusmath/core/services/server_ai_proxy.dart';
import 'package:morpheusmath/core/services/passage_analysis_login_gate.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/english/services/english_analysis_docx_exporter.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

/// AI 지문 분석 전용 화면 — 우주 배경 + 칠판 UI.
/// 왼쪽: 영어 지문 + 한국어 해석 / 오른쪽: 어휘·문법·직독직해·정리요약 탭.
class EnglishPassageAnalysisScreen extends ConsumerStatefulWidget {
  const EnglishPassageAnalysisScreen({
    super.key,
    required this.passage,
    required this.sentences,
    required this.koreanTranslations,
    required this.translationProvider,
    required this.analysisDifficulty,
    this.analysisMode = PassageAnalysisMode.precise,
    this.useCachedOnly = false,
    this.regenerate = false,
    this.generateOnly = false,
    this.supplementMissingOnly = false,
    this.backgroundSupplement = false,
    this.forceRegenerate = false,
  });

  final EnglishPassage passage;
  final List<String> sentences;
  final List<String> koreanTranslations;
  final TranslationProvider translationProvider;
  final GradeBand analysisDifficulty;
  final PassageAnalysisMode analysisMode;

  /// true: DB 캐시만 로드, AI 자동 호출 없음
  final bool useCachedOnly;

  /// true: 새로 AI 생성 후 DB 저장
  final bool regenerate;

  /// true: AI 생성만 수행 후 자동 복귀 (화면 진입 없음)
  final bool generateOnly;

  /// true: DB에 있는 데이터는 유지, 부족한 문장·요약만 AI 호출
  final bool supplementMissingOnly;

  /// true: 학습 화면을 먼저 보여주고, 부족한 분석을 백그라운드에서 순차 생성
  final bool backgroundSupplement;

  /// true: 저장된 분석을 무시하고 문장·요약을 처음부터 다시 생성한다.
  final bool forceRegenerate;

  @override
  ConsumerState<EnglishPassageAnalysisScreen> createState() =>
      _EnglishPassageAnalysisScreenState();
}

class _EnglishPassageAnalysisScreenState
    extends ConsumerState<EnglishPassageAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _sentenceIndex = 0;
  final Map<int, Map<String, dynamic>> _analyses = {};
  Map<String, dynamic>? _passageSummary;
  bool _isAnalyzing = false;
  bool _isSummaryLoading = false;
  bool _shouldPersist = false;
  bool _persistedToDb = false;
  bool _backgroundPipelineRunning = false;
  String? _backgroundProgressLabel;
  int _backgroundProgressDone = 0;
  int _backgroundProgressTotal = 0;

  bool _directReadingRepeating = false;
  int _directReadingPlaybackId = 0;

  /// 전경 파이프라인(generateOnly·AI 보충) 실행 중. 문장 사이 짧은 공백에도 경고를 유지한다.
  bool _foregroundPipelineRunning = false;

  /// 나가기 확인 팝업이 떠 있는 동안 중복 팝업·중복 pop 방지.
  bool _leaveDialogOpen = false;

  /// 사용자가 「나가기」를 고른 뒤에는 다시 묻지 않는다.
  bool _leaveConfirmed = false;

  static const _backgroundRetryDelay = PassageAiRetryPolicy.retryDelay;

  /// 백그라운드 자동 재시도를 포기했는지(재시도 상한 도달 또는 복구 불가능한 오류).
  bool _autoRetryGaveUp = false;

  static const _analysisFailedMessage =
      '분석에 실패했어요. Wi-Fi 연결을 확인한 뒤 잠시 후 다시 시도해 주세요.';

  static const _leaveWarningNotice = '분석 중에 나가면 분석이 자동 취소되니 분석이 끝날 때까지 기다려주세요!';

  /// 이 화면의 AI 호출(문장 분석·정리요약·순차 보충)이 진행 중인지.
  bool get _aiInFlight =>
      _isAnalyzing ||
      _isSummaryLoading ||
      _backgroundPipelineRunning ||
      _foregroundPipelineRunning;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _shouldPersist = widget.regenerate;

    if (widget.sentences.isEmpty) return;

    if (widget.backgroundSupplement) {
      if (!widget.forceRegenerate) {
        _loadAnalysisFromBank();
      }
      _shouldPersist = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // 캐시만 보는 진입에서는 파이프라인을 돌리지 않는다.
        if (widget.useCachedOnly) return;
        _runIncrementalAiPipeline(background: true);
      });
      return;
    }

    if (widget.supplementMissingOnly) {
      _loadAnalysisFromBank();
      _shouldPersist = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runIncrementalAiPipeline();
      });
      return;
    }

    if (widget.useCachedOnly) {
      _loadAnalysisFromBank();
      return;
    }

    if (widget.regenerate) {
      if (widget.generateOnly) _loadAnalysisFromBank();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.generateOnly) {
          _runIncrementalAiPipeline();
        } else {
          unawaited(() async {
            if (widget.analysisMode == PassageAnalysisMode.precise) {
              beginPreciseAnalysisFallbackWatch();
            }
            await Future.wait([
              _ensureAnalysisForSentence(0),
              _ensurePassageSummary(),
            ]);
            if (mounted &&
                widget.analysisMode == PassageAnalysisMode.precise) {
              showPreciseAnalysisFallbackSnackBarIfNeeded(context);
            }
          }());
        }
      });
      return;
    }

    if (AiProblemBankUtils.hasBankData(
      'analysis',
      widget.passage.aiProblemBanks?['analysis'],
    )) {
      _loadAnalysisFromBank();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureAnalysisForSentence(0);
      _ensurePassageSummary();
    });
  }

  void _loadAnalysisFromBank() {
    final raw = widget.passage.aiProblemBanks?['analysis'];
    if (raw is! Map) return;
    final summary = raw['passageSummary'];
    if (summary is Map) {
      _passageSummary = Map<String, dynamic>.from(summary);
    }
    final sentenceMap = raw['sentenceAnalyses'];
    if (sentenceMap is Map) {
      for (final entry in sentenceMap.entries) {
        final idx = int.tryParse(entry.key.toString());
        if (idx != null && entry.value is Map) {
          final m = Map<String, dynamic>.from(entry.value as Map);
          if (idx >= 0 && idx < widget.sentences.length) {
            final ko = idx < widget.koreanTranslations.length
                ? widget.koreanTranslations[idx]
                : null;
            final rawDr = m['directReading'] as List? ?? [];
            m['directReading'] = DirectReadingUtils.normalizeChunks(
              widget.sentences[idx],
              rawDr,
              koreanSentence: ko?.trim().isNotEmpty == true ? ko : null,
            );
          }
          _analyses[idx] = m;
        }
      }
    }
  }

  AnalysisSupplementPlan get _supplementPlan =>
      AnalysisDataUtils.buildSupplementPlan(
        sentences: widget.sentences,
        koreanTranslations: widget.koreanTranslations,
        analyses: _analyses,
        analysisBank:
            widget.passage.aiProblemBanks?['analysis'] as Map<String, dynamic>?,
      );

  Future<void> _maybePersistToDb() async {
    if (!_shouldPersist) return;
    await _persistAnalysisToDb();
  }

  Future<void> _persistAnalysisToDb() async {
    if (_analyses.isEmpty &&
        (_passageSummary == null || _passageSummary!.isEmpty)) {
      return;
    }

    final repo = ref.read(englishPassageRepositoryProvider);
    final banks = Map<String, dynamic>.from(
      widget.passage.aiProblemBanks ?? {},
    );
    final existing = banks['analysis'];
    final existingSummary = existing is Map ? existing['passageSummary'] : null;

    final sentenceMap = <String, dynamic>{};
    if (existing is Map && existing['sentenceAnalyses'] is Map) {
      sentenceMap.addAll(
        Map<String, dynamic>.from(existing['sentenceAnalyses'] as Map),
      );
    }
    for (final e in _analyses.entries) {
      sentenceMap[e.key.toString()] = e.value;
    }

    banks['analysis'] = {
      'passageSummary': (_passageSummary != null && _passageSummary!.isNotEmpty)
          ? _passageSummary
          : (existingSummary is Map ? existingSummary : {}),
      'sentenceAnalyses': sentenceMap,
      'analysisDifficulty': widget.analysisDifficulty.name,
      'analysisMode': widget.analysisMode.name,
    };
    await repo.updatePassage(widget.passage.copyWith(aiProblemBanks: banks));
    _persistedToDb = true;
  }

  void _popWithResult() {
    unawaited(_requestLeave(_persistedToDb));
  }

  /// 시스템 뒤로가기·iOS 스와이프(가능한 경우) 등 [PopScope]가 막은 pop.
  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop) return;
    unawaited(_requestLeave(result));
  }

  /// AI 분석 중이면 「잠깐!」 팝업으로 확인 후 나간다. 아니면 기존처럼 바로 pop.
  Future<void> _requestLeave(Object? result) async {
    if (!mounted || _leaveDialogOpen) return;
    if (!_aiInFlight || _leaveConfirmed) {
      Navigator.of(context).pop(result);
      return;
    }
    _leaveDialogOpen = true;
    var leave = false;
    try {
      leave = await _showLeaveWarningDialog();
    } finally {
      _leaveDialogOpen = false;
    }
    if (!leave || !mounted) return;
    final route = ModalRoute.of(context);
    // 팝업이 떠 있는 사이 파이프라인이 이미 이 화면을 닫았으면 중복 pop 금지.
    if (route == null || !route.isActive || !route.isCurrent) return;
    _leaveConfirmed = true;
    Navigator.of(context).pop(result);
  }

  Future<bool> _showLeaveWarningDialog() async {
    var closed = false;
    void close(BuildContext ctx, bool leave) {
      if (closed) return; // 버튼 연타로 화면까지 pop 되는 것 방지
      closed = true;
      Navigator.of(ctx).pop(leave);
    }

    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '잠깐!',
        accentColor: Colors.amberAccent,
        maxWidth: 400,
        actions: [
          TextButton(
            style: CosmicDialogShell.cancelButtonStyle,
            onPressed: () => close(ctx, true),
            child: const Text('나가기'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            autofocus: true,
            style: CosmicDialogShell.primaryButtonStyle(Colors.amberAccent),
            onPressed: () => close(ctx, false),
            child: const Text('계속 기다리기'),
          ),
        ],
        child: const Text(
          '지금 조작하면 AI분석이 종료될 수 있어요!',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
        ),
      ),
    );
    return leave == true;
  }

  /// 파이프라인 완료 후 자동 복귀. 「잠깐!」 팝업이 위에 떠 있으면 그것부터 닫는다.
  void _popSelfFromPipeline(Object? result) {
    if (!mounted) return;
    final nav = Navigator.of(context);
    final route = ModalRoute.of(context);
    if (route != null && !route.isActive) return;
    if (route != null && !route.isCurrent) {
      nav.popUntil((r) => r == route);
    }
    nav.pop(result);
  }

  Future<void> _runIncrementalAiPipeline({bool background = false}) async {
    // 바로 진입(캐시만)에서는 로그인 팝업·AI 파이프라인을 시작하지 않는다.
    if (widget.useCachedOnly && !widget.forceRegenerate) return;
    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return;
    if (!mounted) return;
    if (background) {
      await _runIncrementalAiPipelineInner(background: true);
      return;
    }
    if (mounted) setState(() => _foregroundPipelineRunning = true);
    try {
      await _runIncrementalAiPipelineInner();
    } finally {
      if (mounted) setState(() => _foregroundPipelineRunning = false);
    }
  }

  Future<void> _runIncrementalAiPipelineInner({bool background = false}) async {
    if (!background) _loadAnalysisFromBank();
    final plan = _supplementPlan;

    if (!plan.hasGaps) {
      if (background) {
        if (mounted) {
          setState(() {
            _backgroundPipelineRunning = false;
            _backgroundProgressLabel = null;
          });
        }
        return;
      }
      _persistedToDb = true;
      _popSelfFromPipeline(true);
      return;
    }

    if (widget.analysisMode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    if (background) _autoRetryGaveUp = false;
    if (background && mounted) {
      setState(() {
        _backgroundPipelineRunning = true;
        _backgroundProgressDone = 0;
        _backgroundProgressTotal = plan.supplementCallEstimate;
      });
    }

    for (final i in plan.sentenceIndicesNeedingAi) {
      if (!mounted) return;
      if (background) {
        setState(() {
          _backgroundProgressLabel =
              '문장 ${i + 1} · 어휘·문법·직독직해 (${_backgroundProgressDone + 1}/$_backgroundProgressTotal)';
        });
      }
      final ok = await _ensureAnalysisForSentence(
        i,
        force: true,
        retryUntilSuccess: background,
      );
      if (!ok) {
        if (background && mounted) {
          setState(() {
            _backgroundPipelineRunning = false;
            _backgroundProgressLabel = null;
          });
          if (_autoRetryGaveUp) await _showBackgroundAnalysisFailed();
        }
        return;
      }
      if (background && mounted) {
        setState(() => _backgroundProgressDone++);
      }
    }

    if (!mounted) return;
    if (plan.summaryNeedsAi) {
      if (background) {
        setState(() {
          _backgroundProgressLabel =
              '정리요약 (${_backgroundProgressDone + 1}/$_backgroundProgressTotal)';
        });
      }
      final ok = await _ensurePassageSummary(
        force: true,
        retryUntilSuccess: background,
      );
      if (!ok) {
        if (background && mounted) {
          setState(() {
            _backgroundPipelineRunning = false;
            _backgroundProgressLabel = null;
          });
          if (_autoRetryGaveUp) await _showBackgroundAnalysisFailed();
        }
        return;
      }
      if (background && mounted) {
        setState(() => _backgroundProgressDone++);
      }
    }

    if (!mounted) return;
    await _persistAnalysisToDb();
    if (!background &&
        mounted &&
        widget.analysisMode == PassageAnalysisMode.precise) {
      showPreciseAnalysisFallbackSnackBarIfNeeded(context);
    }
    if (background) {
      if (mounted) {
        setState(() {
          _backgroundPipelineRunning = false;
          _backgroundProgressLabel = null;
        });
        final fallback =
            widget.analysisMode == PassageAnalysisMode.precise &&
            ServerAiProxy.consumeOpenaiToGrokFallback();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              fallback
                  ? preciseAnalysisFallbackSnackMessage
                  : 'AI 지문 분석이 완료되었습니다.',
            ),
          ),
        );
      }
      return;
    }
    _popSelfFromPipeline(_persistedToDb);
  }

  Future<void> _supplementMissingFromUi() async {
    final plan = _supplementPlan;
    if (!plan.hasGaps) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('보충할 AI 데이터가 없습니다. (DB가 충분합니다)')),
        );
      }
      return;
    }

    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return;
    if (!mounted) return;

    if (widget.analysisMode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    setState(() => _foregroundPipelineRunning = true);
    var supplemented = false;
    try {
      for (final i in plan.sentenceIndicesNeedingAi) {
        if (!mounted) return;
        await _ensureAnalysisForSentence(i, force: true);
      }
      if (!mounted) return;
      if (plan.summaryNeedsAi) {
        await _ensurePassageSummary(force: true);
      }
      if (!mounted) return;
      await _persistAnalysisToDb();
      supplemented = true;
    } finally {
      if (mounted) setState(() => _foregroundPipelineRunning = false);
    }
    if (supplemented &&
        mounted &&
        widget.analysisMode == PassageAnalysisMode.precise) {
      showPreciseAnalysisFallbackSnackBarIfNeeded(context);
    }
  }

  void _onTabChanged() {
    if (_tabController.index != 2) {
      ref.read(wordTtsServiceProvider).stop();
      _directReadingRepeating = false;
    }
    if (!_tabController.indexIsChanging && _tabController.index == 3) {
      _ensurePassageSummary();
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    ref.read(wordTtsServiceProvider).stop();
    super.dispose();
  }

  CloudAIProvider _activeCloudProvider() => widget.analysisMode.provider;

  String? _keyFor(CloudAIProvider p) => callableCloudApiKey(ref, p);

  Future<bool> _ensureCloudApiKey([CloudAIProvider? provider]) =>
      ensureActiveCloudApiKey(
        context,
        ref,
        provider: provider ?? _activeCloudProvider(),
      );

  Future<String> _generateWithProvider(
    CloudAIProvider provider,
    String apiKey,
    String prompt, {
    int maxTokens = 800,
  }) => generateCloudText(
    ref,
    provider: provider,
    prompt: prompt,
    maxTokens: maxTokens,
  );

  bool _isRetryableError(Object e) => PassageAiRetryPolicy.isRetryable(e);

  /// 자동 재시도 포기 후: 진행 상태는 이미 정리된 상태에서 안내 + 「다시 시도」.
  /// 다시 시도는 빠진 부분만 이어서 채우며 별을 추가로 쓰지 않는다.
  Future<void> _showBackgroundAnalysisFailed() async {
    if (!mounted) return;
    var closed = false;
    void close(BuildContext ctx, bool retry) {
      if (closed) return; // 버튼 연타로 화면까지 pop 되는 것 방지
      closed = true;
      Navigator.of(ctx).pop(retry);
    }

    final retry = await showDialog<bool>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '분석 실패',
        accentColor: Colors.orangeAccent,
        maxWidth: 400,
        actions: [
          TextButton(
            style: CosmicDialogShell.cancelButtonStyle,
            onPressed: () => close(ctx, false),
            child: const Text('닫기'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            autofocus: true,
            style: CosmicDialogShell.primaryButtonStyle(Colors.orangeAccent),
            onPressed: () => close(ctx, true),
            child: const Text('다시 시도'),
          ),
        ],
        child: const Text(
          _analysisFailedMessage,
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
        ),
      ),
    );
    if (retry != true || !mounted || _aiInFlight) return;
    unawaited(_runIncrementalAiPipeline(background: true));
  }

  bool _isValidSentenceAnalysis(Map<String, dynamic> parsed, int index) {
    if (parsed.isEmpty) return false;
    if (index < 0 || index >= widget.sentences.length) return false;
    final sentence = widget.sentences[index];
    final hasVocab = (parsed['vocab'] as List?)?.isNotEmpty == true;
    final hasGrammar = (parsed['grammar'] as List?)?.isNotEmpty == true;
    final dr = parsed['directReading'] as List? ?? [];
    final hasDirectReading = AnalysisDataUtils.rawHasAiQualityDirectReading(
      sentence,
      dr,
    );
    return (hasVocab || hasGrammar) && hasDirectReading;
  }

  bool _isValidPassageSummary(Map<String, dynamic> parsed) {
    if (parsed.isEmpty) return false;
    final overall = (parsed['overallSummary'] ?? '').toString().trim();
    return overall.isNotEmpty;
  }

  void _setBackgroundRetryLabel(String stepLabel, int retryNo) {
    if (!_backgroundPipelineRunning || !mounted) return;
    setState(() {
      _backgroundProgressLabel =
          '$stepLabel · 10초 후 재시도 ($retryNo/${PassageAiRetryPolicy.maxAutoRetries})';
    });
  }

  Future<bool> _ensurePassageSummary({
    bool force = false,
    bool retryUntilSuccess = false,
  }) async {
    if (!force &&
        _passageSummary != null &&
        _isValidPassageSummary(_passageSummary!)) {
      return true;
    }
    if (_isSummaryLoading) return false;
    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return false;
    if (!mounted) return false;

    setState(() => _isSummaryLoading = true);
    try {
      final numberedSentences = widget.sentences
          .asMap()
          .entries
          .map((e) => '${e.key + 1}. ${e.value}')
          .join('\n');
      final koreanLines = widget.koreanTranslations
          .asMap()
          .entries
          .map((e) {
            final ko = e.value.trim();
            return ko.isEmpty ? null : '${e.key + 1}. $ko';
          })
          .whereType<String>()
          .join('\n');

      final prompt =
          '''
${passageAnalysisDifficultyBlock(widget.analysisDifficulty)}

다음 영어 지문 전체를 한국어로 정리·요약해 주세요.

지문 제목: ${widget.passage.title}

영어 지문:
${widget.passage.displayText}

문장 목록:
$numberedSentences

${koreanLines.isNotEmpty ? '한국어 해석 참고:\n$koreanLines' : ''}

반드시 JSON만 출력하세요 (다른 텍스트 금지):
{
  "keyGrammar": [
    {"pattern": "핵심 문법 패턴명", "description": "이 지문에서의 쓰임과 의미 (한국어)"}
  ],
  "sentenceSummaries": [
    {"index": 1, "summary": "도파민에 대해"},
    {"index": 2, "summary": "소셜미디어와 도파민의 관계"},
    {"index": 3, "summary": "..."}
  ],
  "overallSummary": "지문 전체의 주제, 흐름, 핵심 메시지를 한국어로 3~5문장 요약"
}

- keyGrammar: 지문 전체에서 가장 중요한 문법 포인트 3~6개
- sentenceSummaries: **문장별 내용요약** — 전체 해석·직역·장문 설명 금지. 각 문장이 무엇을 다루는지만 한국어로 **아주 짧게** (보통 5~25자, 한 구절). 형식 예: "도파민에 대해", "소셜미디어와 도파민의 관계", "문제의 심각성". index는 1부터, 문장 수와 동일한 개수.
- overallSummary: 전체 내용을 한눈에 파악할 수 있는 종합 요약 (문장별 요약보다 상세해도 됨)
''';

      final provider = _activeCloudProvider();
      if (!await _ensureCloudApiKey(provider)) return false;
      final apiKey = _keyFor(provider)!;

      var retries = 0;
      while (mounted) {
        try {
          final raw = await _generateWithProvider(
            provider,
            apiKey,
            prompt,
            maxTokens: 1500,
          );
          final parsed = _parsePassageSummary(raw);
          if (_isValidPassageSummary(parsed)) {
            _passageSummary = parsed;
            if (mounted) setState(() {});
            await _maybePersistToDb();
            return true;
          }
          if (!retryUntilSuccess) break;
          if (!PassageAiRetryPolicy.canRetry(retries)) {
            _autoRetryGaveUp = true;
            return false;
          }
          retries++;
          _setBackgroundRetryLabel('정리요약', retries);
        } catch (e) {
          if (isPassageAnalysisLoginRequiredError(e)) {
            if (mounted) await ensurePassageAnalysisSignedIn(context, ref: ref);
            if (retryUntilSuccess) _autoRetryGaveUp = true;
            return false;
          }
          if (retryUntilSuccess &&
              (!_isRetryableError(e) ||
                  !PassageAiRetryPolicy.canRetry(retries))) {
            // 백그라운드: 오류창 없이 중단 → 파이프라인이 실패 안내를 띄운다.
            _autoRetryGaveUp = true;
            return false;
          }
          if (!retryUntilSuccess) {
            if (mounted) {
              await showCloudAiErrorDialog(
                context,
                e,
                provider: _activeCloudProvider(),
                actionLabel: '정리 요약 생성',
                mentionWifi: true,
              );
            }
            return false;
          }
          retries++;
          _setBackgroundRetryLabel('정리요약', retries);
        }
        if (!retryUntilSuccess) break;
        await Future<void>.delayed(_backgroundRetryDelay);
      }
      return _passageSummary != null &&
          _isValidPassageSummary(_passageSummary!);
    } finally {
      if (mounted) setState(() => _isSummaryLoading = false);
    }
  }

  Map<String, dynamic> _parsePassageSummary(String raw) {
    try {
      final decoded = EnglishAiJsonUtils.object(raw);
      if (decoded == null) return {};
      return {
        'keyGrammar': EnglishAiJsonUtils.mapList(decoded['keyGrammar']),
        'sentenceSummaries': EnglishAiJsonUtils.mapList(
          decoded['sentenceSummaries'],
        ),
        'overallSummary': (decoded['overallSummary'] ?? '').toString(),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> _reanalyzeCurrentSentence() async {
    if (_isAnalyzing || _isSummaryLoading) return;
    ref.read(wordTtsServiceProvider).stop();
    _directReadingRepeating = false;
    _shouldPersist = true;
    await _ensureAnalysisForSentence(_sentenceIndex, force: true);
  }

  String _sentenceSectionReanalyzeLabel(String sectionName) {
    final analysis = _analyses[_sentenceIndex];
    final hasAnalysis = analysis != null && analysis.isNotEmpty;
    final action = hasAnalysis ? '재분석' : '분석 생성';
    return '$sectionName $action';
  }

  Widget _buildCornerReanalyzeButton({
    required VoidCallback? onPressed,
    required String label,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(Icons.refresh, size: scaled(context, 14)),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF80DEEA),
        padding: EdgeInsets.symmetric(
          horizontal: scaledSpacing(context, 6),
          vertical: scaledSpacing(context, 2),
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: TextStyle(fontSize: scaledFont(context, 11)),
      ),
    );
  }

  Widget _analysisTabLabel(String label) {
    return Tab(
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    );
  }

  Widget _wrapSentenceTabWithReanalyze({
    required String sectionName,
    required Widget child,
    VoidCallback? onPressed,
  }) {
    final busy = _isAnalyzing || _isSummaryLoading;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(child: child),
        Positioned(
          right: 0,
          bottom: 0,
          child: _buildCornerReanalyzeButton(
            onPressed: busy ? null : (onPressed ?? _reanalyzeCurrentSentence),
            label: _sentenceSectionReanalyzeLabel(sectionName),
          ),
        ),
      ],
    );
  }

  Widget _wrapDirectReadingWithActions({required Widget child}) {
    final busy = _isAnalyzing || _isSummaryLoading;
    final isRepeating = _directReadingRepeating;

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(child: child),
        Positioned(
          right: 0,
          bottom: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 직독직해 재분석
              _buildCornerReanalyzeButton(
                onPressed: busy ? null : _reanalyzeCurrentSentence,
                label: _sentenceSectionReanalyzeLabel('직독직해'),
              ),
              const SizedBox(width: 4),
              // 직독직해 반복듣기
              TextButton.icon(
                onPressed: busy ? null : _toggleDirectReadingRepeatListen,
                icon: Icon(
                  isRepeating ? Icons.stop : Icons.repeat,
                  size: scaled(context, 14),
                ),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(isRepeating ? '직독직해 반복정지' : '직독직해 반복재생'),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF80DEEA),
                  padding: EdgeInsets.symmetric(
                    horizontal: scaledSpacing(context, 6),
                    vertical: scaledSpacing(context, 2),
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: TextStyle(fontSize: scaledFont(context, 11)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _wrapSummaryTabWithReanalyze({required Widget child}) {
    final busy = _isAnalyzing || _isSummaryLoading;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(child: child),
        Positioned(
          right: 0,
          bottom: 0,
          child: _buildCornerReanalyzeButton(
            onPressed: busy ? null : () => _ensurePassageSummary(force: true),
            label: _passageSummary == null || (_passageSummary?.isEmpty ?? true)
                ? '정리요약 생성'
                : '정리요약 재생성',
          ),
        ),
      ],
    );
  }

  Future<bool> _ensureAnalysisForSentence(
    int index, {
    bool force = false,
    bool retryUntilSuccess = false,
  }) async {
    if (!force &&
        _analyses.containsKey(index) &&
        _isValidSentenceAnalysis(_analyses[index]!, index)) {
      return true;
    }
    if (index < 0 || index >= widget.sentences.length) return false;
    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return false;
    if (!mounted) return false;

    setState(() => _isAnalyzing = true);
    try {
      final sentence = widget.sentences[index];
      final prompt =
          '''
${passageAnalysisDifficultyBlock(widget.analysisDifficulty)}

다음 영어 문장을 "지문 분석 자습서" 형식으로 분석해 주세요.

문장: "$sentence"

전체 지문 (참고):
${widget.passage.displayText}

반드시 JSON만 출력하세요 (다른 텍스트 금지):
{
  "vocab": [
    {
      "word": "beautiful",
      "meaning": "아름다운",
      "synonyms": [{"word": "pretty", "meaning": "예쁜"}],
      "antonyms": [{"word": "ugly", "meaning": "추한"}]
    }
  ],
  "grammar": [
    {"pattern": "문법 패턴", "analysis": "쓰임과 의미", "interpretationMethod": "한국어 해석 방법"}
  ],
  "directReading": [
    {"chunk": "영어 구/절 1", "translation": "해당 부분 한국어 직역"},
    {"chunk": "영어 구/절 2", "translation": "해당 부분 한국어 직역"}
  ]
}

어휘(vocab) 규칙:
- 주요 단어 2~5개, 각 항목에 word(영단어)·meaning(간결 한국어 뜻) 필수
- synonyms·antonyms 각 0~2개
- synonyms·antonyms 항목은 반드시 {"word": "영단어", "meaning": "간결 한국어 뜻"} 객체 (영단어만 나열 금지)
- 표시 형식: 영단어(뜻) — 예: pretty (예쁜)

직독직해(directReading) 규칙:
- 문장을 의미 단위 **2개 이상**으로 나눌 것 (최소 2, 긴 문장은 3~5개)
- chunk에는 반드시 **실제 영어 구/절**만 (예: "Social media", "has changed our brains")
- "전체문장", "전체", "whole sentence" 같은 placeholder **절대 금지**
- 문장 전체를 chunk 하나에 넣지 말 것
- translation은 chunk에 대응하는 **짧은 한국어 직역**만
''';

      final provider = _activeCloudProvider();
      if (!await _ensureCloudApiKey(provider)) return false;
      final apiKey = _keyFor(provider)!;

      var retries = 0;
      while (mounted) {
        try {
          final raw = await _generateWithProvider(provider, apiKey, prompt);
          final parsed = _parseSentenceAnalysis(raw, sentenceIndex: index);
          if (_isValidSentenceAnalysis(parsed, index)) {
            _analyses[index] = parsed;
            if (mounted) setState(() {});
            if (_shouldPersist) await _maybePersistToDb();
            return true;
          }
          if (!retryUntilSuccess) break;
          if (!PassageAiRetryPolicy.canRetry(retries)) {
            _autoRetryGaveUp = true;
            return false;
          }
          retries++;
          _setBackgroundRetryLabel('문장 ${index + 1} · 어휘·문법·직독직해', retries);
        } catch (e) {
          if (isPassageAnalysisLoginRequiredError(e)) {
            if (mounted) await ensurePassageAnalysisSignedIn(context, ref: ref);
            if (retryUntilSuccess) _autoRetryGaveUp = true;
            return false;
          }
          if (retryUntilSuccess &&
              (!_isRetryableError(e) ||
                  !PassageAiRetryPolicy.canRetry(retries))) {
            // 백그라운드: 오류창 없이 중단 → 파이프라인이 실패 안내를 띄운다.
            _autoRetryGaveUp = true;
            return false;
          }
          if (!retryUntilSuccess) {
            if (mounted) {
              await showCloudAiErrorDialog(
                context,
                e,
                provider: _activeCloudProvider(),
                actionLabel: '문장 분석 생성',
                mentionWifi: true,
              );
            }
            return false;
          }
          retries++;
          _setBackgroundRetryLabel('문장 ${index + 1} · 어휘·문법·직독직해', retries);
        }
        if (!retryUntilSuccess) break;
        await Future<void>.delayed(_backgroundRetryDelay);
      }
      return _analyses.containsKey(index) &&
          _isValidSentenceAnalysis(_analyses[index]!, index);
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Map<String, dynamic> _parseSentenceAnalysis(
    String raw, {
    int? sentenceIndex,
  }) {
    try {
      final decoded = EnglishAiJsonUtils.object(raw);
      if (decoded == null) return {};
      final idx = sentenceIndex ?? _sentenceIndex;
      final sentence = idx >= 0 && idx < widget.sentences.length
          ? widget.sentences[idx]
          : '';
      final ko = idx >= 0 && idx < widget.koreanTranslations.length
          ? widget.koreanTranslations[idx]
          : null;
      final rawDr = decoded['directReading'] as List? ?? [];
      final directReading = sentence.isNotEmpty
          ? DirectReadingUtils.normalizeChunks(
              sentence,
              rawDr,
              koreanSentence: ko,
            )
          : rawDr
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();

      return {
        'vocab': EnglishAiJsonUtils.mapList(decoded['vocab']),
        'grammar': EnglishAiJsonUtils.mapList(decoded['grammar']),
        'directReading': directReading,
      };
    } catch (_) {
      return {};
    }
  }

  void _selectSentence(int index) {
    if (index == _sentenceIndex) return;
    ref.read(wordTtsServiceProvider).stop();
    _directReadingRepeating = false;
    setState(() => _sentenceIndex = index);
    if (!_backgroundPipelineRunning) {
      _ensureAnalysisForSentence(index);
    }
  }

  Widget _buildBackgroundProgressIndicator() {
    if (!_backgroundPipelineRunning && !_isAnalyzing && !_isSummaryLoading) {
      return const SizedBox.shrink();
    }

    final label =
        _backgroundProgressLabel ??
        (_isSummaryLoading ? '정리요약 생성 중' : 'AI 분석 중');

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF80DEEA), fontSize: 11),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ),
    );
  }

  /// AI 분석 중 나가기 경고 배너 (분석이 끝나면 사라짐).
  Widget _buildLeaveWarningBanner() {
    if (!_aiInFlight) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: scaledSpacing(context, 4)),
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 10),
        vertical: scaledSpacing(context, 6),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF3A2A00).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.amberAccent.withValues(alpha: 0.85),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.amberAccent,
            size: scaled(context, 16),
          ),
          SizedBox(width: scaledSpacing(context, 6)),
          Expanded(
            child: Text(
              _leaveWarningNotice,
              style: TextStyle(
                color: Colors.amberAccent,
                fontSize: scaledFont(context, 12),
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
              softWrap: true,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_aiInFlight || _leaveConfirmed,
      onPopInvokedWithResult: _onPopInvoked,
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    if (widget.sentences.isEmpty) {
      return StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: const Text('지문 분석 (AI)')),
          body: const Center(child: Text('분석할 지문이 없습니다.')),
        ),
      );
    }

    final analysis = _analyses[_sentenceIndex];
    final korean = _sentenceIndex < widget.koreanTranslations.length
        ? widget.koreanTranslations[_sentenceIndex]
        : '';

    if (widget.generateOnly && widget.regenerate) {
      final plan = _supplementPlan;
      final msg = widget.supplementMissingOnly
          ? 'DB에 있는 ${plan.cachedSentenceCount}문장은 유지하고\n'
                '부족한 ${plan.supplementCallEstimate}건을 AI로 보충합니다.'
          : '기존 DB를 확인한 뒤 부족한 문장만 AI로 생성합니다.';
      return StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(
              widget.supplementMissingOnly ? 'AI 데이터 보충 중...' : 'AI 분석 중...',
            ),
          ),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _buildLeaveWarningBanner(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '지문 분석 (AI) · ${widget.passage.title} · ${analysisDifficultyLabel(widget.analysisDifficulty)}',
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _popWithResult,
          ),
          actions: [
            // Word 개념 정리는 하단(이전/다음 문장과 같은 행)만 사용
            if (!widget.generateOnly) ...[
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Center(child: AnalysisFontScaleControls(compact: true)),
              ),
              const EnglishLearningSettingsButton(),
              const EnglishStudioHelpButton(
                kind: EnglishStudioHelpKind.passageAnalysis,
              ),
            ],
            if (_supplementPlan.hasGaps &&
                !widget.generateOnly &&
                !widget.backgroundSupplement)
              TextButton(
                onPressed:
                    (_isAnalyzing ||
                        _isSummaryLoading ||
                        _backgroundPipelineRunning)
                    ? null
                    : _supplementMissingFromUi,
                child: Text(
                  'AI 보충 (${_supplementPlan.supplementCallEstimate})',
                  style: const TextStyle(
                    color: Color(0xFF80DEEA),
                    fontSize: 12,
                  ),
                ),
              ),
            _buildBackgroundProgressIndicator(),
          ],
        ),
        body: EnglishContentScaler(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: responsivePadding(context).copyWith(
                top: scaledSpacing(context, 2),
                bottom: scaledSpacing(context, 4),
              ),
              child: Column(
                children: [
                  _buildLeaveWarningBanner(),
                  Expanded(
                    child: ChalkboardFrame(
                      padding: EdgeInsets.all(scaledSpacing(context, 8)),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final horizontal = useSideBySideLearningLayout(
                            context,
                            constraints.maxWidth,
                          );
                          if (!horizontal) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _buildPassagePanel(korean),
                                ),
                                SizedBox(height: scaledSpacing(context, 8)),
                                Expanded(
                                  flex: 7,
                                  child: _buildAnalysisPanel(analysis),
                                ),
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildPassagePanel(korean),
                              ),
                              Container(
                                width: scaledSpacing(context, 2),
                                margin: EdgeInsets.symmetric(
                                  horizontal: scaledSpacing(context, 8),
                                ),
                                color: const Color(
                                  0xFF81C784,
                                ).withValues(alpha: 0.35),
                              ),
                              Expanded(
                                flex: 6,
                                child: _buildAnalysisPanel(analysis),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: scaledSpacing(context, 4)),
                  _buildSentenceNavigator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPassagePanel(String korean) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PassagePanelHeader(
          '영어 지문 & 해석',
          labelStyle: const TextStyle(
            color: Color(0xFFFFEB3B),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        Expanded(
          child: ListView.separated(
            itemCount: widget.sentences.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final selected = i == _sentenceIndex;
              final ko = i < widget.koreanTranslations.length
                  ? widget.koreanTranslations[i]
                  : '';
              return GestureDetector(
                onTap: () => _selectSentence(i),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF3A5A4A)
                        : const Color(0xFF2A4035).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFFFFEB3B)
                          : const Color(0xFF81C784).withValues(alpha: 0.3),
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EnglishPassageText(
                        '${i + 1}. ${widget.sentences[i]}',
                        base: 13,
                        height: 1.35,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      if (ko.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        EnglishPassageText(
                          ko,
                          base: 12,
                          color: const Color(0xFFB2FF59).withValues(alpha: 0.9),
                          height: 1.3,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisPanel(Map<String, dynamic>? analysis) {
    final contentScale = ref.watch(contentFontScaleProvider);
    final analysisScale = ref.watch(analysisPanelFontScaleProvider);
    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(contentScale * analysisScale)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: false,
            tabAlignment: TabAlignment.fill,
            dividerHeight: 0,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: const Color(0xFF80DEEA),
            labelColor: const Color(0xFF80DEEA),
            unselectedLabelColor: Colors.white60,
            labelStyle: TextStyle(
              fontSize: scaledFont(context, 10),
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: scaledFont(context, 10),
              fontWeight: FontWeight.w500,
            ),
            labelPadding: EdgeInsets.symmetric(
              horizontal: scaledSpacing(context, 2),
            ),
            tabs: [
              _analysisTabLabel('어휘'),
              _analysisTabLabel('문법분석'),
              _analysisTabLabel('직독직해'),
              _analysisTabLabel('정리요약'),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Expanded(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                TabBarView(
                  controller: _tabController,
                  children: [
                    analysis == null && !_isAnalyzing
                        ? _buildGenerateSentencePrompt('어휘')
                        : _wrapSentenceTabWithReanalyze(
                            sectionName: '어휘',
                            onPressed: _openVocabActions,
                            child: _buildVocabTab(
                              analysis?['vocab'] as List? ?? const [],
                            ),
                          ),
                    analysis == null && !_isAnalyzing
                        ? _buildGenerateSentencePrompt('문법')
                        : _wrapSentenceTabWithReanalyze(
                            sectionName: '문법',
                            child: _buildGrammarTab(
                              analysis?['grammar'] as List? ?? const [],
                            ),
                          ),
                    analysis == null && !_isAnalyzing
                        ? _buildGenerateSentencePrompt('직독직해')
                        : _wrapDirectReadingWithActions(
                            child: _buildDirectReadingTab(
                              analysis?['directReading'] as List? ?? const [],
                            ),
                          ),
                    _buildSummaryTab(),
                  ],
                ),
                if (_isAnalyzing || _isSummaryLoading)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: scaledSpacing(context, 8),
                        vertical: scaledSpacing(context, 4),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B3328).withValues(alpha: 0.92),
                        border: Border(
                          top: BorderSide(
                            color: const Color(
                              0xFF81C784,
                            ).withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                      child: Text(
                        _isSummaryLoading
                            ? 'AI가 정리 요약을 생성 중입니다...'
                            : 'AI가 분석 중입니다...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF80DEEA),
                          fontSize: scaledFont(context, 10),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVocabTab(List<dynamic> items) {
    if (items.isEmpty) return _emptyTab('어휘 분석 데이터가 없습니다.');
    return ListView.separated(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 44)),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final m = Map<String, dynamic>.from(items[i] as Map);
        final syn = _formatSynAntList(m['synonyms'] as List?);
        final ant = _formatSynAntList(m['antonyms'] as List?);
        return InkWell(
          onTap: () {
            final word = (m['word'] ?? '').toString().trim();
            if (word.isNotEmpty) {
              ref.read(wordTtsServiceProvider).speakEnglish(word);
            }
          },
          borderRadius: BorderRadius.circular(6),
          child: _analysisCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${m['word'] ?? ''} — ${m['meaning'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        softWrap: true,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle_outline,
                        size: 18,
                        color: Colors.cyanAccent,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      onPressed: () => _addVocabWithSynAnt(m),
                      tooltip: '어휘 추가 (유의/반의어 포함)',
                    ),
                  ],
                ),
                if (syn.isNotEmpty)
                  Text(
                    '유의어: $syn',
                    style: const TextStyle(
                      color: Color(0xFF81D4FA),
                      fontSize: 11,
                    ),
                    softWrap: true,
                  ),
                if (ant.isNotEmpty)
                  Text(
                    '반의어: $ant',
                    style: const TextStyle(
                      color: Color(0xFFF48FB1),
                      fontSize: 11,
                    ),
                    softWrap: true,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrammarTab(List<dynamic> items) {
    if (items.isEmpty) return _emptyTab('문법 분석 데이터가 없습니다.');
    return ListView.separated(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 44)),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final m = Map<String, dynamic>.from(items[i] as Map);
        return _analysisCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${m['pattern'] ?? ''}',
                style: const TextStyle(
                  color: Color(0xFFFFEB3B),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${m['analysis'] ?? ''}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
              if ((m['interpretationMethod'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '해석 방법: ${m['interpretationMethod']}',
                  style: const TextStyle(
                    color: Color(0xFFB2FF59),
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDirectReadingTab(List<dynamic> items) {
    if (items.isEmpty) return _emptyTab('직독직해 데이터가 없습니다.');
    return ListView.separated(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 44)),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '항목을 탭하면 영어·한국어 순으로 읽어줍니다.',
              style: TextStyle(
                color: const Color(0xFF80DEEA).withValues(alpha: 0.85),
                fontSize: scaledFont(context, 10),
              ),
            ),
          );
        }

        final m = Map<String, dynamic>.from(items[i - 1] as Map);
        return InkWell(
          onTap: () => _speakDirectReadingChunk(m),
          borderRadius: BorderRadius.circular(6),
          child: _analysisCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${m['chunk'] ?? ''} → ${m['translation'] ?? ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.volume_up_rounded,
                  size: 16,
                  color: const Color(0xFF80DEEA).withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _stripParens(String text) {
    // 괄호 안 내용 제거 (읽지 않음)
    return text
        .replaceAll(RegExp(r'\s*\([^)]*\)\s*'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> _speakDirectReadingChunk(Map<String, dynamic> item) async {
    if (_directReadingRepeating) {
      _directReadingRepeating = false;
      if (mounted) setState(() {});
    }

    final tts = ref.read(wordTtsServiceProvider);
    await tts.stop();

    final chunk = _stripParens((item['chunk'] ?? '').toString());
    final trans = _stripParens((item['translation'] ?? '').toString());

    if (chunk.isNotEmpty) {
      await tts.speakEnglish(chunk);
    }
    if (trans.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 250));
      await tts.speakKorean(trans);
    }
  }

  Future<void> _toggleDirectReadingRepeatListen() async {
    final tts = ref.read(wordTtsServiceProvider);

    if (_directReadingRepeating) {
      _directReadingRepeating = false;
      await tts.stop();
      if (mounted) setState(() {});
      return;
    }

    final drItems = (_analyses[_sentenceIndex]?['directReading'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    if (drItems.isEmpty) return;

    _directReadingRepeating = true;
    final playbackId = ++_directReadingPlaybackId;
    if (mounted) setState(() {});

    await repeatDirectReadingChunks(
      items: drItems,
      shouldContinue: () =>
          mounted &&
          _directReadingRepeating &&
          _directReadingPlaybackId == playbackId,
      speakEnglish: tts.speakEnglish,
      speakKorean: tts.speakKorean,
      normalizeText: _stripParens,
    );

    if (mounted && _directReadingPlaybackId == playbackId) {
      _directReadingRepeating = false;
      setState(() {});
    }
  }

  Widget _buildGenerateSentencePrompt(String sectionName) {
    return _wrapSentenceTabWithReanalyze(
      sectionName: sectionName,
      child: const Center(
        child: Text(
          '이 문장의 AI 분석이 없습니다.\n오른쪽 아래 버튼으로 생성할 수 있습니다.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildSummaryTab() {
    if (_isSummaryLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final summary = _passageSummary;
    if (summary == null || summary.isEmpty) {
      return _wrapSummaryTabWithReanalyze(
        child: const Center(
          child: Text(
            '전체 정리 요약이 없습니다.\n오른쪽 아래 버튼으로 생성할 수 있습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ),
      );
    }

    final keyGrammar = summary['keyGrammar'] as List? ?? const [];
    final sentenceSummaries = summary['sentenceSummaries'] as List? ?? const [];
    final overall = (summary['overallSummary'] ?? '').toString();

    return _wrapSummaryTabWithReanalyze(
      child: ListView(
        padding: EdgeInsets.only(bottom: scaledSpacing(context, 44)),
        children: [
          _buildSummarySectionTitle('1. 핵심 문법'),
          if (keyGrammar.isEmpty)
            _summaryEmptyLine('핵심 문법 데이터가 없습니다.')
          else
            ...keyGrammar.map((item) {
              final m = Map<String, dynamic>.from(item as Map);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _analysisCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${m['pattern'] ?? ''}',
                        style: const TextStyle(
                          color: Color(0xFFFFEB3B),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${m['description'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          _buildSummarySectionTitle('2. 문장별 내용요약'),
          if (sentenceSummaries.isEmpty)
            _summaryEmptyLine('문장별 요약 데이터가 없습니다.')
          else
            ...sentenceSummaries.map((item) {
              final m = Map<String, dynamic>.from(item as Map);
              final idx = m['index'] ?? '';
              final text = (m['summary'] ?? '').toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _analysisCard(
                  child: Text(
                    '문장$idx $text',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          _buildSummarySectionTitle('3. 전체내용요약'),
          if (overall.isEmpty)
            _summaryEmptyLine('전체 내용 요약이 없습니다.')
          else
            _analysisCard(
              child: Text(
                overall,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummarySectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF80DEEA),
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _summaryEmptyLine(String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white54, fontSize: 11),
      ),
    );
  }

  Widget _analysisCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B3328).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: const Color(0xFF81C784).withValues(alpha: 0.25),
        ),
      ),
      child: child,
    );
  }

  Widget _emptyTab(String message) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
    );
  }

  Future<void> _exportAnalysisToWord() async {
    if (widget.sentences.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('내보낼 지문 문장이 없습니다.')));
      return;
    }

    final hasAnyAnalysis =
        _analyses.isNotEmpty ||
        (_passageSummary != null && _passageSummary!.isNotEmpty);
    if (!hasAnyAnalysis) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('분석 데이터가 없습니다. 먼저 개념 학습 분석을 생성해 주세요.')),
      );
      return;
    }

    try {
      final file = await EnglishAnalysisDocxExporter.export(
        passage: widget.passage,
        sentences: widget.sentences,
        koreanTranslations: widget.koreanTranslations,
        analyses: Map<int, Map<String, dynamic>>.from(_analyses),
        passageSummary: _passageSummary,
      );
      if (!mounted) return;
      await showDocumentSavedDialog(
        context: context,
        filePath: file.path,
        shareText: '${widget.passage.title} 개념 학습 정리',
        shareSubject: '${widget.passage.title} · 영어 개념 학습',
        bullets: const ['지문·해석·어휘·문법·직독직해', '정리 요약 포함'],
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Word 만들기에 실패했습니다: $e')));
      }
    }
  }

  Widget _buildSentenceNavigator() {
    final buttonStyle = OutlinedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 6),
        vertical: scaledSpacing(context, 4),
      ),
      textStyle: TextStyle(fontSize: scaledFont(context, 11)),
    );
    final wordStyle = OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF80DEEA),
      side: const BorderSide(color: Color(0xFF80DEEA)),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 6),
        vertical: scaledSpacing(context, 4),
      ),
      textStyle: TextStyle(fontSize: scaledFont(context, 11)),
    );

    // 이전 | 페이지 | 다음 | Word 개념정리 — 하단 한 행 (공간 효율)
    return Row(
      children: [
        Flexible(
          child: OutlinedButton.icon(
            onPressed: _sentenceIndex > 0
                ? () => _selectSentence(_sentenceIndex - 1)
                : null,
            icon: Icon(Icons.arrow_back, size: scaled(context, 14)),
            label: const Text('이전'),
            style: buttonStyle,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 4)),
          child: Text(
            '${_sentenceIndex + 1}/${widget.sentences.length}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: scaledFont(context, 11),
            ),
          ),
        ),
        Flexible(
          child: OutlinedButton.icon(
            onPressed: _sentenceIndex < widget.sentences.length - 1
                ? () => _selectSentence(_sentenceIndex + 1)
                : null,
            icon: Icon(Icons.arrow_forward, size: scaled(context, 14)),
            label: const Text('다음'),
            style: buttonStyle,
          ),
        ),
        if (!widget.generateOnly) ...[
          SizedBox(width: scaledSpacing(context, 6)),
          Flexible(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: _aiInFlight ? null : _exportAnalysisToWord,
              icon: Icon(Icons.description_outlined, size: scaled(context, 14)),
              label: const Text('Word 개념정리'),
              style: wordStyle,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openVocabActions() async {
    if (_isAnalyzing || _isSummaryLoading) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '어휘',
        accentColor: StarKind.yellow.color,
        maxWidth: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '이 문장의 단어만 다시 만들거나, 지금 있는 단어와 유의어·반의어를 단어장에 넣을 수 있어요.\n\n'
              '재분석은 노랑 별 1개를 써요. 만들지 못하면 그 별을 돌려드려요.\n'
              '어휘추가는 별을 쓰지 않아요.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'reanalyze'),
              style: FilledButton.styleFrom(
                backgroundColor: StarKind.yellow.color,
                foregroundColor: Colors.black87,
              ),
              child: const Text('재분석 (노랑 1)'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'add'),
              child: const Text('어휘추가'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('닫기'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'reanalyze') {
      await _reanalyzeVocabOnly();
    } else if (choice == 'add') {
      await _addCurrentSentenceVocab();
    }
  }

  Future<void> _reanalyzeVocabOnly() async {
    if (_isAnalyzing || _isSummaryLoading) return;
    final index = _sentenceIndex;
    final existing = _analyses[index];
    if (existing == null || existing.isEmpty) return;
    if (index < 0 || index >= widget.sentences.length) return;
    ref.read(wordTtsServiceProvider).stop();
    _directReadingRepeating = false;

    final provider = _activeCloudProvider();
    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return;
    if (!mounted) return;
    if (!await _ensureCloudApiKey(provider)) return;
    if (!mounted) return;
    final spent = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.vocabReanalysisYellowCost,
      actionLabel: '어휘 재분석',
      kind: StarKind.yellow,
      requireConfirm: false,
      category: StarLedgerCategory.enVocab,
      contentId: 'sentence-$index',
    );
    if (!spent || !mounted) return;

    setState(() => _isAnalyzing = true);
    var refund = true;
    try {
      final sentence = widget.sentences[index];
      final prompt =
          '''
${passageAnalysisDifficultyBlock(widget.analysisDifficulty)}

다음 영어 문장에서 어휘만 다시 골라 주세요. 문법과 직독직해는 만들지 마세요.

문장: "$sentence"

전체 지문 (참고):
${widget.passage.displayText}

반드시 JSON만 출력하세요 (다른 텍스트 금지):
{
  "vocab": [
    {
      "word": "beautiful",
      "meaning": "아름다운",
      "synonyms": [{"word": "pretty", "meaning": "예쁜"}],
      "antonyms": [{"word": "ugly", "meaning": "추한"}]
    }
  ]
}

어휘(vocab) 규칙:
- 주요 단어 2~5개, 각 항목에 word(영단어)·meaning(간결 한국어 뜻) 필수
- synonyms·antonyms 각 0~2개
- synonyms·antonyms 항목은 반드시 {"word": "영단어", "meaning": "간결 한국어 뜻"} 객체 (영단어만 나열 금지)
''';
      final apiKey = _keyFor(provider)!;
      final raw = await _generateWithProvider(provider, apiKey, prompt);
      final parsed = _parseSentenceAnalysis(raw, sentenceIndex: index);
      final vocab = parsed['vocab'] as List? ?? const [];
      if (vocab.isEmpty) return;
      final merged = Map<String, dynamic>.from(_analyses[index] ?? existing);
      merged['vocab'] = vocab;
      _analyses[index] = merged;
      _shouldPersist = true;
      refund = false;
      if (mounted) setState(() {});
      await _maybePersistToDb();
    } catch (_) {
      refund = true;
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
      if (refund) {
        try {
          await ref
              .read(gamificationRepositoryProvider)
              .addStars(
                StarKind.yellow,
                StarEconomy.vocabReanalysisYellowCost,
                category: StarLedgerCategory.refund,
                labelKo: '어휘 재분석 실패 환급',
                contentId: 'sentence-$index',
              );
          ref.invalidate(gamificationRepositoryProvider);
        } catch (_) {}
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('어휘를 다시 만들지 못해서 노랑 별 1개를 돌려드렸어요.')),
          );
        }
      }
    }
  }

  Future<void> _addCurrentSentenceVocab() async {
    final vocab = _analyses[_sentenceIndex]?['vocab'] as List? ?? const [];
    final entries = <WordEntry>[];
    final seen = <String>{};
    for (final raw in vocab) {
      if (raw is! Map) continue;
      _collectVocabEntries(Map<String, dynamic>.from(raw), entries, seen);
    }
    if (entries.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('넣을 단어가 없어요.')));
      }
      return;
    }
    await _saveVocabTheme(entries, '지문 어휘');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('단어 ${entries.length}개를 단어장에 넣었어요.')),
      );
    }
  }

  void _collectVocabEntries(
    Map<String, dynamic> item,
    List<WordEntry> entries,
    Set<String> seen,
  ) {
    void addEntry(String en, String ko) {
      final key = en.toLowerCase();
      if (en.isNotEmpty && !seen.contains(key)) {
        seen.add(key);
        entries.add(WordEntry(en: en, ko: ko.isNotEmpty ? ko : en, pos: ''));
      }
    }

    addEntry(
      (item['word'] ?? '').toString().trim(),
      (item['meaning'] ?? '').toString().trim(),
    );
    _takeRelated(item['synonyms'], addEntry);
    _takeRelated(item['antonyms'], addEntry);
  }

  void _takeRelated(Object? raw, void Function(String en, String ko) addEntry) {
    if (raw is! List) return;
    var taken = 0;
    for (final item in raw) {
      if (taken >= 2) break;
      taken++;
      if (item is Map) {
        addEntry(
          (item['word'] ?? '').toString().trim(),
          (item['meaning'] ?? '').toString().trim(),
        );
      } else {
        final word = item?.toString().trim() ?? '';
        addEntry(word, word);
      }
    }
  }

  Future<void> _saveVocabTheme(
    List<WordEntry> entries,
    String themeTitle,
  ) async {
    final repo = WordRepository();
    final themeId = 'my_${DateTime.now().millisecondsSinceEpoch}';
    List<WordGroup> carriedGroups = [];
    try {
      carriedGroups = repo.collectGroupsForWords(
        entries.map((e) => e.en).toList(),
      );
    } catch (_) {}
    await repo.saveUserWordTheme(
      WordTheme(
        id: themeId,
        gradeBand: widget.analysisDifficulty,
        nameKo: themeTitle,
        nameEn: themeTitle,
        words: entries,
        groups: carriedGroups,
      ),
    );
  }

  Future<void> _addVocabWithSynAnt(Map<String, dynamic> item) async {
    final w = (item['word'] ?? '').toString().trim();
    if (w.isEmpty) return;
    final entries = <WordEntry>[];
    final seen = <String>{};
    _collectVocabEntries(item, entries, seen);
    if (entries.isEmpty) return;
    await _saveVocabTheme(entries, '지문 어휘: $w 외 ${entries.length - 1}');
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$w 및 유의/반의어 단어장에 추가됨')));
    }
  }
}

String _formatSynAntList(List<dynamic>? items) {
  if (items == null || items.isEmpty) return '';
  return items.map(_formatSynAntEntry).where((s) => s.isNotEmpty).join(', ');
}

String _formatSynAntEntry(dynamic item) {
  if (item is Map) {
    final word = (item['word'] ?? '').toString().trim();
    final meaning = (item['meaning'] ?? '').toString().trim();
    if (word.isEmpty) return '';
    return meaning.isEmpty ? word : '$word ($meaning)';
  }
  return item?.toString().trim() ?? '';
}
