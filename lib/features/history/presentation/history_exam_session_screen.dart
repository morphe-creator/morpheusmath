import 'package:flutter/material.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/exam/curriculum_exam_session_screen.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';

/// 한국사 모의시험 본편. 공용 세션 화면으로 연결한다.
class HistoryExamSessionScreen extends StatelessWidget {
  const HistoryExamSessionScreen({super.key, required this.args});

  final HistoryExamSessionArgs args;

  @override
  Widget build(BuildContext context) {
    return CurriculumExamSessionScreen(
      args: CurriculumExamSessionArgs(
        titleKo: '${args.tree.titleKo} 모의시험',
        theme: CurriculumExamTheme.ink,
        accent: const Color(0xFFFFD54F),
        items: args.items,
        mapRoute: AppRoutes.historyTraining,
      ),
    );
  }
}
