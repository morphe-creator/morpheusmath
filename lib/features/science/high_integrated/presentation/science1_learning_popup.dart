import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_learning_choice_dialog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'science_assessment_menu.dart';

enum Science1LearningChoice { concept, ox, practice1, practice2, summary }

const science1Choices = <(Science1LearningChoice, AssessmentMode, IconData)>[
  (Science1LearningChoice.ox, AssessmentMode.ox, Icons.fact_check_outlined),
  (
    Science1LearningChoice.practice1,
    AssessmentMode.practice1,
    Icons.analytics_outlined,
  ),
  (
    Science1LearningChoice.practice2,
    AssessmentMode.practice2,
    Icons.science_outlined,
  ),
];

Future<Science1LearningChoice?> showScience1LearningPopup({
  required BuildContext context,
  required String id,
  required String title,
  required ScienceUnitAssessment? assessment,
  required bool hasSummary,
}) => showDialog<Science1LearningChoice>(
  context: context,
  builder: (ctx) {
    void pick(Science1LearningChoice choice) => Navigator.of(ctx).pop(choice);
    return ElemLearningChoiceDialog(
      dialogKey: ValueKey('science1-learning-popup-$id'),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('science1-learning-close'),
                tooltip: '닫기',
                icon: const Icon(Icons.close, color: EyChrome.ink),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
          const Text(
            '개념을 익힌 뒤 OX와 실전문제로 확인해요.',
            style: TextStyle(
              color: EyChrome.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          EyPaperCard(
            child: Column(
              children: [
                ElemLearningChoiceRow(
                  buttonKey: const ValueKey('science1-learning-concept'),
                  icon: Icons.menu_book_outlined,
                  title: '개념 대화',
                  subtitle: '호롱이와 대화하며 시작해요.',
                  label: '시작',
                  current: true,
                  onPick: () => pick(Science1LearningChoice.concept),
                ),
                for (final (choice, mode, icon) in science1Choices) ...[
                  const Divider(height: 10, color: EyChrome.line),
                  ElemLearningChoiceRow(
                    buttonKey: ValueKey('science1-learning-${choice.name}'),
                    icon: icon,
                    title: mode.title,
                    subtitle: assessment?.ready(mode) == true
                        ? '${assessment!.sessionSize(mode)}문항 · ${mode.purpose}'
                        : '문항 준비 중',
                    label: '시작',
                    locked: assessment?.ready(mode) != true,
                    onPick: assessment?.ready(mode) == true
                        ? () => pick(choice)
                        : null,
                  ),
                ],
                const Divider(height: 10, color: EyChrome.line),
                ElemLearningChoiceRow(
                  buttonKey: const ValueKey('science1-learning-summary'),
                  icon: Icons.summarize_outlined,
                  title: '핵심정리',
                  subtitle: hasSummary ? '핵심 개념과 정리 그림을 다시 봐요.' : '정리 자료 준비 중',
                  label: '보기',
                  locked: !hasSummary,
                  onPick: hasSummary
                      ? () => pick(Science1LearningChoice.summary)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);
