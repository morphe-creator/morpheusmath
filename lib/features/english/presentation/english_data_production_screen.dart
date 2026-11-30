import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/ai_request_runner.dart';
import 'package:morpheusmath/core/services/passage_typo_fix.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_ai_extraction_service.dart';
import 'package:morpheusmath/core/services/passage_text_normalize.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_responsive_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_texts.dart';
import 'package:morpheusmath/features/english/presentation/widgets/passage_append_source_dialog.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_production_screen.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

/// 문제데이터 생산소 (지문 생산소)
/// 지문 입력 + AI 지문 추출(노랑 별 1개/회)에 집중된 화면
class EnglishDataProductionScreen extends ConsumerStatefulWidget {
  const EnglishDataProductionScreen({super.key});

  @override
  ConsumerState<EnglishDataProductionScreen> createState() =>
      _EnglishDataProductionScreenState();
}

class _EnglishDataProductionScreenState
    extends ConsumerState<EnglishDataProductionScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _contentCtrl = TextEditingController();
  bool _isSaving = false;
  bool _isAiExtracting = false;
  /// AI 지문 추출 때 자동 교정한 명백한 오타 기록 (저장 시 aiProblemBanks['typo_fixes']).
  List<PassageTypoFix> _typoFixes = [];
  String? _extractionAnswer;
  String? _extractionExplanation;

  bool get _hasExtractionSolution =>
      (_extractionAnswer?.trim().isNotEmpty ?? false) ||
      (_extractionExplanation?.trim().isNotEmpty ?? false);

  void _clearExtractionSolution() {
    _extractionAnswer = null;
    _extractionExplanation = null;
    _typoFixes = [];
  }

  void _applyExtractionSolution(PassageAiExtractionResult extracted) {
    _extractionAnswer = extracted.answer;
    _extractionExplanation = extracted.explanation;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePassage() async {
    if (_isSaving) return;

    final title = _titleCtrl.text.trim();
    final text = PassageTextNormalize.normalize(_contentCtrl.text).trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('지문 내용을 입력해주세요.')));
      return;
    }

    final sentenceCount = EnglishPassage.splitSentences(text).length;
    if (sentenceCount > PassageAppendUtils.maxSentences) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '지문은 최대 ${PassageAppendUtils.maxSentences}문장까지 저장할 수 있습니다. '
            '(현재 $sentenceCount문장)',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final repo = ref.read(englishPassageRepositoryProvider);
      var passage = await repo.savePassage(
        text: text,
        title: title.isNotEmpty ? title : null,
        extractionAnswer: _extractionAnswer,
        extractionExplanation: _extractionExplanation,
      );
      // 자동 교정 기록을 지문에 남긴다 (기존 aiProblemBanks는 그대로 유지).
      if (_typoFixes.isNotEmpty) {
        try {
          final banks = Map<String, dynamic>.from(passage.aiProblemBanks ?? const {});
          banks[SentenceDb.typoFixesKey] = _typoFixes.map((e) => e.toJson()).toList();
          final withFixes = passage.copyWith(aiProblemBanks: banks);
          await repo.updatePassage(withFixes);
          passage = withFixes;
        } catch (_) {
          // 기록 저장 실패는 지문 저장 자체를 막지 않는다.
        }
      }

      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            sentenceCount > PassageAppendUtils.recommendedSentences
                ? '지문 저장 완료: ${passage.title}. 문제 생산은 앞 ${PassageAppendUtils.recommendedSentences}문장 기준, 지문 분석은 전체 $sentenceCount문장에 대해 할 수 있습니다.'
                : '지문 저장 완료: ${passage.title}',
          ),
          duration: Duration(
            seconds: sentenceCount > PassageAppendUtils.recommendedSentences
                ? 4
                : 1,
          ),
        ),
      );

      _titleCtrl.clear();
      _contentCtrl.clear();
      _clearExtractionSolution();

      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => EnglishPassageProductionScreen(passage: passage),
        ),
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('지문 저장 실패: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  int get _currentSentenceCount =>
      EnglishPassage.splitSentences(_contentCtrl.text).length;

  Future<void> _showAppendDialog() async {
    if (_isAiExtracting) return;
    final current = _currentSentenceCount;
    if (current >= PassageAppendUtils.maxSentences) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('지문은 최대 ${PassageAppendUtils.maxSentences}문장까지입니다.'),
        ),
      );
      return;
    }

    final choice = await PassageAppendSourceDialog.show(
      context,
      currentCount: current,
    );
    if (choice == null || !mounted) return;
    // 일반 OCR 선택지는 제거됨 → 항상 AI 지문 추출.
    await _runAiExtraction(choice.source, append: true);
  }

  /// 입력칸에 반영했으면 true. (빈 결과·추가 문장 없음·이어붙이기 별 거절이면 false)
  Future<bool> _applyCapturedText(
    String incoming, {
    required bool append,
    PassageAiExtractionResult? extracted,
    String? replaceSuccessMessage,
  }) async {
    if (incoming.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('인식된 지문이 없습니다.')));
      return false;
    }

    final existing = _contentCtrl.text;
    final hasExisting = existing.trim().isNotEmpty;
    final shouldAppend = append && hasExisting;

    final result = shouldAppend
        ? PassageAppendUtils.append(
            existingText: existing,
            incomingText: incoming,
          )
        : PassageAppendUtils.replace(incoming);

    final existingNorm = PassageTextNormalize.normalize(existing).trim();
    if (result.combinedText == existingNorm && result.addedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingNorm.isEmpty
                ? '인식된 지문이 없습니다.'
                : result.truncatedCount > 0
                ? '지문은 최대 ${PassageAppendUtils.maxSentences}문장까지입니다.'
                : '추가된 문장이 없습니다.',
          ),
        ),
      );
      return false;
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
      if (!ok || !mounted) return false;
    }

    _contentCtrl.text = result.combinedText;
    if (extracted != null && extracted.typoFixes.isNotEmpty) {
      _typoFixes = shouldAppend
          ? [..._typoFixes, ...extracted.typoFixes]
          : List<PassageTypoFix>.from(extracted.typoFixes);
    } else if (!shouldAppend) {
      _typoFixes = [];
    }
    if (!shouldAppend) {
      if (extracted != null) {
        _applyExtractionSolution(extracted);
      } else {
        _clearExtractionSolution();
      }
      if (_titleCtrl.text.trim().isEmpty) {
        final hint = extracted?.titleHint?.trim();
        if (hint != null && hint.isNotEmpty) {
          _titleCtrl.text = hint.length > 40
              ? '${hint.substring(0, 40)}...'
              : hint;
        } else {
          final preview = result.combinedText.replaceAll('\n', ' ').trim();
          _titleCtrl.text = preview.length > 40
              ? '${preview.substring(0, 40)}...'
              : preview;
        }
      }
    }

    final capNote = result.truncatedCount > 0
        ? ' 최대 ${PassageAppendUtils.maxSentences}문장만 남겼습니다.'
        : '';
    final starNote = result.starCost > 0 ? ' 노랑 별 ${result.starCost}개 사용.' : '';
    final typoNote = (extracted != null && extracted.typoFixes.isNotEmpty)
        ? ' 오타 ${extracted.typoFixes.length}곳 자동 교정: ${PassageTypoFixUtils.summary(extracted.typoFixes)}.'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          shouldAppend
              ? '이어붙이기 ${result.addedCount}문장 · 총 ${result.totalCount}문장.$starNote$capNote$typoNote 확인 후 저장하세요.'
              : '${replaceSuccessMessage ?? '인식이 완료되었습니다.'}$capNote$typoNote 내용을 확인 후 저장하세요.',
        ),
      ),
    );
    if (mounted) setState(() {});
    return true;
  }

  /// AI 지문 추출 성공 직후: 「바로 본문 학습으로 넘어갈까요?」
  ///
  /// 「넘어가기」 → 「지문 저장」과 같은 저장([_savePassage], 별 차감 없음) 후
  /// 「지문생산」 화면으로 이동. 「나중에」 → 닫고 이 화면에서 계속 편집.
  Future<void> _promptGoToPassageLearning() async {
    if (!mounted) return;
    const accent = Colors.greenAccent;
    var closed = false;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        void close(bool value) {
          if (closed) return;
          closed = true;
          Navigator.of(ctx).pop(value);
        }

        return CosmicDialogShell(
          title: '바로 본문 학습',
          accentColor: accent,
          maxWidth: 360,
          actions: [
            TextButton(
              onPressed: () => close(false),
              style: CosmicDialogShell.cancelButtonStyle,
              child: const Text('나중에'),
            ),
            FilledButton(
              onPressed: () => close(true),
              style: CosmicDialogShell.primaryButtonStyle(accent),
              child: const Text('넘어가기'),
            ),
          ],
          child: const Text(
            '바로 본문 학습으로 넘어갈까요?',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
          ),
        );
      },
    );
    if (go != true || !mounted) return;
    await _savePassage();
  }

  static const _extractionMinWords = 20;

  int _passageWordCount(PassageAiExtractionResult? result) {
    if (result == null) return 0;
    return EnglishPassage.toDisplayText(
      result.passage,
    ).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  bool _isValidExtraction(PassageAiExtractionResult? result) {
    if (result == null) return false;
    if (result.isProblemItem) {
      return result.passage.replaceAll(RegExp(r'\s'), '').length >= 8;
    }
    return _passageWordCount(result) >= _extractionMinWords;
  }

  Future<PassageAiExtractionResult?> _extractWithProvider({
    required XFile pickedFile,
    required CloudAIProvider provider,
    required String apiKey,
    required bool isFallback,
  }) async {
    return AiRequestRunner.runWithProgress<PassageAiExtractionResult?>(
      context: context,
      taskTitle: 'AI가 지문을 분석 중입니다.',
      accentColor: Colors.greenAccent,
      onStep: (step) async {
        step.report(
          AiRequestProgressSnapshot(
            taskTitle: 'AI가 지문을 분석 중입니다.',
            attempt: step.attempt,
            maxAttempts: step.maxAttempts,
            statusMessage: isFallback && step.attempt == 1
                ? 'AI가 지문을 다시 분석 중입니다...'
                : step.attempt == 1
                ? '이미지를 AI에 전송하고 지문을 분석 중입니다...'
                : '지문 인식이 충분하지 않아 다시 분석 중입니다...',
            gaps: const [AiRequestGap(label: '지문 추출', current: 0, target: 1)],
          ),
        );

        final extracted = await PassageAiExtractionService.instance
            .extractFromFile(pickedFile, apiKey, provider: provider);
        final wordCount = _passageWordCount(extracted);
        final ok = _isValidExtraction(extracted);
        final isComplete = ok || step.attempt >= step.maxAttempts;

        return AiRequestStepResult(
          value: extracted,
          isComplete: isComplete,
          shouldRetry: !ok && step.attempt < step.maxAttempts,
          gaps: [
            AiRequestGap(label: '지문 추출', current: ok ? 1 : 0, target: 1),
            if (!ok)
              AiRequestGap(
                label: '단어 수',
                current: wordCount,
                target: _extractionMinWords,
              ),
          ],
          statusMessage: ok
              ? 'AI 지문 분석 완료 ($wordCount단어)'
              : '지문이 짧거나 비어 있어 AI가 다시 분석 중입니다.',
        );
      },
    );
  }

  Future<void> _runAiExtraction(
    ImageSource source, {
    bool append = false,
  }) async {
    if (_isAiExtracting) return;

    await syncPreferredProviderFromConfiguredKeys(ref);
    final providers = await ensurePassageExtractionProviders(context, ref);
    if (!mounted || providers.isEmpty) return;

    setState(() => _isAiExtracting = true);

    final service = PassageAiExtractionService.instance;
    CloudAIProvider? lastProvider = providers.last;
    Object? lastError;
    var applied = false;

    try {
      final pickedFile = await service.pickImage(source);
      if (!mounted) return;
      if (pickedFile == null) return;

      // AI 호출 직전 노랑 별 차감 (실패해도 환급 없음). 호출 가능한 AI가 없으면 차감하지 않음.
      final hasCallableProvider = providers.any(
        (p) => callableCloudApiKey(ref, p) != null,
      );
      if (hasCallableProvider) {
        final paid = await WalletStarGate.trySpend(
          context: context,
          ref: ref,
          cost: StarEconomy.passageAiExtract,
          actionLabel: 'AI 지문 추출',
          category: StarLedgerCategory.enExtract,
        );
        if (!paid || !mounted) return;
      }

      PassageAiExtractionResult? result;

      for (var i = 0; i < providers.length; i++) {
        if (!mounted) return;
        final provider = providers[i];
        lastProvider = provider;
        final apiKey = callableCloudApiKey(ref, provider);
        if (apiKey == null) continue;

        try {
          final extracted = await _extractWithProvider(
            pickedFile: pickedFile,
            provider: provider,
            apiKey: apiKey,
            isFallback: i > 0,
          );
          if (_isValidExtraction(extracted)) {
            result = extracted;
            break;
          }
        } catch (e) {
          lastError = e;
          if (i < providers.length - 1) continue;
          rethrow;
        }
      }

      if (!mounted) return;
      if (!_isValidExtraction(result)) {
        final error = lastError;
        if (error != null) {
          await showCloudAiErrorDialog(
            context,
            error,
            provider: lastProvider,
            actionLabel: 'AI 지문 추출',
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('지문 추출에 실패했습니다. 더 선명한 사진으로 다시 시도해 주세요.'),
            ),
          );
        }
        return;
      }

      final extracted = result!;
      final modeLabel = switch (extracted.sourceType) {
        'problem_solved' => '문제 풀이 문장 + 해설',
        'exam_checked' =>
          extracted.hasSolution ? '체크된 정답 기준 지문 + 해설' : '체크된 정답 기준 지문',
        'exam_fallback' => '문제지에서 본문 추출',
        'plain_passage' => '본문 사진 인식',
        _ => extracted.isProblemItem ? '문제 풀이 문장' : 'AI 추출',
      };

      const providerNote = '';

      applied = await _applyCapturedText(
        extracted.passage,
        append: append,
        extracted: extracted,
        replaceSuccessMessage:
            'AI 지문 추출 완료$providerNote — $modeLabel.'
            '${extracted.hasSolution ? ' 해설 버튼에서 정답·풀이를 확인하세요.' : ''}',
      );
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: lastProvider,
          actionLabel: 'AI 지문 추출',
        );
      }
    } finally {
      if (mounted) setState(() => _isAiExtracting = false);
    }

    // 추출 성공(입력칸 반영)일 때만. 실패·취소·별 부족이면 [applied]가 false.
    if (applied && mounted) await _promptGoToPassageLearning();
  }

  void _showAiExtractionDialog() {
    final supported = PassageAiExtractionService.instance.isSupported;

    showDialog(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: 'AI 지문 추출',
        accentColor: Colors.greenAccent,
        showCloseButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '사진을 AI에 보내 영어 지문을 추출합니다.\n\n'
              '• 본문만 찍은 경우: 지문 그대로 추출\n'
              '• 문제지(독해 본문)인 경우: 체크된 정답에 맞는 지문을 복원\n'
              '• 단일 문제(빈칸·문법·어휘)인 경우: 풀이 완료 문장 + 정답·해설 제공\n'
              '  (해설 버튼에서 지문/해설 탭으로 확인)',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '사진 1장을 추출할 때마다 노랑 별 ${StarEconomy.passageAiExtract}개가 사용돼요. '
              '(추출에 실패해도 환급되지 않아요)',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
            if (supported)
              Row(
                children: [
                  Expanded(
                    child: StarBurstButton(
                      scale: ButtonScale.small,
                      onPressed: _isAiExtracting
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              _runAiExtraction(ImageSource.camera);
                            },
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, size: 18),
                            SizedBox(width: 6),
                            Text('카메라 촬영'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isAiExtracting
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              _runAiExtraction(ImageSource.gallery);
                            },
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('갤러리 선택'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.greenAccent,
                        side: const BorderSide(color: Colors.greenAccent),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                ],
              )
            else
              const Text(
                'AI 지문 추출은 웹을 제외한 앱에서 지원돼요.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  void _showExtractionSolutionDialog() {
    if (!_hasExtractionSolution) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => DefaultTabController(
        length: 2,
        child: CosmicDialogShell(
          title: '추출 결과',
          accentColor: Colors.lightBlueAccent,
          maxWidth: 520,
          child: SizedBox(
            height: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TabBar(
                  labelColor: Colors.lightBlueAccent,
                  unselectedLabelColor: Colors.white54,
                  indicatorColor: Colors.lightBlueAccent,
                  tabs: [
                    Tab(text: '지문'),
                    Tab(text: '해설'),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SelectableText(
                          _contentCtrl.text.trim().isEmpty
                              ? '(지문 없음)'
                              : _contentCtrl.text.trim(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_extractionAnswer?.trim().isNotEmpty ??
                                false) ...[
                              const Text(
                                '정답',
                                style: TextStyle(
                                  color: Colors.amberAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SelectableText(
                                _extractionAnswer!.trim(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (_extractionExplanation?.trim().isNotEmpty ??
                                false) ...[
                              const Text(
                                '풀이',
                                style: TextStyle(
                                  color: Colors.amberAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SelectableText(
                                _extractionExplanation!.trim(),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.55,
                                ),
                              ),
                            ],
                            if (!_hasExtractionSolution)
                              const Text(
                                '해설 정보가 없습니다.',
                                style: TextStyle(color: Colors.white54),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('닫기'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('문제데이터 생산소'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: const [
            EnglishStudioHelpButton(kind: EnglishStudioHelpKind.dataStudio),
          ],
        ),
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final contentMinLines = (constraints.maxHeight / 22)
                          .floor()
                          .clamp(6, 16);
                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),
                            const Text(
                              '새 지문 입력 (제목 + 내용)',
                              style: TextStyle(
                                color: Colors.amberAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              EnglishStudioHelpTexts.dataStudioStepHint,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _titleCtrl,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: '지문 제목 (선택)',
                                hintText: '예: The Little Prince - Chapter 1',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _contentCtrl,
                              minLines: contentMinLines,
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              textAlignVertical: TextAlignVertical.top,
                              decoration: const InputDecoration(
                                labelText: '지문 내용',
                                hintText: '영어 지문을 직접 입력하거나 AI 지문 추출을 사용하세요...',
                                helperText:
                                    'AI 추출은 문장 사이를 // 로 나눕니다. 직접 입력은 마침표 기준이며 Mr. Miss. 등은 한 문장으로 둡니다.',
                                border: OutlineInputBorder(),
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 8)),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final gap = scaledSpacing(context, 6);
                    final useTwoRows =
                        constraints.maxWidth < scaled(context, 500);
                    final itemWidth = useTwoRows
                        ? (constraints.maxWidth - gap) / 2
                        : null;

                    Widget sized(Widget child, {int flex = 1}) {
                      if (itemWidth != null) {
                        return SizedBox(width: itemWidth, child: child);
                      }
                      return Expanded(flex: flex, child: child);
                    }

                    final buttons = <Widget>[
                      sized(
                        StarBurstButton(
                          onPressed: _isSaving ? null : _savePassage,
                          scale: ButtonScale.small,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _isSaving ? '저장 중...' : '지문 저장',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        flex: 2,
                      ),
                      sized(
                        EnglishResponsiveCompactButton(
                          onPressed: _hasExtractionSolution
                              ? _showExtractionSolutionDialog
                              : null,
                          label: '해설',
                          foregroundColor: Colors.lightBlueAccent,
                          borderColor: _hasExtractionSolution
                              ? Colors.lightBlueAccent
                              : Colors.white24,
                        ),
                      ),
                      sized(
                        EnglishResponsiveCompactButton(
                          onPressed: _isAiExtracting ? null : _showAppendDialog,
                          label: '이어\n붙이기',
                          foregroundColor: Colors.orangeAccent,
                          borderColor: Colors.orangeAccent,
                        ),
                      ),
                      sized(
                        EnglishResponsiveCompactButton(
                          onPressed: _isAiExtracting
                              ? null
                              : _showAiExtractionDialog,
                          label: _isAiExtracting
                              ? 'AI가 지문을\n분석 중입니다.'
                              : 'AI 지문 추출',
                          footer: _isAiExtracting
                              ? null
                              : const EnglishStarCostLabel(
                                  cost: StarEconomy.passageAiExtract,
                                ),
                          foregroundColor: Colors.greenAccent,
                          borderColor: Colors.greenAccent,
                        ),
                      ),
                    ];

                    if (useTwoRows) {
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: buttons,
                      );
                    }

                    return Row(
                      children: [
                        for (var i = 0; i < buttons.length; i++) ...[
                          if (i > 0) SizedBox(width: gap),
                          buttons[i],
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  '※ 문제 생산 품질을 위해 15문장을 넘기지 않기를 권장합니다. 지문 분석은 최대 30문장까지 전체에 대해 할 수 있습니다. 이어붙이기는 추가 10문장당 노랑 별 1개입니다.',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const SizedBox(height: 4),
                const Text(
                  '※ 이어붙이기: 다음 페이지를 뒤에 붙임 · AI 지문 추출: 문제지·체크 표시 지원 · 추출 1회당 노랑 별 1개 (실패해도 환급 없음)',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
