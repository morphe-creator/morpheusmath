import 'package:flutter/material.dart';

/// 칠판 본문 래퍼
class QuizChalkboardShell extends StatelessWidget {
  const QuizChalkboardShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// 연습장·필기 영역 래퍼 (정답확인은 [QuizLeftPane] 문제 영역에 배치)
class PracticeAreaShell extends StatelessWidget {
  const PracticeAreaShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
