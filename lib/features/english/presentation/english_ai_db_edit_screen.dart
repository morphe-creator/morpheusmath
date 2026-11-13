import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/writing_card_quiz_utils.dart';

typedef AugmentPassageCallback = Future<void> Function();

typedef AugmentTitleCallback = Future<void> Function(
  String which,
  List<Map<String, String>> good,
  List<Map<String, String>> bad,
);

typedef AugmentContentCallback = Future<void> Function(
  List<Map<String, String>> correct,
  List<Map<String, String>> incorrect,
  String which,
);

typedef RegenerateAiProblemsCallback = Future<bool> Function();

/// AI 생성 문제 DB 전용 편집 화면 (문제 유형 선택 → 편집 모드 ON 시 진입).
class EnglishAiDbEditScreen extends ConsumerStatefulWidget {
  const EnglishAiDbEditScreen({
    super.key,
    required this.passage,
    required this.aiKey,
    required this.screenTitle,
    this.augmentTitle,
    this.augmentContent,
    this.onAugmentPassage,
    this.onRegenerate,
  });

  final EnglishPassage passage;
  final String aiKey;
  final String screenTitle;
  final AugmentTitleCallback? augmentTitle;
  final AugmentContentCallback? augmentContent;
  final AugmentPassageCallback? onAugmentPassage;
  final RegenerateAiProblemsCallback? onRegenerate;

  @override
  ConsumerState<EnglishAiDbEditScreen> createState() => _EnglishAiDbEditScreenState();
}

class _EnglishAiDbEditScreenState extends ConsumerState<EnglishAiDbEditScreen> {
  late EnglishPassage _passage;

  // title
  List<Map<String, String>> _goodTitles = [];
  List<Map<String, String>> _badTitles = [];

  // grammar
  List<Map<String, dynamic>> _grammarQuestions = [];

  // content
  List<Map<String, String>> _correctItems = [];
  List<Map<String, String>> _incorrectItems = [];

  // writing_card
  List<Map<String, dynamic>> _writingCardItems = [];

  // vocab_transform
  List<Map<String, dynamic>> _sentenceVariants = [];

  bool _saving = false;
  bool _regenerating = false;
  bool _augmenting = false;

  @override
  void initState() {
    super.initState();
    _passage = widget.passage;
    _loadFromPassage();
  }

  void _loadFromPassage() {
    final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});
    final data = banks[widget.aiKey];

    switch (widget.aiKey) {
      case 'title':
      case 'title_ko':
      case 'title_en':
        _goodTitles = [];
        _badTitles = [];
        if (data is Map) {
          _goodTitles = (data['good'] as List? ?? [])
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
          _badTitles = (data['bad'] as List? ?? [])
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        }
        break;
      case 'grammar':
        _grammarQuestions = [];
        if (data is List) {
          _grammarQuestions = data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } else if (data is Map && data['questions'] is List) {
          _grammarQuestions = (data['questions'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        }
        break;
      case 'content_ko':
      case 'content_en':
        _correctItems = [];
        _incorrectItems = [];
        if (data is Map) {
          _correctItems = (data['correct'] as List? ?? data['good'] as List? ?? [])
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
          _incorrectItems = (data['incorrect'] as List? ?? data['bad'] as List? ?? [])
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        }
        break;
      case 'writing_card':
        _writingCardItems = [];
        if (data is List) {
          _writingCardItems = WritingCardQuizUtils.normalizeItems(
            data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
          );
        } else if (data is Map) {
          _writingCardItems = WritingCardQuizUtils.normalizeItems(
            AiProblemBankUtils.questionsFromBank(data),
          );
        }
        break;
      case 'vocab_transform':
        _sentenceVariants = VocabTransformQuizUtils.sentenceVariantsFromBank(data);
        break;
    }
  }

  EnglishPassage _reloadPassage() {
    final saved = ref.read(englishPassageRepositoryProvider).loadSaved();
    return saved.firstWhere(
      (p) => p.id == widget.passage.id,
      orElse: () => _passage,
    );
  }

  Future<void> _saveToDb({bool showSnack = true}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(englishPassageRepositoryProvider);
      final banks = Map<String, dynamic>.from(_passage.aiProblemBanks ?? {});

      switch (widget.aiKey) {
        case 'title':
        case 'title_ko':
        case 'title_en':
          final entry =
              Map<String, dynamic>.from(banks[widget.aiKey] as Map? ?? {});
          entry['good'] = _goodTitles;
          entry['bad'] = _badTitles;
          entry.remove('questions');
          banks[widget.aiKey] = entry;
          break;
        case 'grammar':
          final existing = Map<String, dynamic>.from(banks['grammar'] as Map? ?? {});
          existing['questions'] = _grammarQuestions;
          banks['grammar'] = existing;
          break;
        case 'content_ko':
        case 'content_en':
          final entry = Map<String, dynamic>.from(banks[widget.aiKey] as Map? ?? {});
          entry['correct'] = _correctItems;
          entry['incorrect'] = _incorrectItems;
          banks[widget.aiKey] = entry;
          break;
        case 'writing_card':
          banks['writing_card'] = _writingCardItems;
          break;
        case 'vocab_transform':
          final questions = VocabTransformQuizUtils.buildQuestions(
            widget.passage.sentences,
            {'sentenceVariants': _sentenceVariants},
            maxCount: VocabTransformQuizUtils.quizCountForPassage(widget.passage.sentences),
          );
          banks['vocab_transform'] = {
            'sentenceVariants': _sentenceVariants,
            'questions': questions,
          };
          break;
      }

      final updated = _passage.copyWith(aiProblemBanks: banks);
      await repo.updatePassage(updated);
      _passage = _reloadPassage();
      _loadFromPassage();
      if (mounted && showSnack) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('변경사항이 저장되었습니다.')),
        );
      }
      if (mounted) setState(() {});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _afterAugment() async {
    _passage = _reloadPassage();
    _loadFromPassage();
    if (mounted) setState(() {});
  }

  Future<void> _regenerateProblems() async {
    if (widget.onRegenerate == null || _saving || _regenerating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('새로 문제 생성'),
        content: Text(
          '기존 "${widget.screenTitle}" 데이터를 AI가 새로 생성한 내용으로 교체합니다.\n\n'
          '진행 중인 편집 내용은 저장되지 않은 변경이 있다면 사라질 수 있습니다. 계속할까요?',
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('새로 생성'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _regenerating = true);
    try {
      final ok = await widget.onRegenerate!();
      if (!mounted) return;
      if (ok) {
        await _afterAugment();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('새 문제가 생성되어 DB에 저장되었습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _regenerating = false);
    }
  }

  Future<void> _augmentPassageItems() async {
    if (widget.onAugmentPassage == null || _saving || _regenerating || _augmenting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('지문 추가하기'),
        content: const Text(
          '기존 지문과 저장된 문제 데이터를 AI에 보내, '
          '정답(올바른 항목)을 현재 수량의 약 50%만큼 추가 생성합니다.\n\n'
          '기존 항목은 유지되며 새 항목만 누적됩니다. 계속할까요?',
          style: TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('추가 생성'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _augmenting = true);
    try {
      await widget.onAugmentPassage!();
      if (!mounted) return;
      await _afterAugment();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('지문(정답) 항목이 추가되었습니다.')),
      );
    } finally {
      if (mounted) setState(() => _augmenting = false);
    }
  }

  Future<void> _editTextPair({
    required String title,
    required String textLabel,
    required String explLabel,
    required String initialText,
    required String initialExpl,
    required void Function(String text, String expl) onSave,
  }) async {
    final tc = TextEditingController(text: initialText);
    final ec = TextEditingController(text: initialExpl);
    final res = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tc,
                decoration: InputDecoration(labelText: textLabel),
                maxLines: 3,
                autofocus: true,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ec,
                decoration: InputDecoration(labelText: explLabel),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, {
              'text': tc.text.trim(),
              'explanation': ec.text.trim(),
            }),
            child: const Text('저장'),
          ),
        ],
      ),
    );
    if (res != null && (res['text']?.isNotEmpty ?? false)) {
      onSave(res['text']!, res['explanation'] ?? '');
      await _saveToDb(showSnack: false);
    }
  }

  Widget _buildSourceList({
    required String header,
    required Color borderColor,
    required List<Map<String, String>> items,
    required String textKey,
    required String explKey,
    required String editTitle,
    required Future<void> Function()? onAugment,
    required void Function(int index) onDelete,
    required void Function(int index) onEdit,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  header,
                  style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                ),
              ),
              if (onAugment != null)
                TextButton.icon(
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('AI 추가'),
                  onPressed: _saving ? null : onAugment,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: borderColor.withValues(alpha: 0.55)),
                borderRadius: BorderRadius.circular(10),
                color: Colors.black.withValues(alpha: 0.2),
              ),
              child: items.isEmpty
                  ? const Center(child: Text('항목 없음', style: TextStyle(color: Colors.white54)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final item = items[i];
                        final text = (item[textKey] ?? item['title'] ?? '').toString();
                        final expl = (item[explKey] ?? item['reason'] ?? '').toString();
                        return Material(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                          child: ListTile(
                            title: Text(text, style: const TextStyle(fontSize: 13, color: Colors.white)),
                            subtitle: Text(
                              expl,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: Colors.white70),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: _saving ? null : () => onEdit(i),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                                  onPressed: _saving ? null : () => onDelete(i),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text('${items.length}개', style: const TextStyle(fontSize: 11, color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildTitleEditor() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSourceList(
          header: '✅ 올바른(적합한) 제목',
          borderColor: Colors.greenAccent,
          items: _goodTitles,
          textKey: 'title',
          explKey: 'reason',
          editTitle: '올바른 제목 수정',
          onAugment: widget.augmentTitle == null
              ? null
              : () async {
                  await widget.augmentTitle!('good', _goodTitles, _badTitles);
                  await _afterAugment();
                },
          onDelete: (i) async {
            _goodTitles.removeAt(i);
            await _saveToDb(showSnack: false);
          },
          onEdit: (i) async {
            final item = _goodTitles[i];
            await _editTextPair(
              title: '올바른 제목 수정',
              textLabel: '제목',
              explLabel: '이유(해설)',
              initialText: item['title'] ?? '',
              initialExpl: item['reason'] ?? '',
              onSave: (t, e) {
                _goodTitles[i]['title'] = t;
                _goodTitles[i]['reason'] = e;
              },
            );
          },
        ),
        const SizedBox(width: 12),
        _buildSourceList(
          header: '❌ 부적절한 제목',
          borderColor: Colors.redAccent,
          items: _badTitles,
          textKey: 'title',
          explKey: 'reason',
          editTitle: '부적절한 제목 수정',
          onAugment: widget.augmentTitle == null
              ? null
              : () async {
                  await widget.augmentTitle!('bad', _goodTitles, _badTitles);
                  await _afterAugment();
                },
          onDelete: (i) async {
            _badTitles.removeAt(i);
            await _saveToDb(showSnack: false);
          },
          onEdit: (i) async {
            final item = _badTitles[i];
            await _editTextPair(
              title: '부적절한 제목 수정',
              textLabel: '제목',
              explLabel: '이유(해설)',
              initialText: item['title'] ?? '',
              initialExpl: item['reason'] ?? '',
              onSave: (t, e) {
                _badTitles[i]['title'] = t;
                _badTitles[i]['reason'] = e;
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildContentEditor() {
    final total = _correctItems.length + _incorrectItems.length;
    final isKo = widget.aiKey == 'content_ko';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '총 $total / 50 (${isKo ? "한글" : "영문"} 지문, 정답+오답 합계)',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSourceList(
                header: '✅ 내용 일치',
                borderColor: Colors.greenAccent,
                items: _correctItems,
                textKey: 'text',
                explKey: 'explanation',
                editTitle: '일치 지문 수정',
                onAugment: widget.augmentContent == null || total >= 50
                    ? null
                    : () async {
                        await widget.augmentContent!(_correctItems, _incorrectItems, 'correct');
                        await _afterAugment();
                      },
                onDelete: (i) async {
                  _correctItems.removeAt(i);
                  await _saveToDb(showSnack: false);
                },
                onEdit: (i) async {
                  final item = _correctItems[i];
                  await _editTextPair(
                    title: '일치 지문 수정',
                    textLabel: '문장/요약',
                    explLabel: '해설(이유)',
                    initialText: item['text'] ?? '',
                    initialExpl: item['explanation'] ?? '',
                    onSave: (t, e) {
                      _correctItems[i]['text'] = t;
                      _correctItems[i]['explanation'] = e;
                    },
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildSourceList(
                header: '❌ 내용 불일치',
                borderColor: Colors.redAccent,
                items: _incorrectItems,
                textKey: 'text',
                explKey: 'explanation',
                editTitle: '불일치 지문 수정',
                onAugment: widget.augmentContent == null || total >= 50
                    ? null
                    : () async {
                        await widget.augmentContent!(_correctItems, _incorrectItems, 'incorrect');
                        await _afterAugment();
                      },
                onDelete: (i) async {
                  _incorrectItems.removeAt(i);
                  await _saveToDb(showSnack: false);
                },
                onEdit: (i) async {
                  final item = _incorrectItems[i];
                  await _editTextPair(
                    title: '불일치 지문 수정',
                    textLabel: '문장/요약',
                    explLabel: '해설(이유)',
                    initialText: item['text'] ?? '',
                    initialExpl: item['explanation'] ?? '',
                    onSave: (t, e) {
                      _incorrectItems[i]['text'] = t;
                      _incorrectItems[i]['explanation'] = e;
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editGrammarQuestion(int index) async {
    final q = Map<String, dynamic>.from(_grammarQuestions[index]);
    final displayCtrl = TextEditingController(text: (q['displayPassage'] ?? '').toString());
    final explCtrl = TextEditingController(text: (q['explanation'] ?? '').toString());
    final questionCtrl = TextEditingController(text: (q['question'] ?? '').toString());
    final optionCtrls = List.generate(
      5,
      (i) => TextEditingController(
        text: ((q['options'] as List? ?? []).length > i ? q['options'][i] : '').toString(),
      ),
    );
    var correctIndex = (q['correctIndex'] as num?)?.toInt() ?? 0;
    if (correctIndex < 0 || correctIndex > 4) correctIndex = 0;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text('문법 문제 ${index + 1} 편집'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: questionCtrl,
                    decoration: const InputDecoration(labelText: '문제 지시문'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: displayCtrl,
                    decoration: const InputDecoration(labelText: '지문 (연속 문장 · 최대 10문장)'),
                    maxLines: 6,
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < 5; i++) ...[
                    TextField(
                      controller: optionCtrls[i],
                      decoration: InputDecoration(labelText: '보기 ${i + 1}번 문장'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 6),
                  ],
                  DropdownButtonFormField<int>(
                    value: correctIndex,
                    decoration: const InputDecoration(labelText: '정답 (문법상 옳지 않은 보기)'),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('1번')),
                      DropdownMenuItem(value: 1, child: Text('2번')),
                      DropdownMenuItem(value: 2, child: Text('3번')),
                      DropdownMenuItem(value: 3, child: Text('4번')),
                      DropdownMenuItem(value: 4, child: Text('5번')),
                    ],
                    onChanged: (v) => setDlg(() => correctIndex = v ?? 0),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: explCtrl,
                    decoration: const InputDecoration(labelText: '해설'),
                    maxLines: 5,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('적용')),
          ],
        ),
      ),
    );

    if (saved == true) {
      q['question'] = questionCtrl.text.trim().isEmpty
          ? '다음 글을 읽고, 아래 보기 중 문법상 옳지 않은 것은?'
          : questionCtrl.text.trim();
      q['displayPassage'] = displayCtrl.text.trim();
      q['explanation'] = explCtrl.text.trim();
      q['correctIndex'] = correctIndex;
      q['options'] = [for (final c in optionCtrls) c.text.trim()];
      q.remove('problem_sentence');
      q.remove('correct_label');
      _grammarQuestions[index] = q;
      await _saveToDb(showSnack: false);
    }

    for (final c in optionCtrls) {
      c.dispose();
    }
  }

  Future<void> _editWritingCardItem(int index) async {
    final item = Map<String, dynamic>.from(_writingCardItems[index]);
    final sourceCtrl = TextEditingController(text: (item['source_sentence'] ?? '').toString());
    final promptCtrl = TextEditingController(text: (item['prompt_display'] ?? '').toString());
    final targetCtrl = TextEditingController(text: (item['target'] ?? '').toString());
    final cardsCtrl = TextEditingController(
      text: ((item['correct_cards'] as List? ?? []).map((e) => e.toString()).join(', ')),
    );
    final distrCtrl = TextEditingController(
      text: ((item['distractors'] as List? ?? []).map((e) => e.toString()).join(', ')),
    );
    final explCtrl = TextEditingController(text: (item['explanation'] ?? '').toString());

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('작문 카드 ${index + 1} 편집'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: sourceCtrl, decoration: const InputDecoration(labelText: '원문 문장'), maxLines: 3),
                const SizedBox(height: 8),
                TextField(controller: promptCtrl, decoration: const InputDecoration(labelText: '문제 문장'), maxLines: 3),
                const SizedBox(height: 8),
                TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: '정답 구/절'), maxLines: 2),
                const SizedBox(height: 8),
                TextField(controller: cardsCtrl, decoration: const InputDecoration(labelText: '정답 카드 (쉼표 구분)'), maxLines: 2),
                const SizedBox(height: 8),
                TextField(controller: distrCtrl, decoration: const InputDecoration(labelText: '함정 카드 (쉼표 구분)'), maxLines: 2),
                const SizedBox(height: 8),
                TextField(controller: explCtrl, decoration: const InputDecoration(labelText: '해설'), maxLines: 4),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('적용')),
        ],
      ),
    );

    if (saved == true) {
      final cards = cardsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      final distr = distrCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      final updated = {
        'source_sentence': sourceCtrl.text.trim(),
        'prompt_display': promptCtrl.text.trim(),
        'target': targetCtrl.text.trim(),
        'correct_cards': cards,
        'distractors': distr,
        'explanation': explCtrl.text.trim(),
      };
      final normalized = WritingCardQuizUtils.normalizeItem(updated);
      if (normalized != null) {
        _writingCardItems[index] = normalized;
        await _saveToDb(showSnack: false);
      }
    }

    for (final c in [sourceCtrl, promptCtrl, targetCtrl, cardsCtrl, distrCtrl, explCtrl]) {
      c.dispose();
    }
  }

  Widget _buildWritingCardEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '저장된 작문 카드 ${_writingCardItems.length}개 — 항목을 탭해 수정·삭제하세요.',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _writingCardItems.isEmpty
              ? const Center(child: Text('작문 카드 데이터 없음', style: TextStyle(color: Colors.white54)))
              : ListView.separated(
                  itemCount: _writingCardItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final item = _writingCardItems[i];
                    final prompt = (item['prompt_display'] ?? item['target'] ?? '').toString();
                    return Material(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      child: ListTile(
                        title: Text(
                          '카드 ${i + 1}',
                          style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          prompt,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: _saving ? null : () => _editWritingCardItem(i),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: _saving
                                  ? null
                                  : () async {
                                      _writingCardItems.removeAt(i);
                                      await _saveToDb(showSnack: false);
                                    },
                            ),
                          ],
                        ),
                        onTap: _saving ? null : () => _editWritingCardItem(i),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showVocabVariantDetail(int index) async {
    final entry = _sentenceVariants[index];
    final original = (entry['original'] ?? '').toString();
    final variants = (entry['variants'] as List? ?? []).whereType<Map>().toList();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('문장 ${(entry['sentenceIndex'] as int? ?? index) + 1} 어휘 변형'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(original, style: const TextStyle(color: Colors.white, height: 1.4)),
                const SizedBox(height: 12),
                for (var i = 0; i < variants.length; i++) ...[
                  Text(
                    '${variants[i]['label'] ?? ''} ${variants[i]['sentence'] ?? ''}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('닫기')),
        ],
      ),
    );
  }

  Widget _buildVocabTransformEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '저장된 어휘 변형 문장 ${_sentenceVariants.length}개 — 탭하면 변형 상세를 볼 수 있습니다.',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _sentenceVariants.isEmpty
              ? const Center(child: Text('어휘 변형 데이터 없음', style: TextStyle(color: Colors.white54)))
              : ListView.separated(
                  itemCount: _sentenceVariants.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final entry = _sentenceVariants[i];
                    final idx = (entry['sentenceIndex'] as int? ?? i) + 1;
                    final original = (entry['original'] ?? '').toString();
                    final variantCount = (entry['variants'] as List? ?? []).length;
                    return Material(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      child: ListTile(
                        title: Text(
                          '문장 $idx · 변형 $variantCount개',
                          style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          original,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: _saving
                              ? null
                              : () async {
                                  _sentenceVariants.removeAt(i);
                                  await _saveToDb(showSnack: false);
                                },
                        ),
                        onTap: _saving ? null : () => _showVocabVariantDetail(i),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGrammarEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '저장된 문법 문제 ${_grammarQuestions.length}개 — 각 항목을 탭해 문장·해설·정답을 수정하세요.',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _grammarQuestions.isEmpty
              ? const Center(child: Text('문법 문제 데이터 없음', style: TextStyle(color: Colors.white54)))
              : ListView.separated(
                  itemCount: _grammarQuestions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final q = _grammarQuestions[i];
                    final trap = (q['wrongSentence'] ??
                            ((q['options'] as List? ?? []).length > (q['correctIndex'] as int? ?? 0)
                                ? q['options'][(q['correctIndex'] as int? ?? 0)]
                                : ''))
                        .toString();
                    final correctIdx = ((q['correctIndex'] as num?)?.toInt() ?? 0) + 1;
                    return Material(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      child: ListTile(
                        title: Text(
                          '문제 ${i + 1} · 정답 ${correctIdx}번 (문법 오류)',
                          style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          trap,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: _saving ? null : () => _editGrammarQuestion(i),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: _saving
                                  ? null
                                  : () async {
                                      _grammarQuestions.removeAt(i);
                                      await _saveToDb(showSnack: false);
                                    },
                            ),
                          ],
                        ),
                        onTap: _saving ? null : () => _editGrammarQuestion(i),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    switch (widget.aiKey) {
      case 'title':
      case 'title_ko':
      case 'title_en':
        return _buildTitleEditor();
      case 'grammar':
        return _buildGrammarEditor();
      case 'content_ko':
      case 'content_en':
        return _buildContentEditor();
      case 'writing_card':
        return _buildWritingCardEditor();
      case 'vocab_transform':
        return _buildVocabTransformEditor();
      default:
        return const Center(child: Text('지원하지 않는 유형입니다.', style: TextStyle(color: Colors.white54)));
    }
  }

  String _hintText() {
    return switch (widget.aiKey) {
      'title' || 'title_ko' || 'title_en' =>
        '왼쪽/오른쪽 목록에서 항목을 수정·삭제할 수 있습니다. 지문 추가하기는 올바른 제목을 약 50% 추가합니다.',
      'grammar' => '연속 지문·보기 5문장·정답 번호·해설을 직접 편집할 수 있습니다. 지문 추가하기는 문제를 약 50% 추가합니다.',
      'content_ko' || 'content_en' =>
        '일치/불일치 지문을 각각 편집합니다. 지문 추가하기는 일치(정답) 지문을 약 50% 추가합니다.',
      'writing_card' => '작문 카드 항목을 수정·삭제할 수 있습니다. 지문 추가하기는 카드 문제를 약 50% 추가합니다.',
      'vocab_transform' => '문장별 어휘 변형 DB를 확인·삭제할 수 있습니다. 지문 추가하기는 변형 문장을 약 50% 추가합니다.',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('${widget.screenTitle} — DB 편집'),
          backgroundColor: Colors.transparent,
          actions: [
            if (_saving)
              const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '지문: ${_passage.title}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _hintText(),
                              style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      if (widget.onAugmentPassage != null || widget.onRegenerate != null) ...[
                        const SizedBox(width: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: [
                            if (widget.onAugmentPassage != null)
                              OutlinedButton.icon(
                                onPressed: (_saving || _regenerating || _augmenting)
                                    ? null
                                    : _augmentPassageItems,
                                icon: _augmenting
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.library_add_outlined, size: 16),
                                label: Text(
                                  _augmenting ? '추가 중…' : '지문추가하기',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.amberAccent,
                                  side: const BorderSide(color: Colors.amberAccent),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            if (widget.onRegenerate != null)
                              FilledButton.icon(
                                onPressed: (_saving || _regenerating || _augmenting)
                                    ? null
                                    : _regenerateProblems,
                                icon: _regenerating
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
                                      )
                                    : const Icon(Icons.auto_awesome, size: 16),
                                label: Text(
                                  _regenerating ? '생성 중…' : '새로 문제 생성하기',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.greenAccent,
                                  foregroundColor: Colors.black87,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(child: _buildBody()),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : () => Navigator.pop(context, false),
                        child: const Text('닫기'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving
                            ? null
                            : () async {
                                await _saveToDb();
                                if (!mounted) return;
                                Navigator.pop(context, true);
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.amberAccent,
                          foregroundColor: Colors.black87,
                        ),
                        child: const Text('저장 후 닫기'),
                      ),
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