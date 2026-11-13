import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/content_download/content_download_flow.dart';
import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_manuscripts.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// 개념정리 Word vs 연습(영작) Word.
enum GrammarWordKind { concept, practice }

/// 문법학습소 AppBar · 시트용 워드 받기 아이콘.
class GrammarWordSaveButton extends StatelessWidget {
  const GrammarWordSaveButton({
    super.key,
    required this.onPressed,
    this.exporting = false,
    this.compact = false,
  });

  final VoidCallback? onPressed;
  final bool exporting;
  final bool compact;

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
            color: Color(0xFF80DEEA),
          ),
        ),
      );
    }
    if (compact) {
      return IconButton(
        tooltip: '워드 받기',
        onPressed: onPressed,
        icon: const Icon(Icons.description_outlined, size: 22),
        color: const Color(0xFF80DEEA),
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      );
    }
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.description_outlined, size: 18),
      label: const Text(
        '워드 받기',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFE0F7FA),
      ),
    );
  }
}

Future<bool> _spendWordExport({
  required BuildContext context,
  required WidgetRef ref,
}) {
  return WalletStarGate.trySpend(
    context: context,
    ref: ref,
    cost: StarEconomy.englishGrammarWordExport,
    actionLabel: '워드 받기',
    kind: StarKind.yellow,
    category: StarLedgerCategory.enGrammar,
  );
}

Future<void> _refundWordExport(WidgetRef ref) async {
  await ref
      .read(gamificationRepositoryProvider)
      .addStars(
        StarKind.yellow,
        StarEconomy.englishGrammarWordExport,
        category: StarLedgerCategory.refund,
        labelKo: '워드 받기 실패 환급',
      );
  ref.invalidate(gamificationRepositoryProvider);
}

Future<void> showGrammarUnitWordDialog(
  BuildContext context, {
  required WidgetRef ref,
  required String levelId,
  GrammarWordKind kind = GrammarWordKind.concept,
}) {
  var exporting = false;
  final isPractice = kind == GrammarWordKind.practice;
  if (!isPractice && FirebaseBootstrap.isReady) {
    final cover = GrammarWorksheetExporter.resolveUnit(levelId).cover;
    if (grammarHasAppliedManuscript(cover.id)) {
      return _showGrammarServerConceptDialog(context, ref: ref, levelId: levelId);
    }
  }

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> run() async {
            setState(() => exporting = true);
            final paid = await _spendWordExport(
              context: dialogContext,
              ref: ref,
            );
            if (!paid) {
              if (dialogContext.mounted) setState(() => exporting = false);
              return;
            }
            try {
              final file = await GrammarWorksheetExporter.exportUnit(
                levelId: levelId,
                includeConcept: !isPractice,
                includePractice: isPractice,
                includeAnswers: true,
                saveToDevice: true,
                // 연습은 개념 반영 원고가 아니라 앱 문제로 영작지를 만든다.
                useAppliedManuscript: !isPractice,
              );
              if (!dialogContext.mounted) return;
              await _showSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText: isPractice
                    ? '문법학습소 영작 연습'
                    : '문법학습소 개념정리',
                forPractice: isPractice,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } catch (e) {
              await _refundWordExport(ref);
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('문서 저장 실패: $e')),
              );
            } finally {
              if (dialogContext.mounted) {
                setState(() => exporting = false);
              }
            }
          }

          final resolved = GrammarWorksheetExporter.resolveUnit(levelId);
          final desc = isPractice
              ? '연습 문제(풀이)를 바탕으로 영작 연습지를 만듭니다. '
                  '모페스쿨 출처 표기가 들어갑니다.'
              : (grammarHasAppliedManuscript(resolved.cover.id)
                  ? '이 단원에 반영한 개념정리 Word를 기기에 저장합니다.'
                  : '이 단원은 원고용 Word가 없어 앱 개념 내용으로 Word를 만듭니다.');
          return AlertDialog(
            backgroundColor: const Color(0xFF1A2A3A),
            title: Text(
              isPractice ? '영작 연습 워드' : '개념정리 워드',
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
                  resolved.cover.titleKo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  resolved.cover.subtitleKo,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  desc,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '노랑 별 ${StarEconomy.englishGrammarWordExport}개가 사용됩니다.',
                  style: const TextStyle(
                    color: Color(0xFFFBBF24),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: exporting ? null : () => Navigator.pop(dialogContext),
                child: const Text('닫기'),
              ),
              TextButton(
                onPressed: exporting ? null : run,
                child: Text(
                  exporting
                      ? '저장 중…'
                      : '워드 받기 (노랑 ${StarEconomy.englishGrammarWordExport})',
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> showGrammarMapWordPicker(
  BuildContext context, {
  required WidgetRef ref,
}) {
  var exporting = false;
  var status = '';

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> runUnit(String levelId) async {
            setState(() {
              exporting = true;
              status = 'Word 파일 저장 중…';
            });
            final paid = await _spendWordExport(
              context: dialogContext,
              ref: ref,
            );
            if (!paid) {
              if (dialogContext.mounted) {
                setState(() {
                  exporting = false;
                  status = '';
                });
              }
              return;
            }
            try {
              final file = await GrammarWorksheetExporter.exportUnit(
                levelId: levelId,
                includeConcept: true,
                includePractice: false,
                includeAnswers: true,
                saveToDevice: true,
                useAppliedManuscript: true,
              );
              if (!dialogContext.mounted) return;
              await _showSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText: '문법학습소 개념정리',
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } catch (e) {
              await _refundWordExport(ref);
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('문서 저장 실패: $e')),
              );
            } finally {
              if (dialogContext.mounted) {
                setState(() {
                  exporting = false;
                  status = '';
                });
              }
            }
          }

          Future<void> runCycle(int cycle) async {
            setState(() {
              exporting = true;
              status = '${['', '핵심', '수식어구', '심화'][cycle]} 묶음 저장 중…';
            });
            final paid = await _spendWordExport(
              context: dialogContext,
              ref: ref,
            );
            if (!paid) {
              if (dialogContext.mounted) {
                setState(() {
                  exporting = false;
                  status = '';
                });
              }
              return;
            }
            try {
              final file = await GrammarWorksheetExporter.exportCycle(
                cycle: cycle,
                includeConcept: true,
                includePractice: true,
                includeAnswers: true,
                saveToDevice: true,
                asZip: true,
              );
              if (!dialogContext.mounted) return;
              await _showSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText: '문법학습소 ${['', '핵심', '수식어구', '심화'][cycle]} 반영 원고',
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } catch (e) {
              await _refundWordExport(ref);
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('문서 저장 실패: $e')),
              );
            } finally {
              if (dialogContext.mounted) {
                setState(() {
                  exporting = false;
                  status = '';
                });
              }
            }
          }

          final units = GrammarWorksheetExporter.allTheoryCovers();
          return AlertDialog(
            backgroundColor: const Color(0xFF1A2A3A),
            title: const Text(
              '워드 받기',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '개념정리 Word를 한 단원 또는 구간 묶음(zip)으로 저장합니다. '
                      '받을 때마다 노랑 별 ${StarEconomy.englishGrammarWordExport}개가 사용됩니다. '
                      '연습(영작) Word는 연습 화면의 워드 받기에서 받으세요.',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    if (status.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          status,
                          style: const TextStyle(
                            color: Color(0xFF80DEEA),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const Text(
                      '구간 묶음',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final e in const [
                          (1, '핵심'),
                          (2, '수식어구'),
                          (3, '심화'),
                        ])
                          OutlinedButton(
                            onPressed: exporting ? null : () => runCycle(e.$1),
                            child: Text(e.$2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      '단원',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...units.map((cover) {
                      return ListTile(
                        dense: true,
                        enabled: !exporting,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          cover.titleKo,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          cover.subtitleKo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 11,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.description_outlined,
                          color: Color(0xFF80DEEA),
                          size: 18,
                        ),
                        onTap: exporting ? null : () => runUnit(cover.id),
                      );
                    }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: exporting ? null : () => Navigator.pop(dialogContext),
                child: const Text('닫기'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> _showSavedDialog({
  required BuildContext context,
  required String filePath,
  required String shareText,
  bool forPractice = false,
}) {
  return showDocumentSavedDialog(
    context: context,
    filePath: filePath,
    shareText: shareText,
    accentColor: const Color(0xFF80DEEA),
    bullets: forPractice
        ? const [
            '연습 문제를 영작 형식으로 만든 Word입니다.',
            '하단 출처: © 모페스쿨 / morpheschool · 문법학습소',
            '다운로드 폴더에 저장됩니다.',
          ]
        : const [
            '개념정리 Word 원고입니다.',
            '하단 출처: © 모페스쿨 / morpheschool · 문법학습소',
            '다운로드 폴더에 저장됩니다.',
          ],
  );
}

/// 반영 원고가 있는 단원: 서버에서 받는다. 학생 PDF, 선생님 구독은 Word도.
/// 첫 받기 무료, 같은 파일 다시 받기 노랑별 2개, 고친 파일은 무료.
Future<void> _showGrammarServerConceptDialog(
  BuildContext context, {
  required WidgetRef ref,
  required String levelId,
}) {
  var busy = false;
  final cover = GrammarWorksheetExporter.resolveUnit(levelId).cover;
  final teacher = contentDownloadIsTeacher(ref);
  final exts = allowedContentExts(isTeacher: teacher);
  final stem = GrammarWorksheetExporter.safeFileStem(cover.titleKo);

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> run(String ext) async {
            final f = grammarManuscriptContent(
              cover.id,
              ext,
              displayStem: stem,
              title: cover.titleKo,
            );
            if (f == null) return;
            setState(() => busy = true);
            try {
              final file = await runContentDownload(
                context: context,
                ref: ref,
                file: f,
                category: StarLedgerCategory.enGrammar,
              );
              if (file == null || !dialogContext.mounted) return;
              await _showSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText: '문법학습소 개념정리',
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } finally {
              if (dialogContext.mounted) setState(() => busy = false);
            }
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF1A2A3A),
            title: Text(
              teacher ? '개념정리 받기' : '개념정리 PDF',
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
                  cover.titleKo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '처음 받기는 무료이고, 같은 파일을 다시 받으면 노랑별 '
                  '$redownloadYellowCost개가 듭니다. 받은 파일은 기기에 남아 '
                  '다시 열 때는 무료입니다.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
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
              if (exts.contains('docx'))
                TextButton(
                  onPressed: busy ? null : () => run('docx'),
                  child: const Text('Word 받기'),
                ),
              TextButton(
                onPressed: busy ? null : () => run('pdf'),
                child: Text(busy ? '받는 중…' : 'PDF 받기'),
              ),
            ],
          );
        },
      );
    },
  );
}
