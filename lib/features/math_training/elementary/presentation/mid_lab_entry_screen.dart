/// 수학학습실 「중고등 학습소」(중고등 수학학습소) 입구.
///
/// 학년 카드는 2행 × 3열이다. 위 줄 중1·중2·중3(grade 7~9)은 모두 열려 있고,
/// 아래 줄 고1·고2·고3(grade 10~12)은 고1만 모든 사용자가 열 수 있고 고2·고3은 「준비중」이다.
/// 클래스 이름 · 위젯 키(`mid-lab-grade-N`, `high-lab-grade-N`)는 예전 그대로라 기존 호출이 깨지지 않는다.
/// 초등과 같은 진행 저장소(`elem_course_v1`)를 쓰되 트리 ID가 `중1-…`·`고1-…`이라 키가 겹치지 않는다.
/// 기존 중등 연산학습소(M-* 레벨, 학습 기록)는 건드리지 않고, 각 소단원의 「기존 레벨 풀기」로 이어진다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_template_preview_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MidLabEntryScreen extends StatelessWidget {
  const MidLabEntryScreen({
    super.key,
    this.enableSound = true,
    this.store,
    this.showSubjectPickerOnEntry = false,
  });

  final bool enableSound;
  final ElemProgressStore? store;
  final bool showSubjectPickerOnEntry;

  @override
  Widget build(BuildContext context) {
    return ElemLabGradePicker(
      combined: true,
      showSubjectPickerOnEntry: showSubjectPickerOnEntry,
      enableSound: enableSound,
      store: store,
      corner: FutureBuilder<bool>(
        future: SharedPreferences.getInstance().then(AdminConfig.isAdminFromPrefs),
        builder: (context, snap) {
          if (snap.data != true) return const SizedBox.shrink();
          return TextButton(
            key: const ValueKey('mid-lab-template-preview-entry'),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MidLabTemplatePreviewScreen(),
                ),
              );
            },
            child: const Text('문제 틀 미리보기'),
          );
        },
      ),
    );
  }
}
