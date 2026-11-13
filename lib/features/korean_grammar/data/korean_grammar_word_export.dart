import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_manuscripts.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

/// 국어 문법학습소 AppBar용 워드 받기.
class KoreanGrammarWordSaveButton extends StatelessWidget {
  const KoreanGrammarWordSaveButton({
    super.key,
    required this.onPressed,
    this.exporting = false,
  });

  final VoidCallback? onPressed;
  final bool exporting;

  @override
  Widget build(BuildContext context) {
    if (exporting) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFD8C3A0),
          ),
        ),
      );
    }
    return IconButton(
      tooltip: '워드 받기',
      onPressed: onPressed,
      icon: const Icon(Icons.description_outlined, size: 22),
      color: const Color(0xFFE8D5B5),
    );
  }
}

Future<File> saveKoreanGrammarManuscript(String levelId) async {
  final assetPath = koreanGrammarManuscriptAssetPath(levelId);
  final name = koreanGrammarManuscriptFileName(levelId);
  if (assetPath == null || name == null) {
    throw StateError('이 단원에 연결된 Word 원고가 없습니다.');
  }
  final data = await rootBundle.load(assetPath);
  final bytes = data.buffer.asUint8List();
  final dir = await MathWorksheetExporter.preferredSaveDirectory();
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

Future<void> showKoreanGrammarWordDialog(
  BuildContext context, {
  required String levelId,
}) {
  var exporting = false;
  final topic = KoreanGrammarForest.topicIdOf(levelId);
  final level = KoreanGrammarForest.byId(levelId);
  final title = level?.titleKo ?? topic;
  final hasFile = koreanGrammarHasManuscript(levelId);
  final isReview = topic.contains('-R');

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> run() async {
            setState(() => exporting = true);
            try {
              final file = await saveKoreanGrammarManuscript(levelId);
              if (!dialogContext.mounted) return;
              await showDocumentSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText: isReview ? '국어 문법학습소 총괄평가' : '국어 문법학습소 내용정리',
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } catch (e) {
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('문서 저장 실패: $e')));
            } finally {
              if (dialogContext.mounted) {
                setState(() => exporting = false);
              }
            }
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF2A1A0E),
            title: const Text(
              '워드 받기',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  hasFile
                      ? (isReview
                            ? '이 단원 총괄평가 Word를 기기에 저장합니다. 앱 문제와 같은 원고입니다.'
                            : '이 단원 내용정리 Word를 기기에 저장합니다. 개념 DualPane과 연습 선지의 원본입니다.')
                      : '이 단원에 연결된 Word 원고가 아직 없습니다.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: exporting
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: const Text('닫기'),
              ),
              TextButton(
                onPressed: exporting || !hasFile ? null : run,
                child: Text(exporting ? '저장 중…' : '워드 받기'),
              ),
            ],
          );
        },
      );
    },
  );
}
