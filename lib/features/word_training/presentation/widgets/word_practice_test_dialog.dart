import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 종합테스트 2단계: 선택한 단어장 확인 + 형식·문항 수
///
/// 단어장 선택은 화면에서 하고, 여기서는 오버플로 없이 짧게 설정만 고른다.
class WordPracticeTestDialog extends StatefulWidget {
  const WordPracticeTestDialog({
    super.key,
    required this.selectedThemes,
    required this.locale,
    required this.onStart,
  });

  final List<WordTheme> selectedThemes;
  final String locale;
  final void Function({
    required List<WordTheme> selectedThemes,
    required int count,
    required WordTestFormat testFormat,
  }) onStart;

  /// 시작 시 true, 닫기/바깥 탭으로 취소 시 false.
  static Future<bool> show(
    BuildContext context, {
    required List<WordTheme> selectedThemes,
    required String locale,
    required void Function({
      required List<WordTheme> selectedThemes,
      required int count,
      required WordTestFormat testFormat,
    }) onStart,
  }) async {
    final started = await showDialog<bool>(
      context: context,
      builder: (_) => WordPracticeTestDialog(
        selectedThemes: selectedThemes,
        locale: locale,
        onStart: onStart,
      ),
    );
    return started ?? false;
  }

  @override
  State<WordPracticeTestDialog> createState() => _WordPracticeTestDialogState();
}

class _WordPracticeTestDialogState extends State<WordPracticeTestDialog> {
  WordTestFormat _format = WordTestFormat.multipleChoice;
  bool _speak = false;
  bool get _speaking => _format == WordTestFormat.subjective && _speak;
  int _count = 20;
  /// 직접 입력(1~100). null 이면 프리셋 칩 사용
  int? _customCount;
  final _customController = TextEditingController();

  static const _presets = [20, 30, 50];
  static const _maxCustom = 100;

  int get _totalWords {
    final seen = <String>{};
    for (final t in widget.selectedThemes) {
      for (final w in t.words) {
        seen.add(w.en.toLowerCase());
      }
    }
    return seen.length;
  }

  int get _maxCount => _totalWords.clamp(1, _maxCustom);

  List<int> get _availablePresets {
    final max = _maxCount;
    return _presets.where((c) => c <= max).toList();
  }

  int get _effectiveCount {
    final raw = _customCount ?? _count;
    return raw.clamp(1, _maxCount);
  }

  @override
  void initState() {
    super.initState();
    final max = _maxCount;
    _count = _availablePresets.contains(20)
        ? 20
        : (_availablePresets.isNotEmpty ? _availablePresets.last : max);
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomCount() async {
    final max = _maxCount;
    _customController.text = '${_customCount ?? _count.clamp(1, max)}';
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('문항 수 직접 설정'),
          content: TextField(
            controller: _customController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: InputDecoration(
              labelText: '1 ~ $max 문항',
              hintText: '최대 $max (전체 상한 $_maxCustom)',
            ),
            autofocus: true,
            onSubmitted: (s) {
              final n = int.tryParse(s.trim());
              if (n != null && n >= 1) {
                Navigator.pop(ctx, n.clamp(1, max));
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () {
                final n = int.tryParse(_customController.text.trim());
                if (n == null || n < 1) return;
                Navigator.pop(ctx, n.clamp(1, max));
              },
              child: const Text('확인'),
            ),
          ],
        );
      },
    );
    if (value != null && mounted) {
      setState(() {
        _customCount = value;
        _count = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPhone = deviceLayoutOf(context) == DeviceLayout.phone;
    final screen = MediaQuery.sizeOf(context);
    final total = _totalWords;
    final names = widget.selectedThemes
        .map((t) => t.displayNameForHub(widget.locale))
        .take(4)
        .join(', ');
    final more = widget.selectedThemes.length > 4
        ? ' 외 ${widget.selectedThemes.length - 4}'
        : '';
    final canStart =
        widget.selectedThemes.isNotEmpty && total > 0 && _effectiveCount >= 1;
    final presets = _availablePresets;
    final usingCustom = _customCount != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isPhone ? 16 : 28,
        vertical: isPhone ? 24 : 40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: screen.height * 0.75,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.fromLTRB(
              isPhone ? 16 : 20,
              isPhone ? 16 : 18,
              isPhone ? 16 : 20,
              isPhone ? 12 : 14,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  WordLibraryPalette.midnightDeep,
                  WordLibraryPalette.midnight,
                  WordLibraryPalette.teal,
                ],
              ),
              border: Border.all(
                color: WordLibraryPalette.moon.withValues(alpha: 0.65),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '종합테스트',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '문제 개수와 유형을 선택한 뒤 시작하세요.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (!_speaking) Text(
                    '★ 시작 시 하늘 별 ${StarEconomy.wordTestAttemptCost}개 '
                    '(A·S 환급 · 만능1→하늘${StarEconomy.redToBlueRate})',
                    style: const TextStyle(
                      color: WordLibraryPalette.moon,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '단어장 ${widget.selectedThemes.length}개 · 단어 $total개',
                          style: const TextStyle(
                            color: WordLibraryPalette.moon,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        if (names.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            '$names$more',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '문제 형식',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<WordTestFormat>(
                    segments: [
                      ButtonSegment(
                        value: WordTestFormat.multipleChoice,
                        label: Text(
                          WordTestFormat.multipleChoice
                              .labelForLocale(widget.locale),
                        ),
                        icon: const Icon(Icons.grid_view_rounded, size: 16),
                      ),
                      ButtonSegment(
                        value: WordTestFormat.subjective,
                        label: Text(
                          WordTestFormat.subjective
                              .labelForLocale(widget.locale),
                        ),
                        icon: const Icon(Icons.edit, size: 16),
                      ),
                    ],
                    selected: {_format},
                    onSelectionChanged: (s) =>
                        setState(() => _format = s.first),
                  ),
                  if (_format == WordTestFormat.subjective)
                    CheckboxListTile(
                      key: const ValueKey('word-practice-speaking'),
                      title: const Text('말하기 시험', style: TextStyle(color: Colors.white)),
                      subtitle: const Text('뜻을 보고 영어로 답해요 · 별 미소모', style: TextStyle(color: Colors.white70)),
                      value: _speak,
                      onChanged: (v) => setState(() => _speak = v ?? false),
                    ),
                  const SizedBox(height: 14),
                  Text(
                    '문항 수 (최대 $_maxCount)',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (total <= 0)
                    Text(
                      '선택한 단어장에 단어가 없습니다.',
                      style: TextStyle(
                        color: Colors.orange.shade200,
                        fontSize: 13,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in presets)
                          ChoiceChip(
                            label: Text('$c'),
                            selected: !usingCustom && _count == c,
                            onSelected: (_) => setState(() {
                              _customCount = null;
                              _count = c;
                            }),
                          ),
                        ChoiceChip(
                          label: Text(
                            usingCustom
                                ? '직접 ($_customCount)'
                                : '직접 (최대$_maxCustom)',
                          ),
                          selected: usingCustom,
                          onSelected: (_) => _pickCustomCount(),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StarBurstButton(
                          onPressed: () => Navigator.pop(context, false),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: const Text('닫기'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: StarBurstButton(
                          onPressed: !canStart
                              ? null
                              : () {
                                  final n = _effectiveCount;
                                  Navigator.pop(context, true);
                                  widget.onStart(
                                    selectedThemes: widget.selectedThemes,
                                    count: n,
                                    testFormat: _speaking ? WordTestFormat.speaking : _format,
                                  );
                                },
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            canStart
                                ? '시작 ($_effectiveCount문항)'
                                : '시작',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
