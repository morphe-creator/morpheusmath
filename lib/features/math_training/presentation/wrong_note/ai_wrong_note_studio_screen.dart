import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/features/math_training/data/ai_wrong_note_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/wrong_note_ai_service.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_math_learning_palette.dart';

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
  final _analysisAnchor = GlobalKey();
  final _titleCtrl = TextEditingController();
  final _picker = ImagePicker();
  List<AiPhotoWrongNote> _items = [];
  var _index = 0;
  var _busy = false;

  AiPhotoWrongNote get _current => _items[_index];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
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
    if (mounted) {
      _titleCtrl.text = items[idx].title ?? '';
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
    final path = await ref
        .read(aiWrongNoteRepositoryProvider)
        .saveImageBytes(noteId: _current.id, bytes: bytes, ext: ext);
    if (!mounted) return;
    await _persist(_current.copyWith(imagePath: path, clearAnalysis: true));
    if (mounted) _tabs.animateTo(0);
  }

  Future<void> _runAnalysis() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _runCurrentPhotoAnalysis();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runCurrentPhotoAnalysis() async {
    if (!_current.hasImage) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('먼저 문제 사진을 찍어 주세요.')));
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('서버 AI를 쓰려면 로그인해 주세요.')));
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
        similarProblem: result.similarProblem,
        clearSimilarProblem: result.similarProblem == null,
      );
      _titleCtrl.text = next.title ?? '';
      await _persist(next);
      if (mounted) {
        _tabs.animateTo(0);
        final analysis = _analysisAnchor.currentContext;
        if (analysis != null && MediaQuery.sizeOf(context).width < 800) {
          await Scrollable.ensureVisible(
            analysis,
            alignment: 0.05,
            duration: const Duration(milliseconds: 260),
          );
        }
      }
    } catch (e) {
      await ref
          .read(gamificationRepositoryProvider)
          .addStars(
            StarKind.yellow,
            StarEconomy.aiWrongNoteAnalysis,
            category: StarLedgerCategory.refund,
            labelKo: 'AI 오답노트 환급',
          );
      ref.invalidate(gamificationRepositoryProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('분석 실패: $e\nWi-Fi 연결을 확인한 뒤 다시 시도해 주세요.')),
        );
      }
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
    final rec = _items.isEmpty ? null : _current;
    return Theme(
      data: AiMathLearningPalette.theme(context),
      child: PopScope(
        canPop: !_busy,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('AI 수학 문제 풀이'),
            leading: IconButton(
              tooltip: '목록',
              onPressed: rec == null || _busy
                  ? null
                  : () async {
                      await _flushTitle();
                      if (!context.mounted) return;
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.aiWrongNote);
                      }
                    },
              icon: const Icon(Icons.arrow_back),
            ),
            actions: [
              Consumer(
                builder: (context, ref, _) {
                  final wallet = ref.watch(gamificationRepositoryProvider);
                  return IconButton(
                    tooltip: '노랑별 ${wallet.yellowStars}개 · 별 상점',
                    onPressed: _busy
                        ? null
                        : () => context.push(AppRoutes.shop),
                    icon: const Icon(
                      Icons.stars_outlined,
                      color: Color(0xFF765200),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: '수업실',
                onPressed: _busy
                    ? null
                    : () => context.go(AppRoutes.classroomMath),
                icon: const Icon(Icons.home_outlined),
              ),
            ],
          ),
          body: rec == null
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: LayoutBuilder(
                    builder: (context, bounds) {
                      final sideBySide =
                          bounds.maxWidth >= 800 &&
                          MediaQuery.textScalerOf(context).scale(1) <= 1.45;
                      final photo = _problemCard(rec);
                      final explain = _analysisCard(rec);
                      final controls = _controls(rec);
                      if (!sideBySide) {
                        return ListView(
                          key: const ValueKey('ai-math-scroll'),
                          padding: const EdgeInsets.all(12),
                          children: [
                            photo,
                            const SizedBox(height: 12),
                            controls,
                            const SizedBox(height: 12),
                            explain,
                          ],
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 2,
                              child: ListView(
                                children: [
                                  photo,
                                  const SizedBox(height: 12),
                                  controls,
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 3,
                              child: ListView(children: [explain]),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }

  Widget _problemCard(AiPhotoWrongNote rec) {
    final image = rec.hasImage && File(rec.imagePath!).existsSync()
        ? File(rec.imagePath!)
        : null;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            rec.heading,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AiMathLearningPalette.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '문제 사진 · ${_index + 1} / ${_items.length}',
            style: const TextStyle(color: AiMathLearningPalette.muted),
          ),
          const SizedBox(height: 10),
          if (image != null)
            SizedBox(
              height: 235,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: InteractiveViewer(
                  child: Image.file(
                    image,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) =>
                        const Center(child: Text('사진을 열 수 없어요. 다시 선택해 주세요.')),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: AiMathLearningPalette.card(
                color: AiMathLearningPalette.sky,
              ),
              child: const Text(
                '수식을 포함한 문제 전체가 보이도록 사진을 찍거나 선택해 주세요.',
                style: TextStyle(
                  color: AiMathLearningPalette.ink,
                  height: 1.45,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('사진 찍기'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('앨범'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controls(AiPhotoWrongNote rec) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          key: const ValueKey('ai-math-analyze'),
          onPressed: rec.hasImage && !_busy ? _runAnalysis : null,
          child: Text(
            _busy
                ? '문제를 분석하고 있어요…'
                : 'AI 분석 · 노랑별 ${StarEconomy.aiWrongNoteAnalysis}개',
            textAlign: TextAlign.center,
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: 6),
        const Text(
          '유사문제가 포함되어도 별을 추가로 쓰지 않아요.',
          style: TextStyle(color: AiMathLearningPalette.muted, height: 1.4),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: _index <= 0 || _busy ? null : _goPrev,
              child: const Text('이전 문제'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : _goNext,
              child: const Text('다음 문제'),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _analysisCard(AiPhotoWrongNote rec) => _Panel(
    key: _analysisAnchor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AiMathLearningPalette.blue,
          labelColor: AiMathLearningPalette.blue,
          unselectedLabelColor: AiMathLearningPalette.muted,
          tabs: const [
            Tab(text: '접근 방법'),
            Tab(text: '단계별 풀이'),
            Tab(key: ValueKey('ai-math-practice-tab'), text: '유사문제'),
            Tab(text: '노트 정보'),
          ],
        ),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: _tabs,
          builder: (context, _) => switch (_tabs.index) {
            0 => _MathBody(
              text: rec.summary?.trim().isNotEmpty == true
                  ? WrongNoteAiService.restoreSolutionLineBreaks(rec.summary!)
                  : 'AI 분석 후 어떤 개념을 써야 할지, 어디서부터 시작할지 볼 수 있어요.',
            ),
            1 => _MathBody(
              text: rec.detail?.trim().isNotEmpty == true
                  ? WrongNoteAiService.leadWithAnswer(rec.detail!, null)
                  : 'AI 분석 후 정답과 단계별 계산을 볼 수 있어요.',
            ),
            2 => _SimilarProblemView(
              key: ValueKey((rec.id, rec.similarProblem)),
              problem: rec.similarProblem,
              analyzed: rec.isAnalyzed,
            ),
            _ => _InfoTab(
              titleCtrl: _titleCtrl,
              dateLabel: _dateLabel(rec.createdAt),
              difficulty: rec.difficulty,
              cause: rec.cause,
              editable: !_busy,
              onTitleSubmitted: (v) => _persist(rec.copyWith(title: v)),
              onDifficulty: (d) => _persist(
                rec.copyWith(title: _titleCtrl.text.trim(), difficulty: d),
              ),
              onCause: (c) => _persist(
                rec.copyWith(title: _titleCtrl.text.trim(), cause: c),
              ),
            ),
          },
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: AiMathLearningPalette.card(),
    child: child,
  );
}

class _MathBody extends StatelessWidget {
  const _MathBody({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines)
          if (line.trim().isEmpty)
            const SizedBox(height: 7)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: BoxAwareMathText(
                text: line,
                style: const TextStyle(
                  color: AiMathLearningPalette.ink,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.start,
              ),
            ),
      ],
    );
  }
}

class _SimilarProblemView extends StatefulWidget {
  const _SimilarProblemView({
    super.key,
    required this.problem,
    required this.analyzed,
  });
  final WrongNoteSimilarProblem? problem;
  final bool analyzed;
  @override
  State<_SimilarProblemView> createState() => _SimilarProblemViewState();
}

class _SimilarProblemViewState extends State<_SimilarProblemView> {
  bool _revealed = false;
  @override
  Widget build(BuildContext context) {
    final practice = widget.problem;
    if (practice == null) {
      return Text(
        widget.analyzed
            ? '이 분석에는 유사문제가 없어요. 원래 문제의 풀이를 확인할 수 있어요.'
            : '문제를 분석하면 같은 원리로 푸는 연습문제를 함께 볼 수 있어요.',
        key: const ValueKey('ai-math-practice-unavailable'),
        style: const TextStyle(color: AiMathLearningPalette.muted, height: 1.5),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '같은 원리로 한 번 더',
          style: TextStyle(
            color: AiMathLearningPalette.ink,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'AI가 만든 연습문제예요. 조건과 답을 한 번 더 확인해 주세요.',
          style: TextStyle(color: AiMathLearningPalette.muted, height: 1.4),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: AiMathLearningPalette.card(
            color: AiMathLearningPalette.sky,
          ),
          child: _MathBody(text: practice.question),
        ),
        const SizedBox(height: 10),
        Text(
          '공통 풀이 원리: ${practice.sharedSkill}',
          style: const TextStyle(
            color: AiMathLearningPalette.muted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const ValueKey('ai-math-practice-reveal'),
            onPressed: () => setState(() => _revealed = !_revealed),
            child: Text(_revealed ? '정답·풀이 숨기기' : '다 풀었어요 · 정답과 풀이 보기'),
          ),
        ),
        if (_revealed) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('ai-math-practice-solution'),
            padding: const EdgeInsets.all(12),
            decoration: AiMathLearningPalette.card(),
            child: _MathBody(
              text: WrongNoteAiService.leadWithAnswer(
                practice.solution,
                practice.answer,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoTab extends StatelessWidget {
  const _InfoTab({
    required this.titleCtrl,
    required this.dateLabel,
    required this.difficulty,
    required this.cause,
    required this.editable,
    required this.onTitleSubmitted,
    required this.onDifficulty,
    required this.onCause,
  });

  final TextEditingController titleCtrl;
  final String dateLabel;
  final WrongNoteDifficulty? difficulty;
  final WrongNoteCause? cause;
  final bool editable;
  final ValueChanged<String> onTitleSubmitted;
  final ValueChanged<WrongNoteDifficulty> onDifficulty;
  final ValueChanged<WrongNoteCause> onCause;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '제목 (AI 분석 시 자동)',
            style: TextStyle(color: AiMathLearningPalette.muted),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: titleCtrl,
            enabled: editable,
            onSubmitted: onTitleSubmitted,
            onEditingComplete: () => onTitleSubmitted(titleCtrl.text.trim()),
            style: const TextStyle(color: AiMathLearningPalette.ink),
            decoration: InputDecoration(
              hintText: '분석하면 제목이 들어갑니다',
              hintStyle: const TextStyle(color: AiMathLearningPalette.muted),
              filled: true,
              fillColor: AiMathLearningPalette.sky,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '날짜',
            style: TextStyle(color: AiMathLearningPalette.muted),
          ),
          const SizedBox(height: 6),
          Text(
            dateLabel,
            style: const TextStyle(
              color: AiMathLearningPalette.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '난이도',
            style: TextStyle(color: AiMathLearningPalette.muted),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final d in WrongNoteDifficulty.values)
                ChoiceChip(
                  label: Text(d.labelKo),
                  selected: difficulty == d,
                  visualDensity: VisualDensity.compact,
                  onSelected: editable ? (_) => onDifficulty(d) : null,
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            '오답 원인',
            style: TextStyle(color: AiMathLearningPalette.muted),
          ),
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
                  onSelected: editable ? (_) => onCause(c) : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
