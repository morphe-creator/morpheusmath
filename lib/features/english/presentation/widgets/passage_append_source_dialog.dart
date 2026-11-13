import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/passage_ai_extraction_service.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';

/// [ocr]은 하위 호환용으로 남겨 둠 (일반 OCR 선택지는 UI에서 제거됨).
enum PassageAppendCaptureKind { ocr, aiExtract }

class PassageAppendSourceChoice {
  const PassageAppendSourceChoice({required this.source, required this.kind});

  final ImageSource source;
  final PassageAppendCaptureKind kind;
}

/// 이어붙이기: 카메라/갤러리 사진을 AI 지문 추출로 읽어 뒤에 붙인다.
class PassageAppendSourceDialog {
  PassageAppendSourceDialog._();

  static Future<PassageAppendSourceChoice?> show(
    BuildContext context, {
    required int currentCount,
  }) {
    final remaining = PassageAppendUtils.remainingSlots(currentCount);
    final aiSupported = PassageAiExtractionService.instance.isSupported;

    return showDialog<PassageAppendSourceChoice>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '지문 이어붙이기',
        accentColor: Colors.orangeAccent,
        showCloseButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '현재 $currentCount/${PassageAppendUtils.maxSentences}문장 · '
              '남은 칸 $remaining문장\n'
              '교과서처럼 다음 페이지를 뒤에 붙입니다. '
              '추가 ${StarEconomy.passageAppendSentencesPerStar}문장당 노랑 별 1개가 사용됩니다.\n\n'
              '문제 생산의 문장 품질을 안정적으로 유지하려면 '
              '${PassageAppendUtils.recommendedSentences}문장을 넘기지 않기를 권장합니다. '
              '그보다 길면 문제는 앞 ${PassageAppendUtils.recommendedSentences}문장으로 만들고, '
              '지문 분석은 전체에 대해 할 수 있습니다.',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'AI 지문 추출 1회마다 노랑 별 ${StarEconomy.passageAiExtract}개가 '
              '추가로 사용돼요. (추출에 실패해도 환급되지 않아요)',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
            if (aiSupported) ...[
              StarBurstButton(
                scale: ButtonScale.small,
                onPressed: remaining <= 0
                    ? null
                    : () => Navigator.pop(
                        ctx,
                        const PassageAppendSourceChoice(
                          source: ImageSource.camera,
                          kind: PassageAppendCaptureKind.aiExtract,
                        ),
                      ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('카메라로 AI 추출'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: remaining <= 0
                    ? null
                    : () => Navigator.pop(
                        ctx,
                        const PassageAppendSourceChoice(
                          source: ImageSource.gallery,
                          kind: PassageAppendCaptureKind.aiExtract,
                        ),
                      ),
                icon: const Icon(Icons.photo_library_outlined),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('갤러리에서 AI 추출'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orangeAccent,
                  side: const BorderSide(color: Colors.orangeAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else
              const Text(
                'AI 지문 추출은 웹을 제외한 앱에서 지원돼요.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}
