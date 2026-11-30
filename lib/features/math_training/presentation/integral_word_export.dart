import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/math_training/data/integral_word_manuscripts.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:url_launcher/url_launcher.dart';

/// 적분 개념 화면용 워드 받기 아이콘. 국어 문법학습소 버튼과 같은 역할이다.
class IntegralWordSaveButton extends StatelessWidget {
  const IntegralWordSaveButton({
    super.key,
    required this.levelId,
    this.exporting = false,
  });

  final String levelId;
  final bool exporting;

  @override
  Widget build(BuildContext context) {
    if (exporting) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white70,
          ),
        ),
      );
    }
    return IconButton(
      tooltip: '워드 받기',
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      onPressed: () => saveAndShowIntegralWord(context, levelId: levelId),
      icon: const Icon(Icons.description_outlined, size: 20),
      color: Colors.white,
    );
  }
}

/// 앱에 들어 있는 Word를 그대로 다운로드 폴더에 복사한다.
Future<File> saveIntegralWordManuscript(String levelId) async {
  final item = IntegralWordManuscripts.of(levelId);
  if (item == null) {
    throw StateError('이 단원에 연결된 Word 원고가 없습니다.');
  }
  final data = await rootBundle.load(item.assetPath);
  final bytes = data.buffer.asUint8List();
  final dir = await MathWorksheetExporter.preferredSaveDirectory();
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final file = File('${dir.path}${Platform.pathSeparator}${item.displayName}');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

Future<void> saveAndShowIntegralWord(
  BuildContext context, {
  required String levelId,
}) async {
  try {
    final file = await saveIntegralWordManuscript(levelId);
    if (!context.mounted) return;
    await showDocumentSavedDialog(
      context: context,
      filePath: file.path,
      shareText: '모페스쿨 적분 Word',
      shareSubject: IntegralWordManuscripts.displayName(levelId),
      showSnackBar: false,
    );
    if (!context.mounted) return;
    final path = file.path;
    final uri = Uri.file(path);
    final canOpen = await canLaunchUrl(uri);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('저장됨: $path'),
        duration: const Duration(seconds: 6),
        action: canOpen
            ? SnackBarAction(
                label: '열기',
                onPressed: () {
                  unawaited(
                    launchUrl(uri, mode: LaunchMode.externalApplication),
                  );
                },
              )
            : null,
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('문서 저장 실패: $e')));
  }
}
