import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/content_download/content_download_flow.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:morpheusmath/features/social/data/social_manuscript_files.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

Color _manuscriptTone(int index) => switch (index) {
  0 => SocialStudyChrome.seal,
  1 => SocialStudyChrome.peace,
  _ => SocialStudyChrome.justice,
};

class _ManuscriptFileButton extends StatelessWidget {
  const _ManuscriptFileButton({
    required this.file,
    required this.color,
    required this.onPressed,
    required this.keyPrefix,
  });

  final SocialManuscriptFile file;
  final Color color;
  final VoidCallback onPressed;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: ValueKey('$keyPrefix-${file.label}'),
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        file.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
      ),
    );
  }
}

Future<File> saveSocialManuscript(SocialManuscriptFile manuscript) async {
  final data = await rootBundle.load(manuscript.assetPath);
  final dir = await MathWorksheetExporter.preferredSaveDirectory();
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final file = File(
    '${dir.path}${Platform.pathSeparator}${manuscript.fileName}',
  );
  await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
  return file;
}

Future<void> showSocialManuscriptSheet(
  BuildContext context, {
  required String unitTitle,
  required String bookLabel,
  required List<SocialManuscriptFile> files,
  bool word = false,
}) {
  final kind = word ? 'Word' : '원고 PDF';
  final keyPrefix = word ? 'social-word-file' : 'social-pdf-file';
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF2A241C).withValues(alpha: 0.46),
    builder: (sheetContext) => Consumer(
      builder: (sheetContext, ref, _) => Dialog(
        backgroundColor: SocialStudyChrome.paperCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: SocialStudyChrome.line),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$unitTitle $kind',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  word
                      ? '고른 Word 파일이 기기의 다운로드 폴더에 저장됩니다.'
                      : '받은 파일은 오른쪽 위에 모페스쿨이 있고, 마지막에 저작권과 스토어 안내가 있습니다.',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < files.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _ManuscriptFileButton(
                        file: files[i],
                        color: _manuscriptTone(i),
                        keyPrefix: keyPrefix,
                        onPressed: () async {
                          final file = files[i];
                          try {
                            // 사회 원고는 다시 다듬는 중이라 서버에서 내렸다. 앱에 든 파일을 쓴다.
                            if (file.assetPath.endsWith('.docx') &&
                                !contentDownloadIsTeacher(ref)) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(
                                  content: Text('Word 파일은 선생님 구독에서 받을 수 있습니다. 학생은 PDF를 받아 주세요.'),
                                ),
                              );
                              return;
                            }
                            final saved = await saveSocialManuscript(file);
                            if (!sheetContext.mounted) return;
                            Navigator.of(sheetContext).pop();
                            if (!context.mounted) return;
                            await showDocumentSavedDialog(
                              context: context,
                              filePath: saved.path,
                              shareText:
                                  '모페스쿨 $bookLabel $unitTitle ${file.label}',
                              shareSubject: file.fileName,
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  word
                                      ? 'Word 파일을 저장하지 못했습니다.'
                                      : '원고 PDF를 저장하지 못했습니다.',
                                ),
                              ),
                            );
                          }
                        },
                      )),
                    ],
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: SocialStudyChrome.inkSoft,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('닫기'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
