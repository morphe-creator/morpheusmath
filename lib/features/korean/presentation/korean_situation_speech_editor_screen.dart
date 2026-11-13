import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech_recorder.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech_voice_repository.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

/// 보호자 편집 화면 전용 밝은 색. 앱의 어두운 테마 글자색이
/// 밝은 바탕에 그대로 쓰이지 않도록 화면과 대화상자 모두 이 테마로 감싼다.
class _EditorColors {
  static const background = Color(0xFFE8F4FC);
  static const surface = Colors.white;
  static const ink = Color(0xFF12345B);
  static const subInk = Color(0xFF3F5873);
  static const primary = Color(0xFF1F6FB2);
  static const outline = Color(0xFF9DB8D1);
  static const custom = Color(0xFFFFF1D6);
  static const customInk = Color(0xFF7A4A00);
  static const modified = Color(0xFFDDF3E4);
  static const modifiedInk = Color(0xFF1E6B3A);
  static const base = Color(0xFFE6ECF3);
  static const recording = Color(0xFFC62828);
}

ThemeData _editorTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: _EditorColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: _EditorColors.primary,
        onPrimary: Colors.white,
        surface: _EditorColors.surface,
        onSurface: _EditorColors.ink,
        onSurfaceVariant: _EditorColors.subInk,
        outline: _EditorColors.outline,
        error: _EditorColors.recording,
      );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: _EditorColors.outline),
  );
  return base.copyWith(
    scaffoldBackgroundColor: _EditorColors.background,
    textTheme: base.textTheme.apply(
      bodyColor: _EditorColors.ink,
      displayColor: _EditorColors.ink,
    ),
    iconTheme: const IconThemeData(color: _EditorColors.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: _EditorColors.background,
      foregroundColor: _EditorColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: _EditorColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: _EditorColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFD3E2EF)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: _EditorColors.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: _EditorColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
      contentTextStyle: TextStyle(
        color: _EditorColors.subInk,
        fontSize: 16,
        height: 1.4,
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: _EditorColors.surface,
      surfaceTintColor: Colors.transparent,
      textStyle: TextStyle(color: _EditorColors.ink, fontSize: 16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF6FAFD),
      labelStyle: const TextStyle(color: _EditorColors.subInk),
      floatingLabelStyle: const TextStyle(color: _EditorColors.primary),
      hintStyle: const TextStyle(color: Color(0xFF7A8EA3)),
      counterStyle: const TextStyle(color: _EditorColors.subInk),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _EditorColors.primary, width: 2),
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: _EditorColors.primary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _EditorColors.primary,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _EditorColors.primary,
        side: const BorderSide(color: _EditorColors.primary),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _EditorColors.primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: _EditorColors.ink,
      contentTextStyle: TextStyle(color: Colors.white, fontSize: 15),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

void _showEditorSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: _EditorColors.ink,
      behavior: SnackBarBehavior.floating,
      content: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
    ),
  );
}

class KoreanSituationSpeechEditorScreen extends ConsumerStatefulWidget {
  const KoreanSituationSpeechEditorScreen({super.key, required this.level});

  final KoreanHangulLearningLevel level;

  @override
  ConsumerState<KoreanSituationSpeechEditorScreen> createState() =>
      _KoreanSituationSpeechEditorScreenState();
}

class _KoreanSituationSpeechEditorScreenState
    extends ConsumerState<KoreanSituationSpeechEditorScreen> {
  late List<KoreanSituationSpeechQuestion> _items;
  late final Map<String, KoreanSituationSpeechQuestion> _base;
  final _recorder = KoreanSituationSpeechRecorder();
  final _player = AudioPlayer();
  final _theme = _editorTheme();
  String? _recordingKey;
  String? _playingId;

  @override
  void initState() {
    super.initState();
    final base = KoreanSituationSpeech.questionsFor(widget.level);
    _base = {for (final item in base) item.id: item};
    final overrides = ref
        .read(koreanSituationSpeechRepositoryProvider)
        .loadOverrides();
    final custom = overrides.values.where(
      (item) => !_base.containsKey(item.id),
    );
    _items = [for (final item in base) overrides[item.id] ?? item, ...custom];
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  /// 대화상자도 편집 화면과 같은 밝은 테마로 띄운다.
  Future<T?> _showThemedDialog<T>(WidgetBuilder builder) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) => Theme(
        data: _theme,
        child: Builder(builder: builder),
      ),
    );
  }

  Future<void> _toggleRecording(
    KoreanSituationSpeechQuestion item, {
    required String kind,
  }) async {
    final recordingKey = '${item.id}:$kind';
    if (_recordingKey == recordingKey) {
      final path = await _recorder.stop();
      if (mounted) setState(() => _recordingKey = null);
      if (path != null) {
        await ref
            .read(koreanSituationSpeechVoiceRepositoryProvider)
            .save(item.id, path, kind: kind);
        if (mounted) setState(() {});
      }
      return;
    }
    if (_recordingKey != null) return;
    final path = await _recorder.start(item.id, kind: kind);
    if (!mounted) return;
    if (path == null) {
      _showEditorSnackBar(context, '마이크 권한을 허용한 뒤 다시 시도해 주세요.');
      return;
    }
    setState(() => _recordingKey = recordingKey);
  }

  Future<void> _playRecording(
    KoreanSituationSpeechQuestion item, {
    required String kind,
  }) async {
    final path = ref
        .read(koreanSituationSpeechVoiceRepositoryProvider)
        .pathFor(item.id, kind: kind);
    if (path == null) return;
    if (_playingId == item.id) {
      await _player.stop();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    await _player.stop();
    await _player.play(DeviceFileSource(path));
    if (mounted) setState(() => _playingId = item.id);
    _player.onPlayerComplete.first.then((_) {
      if (mounted && _playingId == item.id) setState(() => _playingId = null);
    });
  }

  Future<void> _edit(int index) async {
    final updated = await _showThemedDialog<KoreanSituationSpeechQuestion>(
      (_) => _SpeechEditDialog(question: _items[index]),
    );
    if (updated == null || !mounted) return;
    await ref
        .read(koreanSituationSpeechRepositoryProvider)
        .saveOverride(updated);
    if (mounted) setState(() => _items[index] = updated);
  }

  Future<void> _addQuestion() async {
    final added = await _showThemedDialog<KoreanSituationSpeechQuestion>(
      (_) => const _SpeechEditDialog(),
    );
    if (added == null || !mounted) return;
    await ref.read(koreanSituationSpeechRepositoryProvider).saveOverride(added);
    if (!mounted) return;
    setState(() => _items.add(added));
    final startRecording = await _showThemedDialog<bool>(
      (dialogContext) => AlertDialog(
        title: const Text('문제를 추가했어요'),
        content: const Text('이 문제를 부모님 목소리로 바로 녹음할까요?'),
        actions: [
          TextButton(
            key: const Key('speech-added-later'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('나중에'),
          ),
          FilledButton.icon(
            key: const Key('speech-added-record'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.mic_none_outlined),
            label: const Text('부모님 녹음 시작'),
          ),
        ],
      ),
    );
    if (startRecording == true && mounted) {
      await _toggleRecording(added, kind: 'prompt');
    }
  }

  Future<void> _restore(int index) async {
    final original = _base[_items[index].id];
    if (original == null) return;
    await ref
        .read(koreanSituationSpeechRepositoryProvider)
        .removeOverride(original.id);
    if (mounted) setState(() => _items[index] = original);
  }

  Future<void> _removeCustom(int index) async {
    final item = _items[index];
    if (_base.containsKey(item.id)) return;
    final ok = await _showThemedDialog<bool>(
      (dialogContext) => AlertDialog(
        title: const Text('추가 문제를 삭제할까요?'),
        content: const Text('문제와 이 문제에 저장한 부모님 녹음도 함께 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _EditorColors.recording,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref
        .read(koreanSituationSpeechRepositoryProvider)
        .removeOverride(item.id);
    final voices = ref.read(koreanSituationSpeechVoiceRepositoryProvider);
    await voices.remove(item.id, kind: 'prompt');
    await voices.remove(item.id, kind: 'explanation');
    if (mounted) setState(() => _items.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _theme,
      child: Scaffold(
        appBar: AppBar(title: const Text('보호자용 대사 편집')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              // 태블릿 가로 화면에서 줄이 너무 길어지지 않게 가운데에 둔다.
              constraints: const BoxConstraints(maxWidth: 1040),
              child: _items.isEmpty
                  ? Column(
                      children: [
                        _editorHeader(),
                        const Expanded(
                          child: Center(
                            child: Text(
                              '편집할 대본이 아직 없어요.',
                              style: TextStyle(
                                color: _EditorColors.subInk,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      itemCount: _items.length + 1,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        if (index == 0) return _editorHeader();
                        return _questionCard(index - 1);
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _questionCard(int itemIndex) {
    final item = _items[itemIndex];
    final original = _base[item.id];
    final isCustom = original == null;
    final isModified =
        original != null &&
        item.toJson().toString() != original.toJson().toString();
    final (tagLabel, tagColor, tagInk) = isCustom
        ? ('부모님 추가 문제', _EditorColors.custom, _EditorColors.customInk)
        : isModified
        ? ('부모님 수정본', _EditorColors.modified, _EditorColors.modifiedInk)
        : ('기본 대본', _EditorColors.base, _EditorColors.subInk);
    return Card(
      key: ValueKey('speech-card-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _edit(itemIndex),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tagColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tagLabel,
                            style: TextStyle(
                              color: tagInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          item.speaker,
                          style: const TextStyle(
                            color: _EditorColors.subInk,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _EditorColors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _voiceButton(item, kind: 'prompt', label: '부모님 녹음'),
                        _voiceButton(item, kind: 'explanation', label: '해설 녹음'),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('edit-speech-${item.id}'),
                tooltip: '대사 수정',
                color: _EditorColors.primary,
                onPressed: () => _edit(itemIndex),
                icon: const Icon(Icons.edit_outlined),
              ),
              if (isCustom)
                IconButton(
                  key: Key('delete-speech-${item.id}'),
                  tooltip: '추가 문제 삭제',
                  color: _EditorColors.recording,
                  onPressed: () => _removeCustom(itemIndex),
                  icon: const Icon(Icons.delete_outline),
                )
              else if (isModified)
                IconButton(
                  key: Key('restore-speech-${item.id}'),
                  tooltip: '기본 대본으로 되돌리기',
                  color: _EditorColors.subInk,
                  onPressed: () => _restore(itemIndex),
                  icon: const Icon(Icons.restore_outlined),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editorHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '문제 녹음',
                style: TextStyle(
                  color: _EditorColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '문제를 눌러 대사를 고치고, 마이크 버튼으로 부모님 목소리를 녹음해요.',
                style: TextStyle(color: _EditorColors.subInk, fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          key: const Key('add-speech-question'),
          onPressed: _addQuestion,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('문제 추가'),
        ),
      ],
    ),
  );

  Widget _voiceButton(
    KoreanSituationSpeechQuestion item, {
    required String kind,
    required String label,
  }) {
    final key = '${item.id}:$kind';
    final hasRecording =
        ref
            .read(koreanSituationSpeechVoiceRepositoryProvider)
            .pathFor(item.id, kind: kind) !=
        null;
    final isRecording = _recordingKey == key;
    final color = isRecording
        ? _EditorColors.recording
        : (hasRecording ? _EditorColors.primary : _EditorColors.subInk);
    final status = isRecording ? '녹음 중' : (hasRecording ? '녹음됨' : '녹음 없음');
    return PopupMenuButton<String>(
      key: Key('voice-$kind-${item.id}'),
      tooltip: label,
      onSelected: (action) {
        if (action == 'record') _toggleRecording(item, kind: kind);
        if (action == 'play') _playRecording(item, kind: kind);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'record',
          child: Text(isRecording ? '$label 마치기' : '$label 시작'),
        ),
        if (hasRecording)
          PopupMenuItem(value: 'play', child: Text('$label 듣기')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isRecording
              ? const Color(0xFFFDECEC)
              : const Color(0xFFF2F7FB),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRecording
                  ? Icons.stop
                  : (hasRecording ? Icons.mic : Icons.mic_none_outlined),
              size: 18,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              '$label · $status',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeechEditDialog extends StatefulWidget {
  const _SpeechEditDialog({this.question});

  final KoreanSituationSpeechQuestion? question;

  @override
  State<_SpeechEditDialog> createState() => _SpeechEditDialogState();
}

class _SpeechEditDialogState extends State<_SpeechEditDialog> {
  late final TextEditingController _speaker;
  late final TextEditingController _line;
  late final TextEditingController _explanation;
  late final List<TextEditingController> _choices;

  /// 정답은 보기 칸 번호로 기억한다. 보기 글자가 비어 있거나 같아도
  /// 드롭다운 값이 겹치지 않고, 보기를 고쳐도 정답이 따라간다.
  int? _answerIndex;
  String? _error;

  @override
  void initState() {
    super.initState();
    final question = widget.question;
    _speaker = TextEditingController(text: question?.speaker ?? '');
    _line = TextEditingController(text: question?.line ?? '');
    _explanation = TextEditingController(text: question?.explanation ?? '');
    final initial = question?.choices ?? const <String>[];
    _choices = [
      for (var index = 0; index < 4; index++)
        TextEditingController(
          text: index < initial.length ? initial[index] : '',
        ),
    ];
    final answerIndex = question == null
        ? -1
        : initial.take(4).toList().indexOf(question.answer);
    _answerIndex = answerIndex >= 0 ? answerIndex : null;
  }

  @override
  void dispose() {
    _speaker.dispose();
    _line.dispose();
    _explanation.dispose();
    for (final controller in _choices) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    final speaker = _speaker.text.trim();
    final line = _line.text.trim();
    final explanation = _explanation.text.trim();
    final choices = _choices
        .map((controller) => controller.text.trim())
        .toList();
    final answerIndex = _answerIndex;
    String? error;
    if (speaker.isEmpty || line.isEmpty || explanation.isEmpty) {
      error = '상대방, 들려줄 말, 설명을 모두 적어 주세요.';
    } else if (choices.any((choice) => choice.isEmpty)) {
      error = '보기 4개를 모두 적어 주세요.';
    } else if (choices.toSet().length != 4) {
      error = '보기 4개는 서로 달라야 해요.';
    } else if (answerIndex == null) {
      error = '정답 보기를 골라 주세요.';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(
      KoreanSituationSpeechQuestion(
        id:
            widget.question?.id ??
            'SPEECH-CUSTOM-${DateTime.now().microsecondsSinceEpoch}',
        speaker: speaker,
        line: line,
        choices: choices,
        answer: choices[answerIndex!],
        explanation: explanation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filled = [
      for (var index = 0; index < _choices.length; index++)
        if (_choices[index].text.trim().isNotEmpty) index,
    ];
    final answerValue = _answerIndex != null && filled.contains(_answerIndex)
        ? _answerIndex
        : null;
    return Dialog(
      key: const Key('speech-edit-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.question == null ? '문제 추가' : '대사 수정',
                style: const TextStyle(
                  color: _EditorColors.ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '아이에게 들려줄 말과 보기 내용을 부모님이 직접 만들 수 있어요.',
                style: TextStyle(color: _EditorColors.subInk, fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('speech-field-speaker'),
                controller: _speaker,
                maxLength: 20,
                decoration: const InputDecoration(labelText: '상대방 (예: 친구, 엄마)'),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('speech-field-line'),
                controller: _line,
                maxLength: 100,
                maxLines: 2,
                decoration: const InputDecoration(labelText: '상황에서 들려줄 말'),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  // 가로가 넓으면 보기를 2열로 놓는다.
                  final twoColumns = constraints.maxWidth >= 520;
                  final width = twoColumns
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      for (var index = 0; index < _choices.length; index++)
                        SizedBox(
                          width: width,
                          child: TextField(
                            key: Key('speech-field-choice-$index'),
                            controller: _choices[index],
                            maxLength: 50,
                            maxLines: 2,
                            minLines: 1,
                            decoration: InputDecoration(
                              labelText: '보기 ${index + 1}',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                key: ValueKey(
                  'speech-field-answer-$answerValue-${filled.join(',')}',
                ),
                initialValue: answerValue,
                isExpanded: true,
                dropdownColor: _EditorColors.surface,
                style: const TextStyle(color: _EditorColors.ink, fontSize: 16),
                iconEnabledColor: _EditorColors.ink,
                decoration: InputDecoration(
                  labelText: '정답 보기',
                  helperText: filled.isEmpty
                      ? '보기를 먼저 적으면 정답을 고를 수 있어요.'
                      : null,
                  helperStyle: const TextStyle(color: _EditorColors.subInk),
                ),
                items: [
                  for (final index in filled)
                    DropdownMenuItem<int>(
                      value: index,
                      child: Text(
                        '${index + 1}. ${_choices[index].text.trim()}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _EditorColors.ink),
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _answerIndex = value),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('speech-field-explanation'),
                controller: _explanation,
                maxLength: 140,
                maxLines: 3,
                minLines: 2,
                decoration: const InputDecoration(labelText: '아이에게 보여줄 설명'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 4),
                Container(
                  key: const Key('speech-edit-error'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: _EditorColors.recording,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('취소'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('speech-edit-save'),
                    onPressed: _save,
                    child: const Text('저장'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
