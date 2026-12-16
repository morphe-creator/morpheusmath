/// 수학학습실 「초등 학습소」 입구.
///
/// 학년을 고르면 기존 「초N 개념정리·연산」([ElemCourseScreen])으로 바로 간다.
/// 진행 기록 키는 [ElemProgressStore]의 `elem_course_v1` 을 그대로 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';

class ElemLabEntryScreen extends StatelessWidget {
  const ElemLabEntryScreen({super.key, this.enableSound = true, this.store});

  final bool enableSound;
  final ElemProgressStore? store;

  @override
  Widget build(BuildContext context) {
    return ElemLabGradePicker(middle: false, enableSound: enableSound, store: store);
  }
}
