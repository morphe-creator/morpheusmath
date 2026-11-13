import 'package:flutter/material.dart';
import 'package:morpheusmath/features/exam/curriculum_exam_setup_screen.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';

/// 한국사 모의시험 범위 선택. 공용 모의시험 화면을 쓴다.
class HistoryExamSetupScreen extends StatelessWidget {
  const HistoryExamSetupScreen({super.key, required this.tree});

  final HistoryTree tree;

  @override
  Widget build(BuildContext context) {
    return CurriculumExamSetupScreen(args: HistoryExam.setupArgs(tree));
  }
}
