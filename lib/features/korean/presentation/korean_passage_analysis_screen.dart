import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_ocr_service.dart';
import 'package:morpheusmath/core/services/passage_analysis_mode.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/korean_studio_help_texts.dart';
import 'package:morpheusmath/features/korean/data/korean_passage_repository.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/domain/korean_passage_structure.dart';
import 'package:morpheusmath/features/korean/domain/korean_prompts.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

class KoreanPassageAnalysisScreen extends ConsumerStatefulWidget {
  const KoreanPassageAnalysisScreen({
    super.key,
    required this.passage,
    this.difficulty = GradeBand.high,
    this.analysisMode = PassageAnalysisMode.precise,
  });

  final KoreanPassage passage;
  final GradeBand difficulty;
  final PassageAnalysisMode analysisMode;

  @override
  ConsumerState<KoreanPassageAnalysisScreen> createState() =>
      _KoreanPassageAnalysisScreenState();
}

class _KoreanPassageAnalysisScreenState
    extends ConsumerState<KoreanPassageAnalysisScreen> {
  static const _maxReferenceImages = 10;

  int _index = 0;
  final _segmentData = <int, Map<String, dynamic>>{};
  final _referenceImagePaths = <String>[];
  Map<String, dynamic>? _summary;
  bool _referenceImagesExpanded = false;
  bool _isAnalyzing = false;
  bool _isSummaryLoading = false;
  bool _fullAnalysisStarted = false;
  bool _batchAnalyzing = false;

  List<String> get _segments => widget.passage.segments;

  /// 비문학 분석은 입력된 지문 자체를 기준으로 진행하므로 참고 이미지 영역을
  /// 두지 않고 분석 패널이 화면을 최대한 사용하도록 한다.
  bool get _supportsReferenceImages =>
      widget.passage.passageKind != KoreanPassageKind.nonfiction;

  bool get _hasReferenceImages => _referenceImagePaths.isNotEmpty;
  bool get _busy => _isAnalyzing || _isSummaryLoading;

  @override
  void initState() {
    super.initState();
    _loadSavedAnalysis();
    final hasPendingAnalysis = _segmentData.length < _segments.length ||
        _summary == null ||
        !_isValidSummary(_summary!);
    if (_segments.isNotEmpty && hasPendingAnalysis) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startFullAnalysis();
      });
    }
  }

  void _loadSavedAnalysis() {
    final analysis = widget.passage.aiProblemBanks?['analysis'];
    if (analysis is! Map) return;

    final summary = analysis['passageSummary'];
    if (summary is Map) {
      final parsed = Map<String, dynamic>.from(summary);
      // 빈 객체 {} 는 요약 실패/미완료로 보고 다시 생성한다.
      _summary = _isValidSummary(parsed) ? parsed : null;
    }

    final segs = analysis['segmentAnalyses'];
    if (segs is Map) {
      for (final entry in segs.entries) {
        final idx = int.tryParse(entry.key.toString());
        if (idx != null && entry.value is Map) {
          _segmentData[idx] = _normalizeSegmentAnalysis(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }
  }

  Future<CloudAIProvider?> _ensureApi() async {
    final provider = widget.analysisMode.provider;
    final ok = await ensureCloudApiKeyFor(context, ref, provider);
    if (!ok) return null;
    return provider;
  }

  Future<List<VisionImageInput>> _loadReferenceImages() async {
    if (!_supportsReferenceImages) return const [];
    final images = <VisionImageInput>[];
    for (final path in _referenceImagePaths) {
      final bytes = await File(path).readAsBytes();
      images.add(
        VisionImageInput(
          bytes: Uint8List.fromList(bytes),
          mimeType: _mimeTypeFromPath(path),
        ),
      );
    }
    return images;
  }

  String _mimeTypeFromPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _pickReferenceImages() async {
    if (!PassageOcrService.instance.isImagePickSupported) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사진 선택은 웹을 제외한 앱에서 지원됩니다.')),
      );
      return;
    }

    try {
      final remaining = _maxReferenceImages - _referenceImagePaths.length;
      if (remaining <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('참고 사진은 최대 $_maxReferenceImages장까지 추가할 수 있습니다.')),
        );
        return;
      }

      final picked =
          await PassageOcrService.instance.pickMultipleImages(limit: remaining);
      if (!mounted || picked.isEmpty) return;

      setState(() {
        for (final file in picked) {
          if (_referenceImagePaths.length >= _maxReferenceImages) break;
          _referenceImagePaths.add(file.path);
        }
        _referenceImagesExpanded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '참고 사진 ${_referenceImagePaths.length}장 선택됨. 순서대로 분석에 반영됩니다.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('사진 선택 실패: $e')),
      );
    }
  }

  Future<void> _captureReferenceImage() async {
    if (!PassageOcrService.instance.isImagePickSupported) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('카메라 촬영은 웹을 제외한 앱에서 지원됩니다.')),
      );
      return;
    }

    if (_referenceImagePaths.length >= _maxReferenceImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('참고 사진은 최대 $_maxReferenceImages장까지 추가할 수 있습니다.')),
      );
      return;
    }

    try {
      final picked = await PassageOcrService.instance.pickImage(ImageSource.camera);
      if (!mounted || picked == null) return;
      setState(() {
        _referenceImagePaths.add(picked.path);
        _referenceImagesExpanded = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('참고 사진 ${_referenceImagePaths.length}장 선택됨. 분석에 반영됩니다.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('카메라 촬영 실패: $e')),
      );
    }
  }

  void _removeReferenceImage(int index) {
    setState(() => _referenceImagePaths.removeAt(index));
  }

  Future<bool> _spendAnalysisStars(int count) {
    return WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: count * StarEconomy.koreanPassageAnalysisPerSegment,
      actionLabel: '국어 지문 전체 분석',
      kind: StarKind.yellow,
      category: StarLedgerCategory.koAnalyze,
      contentId: widget.passage.id,
      requireConfirm: true,
    );
  }

  Future<void> _startFullAnalysis() async {
    if (_fullAnalysisStarted || _busy || _segments.isEmpty) return;
    _fullAnalysisStarted = true;
    _batchAnalyzing = true;
    if (widget.analysisMode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    try {
      // 전체 흐름을 먼저 잡아야 문장별 분석을 읽을 때 방향을 잃지 않는다.
      // 요약 호출은 문장별 별 소모에 포함하지 않고, 기존 분석 정책을 유지한다.
      if (_summary == null || !_isValidSummary(_summary!)) {
        await _analyzeSummary();
      }
      final pending = [
        for (var i = 0; i < _segments.length; i++)
          if (!_segmentData.containsKey(i) || !_isValidSegmentAnalysis(_segmentData[i]!)) i,
      ];
      if (pending.isNotEmpty && !await _spendAnalysisStars(pending.length)) {
        _fullAnalysisStarted = false;
        return;
      }
      for (final i in pending) {
        await _analyzeSegment(i, charge: false);
      }
      if (_summary == null || !_isValidSummary(_summary!)) {
        await _analyzeSummary();
      }
      final completed =
          (_summary != null && _isValidSummary(_summary!)) ||
          _segmentData.values.any(_isValidSegmentAnalysis);
      if (completed &&
          mounted &&
          widget.analysisMode == PassageAnalysisMode.precise) {
        showPreciseAnalysisFallbackSnackBarIfNeeded(context);
      }
    } finally {
      _batchAnalyzing = false;
    }
  }

  Future<void> _analyzeSegment(
    int i, {
    bool force = false,
    bool charge = true,
  }) async {
    if (!force &&
        _segmentData.containsKey(i) &&
        _isValidSegmentAnalysis(_segmentData[i]!)) {
      return;
    }
    if (charge && !await _spendAnalysisStars(1)) return;
    final provider = await _ensureApi();
    if (provider == null) return;
    if (!_batchAnalyzing &&
        widget.analysisMode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    if (mounted) setState(() => _isAnalyzing = true);
    try {
      final images = await _loadReferenceImages();
      final raw = await _generateWithProvider(
        provider: provider,
        prompt: KoreanPrompts.segmentAnalysisPrompt(
          passage: widget.passage,
          index: i,
          difficulty: widget.difficulty,
          hasReferenceImages: images.isNotEmpty,
        ),
        images: images,
      );
      final parsed = _normalizeSegmentAnalysis(_parseJson(raw));
      if (!_isValidSegmentAnalysis(parsed)) {
        throw StateError('AI가 국어 문장 분석을 완성된 형식으로 반환하지 않았습니다. 다시 시도해 주세요.');
      }
      _segmentData[i] = parsed;
      await _persist();
      if (mounted) setState(() {});
      if (!_batchAnalyzing &&
          mounted &&
          widget.analysisMode == PassageAnalysisMode.precise) {
        showPreciseAnalysisFallbackSnackBarIfNeeded(context);
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: provider,
          mentionWifi: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _analyzeSummary({bool force = false}) async {
    if (!force && _summary != null && _isValidSummary(_summary!)) return;
    final provider = await _ensureApi();
    if (provider == null) return;
    if (!_batchAnalyzing &&
        widget.analysisMode == PassageAnalysisMode.precise) {
      beginPreciseAnalysisFallbackWatch();
    }
    if (mounted) setState(() => _isSummaryLoading = true);
    try {
      final images = await _loadReferenceImages();
      final raw = await _generateWithProvider(
        provider: provider,
        prompt: KoreanPrompts.passageSummaryPrompt(
          passage: widget.passage,
          difficulty: widget.difficulty,
          hasReferenceImages: images.isNotEmpty,
        ),
        maxTokens: 4000,
        images: images,
      );
      var parsed = _parseJson(raw);
      if (!_isValidSummary(parsed)) {
        final retryRaw = await _generateWithProvider(
          provider: provider,
          prompt: KoreanPrompts.passageSummaryPrompt(
            passage: widget.passage,
            difficulty: widget.difficulty,
            hasReferenceImages: images.isNotEmpty,
          ),
          maxTokens: 4000,
          images: images,
        );
        parsed = _parseJson(retryRaw);
      }
      if (!_isValidSummary(parsed)) {
        throw StateError('AI가 국어 지문 요약을 완성된 형식으로 반환하지 않았습니다. 다시 시도해 주세요.');
      }
      _summary = parsed;
      await _persist();
      if (mounted) setState(() {});
      if (!_batchAnalyzing &&
          mounted &&
          widget.analysisMode == PassageAnalysisMode.precise) {
        showPreciseAnalysisFallbackSnackBarIfNeeded(context);
      }
    } catch (e) {
      if (mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: provider,
          mentionWifi: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSummaryLoading = false);
    }
  }

  Future<String> _generateWithProvider({
    required CloudAIProvider provider,
    required String prompt,
    int maxTokens = 1500,
    List<VisionImageInput> images = const [],
  }) {
    if (images.isNotEmpty) {
      return generateCloudWithImages(
        ref,
        provider: provider,
        prompt: prompt,
        images: images,
        maxTokens: maxTokens,
      );
    }
    return generateCloudText(
      ref,
      provider: provider,
      prompt: prompt,
      maxTokens: maxTokens,
    );
  }

  Future<void> _persist() async {
    final banks = Map<String, dynamic>.from(widget.passage.aiProblemBanks ?? {});
    banks['analysis'] = {
      'passageSummary':
          (_summary != null && _isValidSummary(_summary!)) ? _summary : null,
      'passageStructure':
          (_summary != null && _isValidSummary(_summary!))
              ? KoreanPassageStructure.fromSummary(_summary!)?.toJson()
              : null,
      'segmentAnalyses': {
        for (final e in _segmentData.entries) '${e.key}': e.value,
      },
      'passageKind': widget.passage.passageKind.storageValue,
      'analysisMode': widget.analysisMode.name,
      'aiProvider': widget.analysisMode.provider.name,
      'schemaVersion': 4,
      'promptVersion': 'korean-analysis-v4-structure',
    };
    final updated = widget.passage.copyWith(aiProblemBanks: banks);
    await ref.read(koreanPassageRepositoryProvider).updatePassage(updated);
  }

  Map<String, dynamic> _parseJson(String raw) {
    try {
      final s = raw.indexOf('{');
      final e = raw.lastIndexOf('}');
      if (s == -1 || e <= s) return {};
      return Map<String, dynamic>.from(jsonDecode(raw.substring(s, e + 1)));
    } catch (_) {
      return {};
    }
  }

  Map<String, dynamic> _normalizeSegmentAnalysis(Map<String, dynamic> data) {
    if (data.isEmpty) return data;
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return <Map<String, dynamic>>[];
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    final normalized = Map<String, dynamic>.from(data);
    normalized['vocab'] = mapList(data['vocab']);
    normalized['structure'] = mapList(data['structure']);
    if (data.containsKey('keyConcepts')) {
      normalized['keyConcepts'] = (data['keyConcepts'] is List)
          ? (data['keyConcepts'] as List).map((e) => e.toString()).toList()
          : <String>[];
    }
    if (data.containsKey('evidence')) {
      normalized['evidence'] = (data['evidence'] is List)
          ? (data['evidence'] as List).map((e) => e.toString()).toList()
          : <String>[];
    }
    if (data.containsKey('questionHooks')) {
      normalized['questionHooks'] = (data['questionHooks'] is List)
          ? (data['questionHooks'] as List).map((e) => e.toString()).toList()
          : <String>[];
    }
    return normalized;
  }

  bool _isValidSegmentAnalysis(Map<String, dynamic> data) {
    if (data.isEmpty) return false;
    final meaning = (data['meaning'] ?? '').toString().trim();
    final vocab = data['vocab'] is List ? data['vocab'] as List : const [];
    final structure = data['structure'] is List
        ? data['structure'] as List
        : const [];
    if (meaning.isEmpty && vocab.isEmpty && structure.isEmpty) {
      return false;
    }
    // 구버전 분석은 기존 세 필드만으로도 계속 표시한다.
    final hasV2Fields = data.containsKey('role') ||
        data.containsKey('evidence') ||
        data.containsKey('questionHooks');
    if (!hasV2Fields) return true;
    final role = (data['role'] ?? '').toString().trim();
    final evidence = data['evidence'] is List ? data['evidence'] as List : const [];
    return role.isNotEmpty && evidence.isNotEmpty;
  }

  bool _isValidSummary(Map<String, dynamic> data) {
    if (data.isEmpty || (data['overallSummary'] ?? '').toString().trim().isEmpty) {
      return false;
    }
    if (widget.passage.passageKind == KoreanPassageKind.nonfiction) {
      final tips = data['examTips'];
      if (tips is! List || tips.length < 2) return false;
      final validTips = tips
          .whereType<Map>()
          .where((tip) =>
              (tip['statement'] ?? '').toString().trim().isNotEmpty &&
              (tip['explanation'] ?? '').toString().trim().isNotEmpty)
          .length;
      if (validTips < 2) return false;
    }
    // 비문학은 새 O/X 출제 포인트까지 있어야 최신 분석으로 인정한다.
    return true;
  }

  Widget _buildReferenceImagePanel() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_library_outlined, size: 18, color: Colors.tealAccent),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '참고 사진 (여러 장 가능)',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Flexible(
                child: Wrap(
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: _busy ? null : _captureReferenceImage,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: const Text('촬영'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.tealAccent,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _busy ? null : _pickReferenceImages,
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                      label: const Text('사진 추가'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.tealAccent,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: _referenceImagesExpanded ? '참고 사진 접기' : '참고 사진 펼치기',
                onPressed: () => setState(
                  () => _referenceImagesExpanded = !_referenceImagesExpanded,
                ),
                icon: Icon(
                  _referenceImagesExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          if (_referenceImagesExpanded) ...[
            const Text(
              '분석·해설 내용이 길면 교재·해설지 사진을 순서대로 여러 장 올리세요.',
              style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.35),
            ),
          ],
          if (!_referenceImagesExpanded && _hasReferenceImages)
            Text(
              '참고 사진 ${_referenceImagePaths.length}장 · 펼쳐서 관리',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          if (_referenceImagesExpanded && _referenceImagePaths.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _referenceImagePaths.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_referenceImagePaths[i]),
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: -6,
                        right: -6,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.black87,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            iconSize: 14,
                            onPressed: _busy ? null : () => _removeReferenceImage(i),
                            icon: const Icon(Icons.close, color: Colors.white70),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.passage.passageKind == KoreanPassageKind.poetry ? '시행' : '문장';
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('지문 분석 · ${widget.passage.passageKind.labelKo}'),
          actions: const [
            StudioHelpButton(content: KoreanStudioHelpTexts.analysis),
          ],
        ),
        body: EnglishContentScaler(
          child: Column(
            children: [
              if (_busy)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amberAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6)),
                  ),
                  child: const Text(
                    KoreanStudioHelpTexts.analysisBusyHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.amberAccent, fontSize: 12, height: 1.35),
                  ),
                ),
              if (_supportsReferenceImages) _buildReferenceImagePanel(),
              if (_supportsReferenceImages && _hasReferenceImages)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '참고 사진 ${_referenceImagePaths.length}장이 분석에 반영됩니다.',
                    style: const TextStyle(color: Colors.tealAccent, fontSize: 11),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: responsivePadding(context),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = !useSideBySideLearningLayout(context, constraints.maxWidth);
                      final content = compact
                          ? Column(
                              children: [
                                SizedBox(
                                  height: constraints.maxHeight < 620 ? 190 : 240,
                                  child: _buildPassagePanel(),
                                ),
                                Container(
                                  height: 2,
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  color: Colors.greenAccent.withValues(alpha: 0.28),
                                ),
                                Expanded(child: _buildAnalysisPanel(unit)),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 5, child: _buildPassagePanel()),
                                Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(horizontal: 10),
                                  color: Colors.greenAccent.withValues(alpha: 0.28),
                                ),
                                Expanded(
                                  flex: 6,
                                  child: _buildAnalysisPanel(unit),
                                ),
                              ],
                            );
                      return Stack(
                        children: [
                          ChalkboardFrame(
                            padding: const EdgeInsets.all(10),
                            child: content,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _currentUnit =>
      widget.passage.passageKind == KoreanPassageKind.poetry ? '시행' : '문장';

  Widget _buildPassagePanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '국어 지문 · ${widget.passage.passageKind.labelKo}',
                style: const TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            PassageFontScaleControls(compact: true),
            const SizedBox(width: 4),
            IconButton(
              tooltip: '본문 전체 보기',
              onPressed: _showFullPassageDialog,
              icon: const Icon(Icons.fullscreen, color: Colors.amberAccent),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: _segments.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final selected = i == _index;
              return InkWell(
                onTap: () => setState(() => _index = i),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF3A5A4A)
                        : const Color(0xFF2A4035).withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected
                          ? Colors.amberAccent
                          : Colors.greenAccent.withValues(alpha: 0.28),
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    '${i + 1}. ${_segments[i]}',
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.45,
                      fontSize: scaledFont(context, 13) *
                          ref.watch(passagePanelFontScaleProvider),
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showFullPassageDialog() async {
    if (_segments.isEmpty) return;
    final passageScale = ref.read(passagePanelFontScaleProvider);
    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '본문 전체 보기',
        accentColor: Colors.amberAccent,
        maxWidth: 720,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SelectableText.rich(
              TextSpan(
                children: [
                  for (var i = 0; i < _segments.length; i++)
                    TextSpan(
                      text: '${i + 1}. ${_segments[i]}\n\n',
                      style: TextStyle(
                        color: i == _index ? Colors.amberAccent : Colors.white,
                        fontSize: scaledFont(context, 14) * passageScale,
                        height: 1.55,
                        fontWeight:
                            i == _index ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisPanel(String unit) {
    final data = _segmentData[_index];
    final contentScale = ref.watch(contentFontScaleProvider);
    final analysisScale = ref.watch(analysisPanelFontScaleProvider);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(contentScale * analysisScale),
      ),
      child: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: AnalysisFontScaleControls(compact: true),
            ),
            TabBar(
            isScrollable: false,
            tabAlignment: TabAlignment.fill,
            dividerHeight: 0,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: Colors.tealAccent,
            labelColor: Colors.tealAccent,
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
              const Tab(text: '전체 요약'),
              Tab(text: '$unit 핵심'),
              const Tab(text: '어휘·구조'),
              const Tab(text: '출제 포인트'),
            ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Stack(
                children: [
                  TabBarView(
                    children: [
                      _buildSummaryPane(),
                      _buildSegmentPane(unit),
                      _buildVocabularyStructurePane(data),
                      _buildQuestionHooksPane(data),
                    ],
                  ),
                  if (_busy)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        color: const Color(0xFF1B3328).withValues(alpha: 0.94),
                        child: Text(
                          _isSummaryLoading
                              ? 'AI가 전체 요약을 생성 중입니다...'
                              : 'AI가 $_currentUnit을 분석 중입니다...',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.tealAccent,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVocabularyStructurePane(Map<String, dynamic>? data) {
    if (data == null) {
      return Center(
        child: TextButton(
          onPressed: _busy ? null : () => _analyzeSegment(_index),
          child: const Text('이 구간 어휘·구조 분석 생성'),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _busy ? null : () => _analyzeSegment(_index, force: true),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('재분석'),
          ),
        ),
        const Text(
            '어휘',
            style: TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          ...((data['vocab'] as List?) ?? const []).map((item) {
            final word = (item['word'] ?? '').toString();
            final meaning = (item['meaning'] ?? '').toString();
            final note = (item['note'] ?? '').toString().trim();
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '$word — $meaning${note.isEmpty ? '' : '\n$note'}',
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
            );
          }),
          const SizedBox(height: 12),
          const Text(
            '구조·표현',
            style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          ...((data['structure'] as List?) ?? const []).map((item) {
            final point = (item['point'] ?? '').toString();
            final analysis = (item['analysis'] ?? '').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '$point: $analysis',
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _questionHookLabel(String raw) {
    final key = raw.trim().toLowerCase().replaceAll('-', '_');
    return switch (key) {
      'theme' => '주제·중심 내용',
      'content_match' || 'content' => '내용 일치·불일치',
      'content_mismatch' => '내용 불일치',
      'blank' => '빈칸 추론',
      'viewpoint' => '관점·태도',
      'gist' => '요지·핵심 주장',
      'vocabulary' => '어휘 의미',
      'structure' => '글의 구조',
      'character' => '인물의 말·행동',
      'expression_fiction' => '문학 표현',
      'narration' => '서술 방식',
      'speaker' => '화자·말하는 이',
      'expression_poetry' => '시어·표현',
      'line_meaning' => '구절의 의미',
      'line_relation' => '구절의 관계',
      _ => raw,
    };
  }

  String _questionHookText(dynamic item) {
    if (item is Map) {
      final label = (item['label'] ?? item['type'] ?? item['hookType'] ?? '').toString();
      final detail = (item['point'] ?? item['hook'] ?? item['question'] ?? '').toString();
      if (label.isNotEmpty && detail.isNotEmpty) {
        return '${_questionHookLabel(label)} · $detail';
      }
      if (detail.isNotEmpty) return _questionHookLabel(detail);
      if (label.isNotEmpty) return _questionHookLabel(label);
    }
    final value = item.toString();
    return _questionHookLabel(value);
  }

  Widget _buildQuestionHooksPane(Map<String, dynamic>? data) {
    if (data == null) {
      return Center(
        child: TextButton(
          onPressed: _busy ? null : () => _analyzeSegment(_index),
          child: Text('현재 구간 분석 생성'),
        ),
      );
    }
    final concepts = (data['keyConcepts'] as List?) ?? const [];
    final hooks = (data['questionHooks'] as List?) ?? const [];
    final evidence = (data['evidence'] as List?) ?? const [];
    if (concepts.isEmpty && hooks.isEmpty && evidence.isEmpty) {
      return const Center(
        child: Text(
          '이 구간에서 발견된 출제 포인트가 없습니다.',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _busy ? null : () => _analyzeSegment(_index, force: true),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('재분석'),
            ),
          ),
          if (concepts.isNotEmpty) ...[
            const Text('핵심 개념', style: TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            for (final item in concepts)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('· ${item is Map ? (item['label'] ?? item['concept'] ?? item).toString() : item}', style: const TextStyle(color: Colors.white70, height: 1.35)),
              ),
            const SizedBox(height: 12),
          ],
          if (hooks.isNotEmpty) ...[
            const Text('문제화 포인트', style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            for (final item in hooks)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text('· ${_questionHookText(item)}', style: const TextStyle(color: Colors.white70, height: 1.4)),
              ),
            const SizedBox(height: 12),
          ],
          if (evidence.isNotEmpty) ...[
            const Text('근거 문장', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            for (final item in evidence)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('“${item is Map ? (item['quote'] ?? item).toString() : item}”', style: const TextStyle(color: Colors.white70, height: 1.35)),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSegmentPane(String unit) {
    if (_segments.isEmpty) {
      return const Center(child: Text('분석할 문장이 없습니다.'));
    }
    final data = _segmentData[_index];
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _index > 0 ? () => setState(() => _index--) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text('${_index + 1} / ${_segments.length}', style: const TextStyle(color: Colors.white)),
            IconButton(
              onPressed: _index < _segments.length - 1 ? () => setState(() => _index++) : null,
              icon: const Icon(Icons.chevron_right),
            ),
            TextButton(
              onPressed: _busy ? null : () => _analyzeSegment(_index, force: true),
              child: Text('$unit 분석'),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_segments[_index], style: const TextStyle(color: Colors.amberAccent)),
                const SizedBox(height: 12),
                if (data == null)
                  TextButton(
                    onPressed: _busy ? null : () => _analyzeSegment(_index),
                    child: Text(_hasReferenceImages ? '$unit 분석 생성 (사진 반영)' : '$unit 분석 생성'),
                  )
                else ...[
                  Text(
                    (data['meaning'] ?? '').toString(),
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  if ((data['role'] ?? '').toString().trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      '문장 역할 · ${(data['role'] ?? '').toString()}',
                      style: const TextStyle(
                        color: Colors.tealAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if ((data['relationToPrevious'] ?? '').toString().trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        '앞 구간과의 관계 · ${(data['relationToPrevious'] ?? '').toString()}',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ),
                  if ((data['evidence'] as List?)?.isNotEmpty == true) ...[
                    const SizedBox(height: 10),
                    const Text(
                      '문제 근거',
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final evidence in (data['evidence'] as List))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '“${evidence.toString()}”',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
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

  Widget _buildSummaryPane() {
    if (_summary == null) {
      return Center(
        child: ElevatedButton(
          onPressed: _busy ? null : _analyzeSummary,
          child: Text(
            _hasReferenceImages
                ? '전체 요약·출제포인트 생성 (사진 반영)'
                : '전체 요약·출제포인트 생성',
          ),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _busy ? null : () => _analyzeSummary(force: true),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('요약 재생성'),
            ),
          ),
          Text(
            (_summary!['overallSummary'] ?? '').toString(),
            style: const TextStyle(color: Colors.white, height: 1.55),
          ),
          if ((_summary!['easyExplanation'] ?? '').toString().trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              '쉬운 설명',
              style: TextStyle(
                color: Colors.greenAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF294638).withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.greenAccent.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                (_summary!['easyExplanation'] ?? '').toString(),
                style: const TextStyle(color: Colors.white, height: 1.55),
              ),
            ),
          ],
          if ((_summary!['keyPoints'] as List?)?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            const Text(
              '핵심 개념',
              style: TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            for (final point in (_summary!['keyPoints'] as List))
              if (point is Map)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '· ${(point['label'] ?? '').toString()}  ${(point['description'] ?? '').toString()}',
                    style: const TextStyle(color: Colors.white70, height: 1.35),
                  ),
                ),
          ],
          if ((_summary!['coreClaims'] as List?)?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            const Text(
              '주장·근거',
              style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            for (final claim in (_summary!['coreClaims'] as List))
              if (claim is Map)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '· ${(claim['claim'] ?? '').toString()}\n  근거: ${(claim['evidence'] ?? '').toString()}',
                    style: const TextStyle(color: Colors.white70, height: 1.35),
                  ),
                ),
          ],
          if (_summary!['examTips'] is List &&
              (_summary!['examTips'] as List).isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              '지문으로 확인하는 O/X 출제 포인트',
              style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            for (final tip in (_summary!['examTips'] as List).take(2))
              if (tip is Map)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFF152B35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            (tip['answer'] ?? '').toString().toUpperCase() == 'O' ? 'O' : 'X',
                            style: TextStyle(
                              color: (tip['answer'] ?? '').toString().toUpperCase() == 'O'
                                  ? Colors.lightGreenAccent
                                  : Colors.redAccent,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              (tip['statement'] ?? '').toString(),
                              style: const TextStyle(color: Colors.white, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '해설: ${(tip['explanation'] ?? '').toString()}',
                        style: const TextStyle(color: Colors.white70, height: 1.4),
                      ),
                      if ((tip['evidence'] ?? '').toString().trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '근거: ${(tip['evidence'] ?? '').toString()}',
                            style: const TextStyle(color: Colors.amberAccent, height: 1.35),
                          ),
                        ),
                    ],
                  ),
                ),
          ] else if ((_summary!['examTips'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('출제 포인트', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              (_summary!['examTips'] ?? '').toString(),
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
