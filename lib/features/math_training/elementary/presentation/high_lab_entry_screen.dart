/// 수학학습실 「고등 수학학습소」 입구.
///
/// 학년을 고르면 그 학년 개념학습 과정([ElemCourseScreen], 고1 = grade 10)으로 간다.
/// 초등 · 중등과 같은 진행 저장소(`elem_course_v1`)를 쓰되 트리 ID가 `고1-…`이라 키가 겹치지 않는다.
/// 최근 위치는 `elem_ui_v1:last_lab_high`에 따로 저장한다.
/// 지금은 관리자 · 개발용 입구(교실 허브에서 관리자에게만 열림)다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';

class HighLabEntryScreen extends StatelessWidget {
  const HighLabEntryScreen({super.key, this.enableSound = true, this.store});

  final bool enableSound;
  final ElemProgressStore? store;

  @override
  Widget build(BuildContext context) {
    return ElemLabGradePicker(
      high: true,
      showSubjectPickerOnEntry: true,
      enableSound: enableSound,
      store: store,
    );
  }
}
