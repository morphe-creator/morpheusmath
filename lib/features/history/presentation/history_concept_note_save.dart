import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/content_download/content_download_flow.dart';
import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/history/data/history_concept_notes.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

/// 역사학습소 AppBar용 개념정리 받기 (고등한국사).
/// 학생은 PDF, 선생님 구독은 Word도. 파일은 서버(Storage)에서 받는다.
class HistoryConceptNoteButton extends ConsumerWidget {
  const HistoryConceptNoteButton({super.key, required this.levelId});

  final String levelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teacher = contentDownloadIsTeacher(ref);
    return IconButton(
      tooltip: teacher ? 'PDF·Word 받기' : 'PDF 받기',
      onPressed: () =>
          showHistoryConceptNoteDialog(context, ref, levelId: levelId),
      icon: const Icon(Icons.description_outlined, size: 22),
      color: const Color(0xFFE8D5B5),
    );
  }
}

/// 번들 Word(한 버전 동안 남겨 두는 대체 경로). 서버에 연결할 수 없을 때 선생님 Word에만 쓴다.
Future<File> saveHistoryConceptNote(String levelId) async {
  final assetPath = historyConceptNoteAssetPath(levelId);
  final name = historyConceptNoteFileName(levelId);
  if (assetPath == null || name == null) {
    throw StateError('이 단원에 연결된 개념정리 Word가 없습니다.');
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

Future<void> showHistoryConceptNoteDialog(
  BuildContext context,
  WidgetRef ref, {
  required String levelId,
}) {
  var busy = false;
  final teacher = contentDownloadIsTeacher(ref);
  final exts = allowedContentExts(isTeacher: teacher);
  final pdf = historyConceptNoteContent(levelId, 'pdf');
  final title = pdf?.title ?? '개념정리';

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> run(String ext) async {
            final f = historyConceptNoteContent(levelId, ext);
            if (f == null) return;
            setState(() => busy = true);
            try {
              File? file;
              if (f.isWord && !FirebaseBootstrap.isReady) {
                file = await saveHistoryConceptNote(levelId);
              } else {
                file = await runContentDownload(
                  context: context,
                  ref: ref,
                  file: f,
                  category: StarLedgerCategory.historyLesson,
                );
              }
              if (file == null || !dialogContext.mounted) return;
              await showDocumentSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText: '역사학습소 개념정리',
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('문서 저장 실패: $e')));
            } finally {
              if (dialogContext.mounted) setState(() => busy = false);
            }
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF2A1A0E),
            title: Text(
              teacher ? '개념정리 받기' : 'PDF 받기',
              style: const TextStyle(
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
                  pdf == null
                      ? '이 단원에 연결된 개념정리가 아직 없습니다.'
                      : '그림·연표·확인 문제가 들어 있는 개념정리입니다.\n'
                            '처음 받기는 무료이고, 같은 파일을 다시 받으면 노랑별 '
                            '$redownloadYellowCost개가 듭니다. 받은 파일은 기기에 남아 '
                            '다시 열 때는 무료입니다.',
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
                onPressed: busy ? null : () => Navigator.pop(dialogContext),
                child: const Text('닫기'),
              ),
              if (exts.contains('docx') && historyConceptNoteContent(levelId, 'docx') != null)
                TextButton(
                  onPressed: busy || pdf == null ? null : () => run('docx'),
                  child: const Text('Word 받기'),
                ),
              TextButton(
                onPressed: busy || pdf == null ? null : () => run('pdf'),
                child: Text(busy ? '받는 중…' : 'PDF 받기'),
              ),
            ],
          );
        },
      );
    },
  );
}
