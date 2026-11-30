import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/english/presentation/widgets/grammar_complain_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/question_complaint_dialog.dart';
import 'package:morpheusmath/features/english/data/english_exam_wrong_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_exam_wrong_repository.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/grammar_complain_utils.dart';
import 'package:morpheusmath/features/english/domain/question_complaint_utils.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/english/domain/passage_correction_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/writing_card_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/presentation/english_composite_exam_result_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// AI(멀티 프로바이더: Gemini / OpenAI / Grok)로 생성된 다양한 문제 유형을 위한 범용 화면
/// - 제목 찾기
/// - 문법 오류 찾기
/// - 내용 일치 (한글/영문)
/// - 기타 AI 생성 comprehension / language awareness 문제 (생산소에서 클라우드 AI 선택 시 사용)
///
/// 정답이든 오답이든 제출 후 즉시 해설(정답 + 이유)이 보이도록 설계됨 (학습 효과 최우선).
class EnglishAIQuestionScreen extends ConsumerStatefulWidget {
  const EnglishAIQuestionScreen({
    super.key,
    required this.title,
    required this.passage,
    required this.questions,
    required this.questionType,
    this.trackWrongAnswers = false,
    this.useKoreanWrongPool = false,
    this.examStarCharged = false,
    this.forcePassageSplitLayout = false,
    this.inlinePassageActions = false,
    this.doubleTapToConfirm = false,
  });

  final String title;
  final EnglishPassage passage;
  final List<Map<String, dynamic>> questions; // 각 question: {question, options, correctIndex, explanation?}
  final String questionType; // 'title' | 'grammar' | 'composite' | 'practical_exam'
  final bool trackWrongAnswers;

  /// true면 국어 오답 풀에 저장 (영어 exam wrong pool과 분리).
  final bool useKoreanWrongPool;

  /// 세트 시작 시 하늘 별을 선차감했으면 true. 만점 시 환급.
  final bool examStarCharged;

  /// 국어처럼 문제 풀이 화면에서도 원문과 문제를 항상 함께 보여줄 때 사용.
  final bool forcePassageSplitLayout;

  /// 문제 패널 하단에 설정과 정답 확인을 한 행으로 표시할 때 사용.
  final bool inlinePassageActions;

  /// 같은 보기를 다시 누르면 선택을 확정한다.
  final bool doubleTapToConfirm;

  @override
  ConsumerState<EnglishAIQuestionScreen> createState() => _EnglishAIQuestionScreenState();
}

class _EnglishAIQuestionScreenState extends ConsumerState<EnglishAIQuestionScreen> {
  late final List<Map<String, dynamic>> _questions;
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _answered = false;
  final List<CompositeQuestionAttempt> _sessionAttempts = [];
  final Stopwatch _sessionStopwatch = Stopwatch();

  Map<String, dynamic> get _currentQ => _questions[_currentIndex];

  List<String> get _options => List<String>.from(_currentQ['options'] ?? []);

  int get _correctIndex => (_currentQ['correctIndex'] as int?) ?? 0;

  String? get _explanation => _currentQ['explanation'] as String?;

  int get _total => _questions.length;

  bool get _isComposite =>
      widget.questionType == 'composite' || widget.questionType == 'practical_exam';

  /// 무관한 문장 찾기 (문장 DB). 지문에 ①~⑤ 번호가 붙은 displayPassage를 쓴다.
  bool get _isIrrelevant => _effectiveQuestionType == 'irrelevant_sentence';

  /// 정답·오답 집계 (단일 유형 세트의 만점 환급 판정용).
  int _answeredCount = 0;
  int _correctCount = 0;
  void _tally(bool ok) {
    _answeredCount++;
    if (ok) _correctCount++;
  }

  EnglishPassage get _activePassage {
    final snap = _currentQ['_passageSnapshot'];
    if (snap is Map && (snap['text'] ?? '').toString().trim().isNotEmpty) {
      final m = Map<String, dynamic>.from(snap);
      return EnglishPassage(
        id: (m['id'] ?? widget.passage.id).toString(),
        title: (m['title'] ?? widget.passage.title).toString(),
        text: (m['text'] ?? widget.passage.text).toString(),
        level: (m['level'] ?? widget.passage.level).toString(),
        koreanTranslations: (m['koreanTranslations'] as List?)?.cast<String>(),
      );
    }
    return widget.passage;
  }

  String get _effectiveQuestionType {
    if (!_isComposite) return widget.questionType;
    return (_currentQ['_compositeType'] ?? 'title').toString();
  }

  String? get _compositeTypeLabel => _currentQ['_typeLabel'] as String?;

  bool get _isContentMatch =>
      _effectiveQuestionType == 'content_match' ||
      _effectiveQuestionType == 'content_ko' ||
      _effectiveQuestionType == 'content_en';

  bool get _showsOptionTranslations =>
      _answered &&
      (_effectiveQuestionType == 'title_en' ||
          _effectiveQuestionType == 'content_en');

  bool get _embedsActionInOptionsPanel =>
      _isContentMatch || _effectiveQuestionType == 'title_en';

  List<String> get _optionTranslations {
    final raw = _currentQ['optionTranslations'];
    if (raw is! List) return const [];
    return raw.map((e) => e?.toString() ?? '').toList();
  }

  List<String> get _optionRationales {
    final raw = _currentQ['optionRationales'] ??
        _currentQ['distractorRationales'];
    if (raw is! List) return const [];
    return raw.map((e) => e?.toString() ?? '').toList();
  }

  String? _optionTranslationAt(int index) {
    final translations = _optionTranslations;
    if (index < 0 || index >= translations.length) return null;
    final translation = translations[index].trim();
    return translation.isEmpty ? null : translation;
  }

  bool get _isWritingCard => widget.questionType == 'writing_card' || _effectiveQuestionType == 'writing_card';

  bool get _isDescriptiveCorrection =>
      PassageCorrectionQuizUtils.isDescriptiveQuestion(_currentQ);

  List<String> _writingPoolCards = [];
  final List<String> _writingBuiltCards = [];

  static const _correctionSlotCount = PassageCorrectionQuizUtils.wrongCount;
  late final List<TextEditingController> _correctionLabelControllers =
      List.generate(_correctionSlotCount, (_) => TextEditingController());
  late final List<TextEditingController> _correctionWordControllers =
      List.generate(_correctionSlotCount, (_) => TextEditingController());
  double _descriptiveEarnedPoints = 0;
  double _descriptiveMaxPoints = 3;
  List<String> _descriptiveScoreDetails = [];

  bool get _useSplitLayoutForPassage {
    if (widget.forcePassageSplitLayout) return true;
    if (_effectiveQuestionType == 'reorder' ||
        _effectiveQuestionType == 'insertion' ||
        _isIrrelevant ||
        _effectiveQuestionType == 'word_arrangement') {
      return (_currentQ['displayPassage'] as String?)?.isNotEmpty ?? false;
    }
    if (_effectiveQuestionType == 'vocab_transform' ||
        _effectiveQuestionType == 'grammar' ||
        _effectiveQuestionType == 'grammar_descriptive' ||
        _effectiveQuestionType == 'vocab_descriptive') {
      return (_currentQ['passageSpans'] as List?)?.isNotEmpty == true ||
          (_currentQ['displayPassage'] as String?)?.isNotEmpty == true;
    }
    return _isContentMatch ||
        _effectiveQuestionType == 'title' ||
        _effectiveQuestionType == 'title_ko' ||
        _effectiveQuestionType == 'title_en';
  }

  bool get _vocabTransformUsesNumericChoices =>
      _effectiveQuestionType == 'vocab_transform' &&
      _options.length == 5 &&
      (_currentQ['numericLabels'] == true ||
          _options.every((o) => RegExp(r'^[①②③④⑤]$').hasMatch(o.trim())));

  /// 신형 문법: 지문 5문장 + ①~⑤ 밑줄, 보기 ①~⑤
  bool get _grammarUsesMarkedPassageChoices =>
      _effectiveQuestionType == 'grammar' &&
      GrammarQuizUtils.isMarkedPassageQuestion(_currentQ);

  /// 구형 문법: (a)~(e) 표시는 지문에, 보기는 1~5번만 표시
  bool get _grammarUsesLegacyMarkedChoices =>
      _effectiveQuestionType == 'grammar' &&
      GrammarQuizUtils.isLegacyMarkedQuestion(_currentQ);

  /// 구형 문법: 보기에 문장 전체 표시 + 1~5 번호 라벨
  bool get _grammarUsesSentenceChoices =>
      _effectiveQuestionType == 'grammar' &&
      !_grammarUsesLegacyMarkedChoices &&
      !_grammarUsesMarkedPassageChoices;

  bool get _isGrammarMc =>
      GrammarComplainUtils.isGrammarMcQuestion(_currentQ, _effectiveQuestionType);

  bool _grammarFeedbackBusy = false;
  String? _grammarFeedbackMessage;
  bool _questionComplaintBusy = false;
  bool _questionComplaintSubmitted = false;
  String? _questionComplaintMessage;

  @override
  void initState() {
    super.initState();

    _questions = _resolveQuestions();
    if (_isComposite) _sessionStopwatch.start();
    if (_isWritingCard) _prepareWritingCard();
  }

  List<Map<String, dynamic>> _resolveQuestions() {
    if (widget.questionType == 'writing_card') {
      return List<Map<String, dynamic>>.from(widget.questions);
    }
    final normalized = McQuestionUtils.normalizeQuestions(widget.questions);
    return normalized.isNotEmpty
        ? normalized
        : List<Map<String, dynamic>>.from(widget.questions);
  }

  @override
  void dispose() {
    _sessionStopwatch.stop();
    for (final c in _correctionLabelControllers) {
      c.dispose();
    }
    for (final c in _correctionWordControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _clearCorrectionInputs() {
    for (final c in _correctionLabelControllers) {
      c.clear();
    }
    for (final c in _correctionWordControllers) {
      c.clear();
    }
    _descriptiveEarnedPoints = 0;
    _descriptiveMaxPoints = PassageCorrectionQuizUtils.maxPointsFor(_currentQ);
    _descriptiveScoreDetails = [];
  }

  bool get _hasAnyCorrectionInput {
    for (var i = 0; i < _correctionSlotCount; i++) {
      if (_correctionLabelControllers[i].text.trim().isNotEmpty &&
          _correctionWordControllers[i].text.trim().isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  EnglishPassage _passageForDbUpdate() {
    final repo = ref.read(englishPassageRepositoryProvider);
    final saved = repo.loadSaved();
    for (final p in saved) {
      if (p.id == _activePassage.id) return p;
    }
    return _activePassage;
  }

  Future<void> _persistGrammarBank(Map<String, dynamic> grammarBank) async {
    final passage = _passageForDbUpdate();
    final banks = Map<String, dynamic>.from(passage.aiProblemBanks ?? {});
    banks['grammar'] = grammarBank;
    await ref.read(englishPassageRepositoryProvider).updatePassage(
          passage.copyWith(aiProblemBanks: banks),
        );
  }

  void _applyRebuiltGrammarQuestion(Map<String, dynamic>? rebuilt, {bool resetAttempt = false}) {
    if (rebuilt == null) return;
    setState(() {
      _questions[_currentIndex] = Map<String, dynamic>.from(rebuilt);
      if (resetAttempt) {
        _answered = false;
        _selectedIndex = null;
      }
    });
  }

  Future<void> _submitGrammarComplain() async {
    if (!_isGrammarMc || !_answered || _grammarFeedbackBusy) return;

    final input = await GrammarComplainDialog.show(
      context,
      options: _options,
      initialClaimedIndex: _selectedIndex,
    );
    if (input == null || !mounted) return;

    final provider = resolveActiveCloudProvider(ref);
    if (!await ensureCloudApiKeyFor(context, ref, provider)) return;
    final apiKey = callableCloudApiKey(ref, provider) ?? '';

    final starsReady = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.questionComplaintReview,
      actionLabel: '문법 문제 이의제기 AI 판정',
      kind: StarKind.yellow,
      category: StarLedgerCategory.aiWrongNote,
      contentId: '${_activePassage.id}:$_currentIndex',
      requireConfirm: true,
    );
    if (!mounted || !starsReady) return;

    setState(() {
      _grammarFeedbackBusy = true;
      _grammarFeedbackMessage = null;
    });

    try {
      final sentences = _passageForDbUpdate().sentences;
      final prompt = GrammarComplainUtils.buildComplainReviewPrompt(
        question: _currentQ,
        sentences: sentences,
        claimedOption: input.claimedOption,
        userReason: input.reason,
        userSelectedIndex: _selectedIndex,
      );

      final raw = await generateCloudText(
        ref,
        provider: provider,
        prompt: prompt,
        maxTokens: CloudAiClient.problemGenerationMaxTokens,
        preferJsonObject: true,
      );

      final review = GrammarComplainUtils.parseReviewResponse(raw);
      if (review == null) {
        throw Exception('AI 검토 응답을 해석하지 못했습니다.');
      }

      final passage = _passageForDbUpdate();
      final bank = GrammarComplainUtils.normalizeGrammarBank(
        passage.aiProblemBanks?['grammar'],
      );

      if (review.action == 'keep') {
        setState(() => _grammarFeedbackMessage = review.aiMessage);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(review.aiMessage)),
          );
        }
        return;
      }

      var result = GrammarComplainUtils.applyReview(
        bank: bank,
        question: _currentQ,
        sentences: sentences,
        review: review,
      );

      if (result.question == null &&
          (review.action == 'delete' || review.action == 'fix')) {
        result = await _regenerateGrammarPoolItem(
          bank: result.bank,
          question: _currentQ,
          sentences: sentences,
          provider: provider,
          apiKey: apiKey,
        );
        if (review.action == 'fix' && result.question != null) {
          if (review.newCorrectIndex != null) {
            result.question!['correctIndex'] = review.newCorrectIndex;
          }
          if (review.explanation.isNotEmpty) {
            result.question!['explanation'] = review.explanation;
          }
        }
      }

      await _persistGrammarBank(result.bank);
      _applyRebuiltGrammarQuestion(
        result.question,
        resetAttempt: review.action != 'fix',
      );

      final msg = review.action == 'delete' && result.question != null
          ? '문제를 삭제하고 새 문항을 생성했습니다.\n${review.aiMessage}'
          : review.aiMessage;

      setState(() => _grammarFeedbackMessage = msg);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), duration: const Duration(seconds: 4)),
        );
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: resolveActiveCloudProvider(ref),
          actionLabel: '문법 이의 제기',
        );
      }
    } finally {
      if (mounted) setState(() => _grammarFeedbackBusy = false);
    }
  }

  Future<void> _submitQuestionComplaint() async {
    if (!_answered ||
        _questionComplaintBusy ||
        _questionComplaintSubmitted) return;

    final reason = await QuestionComplaintDialog.show(context);
    if (reason == null || !mounted) return;

    final provider = resolveActiveCloudProvider(ref);
    if (!await ensureCloudApiKeyFor(context, ref, provider)) return;
    if (!mounted) return;

    final starsReady = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.questionComplaintReview,
      actionLabel: '문제 이의제기 AI 판정',
      kind: StarKind.yellow,
      category: StarLedgerCategory.aiWrongNote,
      contentId: '${_activePassage.id}:$_currentIndex',
      requireConfirm: true,
    );
    if (!mounted || !starsReady) return;

    setState(() {
      _questionComplaintBusy = true;
      _questionComplaintMessage = null;
    });

    try {
      final raw = await generateCloudText(
        ref,
        provider: provider,
        prompt: QuestionComplaintUtils.buildPrompt(
          passage: _activePassage.text,
          question: _currentQ,
          userReason: reason,
        ),
        maxTokens: CloudAiClient.problemGenerationMaxTokens,
        preferJsonObject: true,
      );
      final review = QuestionComplaintUtils.parse(raw);
      if (review == null) {
        throw Exception('AI 이의제기 판정 응답을 해석하지 못했습니다.');
      }
      if (!mounted) return;
      setState(() {
        _questionComplaintSubmitted = true;
        _questionComplaintMessage = review.message;
      });
      await _showQuestionComplaintResult(review);
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: provider,
          actionLabel: '문제 이의제기 AI 판정',
        );
      }
    } finally {
      if (mounted) setState(() => _questionComplaintBusy = false);
    }
  }

  Future<void> _showQuestionComplaintResult(
    QuestionComplaintReview review,
  ) async {
    final title = review.userClaimValid
        ? '이의제기가 타당할 수 있어요'
        : review.problemValid
            ? '현재 정답이 타당해요'
            : '문제를 다시 검토해야 해요';
    final color = review.userClaimValid
        ? Colors.orangeAccent
        : review.problemValid
            ? Colors.greenAccent
            : Colors.amberAccent;
    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: title,
        accentColor: color,
        maxWidth: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              review.message.isEmpty ? 'AI가 판정을 완료했습니다.' : review.message,
              style: const TextStyle(color: Colors.white, height: 1.45),
            ),
            if (review.evidence.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                '확인한 지문 근거',
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                review.evidence,
                style: const TextStyle(color: Colors.white70, height: 1.4),
              ),
            ],
            if (review.confidence?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text(
                '판정 신뢰도: ${review.confidence}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  Future<({Map<String, dynamic> bank, Map<String, dynamic>? question})> _regenerateGrammarPoolItem({
    required Map<String, dynamic> bank,
    required Map<String, dynamic> question,
    required List<String> sentences,
    required CloudAIProvider provider,
    required String apiKey,
  }) async {
    final trapIdx = (question['trapSentenceIndex'] as num?)?.toInt();
    if (trapIdx == null || trapIdx < 0 || trapIdx >= sentences.length) {
      return (bank: bank, question: null);
    }

    final exclude = [
      for (final p in (bank['pool'] as List).cast<Map<String, dynamic>>())
        (p['wrongSentence'] ?? '').toString(),
    ];

    final prompt = GrammarComplainUtils.grammarRegeneratePrompt(
      sentenceIndex: trapIdx,
      sentence: sentences[trapIdx],
      excludeWrong: exclude,
      difficulty: GradeBand.high,
    );

    final raw = await generateCloudText(
        ref,
        provider: provider,
      prompt: prompt,
      maxTokens: CloudAiClient.problemGenerationMaxTokens,
      preferJsonObject: true,
    );

    final items = GrammarQuizUtils.parsePoolItems(raw);
    return GrammarComplainUtils.applyRegeneration(
      bank: bank,
      question: question,
      sentences: sentences,
      newPoolItems: items,
    );
  }

  Future<void> _improveGrammarQuestion() async {
    if (!_isGrammarMc || !_answered || _grammarFeedbackBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '문제 개선',
        accentColor: Colors.deepOrangeAccent,
        maxWidth: 400,
        child: const Text(
          '이 문제와 연관된 DB(변형 문장·캐시 문항)를 삭제하고,\nAI로 새 문법 문제 데이터를 생성합니다.\n\n계속할까요?',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.deepOrangeAccent,
              foregroundColor: Colors.black87,
            ),
            child: const Text('문제 개선'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final provider = resolveActiveCloudProvider(ref);
    if (!await ensureCloudApiKeyFor(context, ref, provider)) return;
    final apiKey = callableCloudApiKey(ref, provider) ?? '';

    setState(() {
      _grammarFeedbackBusy = true;
      _grammarFeedbackMessage = null;
    });

    try {
      final passage = _passageForDbUpdate();
      final sentences = passage.sentences;
      var bank = GrammarComplainUtils.normalizeGrammarBank(
        passage.aiProblemBanks?['grammar'],
      );
      bank = GrammarComplainUtils.removeLinkedData(bank, _currentQ);

      final regen = await _regenerateGrammarPoolItem(
        bank: bank,
        question: _currentQ,
        sentences: sentences,
        provider: provider,
        apiKey: apiKey,
      );

      if (regen.question == null) {
        throw Exception('새 문법 문제를 생성하지 못했습니다.');
      }

      await _persistGrammarBank(regen.bank);
      _applyRebuiltGrammarQuestion(regen.question, resetAttempt: true);

      const msg = '연관 DB를 삭제하고 새 문제를 적용했습니다. 다시 풀어 보세요.';
      setState(() => _grammarFeedbackMessage = msg);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(msg)),
        );
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: resolveActiveCloudProvider(ref),
          actionLabel: '문법 문제 개선',
        );
      }
    } finally {
      if (mounted) setState(() => _grammarFeedbackBusy = false);
    }
  }

  Future<void> _confirmDescriptiveCorrection() async {
    if (_answered || !_hasAnyCorrectionInput) return;

    final userEntries = <({String label, String word})>[
      for (var i = 0; i < _correctionSlotCount; i++)
        (
          label: _correctionLabelControllers[i].text,
          word: _correctionWordControllers[i].text,
        ),
    ];

    final scored = PassageCorrectionQuizUtils.scoreAnswer(_currentQ, userEntries);
    final isFullyCorrect = scored.isFullyCorrect;

    playQuizAnswerSound(ref, isFullyCorrect);
    _tally(isFullyCorrect);

    if (_isComposite) {
      _sessionAttempts.add(
        CompositeQuestionAttempt(
          questionIndex: _currentIndex,
          question: Map<String, dynamic>.from(_currentQ),
          selectedIndex: isFullyCorrect ? 0 : 1,
          isCorrect: isFullyCorrect,
          earnedPoints: scored.earned,
          maxPoints: scored.max,
          descriptiveDetails: scored.details,
        ),
      );
    }

    if (!isFullyCorrect) {
      await _persistWrongAnswer(1);
    }

    setState(() {
      _answered = true;
      _selectedIndex = isFullyCorrect ? 0 : 1;
      _descriptiveEarnedPoints = scored.earned;
      _descriptiveMaxPoints = scored.max;
      _descriptiveScoreDetails = scored.details;
    });
  }

  void _prepareWritingCard() {
    final normalized = WritingCardQuizUtils.normalizeItem(_currentQ);
    if (normalized == null) {
      _writingPoolCards = [];
      _writingBuiltCards.clear();
      return;
    }

    final correctCards =
        (normalized['correct_cards'] as List).cast<String>();
    final distractors =
        (normalized['distractors'] as List? ?? <String>[]).cast<String>();

    _writingPoolCards = WritingCardQuizUtils.shuffledCardPool(
      correctCards,
      distractors,
      seed: _currentIndex * 9973 + correctCards.length,
    );
    _writingBuiltCards.clear();
  }

  void _onWritingCardTapAt(int index) {
    if (_answered || index < 0 || index >= _writingPoolCards.length) return;

    setState(() {
      _writingBuiltCards.add(_writingPoolCards.removeAt(index));
    });
  }

  void _undoWritingCard() {
    if (_answered || _writingBuiltCards.isEmpty) return;
    setState(() {
      final last = _writingBuiltCards.removeLast();
      _writingPoolCards.add(last);
    });
  }

  void _resetWritingCards() {
    if (_answered) return;
    setState(_prepareWritingCard);
  }

  Future<void> _confirmWritingCard() async {
    if (_writingBuiltCards.isEmpty || _answered) return;

    final target = (_currentQ['target'] ?? '').toString();
    final built = _writingBuiltCards.join(' ');
    final isCorrect = WritingCardQuizUtils.answersMatch(built, target);

    playQuizAnswerSound(ref, isCorrect);
    _tally(isCorrect);

    if (_isComposite) {
      _sessionAttempts.add(
        CompositeQuestionAttempt(
          questionIndex: _currentIndex,
          question: Map<String, dynamic>.from(_currentQ),
          selectedIndex: isCorrect ? 0 : 1,
          isCorrect: isCorrect,
          earnedPoints: isCorrect ? 1.0 : 0.0,
          maxPoints: 1.0,
        ),
      );
    }

    if (!isCorrect) {
      await _persistWrongAnswer(1);
    }

    setState(() {
      _answered = true;
      _selectedIndex = isCorrect ? 0 : 1;
    });
  }


  Future<void> _persistWrongAnswer(int userSelectedIndex) async {
    if (!widget.trackWrongAnswers) return;
    if (widget.useKoreanWrongPool) {
      await ref.read(koreanExamWrongRepositoryProvider).addWrong(
            question: _currentQ,
            userSelectedIndex: userSelectedIndex,
          );
      notifyKoreanWrongPoolChanged(ref);
    } else {
      await ref.read(englishExamWrongRepositoryProvider).addWrong(
            question: _currentQ,
            userSelectedIndex: userSelectedIndex,
          );
      notifyEnglishWrongPoolChanged(ref);
    }
  }

  void _selectOption(int index) {
    if (_answered) return;
    if (widget.doubleTapToConfirm && _selectedIndex == index) {
      unawaited(_confirm());
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _confirm() async {
    if (_selectedIndex == null) return;

    final isCorrect = _selectedIndex == _correctIndex;
    playQuizAnswerSound(ref, isCorrect);
    _tally(isCorrect);

    if (_isComposite) {
      _sessionAttempts.add(
        CompositeQuestionAttempt(
          questionIndex: _currentIndex,
          question: Map<String, dynamic>.from(_currentQ),
          selectedIndex: _selectedIndex!,
          isCorrect: isCorrect,
          earnedPoints: isCorrect ? 1.0 : 0.0,
          maxPoints: 1.0,
        ),
      );
    }

    if (!isCorrect) {
      await _persistWrongAnswer(_selectedIndex!);
    }

    setState(() {
      _answered = true;
    });
  }

  void _goToNext() {
    if (_currentIndex + 1 < _total) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
        _answered = false;
        _questionComplaintSubmitted = false;
        _questionComplaintMessage = null;
        if (_isWritingCard) _prepareWritingCard();
        _clearCorrectionInputs();
      });
    } else {
      unawaited(_finish());
    }
  }

  Future<void> _finish() async {
    if (_isComposite) {
      _sessionStopwatch.stop();
      final sessionResult = EnglishCompositeSessionResult(
        sessionTitle: widget.title,
        sessionMode: widget.questionType,
        fallbackPassage: widget.passage,
        attempts: List<CompositeQuestionAttempt>.from(_sessionAttempts),
        totalElapsedMs: _sessionStopwatch.elapsedMilliseconds,
      );

      if (widget.examStarCharged &&
          _sessionAttempts.isNotEmpty &&
          sessionResult.scorePercent >= 99.9) {
        await WalletStarGate.refundExamOnPerfect(ref);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('만점! 세트에 사용한 하늘 별 ${StarEconomy.englishAiSetBlueCost}개가 환급되었습니다.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EnglishCompositeExamResultScreen(result: sessionResult),
        ),
      );
      return;
    }

    // 단일 유형 세트: 하늘 별을 냈고 전부 맞혔으면 환급 (종합·실전은 위에서 처리).
    var refunded = false;
    if (widget.examStarCharged && _total > 0 && _answeredCount == _total && _correctCount == _total) {
      await WalletStarGate.refundExamOnPerfect(ref);
      refunded = true;
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (refunded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('만점! 세트에 사용한 하늘 별 ${StarEconomy.englishAiSetBlueCost}개가 환급되었습니다.')),
      );
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.quizCompleteTitle(widget.title)),
        content: Text(l10n.quizCompleteMessage(_total)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(l10n.backToStudio),
          ),
        ],
      ),
    );
  }

  String _optionLabel(int index, {required bool numeric}) {
    return numeric ? '${index + 1}.' : '${String.fromCharCode(65 + index)}.';
  }

  Widget _buildActionButton(AppLocalizations l10n, {bool compact = false}) {
    if (!_answered) {
      final canSubmit = _isDescriptiveCorrection
          ? _hasAnyCorrectionInput
          : _selectedIndex != null;
      final onSubmit = _isDescriptiveCorrection
          ? () => unawaited(_confirmDescriptiveCorrection())
          : _confirm;

      if (compact) {
        return FilledButton(
          onPressed: canSubmit ? onSubmit : null,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF4FC3F7),
            foregroundColor: Colors.black87,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            minimumSize: const Size(0, 36),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(
            l10n.submitAnswer,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        );
      }
      return AnswerConfirmButton(
        label: l10n.submitAnswer,
        enabled: canSubmit,
        onPressed: onSubmit,
      );
    }

    final nextLabel = _currentIndex + 1 < _total ? l10n.nextProblem : l10n.viewResults;
    return FilledButton(
      onPressed: _goToNext,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.amberAccent,
        foregroundColor: Colors.black87,
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20, vertical: compact ? 8 : 10),
        minimumSize: Size(0, compact ? 36 : 44),
      ),
      child: Text(
        nextLabel,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: compact ? 13 : 15),
      ),
    );
  }

  /// 선지형 보기가 오른쪽(또는 단일 열)에 표시될 때 세로 스크롤 가능한 패널.
  Widget _buildScrollableOptionsPanel(
    AppLocalizations l10n, {
    bool numericOptions = false,
    bool topActionButton = false,
    bool bottomActionButton = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (topActionButton) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  l10n.questionProgress(_currentIndex + 1, _total),
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildActionButton(l10n, compact: true),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: _buildOptionsScrollBox(
            child: _buildQuestionContent(
              l10n,
              numericOptions: numericOptions,
              showHeader: !topActionButton,
            ),
          ),
        ),
        if (bottomActionButton) ...[
          const SizedBox(height: 8),
          if (widget.inlinePassageActions)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const EnglishLearningSettingsButton(),
                const SizedBox(width: 4),
                _buildActionButton(l10n, compact: true),
              ],
            )
          else
            Align(
              alignment: Alignment.centerRight,
              child: _buildActionButton(l10n, compact: true),
            ),
        ],
      ],
    );
  }

  Widget _buildOptionsScrollBox({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: child,
        ),
      ),
    );
  }

  String _grammarChoiceCaption(int index) {
    const labels = ['a', 'b', 'c', 'd', 'e'];
    if (index < 0 || index >= labels.length) return '';
    return '(${labels[index]})';
  }

  Widget _buildQuestionContent(
    AppLocalizations l10n, {
    bool numericOptions = false,
    bool showHeader = true,
  }) {
    if (_isWritingCard) {
      return _buildWritingCardContent(l10n);
    }

    if (_isDescriptiveCorrection) {
      return _buildDescriptiveCorrectionPanel(l10n);
    }

    final options = _options;
    final grammarLegacy = _grammarUsesLegacyMarkedChoices;
    final grammarMarked = _grammarUsesMarkedPassageChoices;
    final grammarSentences = _grammarUsesSentenceChoices;
    final useNumeric =
        numericOptions || grammarLegacy || grammarMarked || _isIrrelevant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.questionProgress(_currentIndex + 1, _total),
                  style: const TextStyle(color: Colors.amberAccent, fontSize: 14),
                ),
              ),
              const OptionFontScaleControls(compact: true),
              if (_isComposite && _compositeTypeLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.deepPurpleAccent.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    _compositeTypeLabel!,
                    style: const TextStyle(color: Colors.deepPurpleAccent, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (_effectiveQuestionType == 'insertion' &&
            (_currentQ['insertSentence'] as String?)?.isNotEmpty == true) ...[
          Text(
            l10n.optionsInsertionSentence,
            style: const TextStyle(color: Colors.amberAccent, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6)),
            ),
            child: Text(
              _currentQ['insertSentence'].toString(),
              style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.45),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          _currentQ['question'] ?? l10n.problem,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        // 선택지
        ...List.generate(options.length, (i) {
          final isSelected = _selectedIndex == i;
          final isCorrectAnswer = _answered && i == _correctIndex;
          final isWrongSelection = _answered && isSelected && i != _correctIndex;

          Color bgColor = Colors.white.withValues(alpha: 0.06);
          Color borderColor = Colors.white24;

          if (_answered) {
            if (isCorrectAnswer) {
              bgColor = Colors.green.withValues(alpha: 0.25);
              borderColor = Colors.greenAccent;
            } else if (isWrongSelection) {
              bgColor = Colors.red.withValues(alpha: 0.2);
              borderColor = Colors.redAccent;
            }
          } else if (isSelected) {
            bgColor = Colors.amber.withValues(alpha: 0.2);
            borderColor = Colors.amber;
          }

          return GestureDetector(
            onTap: () => _selectOption(i),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: EdgeInsets.all(grammarLegacy ? 16 : 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Text(
                    '${_optionLabel(i, numeric: useNumeric)} ',
                    style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          grammarLegacy
                              ? _grammarChoiceCaption(i)
                              : options[i],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: grammarLegacy ? 16 : 15,
                            fontWeight: grammarLegacy ||
                                    grammarMarked ||
                                    grammarSentences ||
                                    _effectiveQuestionType == 'insertion'
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        if (_showsOptionTranslations) ...[
                          Builder(
                            builder: (context) {
                              final translation = _optionTranslationAt(i);
                              if (translation == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  translation,
                                  style: TextStyle(
                                    color: isCorrectAnswer
                                        ? Colors.greenAccent.withValues(alpha: 0.9)
                                        : isWrongSelection
                                            ? Colors.redAccent.withValues(alpha: 0.85)
                                            : Colors.white60,
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_answered && isCorrectAnswer)
                    const Icon(Icons.check_circle, color: Colors.greenAccent),
                  if (_answered && isWrongSelection)
                    const Icon(Icons.cancel, color: Colors.redAccent),
                ],
              ),
            ),
          );
        }),

        // AI 생성 문제의 경우: 정답이든 오답이든 해설을 항상 보여줌 (학습 효과 극대화)
        if (_answered) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_showsOptionTranslations) ...[
                  const Text(
                    '선지 해석',
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(options.length, (i) {
                    final translation = _optionTranslationAt(i);
                    final isCorrect = i == _correctIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_optionLabel(i, numeric: useNumeric)} ${options[i]}',
                            style: TextStyle(
                              color: isCorrect ? Colors.greenAccent : Colors.white,
                              fontSize: 14,
                              fontWeight: isCorrect ? FontWeight.bold : FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                          if (translation != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 18),
                              child: Text(
                                translation,
                                style: TextStyle(
                                  color: isCorrect
                                      ? Colors.greenAccent.withValues(alpha: 0.85)
                                      : Colors.white60,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ] else
                  Text(
                    grammarLegacy
                        ? l10n.correctAnswerWithCaption(
                            _correctIndex + 1,
                            _grammarChoiceCaption(_correctIndex),
                          )
                        : grammarMarked
                            ? '${l10n.correctColon} ${options[_correctIndex]}'
                            : grammarSentences
                                ? l10n.correctAnswerWithCaption(
                                    _correctIndex + 1,
                                    options[_correctIndex],
                                  )
                                : '${l10n.correctColon} ${options[_correctIndex]}',
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (_explanation != null && _explanation!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.explanation,
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _explanation!,
                    style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
                  ),
                ],
                if (_optionRationales.length == options.length) ...[
                  const SizedBox(height: 12),
                  const Text(
                    '선지별 판단 근거',
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ...List.generate(options.length, (i) {
                    final rationale = _optionRationales[i].trim();
                    if (rationale.isEmpty) return const SizedBox.shrink();
                    final isCorrect = i == _correctIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '${_optionLabel(i, numeric: useNumeric)} ${isCorrect ? '정답' : '오답'} · $rationale',
                        style: TextStyle(
                          color: isCorrect ? Colors.greenAccent : Colors.white60,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          if (_isGrammarMc) _buildGrammarFeedbackActions(),
          if (!_isGrammarMc) _buildQuestionComplaintAction(),
        ],
      ],
    );
  }

  Widget _buildGrammarFeedbackActions() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_grammarFeedbackMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.45)),
              ),
              child: Text(
                _grammarFeedbackMessage!,
                style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_grammarFeedbackBusy)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orangeAccent),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _submitGrammarComplain,
                  icon: const Icon(Icons.report_outlined, size: 16),
                  label: const Text('이의 제기'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.orangeAccent,
                    side: const BorderSide(color: Colors.orangeAccent),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _improveGrammarQuestion,
                  icon: const Icon(Icons.build_outlined, size: 16),
                  label: const Text('문제 개선'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.black87,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionComplaintAction() {
    if (_questionComplaintMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          _questionComplaintMessage!,
          style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.4),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _questionComplaintBusy ? null : _submitQuestionComplaint,
          icon: _questionComplaintBusy
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.report_problem_outlined, size: 17),
          label: Text(
            _questionComplaintBusy ? 'AI 판정 중...' : '문제 이의제기 (노랑 별 1)',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.orangeAccent,
            side: const BorderSide(color: Colors.orangeAccent),
          ),
        ),
      ),
    );
  }

  String _passagePanelLabel(AppLocalizations l10n) {
    return switch (_effectiveQuestionType) {
      'grammar' || 'grammar_descriptive' => l10n.passageLabelGrammar,
      'vocab_descriptive' => l10n.passageLabelVocabTransform,
      'reorder' => l10n.presentedSentence,
      'insertion' || 'irrelevant_sentence' => l10n.passageLabelInsertion,
      'word_arrangement' => l10n.givenWords,
      'vocab_transform' => l10n.passageLabelVocabTransform,
      'writing_card' => l10n.passageLabelDefault,
      'title' ||
      'title_ko' ||
      'title_en' ||
      'content_ko' ||
      'content_en' =>
        l10n.passageLabelDefault,
      _ => l10n.passageLabelDefault,
    };
  }

  Widget _buildPassageBody(String displayPassage) {
    final spansRaw = _currentQ['passageSpans'] as List?;
    if ((_effectiveQuestionType == 'vocab_transform' ||
            _effectiveQuestionType == 'grammar' ||
            _effectiveQuestionType == 'grammar_descriptive' ||
            _effectiveQuestionType == 'vocab_descriptive') &&
        spansRaw != null &&
        spansRaw.isNotEmpty) {
      final spans = spansRaw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      final baseStyle = englishPassageTextStyle(context, ref, base: 13, height: 1.5);
      return RichText(
        textScaler: englishPassageTextScaler,
        text: TextSpan(
          style: baseStyle,
          children: [
            for (final s in spans) ...[
              if (s['m'] != null)
                TextSpan(
                  text: s['m'].toString(),
                  style: englishPassageTextStyle(
                    context,
                    ref,
                    base: 12,
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                  ),
                ),
              TextSpan(
                text: s['t']?.toString() ?? '',
                style: baseStyle.copyWith(
                  decoration: s['u'] == true ? TextDecoration.underline : null,
                  decorationColor: Colors.amberAccent,
                  decorationThickness: 2,
                  fontWeight: s['u'] == true ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return EnglishPassageText(displayPassage, height: 1.4);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String rawPassageText;
    if (_effectiveQuestionType == 'grammar') {
      rawPassageText = (_currentQ['displayPassage'] ??
              _currentQ['problem_sentence'] ??
              widget.passage.displayText)
          .toString();
    } else if (_effectiveQuestionType == 'reorder' ||
        _effectiveQuestionType == 'insertion' ||
        _isIrrelevant ||
        _effectiveQuestionType == 'vocab_transform') {
      rawPassageText = (_currentQ['displayPassage'] ?? widget.passage.displayText)
          .toString();
    } else if (_useSplitLayoutForPassage && _currentQ['displayPassage'] != null) {
      rawPassageText = _currentQ['displayPassage'].toString();
    } else {
      rawPassageText = _activePassage.displayText;
    }
    rawPassageText = EnglishPassage.toDisplayText(rawPassageText);

    final displayPassage = _effectiveQuestionType == 'grammar' && _grammarUsesLegacyMarkedChoices
        ? AiProblemBankUtils.normalizeGrammarSentence(rawPassageText)
        : rawPassageText;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('${widget.title} - ${_activePassage.title}'),
          actions: [
            if (!widget.inlinePassageActions) const EnglishLearningSettingsButton(),
          ],
        ),
        body: EnglishContentScaler(
          child: SafeArea(
            child: Padding(
            padding: responsivePadding(context),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + (_answered ? 1 : 0)) / _total,
                  color: Colors.amberAccent,
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: _isWritingCard
                      ? _buildWritingCardLayout(l10n)
                      : _isDescriptiveCorrection
                      ? _buildDescriptiveCorrectionLayout(l10n)
                      : _useSplitLayoutForPassage
                      ? _buildPassageSplitLayout(displayPassage, l10n)
                      : EnglishOptionPanelScaler(
                          child: _buildScrollableOptionsPanel(
                          l10n,
                          numericOptions: _isContentMatch,
                          topActionButton: _embedsActionInOptionsPanel,
                          bottomActionButton:
                              _isComposite && !_embedsActionInOptionsPanel,
                          ),
                        ),
                ),

                if (!_embedsActionInOptionsPanel && !_isComposite)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isWritingCard
                          ? (_answered
                              ? _goToNext
                              : (_writingBuiltCards.isNotEmpty
                                  ? () => unawaited(_confirmWritingCard())
                                  : null))
                          : _isDescriptiveCorrection
                          ? (_answered
                              ? _goToNext
                              : (_hasAnyCorrectionInput
                                  ? () => unawaited(_confirmDescriptiveCorrection())
                                  : null))
                          : () {
                              if (!_answered) {
                                if (_selectedIndex != null) _confirm();
                              } else {
                                _goToNext();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.amberAccent,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        _answered
                            ? (_currentIndex + 1 < _total ? l10n.nextProblem : l10n.viewResults)
                            : l10n.checkAnswer,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  /// 영어 화면의 좌우 분할 원칙을 유지하되, 좁은 화면에서는 원문을 위에
  /// 고정 높이로 보여주고 문제를 아래에서 스크롤하도록 전환한다.
  Widget _buildPassageSplitLayout(String displayPassage, AppLocalizations l10n) {
    final passagePanel = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PassagePanelHeader(_passagePanelLabel(l10n), compact: true),
          const SizedBox(height: 6),
          Expanded(
            child: SingleChildScrollView(child: _buildPassageBody(displayPassage)),
          ),
        ],
      ),
    );
    final optionsPanel = EnglishOptionPanelScaler(
      child: _buildScrollableOptionsPanel(
        l10n,
        numericOptions: _isContentMatch ||
            _grammarUsesLegacyMarkedChoices ||
            _grammarUsesMarkedPassageChoices ||
            _grammarUsesSentenceChoices ||
            _vocabTransformUsesNumericChoices,
        topActionButton: _embedsActionInOptionsPanel,
        bottomActionButton: widget.inlinePassageActions ||
            (_isComposite && !_embedsActionInOptionsPanel),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = useSideBySideLearningLayout(context, constraints.maxWidth);
        if (horizontal) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: widget.forcePassageSplitLayout ? 1 : (_isComposite ? 3 : 2),
                child: passagePanel,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: widget.forcePassageSplitLayout ? 1 : (_isComposite ? 2 : 3),
                child: optionsPanel,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: constraints.maxHeight * 0.38, child: passagePanel),
            const SizedBox(height: 12),
            Expanded(child: optionsPanel),
          ],
        );
      },
    );
  }

  Widget _buildWritingCardLayout(AppLocalizations l10n) {
    Widget promptPanel() => Container(
          padding: scaledInsetsAll(context, 12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.amberAccent.withValues(alpha: 0.6),
              width: 2,
            ),
          ),
          child: _buildWritingCardPromptPanel(l10n),
        );
    Widget cardsPanel() => Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white24),
          ),
          padding: scaledInsetsAll(context, 12),
          child: _buildWritingCardCardsPanel(l10n),
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!useSideBySideLearningLayout(context, constraints.maxWidth)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: promptPanel()),
              SizedBox(height: scaledSpacing(context, 12)),
              Expanded(flex: 2, child: cardsPanel()),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: promptPanel()),
            SizedBox(width: scaledSpacing(context, 12)),
            Expanded(flex: 3, child: cardsPanel()),
          ],
        );
      },
    );
  }

  Widget _buildWritingCardPromptPanel(AppLocalizations l10n) {
    final normalized = WritingCardQuizUtils.normalizeItem(_currentQ);
    final promptDisplay = normalized?['prompt_display']?.toString() ??
        (normalized?['question'] ?? '한글 힌트 부분을 영어로 작문하세요.').toString();
    final target = (normalized?['target'] ?? '').toString();
    final isCorrect = _answered &&
        WritingCardQuizUtils.answersMatch(_writingBuiltCards.join(' '), target);
    final passageText = _activePassage.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.questionProgress(_currentIndex + 1, _total),
          style: const TextStyle(color: Colors.amberAccent, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        PassagePanelHeader(
          l10n.passageLabelDefault,
          compact: true,
        ),
        const SizedBox(height: 6),
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            child: EnglishPassageText(passageText, height: 1.45),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          '문제 (A)',
          style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    promptDisplay,
                    style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '한글 힌트에 해당하는 영어를 단어 카드로 작문하세요.',
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                ),
                if (_answered) ...[
                  const SizedBox(height: 12),
                  Text(
                    isCorrect ? '정답입니다!' : '오답입니다.',
                    style: TextStyle(
                      color: isCorrect ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '정답: $target',
                    style: const TextStyle(color: Colors.lightGreenAccent, fontSize: 13, height: 1.4),
                  ),
                  if (_explanation != null && _explanation!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.explanation,
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _explanation!,
                      style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWritingCardCardsPanel(AppLocalizations l10n) {
    final target = (_currentQ['target'] ?? '').toString();
    final isCorrect = _answered &&
        WritingCardQuizUtils.answersMatch(_writingBuiltCards.join(' '), target);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                '단어 카드 (탭하여 순서대로 조립)',
                style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            if (!_answered && _writingBuiltCards.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.undo, size: 18, color: Colors.amberAccent),
                tooltip: '되돌리기',
                onPressed: _undoWritingCard,
              ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 18, color: Colors.white70),
              tooltip: '카드 다시 섞기',
              onPressed: _answered ? null : _resetWritingCards,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _writingPoolCards.asMap().entries.map((entry) {
                final card = entry.value;
                return GestureDetector(
                  onTap: _answered ? null : () => _onWritingCardTapAt(entry.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A5A4A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF8BC34A).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      card,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '내가 만든 작문',
          style: TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Expanded(
          flex: 1,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1F2E26),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF6B4C2A).withValues(alpha: 0.7)),
            ),
            child: _writingBuiltCards.isEmpty
                ? const Center(
                    child: Text(
                      '위 단어 카드를 탭하세요.\n선택한 단어가 순서대로 쌓입니다.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  )
                : SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _writingBuiltCards.map((word) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _answered
                                ? (isCorrect
                                    ? Colors.green.withValues(alpha: 0.25)
                                    : Colors.red.withValues(alpha: 0.25))
                                : Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _answered
                                  ? (isCorrect ? Colors.greenAccent : Colors.redAccent)
                                  : Colors.amberAccent.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            word,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildWritingCardContent(AppLocalizations l10n) {
    return _buildWritingCardLayout(l10n);
  }

  Widget _buildDescriptiveCorrectionLayout(AppLocalizations l10n) {
    final displayPassage = (_currentQ['displayPassage'] ?? _activePassage.text).toString();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PassagePanelHeader(
                  _passagePanelLabel(l10n),
                  compact: true,
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: SingleChildScrollView(child: _buildPassageBody(displayPassage)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: _buildScrollableOptionsPanel(
            l10n,
            bottomActionButton: _isComposite,
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptiveCorrectionPanel(AppLocalizations l10n) {
    final instruction = (_currentQ['instruction'] ?? _currentQ['question'] ?? '').toString();
    final corrections = (_currentQ['corrections'] as List? ?? []).whereType<Map>().toList();
    final isFullyCorrect = _answered && _descriptiveEarnedPoints >= _descriptiveMaxPoints;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.questionProgress(_currentIndex + 1, _total),
          style: const TextStyle(color: Colors.amberAccent, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_compositeTypeLabel != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.deepPurpleAccent.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.6)),
            ),
            child: Text(
              _compositeTypeLabel!,
              style: const TextStyle(
                color: Colors.deepPurpleAccent,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          instruction,
          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.45),
        ),
        const SizedBox(height: 12),
        const Text(
          '틀린 부분 고치기 (표시 → 고친 말)',
          style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _correctionSlotCount; i++) ...[
          Row(
            children: [
              SizedBox(
                width: 48,
                child: TextField(
                  controller: _correctionLabelControllers[i],
                  enabled: !_answered,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'a',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('→', style: TextStyle(color: Colors.white70, fontSize: 16)),
              ),
              Expanded(
                child: TextField(
                  controller: _correctionWordControllers[i],
                  enabled: !_answered,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: '고친 말 ${i + 1}',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (_answered) ...[
          const SizedBox(height: 4),
          Text(
            isFullyCorrect
                ? '정답입니다! (${_descriptiveEarnedPoints.round()}/${_descriptiveMaxPoints.round()}점)'
                : '부분 정답 ${_descriptiveEarnedPoints.round()}/${_descriptiveMaxPoints.round()}점',
            style: TextStyle(
              color: isFullyCorrect ? Colors.greenAccent : Colors.orangeAccent,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '정답',
            style: TextStyle(color: Colors.lightGreenAccent, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 4),
          for (final c in corrections)
            Text(
              '${c['label']}) → ${c['correctWord']}',
              style: const TextStyle(color: Colors.lightGreenAccent, fontSize: 13),
            ),
          if (_descriptiveScoreDetails.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final line in _descriptiveScoreDetails)
              Text(
                line,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
          ],
          if (_explanation != null && _explanation!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.explanation,
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _explanation!,
              style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
            ),
          ],
        ],
      ],
    );
  }
}
