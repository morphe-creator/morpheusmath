/// 수학학습실 「초등 학습소」 입구.
///
/// 학년을 고르면 기존 「초N 개념정리·연산」([ElemCourseScreen])으로 바로 간다.
/// 진행 기록 키는 [ElemProgressStore]의 `elem_course_v1` 을 그대로 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemLabEntryScreen extends StatelessWidget {
  const ElemLabEntryScreen({super.key, this.enableSound = true});

  final bool enableSound;

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: '초등 학습소',
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '학년을 고르면 그 학년 개념정리·연산으로 바로 가요.',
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
                for (var g = 1; g <= 6; g++) ...[
                  if (g > 1) const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('elem-lab-grade-$g'),
                      style: elemFilled(),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ElemCourseScreen(
                              grade: g,
                              enableSound: enableSound,
                            ),
                          ),
                        );
                      },
                      child: Text('초$g'),
                    ),
                  ),
                ],
              ],
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
