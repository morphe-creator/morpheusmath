import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/services/ai_gap_fill_utils.dart';
import 'package:morpheusmath/core/services/ai_request_runner.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/server_ai_proxy.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_analysis_mode.dart';
import 'package:morpheusmath/core/services/passage_typo_fix.dart';
import 'package:morpheusmath/core/services/passage_analysis_login_gate.dart';
import 'package:morpheusmath/core/services/passage_analysis_complete_entry.dart';
import 'package:morpheusmath/core/services/mlkit_translation_service.dart';

import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/presentation/english_ai_db_edit_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_analysis_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_memorization_screen.dart';
import 'package:morpheusmath/features/english/data/english_exam_wrong_repository.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/data/english_wrong_repository.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/analysis_data_utils.dart';
import 'package:morpheusmath/features/english/domain/english_ai_json_utils.dart';
import 'package:morpheusmath/features/english/domain/analysis_difficulty.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/english_passage_content_filter.dart';
import 'package:morpheusmath/features/english/domain/english_option_translation_utils.dart';
import 'package:morpheusmath/features/english/domain/translation_provider.dart';
import 'package:morpheusmath/features/english/domain/insertion_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/reorder_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/choice_quiz_builder.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/passage_correction_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/writing_card_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/irrelevant_quiz_builder.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_materializer.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';
import 'package:morpheusmath/features/english/presentation/passage_ai_extract_capture.dart';
import 'package:morpheusmath/features/english/presentation/widgets/problem_set_builder_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/passage_append_source_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_texts.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_learning_settings_sheet.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_responsive_button.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/english/presentation/english_reorder_quiz_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_word_arrangement_quiz_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_sentence_insertion_quiz_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_vocabulary_reinforcement_screen.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_ai_question_screen.dart'; // for CloudAIProvider enum (re-exported via the key screen)
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';
import 'package:morpheusmath/features/english/services/english_problem_set_exporter.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

// CloudAIProvider is defined in gemini_api_key_screen.dart and imported below.

/// 지문 생산 화면
/// 왼쪽: 지문 내용 슬라이드 (전체 문장 나열, 한줄해석 가능 영역)
/// 오른쪽: 문제 유형 선택
class EnglishPassageProductionScreen extends ConsumerStatefulWidget {
  const EnglishPassageProductionScreen({super.key, required this.passage});

  final EnglishPassage passage;

  @override
  ConsumerState<EnglishPassageProductionScreen> createState() =>
      _EnglishPassageProductionScreenState();
}

class _EnglishPassageProductionScreenState
    extends ConsumerState<EnglishPassageProductionScreen> {
  late EnglishPassage _passage;
  late List<String> _sentences;
  late List<String> _koreanTranslations; // editable per-sentence Korean
  final List<TextEditingController> _koreanControllers = [];
  // dispose() 에서는 ref 를 쓸 수 없어 미리 잡아 둔다.
  WordTtsService? _tts;
  bool _isTranslating = false;
  TranslationProvider? _selectedProvider;

  TranslationProvider get _effectiveTranslationProvider =>
      _selectedProvider ??
      (isCloudAiKeyUiAllowed(ref)
          ? TranslationProvider.gemini
          : TranslationProvider.grok);

  // 분석난이도: AI 지문 분석·AI 문제 생성·어휘력 강화 전반에 적용
  GradeBand _analysisDifficulty = GradeBand.high;

  // DB 편집 모드 (사용자 요청): 활성화 시 AI 유형 선택 시 저장된 DB 수정/추가 생성 UI로 이동.
  // 데이터 있는 유형은 초록 테두리, 없는 유형은 노란색 테두리로 시각 표시.
  bool _dbEditMode = false;
  var _speechSerial = 0;
  bool _isAppending = false;

  /// 문제 생산용 앞 15문장. 분석·번역·이어붙이기는 [_sentences] 전체.
  List<String> get _productionSentences =>
      PassageAppendUtils.productionSentences(
        EnglishPassageContentFilter.cleanSentences(_sentences),
      );

  String get _productionText =>
      PassageAppendUtils.textFromSentences(_productionSentences);

  List<String> get _aiPassageSentences =>
      EnglishPassageContentFilter.cleanSentences(_sentences);

  String get _aiPassageText =>
      PassageAppendUtils.textFromSentences(_aiPassageSentences);

  List<String> get _productionTranslations {
    final n = _productionSentences.length;
    final t = List<String>.from(_koreanTranslations);
    while (t.length < n) {
      t.add('');
    }
    return t.sublist(0, n);
  }

  EnglishPassage get _productionPassage => _passage.copyWith(
    text: PassageAppendUtils.productionText(_productionSentences),
    koreanTranslations: _productionTranslations,
  );

  bool get _exceedsProductionRecommend =>
      PassageAppendUtils.exceedsRecommended(_sentences.length);

  String get _productionWindowNote => _exceedsProductionRecommend
      ? '문제 생산은 앞 ${PassageAppendUtils.recommendedSentences}문장 기준으로 만듭니다. '
            '지문 분석은 전체 ${_sentences.length}문장에 대해 할 수 있습니다.'
      : '문제 생산의 문장 품질을 안정적으로 유지하려면 '
            '${PassageAppendUtils.recommendedSentences}문장을 넘기지 않기를 권장합니다.';

  String _difficultyLabel(AppLocalizations l10n, GradeBand band) {
    switch (band) {
      case GradeBand.elementary:
        return l10n.elementary;
      case GradeBand.middle:
        return l10n.middle;
      case GradeBand.high:
        return l10n.high;
    }
  }


  // 클라우드 API 키 입력은 관리자만. 일반 사용자는 서버 AI.

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(syncPreferredProviderFromConfiguredKeys(ref));
    _selectedProvider ??= isCloudAiKeyUiAllowed(ref)
        ? resolveDefaultTranslationProvider(ref)
        : (isServerGrokAvailable()
              ? TranslationProvider.grok
              : TranslationProvider.mlKit);
  }

  /// 해석 TextField용 컨트롤러. build마다 새로 만들면 포커스·키보드가 바로 풀린다.
  void _syncKoreanControllers() {
    while (_koreanControllers.length < _koreanTranslations.length) {
      final i = _koreanControllers.length;
      _koreanControllers.add(
        TextEditingController(text: _koreanTranslations[i]),
      );
    }
    while (_koreanControllers.length > _koreanTranslations.length) {
      _koreanControllers.removeLast().dispose();
    }
    for (var i = 0; i < _koreanControllers.length; i++) {
      final next = _koreanTranslations[i];
      if (_koreanControllers[i].text != next) {
        _koreanControllers[i].value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _tts = ref.read(wordTtsServiceProvider);

    _passage = widget.passage;
    _sentences = List<String>.from(_passage.sentences);
    _koreanTranslations = List<String>.from(
      _passage.koreanTranslations ?? List.filled(_sentences.length, ''),
    );
    // Ensure the lists stay in sync if passage had fewer/more translations
    while (_koreanTranslations.length < _sentences.length) {
      _koreanTranslations.add('');
    }
    if (_koreanTranslations.length > _sentences.length) {
      _koreanTranslations = _koreanTranslations.sublist(0, _sentences.length);
    }
    _syncKoreanControllers();
  }

  @override
  void dispose() {
    for (final c in _koreanControllers) {
      c.dispose();
    }
    _koreanControllers.clear();
    _speechSerial++;
    final tts = _tts;
    if (tts != null) unawaited(tts.stop());
    super.dispose();
  }

  Future<void> _speakEssentialVocab(String en, String ko) async {
    final word = en.trim();
    if (word.isEmpty) return;
    final serial = ++_speechSerial;
    final tts = ref.read(wordTtsServiceProvider);
    await tts.speakEnglish(word);
    final meaning = ko.trim();
    if (meaning.isEmpty) return;
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted || serial != _speechSerial) return;
    await tts.speakKorean(meaning);
  }

  Future<void> _launchProblemType(String type) async {
    // Save current translations before leaving
    _saveTranslations();

    Widget screen;

    switch (type) {
      case '문장순서배열':
        if (_productionSentences.length < 4) {
          if (mounted) {
            final l10n = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.reorderMinSentences)));
          }
          return;
        }
        final items = ReorderQuizUtils.generateItems(_productionSentences, 5);
        screen = EnglishReorderQuizScreen(
          passage: _productionPassage,
          items: items,
        );
        break;

      case '작문배열':
        // ML Kit 등으로 만든 저장된 번역을 기준으로 작문배열 퀴즈를 구성
        final passageWithTranslations = _productionPassage.copyWith(
          koreanTranslations: _productionTranslations,
        );
        screen = EnglishWordArrangementQuizScreen(
          passage: passageWithTranslations,
          sentences: _productionSentences,
        );
        break;

      case '문장삽입형':
        if (_productionSentences.length < 5) {
          if (mounted) {
            final l10n = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.insertionMinSentences)));
          }
          return;
        }
        screen = EnglishSentenceInsertionQuizScreen(
          passage: _productionPassage,
          sentences: _productionSentences,
        );
        break;

      case '어휘력 강화':
        screen = EnglishVocabularyReinforcementScreen(
          passage: _productionPassage,
          sentences: _productionSentences,
          targetDifficulty: _analysisDifficulty,
        );
        break;

      case 'AI어휘력 강화':
        await _launchAIVocabularyReinforcement();
        return; // dialog + save handled inside

      case '주제 찾기 (한글)':
        {
          await _handleAiTypeSelection('title_ko', '주제 찾기 (한글)');
          return;
        }
      case '주제 찾기 (영어)':
        {
          await _handleAiTypeSelection('title_en', '주제 찾기 (영어)');
          return;
        }

      case '문법 오류 찾기':
        {
          final l10n = AppLocalizations.of(context)!;
          await _handleAiTypeSelection('grammar', l10n.typeGrammarErrorAi);
          return;
        }

      case '내용 일치 한글':
        {
          final l10n = AppLocalizations.of(context)!;
          await _handleAiTypeSelection('content_ko', l10n.typeContentMatchKoAi);
          return;
        }

      case '내용 일치 영문':
        {
          final l10n = AppLocalizations.of(context)!;
          await _handleAiTypeSelection('content_en', l10n.typeContentMatchEnAi);
          return;
        }

      case '종합유형':
        await _launchCompositeQuiz();
        return;

      case '어휘 변형 찾기':
        {
          final l10n = AppLocalizations.of(context)!;
          await _handleAiTypeSelection(
            'vocab_transform',
            l10n.typeVocabTransformAi,
          );
          return;
        }
      case '작문 카드':
        {
          await _handleAiTypeSelection('writing_card', '작문 카드');
          return;
        }

      default:
        return;
    }

    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _handleAppendSentences() async {
    if (_isAppending) return;
    if (_sentences.length >= PassageAppendUtils.maxSentences) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('지문은 최대 ${PassageAppendUtils.maxSentences}문장까지입니다.'),
        ),
      );
      return;
    }

    final choice = await PassageAppendSourceDialog.show(
      context,
      currentCount: _sentences.length,
    );
    if (choice == null || !mounted) return;

    setState(() => _isAppending = true);
    try {
      // 일반 OCR 선택지는 제거됨 → 항상 AI 지문 추출 (노랑 별 1개, 추출 직전 차감).
      final extracted = await PassageAiExtractCapture.extract(
        context,
        ref,
        source: choice.source,
      );
      final incoming = extracted?.passage;
      if (!mounted || incoming == null || incoming.trim().isEmpty) return;
      await _commitAppendedText(incoming, typoFixes: extracted?.typoFixes ?? const []);
    } finally {
      if (mounted) setState(() => _isAppending = false);
    }
  }

  Future<void> _commitAppendedText(
    String incoming, {
    List<PassageTypoFix> typoFixes = const [],
  }) async {
    final before = List<String>.from(_sentences);
    final result = PassageAppendUtils.append(
      existingText: _passage.text,
      incomingText: incoming,
    );
    final existingNorm = _passage.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final combinedNorm = result.combinedText
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (result.addedCount == 0 && combinedNorm == existingNorm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.truncatedCount > 0
                ? '지문은 최대 ${PassageAppendUtils.maxSentences}문장까지입니다.'
                : '추가된 문장이 없습니다.',
          ),
        ),
      );
      return;
    }

    if (result.starCost > 0) {
      final ok = await WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: result.starCost,
        actionLabel: '지문 이어붙이기 (${result.addedCount}문장)',
        requireConfirm: true,
        category: StarLedgerCategory.enAppend,
      );
      if (!ok || !mounted) return;
    }

    final changedFrom = PassageAppendUtils.firstChangedIndex(
      before,
      result.sentences,
    );
    var translations = List<String>.from(_koreanTranslations);
    if (changedFrom != null && translations.length > changedFrom) {
      translations = translations.sublist(0, changedFrom);
    }
    while (translations.length < result.sentences.length) {
      translations.add('');
    }
    if (translations.length > result.sentences.length) {
      translations = translations.sublist(0, result.sentences.length);
    }

    final banks = PassageAppendUtils.trimBanksAfterAppend(
      banks: Map<String, dynamic>.from(_passage.aiProblemBanks ?? {}),
      changedFrom: changedFrom,
    );
    // 자동 교정한 오타 기록을 이어 붙인다 (원래 → 수정).
    if (typoFixes.isNotEmpty) {
      final prev = banks[SentenceDb.typoFixesKey];
      banks[SentenceDb.typoFixesKey] = [
        if (prev is List) ...prev,
        for (final f in typoFixes) f.toJson(),
      ];
    }

    await _persistPassage(
      _passage.copyWith(
        text: result.combinedText,
        koreanTranslations: translations,
        aiProblemBanks: banks,
      ),
      savedSnack:
          '이어붙이기 ${result.addedCount}문장 · 총 ${result.totalCount}문장.'
          '${typoFixes.isEmpty ? '' : ' 오타 ${typoFixes.length}곳 자동 교정: ${PassageTypoFixUtils.summary(typoFixes)}.'}'
          '${result.truncatedCount > 0 ? ' 최대 ${PassageAppendUtils.maxSentences}문장만 남겼습니다.' : ''}'
          '${result.totalCount > PassageAppendUtils.recommendedSentences ? ' 문제 생산은 앞 ${PassageAppendUtils.recommendedSentences}문장 기준입니다. 지문 분석은 전체에 대해 할 수 있습니다.' : ' 새 문장은 지문 분석에서 이어서 채울 수 있습니다.'}',
    );
    if (!mounted) return;
    setState(() => _syncSentencesFromPassage(_passage));
  }

  void _syncSentencesFromPassage(EnglishPassage passage) {
    _passage = passage;
    _sentences = List<String>.from(passage.sentences);
    _koreanTranslations = List<String>.from(
      passage.koreanTranslations ?? List.filled(_sentences.length, ''),
    );
    while (_koreanTranslations.length < _sentences.length) {
      _koreanTranslations.add('');
    }
    if (_koreanTranslations.length > _sentences.length) {
      _koreanTranslations = _koreanTranslations.sublist(0, _sentences.length);
    }
    _syncKoreanControllers();
  }

  Future<void> _saveTranslations() async {
    final repo = ref.read(englishPassageRepositoryProvider);
    final updated = _passage.copyWith(
      koreanTranslations: List.from(_koreanTranslations),
    );
    await repo.updatePassage(updated);
    if (mounted) setState(() => _passage = _reloadPassageFromRepo());
  }

  EnglishPassage _reloadPassageFromRepo() {
    final saved = ref.read(englishPassageRepositoryProvider).loadSaved();
    return saved.firstWhere((p) => p.id == _passage.id, orElse: () => _passage);
  }

  Future<void> _persistPassage(
    EnglishPassage updated, {
    String? savedSnack,
    bool showSnack = true,
  }) async {
    final repo = ref.read(englishPassageRepositoryProvider);
    await repo.updatePassage(updated);
    if (!mounted) return;
    setState(() => _passage = _reloadPassageFromRepo());
    if (showSnack && savedSnack != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(savedSnack)));
    }
  }

  Future<bool> _confirmGenerateDialog(
    String typeLabel, {
    bool forAnalysis = false,
  }) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        final extra = !_exceedsProductionRecommend
            ? ''
            : forAnalysis
            ? '\n\n이 지문은 ${_sentences.length}문장입니다. 분석은 지문 전체에 대해 만듭니다.'
            : '\n\n$_productionWindowNote';
        return CosmicDialogShell(
          title: l10n.aiGenerateConfirmTitle,
          accentColor: Colors.amberAccent,
          maxWidth: 400,
          child: Text(
            '${l10n.aiGenerateConfirmMessage(typeLabel)}$extra',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: Colors.black87,
              ),
              child: Text(l10n.generate),
            ),
          ],
        );
      },
    );
    return yes == true;
  }

  static const _bulkAiTypeKeys = [
    'title_ko',
    'title_en',
    'writing_card',
    'grammar',
    'content_ko',
    'content_en',
    'vocab_transform',
  ];

  bool _aiTypeHasBank(String aiKey, [dynamic bank]) {
    bank ??= _passage.aiProblemBanks?[aiKey];
    // 구버전·지문이 바뀐 뱅크는 「미생성」으로 본다 (기존 데이터는 지우지 않고, 다시 만들 때 새로 쓴다).
    if (SentenceDb.sectionsForType.containsKey(aiKey) &&
        !SentenceDb.isCurrent(bank, _productionSentences)) {
      return false;
    }
    if (aiKey == 'vocab_transform') {
      return VocabTransformQuizUtils.hasBankData(bank, _productionSentences);
    }
    if (aiKey == 'grammar') {
      return GrammarQuizUtils.hasBankData(bank, _productionSentences);
    }
    return AiProblemBankUtils.hasBankData(aiKey, bank);
  }

  String _aiTypeLabel(String aiKey, AppLocalizations l10n) {
    switch (aiKey) {
      case 'title_ko':
        return '주제 찾기 (한글)';
      case 'title_en':
        return '주제 찾기 (영어)';
      case 'writing_card':
        return '작문 카드';
      case 'grammar':
        return l10n.typeGrammarErrorAi;
      case 'content_ko':
        return l10n.typeContentMatchKoAi;
      case 'content_en':
        return l10n.typeContentMatchEnAi;
      case 'vocab_transform':
        return l10n.typeVocabTransformAi;
      case 'irrelevant_sentence':
        return '무관한 문장 찾기';
      default:
        return aiKey;
    }
  }

  List<String> _pendingBulkAiTypeKeys() =>
      _bulkAiTypeKeys.where((key) => !_aiTypeHasBank(key)).toList();

  Future<void> _bulkGenerateAiProblemTypes() async {
    final l10n = AppLocalizations.of(context)!;
    _passage = _reloadPassageFromRepo();

    final pending = _pendingBulkAiTypeKeys();
    if (pending.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.aiBulkGenerateAllDone)));
      }
      return;
    }

    // 노랑 별은 AI에서 새로 받아야 하는 DB 섹션 수만큼 (내용 일치 한글/영문, 제목 한글/영문은 같은 DB를 함께 쓴다).
    final totalCost = _dbFetchYellowCost(pending);
    final typeList = pending
        .map((k) => '• ${_aiTypeLabel(k, l10n)}')
        .join('\n');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '문제 유형 생성 중',
        accentColor: Colors.amberAccent,
        maxWidth: 440,
        child: Text(
          l10n.aiBulkGenerateConfirmBody(pending.length, totalCost, typeList),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.amberAccent,
              foregroundColor: Colors.black87,
            ),
            child: Text(l10n.aiBulkGenerateButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    if (!await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: totalCost,
      actionLabel: l10n.aiBulkGenerateActionLabel,
      requireConfirm: false,
      category: StarLedgerCategory.enAiGenerate,
    )) {
      return;
    }

    if (!await _ensureCloudApiKey()) return;
    if (!mounted) return;

    var succeeded = 0;
    var failed = 0;
    final total = pending.length;
    final bulkSectionsCharged = _missingDbSections(pending);
    final progress = ValueNotifier<(int done, int total, String label)>((
      0,
      total,
      _aiTypeLabel(pending.first, l10n),
    ));

    // 일괄 생성은 유형마다 팝업을 띄우지 않고, 전체 진도 다이얼로그 하나만 유지한다.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return PopScope(
          canPop: false,
          child: ValueListenableBuilder<(int done, int total, String label)>(
            valueListenable: progress,
            builder: (_, value, __) {
              final done = value.$1;
              final tot = value.$2;
              final label = value.$3;
              final ratio = tot <= 0 ? 0.0 : (done / tot).clamp(0.0, 1.0);
              return CosmicDialogShell(
                title: l10n.aiBulkGenerateConfirmTitle,
                accentColor: Colors.amberAccent,
                maxWidth: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.aiBulkGenerateProgress(
                        done < tot ? done + 1 : tot,
                        tot,
                        label,
                      ),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        color: Colors.amberAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$done / $tot 완료',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                actions: const [],
              );
            },
          ),
        );
      },
    );

    try {
      for (var i = 0; i < pending.length; i++) {
        if (!mounted) break;
        final key = pending[i];
        final label = _aiTypeLabel(key, l10n);
        progress.value = (i, total, label);

        final ok = await _generateAiTypeByKey(key, showProgress: false);
        if (ok) {
          succeeded++;
          if (mounted) setState(() => _passage = _reloadPassageFromRepo());
        } else {
          failed++;
        }
        progress.value = (i + 1, total, label);
      }
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      progress.dispose();
    }

    // 끝내 받지 못한 DB 섹션 몫의 노랑 별은 돌려준다.
    _passage = _reloadPassageFromRepo();
    final stillMissing = bulkSectionsCharged.where((s) => !_dbHasSection(s)).length;
    if (stillMissing > 0) {
      await WalletStarGate.refundStars(
        ref,
        StarKind.yellow,
        stillMissing * StarEconomy.aiProblemTypeGenerate,
        labelKo: '일괄 생성 실패분 환급',
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.aiBulkGenerateComplete(succeeded, failed))),
    );
    setState(() {});
  }

  /// 유형별 버튼(주제·내용 일치·문법·어휘 변형·작문 카드·무관한 문장)의 공통 진입.
  /// 종합 유형과 같은 「문제 세트 만들기」 화면(유형·난이도·문항 수)을 열고, 누른 유형만 체크해 둔다.
  /// 별 규칙은 세트 만들기와 같다: 자료(문장 DB)를 처음 받을 때만 노랑 별, 이후 세트마다 하늘 별 1개(만점이면 환급).
  /// [displayTitle]은 이전 호출 형태 호환용(화면에는 유형 라벨이 쓰인다).
  Future<void> _handleAiTypeSelection(String aiKey, String displayTitle) async {
    _passage = _reloadPassageFromRepo();
    _quizBlueCharged = false;
    await _launchCompositeQuiz(only: aiKey);
  }
  Future<bool> _generateAiTypeByKey(
    String aiKey, {
    bool showProgress = true,
  }) => _generateBankFromDb(aiKey, showProgress: showProgress);
  Future<void> _confirmAndShowProblemTypeDialog() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return CosmicDialogShell(
          title: l10n.aiProblemTypeDialogTitle,
          accentColor: Colors.amberAccent,
          maxWidth: 420,
          child: Text(
            _exceedsProductionRecommend
                ? '${l10n.aiProblemTypeDialogBody}\n\n$_productionWindowNote'
                : l10n.aiProblemTypeDialogBody,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: Colors.black87,
              ),
              child: Text(l10n.selectType),
            ),
          ],
        );
      },
    );
    if (yes == true && mounted) await _showProblemTypeSelectionDialog();
  }

  bool get _hasAnyAiProblemDb {
    const keys = [
      'title',
      'grammar',
      'content_ko',
      'content_en',
      'vocab_transform',
    ];
    final banks = _passage.aiProblemBanks ?? {};
    return keys.any((k) => AiProblemBankUtils.hasBankData(k, banks[k]));
  }

  bool get _hasAnalysisDb => AiProblemBankUtils.hasBankData(
    'analysis',
    _passage.aiProblemBanks?['analysis'],
  );

  /// 문장 분석·직독직해·어휘 또는 문법·정리요약이 모두 갖춰진 경우.
  bool get _isAnalysisComplete => AnalysisDataUtils.isPassageAnalysisComplete(
    _passage,
    sentences: _sentences,
    koreanTranslations: _koreanTranslations,
  );

  /// AI DB 있음: 초록 / 없음: 노랑 (문제 유형·지문 분석 버튼 공통)
  ButtonStyle _aiDbButtonStyle(BuildContext context, bool hasDb) {
    final color = hasDb ? Colors.greenAccent : Colors.amberAccent;
    return OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color, width: hasDb ? 2.5 : scaled(context, 1.5)),
    );
  }

  Future<String?> _showAnalysisDestinationDialog() async {
    return showDialog<String>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return CosmicDialogShell(
          title: l10n.passageAnalysisUsageTitle,
          accentColor: Colors.cyanAccent,
          maxWidth: 400,
          child: Text(
            _exceedsProductionRecommend
                ? '${l10n.passageAnalysisUsageBody}\n\n이 지문은 ${_sentences.length}문장입니다. 분석·학습은 지문 전체에 대해 진행합니다. 문제 생산은 앞 ${PassageAppendUtils.recommendedSentences}문장 기준입니다.'
                : l10n.passageAnalysisUsageBody,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'memorize'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.amberAccent,
              ),
              child: Text(l10n.passageMemorization),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'learn'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black87,
              ),
              child: Text(l10n.passageLearning),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openPassageLearning({
    bool supplementInBackground = false,
    bool forceRegenerate = false,
    PassageAnalysisMode analysisMode = PassageAnalysisMode.precise,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EnglishPassageAnalysisScreen(
          passage: _passage.copyWith(text: _aiPassageText),
          sentences: _aiPassageSentences,
          koreanTranslations: _koreanTranslations,
          translationProvider: _effectiveTranslationProvider,
          analysisDifficulty: _analysisDifficulty,
          analysisMode: analysisMode,
          useCachedOnly: !supplementInBackground,
          regenerate: supplementInBackground,
          supplementMissingOnly: supplementInBackground && !forceRegenerate,
          backgroundSupplement: supplementInBackground,
          forceRegenerate: forceRegenerate,
        ),
      ),
    );
    if (mounted) setState(() => _passage = _reloadPassageFromRepo());
  }

  String _wrongItemLabel(EnglishExamWrongRecord r) {
    final q = r.question;
    final typeLabel = (q['_typeLabel'] ?? q['_compositeType'] ?? '')
        .toString()
        .trim();
    final stem = (q['question'] ?? q['prompt'] ?? '')
        .toString()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final truncated = stem.length > 48 ? '${stem.substring(0, 48)}…' : stem;
    if (typeLabel.isNotEmpty && truncated.isNotEmpty) {
      return '$typeLabel · $truncated';
    }
    if (typeLabel.isNotEmpty) return typeLabel;
    if (truncated.isNotEmpty) return truncated;
    return r.examQuestionId;
  }

  Future<void> _showPassageWrongNoteSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(englishExamWrongRepositoryProvider);
    final records = repo.loadForPassage(_passage.id);
    if (records.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.wrongNoteEmpty)));
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final sheetL10n = AppLocalizations.of(ctx)!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${sheetL10n.retryWrong} (${records.length})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.35,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: records.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Colors.white24),
                    itemBuilder: (_, i) {
                      final r = records[records.length - 1 - i];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _wrongItemLabel(r),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _retryPassageWrongAnswers();
                  },
                  icon: const Icon(Icons.replay),
                  label: Text(sheetL10n.retryWrongOnly),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openPassageLearning();
                  },
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(sheetL10n.passageLearning),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _clearPassageWrongNote();
                  },
                  icon: const Icon(
                    Icons.delete_sweep_outlined,
                    color: Colors.redAccent,
                  ),
                  label: Text(
                    sheetL10n.clearWrongNote,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _retryPassageWrongAnswers() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(englishExamWrongRepositoryProvider);
    final questions = repo.questionsForRetryForPassage(_passage.id);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.wrongNoteEmpty)));
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnglishAIQuestionScreen(
          title: l10n.retryWrongOnly,
          reviewingEnglishWrongs: true,
          passage: _productionPassage,
          questions: questions,
          questionType: 'practical_exam',
          trackWrongAnswers: true,
        ),
      ),
    );

    if (mounted) {
      ref.read(englishWrongRefreshProvider.notifier).refresh();
      setState(() {});
    }
  }

  Future<void> _clearPassageWrongNote() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(englishExamWrongRepositoryProvider);
    final count = repo.loadForPassage(_passage.id).length;
    if (count == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.wrongNoteEmpty)));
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
    ref.read(englishWrongRefreshProvider.notifier).refresh();
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.clearWrongNoteDone)));
    }
  }

  Future<void> _openPassageMemorization() async {
    if (!AnalysisDataUtils.passageHasMemorizationData(
      _passage,
      sentences: _sentences,
      koreanTranslations: _koreanTranslations,
    )) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.noMemorizationSentences)));
      }
      return;
    }

    final analyses = AnalysisDataUtils.loadNormalizedAnalyses(
      _passage,
      sentences: _sentences,
      koreanTranslations: _koreanTranslations,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnglishPassageMemorizationScreen(
          passage: _passage,
          sentences: _sentences,
          koreanTranslations: _koreanTranslations,
          sentenceAnalyses: analyses,
          analysisDifficulty: _analysisDifficulty,
          translationProvider: _effectiveTranslationProvider,
        ),
      ),
    );
    if (mounted) setState(() => _passage = _reloadPassageFromRepo());
  }

  Future<void> _handleAnalysisButton() async {
    if (_sentences.isEmpty) return;

    // 완성된 분석: 바로 진입(캐시만, 로그인·별·AI 없음) / 재분석(기존 유료 흐름).
    if (_isAnalysisComplete) {
      final choice = await showCompletedAnalysisChoiceDialog(context);
      if (!mounted || choice == null) return;
      if (choice == CompletedAnalysisChoice.enter) {
        await _openPassageLearning();
      } else if (choice == CompletedAnalysisChoice.reanalyze) {
        await _startPaidAnalysisFlow(forceRegenerate: true);
      } else if (choice == CompletedAnalysisChoice.memorize) {
        await _openPassageMemorization();
      }
      return;
    }

    // 일부만 있는 경우: 지금처럼 학습(부족분 보충) / 암기.
    if (_hasAnalysisDb) {
      final dest = await _showAnalysisDestinationDialog();
      if (!mounted || dest == null) return;
      if (dest == 'learn') {
        if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return;
        if (!mounted) return;
        final mode = await showPassageAnalysisModeDialog(context);
        if (mode == null) return;
        await _openPassageLearning(
          supplementInBackground: true,
          analysisMode: mode,
        );
      } else if (dest == 'memorize') {
        await _openPassageMemorization();
      }
      return;
    }

    await _startPaidAnalysisFlow();
  }

  /// 새 분석 또는 재분석: 로그인 확인, 별 차감 안내, 분석 방식 선택 후 AI 파이프라인.
  Future<void> _startPaidAnalysisFlow({bool forceRegenerate = false}) async {
    if (!await ensurePassageAnalysisSignedIn(context, ref: ref)) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    if (!await _confirmGenerateDialog(
      l10n.passageAnalysisPartialGenerate,
      forAnalysis: true,
    )) {
      return;
    }
    final mode = await showPassageAnalysisModeDialog(context);
    if (mode == null) return;
    if (!await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.passageFullAnalysis,
      actionLabel: l10n.passageAnalysisPartialGenerate,
      requireConfirm: true,
      category: StarLedgerCategory.enAnalyze,
    )) {
      return;
    }

    await _openPassageLearning(
      supplementInBackground: true,
      forceRegenerate: forceRegenerate,
      analysisMode: mode,
    );
  }

  // ===== AI를 이용한 새로운 문제 유형 생성 (사용자 요청: 단순 재배열/삽입이 아닌 다양한 문제) =====

  CloudAIProvider _activeCloudProvider() =>
      cloudProviderFromTranslation(_effectiveTranslationProvider);

  String? _keyFor(CloudAIProvider p) => callableCloudApiKey(ref, p);

  Future<bool> _ensureCloudApiKey([CloudAIProvider? provider]) =>
      ensureCloudApiKeyFor(context, ref, provider ?? _activeCloudProvider());

  Future<String> _generateWithProvider(
    CloudAIProvider provider,
    String apiKey,
    String prompt, {
    int maxTokens = CloudAiClient.problemGenerationMaxTokens,
    bool preferJsonObject = true,
  }) => generateCloudText(
    ref,
    provider: provider,
    prompt: prompt,
    maxTokens: maxTokens,
    preferJsonObject: preferJsonObject,
  );

  List<Map<String, dynamic>> _buildTitleQuestionsFromGoodBad(
    List<Map<String, String>> goodList,
    List<Map<String, String>> badList, {
    int count = 5,
    bool englishTitle = false,
  }) {
    if (goodList.isEmpty || badList.length < McQuestionUtils.distractorCount) {
      return [];
    }

    final rnd = Random();
    final questions = <Map<String, dynamic>>[];
    final usedGood = <String>{};
    final allPools = [...goodList, ...badList];

    for (var i = 0; i < count; i++) {
      Map<String, String> chosenGood;
      do {
        chosenGood = goodList[rnd.nextInt(goodList.length)];
      } while (usedGood.contains(chosenGood['title']) &&
          usedGood.length < goodList.length);
      usedGood.add(chosenGood['title']!);

      final built = McQuestionUtils.buildFiveChoices(
        correct: chosenGood['title']!,
        distractorPool: badList.map((b) => b['title'] ?? ''),
        random: rnd,
      );
      if (built == null) continue;

      final entry = <String, dynamic>{
        'question': englishTitle
            ? 'Which of the following is the most appropriate title for the passage?'
            : '지문의 가장 적절한 제목은?',
        'options': built.options,
        'correctIndex': built.correctIndex,
        'explanation':
            chosenGood['reason'] ??
            (englishTitle
                ? 'This title best reflects the main idea of the passage.'
                : '지문의 주제와 핵심을 가장 잘 나타내는 제목입니다.'),
      };
      if (englishTitle) {
        entry['optionTranslations'] = EnglishOptionTranslationUtils.forOptions(
          built.options,
          allPools,
        );
      }
      questions.add(entry);
    }
    return questions;
  }

  List<Map<String, dynamic>> _titleQuestionsFromBank(
    String bankKey,
    dynamic bank,
  ) {
    if (bank is! Map) return [];

    final good = (bank['good'] as List? ?? [])
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
    final bad = (bank['bad'] as List? ?? [])
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
    if (good.isNotEmpty && bad.length >= McQuestionUtils.distractorCount) {
      return _buildTitleQuestionsFromGoodBad(
        good,
        bad,
        englishTitle: bankKey == 'title_en',
      );
    }

    return McQuestionUtils.normalizeQuestions(
      AiProblemBankUtils.questionsFromBank(bank),
    );
  }

  // ───────────── 문장 DB (2단계): 지문당 한 번 받아 캐시 ─────────────
  //
  // AI는 문장 단위 DB(섹션)만 주고, 문제·보기·정답 위치는 앱이 만든다.
  // 별 정책: 노랑 별은 DB 섹션을 AI에서 처음 받아올 때만(섹션당 [StarEconomy.aiProblemTypeGenerate]),
  // 이미 받은 DB로 다시 만들거나 푸는 세트는 하늘 별 [StarEconomy.englishAiSetBlueCost]개(만점이면 환급).

  /// 지금 열려는 세트를 하늘 별로 이미 냈는지 (EnglishAIQuestionScreen.examStarCharged → 만점 환급).
  bool _quizBlueCharged = false;

  ProblemDifficulty get _dbDifficulty =>
      SentenceDbMaterializer.difficultyFromBandName(_analysisDifficulty.name);

  Map<String, dynamic>? _currentDb() =>
      SentenceDb.currentDb(_passage.aiProblemBanks, _productionSentences);

  bool _dbHasSection(String section) =>
      SentenceDb.hasSection(_currentDb(), section);

  /// 이 유형을 만들려면 AI에서 DB 섹션을 새로 받아야 하나? (이미 받았으면 false)
  bool _aiTypeNeedsDbFetch(String aiKey) {
    final need = SentenceDb.sectionsForType[aiKey] ?? const <String>[];
    return need.any((s) => !_dbHasSection(s));
  }

  /// [keys] 유형들을 만들려고 새로 받아야 하는 DB 섹션 (섹션 1개 = AI 호출 1번).
  Set<String> _missingDbSections(Iterable<String> keys) => {
    for (final k in keys)
      for (final s in SentenceDb.sectionsForType[k] ?? const <String>[])
        if (!_dbHasSection(s)) s,
  };

  int _dbFetchYellowCost(Iterable<String> keys) =>
      _missingDbSections(keys).length * StarEconomy.aiProblemTypeGenerate;

  /// 하늘 별 1세트 비용을 내고 [_quizBlueCharged]를 켠다.
  Future<bool> _spendBlueForSet(String displayTitle) async {
    final ok = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.englishAiSetBlueCost,
      actionLabel: '$displayTitle 문제 세트 (만점이면 환급)',
      kind: StarKind.blue,
      requireConfirm: true,
      category: StarLedgerCategory.enExam,
    );
    _quizBlueCharged = ok;
    return ok;
  }

  /// 개발자 진단 로그(관리자 계정만): 프롬프트·응답 크기, JSON 끝 모양, 검증 요약, 응답 본문.
  void _logDbFetch(
    String section,
    String prompt,
    String raw,
    Map<String, dynamic>? json,
    List<String> sentences,
    Map<String, dynamic>? db,
    int attempt, {
    String range = '',
  }) {
    final t = raw.trimRight();
    ServerAiProxy.developerLog(
      '문장DB[$section$range] 프롬프트=${prompt.length}자(≈${(prompt.length / 3.5).round()}토큰) '
      '응답=${raw.length}자(≈${(raw.length / 3.5).round()}토큰, 요청 maxTokens=${CloudAiClient.problemGenerationMaxTokens}) '
      '끝문자="${t.isEmpty ? '' : t.substring(t.length - 1)}" 닫힘=${t.endsWith('}')} '
      '${SentenceDbFetch.diagnose(section, json, sentences, db: db)}',
      attempt: attempt,
    );
    for (final line in SentenceDbFetch.diagnoseDetail(section, json, sentences).take(60)) {
      ServerAiProxy.developerLog('  ↳ $line', attempt: attempt);
    }
    for (var i = 0; i < raw.length; i += 700) {
      ServerAiProxy.developerLog(
        'raw[$section]#${i ~/ 700} ${raw.substring(i, i + 700 > raw.length ? raw.length : i + 700).replaceAll('\n', ' ')}',
      );
    }
  }

  /// DB 섹션 하나를 확보한다. 이미 저장돼 있으면 AI 호출 없이 true.
  Future<bool> _ensureDbSection(
    String section, {
    bool showProgress = true,
  }) async {
    _passage = _reloadPassageFromRepo();
    if (_dbHasSection(section)) return true;
    final sentences = _productionSentences;
    if (sentences.isEmpty) return false;

    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return false;
    final apiKey = _keyFor(provider)!;
    final hintName = WritingCardQuizUtils.hintLanguageName(
      Localizations.localeOf(context).languageCode,
    );
    final db = _currentDb();

    setState(() => _isTranslating = true);
    try {
      final parsed = await AiRequestRunner.runWithProgress<Map<String, dynamic>>(
        context: context,
        taskTitle: 'AI 분석 중',
        maxAttempts: 1,
        showProgress: showProgress,
        onStep: (step) async {
          // 긴 지문은 5문장 안팎의 묶음으로 나눠 한 묶음씩 요청한다 (청크 안에서 최대 2번 시도).
          final ranges = SentenceDbFetch.ranges(section, sentences.length);
          final parts = <Map<String, dynamic>>[];
          for (final (s, e) in ranges) {
            Map<String, dynamic>? best;
            String? feedback;
            Object? lastError;
            // 1·2차: 지금 고른 AI(GPT). 그래도 쓸 만한 항목이 없으면 3차로 이미 설정된 서버 xAI(Grok) 한 번.
            final canFallbackToGrok = provider != CloudAIProvider.grok;
            final maxA = canFallbackToGrok ? 3 : 2;
            for (var a = 1; a <= maxA; a++) {
              if (a == 3 && best != null) break;
              final useProvider = a == 3 ? CloudAIProvider.grok : provider;
              final prompt = SentenceDbFetch.promptRange(
                section,
                sentences,
                s,
                e,
                db: db,
                hintLanguageName: hintName,
                feedback: feedback,
              );
              final String raw;
              try {
                raw = await _generateWithProvider(
                  useProvider,
                  useProvider == provider ? apiKey : '',
                  prompt,
                  maxTokens: 6144,
                );
              } catch (err) {
                lastError = err;
                ServerAiProxy.developerLog(
                  '문장DB[$section] ${useProvider.name} 호출 실패 → ${a < maxA ? '다시 시도' : '포기'}: $err',
                  attempt: a,
                );
                continue;
              }
              final json = EnglishAiJsonUtils.object(raw);
              final p = SentenceDbFetch.parseRange(
                section,
                json,
                sentences,
                s,
                e,
                db: db,
              );
              _logDbFetch(
                section,
                prompt,
                raw,
                json,
                sentences.sublist(s, e),
                db,
                a,
                range: '${s + 1}-$e',
              );
              final kept = (p?['kept'] as num?)?.toInt() ?? 0;
              final bestKept = (best?['kept'] as num?)?.toInt() ?? 0;
              if (p != null && kept > bestKept) best = p;
              // 문장 수에 비해 너무 적게 돌려줬으면 한 번 더 요청한다.
              final enough = best != null &&
                  (section != SentenceDb.secGrammar ||
                      (best['kept'] as num) >= ((e - s) / 2).ceil());
              if (enough) break;
              feedback = best == null
                  ? '※ 앞선 응답은 검증을 통과한 항목이 하나도 없었습니다. 위 규칙대로 문장마다 빠짐없이 다시 작성하세요.'
                  : '※ 앞선 응답은 항목이 너무 적었습니다(통과 $kept개). 문장마다 하나 이상 빠짐없이 다시 작성하세요.';
            }
            if (best != null) {
              parts.add(best);
            } else if (lastError != null && ranges.length == 1) {
              throw lastError;
            }
          }
          final merged = SentenceDbFetch.merge(section, parts);
          final ok = merged != null;
          return AiRequestStepResult<Map<String, dynamic>>(
            value: merged ?? const <String, dynamic>{},
            isComplete: ok,
            shouldRetry: false,
            gaps: [
              AiRequestGap(label: '문장 DB', current: ok ? 1 : 0, target: 1),
            ],
            statusMessage: ok
                ? '문장 DB 확인 완료 (통과 ${merged['kept']}개, 제외 ${merged['rejected']}개)'
                : '검증을 통과한 항목이 부족합니다',
          );
        },
      );      if (parsed == null || parsed.isEmpty) {
        throw Exception('AI가 쓸 수 있는 문장 데이터를 주지 못했습니다.');
      }
      _passage = _reloadPassageFromRepo();
      final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
      final existing = banks[SentenceDb.bankKey] is Map
          ? Map<String, dynamic>.from(banks[SentenceDb.bankKey] as Map)
          : null;
      banks[SentenceDb.bankKey] = SentenceDb.withSection(
        existing,
        sentences,
        section,
        parsed,
      );
      await _persistPassage(
        _passage.copyWith(aiProblemBanks: banks),
        showSnack: false,
      );
      return true;
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: '문장 DB 생성',
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  /// 유형 키 하나의 뱅크를 문장 DB에서 조립해 저장한다 (필요한 DB 섹션이 없을 때만 AI 호출).
  Future<bool> _generateBankFromDb(
    String aiKey, {
    bool showProgress = true,
  }) async {
    final key = aiKey == 'title' ? 'title_ko' : aiKey;
    final sentences = _productionSentences;
    if (sentences.isEmpty) return false;
    for (final section in SentenceDb.sectionsForType[key] ?? const <String>[]) {
      if (!await _ensureDbSection(section, showProgress: showProgress)) {
        return false;
      }
    }
    _passage = _reloadPassageFromRepo();
    final db = _currentDb();
    if (db == null) return false;
    final bank = SentenceDbMaterializer.bank(
      key,
      db,
      sentences,
      difficulty: _dbDifficulty,
      seed: DateTime.now().microsecondsSinceEpoch & 0x3fffffff,
    );
    if (bank == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_aiTypeLabel(key, AppLocalizations.of(context)!)}: 이 지문에서 만들 수 있는 문제가 부족합니다.',
            ),
          ),
        );
      }
      return false;
    }
    final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
    banks[key] = bank;
    await _persistPassage(
      _passage.copyWith(aiProblemBanks: banks),
      showSnack: false,
    );
    return true;
  }

  Map<String, List<Map<String, String>>> _parseTitleBulk(String raw) {
    try {
      final dec = EnglishAiJsonUtils.object(raw);
      if (dec != null) {
        final good = EnglishAiJsonUtils.mapList(dec['good']).map((m) {
          return {
            'title': m['title'].toString(),
            'reason': m['reason'].toString(),
            'translation': (m['translation'] ?? '').toString(),
          };
        }).toList();
        final bad = EnglishAiJsonUtils.mapList(dec['bad']).map((m) {
          return {
            'title': m['title'].toString(),
            'reason': m['reason'].toString(),
            'translation': (m['translation'] ?? '').toString(),
          };
        }).toList();
        return {'good': good, 'bad': bad};
      }
    } catch (_) {}
    return {'good': [], 'bad': []};
  }


  List<Map<String, dynamic>> _writingCardQuestionsFromBank(dynamic bank) {
    final raw = bank is List
        ? bank
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
        : AiProblemBankUtils.questionsFromBank(bank);
    return WritingCardQuizUtils.normalizeItems(raw);
  }

  List<Map<String, dynamic>> _parseWritingCardItems(String raw) {
    try {
      final decoded = EnglishAiJsonUtils.object(raw);
      if (decoded == null) return [];
      return [
        for (final it in WritingCardQuizUtils.normalizeItems(EnglishAiJsonUtils.mapList(decoded['items'])))
          if (WritingCardQuizUtils.validatePhraseItem(it) case final ok?) ok,
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveGrammarToDb(
    List<int> selectedIndices,
    List<Map<String, dynamic>> pool,
    List<Map<String, dynamic>> questions,
  ) async {
    final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
    banks['grammar'] = {
      'selectedIndices': selectedIndices,
      'pool': pool,
      'questions': questions,
    };
    await _persistPassage(
      _passage.copyWith(aiProblemBanks: banks),
      showSnack: false,
    );
  }

  Future<void> _saveVocabTransformToDb(
    List<Map<String, dynamic>> sentenceVariants,
    List<Map<String, dynamic>> questions,
  ) async {
    final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
    banks['vocab_transform'] = {
      'sentenceVariants': sentenceVariants,
      'questions': questions,
    };
    await _persistPassage(
      _passage.copyWith(aiProblemBanks: banks),
      showSnack: false,
    );
  }

  Future<void> _launchAIVocabularyReinforcement() async {
    if (_sentences.isEmpty) return;

    if (!await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.aiVocabExtract,
      actionLabel: 'AI 어휘력 강화',
      requireConfirm: true,
      category: StarLedgerCategory.enVocab,
    )) {
      return;
    }

    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    setState(() => _isTranslating = true);

    final debugKey = apiKey;
    print(
      'DEBUG Flutter Production - AI Vocab ${provider.name} call, key ends with ...${debugKey.length > 4 ? debugKey.substring(debugKey.length - 4) : "???"}',
    );

    try {
      final fullText = _productionText;
      final levelStr = analysisDifficultyLabel(_analysisDifficulty);

      final prompt =
          '''
${passageAnalysisDifficultyBlock(_analysisDifficulty)}

다음 영어 지문 전체를 분석하여 "$levelStr" 수준 학습자에게 적합하고 실용적인 단어 10~15개를 추출하세요.

각 단어에 대해 다음 정보를 한국어로 제공하세요:
- word: 영어 단어 (기본형)
- meaning: 난이도에 맞는 쉬운 한국어 뜻 (위 [설명 방식] 준수)
- synonyms: 유의어 배열 (0~2개). 각 항목은 "word"와 "meaning" 포함
- antonyms: 반의어 배열 (0~2개). 각 항목은 "word"와 "meaning" 포함 (없으면 빈 배열)

반드시 순수 JSON만 출력하세요. 추가 설명, 마크다운, 코드 블록 금지.

형식:
{"vocab":[
{"word":"beautiful","meaning":"아름다운","synonyms":[{"word":"pretty","meaning":"예쁜"}],"antonyms":[{"word":"ugly","meaning":"추한"}]}
]}

지문:
$fullText
''';

      final raw = await _generateWithProvider(provider, apiKey, prompt);
      final vocabList = _parseAIVocab(raw);

      if (vocabList.isEmpty)
        throw Exception('AI가 수준에 맞는 단어를 추출하지 못했습니다. (재시도 또는 다른 제공자 사용)');

      if (mounted) {
        await _showAIVocabSelectionDialog(vocabList);
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: 'AI 어휘 추출',
        );
      }
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  // AI 어휘 선택 다이얼로그:
  // - 필수 어휘 / 유의어 / 반의어 각각 별도 박스로 같은 행(수평 나열) 배치
  // - 각각의 어휘(필수/개별 유의/개별 반의) 선택 가능
  // - 저장 후: 지문생산 복귀 vs 생성 단어장 이동 선택 팝업
  Future<void> _showAIVocabSelectionDialog(
    List<Map<String, dynamic>> vocabItems,
  ) async {
    final selectedMains = <int>{};
    final selectedRelated =
        <String>{}; // lowercase 'word' for chosen syns and ants
    final l10n = AppLocalizations.of(context)!;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(
              l10n.aiVocabSelectTitle(
                _difficultyLabel(l10n, _analysisDifficulty),
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              height:
                  480, // horizontal three-box layout needs a bit more per-row height
              child: ListView.builder(
                itemCount: vocabItems.length,
                itemBuilder: (context, index) {
                  final item = vocabItems[index];
                  final isMainSelected = selectedMains.contains(index);
                  final syns = (item['synonyms'] as List? ?? <dynamic>[])
                      .cast<Map<String, dynamic>>();
                  final ants = (item['antonyms'] as List? ?? <dynamic>[])
                      .cast<Map<String, dynamic>>();

                  // Horizontal three-box layout: 필수 어휘 | 유의어 | 반의어 (같은 행에 나열)
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // === 필수 어휘 박스 (개별 선택 가능) ===
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () {
                              final en = (item['word'] as String? ?? '').trim();
                              final ko = (item['meaning'] as String? ?? '')
                                  .trim();
                              unawaited(_speakEssentialVocab(en, ko));
                              setStateDialog(() {
                                if (isMainSelected) {
                                  selectedMains.remove(index);
                                } else {
                                  selectedMains.add(index);
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isMainSelected
                                    ? Colors.green.withValues(alpha: 0.12)
                                    : Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isMainSelected
                                      ? Colors.greenAccent
                                      : Colors.white24,
                                  width: isMainSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.essentialVocab,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white54,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['word'] as String,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['meaning'] as String? ?? '',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (isMainSelected)
                                    const Align(
                                      alignment: Alignment.topRight,
                                      child: Icon(
                                        Icons.check_circle,
                                        color: Colors.greenAccent,
                                        size: 16,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 6),

                        // === 유의어 박스 ===
                        Expanded(
                          flex: 3,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.02),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.lightGreenAccent.withValues(
                                  alpha: 0.3,
                                ),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.synonymLabel,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.lightGreenAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (syns.isEmpty)
                                  Text(
                                    l10n.noneLabel,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white38,
                                    ),
                                  )
                                else
                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: syns.map((s) {
                                      final sw = (s['word'] as String? ?? '')
                                          .trim();
                                      final sm = (s['meaning'] as String? ?? '')
                                          .trim();
                                      final key = sw.toLowerCase();
                                      final isSel = selectedRelated.contains(
                                        key,
                                      );
                                      return GestureDetector(
                                        onTap: () {
                                          setStateDialog(() {
                                            if (isSel) {
                                              selectedRelated.remove(key);
                                            } else {
                                              selectedRelated.add(key);
                                              // 개별 선택 가능하므로 main 자동 추가 제거
                                            }
                                          });
                                        },
                                        child: _buildLargerVocabChip(
                                          sw,
                                          sm.isNotEmpty ? sm : null,
                                          true,
                                          isSel,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 6),

                        // === 반의어 박스 ===
                        Expanded(
                          flex: 3,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.02),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.orangeAccent.withValues(
                                  alpha: 0.3,
                                ),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.antonymLabel,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.orangeAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (ants.isEmpty)
                                  Text(
                                    l10n.noneLabel,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white38,
                                    ),
                                  )
                                else
                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: ants.map((a) {
                                      final aw = (a['word'] as String? ?? '')
                                          .trim();
                                      final am = (a['meaning'] as String? ?? '')
                                          .trim();
                                      final key = aw.toLowerCase();
                                      final isSel = selectedRelated.contains(
                                        key,
                                      );
                                      return GestureDetector(
                                        onTap: () {
                                          setStateDialog(() {
                                            if (isSel) {
                                              selectedRelated.remove(key);
                                            } else {
                                              selectedRelated.add(key);
                                            }
                                          });
                                        },
                                        child: _buildLargerVocabChip(
                                          aw,
                                          am.isNotEmpty ? am : null,
                                          false,
                                          isSel,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: (selectedMains.isEmpty && selectedRelated.isEmpty)
                    ? null
                    : () async {
                        Navigator.pop(ctx);
                        final themeId = await _saveSelectedAIVocab(
                          vocabItems,
                          selectedMains,
                          selectedRelated,
                        );
                        if (themeId != null && mounted) {
                          final goToWordbook = await showDialog<bool>(
                            context: context,
                            builder: (c) {
                              final dialogL10n = AppLocalizations.of(c)!;
                              return AlertDialog(
                                title: Text(
                                  dialogL10n.aiVocabSaveCompleteTitle,
                                ),
                                content: Text(
                                  dialogL10n.aiVocabSaveCompleteMessage,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: Text(
                                      dialogL10n.backToPassageProduction,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    child: Text(
                                      dialogL10n.goToGeneratedWordbook,
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                          if (goToWordbook == true) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    WordQuizScreen(themeId: themeId, count: 10),
                              ),
                            );
                          }
                          // else: stay in production (do nothing)
                        }
                      },
                child: Text(
                  l10n.saveWithCounts(
                    selectedMains.length,
                    selectedRelated.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Larger, individually selectable chip for synonyms / antonyms in AI vocab dialog.
  // Tapping toggles inclusion for saving. Larger font/padding as requested.
  Widget _buildLargerVocabChip(
    String en,
    String? ko,
    bool isSyn,
    bool isSelected,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? (isSyn
                  ? Colors.green.withValues(alpha: 0.25)
                  : Colors.orange.withValues(alpha: 0.25))
            : (isSyn
                  ? Colors.green.withValues(alpha: 0.12)
                  : Colors.orange.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isSelected
              ? (isSyn ? Colors.greenAccent : Colors.orangeAccent)
              : (isSyn ? Colors.greenAccent : Colors.orangeAccent).withValues(
                  alpha: 0.6,
                ),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            en,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.white70,
            ),
          ),
          if (ko != null && ko.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              '($ko)',
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white70 : Colors.white54,
              ),
            ),
          ],
          if (isSelected) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.check,
              size: 16,
              color: isSyn ? Colors.greenAccent : Colors.orangeAccent,
            ),
          ],
        ],
      ),
    );
  }

  bool _canBuildCompositeQuiz(AppLocalizations l10n) =>
      _productionSentences.isNotEmpty;

  static const _builderAiKeys = [
    'title_ko',
    'title_en',
    'content_ko',
    'content_en',
    'grammar',
    'vocab_transform',
    'writing_card',
    'irrelevant_sentence',
  ];

  /// 문제 세트 만들기 (종합 유형). 유형 체크 + 유형별 난이도 + 유형별 문항 수.
  /// 고른 유형 중 자료(문장 DB)가 없는 것만 AI에서 받는다(노랑 별, 처음 한 번). 이후엔 저장본으로 만들고 세트마다 하늘 별 1개(만점 환급).
  Future<void> _launchCompositeQuiz({String? only}) async {
    _saveTranslations();
    _passage = _reloadPassageFromRepo();
    final l10n = AppLocalizations.of(context)!;
    final sentences = _productionSentences;
    if (sentences.isEmpty) return;

    ProblemSetRow aiRow(String key) {
      String? why;
      if (key == 'irrelevant_sentence' &&
          sentences.length < IrrelevantQuizBuilder.minSentences) {
        why = '3문장 이상 필요';
      }
      return ProblemSetRow(
        id: key,
        label: _aiTypeLabel(key, l10n),
        needsFetch: _aiTypeNeedsDbFetch(key),
        supportsDifficulty:
            key == 'content_ko' ||
            key == 'content_en' ||
            key == 'grammar' ||
            key == 'vocab_transform' ||
            key == 'irrelevant_sentence',
        maxCount: key == 'writing_card' ? 8 : 10,
        exclusive: key == 'writing_card',
        disabledReason: why,
      );
    }

    final rows = <ProblemSetRow>[
      for (final k in _builderAiKeys) aiRow(k),
      ProblemSetRow(
        id: 'reorder',
        label: l10n.typeReorder,
        isAi: false,
        maxCount: 8,
        disabledReason: sentences.length >= 4 ? null : '4문장 이상 필요',
      ),
      ProblemSetRow(
        id: 'insertion',
        label: l10n.typeInsertion,
        isAi: false,
        maxCount: 8,
        disabledReason: sentences.length >= 5 ? null : '5문장 이상 필요',
      ),
    ];

    final selection = await showProblemSetBuilderDialog(
      context: context,
      rows: rows,
      yellowCostFor: (ids) =>
          _dbFetchYellowCost(ids.where((id) => _builderAiKeys.contains(id))),
      defaultDifficulty: _dbDifficulty,
      initiallyChecked: only == null ? const {} : {only},
    );
    if (selection == null || selection.isEmpty || !mounted) return;

    _quizBlueCharged = false;
    final aiKeys = [
      for (final e in selection.entries)
        if (_builderAiKeys.contains(e.id)) e.id,
    ];

    // 1) 자료가 없는 유형만 AI에서 받는다 (섹션당 노랑 별, 실패하면 환급).
    var fetchedNow = false;
    final missing = _missingDbSections(aiKeys);
    if (missing.isNotEmpty) {
      final yellow = missing.length * StarEconomy.aiProblemTypeGenerate;
      if (!await WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: yellow,
        actionLabel: '문제 세트 · 새 지문 자료 받기 (처음 한 번, 이후 세트는 하늘 별)',
        requireConfirm: true,
        category: StarLedgerCategory.enAiGenerate,
      )) {
        return;
      }
      fetchedNow = true;
      for (final sec in missing) {
        if (!mounted) return;
        await _ensureDbSection(sec);
      }
      _passage = _reloadPassageFromRepo();
      final stillMissing = missing.where((s) => !_dbHasSection(s)).length;
      if (stillMissing > 0) {
        await WalletStarGate.refundStars(
          ref,
          StarKind.yellow,
          stillMissing * StarEconomy.aiProblemTypeGenerate,
          labelKo: '문제 세트 자료 받기 실패분 환급',
        );
      }
      if (!mounted) return;
    }

    // 2) 저장된 자료로 유형별 문제를 만든다 (난이도·문항 수 반영).
    final db = _currentDb();
    final entries = <ProblemSetEntry>[];
    final skipped = <String>[];
    for (final e in selection.entries) {
      final isAi = _builderAiKeys.contains(e.id);
      if (isAi && _aiTypeNeedsDbFetch(e.id)) {
        skipped.add('${_aiTypeLabel(e.id, l10n)}(자료 못 받음)');
      } else {
        entries.add(e);
      }
    }
    final banksNew = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
    var banksChanged = false;
    final rnd = Random();
    final picked = <Map<String, dynamic>>[];
    List<Map<String, dynamic>>? writingItems;
    var qi = 0;

    for (final e in entries) {
      var pool = <Map<String, dynamic>>[];
      final label = _aiTypeLabel(e.id, l10n);
      final seed = rnd.nextInt(0x3fffffff);
      switch (e.id) {
        case 'reorder':
          pool = ReorderQuizUtils.generateCompositeMaps(sentences, maxCount: 8);
        case 'insertion':
          pool = InsertionQuizUtils.generateCompositeMaps(sentences, maxCount: 8);
        case 'irrelevant_sentence':
          final u = SentenceDb.section(db, SentenceDb.secUnrelated);
          if (u != null) {
            final qs = IrrelevantQuizBuilder.build(
              sentences,
              u,
              difficulty: e.difficulty,
              count: e.count,
              seed: seed,
            );
            pool = [
              for (final q in qs)
                {
                  ...Map<String, dynamic>.from(q),
                  '_compositeType': 'irrelevant_sentence',
                  '_typeLabel': label,
                },
            ];
          }
        default:
          if (db == null) break;
          final bank = SentenceDbMaterializer.bank(
            e.id,
            db,
            sentences,
            difficulty: e.difficulty,
            seed: seed,
          );
          if (bank == null) break;
          if (!_aiTypeHasBank(e.id)) {
            banksNew[e.id] = bank;
            banksChanged = true;
          }
          switch (e.id) {
            case 'writing_card':
              writingItems = _writingCardQuestionsFromBank(bank);
            case 'title_ko':
            case 'title_en':
              pool = [
                for (final q in _titleQuestionsFromBank(e.id, bank))
                  {
                    ...Map<String, dynamic>.from(q),
                    '_compositeType': e.id,
                    '_typeLabel': label,
                  },
              ];
            case 'content_ko':
            case 'content_en':
              pool = [
                for (final q in McQuestionUtils.normalizeQuestions(
                  AiProblemBankUtils.questionsFromBank(bank),
                ))
                  {
                    ...Map<String, dynamic>.from(q),
                    '_compositeType': e.id,
                    '_typeLabel': label,
                  },
              ];
            case 'grammar':
              // 일반: (A)(B)(C) 자리별 고르기, 고난도: 틀린 밑줄 개수/조합. 재료가 모자라면 예전 방식으로.
              final gSec = SentenceDb.section(db, SentenceDb.secGrammar);
              if (ChoiceQuizBuilder.canBuild(
                ChoiceQuizBuilder.grammar,
                sentences,
                gSec,
                e.difficulty,
              )) {
                pool = [
                  for (final q in ChoiceQuizBuilder.build(
                    kind: ChoiceQuizBuilder.grammar,
                    sentences: sentences,
                    section: gSec,
                    difficulty: e.difficulty,
                    count: e.count,
                    seed: seed,
                  ))
                    {...q, '_compositeType': 'grammar', '_typeLabel': label},
                ];
                break;
              }
              pool = GrammarQuizUtils.generateCompositeMaps(
                sentences,
                bank,
                maxCount: 12,
              );
              final d = PassageCorrectionQuizUtils.buildFromGrammarPool(
                sentences,
                GrammarQuizUtils.poolFromBank(bank),
              );
              if (d != null) pool.add(d);
            case 'vocab_transform':
              final vSec = SentenceDb.section(db, SentenceDb.secVocab);
              if (ChoiceQuizBuilder.canBuild(
                ChoiceQuizBuilder.vocab,
                sentences,
                vSec,
                e.difficulty,
              )) {
                pool = [
                  for (final q in ChoiceQuizBuilder.build(
                    kind: ChoiceQuizBuilder.vocab,
                    sentences: sentences,
                    section: vSec,
                    difficulty: e.difficulty,
                    count: e.count,
                    seed: seed,
                  ))
                    {...q, '_compositeType': 'vocab_transform', '_typeLabel': label},
                ];
                break;
              }
              pool = VocabTransformQuizUtils.generateCompositeMaps(
                sentences,
                bank,
                maxCount: 12,
              );
              final d = PassageCorrectionQuizUtils.buildFromVocabBank(
                sentences,
                bank,
              );
              if (d != null) pool.add(d);
          }
      }
      if (e.id == 'writing_card') {
        if (writingItems == null || writingItems.isEmpty) {
          skipped.add('$label(만들 수 없음)');
        }
        continue;
      }
      if (pool.isEmpty) {
        skipped.add('$label(만들 수 없음)');
        continue;
      }
      pool.shuffle(rnd);
      for (final q0 in pool.take(e.count)) {
        final q = Map<String, dynamic>.from(q0);
        final type = (q['_compositeType'] ?? e.id).toString();
        q['_typeLabel'] ??= label;
        q['_passageId'] ??= _passage.id;
        q['_passageTitle'] ??= _passage.title;
        q['_examQuestionId'] ??= '${_passage.id}_set_${qi++}_$type';
        q['_passageSnapshot'] ??= {
          'id': _passage.id,
          'title': _passage.title,
          'text': _productionText,
          'level': _passage.level,
          if (_productionTranslations.any((t) => t.trim().isNotEmpty))
            'koreanTranslations': _productionTranslations,
        };
        picked.add(q);
      }
    }

    if (banksChanged) {
      await _persistPassage(
        _passage.copyWith(aiProblemBanks: banksNew),
        showSnack: false,
      );
      _passage = _reloadPassageFromRepo();
    }
    if (!mounted) return;
    if (skipped.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('빠진 유형: ${skipped.join(', ')}')),
      );
    }
    final isWritingOnly = writingItems != null && picked.isEmpty;
    final writingCount = selection.entries
        .where((e) => e.id == 'writing_card')
        .fold<int>(0, (a, e) => a + e.count);
    if (picked.isEmpty && !isWritingOnly) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.noProblemsForSelectedTypes)));
      }
      return;
    }

    // 3) 하늘 별 1개 (이번에 자료를 새로 받았다면 이 첫 세트는 무료). 만점이면 환급.
    if (!fetchedNow) {
      if (!await _spendBlueForSet('영어 AI')) return;
    } else {
      _quizBlueCharged = false;
    }
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => isWritingOnly
            ? EnglishAIQuestionScreen(
                title: '작문 카드',
                passage: _productionPassage,
                questions: writingItems!.take(writingCount).toList(),
                questionType: 'writing_card',
                examStarCharged: _quizBlueCharged,
              )
            : EnglishAIQuestionScreen(
                title: '문제 세트',
                passage: _productionPassage,
                questions: picked.length > 1 && entries.length > 1
                    ? (picked..shuffle(rnd))
                    : picked,
                questionType: 'composite',
                trackWrongAnswers: true,
                examStarCharged: _quizBlueCharged,
              ),
      ),
    );
    _quizBlueCharged = false;

    if (mounted) {
      ref.read(englishWrongRefreshProvider.notifier).refresh();
      setState(() {});
    }
  }

  /// 문제 유형 선택 다이얼로그 (사용자 요청 1,3).
  /// 버튼 누르면 모든 유형이 한 눈에 (다이얼로그). 슬라이드/스크롤 없이 glance 가능.
  /// AI 유형: DB(a iProblemBanks) 있으면 초록 테두리, 없으면 노란색 테두리.
  /// DB 편집 모드 스위치: 켜면 데이터 있는 AI 유형 탭 시 수정/추가생성 편집 화면으로 이동.
  Future<void> _showProblemTypeSelectionDialog() async {
    final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});

    bool hasData(String key) => _aiTypeHasBank(key, banks[key]);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final dialogL10n = AppLocalizations.of(context)!;
          // 로컬 복사로 스위치 즉시 반영 (부모 _dbEditMode 는 닫힐 때 동기화하거나 바로 사용)
          bool localEdit = _dbEditMode;

          Widget typeCard(
            String title,
            String desc,
            String? aiKey,
            VoidCallback onLaunch,
          ) {
            final has = aiKey != null ? hasData(aiKey) : false;
            final borderColor = aiKey == null
                ? Colors.tealAccent.withValues(alpha: 0.3)
                : (has ? Colors.greenAccent : Colors.amberAccent);
            final borderWidth = aiKey != null && has ? 2.5 : 1.0;

            return InkWell(
              onTap: () {
                Navigator.pop(ctx);
                if (aiKey != null &&
                    localEdit &&
                    has &&
                    aiKey != 'irrelevant_sentence') {
                  _confirmAndOpenAiDbEdit(aiKey, title);
                } else if (aiKey != null) {
                  _handleAiTypeSelection(aiKey, title);
                } else {
                  onLaunch();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor, width: borderWidth),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title +
                                (aiKey != null && has
                                    ? dialogL10n.statusDbSuffix
                                    : (aiKey != null
                                          ? dialogL10n.statusNotGeneratedSuffix
                                          : '')),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (aiKey != null)
                          Icon(
                            has
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: has
                                ? Colors.greenAccent
                                : Colors.amberAccent,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return CosmicDialogShell(
            title: dialogL10n.problemTypeSelectTitle,
            accentColor: Colors.amberAccent,
            maxHeight: 560,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 편집 모드 토글 (요청 3)
                  SwitchListTile(
                    title: Text(
                      dialogL10n.dbEditModeTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(dialogL10n.dbEditModeSubtitle),
                    value: localEdit,
                    onChanged: (v) {
                      setDialogState(() => localEdit = v);
                      // 부모 상태도 즉시 반영 (sidebar 등에서 사용)
                      if (mounted) {
                        setState(() => _dbEditMode = v);
                      }
                    },
                    activeColor: Colors.greenAccent,
                  ),
                  const Divider(),
                  InkWell(
                    onTap: _canBuildCompositeQuiz(dialogL10n)
                        ? () {
                            Navigator.pop(ctx);
                            _launchCompositeQuiz();
                          }
                        : null,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.deepPurpleAccent.withValues(alpha: 0.25),
                            Colors.indigoAccent.withValues(alpha: 0.15),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _canBuildCompositeQuiz(dialogL10n)
                              ? Colors.deepPurpleAccent
                              : Colors.white24,
                          width: 2.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.hub_outlined,
                            color: _canBuildCompositeQuiz(dialogL10n)
                                ? Colors.deepPurpleAccent
                                : Colors.white38,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dialogL10n.compositeType,
                                  style: TextStyle(
                                    color: _canBuildCompositeQuiz(dialogL10n)
                                        ? Colors.white
                                        : Colors.white54,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _canBuildCompositeQuiz(dialogL10n)
                                      ? dialogL10n.compositeTypeMixDesc
                                      : dialogL10n.compositeTypeNoProblemsDesc,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.play_circle_outline,
                            color: _canBuildCompositeQuiz(dialogL10n)
                                ? Colors.deepPurpleAccent
                                : Colors.white38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    dialogL10n.aiProblemTypesHeader,
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) {
                      final pendingCount = _bulkAiTypeKeys
                          .where((k) => !hasData(k))
                          .length;
                      final allDone = pendingCount == 0;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton.icon(
                            onPressed: allDone
                                ? null
                                : () {
                                    Navigator.pop(ctx);
                                    _bulkGenerateAiProblemTypes();
                                  },
                            icon: const Icon(Icons.auto_awesome),
                            label: Text(
                              allDone
                                  ? dialogL10n.aiBulkGenerateAllDone
                                  : dialogL10n.aiBulkGenerateButtonPending(
                                      pendingCount,
                                    ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.amberAccent,
                              foregroundColor: Colors.black87,
                              disabledBackgroundColor: Colors.white.withValues(
                                alpha: 0.08,
                              ),
                              disabledForegroundColor: Colors.white38,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dialogL10n.aiBulkGenerateSubtitle,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  typeCard(
                    '주제 찾기 (한글)',
                    '지문에 적합한 한글 제목을 고르는 문제 (good/bad 제목)',
                    'title_ko',
                    () => _launchProblemType('주제 찾기 (한글)'),
                  ),
                  typeCard(
                    '주제 찾기 (영어)',
                    '지문에 적합한 영어 제목을 고르는 문제',
                    'title_en',
                    () => _launchProblemType('주제 찾기 (영어)'),
                  ),
                  typeCard(
                    '작문 카드',
                    '문장별 핵심 구를 앱 언어 힌트로 제시하고, 단어 카드(함정 2~3개)로 영어 작문',
                    'writing_card',
                    () => _launchProblemType('작문 카드'),
                  ),
                  typeCard(
                    dialogL10n.typeGrammarErrorAi,
                    dialogL10n.typeGrammarErrorDesc,
                    'grammar',
                    () => _launchProblemType('문법 오류 찾기'),
                  ),
                  typeCard(
                    dialogL10n.typeContentMatchKoAi,
                    dialogL10n.typeContentMatchKoDesc,
                    'content_ko',
                    () => _launchProblemType('내용 일치 한글'),
                  ),
                  typeCard(
                    dialogL10n.typeContentMatchEnAi,
                    dialogL10n.typeContentMatchEnDesc,
                    'content_en',
                    () => _launchProblemType('내용 일치 영문'),
                  ),
                  typeCard(
                    dialogL10n.typeVocabTransformAi,
                    dialogL10n.typeVocabTransformDesc,
                    'vocab_transform',
                    () => _launchProblemType('어휘 변형 찾기'),
                  ),
                  typeCard(
                    '무관한 문장 찾기',
                    '핵심 문장마다 유사·무관 문장 DB로 만듭니다. 일반: 문장 사이에 무관한 문장 1개 삽입(①~⑤ 중 선택). 고난도: 원문 2 + 유사 2 + 무관 1. 짧은 지문도 가능.',
                    'irrelevant_sentence',
                    () => _handleAiTypeSelection('irrelevant_sentence', '무관한 문장 찾기'),
                  ),
                  typeCard(
                    dialogL10n.typeAiVocabReinforcement,
                    dialogL10n.typeAiVocabReinforcementDesc,
                    null,
                    () => _launchProblemType('AI어휘력 강화'),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    dialogL10n.basicProblemTypesHeader,
                    style: const TextStyle(
                      color: Colors.tealAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  typeCard(
                    dialogL10n.typeReorder,
                    dialogL10n.typeReorderDesc,
                    null,
                    () => _launchProblemType('문장순서배열'),
                  ),
                  typeCard(
                    dialogL10n.typeWordArrangement,
                    dialogL10n.typeWordArrangementDesc,
                    null,
                    () => _launchProblemType('작문배열'),
                  ),
                  typeCard(
                    dialogL10n.typeInsertion,
                    dialogL10n.typeInsertionDesc,
                    null,
                    () => _launchProblemType('문장삽입형'),
                  ),
                  typeCard(
                    dialogL10n.typeVocabReinforcement,
                    dialogL10n.typeVocabReinforcementDesc,
                    null,
                    () => _launchProblemType('어휘력 강화'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(dialogL10n.close),
              ),
              if (EnglishProblemSetExporter.availableProblemSets(
                banks,
                sentences: _productionSentences,
              ).isNotEmpty)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _exportCurrentProblemSetToWord();
                  },
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text('Word 문제지'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black87,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// DB 편집 화면 진입 전 확인 팝업 → 별도 편집 화면으로 이동.
  Future<void> _confirmAndOpenAiDbEdit(String aiKey, String screenTitle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return CosmicDialogShell(
          title: l10n.dbEditEntryTitle,
          accentColor: Colors.greenAccent,
          maxWidth: 420,
          child: Text(
            l10n.dbEditEntryMessage(screenTitle),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black87,
              ),
              child: Text(l10n.openEditScreen),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EnglishAiDbEditScreen(
          passage: _passage,
          aiKey: aiKey,
          screenTitle: screenTitle,
          augmentTitle: AiProblemBankUtils.isTitleBankKey(aiKey)
              ? (which, good, bad) =>
                    _augmentTitleSources(aiKey, which, good, bad)
              : null,
          augmentContent: (aiKey == 'content_ko' || aiKey == 'content_en')
              ? (correct, incorrect, which) =>
                    _augmentContentSources(aiKey, correct, incorrect, which)
              : null,
          onAugmentPassage: () => _augmentPassageForDbEdit(aiKey),
          onRegenerate: () async {
            final ok = await _generateAiTypeByKey(aiKey);
            if (ok && mounted) {
              setState(() => _passage = _reloadPassageFromRepo());
            }
            return ok;
          },
        ),
      ),
    );

    if (!mounted) return;
    setState(() {});
    if (result == true) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.dbEditSaved(screenTitle))));
    }
  }

  int _augmentTargetCount(int current) {
    if (current <= 0) return 2;
    return (current * 0.5).ceil().clamp(1, 20);
  }

  String _passageContextForAi() {
    final analysis = _passage.aiProblemBanks?['analysis'];
    final sents = _productionSentences;
    final ko = _productionTranslations;
    final buffer = StringBuffer()
      ..writeln('지문 제목: ${_passage.title}')
      ..writeln('영어 지문:')
      ..writeln(_productionText);
    if (ko.any((t) => t.trim().isNotEmpty)) {
      buffer.writeln('\n문장별 한국어 해석:');
      for (var i = 0; i < sents.length && i < ko.length; i++) {
        buffer.writeln('${i + 1}. ${sents[i]}');
        buffer.writeln('   → ${ko[i]}');
      }
    }
    if (analysis is Map && analysis.isNotEmpty) {
      buffer.writeln('\n[저장된 AI 지문 분석 요약이 포함됩니다]');
    }
    return buffer.toString();
  }

  /// DB 편집 화면 「지문추가하기」 — 유형별 정답(올바른 항목) 약 50% 추가.
  Future<void> _augmentPassageForDbEdit(String aiKey) async {
    _passage = _reloadPassageFromRepo();

    switch (aiKey) {
      case 'title':
      case 'title_ko':
      case 'title_en':
        final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
        final entry = Map<String, dynamic>.from(banks[aiKey] as Map? ?? {});
        final good = (entry['good'] as List? ?? [])
            .map((e) => Map<String, String>.from(e as Map))
            .toList();
        final bad = (entry['bad'] as List? ?? [])
            .map((e) => Map<String, String>.from(e as Map))
            .toList();
        await _augmentTitleSources(
          aiKey,
          'good',
          good,
          bad,
          addCount: _augmentTargetCount(good.length),
        );
      case 'content_ko':
      case 'content_en':
        final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
        final entry = Map<String, dynamic>.from(banks[aiKey] as Map? ?? {});
        final correct =
            (entry['correct'] as List? ?? entry['good'] as List? ?? [])
                .map((e) => Map<String, String>.from(e as Map))
                .toList();
        final incorrect =
            (entry['incorrect'] as List? ?? entry['bad'] as List? ?? [])
                .map((e) => Map<String, String>.from(e as Map))
                .toList();
        await _augmentContentSources(
          aiKey,
          correct,
          incorrect,
          'correct',
          addCount: _augmentTargetCount(correct.length),
        );
      case 'writing_card':
        await _augmentWritingCardItems();
      case 'grammar':
        await _augmentGrammarBank();
      case 'vocab_transform':
        await _augmentVocabTransformBank();
      default:
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('이 유형은 지문 추가를 지원하지 않습니다.')),
          );
        }
    }
  }

  /// title good 또는 bad 를 AI로 추가 생성해서 병합 저장
  Future<void> _augmentTitleSources(
    String bankKey,
    String which,
    List<Map<String, String>> currentGood,
    List<Map<String, String>> currentBad, {
    int? addCount,
  }) async {
    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    final isGood = which == 'good';
    final targetList = isGood ? currentGood : currentBad;
    final existingTitles = <String>{
      ...currentGood.map((e) => e['title'] ?? ''),
      ...currentBad.map((e) => e['title'] ?? ''),
    };
    final count = addCount ?? 4;
    final englishTitle = bankKey == 'title_en';
    final titleLang = englishTitle ? '영어' : '한글';
    final translationRule = englishTitle
        ? '\n- 영어 title마다 한국어 translation(제목 해석) 포함'
        : '';
    final jsonExample = englishTitle
        ? '{"title":"...", "translation":"한국어 해석", "reason":"..."}'
        : '{"title":"...", "reason":"..."}';

    final prompt =
        '''
${problemTypeDifficultyBlock(_analysisDifficulty)}

다음 영어 지문을 바탕으로 제목 후보를 추가 생성해주세요.
- ${isGood ? '적합한(good)' : '부적절한(bad)'} ${titleLang} 제목을 ${count}개 더 만들어 주세요.
- 각 항목은 "title"($titleLang)과 한국어 "reason"([해설 방식] 준수)을 포함.$translationRule
- 기존 목록과 중복되는 제목은 절대 만들지 마세요: ${existingTitles.join(' | ')}
- 반드시 JSON만 출력: {"additional": [$jsonExample, ...] }

${_passageContextForAi()}

현재 ${isGood ? 'good' : 'bad'} 목록:
${targetList.map((e) => e['title']).join(', ')}
''';

    try {
      final raw = await _generateWithProvider(provider, apiKey, prompt);
      final parsed = _parseTitleBulk(
        raw,
      ); // 재사용 (additional 키는 무시하고 good/bad 파싱 로직이 유연)
      List<Map<String, String>> additional = [];
      if (parsed['good'] is List && (parsed['good'] as List).isNotEmpty) {
        additional = (parsed['good'] as List)
            .map((e) => Map<String, String>.from(e))
            .toList();
      } else if (parsed['bad'] is List && (parsed['bad'] as List).isNotEmpty) {
        additional = (parsed['bad'] as List)
            .map((e) => Map<String, String>.from(e))
            .toList();
      }

      // 중복 제거 후 병합
      for (final a in additional) {
        final t = a['title']?.trim() ?? '';
        if (t.isNotEmpty && !existingTitles.contains(t)) {
          targetList.add(a);
        }
      }

      final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
      final t = Map<String, dynamic>.from(banks[bankKey] as Map? ?? {});
      t['good'] = currentGood;
      t['bad'] = currentBad;
      if (t['questions'] is List) {
        t.remove('questions');
      }
      banks[bankKey] = t;
      await _persistPassage(
        _passage.copyWith(aiProblemBanks: banks),
        savedSnack:
            '${isGood ? "올바른" : "부적절한"} 제목 ${additional.length}개 추가 생성/병합 완료',
      );
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: '제목 목록 추가 생성',
        );
      }
    }
  }

  /// 내용 일치 correct/incorrect 를 AI로 추가 생성 (중복 제외, 총 50 제한).
  Future<void> _augmentContentSources(
    String typeKey,
    List<Map<String, String>> currentCorrect,
    List<Map<String, String>> currentIncorrect,
    String which, {
    int? addCount,
  }) async {
    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    final isCorrect = which == 'correct';
    final target = isCorrect ? currentCorrect : currentIncorrect;
    final existingTexts = <String>{
      ...currentCorrect.map(
        (e) => (e['text'] ?? e['title'] ?? '').toString().trim(),
      ),
      ...currentIncorrect.map(
        (e) => (e['text'] ?? e['title'] ?? '').toString().trim(),
      ),
    };

    final totalNow = currentCorrect.length + currentIncorrect.length;
    if (totalNow >= 50) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('이미 50개 한도에 도달했습니다.')));
      return;
    }
    final want = (addCount ?? (50 - totalNow).clamp(1, 8)).clamp(
      1,
      50 - totalNow,
    );

    final isKo = typeKey == 'content_ko';
    final isEn = typeKey == 'content_en';
    final lang = isKo ? '한글' : '영어';
    final translationRule = isEn
        ? '\n- 영문 text마다 한국어 translation(문장/요약 해석) 포함'
        : '';
    final jsonExample = isEn
        ? '{"text": "...", "translation": "한국어 해석", "explanation": "..."}'
        : '{"text": "...", "explanation": "..."}';

    final prompt =
        '''
${problemTypeDifficultyBlock(_analysisDifficulty)}

다음 영어 지문을 바탕으로 내용 일치 문제용 문장/요약을 추가 생성해주세요.
- ${isCorrect ? '지문 내용과 일치하는(correct)' : '지문 내용과 일치하지 않는(incorrect)'} ${want}개를 만들어 주세요.
- 각 항목은 "text"($lang)와 한국어 "explanation"([해설 방식] 준수)을 포함.$translationRule
- 기존 목록과 **중복되는 text는 절대 생성하지 마세요**: ${existingTexts.take(20).join(' | ')} ...
- 총 correct + incorrect 합이 50을 넘지 않도록.
- JSON만 출력: {"additional": [ $jsonExample, ... ] }

${_passageContextForAi()}
''';

    try {
      final raw = await _generateWithProvider(provider, apiKey, prompt);
      // 간단 파싱 (correct/incorrect bulk 파서 재활용하거나 직접)
      final add = <Map<String, String>>[];
      try {
        final dec = EnglishAiJsonUtils.object(raw);
        for (final a in EnglishAiJsonUtils.mapList(dec?['additional'])) {
          final t = (a['text'] ?? '').toString().trim();
          if (t.isNotEmpty && !existingTexts.contains(t)) {
            add.add({
              'text': t,
              'explanation': (a['explanation'] ?? '').toString(),
              'translation': (a['translation'] ?? '').toString(),
            });
          }
        }
      } catch (_) {}

      if (add.isEmpty) {
        // fallback 약간의 더미나 경고
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI가 추가 항목을 반환하지 않았습니다. (프롬프트/키 확인)')),
          );
        return;
      }

      for (final a in add) {
        if (totalNow + target.length + 1 > 50) break;
        target.add(a);
      }

      final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
      final entry = Map<String, dynamic>.from(banks[typeKey] as Map? ?? {});
      entry['correct'] = currentCorrect;
      entry['incorrect'] = currentIncorrect;
      banks[typeKey] = entry;
      await _persistPassage(
        _passage.copyWith(aiProblemBanks: banks),
        savedSnack:
            '${isCorrect ? "일치" : "불일치"} ${add.length}개 추가 (총 ${currentCorrect.length + currentIncorrect.length})',
      );
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: '내용 일치 항목 추가 생성',
        );
      }
    }
  }

  Future<void> _augmentWritingCardItems() async {
    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    final bank = _passage.aiProblemBanks?['writing_card'];
    final current = _writingCardQuestionsFromBank(bank);
    final want = _augmentTargetCount(current.length);
    final existingTargets = current
        .map((e) => (e['target'] ?? '').toString().trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    final locale = Localizations.localeOf(context);
    final hintLangInstr = WritingCardQuizUtils.hintLanguageInstruction(
      locale.languageCode,
    );

    final prompt =
        '''
${problemTypeDifficultyBlock(_analysisDifficulty)}

다음 영어 지문·기존 작문 카드 DB를 참고하여, **새로운** 어휘카드 작문 문제를 ${want}개 추가 생성하세요.
- 기존 target과 중복되지 않는 문장·구를 선택하세요.
- 기존 target 목록: ${existingTargets.take(15).join(' | ')}
- 필드: source_sentence, prompt_display, localized_hint, prefix_en, suffix_en, target, correct_cards, distractors, explanation
- correct_cards는 단어 하나씩이 아니라 자연스러운 어구(예: "in degraded areas", "have been promoted") 3~6개로 끊고, 관사·전치사·접속사·조동사로 끝나는 카드·한 단어 카드 2개 이상 금지.
- distractors는 정답 카드 하나에서 한 낱말만 바꾼 어구 2~3개이며 동사 형태·수일치·요구되는 전치사가 분명히 틀린 것만(바꿔 써도 맞는 문장이 되는 것 금지). 정답 순서는 하나여야 한다.
$hintLangInstr
JSON만: {"items":[...]}

${_passageContextForAi()}

기존 작문 카드 ${current.length}개:
${current.take(6).map((e) => '- ${e['target']}').join('\n')}
''';

    try {
      final raw = await _generateWithProvider(provider, apiKey, prompt);
      final incoming = _parseWritingCardItems(raw);
      final merged = [...current];
      final seen = Set<String>.from(existingTargets);
      var added = 0;
      for (final item in incoming) {
        final target = (item['target'] ?? '').toString().trim();
        if (target.isEmpty || seen.contains(target)) continue;
        seen.add(target);
        merged.add(item);
        added++;
      }

      if (added == 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('추가할 작문 카드가 없습니다. (중복 또는 AI 응답 없음)')),
          );
        }
        return;
      }

      final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
      banks['writing_card'] = merged;
      await _persistPassage(
        _passage.copyWith(aiProblemBanks: banks),
        savedSnack: '작문 카드 $added개 추가 (총 ${merged.length}개)',
      );
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: '작문 카드 추가 생성',
        );
      }
    }
  }

  Future<void> _augmentGrammarBank() async {
    final sentences = _productionSentences;
    if (sentences.isEmpty) return;
    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    final bank = _passage.aiProblemBanks?['grammar'];
    final selected = GrammarQuizUtils.selectedIndicesFromBank(bank, sentences);
    final pool = <Map<String, dynamic>>[];
    if (bank is Map) {
      pool.addAll(GrammarQuizUtils.poolFromBank(bank));
    }
    final existingQuestions = GrammarQuizUtils.questionsFromBank(bank);
    final want = _augmentTargetCount(existingQuestions.length);

    final missingSlots = GrammarQuizUtils.missingPoolSlots(selected, pool);
    final targetSlots = missingSlots.take(want).toList();
    if (targetSlots.isEmpty) {
      final extra = GrammarQuizUtils.selectSentencesByLength(
        sentences,
        count: selected.length + want,
      );
      for (final idx in extra) {
        if (selected.contains(idx)) continue;
        targetSlots.add((idx, GrammarQuizUtils.variantsPerSentence));
        if (targetSlots.length >= want) break;
      }
    }

    final prompt = AiGapFillUtils.grammarGapFillPrompt(
      missing: [
        for (final slot in targetSlots.take(want))
          (slot.$1, sentences[slot.$1], slot.$2),
      ],
      difficulty: _analysisDifficulty,
      alreadyCovered: pool
          .map((p) => (p['wrongSentence'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
    );

    try {
      final raw = await _generateWithProvider(provider, apiKey, prompt);
      GrammarQuizUtils.mergePoolItems(
        pool,
        GrammarQuizUtils.parsePoolItems(raw),
      );

      final questions = GrammarQuizUtils.buildQuestions(sentences, {
        'pool': pool,
      }, maxCount: existingQuestions.length + want);
      if (questions.length <= existingQuestions.length) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('추가할 문법 문제가 없습니다.')));
        }
        return;
      }

      await _saveGrammarToDb(selected, pool, questions);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '문법 문제 ${questions.length - existingQuestions.length}개 추가 (총 ${questions.length}개)',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: '문법 문제 추가 생성',
        );
      }
    }
  }

  Future<void> _augmentVocabTransformBank() async {
    final sentences = _productionSentences;
    if (sentences.isEmpty) return;
    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    final bank = _passage.aiProblemBanks?['vocab_transform'];
    final allVariants = <Map<String, dynamic>>[];
    allVariants.addAll(VocabTransformQuizUtils.sentenceVariantsFromBank(bank));

    final eligible = VocabTransformQuizUtils.eligibleIndices(sentences);
    final missing = VocabTransformQuizUtils.missingVariantIndices(
      sentences,
      allVariants,
    );
    final want = _augmentTargetCount(
      allVariants.length,
    ).clamp(1, missing.isEmpty ? eligible.length : missing.length);

    final targetIndices = missing.isNotEmpty
        ? missing.take(want).toList()
        : eligible.take(want).toList();
    final targetPairs = [
      for (final i in targetIndices)
        if (i < sentences.length) (i, sentences[i]),
    ];

    if (targetPairs.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('추가할 어휘 변형 문장이 없습니다.')));
      }
      return;
    }

    final before = allVariants.length;
    final prompt = AiGapFillUtils.vocabTransformGapFillPrompt(
      missing: targetPairs,
      difficulty: _analysisDifficulty,
      alreadyCovered: allVariants
          .map((s) => (s['original'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
    );

    try {
      final raw = await _generateWithProvider(provider, apiKey, prompt);
      VocabTransformQuizUtils.mergeSentenceVariants(
        allVariants,
        VocabTransformQuizUtils.parseSentenceVariants(raw),
      );

      if (allVariants.length <= before) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('추가할 어휘 변형이 없습니다.')));
        }
        return;
      }

      final questions = VocabTransformQuizUtils.buildQuestions(sentences, {
        'sentenceVariants': allVariants,
      }, maxCount: VocabTransformQuizUtils.quizCountForPassage(sentences));
      await _saveVocabTransformToDb(allVariants, questions);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '어휘 변형 ${allVariants.length - before}문장 추가 (총 ${allVariants.length}문장)',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: '어휘 변형 추가 생성',
        );
      }
    }
  }

  /// Export selected problem types as a clean Word (.docx) practice sheet.
  /// User picks which generated AI types to include, then shares/prints.
  Future<void> _exportCurrentProblemSetToWord() async {
    final l10n = AppLocalizations.of(context)!;
    final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
    final available = EnglishProblemSetExporter.availableProblemSets(
      banks,
      sentences: _productionSentences,
    );
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('내보낼 유형이 없습니다. 지문 문장이 충분하거나 AI 문제 데이터가 있어야 합니다.'),
        ),
      );
      return;
    }

    final picked = await _showWordExportTypeDialog(available);
    if (picked == null || picked.keys.isEmpty) return;
    if (!mounted) return;

    try {
      final file = await EnglishProblemSetExporter.exportSelected(
        passage: _productionPassage,
        selectedKeys: picked.keys,
        banks: banks,
        includeAnswers: true,
        includePassage: true,
        layout: picked.layout,
      );

      if (!mounted) return;
      final isTwoCol = picked.layout == LayoutMode.twoColumnExam;
      await showDocumentSavedDialog(
        context: context,
        filePath: file.path,
        shareText: l10n.exportShareText(_passage.title),
        shareSubject: l10n.exportShareSubject(_passage.title),
        bullets: [
          isTwoCol ? '선택한 유형의 Word 문제지 (2단)' : '선택한 유형의 Word 문제지 (1단)',
          '정답·해설 포함',
        ],
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportWordFailed(e.toString()))),
        );
      }
    }
  }

  /// Choose which problem types go into the Word document (+ 1단/2단 layout).
  Future<({List<String> keys, LayoutMode layout})?> _showWordExportTypeDialog(
    Map<String, List<Map<String, dynamic>>> available,
  ) async {
    final keys = available.keys.toList();
    final checked = {for (final k in keys) k: true};
    var useTwoColumn = false; // default remains 1-column practice sheet
    final dialogL10n = AppLocalizations.of(context)!;

    return showDialog<({List<String> keys, LayoutMode layout})>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final selectedCount = checked.values.where((v) => v).length;
            const accent = Color(0xFF7DD3FC);
            return CosmicDialogShell(
              title: 'Word 문제지 — 유형 선택',
              accentColor: accent,
              maxWidth: 420,
              actions: [
                TextButton(
                  style: CosmicDialogShell.cancelButtonStyle,
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('취소'),
                ),
                FilledButton(
                  style: CosmicDialogShell.primaryButtonStyle(accent),
                  onPressed: selectedCount == 0
                      ? null
                      : () {
                          final picked = keys
                              .where((k) => checked[k] == true)
                              .toList();
                          Navigator.pop(ctx, (
                            keys: picked,
                            layout: useTwoColumn
                                ? LayoutMode.twoColumnExam
                                : LayoutMode.singleColumn,
                          ));
                        },
                  child: Text('Word 만들기 ($selectedCount)'),
                ),
              ],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '가이드',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '내보낼 유형을 고르세요.\n'
                    '· 제목·내용: 지문 + O/X\n'
                    '· 문법: Set별 줄 단위 지문 + ①~⑤\n'
                    '· 순서: ①~④ 배열 5지  · 삽입: (1)~(5) 위치\n'
                    '· 작문배열·무관문장·어휘변형·카드작문 포함\n'
                    '맨 끝에 정답 키가 붙습니다.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'AI 문제를 생성하면 더 많은 문제를 추가할 수 있습니다.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '레이아웃 스타일',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      dialogL10n.examSheetLayoutTwoColumn,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    subtitle: Text(
                      dialogL10n.examSheetLayoutTwoColumnDesc,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                    value: useTwoColumn,
                    activeThumbColor: accent,
                    onChanged: (v) => setDialogState(() => useTwoColumn = v),
                  ),
                  const Divider(color: Colors.white12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: CosmicDialogShell.cancelButtonStyle,
                      onPressed: () {
                        setDialogState(() {
                          for (final k in keys) {
                            checked[k] = true;
                          }
                        });
                      },
                      child: const Text('전체 선택'),
                    ),
                  ),
                  ...keys.map((k) {
                    final n = available[k]?.length ?? 0;
                    final label = EnglishProblemSetExporter.typeLabel(k);
                    final formatHint = EnglishProblemSetExporter.formatHint(k);
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: checked[k] ?? false,
                      activeColor: accent,
                      checkColor: Colors.black87,
                      title: Text(
                        '$label ($n) · $formatHint',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      onChanged: (v) {
                        setDialogState(() => checked[k] = v ?? false);
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<String?> _saveSelectedAIVocab(
    List<Map<String, dynamic>> items,
    Set<int> selectedMainIndices,
    Set<String>
    selectedRelatedWords, // lowercase words for individually chosen syns/ants
  ) async {
    final selectedItems = selectedMainIndices.map((i) => items[i]).toList();

    final entries = <WordEntry>[];
    final seen = <String>{};

    // 1. Add selected main (필수어휘) words
    for (final item in selectedItems) {
      final w = (item['word'] as String? ?? '').trim();
      final m = (item['meaning'] as String? ?? '').trim();
      if (w.isNotEmpty && !seen.contains(w.toLowerCase())) {
        seen.add(w.toLowerCase());
        entries.add(WordEntry(en: w, ko: m.isNotEmpty ? m : w, pos: ''));
      }
    }

    // 2. Auto add 1~2 synonyms and 1~2 antonyms per selected main (even without individual chip selection)
    // Plus any manually selected related
    final includeAllRelated = selectedRelatedWords.isEmpty;

    for (final item in selectedItems) {
      int synAdded = 0;
      for (final s in (item['synonyms'] as List? ?? <dynamic>[]).cast<Map>()) {
        final sw = (s['word'] as String? ?? '').trim();
        final sm = (s['meaning'] as String? ?? '').trim();
        final key = sw.toLowerCase();
        final shouldAdd =
            synAdded < 2 ||
            selectedRelatedWords.contains(key) ||
            includeAllRelated;
        if (sw.isNotEmpty && !seen.contains(key) && shouldAdd) {
          seen.add(key);
          entries.add(WordEntry(en: sw, ko: sm.isNotEmpty ? sm : sw, pos: ''));
          if (synAdded < 2 && !selectedRelatedWords.contains(key)) synAdded++;
        }
      }
      int antAdded = 0;
      for (final a in (item['antonyms'] as List? ?? <dynamic>[]).cast<Map>()) {
        final aw = (a['word'] as String? ?? '').trim();
        final am = (a['meaning'] as String? ?? '').trim();
        final key = aw.toLowerCase();
        final shouldAdd =
            antAdded < 2 ||
            selectedRelatedWords.contains(key) ||
            includeAllRelated;
        if (aw.isNotEmpty && !seen.contains(key) && shouldAdd) {
          seen.add(key);
          entries.add(WordEntry(en: aw, ko: am.isNotEmpty ? am : aw, pos: ''));
          if (antAdded < 2 && !selectedRelatedWords.contains(key)) antAdded++;
        }
      }
    }

    // Collect any selected related (syn/ant) independently, even if their main was not selected
    for (final item in items) {
      for (final s in (item['synonyms'] as List? ?? <dynamic>[]).cast<Map>()) {
        final sw = (s['word'] as String? ?? '').trim();
        final sm = (s['meaning'] as String? ?? '').trim();
        final key = sw.toLowerCase();
        if (sw.isNotEmpty &&
            !seen.contains(key) &&
            selectedRelatedWords.contains(key)) {
          seen.add(key);
          entries.add(WordEntry(en: sw, ko: sm.isNotEmpty ? sm : sw, pos: ''));
        }
      }
      for (final a in (item['antonyms'] as List? ?? <dynamic>[]).cast<Map>()) {
        final aw = (a['word'] as String? ?? '').trim();
        final am = (a['meaning'] as String? ?? '').trim();
        final key = aw.toLowerCase();
        if (aw.isNotEmpty &&
            !seen.contains(key) &&
            selectedRelatedWords.contains(key)) {
          seen.add(key);
          entries.add(WordEntry(en: aw, ko: am.isNotEmpty ? am : aw, pos: ''));
        }
      }
    }

    if (entries.isEmpty) return null;

    final l10n = AppLocalizations.of(context)!;
    final passageTitle = _passage.title;
    final themeTitle = '$passageTitle Words (AI)';
    final themeId = 'my_${DateTime.now().millisecondsSinceEpoch}';

    final repo = WordRepository();
    List<WordGroup> carriedGroups = [];
    try {
      final g = repo.collectGroupsForWords(entries.map((e) => e.en).toList());
      carriedGroups = g;
    } catch (_) {}

    final userTheme = WordTheme(
      id: themeId,
      gradeBand: _analysisDifficulty,
      nameKo: themeTitle,
      nameEn: '$passageTitle Words (AI)',
      words: entries,
      groups: carriedGroups,
    );

    try {
      await repo.saveUserWordTheme(userTheme);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.wordbookSaveSuccess(themeTitle))),
        );
      }

      return themeId;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.wordbookSaveFailed(e.toString()))),
        );
      }
      return null;
    }
  }

  // Generic parser that can handle title/content match style with explanation

  // AI 어휘력 강화용 파서
  List<Map<String, dynamic>> _parseAIVocab(String raw) {
    try {
      final decoded = EnglishAiJsonUtils.object(raw);
      return decoded == null
          ? []
          : EnglishAiJsonUtils.mapList(decoded['vocab']);
    } catch (_) {
      return [];
    }
  }

  // Ensure title parser also accepts explanation (already does via map)
  // For grammar, the prompt now forces use of actual passage sentences + modification on one.

  Future<void> _autoTranslateAll() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_effectiveTranslationProvider != TranslationProvider.mlKit) {
      final provider = _activeCloudProvider();
      if (!await _ensureCloudApiKey(provider)) return;
      if (!await WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: StarEconomy.aiTranslation,
        actionLabel: l10n.autoTranslate,
        category: StarLedgerCategory.enTranslate,
      )) {
        return;
      }
    }

    setState(() => _isTranslating = true);

    try {
      if (_effectiveTranslationProvider == TranslationProvider.mlKit) {
        await _translateWithMlKit();
      } else {
        await _translateWithCloudAI();
      }

      if (!mounted) return;
      if (_koreanTranslations.any((t) => t.trim().isNotEmpty)) {
        await _saveTranslations();
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.autoTranslateComplete)),
      );
    } catch (e) {
      if (!mounted) return;
      if (_effectiveTranslationProvider == TranslationProvider.mlKit) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.autoTranslateFailed(e.toString()))),
        );
      } else {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: _activeCloudProvider(),
          actionLabel: l10n.autoTranslate,
        );
      }
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  Future<void> _translateWithMlKit() async {
    // Use the centralized service so that an early ensureModelsDownloaded() (from vocab reinforcement or training screen)
    // makes this instant too. The service handles the one-time model download.
    final service = MlKitTranslationService();
    await service.ensureModelsDownloaded();

    final translated = await service.translateWords(_sentences);
    // translateWords returns Map<word, translation>, but here _sentences are the keys in order.
    // We need to preserve order.
    final ordered = _sentences.map((s) => translated[s] ?? s).toList();

    if (mounted) {
      setState(() {
        _koreanTranslations = ordered;
        _syncKoreanControllers();
      });
    }
  }

  Future<void> _translateWithCloudAI() async {
    final provider = _activeCloudProvider();
    if (!await _ensureCloudApiKey(provider)) return;
    final apiKey = _keyFor(provider)!;

    // Build the same prompt as before
    final prompt = StringBuffer()
      ..writeln(
        '다음 영어 문장들을 자연스러운 한국어로 한 줄씩 번역해 주세요. 번호 없이 번역문만 순서대로 한 줄에 하나씩 출력하세요.',
      )
      ..writeln('---');

    for (int i = 0; i < _sentences.length; i++) {
      prompt.writeln('${i + 1}. ${_sentences[i]}');
    }

    try {
      // For Gemini: use official GenerativeModel + apiKey (this is the correct path for AQ. keys)
      // For OpenAI/Grok: use the openai_dart path via helper
      final translatedText = await _generateWithProvider(
        provider,
        apiKey,
        prompt.toString(),
        maxTokens: CloudAiClient.translationMaxTokens,
        preferJsonObject: false,
      );

      if (translatedText.isEmpty) {
        throw Exception('번역 결과가 비어 있습니다.');
      }

      final lines = translatedText
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      setState(() {
        for (
          int i = 0;
          i < _koreanTranslations.length && i < lines.length;
          i++
        ) {
          _koreanTranslations[i] = lines[i];
        }
        _syncKoreanControllers();
      });
      return;
    } catch (e) {
      // Provide helpful message for the common OAuth vs API key mixup
      if (e.toString().toLowerCase().contains('oauth') ||
          e.toString().toLowerCase().contains('authentication credentials')) {
        throw Exception(
          '인증 실패 (OAuth 2 토큰 기대).\n\n'
          'Vertex AI가 아닌 개인 AQ 키 방식이어야 합니다.\n'
          'Gemini는 반드시 "package:google_generative_ai" + GenerativeModel(model: \'gemini-2.5-flash\', apiKey: ...) 를 사용.\n'
          '_generateWithProvider 가 올바른 경로를 타도록 되어 있습니다.\n'
          '키 관리 화면의 DEBUG 로그 + 전체 에러를 확인하세요.',
        );
      }
      rethrow;
    }
  }

  bool _useStackedPassageLayout(BuildContext context, double maxWidth) {
    return shouldStackLearningLayout(
      screenSize: MediaQuery.sizeOf(context),
      availableWidth: maxWidth,
    );
  }

  Widget _buildPassagePanel(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              scaledSpacing(context, 8),
              scaledSpacing(context, 6),
              scaledSpacing(context, 8),
              scaledSpacing(context, 4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PassagePanelHeader(
                  l10n.passageAndTranslation,
                  labelStyle: TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: scaledFont(context, 13),
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 6)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _exceedsProductionRecommend
                            ? '${_sentences.length}/${PassageAppendUtils.maxSentences}문장'
                                  ' · 문제 생산 앞 ${PassageAppendUtils.recommendedSentences}문장'
                                  ' · 분석은 전체'
                            : '${_sentences.length}/${PassageAppendUtils.maxSentences}문장'
                                  ' · 문제 생산 권장 ${PassageAppendUtils.recommendedSentences}문장',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: scaledFont(context, 11),
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    EnglishResponsiveCompactButton(
                      onPressed:
                          (_isTranslating || _isAppending || _sentences.isEmpty)
                          ? null
                          : _autoTranslateAll,
                      label: _isTranslating ? '번역 중...' : '번역',
                      foregroundColor: Colors.lightBlueAccent,
                      borderColor: Colors.lightBlueAccent,
                    ),
                    const SizedBox(width: 8),
                    EnglishResponsiveCompactButton(
                      onPressed:
                          (_isAppending ||
                              _isTranslating ||
                              _sentences.length >=
                                  PassageAppendUtils.maxSentences)
                          ? null
                          : _handleAppendSentences,
                      label: _isAppending ? '붙이는 중...' : '이어붙이기',
                      foregroundColor: Colors.orangeAccent,
                      borderColor: Colors.orangeAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                scaledSpacing(context, 8),
                0,
                scaledSpacing(context, 8),
                scaledSpacing(context, 8),
              ),
              itemCount: _sentences.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: scaledSpacing(context, 8)),
              itemBuilder: (context, index) {
                final sentence = _sentences[index];
                return Container(
                  padding: EdgeInsets.all(scaledSpacing(context, 10)),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EnglishPassageText(
                        '${index + 1}. $sentence',
                        base: 14,
                        height: 1.3,
                      ),
                      SizedBox(height: scaledSpacing(context, 6)),
                      TextField(
                        controller: _koreanControllers[index],
                        onChanged: (value) {
                          _koreanTranslations[index] = value;
                        },
                        decoration: InputDecoration(
                          labelText: l10n.oneLineKoreanTranslation,
                          hintText: l10n.oneLineKoreanHint,
                          border: const OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: scaledSpacing(context, 8),
                            vertical: scaledSpacing(context, 6),
                          ),
                        ),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: scaledFont(context, 13),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductionActionButtons(AppLocalizations l10n) {
    final hasWordExport = EnglishProblemSetExporter.availableProblemSets(
      _passage.aiProblemBanks,
      sentences: _productionSentences,
    ).isNotEmpty;
    final problemButton = EnglishResponsiveOutlinedButton(
      onPressed: _productionSentences.isEmpty
          ? null
          : _confirmAndShowProblemTypeDialog,
      icon: _hasAnyAiProblemDb
          ? Icons.check_circle_outline
          : Icons.radio_button_unchecked,
      label: _hasAnyAiProblemDb
          ? l10n.selectProblemTypeDb
          : l10n.selectProblemTypeNotGenerated,
      style: _aiDbButtonStyle(context, _hasAnyAiProblemDb),
    );
    final analysisButton = EnglishResponsiveOutlinedButton(
      onPressed: _aiPassageSentences.isEmpty ? null : _handleAnalysisButton,
      icon: _hasAnalysisDb
          ? Icons.check_circle_outline
          : Icons.radio_button_unchecked,
      label: _hasAnalysisDb
          ? l10n.passageAnalysisAiDb
          : l10n.passageAnalysisAiNotGenerated,
      style: _aiDbButtonStyle(context, _hasAnalysisDb),
    );
    final wordButton = EnglishResponsiveOutlinedButton(
      onPressed: hasWordExport ? _exportCurrentProblemSetToWord : null,
      icon: Icons.description_outlined,
      label: 'Word 문제지',
      style: OutlinedButton.styleFrom(
        foregroundColor: hasWordExport ? Colors.tealAccent : Colors.white38,
        side: BorderSide(
          color: hasWordExport ? Colors.tealAccent : Colors.white24,
          width: hasWordExport ? 2 : 1,
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackButtons = constraints.maxWidth < scaled(context, 360);
        if (stackButtons) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              problemButton,
              SizedBox(height: scaledSpacing(context, 8)),
              analysisButton,
              SizedBox(height: scaledSpacing(context, 8)),
              wordButton,
            ],
          );
        }
        // 한 행: 문제 유형 | 지문 분석 | Word 문제지
        return Row(
          children: [
            Expanded(flex: 3, child: problemButton),
            SizedBox(width: scaledSpacing(context, 6)),
            Expanded(flex: 3, child: analysisButton),
            SizedBox(width: scaledSpacing(context, 6)),
            Expanded(flex: 2, child: wordButton),
          ],
        );
      },
    );
  }

  Future<void> _showOriginalQuestionAndSolution() async {
    if (!_passage.hasExtractionSolution) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '사진 속 원문 문제·풀이',
        accentColor: Colors.amberAccent,
        maxWidth: 620,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 460),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_passage.extractionAnswer?.trim().isNotEmpty ?? false) ...[
                  const Text(
                    '정답',
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _passage.extractionAnswer!.trim(),
                    style: const TextStyle(color: Colors.white, height: 1.45),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_passage.extractionExplanation?.trim().isNotEmpty ??
                    false) ...[
                  const Text(
                    '원문 문제와 풀이',
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _passage.extractionExplanation!.trim(),
                    style: const TextStyle(color: Colors.white70, height: 1.55),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductionPanel(AppLocalizations l10n) {
    final chipStyle = AppTypography.buttonLabel(
      context,
      scale: ButtonScale.small,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        scaledSpacing(context, 12),
        scaledSpacing(context, 10),
        scaledSpacing(context, 12),
        scaledSpacing(context, 12),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(right: scaledSpacing(context, 4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: scaledSpacing(context, 8),
                runSpacing: scaledSpacing(context, 4),
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.analysisDifficulty,
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontSize: scaledFont(context, 13),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.dbEdit,
                        style: TextStyle(
                          fontSize: scaledFont(context, 10),
                          color: Colors.white54,
                        ),
                      ),
                      Switch(
                        value: _dbEditMode,
                        onChanged: (v) => setState(() => _dbEditMode = v),
                        activeThumbColor: Colors.greenAccent,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: scaledSpacing(context, 6)),
              Wrap(
                spacing: scaledSpacing(context, 6),
                runSpacing: scaledSpacing(context, 4),
                children: [
                  ChoiceChip(
                    label: Text(l10n.elementary, style: chipStyle),
                    visualDensity: VisualDensity.compact,
                    selected: _analysisDifficulty == GradeBand.elementary,
                    onSelected: (_) => setState(
                      () => _analysisDifficulty = GradeBand.elementary,
                    ),
                  ),
                  ChoiceChip(
                    label: Text(l10n.middle, style: chipStyle),
                    visualDensity: VisualDensity.compact,
                    selected: _analysisDifficulty == GradeBand.middle,
                    onSelected: (_) =>
                        setState(() => _analysisDifficulty = GradeBand.middle),
                  ),
                  ChoiceChip(
                    label: Text(l10n.high, style: chipStyle),
                    visualDensity: VisualDensity.compact,
                    selected: _analysisDifficulty == GradeBand.high,
                    onSelected: (_) =>
                        setState(() => _analysisDifficulty = GradeBand.high),
                  ),
                ],
              ),
              SizedBox(height: scaledSpacing(context, 10)),
              Text(
                EnglishStudioHelpTexts.productionStepHint,
                style: TextStyle(
                  color: Colors.amberAccent.withValues(alpha: 0.9),
                  fontSize: scaledFont(context, 11),
                  height: 1.35,
                ),
              ),
              SizedBox(height: scaledSpacing(context, 6)),
              // Word 문제지는 이 행(선택 문제 유형 / 분석과 함께) 하나만 유지
              _buildProductionActionButtons(l10n),
              if (_passage.hasExtractionSolution) ...[
                SizedBox(height: scaledSpacing(context, 8)),
                EnglishResponsiveOutlinedButton(
                  onPressed: _showOriginalQuestionAndSolution,
                  icon: Icons.fact_check_outlined,
                  label: '사진 속 원문 문제·풀이',
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amberAccent,
                    side: const BorderSide(color: Colors.amberAccent),
                  ),
                ),
              ],
              SizedBox(height: scaledSpacing(context, 8)),
              Text(
                l10n.productionFooterHint,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: scaledFont(context, 11),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(englishWrongRefreshProvider);
    final wrongCount = ref
        .read(englishExamWrongRepositoryProvider)
        .loadForPassage(_passage.id)
        .length;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(l10n.passageProductionTitle(_passage.title)),
          ),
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
            const EnglishStudioHelpButton(
              kind: EnglishStudioHelpKind.passageProduction,
            ),
            const WalletStarAppBarAction(focus: StarKind.yellow),
            const EnglishLearningSettingsButton(),
            IconButton(
              icon: const Icon(Icons.save),
              tooltip: l10n.saveTranslation,
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await _saveTranslations();
                final repo = ref.read(englishPassageRepositoryProvider);
                final updated = _passage.copyWith(
                  koreanTranslations: List.from(_koreanTranslations),
                );
                await repo.updatePassage(updated);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.translationSaved)),
                );
              },
            ),
          ],
        ),
        body: EnglishContentScaler(
          child: SafeArea(
            child: Padding(
              padding: responsivePadding(context).copyWith(top: 4, bottom: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final gap = scaledSpacing(context, 12);
                  final stackPanes = _useStackedPassageLayout(
                    context,
                    constraints.maxWidth,
                  );

                  if (stackPanes) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 3, child: _buildPassagePanel(l10n)),
                        SizedBox(height: gap),
                        Expanded(flex: 2, child: _buildProductionPanel(l10n)),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 6, child: _buildPassagePanel(l10n)),
                      SizedBox(width: gap),
                      Expanded(flex: 4, child: _buildProductionPanel(l10n)),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
