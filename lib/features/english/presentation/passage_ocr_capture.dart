import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/services/passage_ocr_service.dart';

/// OCR 진행 팝업 + 인식 결과. 호출 화면이 텍스트를 덮어쓸지 이어붙일지 결정한다.
class PassageOcrCapture {
  PassageOcrCapture._();

  static Future<String?> recognize(
    BuildContext context, {
    required ImageSource source,
  }) async {
    if (!PassageOcrService.instance.isSupported) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OCR은 Android/iOS 기기에서만 지원됩니다.')),
        );
      }
      return null;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('OCR 인식 중...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      final service = PassageOcrService.instance;
      final text = source == ImageSource.camera
          ? await service.recognizeFromCamera()
          : await service.recognizeFromGallery();

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      return text;
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OCR 실패: $e')),
        );
      }
      return null;
    }
  }
}
