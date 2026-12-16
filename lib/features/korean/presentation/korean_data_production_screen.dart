import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/ai_request_runner.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_analysis_mode.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/korean/data/korean_passage_extraction_service.dart';
import 'package:morpheusmath/features/korean/data/korean_passage_repository.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/presentation/korean_passage_production_screen.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/korean_studio_help_texts.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

class KoreanDataProductionScreen extends ConsumerStatefulWidget {
  const KoreanDataProductionScreen({super.key});

  @override
  ConsumerState<KoreanDataProductionScreen> createState() =>
      _KoreanDataProductionScreenState();
}

class _KoreanDataProductionScreenState
    extends ConsumerState<KoreanDataProductionScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  /// 비문학 분석실 경로: 소설·시는 UX에서 제외 (타입 정의는 유지).
  static const KoreanPassageKind _kind = KoreanPassageKind.nonfiction;
  bool _isSaving = false;
  bool _isAiExtracting = false;
  PassageAnalysisMode _analysisMode = PassageAnalysisMode.precise;

  bool get _captureBusy => _isAiExtracting;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final text = _contentCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('지문 내용을 입력해주세요.')));
      return;
    }
    setState(() => _isSaving = true);
    try {
      final passage = await ref
          .read(koreanPassageRepositoryProvider)
          .savePassage(
            text: text,
            title: _titleCtrl.text.trim().isEmpty
                ? null
                : _titleCtrl.text.trim(),
            passageKind: _kind,
          );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => KoreanPassageProductionScreen(passage: passage),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('지문 저장 실패: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _applyCapturedText(
    String incoming, {
    required bool append,
    String? titleHint,
    String? replaceSuccessMessage,
  }) {
    final text = KoreanSentenceUtils.joinParagraphs(incoming);
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('인식된 지문이 없습니다.')));
      return;
    }

    final existing = _contentCtrl.text;
    final shouldAppend = append && existing.trim().isNotEmpty;
    if (shouldAppend) {
      _contentCtrl.text = KoreanSentenceUtils.joinParagraphs(
        '${existing.trimRight()}\n$text',
      );
    } else {
      _contentCtrl.text = text;
      if (_titleCtrl.text.trim().isEmpty) {
        final hint = titleHint?.trim();
        if (hint != null && hint.isNotEmpty) {
          _titleCtrl.text = hint.length > 40 ? '${hint.substring(0, 40)}...' : hint;
        }
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          shouldAppend
              ? '이어붙이기 완료. 내용을 확인한 뒤 저장하세요.'
              : '${replaceSuccessMessage ?? '인식이 완료되었습니다.'} 내용을 확인한 뒤 저장하세요.',
        ),
      ),
    );
    setState(() {});
  }

  static const _maxMultiExtractImages = 10;
  static const _extractionMinChars = 40;

  bool _isValidExtraction(KoreanPassageExtractionResult? result) {
    if (result == null) return false;
    return result.passage.replaceAll(RegExp(r'\s'), '').length >=
        _extractionMinChars;
  }

  void _applyExtracted(
    KoreanPassageExtractionResult result, {
    required bool append,
    String? providerLabel,
  }) {
    _applyCapturedText(
      result.passage,
      append: append,
      titleHint: result.titleHint,
      replaceSuccessMessage: providerLabel == null
          ? 'AI 원문 지문 추출 완료.'
          : '$providerLabel AI 원문 지문 추출 완료.',
    );
  }

  Future<KoreanPassageExtractionResult?> _extractWithProvider({
    required List<XFile> files,
    required CloudAIProvider provider,
    required String apiKey,
    required bool isFallback,
    required String taskTitle,
  }) {
    final service = KoreanPassageExtractionService.instance;
    return AiRequestRunner.runWithProgress<KoreanPassageExtractionResult?>(
      context: context,
      taskTitle: taskTitle,
      accentColor: Colors.tealAccent,
      onStep: (step) async {
        final photoCount = files.length;
        step.report(
          AiRequestProgressSnapshot(
            taskTitle: taskTitle,
            attempt: step.attempt,
            maxAttempts: step.maxAttempts,
            statusMessage: isFallback && step.attempt == 1
                ? 'AI가 지문을 다시 분석 중입니다...'
                : step.attempt == 1
                ? (photoCount > 1
                      ? '사진 $photoCount장을 AI에 전송하는 중...'
                      : '이미지를 AI에 전송하는 중...')
                : '${step.attempt}차 재분석 — 지문 인식 재시도...',
            gaps: const [AiRequestGap(label: '지문 추출', current: 0, target: 1)],
          ),
        );

        final extracted = await service.extractFromFiles(
          files,
          apiKey,
          _kind,
          provider: provider,
        );
        final len =
            extracted?.passage.replaceAll(RegExp(r'\s'), '').length ?? 0;
        final ok = extracted != null && len >= _extractionMinChars;
        return AiRequestStepResult(
          value: extracted,
          isComplete: ok || step.attempt >= step.maxAttempts,
          shouldRetry: !ok && step.attempt < step.maxAttempts,
          gaps: [
            AiRequestGap(label: '지문 추출', current: ok ? 1 : 0, target: 1),
            if (!ok)
              AiRequestGap(
                label: '글자 수',
                current: len,
                target: _extractionMinChars,
              ),
          ],
          statusMessage: ok
              ? (photoCount > 1 ? '지문 추출 완료 ($photoCount장)' : '지문 추출 완료')
              : '${step.attempt}차 — 지문이 짧아 재분석합니다.',
        );
      },
    );
  }

  Future<void> _extractWithServerChain({
    required List<XFile> files,
    required String taskTitle,
    bool append = false,
  }) async {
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

    // AI 호출 직전 노랑 별 차감 (사진 여러 장도 1회 추출 = 1개, 실패해도 환급 없음).
    final paid = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.passageAiExtract,
      actionLabel: 'AI 지문 추출',
      category: StarLedgerCategory.koExtract,
    );
    if (!paid || !mounted) return;

    setState(() => _isAiExtracting = true);
    if (mode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    try {
      final result = await _extractWithProvider(
        files: files,
        provider: provider,
        apiKey: apiKey,
        isFallback: false,
        taskTitle: taskTitle,
      );

      if (!mounted) return;
      if (!_isValidExtraction(result)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('지문 추출 결과가 짧습니다. 더 선명한 사진으로 다시 시도해 주세요.'),
          ),
        );
        return;
      }
      _applyExtracted(
        result!,
        append: append,
        providerLabel: cloudAiProviderLabel(provider),
      );
      if (mode == PassageAnalysisMode.precise) {
        showPreciseAnalysisFallbackSnackBarIfNeeded(context);
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: provider,
          actionLabel: '국어 지문 추출',
        );
      }
    } finally {
      if (mounted) setState(() => _isAiExtracting = false);
    }
  }

  Future<void> _runAiExtractMulti({bool append = false}) async {
    if (_isAiExtracting) return;
    final service = KoreanPassageExtractionService.instance;
    if (!service.isSupported) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('사진 선택은 웹을 제외한 앱에서 지원됩니다.')));
      return;
    }

    final files = await service.pickMultipleImages(
      limit: _maxMultiExtractImages,
    );
    if (!mounted || files.isEmpty) return;
    await _extractWithServerChain(
      files: files,
      taskTitle: '국어 AI 지문추출 (여러 장)',
      append: append,
    );
  }

  Future<void> _runAiExtract(
    ImageSource source, {
    bool append = false,
  }) async {
    if (_isAiExtracting) return;
    final service = KoreanPassageExtractionService.instance;
    if (!service.isSupported) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('사진 선택은 웹을 제외한 앱에서 지원됩니다.')));
      return;
    }

    final file = await service.pickImage(source);
    if (!mounted || file == null) return;
    await _extractWithServerChain(
      files: [file],
      taskTitle: '국어 AI 지문추출',
      append: append,
    );
  }

  void _showAiExtractionDialog() {
    final supported = KoreanPassageExtractionService.instance.isSupported;
    showDialog<void>(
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
              '사진을 AI에 보내 비문학 지문 원문을 그대로 추출합니다.\n\n'
              '요약·재작성은 하지 않고, 사진 속 문장 순서를 유지합니다.\n'
              '• 한 장: 카메라 촬영 또는 갤러리 선택\n'
              '• 여러 장: 긴 지문이 사진에 나뉘어 있으면 순서대로 선택',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '추출 1회마다 노랑 별 ${StarEconomy.passageAiExtract}개가 사용돼요. '
              '(사진 여러 장도 한 번에 1개 · 추출에 실패해도 환급되지 않아요)',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
            if (supported) ...[
              Row(
                children: [
                  Expanded(
                    child: StarBurstButton(
                      scale: ButtonScale.small,
                      onPressed: _isAiExtracting
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              _runAiExtract(ImageSource.camera);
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
                              _runAiExtract(ImageSource.gallery);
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
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isAiExtracting
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        _runAiExtractMulti();
                      },
                icon: const Icon(Icons.collections_outlined, size: 18),
                label: const Text('사진 여러 장'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.greenAccent,
                  side: const BorderSide(color: Colors.greenAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else
              const Text(
                'AI 지문 추출은 웹을 제외한 앱에서 지원돼요.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  void _showAppendDialog() {
    if (_captureBusy) return;
    final aiSupported = KoreanPassageExtractionService.instance.isSupported;
    showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '지문 이어붙이기',
        accentColor: Colors.orangeAccent,
        showCloseButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '다음 페이지를 지금 입력한 지문 뒤에 붙입니다.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.45),
            ),
            const SizedBox(height: 10),
            Text(
              '사진을 AI 지문 추출로 읽어 뒤에 붙여요. '
              '추출 1회마다 노랑 별 ${StarEconomy.passageAiExtract}개가 사용돼요. '
              '(실패해도 환급되지 않아요)',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            if (aiSupported) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _runAiExtract(ImageSource.camera, append: true);
                      },
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('카메라 AI'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.greenAccent,
                        side: const BorderSide(color: Colors.greenAccent),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _runAiExtract(ImageSource.gallery, append: true);
                      },
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('갤러리 AI'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.greenAccent,
                        side: const BorderSide(color: Colors.greenAccent),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _runAiExtractMulti(append: true);
                },
                icon: const Icon(Icons.collections_outlined, size: 18),
                label: const Text('사진 여러 장 AI'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.greenAccent,
                  side: const BorderSide(color: Colors.greenAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else
              const Text(
                'AI 지문 추출은 웹을 제외한 앱에서 지원돼요.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPassageActions() {
    final buttonStyle = (Color color) => OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.8)),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          minimumSize: const Size(0, 34),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        );

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 5,
      runSpacing: 5,
      children: [
        OutlinedButton(
          onPressed: _isAiExtracting ? null : _showAiExtractionDialog,
          style: buttonStyle(Colors.greenAccent),
          child: Text(
            _isAiExtracting
                ? 'AI 분석 중...'
                : 'AI 지문 추출 (노랑별 ${StarEconomy.passageAiExtract})',
          ),
        ),
        OutlinedButton(
          onPressed: _captureBusy ? null : _showAppendDialog,
          style: buttonStyle(Colors.orangeAccent),
          child: const Text('지문 이어붙이기'),
        ),
        StarBurstButton(
          onPressed: _isSaving ? null : _save,
          scale: ButtonScale.small,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(_isSaving ? '저장 중...' : '지문 저장'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('비문학 지문 데이터'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: const [
            StudioHelpButton(content: KoreanStudioHelpTexts.dataStudio),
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Expanded(
                                  child: Text(
                                    '새 지문 입력 (제목 + 내용)',
                                    style: TextStyle(
                                      color: Colors.amberAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(child: _buildPassageActions()),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Chip(
                                label: Text(
                                  _kind.labelKo,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                backgroundColor: Colors.tealAccent.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _titleCtrl,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: '지문 제목 (선택)',
                                hintText: '예: 과학 글의 구조와 주장',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Expanded(
                                  child: Text(
                                    '지문 내용',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            TextField(
                              controller: _contentCtrl,
                              minLines: contentMinLines,
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              textAlignVertical: TextAlignVertical.top,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText:
                                    '비문학 지문을 입력하거나 AI 지문 추출·이어붙이기를 사용하세요...',
                                helperText:
                                    KoreanStudioHelpTexts.dataStudioInputHint,
                                helperMaxLines: 3,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
