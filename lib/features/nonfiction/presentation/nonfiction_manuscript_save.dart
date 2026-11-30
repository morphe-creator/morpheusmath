import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/content_download/content_download_flow.dart';
import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_manuscript_files.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 1·2단원은 무료, 이후는 트리자유이용권.
bool nonfictionCanTakeManuscript(
  LessonMasteryStore store,
  NonfictionUnit unit,
) {
  if (store.nonfictionOwned) return true;
  return NonfictionCatalog.chapterNumber(unit.id) <=
      StarEconomy.freeLessonChapterCount;
}

/// 단원 원고 받기. 학생은 PDF, 선생님 구독은 Word도. 파일은 서버(Storage)에서 받는다.
Future<void> showNonfictionManuscriptDialog(
  BuildContext context,
  WidgetRef ref, {
  required NonfictionUnit unit,
}) {
  var busy = false;
  final teacher = contentDownloadIsTeacher(ref);
  final exts = allowedContentExts(isTeacher: teacher);
  final pdf = nonfictionManuscriptContent(unit.id, 'pdf');
  final title = pdf?.title ?? unit.displayTitle;

  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF2A241C).withValues(alpha: 0.46),
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> run(String ext) async {
            final file = nonfictionManuscriptContent(unit.id, ext);
            if (file == null) return;
            setState(() => busy = true);
            try {
              final saved = await runContentDownload(
                context: context,
                ref: ref,
                file: file,
                category: StarLedgerCategory.nonfictionLesson,
              );
              if (saved == null || !dialogContext.mounted) return;
              await showDocumentSavedDialog(
                context: dialogContext,
                filePath: saved.path,
                shareText: NonfictionLabels.shareUnit(unit.displayTitle),
                shareSubject: file.displayName,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } finally {
              if (dialogContext.mounted) setState(() => busy = false);
            }
          }

          final actions = <Widget>[
            TextButton(
              key: const ValueKey('nonfiction-file-close'),
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              style: TextButton.styleFrom(
                foregroundColor: SocialStudyChrome.inkSoft,
              ),
              child: const Text('닫기'),
            ),
            if (exts.contains('pdf'))
              FilledButton(
                key: const ValueKey('nonfiction-file-pdf'),
                onPressed: busy || pdf == null ? null : () => run('pdf'),
                style: FilledButton.styleFrom(
                  backgroundColor: SocialStudyChrome.seal,
                  foregroundColor: Colors.white,
                ),
                child: Text(busy ? '받는 중…' : 'PDF 파일받기'),
              ),
            if (exts.contains('docx') &&
                nonfictionManuscriptContent(unit.id, 'docx') != null)
              FilledButton(
                key: const ValueKey('nonfiction-file-word'),
                onPressed: busy || pdf == null ? null : () => run('docx'),
                style: FilledButton.styleFrom(
                  backgroundColor: SocialStudyChrome.justice,
                  foregroundColor: Colors.white,
                ),
                child: Text(busy ? '받는 중…' : 'Word 파일받기'),
              ),
          ];

          return Dialog(
            backgroundColor: SocialStudyChrome.paperCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: SocialStudyChrome.line),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      teacher ? '원고 파일받기' : 'PDF 파일받기',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pdf == null
                          ? '이 단원에 연결된 원고가 아직 없습니다.'
                          : '처음 받기는 무료이고, 같은 파일을 다시 받으면 노랑별 '
                              '$redownloadYellowCost개가 듭니다. 받은 파일은 기기에 남아 '
                              '다시 열 때는 무료입니다.',
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (var i = 0; i < actions.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(child: actions[i]),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
