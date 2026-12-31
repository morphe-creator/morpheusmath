/// 코스 맵 대단원 줄 오른쪽의 심화 노드들: `[응용 Lv 2] → [심화 Lv 3] → [최상위 Lv 4] → [대단원 평가]`.
///
/// - 레벨 노드를 누르면 [showElemAdvancedLevelSheet]에서 ① 개념정리(호롱이 풀이 요령) ② 문제풀이를 고른다.
/// - 대단원 평가 노드를 누르면 [showElemUnitExamPicker]에서 난이도 하 · 중 · 상을 고른다(20문제).
/// - 잠긴 노드도 누를 수 있다(시트가 이유를 안내하고 문제풀이는 막는다). 개발자 계정은 모두 열린다.
/// - 결과 화면 보상 배지([ElemCrystalRewardBadge])도 여기 둔다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 심화 노드 한 칸(Lv 2~4)에 보여 줄 값.
class ElemAdvancedRow {
  const ElemAdvancedRow({
    required this.level,
    required this.title,
    required this.passed,
    required this.locked,
    this.crystal = 0,
    this.claimed = false,
    this.rewardBlocked = false,
    this.grade = 5,
    this.bestGrade,
    this.displayDifficulty,
  });

  final ElemAdvancedLevel level;

  /// 이 레벨에서 받은 최고 등급 글자(S·A·B·C·D). 순서를 건너뛰어 풀었어도 남는다. 없으면 null.
  final String? bestGrade;
  final int grade;
  final String title;
  final String? displayDifficulty;
  final bool passed;
  final bool locked;

  /// 처음 통과하면 받는 별빛 결정.
  final int crystal;

  /// 별빛 결정을 이미 받았는지.
  final bool claimed;

  /// 내 학년보다 아래 학년 콘텐츠라 보상이 없는지(복습 전용).
  final bool rewardBlocked;

  /// 노드 아래 한 줄 안내.
  String get rewardLine {
    if (rewardBlocked) return '복습 전용';
    if (crystal <= 0) return displayDifficulty == null ? '개념 · 문제' : '유형 · 문제';
    return claimed ? '별빛 결정 받음' : '별빛 결정 +$crystal';
  }
}

/// 사다리 → 심화 노드(Lv 2~4) 목록.
List<ElemAdvancedRow> elemAdvancedRows({
  required ElemUnit unit,
  required ElemAdvancedLadder ladder,
  required bool Function(String stageId) passed,
  required bool admin,
  bool allowDirectEntry = false,
  bool Function(int level)? claimed,
  bool rewardEligible = true,
  int grade = 5,
  String? Function(int level)? bestGrade,
}) {
  return [
    for (final s in ladder.steps)
      ElemAdvancedRow(
        grade: grade,
        level: s.level,
        title: s.title,
        displayDifficulty: s.displayDifficulty,
        passed: ElemAdvanced.levelPassed(unit, ladder, s.level.number, passed),
        locked: !allowDirectEntry && !ElemAdvanced.unlocked(unit, ladder, s.level.number, passed, admin: admin),
        crystal: s.level.crystalReward,
        claimed: claimed?.call(s.level.number) ?? false,
        rewardBlocked: !rewardEligible,
        bestGrade: bestGrade?.call(s.level.number),
      ),
  ];
}

const Color _crystalInk = Color(0xFF5B4BC4);
const Color _crystalFill = Color(0xFFEDE9FF);

Color elemAdvancedLevelColor(ElemAdvancedLevel l) => switch (l) {
      ElemAdvancedLevel.applied => const Color(0xFF2E8B7A),
      ElemAdvancedLevel.deep => const Color(0xFFD9731A),
      ElemAdvancedLevel.top => const Color(0xFF6A4BC4),
      _ => EyChrome.seal,
    };

/// 맵의 심화 레벨 노드.
class ElemAdvancedMapNode extends StatelessWidget {
  const ElemAdvancedMapNode({
    super.key,
    required this.unitId,
    required this.row,
    required this.onTap,
  });

  final String unitId;
  final ElemAdvancedRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = elemAdvancedLevelColor(row.level);
    final lv = row.level.number;
    return SizedBox(
      width: ElemSubunitNode.width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('elem-adv-node-$unitId-$lv'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            children: [
              SizedBox(
                height: ElemSubunitNode.stackH,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: ElemSubunitNode.circle,
                      height: ElemSubunitNode.circle,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: row.locked ? EyChrome.paperCard : color.withValues(alpha: row.passed ? 1 : 0.14),
                        border: Border.all(color: row.locked ? EyChrome.line : color, width: row.passed ? 2.5 : 2),
                      ),
                      child: row.passed
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 26)
                          : Text(
                              'Lv$lv',
                              style: TextStyle(
                                color: row.locked ? EyChrome.inkSoft : color,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                    ),
                    if (row.locked)
                      const Positioned(
                        right: 22,
                        bottom: 12,
                        child: Icon(Icons.lock_rounded, size: 18, color: EyChrome.inkSoft),
                      ),
                    if (row.bestGrade != null)
                      Positioned(
                        left: 16,
                        top: 6,
                        child: Container(
                          key: ValueKey('elem-adv-node-grade-$unitId-$lv'),
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: EyChrome.paperCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: color, width: 1.5),
                          ),
                          child: Text(
                            row.bestGrade!,
                            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    if (row.crystal > 0 && !row.rewardBlocked)
                      Positioned(
                        right: 18,
                        top: 8,
                        child: Icon(
                          Icons.diamond_rounded,
                          key: ValueKey('elem-adv-node-crystal-$unitId-$lv'),
                          size: 18,
                          color: row.claimed ? EyChrome.line : _crystalInk,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                row.displayDifficulty ?? row.level.labelForGrade(row.grade),
                maxLines: 1,
                style: TextStyle(color: row.locked ? EyChrome.inkSoft : EyChrome.ink, fontSize: 13, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                row.rewardLine,
                key: ValueKey('elem-adv-node-line-$unitId-$lv'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: row.crystal > 0 && !row.rewardBlocked && !row.claimed ? _crystalInk : EyChrome.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 대단원 평가 노드(난이도별 통과 표시).
class ElemUnitExamMapNode extends StatelessWidget {
  const ElemUnitExamMapNode({
    super.key,
    required this.unitId,
    required this.locked,
    required this.passed,
    required this.onTap,
    this.splitAiCore = false,
  });

  final String unitId;
  final bool locked;
  final bool splitAiCore;

  /// 통과한 난이도.
  final Set<ElemExamDifficulty> passed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFB8860B);
    final line = passed.isEmpty
        ? (splitAiCore ? '내신 필수 · 선택 심화' : '하 · 중 · 상 20문제')
        : '통과 ${[for (final d in ElemExamDifficulty.values) if (passed.contains(d)) d.labelKo].join(' · ')}';
    return SizedBox(
      width: ElemSubunitNode.width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('elem-unit-exam-node-$unitId'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            children: [
              SizedBox(
                height: ElemSubunitNode.stackH,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: ElemSubunitNode.circle + 4,
                      height: ElemSubunitNode.circle + 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: locked ? EyChrome.paperCard : const Color(0xFFFFF4D6),
                        border: Border.all(color: locked ? EyChrome.line : color, width: 2.2),
                      ),
                      child: Icon(
                        passed.contains(ElemExamDifficulty.high) ? Icons.emoji_events_rounded : Icons.assignment_rounded,
                        color: locked ? EyChrome.inkSoft : color,
                        size: 28,
                      ),
                    ),
                    if (locked)
                      const Positioned(
                        right: 20,
                        bottom: 10,
                        child: Icon(Icons.lock_rounded, size: 18, color: EyChrome.inkSoft),
                      ),
                  ],
                ),
              ),
              Text(
                ElemUnitExam.title,
                maxLines: 1,
                style: TextStyle(color: locked ? EyChrome.inkSoft : EyChrome.ink, fontSize: 13, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                line,
                key: ValueKey('elem-unit-exam-line-$unitId'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: EyChrome.inkSoft, fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 레벨 노드 시트에서 고른 것.
enum ElemAdvancedEntry { concept, practice, types }

/// 레벨 노드를 눌렀을 때: ① 개념정리(호롱이 풀이 요령) ② 문제풀이.
/// 잠겨 있으면([ElemAdvancedRow.locked]) 이유를 보여 주고 문제풀이는 막는다(개념정리는 미리 볼 수 있다).
Future<ElemAdvancedEntry?> showElemAdvancedLevelSheet({
  required BuildContext context,
  required String unitTitle,
  required ElemAdvancedRow row,
  required ElemAdvancedStep step,
  String? lockedWhy,
  bool hasGuide = true,
  bool hasTypeStudy = false,
  bool directTypeReview = false,
}) {
  final lv = row.level.number;
  final color = elemAdvancedLevelColor(row.level);
  return showDialog<ElemAdvancedEntry>(
    context: context,
    builder: (ctx) => Theme(
      data: EyChrome.theme(Theme.of(ctx)),
      child: Dialog(
        key: ValueKey('elem-adv-level-sheet-$lv'),
        backgroundColor: EyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: color, width: 1.6),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                      child: Text(row.displayDifficulty ?? row.level.badgeForGrade(row.grade), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        unitTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('elem-adv-sheet-close'),
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, color: EyChrome.inkSoft),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                elemMathText(step.title, style: const TextStyle(color: EyChrome.ink, fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                elemMathText(step.summary, style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, height: 1.35, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in step.typeTitles)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: color.withValues(alpha: 0.5)),
                        ),
                        child: elemMathText(t, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w800)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  row.rewardBlocked
                      ? GradeRewardPolicy.reviewOnlyNote
                      : row.crystal > 0
                          ? (row.claimed ? '별빛 결정 +${row.crystal} · 이미 받았어요' : '처음 통과하면 별빛 결정 +${row.crystal}')
                          : '하늘 별 없이 도전해요',
                  key: ValueKey('elem-adv-sheet-reward-$lv'),
                  style: TextStyle(
                    color: row.rewardBlocked ? EyChrome.inkSoft : _crystalInk,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (row.locked && lockedWhy != null) ...[
                  const SizedBox(height: 8),
                  ElemHollongHint(key: ValueKey('elem-adv-sheet-locked-$lv'), text: lockedWhy),
                ],
                const SizedBox(height: 12),
                if (hasTypeStudy && !directTypeReview && !row.locked) ...[
                  FilledButton.icon(
                    key: ValueKey('elem-adv-type-study-$lv'),
                    onPressed: () => Navigator.of(ctx).pop(ElemAdvancedEntry.types),
                    icon: const Icon(Icons.route_outlined),
                    label: const Text('유형별 학습 · 소단원 평가'),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: ValueKey('elem-adv-concept-$lv'),
                        style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(0, 54))),
                        onPressed: hasGuide ? () => Navigator.of(ctx).pop(ElemAdvancedEntry.concept) : null,
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text(directTypeReview ? '① 유형정리' : '① 개념정리'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        key: ValueKey('elem-adv-practice-$lv'),
                        style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(0, 54))),
                        onPressed: row.locked ? null : () => Navigator.of(ctx).pop(ElemAdvancedEntry.practice),
                        icon: Icon(row.locked ? Icons.lock_rounded : Icons.edit_rounded),
                        label: const Text('② 문제풀이'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// 대단원 평가 난이도 한 줄 정보.
class ElemExamOption {
  const ElemExamOption({required this.difficulty, required this.passed, required this.claimed});

  final ElemExamDifficulty difficulty;
  final bool passed;
  final bool claimed;
}

/// 대단원 평가 노드를 눌렀을 때: 난이도 하 · 중 · 상 고르기. 잠겨 있으면 안내만 하고 고를 수 없다.
Future<ElemExamDifficulty?> showElemUnitExamPicker({
  required BuildContext context,
  required String unitTitle,
  required List<ElemExamOption> options,
  required bool locked,
  required bool rewardBlocked,
}) {
  return showDialog<ElemExamDifficulty>(
    context: context,
    builder: (ctx) => Theme(
      data: EyChrome.theme(Theme.of(ctx)),
      child: Dialog(
        key: const ValueKey('elem-unit-exam-picker'),
        backgroundColor: EyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFB8860B), width: 1.6),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$unitTitle · ${ElemUnitExam.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('elem-exam-picker-close'),
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, color: EyChrome.inkSoft),
                    ),
                  ],
                ),
                Text(
                  '난이도를 고르면 ${ElemUnitExam.questionCount}문제가 나와요. 하늘 별은 쓰지 않아요.',
                  style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, fontWeight: FontWeight.w700),
                ),
                if (rewardBlocked) ...[
                  const SizedBox(height: 4),
                  const Text(
                    GradeRewardPolicy.reviewOnlyNote,
                    key: ValueKey('elem-exam-review-only'),
                    style: TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                ],
                if (locked) ...[
                  const SizedBox(height: 8),
                  const ElemHollongHint(
                    key: ValueKey('elem-exam-locked'),
                    text: '기본 소단원을 모두 통과하면 대단원 평가가 열려요.',
                  ),
                ],
                const SizedBox(height: 10),
                for (final o in options) ...[
                  OutlinedButton(
                    key: ValueKey('elem-exam-pick-${o.difficulty.id}'),
                    style: elemOutlined().copyWith(
                      alignment: Alignment.centerLeft,
                      padding: const WidgetStatePropertyAll(EdgeInsets.fromLTRB(12, 10, 12, 10)),
                    ),
                    onPressed: locked ? null : () => Navigator.of(ctx).pop(o.difficulty),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: o.passed ? EyChrome.seal : const Color(0xFFFFF4D6),
                            border: Border.all(color: const Color(0xFFB8860B)),
                          ),
                          child: Text(
                            o.difficulty.labelKo,
                            style: TextStyle(color: o.passed ? Colors.white : const Color(0xFF8A6408), fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${o.difficulty.descKo} · ${o.difficulty.mixKo}',
                                style: const TextStyle(color: EyChrome.ink, fontSize: 14.5, fontWeight: FontWeight.w900),
                              ),
                              Text(
                                o.difficulty.crystalReward <= 0
                                    ? (o.passed ? '통과했어요' : '연습용 · 별빛 결정 없음')
                                    : rewardBlocked
                                        ? '복습 전용'
                                        : o.claimed
                                            ? '별빛 결정 +${o.difficulty.crystalReward} · 받았어요'
                                            : '처음 통과하면 별빛 결정 +${o.difficulty.crystalReward}',
                                key: ValueKey('elem-exam-reward-${o.difficulty.id}'),
                                style: const TextStyle(color: _crystalInk, fontSize: 12.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// 결과 화면 보상 배지: 별빛 결정 획득 · 대단원 평가 결과 · 복습 전용 안내.
class ElemCrystalRewardBadge extends StatelessWidget {
  const ElemCrystalRewardBadge({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text == GradeRewardPolicy.reviewOnlyNote) {
      return Container(
        key: const ValueKey('elem-reward-review-only'),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: EyChrome.paperCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: EyChrome.line, width: 1.4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.replay_rounded, color: EyChrome.inkSoft, size: 18),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, fontWeight: FontWeight.w900)),
          ],
        ),
      );
    }
    return Container(
      key: const ValueKey('elem-adv-crystal-reward'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_crystalFill, Color(0xFFDDF4FF)]),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _crystalInk, width: 1.4),
        boxShadow: const [BoxShadow(color: Color(0x335B4BC4), blurRadius: 10)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.diamond_rounded, color: _crystalInk, size: 20),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(color: _crystalInk, fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
