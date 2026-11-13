import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 문제 생산소 지문 목록 — 제목·본문 편집 팝업.
class PassageEditDialog extends StatefulWidget {
  const PassageEditDialog({super.key, required this.passage});

  final EnglishPassage passage;

  static Future<EnglishPassage?> show(
    BuildContext context,
    EnglishPassage passage,
  ) {
    return showDialog<EnglishPassage>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => PassageEditDialog(passage: passage),
    );
  }

  @override
  State<PassageEditDialog> createState() => _PassageEditDialogState();
}

class _PassageEditDialogState extends State<PassageEditDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.passage.title);
    _contentCtrl = TextEditingController(text: widget.passage.text);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  List<String>? _alignKoreanTranslations(String newText) {
    final existing = widget.passage.koreanTranslations;
    if (existing == null || existing.isEmpty) return existing;

    final sentenceCount = EnglishPassage(
      id: widget.passage.id,
      title: widget.passage.title,
      text: newText,
    ).sentences.length;

    final aligned = List<String>.from(existing);
    if (aligned.length > sentenceCount) {
      aligned.removeRange(sentenceCount, aligned.length);
    } else {
      while (aligned.length < sentenceCount) {
        aligned.add('');
      }
    }
    return aligned;
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final text = _contentCtrl.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('제목을 입력해주세요.')),
      );
      return;
    }
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('지문 내용을 입력해주세요.')),
      );
      return;
    }

    final sentenceCount = EnglishPassage.splitSentences(text).length;
    if (sentenceCount > PassageAppendUtils.maxSentences) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '지문은 최대 ${PassageAppendUtils.maxSentences}문장까지입니다. '
            '(현재 $sentenceCount문장)',
          ),
        ),
      );
      return;
    }

    final textChanged = text != widget.passage.text.trim();
    Navigator.of(context).pop(
      widget.passage.copyWith(
        title: title,
        text: text,
        koreanTranslations: textChanged
            ? _alignKoreanTranslations(text)
            : widget.passage.koreanTranslations,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const accent = Color(0xFF80DEEA);
    // 키보드가 올라오면 본문 최소 줄 수를 줄여 하단 액션과 겹치지 않게 한다.
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final contentMinLines = keyboardUp ? 4 : 10;
    final contentMaxLines = keyboardUp ? 8 : 16;

    return CosmicDialogShell(
      title: '지문 편집',
      accentColor: accent,
      maxWidth: 520,
      actionsInHeader: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: CosmicDialogShell.cancelButtonStyle,
          child: Text(l10n.cancel),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: Text(l10n.save),
          style: CosmicDialogShell.primaryButtonStyle(accent),
        ),
      ],
      // 스크롤은 CosmicDialogShell이 담당 — 여기서 또 감싸면 높이 계산이 꼬인다.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '문제 생산은 ${PassageAppendUtils.recommendedSentences}문장 이하를 권장합니다. '
            '분석은 최대 ${PassageAppendUtils.maxSentences}문장까지 가능합니다.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 11,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '제목',
            style: TextStyle(
              color: accent.withValues(alpha: 0.95),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _titleCtrl,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: '지문 제목',
              hintStyle:
                  TextStyle(color: Colors.white.withValues(alpha: 0.35)),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.35)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.25)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.7)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '지문 내용',
            style: TextStyle(
              color: accent.withValues(alpha: 0.95),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _contentCtrl,
            minLines: contentMinLines,
            maxLines: contentMaxLines,
            style: const TextStyle(color: Colors.white, height: 1.45),
            decoration: InputDecoration(
              hintText: '영어 지문 본문',
              hintStyle:
                  TextStyle(color: Colors.white.withValues(alpha: 0.35)),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.35)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.25)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.7)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '※ AI 축출 지문은 문장 사이 // 를 그대로 두면 문장 구분이 유지됩니다.\n'
            '※ OCR·직접 입력은 Mr. Miss. 같은 약어에서 문장을 나누지 않습니다.\n'
            '※ 본문을 수정하면 문장 수에 맞게 한국어 해석 줄 수가 자동 조정됩니다.\n'
            '※ AI 문제 DB·분석 데이터는 유지됩니다.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
