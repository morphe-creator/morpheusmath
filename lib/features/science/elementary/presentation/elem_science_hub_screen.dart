/// 초등 과학학습소 진입 별칭.
///
/// 실제 화면은 수학과 같은 학년 선택([ElemScienceLabEntryScreen])과
/// 단원 트리([ElemScienceCourseScreen])이다. 예전 호출부는 이 파일을 통해
/// 입구 화면으로 이어진다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_lab_entry_screen.dart';

export 'package:morpheusmath/features/science/elementary/presentation/elem_science_lab_entry_screen.dart'
    show openElemScienceHub, ElemScienceLabEntryScreen;

/// 예전 허브 화면 이름. 학년 선택 입구로 바로 연다.
class ElemScienceHubScreen extends StatelessWidget {
  const ElemScienceHubScreen({super.key, this.initialGrade = 1});

  final int initialGrade;

  @override
  Widget build(BuildContext context) => const ElemScienceLabEntryScreen();
}
