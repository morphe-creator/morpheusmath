import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/services/passage_text_normalize.dart';
import 'package:permission_handler/permission_handler.dart';

/// Camera/gallery image → English passage text via ML Kit Latin OCR.
///
/// 갤러리 선택: Android Photo Picker / iOS PHPicker — 사용자가 고른 URI만 접근.
/// 전체 미디어 라이브러리 권한(READ_MEDIA_IMAGES 등)을 요청하지 않음.
class PassageOcrService {
  PassageOcrService._();
  static final PassageOcrService instance = PassageOcrService._();

  final ImagePicker _picker = ImagePicker();

  bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// 카메라/갤러리 이미지 선택 (OCR·AI 지문축출 공통).
  bool get isImagePickSupported =>
      !kIsWeb &&
      (Platform.isAndroid ||
          Platform.isIOS ||
          Platform.isWindows ||
          Platform.isMacOS ||
          Platform.isLinux);

  Future<String?> recognizeFromCamera() => _recognize(ImageSource.camera);

  Future<String?> recognizeFromGallery() => _recognize(ImageSource.gallery);

  /// [maxWidth]·[maxHeight]·[imageQuality]를 주면 고르는 단계에서 사진을 줄인다(없으면 90 품질 원본 크기).
  Future<XFile?> pickImage(
    ImageSource source, {
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    if (!isImagePickSupported) {
      throw UnsupportedError('이미지 선택은 웹을 제외한 앱에서 지원됩니다.');
    }

    // 카메라만 런타임 권한 필요. 갤러리는 시스템 Photo Picker/PHPicker로 권한 불필요.
    if (source == ImageSource.camera) {
      final granted = await _ensureCameraPermission();
      if (!granted) {
        throw StateError('카메라 권한이 필요합니다. 설정에서 허용해 주세요.');
      }
    }

    return _picker.pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.rear,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality ?? 90,
    );
  }

  /// 갤러리에서 여러 장 선택 (긴 지문·분석 자료용) — Photo Picker 다중 선택.
  Future<List<XFile>> pickMultipleImages({int limit = 10}) async {
    if (!isImagePickSupported) {
      throw UnsupportedError('이미지 선택은 웹을 제외한 앱에서 지원됩니다.');
    }

    // 갤러리: 광범위 저장소/READ_MEDIA 권한 요청 없음 (시스템 피커만 사용).
    final picked = await _picker.pickMultiImage(
      imageQuality: 90,
      limit: limit,
    );
    return picked;
  }

  Future<bool> _ensureCameraPermission() async {
    if (kIsWeb) return false;
    if (!(Platform.isAndroid || Platform.isIOS)) {
      // 데스크톱 등은 image_picker 구현에 위임
      return true;
    }
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<String?> _recognize(ImageSource source) async {
    if (!isSupported) {
      throw UnsupportedError('OCR은 Android/iOS 기기에서만 지원됩니다.');
    }

    final picked = await pickImage(source);
    if (picked == null) return null;

    final inputImage = InputImage.fromFilePath(picked.path);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(inputImage);
      final text = result.text.trim();
      if (text.isEmpty) {
        throw StateError('이미지에서 텍스트를 인식하지 못했습니다. 더 선명한 사진을 사용해 주세요.');
      }
      return PassageTextNormalize.normalize(text);
    } finally {
      await recognizer.close();
    }
  }
}
