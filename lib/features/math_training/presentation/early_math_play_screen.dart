import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_training/data/early_math_curriculum.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_number_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_counting_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_compare_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_shape_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_skip_count_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_clock_screen.dart';

/// 유치원~초등 저학년용 수학 놀이의 학습 트리.
/// 기존 연산학습소의 중·고등 중심 트리와 분리해 어린 학습자가
/// 단원 제목과 놀이 순서를 먼저 이해할 수 있도록 한다.
class EarlyMathPlayScreen extends StatelessWidget {
  const EarlyMathPlayScreen({super.key, this.backRoute});

  final String? backRoute;

  @override
  Widget build(BuildContext context) {
    final units = EarlyMathCurriculum.unitsFor(EarlyMathStage.preschool);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(backRoute ?? AppRoutes.classroomMath);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFD166),
          foregroundColor: const Color(0xFF4A3212),
          title: const Text(
            '수학 놀이',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          leading: IconButton(
            tooltip: backRoute == AppRoutes.childrenLearning
                ? '별관 학습소로 돌아가기'
                : '수학 교실로 돌아가기',
            onPressed: () => context.go(backRoute ?? AppRoutes.classroomMath),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: const [AnnexChoiceFontControls()],
        ),
        body: AnnexChoiceFontScope(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth >= 720 ? 40.0 : 18.0;
                final wide = constraints.maxWidth >= 720;
                final contentWidth = (constraints.maxWidth - horizontal * 2)
                    .clamp(0.0, 980.0)
                    .toDouble();
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide) ...[
                          const _WelcomeCard(),
                          const SizedBox(height: 18),
                        ],
                        const Text(
                          '오늘은 어떤 놀이를 해 볼까?',
                          style: TextStyle(
                            color: Color(0xFF4A3212),
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (var index = 0; index < units.length; index++)
                              SizedBox(
                                width: wide
                                    ? (contentWidth - 12) / 2
                                    : contentWidth,
                                child: _EarlyMathUnitCard(
                                  unit: units[index],
                                  number: index + 1,
                                  onTap: () {
                                    if (units[index].id == 'early-number-01') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const EarlyMathNumberPlayScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    if (units[index].id == 'early-number-02') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const EarlyMathCountingScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    if (units[index].id == 'early-number-12') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const EarlyMathSkipCountScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    if (units[index].id == 'early-number-03') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const EarlyMathCompareScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    if (units[index].id == 'early-number-04') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const EarlyMathShapePlayScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    if (units[index].id == 'early-number-13') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const EarlyMathClockScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    _showUnitPreview(context, units[index]);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showUnitPreview(
    BuildContext context,
    EarlyMathUnit unit,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFFCF4),
        title: Text(
          unit.title,
          style: const TextStyle(
            color: Color(0xFF4A3212),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              unit.shortDescription,
              style: const TextStyle(color: Color(0xFF6B4A20), height: 1.45),
            ),
            const SizedBox(height: 12),
            for (final activity in unit.activities)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: Color(0xFF25745B),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        activity,
                        style: const TextStyle(color: Color(0xFF4A3212)),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF25745B),
              foregroundColor: Colors.white,
            ),
            child: const Text('알겠어요'),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD166), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A9C741D),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        children: [
          Text('🔢', style: TextStyle(fontSize: 42)),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              '숫자랑 인사해 볼까?\n누르고, 세고, 같이 찾아보자!',
              style: TextStyle(
                color: Color(0xFF4A3212),
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EarlyMathUnitCard extends StatelessWidget {
  const _EarlyMathUnitCard({
    required this.unit,
    required this.number,
    required this.onTap,
  });

  final EarlyMathUnit unit;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.93),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE39A),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Color(0xFF6B4A20),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit.title,
                      style: const TextStyle(
                        color: Color(0xFF4A3212),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      unit.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF80633C),
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.play_circle_fill_rounded,
                color: Color(0xFF25745B),
                size: 32,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
