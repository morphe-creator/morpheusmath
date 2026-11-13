import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:share_plus/share_plus.dart';

/// 문서 저장 후 공유·인쇄. [CosmicDialogShell] 과 같은 우주 테마.
Future<void> showDocumentSavedDialog({
  required BuildContext context,
  required String filePath,
  required String shareText,
  String? shareSubject,
  List<String> bullets = const [],
  Color accentColor = const Color(0xFF7DD3FC),
  bool showSnackBar = true,
}) async {
  if (!context.mounted) return;
  final name = filePath.split(RegExp(r'[/\\]')).last;

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return CosmicDialogShell(
        title: '문서 저장 완료',
        accentColor: accentColor,
        maxWidth: 440,
        actions: [
          TextButton(
            style: CosmicDialogShell.cancelButtonStyle,
            onPressed: () => Navigator.pop(ctx),
            child: const Text('닫기'),
          ),
          FilledButton(
            style: CosmicDialogShell.primaryButtonStyle(accentColor),
            onPressed: () async {
              Navigator.pop(ctx);
              await SharePlus.instance.share(
                ShareParams(
                  files: [XFile(filePath)],
                  text: shareText,
                  subject: shareSubject ?? name,
                ),
              );
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.ios_share, size: 16),
                SizedBox(width: 6),
                Text('공유·인쇄'),
                SizedBox(width: 4),
                Icon(Icons.print_outlined, size: 16),
              ],
            ),
          ),
        ],
        child: _DocumentSavedBody(
          fileName: name,
          filePath: filePath,
          bullets: bullets,
          accentColor: accentColor,
        ),
      );
    },
  );

  if (showSnackBar && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('저장됨: $name'),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

class _DocumentSavedBody extends StatelessWidget {
  const _DocumentSavedBody({
    required this.fileName,
    required this.filePath,
    required this.bullets,
    required this.accentColor,
  });

  final String fileName;
  final String filePath;
  final List<String> bullets;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.check_circle_outline, color: accentColor, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '기기에 저장했습니다.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xCC12182C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.description_outlined, color: accentColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        filePath,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.58),
                          fontSize: 11.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (bullets.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final line in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 12,
                      color: accentColor.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 8),
        Text(
          '공유·인쇄를 누르면 다른 앱이나 프린터로 보낼 수 있어요.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.62),
            fontSize: 12.5,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
