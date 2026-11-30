/// 수학학습실 「중등 수학학습소」 입구.
///
/// 학년을 고르면 그 학년 개념학습 과정([ElemCourseScreen], 중1 = grade 7)으로 간다.
/// 초등과 같은 진행 저장소(`elem_course_v1`)를 쓰되 트리 ID가 `중1-…`이라 키가 겹치지 않는다.
/// 기존 중등 연산학습소(M-* 레벨, 학습 기록)는 건드리지 않고, 각 소단원의 「기존 레벨 풀기」로 이어진다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_template_preview_screen.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MidLabEntryScreen extends StatelessWidget {
  const MidLabEntryScreen({super.key, this.enableSound = true});

  final bool enableSound;

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: '중등 수학학습소',
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '학년을 고르면 원리부터 짚는 개념학습으로 가요. 풀이 연습은 기존 연산학습소 레벨로도 이어져요.',
              style: TextStyle(
                color: EyChrome.inkSoft,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                for (var g = 7; g <= 9; g++) ...[
                  if (g > 7) const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('mid-lab-grade-${g - 6}'),
                      style: elemFilled(),
                      onPressed: ElemCourses.forGrade(g) == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ElemCourseScreen(
                                    grade: g,
                                    enableSound: enableSound,
                                  ),
                                ),
                              );
                            },
                      child: Text(ElemCourses.forGrade(g) == null ? '중${g - 6} · 준비 중' : '중${g - 6}'),
                    ),
                  ),
                ],
              ],
            ),
            const Spacer(),
            FutureBuilder<bool>(
              future: SharedPreferences.getInstance().then(AdminConfig.isAdminFromPrefs),
              builder: (context, snap) {
                if (snap.data != true) return const SizedBox.shrink();
                return Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('mid-lab-template-preview-entry'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MidLabTemplatePreviewScreen(),
                        ),
                      );
                    },
                    child: const Text('문제 틀 미리보기'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}