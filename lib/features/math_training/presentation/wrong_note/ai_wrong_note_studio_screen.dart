import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/ai_wrong_note_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/wrong_note_ai_service.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_question_text.dart';

class AiWrongNoteStudioScreen extends ConsumerStatefulWidget {
  const AiWrongNoteStudioScreen({super.key, this.recordKey});

  final String? recordKey;

  @override
  ConsumerState<AiWrongNoteStudioScreen> createState() =>
      _AiWrongNoteStudioScreenState();
}

class _AiWrongNoteStudioScreenState
    extends ConsumerState<AiWrongNoteStudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _titleCtrl = TextEditingController();
  final _picker = ImagePicker();
  List<AiPhotoWrongNote> _items = [];
  var _index = 0;
  var _busy = false;

  AiPhotoWrongNote get _current => _items[_index];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabs.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(aiWrongNoteRepositoryProvider);
    var items = repo.loadAll();
    final key = widget.recordKey;
    var idx = (key != null && key.isNotEmpty)
        ? items.indexWhere((e) => e.id == key)
        : -1;
    if (idx < 0) {
      final blank = AiPhotoWrongNote.blank();
      await repo.upsert(blank);
      ref.read(aiWrongNoteRefreshProvider.notifier).refresh();
      items = repo.loadAll();
      idx = items.indexWhere((e) => e.id == blank.id);
      if (idx < 0) {
        items = [blank, ...items];
        idx = 0;
      }
    }
    _titleCtrl.text = items[idx].title ?? '';
    if (mounted) {
      setState(() {
        _items = items;
        _index = idx;
      });
    }
  }

  Future<void> _persist(AiPhotoWrongNote next) async {
    await ref.read(aiWrongNoteRepositoryProvider).upsert(next);
    ref.read(aiWrongNoteRefreshProvider.notifier).refresh();
    if (!mounted) return;
    setState(() {
      _items = [
        for (final n in _items)
          if (n.id == next.id) next else n,
      ];
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final shot = await _picker.pickImage(
      source: source,
      imageQuality: 88,
      maxWidth: 2400,
    );
    if (shot == null || !mounted) return;
    final bytes = await shot.readAsBytes();
    final ext = shot.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final path = await ref.read(aiWrongNoteRepositoryProvider).saveImageBytes(
          noteId: _current.id,
          bytes: bytes,
          ext: ext,
        );
    await _persist(_current.copyWith(imagePath: path));
  }

  Future<void> _runAnalysis() async {
    if (_busy) return;
    if (!_current.hasImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 문제 사진을 찍어 주세요.')),
      );
      return;
    }
    final file = File(_current.imagePath!);
    if (!await file.exists()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사진 파일을 찾을 수 없습니다. 다시 찍어 주세요.')),
      );
      return;
    }
    if (!mounted) return;
    final providers = await ensureMathAnalysisProviders(context, ref);
    if (!mounted) return;
    if (providers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('서버 AI를 쓰려면 로그인해 주세요.')),
      );
      return;
    }
    final spent = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.aiWrongNoteAnalysis,
      actionLabel: 'AI 오답 분석',
      kind: StarKind.yellow,
      requireConfirm: true,
      category: StarLedgerCategory.aiWrongNote,
    );
    if (!spent || !mounted) return;

    setState(() => _busy = true);
    try {
      final bytes = Uint8List.fromList(await file.readAsBytes());
      final mime = _current.imagePath!.toLowerCase().endsWith('.png')
          ? 'image/png'
          : 'image/jpeg';
      WrongNoteAiResult? result;
      Object? lastError;
      for (var i = 0; i < providers.length; i++) {
        final provider = providers[i];
        try {
          result = await WrongNoteAiService.analyzeImage(
            provider: provider,
            apiKey: callableCloudApiKey(ref, provider) ?? '',
            imageBytes: bytes,
            mimeType: mime,
          );
          lastError = null;
          break;
        } catch (e) {
          lastError = e;
        }
      }
      if (result == null) {
        throw lastError ?? StateError('AI 분석에 실패했습니다.');
      }
      final next = _current.copyWith(
        title: result.title,
        summary: result.summary,
        detail: result.detail,
      );
      _titleCtrl.text = next.title ?? '';
      await _persist(next);
      if (mounted) _tabs.animateTo(0);
    } catch (e) {
      await ref.read(gamificationRepositoryProvider).addStars(
            StarKind.yellow,
            StarEconomy.aiWrongNoteAnalysis,
            category: StarLedgerCategory.refund,
            labelKo: 'AI 오답노트 환급',
          );
      ref.invalidate(gamificationRepositoryProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('분석 실패: $e\nWi-Fi 연결을 확인한 뒤 다시 시도해 주세요.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _flushTitle() async {
    final t = _titleCtrl.text.trim();
    if (t == (_current.title ?? '')) return;
    await _persist(_current.copyWith(title: t));
  }

  Future<void> _goPrev() async {
    if (_index <= 0) return;
    await _flushTitle();
    if (!mounted) return;
    setState(() {
      _index--;
      _titleCtrl.text = _current.title ?? '';
    });
  }

  Future<void> _goNext() async {
    await _flushTitle();
    if (!mounted) return;
    if (_index < _items.length - 1) {
      setState(() {
        _index++;
        _titleCtrl.text = _current.title ?? '';
      });
      return;
    }
    if (!_current.hasImage && !_current.isAnalyzed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사진을 찍은 뒤 다음 문제로 넘어갈 수 있습니다.')),
      );
      return;
    }
    final blank = AiPhotoWrongNote.blank();
    await ref.read(aiWrongNoteRepositoryProvider).upsert(blank);
    ref.read(aiWrongNoteRefreshProvider.notifier).refresh();
    final items = ref.read(aiWrongNoteRepositoryProvider).loadAll();
    final idx = items.indexWhere((e) => e.id == blank.id);
    if (!mounted) return;
    setState(() {
      _items = items;
      _index = idx >= 0 ? idx : 0;
      _titleCtrl.text = '';
    });
  }

  String _dateLabel(DateTime d) =>
      '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final rec = _current;
    final isWide = useSideBySideLearningLayout(context, MediaQuery.sizeOf(context).width);
    final title = rec.heading;

    final problemPane = ChalkboardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFFFFF59D),
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 14),
            ),
          ),
          SizedBox(height: quizSpacing(context, 6)),
          Expanded(
            child: rec.hasImage && File(rec.imagePath!).existsSync()
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: InteractiveViewer(
                      child: Image.file(
                        File(rec.imagePath!),
                        fit: BoxFit.contain,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      '문제를 사진으로 찍어 주세요.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: scaledFont(context, 13),
                      ),
                    ),
                  ),
          ),
          SizedBox(height: quizSpacing(context, 8)),
          Row(
            children: [
              Expanded(
                child: StarBurstButton(
                  scale: ButtonScale.small,
                  onPressed: _busy
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: const Text('사진 찍기', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StarBurstButton(
                  scale: ButtonScale.small,
                  onPressed: _busy
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: const Text('앨범', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final explainPane = ChalkboardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          practiceModeTabBar(
            context: context,
            controller: _tabs,
            isScrollable: true,
            tabs: [
              practiceModeTab(
                context,
                icon: Icons.lightbulb_outline,
                label: '간단풀이',
              ),
              practiceModeTab(
                context,
                icon: Icons.menu_book_outlined,
                label: '상세풀이',
              ),
              practiceModeTab(
                context,
                icon: Icons.info_outline,
                label: '정보',
              ),
            ],
          ),
          SizedBox(height: quizSpacing(context, 6)),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _ScrollBody(
                  text: rec.summary?.trim().isNotEmpty == true
                      ? WrongNoteAiService.restoreSolutionLineBreaks(
                          rec.summary!,
                        )
                      : 'AI 분석을 누르면 문제 접근 방식(요지 → 식 세우기 → …)이 채워집니다.',
                ),
                _ScrollBody(
                  text: rec.detail?.trim().isNotEmpty == true
                      ? WrongNoteAiService.leadWithAnswer(
                          rec.detail!,
                          null,
                        )
                      : 'AI 분석을 누르면 단계별 풀이가 채워집니다.',
                ),
                _InfoTab(
                  titleCtrl: _titleCtrl,
                  dateLabel: _dateLabel(rec.createdAt),
                  difficulty: rec.difficulty,
                  cause: rec.cause,
                  onTitleSubmitted: (v) => _persist(rec.copyWith(title: v)),
                  onDifficulty: (d) => _persist(
                    rec.copyWith(
                      title: _titleCtrl.text.trim(),
                      difficulty: d,
                    ),
                  ),
                  onCause: (c) => _persist(
                    rec.copyWith(
                      title: _titleCtrl.text.trim(),
                      cause: c,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final body = isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 2, child: problemPane),
              SizedBox(width: quizPaneGap(context)),
              Expanded(flex: 3, child: explainPane),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: problemPane),
              SizedBox(height: quizPaneGap(context)),
              Expanded(flex: 6, child: explainPane),
            ],
          );

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          leading: IconButton(
            tooltip: '목록',
            onPressed: () async {
              await _flushTitle();
              if (!context.mounted) return;
              context.go(AppRoutes.aiWrongNote);
            },
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            const WalletStarAppBarAction(focus: StarKind.yellow),
            IconButton(
              tooltip: '수업실',
              visualDensity: VisualDensity.compact,
              onPressed: () => context.go(AppRoutes.classroomMath),
              icon: const Icon(Icons.home_outlined),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              children: [
                Text(
                  '${_index + 1} / ${_items.length}',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                Expanded(child: body),
                SizedBox(height: quizSpacing(context, 8)),
                Row(
                  children: [
                    StarBurstButton(
                      scale: ButtonScale.small,
                      onPressed: _index <= 0 || _busy ? null : _goPrev,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: const Text('이전'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: StarBurstButton(
                          onPressed: rec.hasImage && !_busy ? _runAnalysis : null,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'AI 분석 (노랑별 ${StarEconomy.aiWrongNoteAnalysis})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StarBurstButton(
                      scale: ButtonScale.small,
                      onPressed: _busy ? null : _goNext,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: const Text('다음'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollBody extends StatelessWidget {
  const _ScrollBody({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    final gap = quizSpacing(context, 6);
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(quizSpacing(context, 10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < lines.length; i++) ...[
              if (i > 0)
                SizedBox(
                  height: lines[i].trim().isEmpty ? gap * 1.4 : gap,
                ),
              if (lines[i].trim().isNotEmpty)
                QuizQuestionText(
                  text: lines[i],
                  scrollable: false,
                  baseFontSize: 13,
                  height: 1.45,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoTab extends StatelessWidget {
  const _InfoTab({
    required this.titleCtrl,
    required this.dateLabel,
    required this.difficulty,
    required this.cause,
    required this.onTitleSubmitted,
    required this.onDifficulty,
    required this.onCause,
  });

  final TextEditingController titleCtrl;
  final String dateLabel;
  final WrongNoteDifficulty? difficulty;
  final WrongNoteCause? cause;
  final ValueChanged<String> onTitleSubmitted;
  final ValueChanged<WrongNoteDifficulty> onDifficulty;
  final ValueChanged<WrongNoteCause> onCause;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('제목 (AI 분석 시 자동)', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          TextField(
            controller: titleCtrl,
            onSubmitted: onTitleSubmitted,
            onEditingComplete: () => onTitleSubmitted(titleCtrl.text.trim()),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: '분석하면 제목이 들어갑니다',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: Colors.black26,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('날짜', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            dateLabel,
            style: const TextStyle(
              color: Color(0xFFFBBF24),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          const Text('난이도', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final d in WrongNoteDifficulty.values)
                ChoiceChip(
                  label: Text(d.labelKo),
                  selected: difficulty == d,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onDifficulty(d),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('오답 원인', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final c in WrongNoteCause.values)
                ChoiceChip(
                  label: Text(c.labelKo),
                  selected: cause == c,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onCause(c),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
