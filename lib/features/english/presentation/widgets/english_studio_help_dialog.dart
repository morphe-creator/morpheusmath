import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_texts.dart';
import 'package:morpheusmath/features/english/presentation/widgets/studio_help_models.dart';

export 'package:morpheusmath/features/english/presentation/widgets/studio_help_models.dart';

/// 영어 지문·문제 생산소 초보자용 도움말 종류.
enum EnglishStudioHelpKind {
  /// 문제데이터 생산소 — 지문 입력·AI 지문 추출·저장
  dataStudio,

  /// 문제 생산소 — 저장된 지문 목록·시험·Word
  problemStudio,

  /// 지문생산 화면 — 분석·AI 문제 생성·종합 유형
  passageProduction,

  /// 지문 분석 (AI) 화면 — 탭 보는 법·분석 중 주의
  passageAnalysis,
}

extension EnglishStudioHelpKindContent on EnglishStudioHelpKind {
  /// 문자열은 [EnglishStudioHelpTexts]에 모여 있다.
  StudioHelpContent get content => switch (this) {
    EnglishStudioHelpKind.dataStudio => EnglishStudioHelpTexts.dataStudio,
    EnglishStudioHelpKind.problemStudio => EnglishStudioHelpTexts.problemStudio,
    EnglishStudioHelpKind.passageProduction =>
      EnglishStudioHelpTexts.passageProduction,
    EnglishStudioHelpKind.passageAnalysis =>
      EnglishStudioHelpTexts.passageAnalysis,
  };
}

/// AppBar용 노란색 도움말 버튼 (영어 학습실).
///
/// 누르면 [EnglishStudioHelpDialog] 팝업을 띄웁니다.
class EnglishStudioHelpButton extends StatelessWidget {
  const EnglishStudioHelpButton({super.key, required this.kind});

  final EnglishStudioHelpKind kind;

  static const Color yellow = StudioHelpButton.yellow;

  @override
  Widget build(BuildContext context) {
    return StudioHelpButton(content: kind.content);
  }
}

/// 영어 학습실 사용법 팝업.
class EnglishStudioHelpDialog extends StatelessWidget {
  const EnglishStudioHelpDialog({super.key, required this.kind});

  final EnglishStudioHelpKind kind;

  static Future<void> show(BuildContext context, EnglishStudioHelpKind kind) =>
      StudioHelpDialog.show(context, kind.content);

  @override
  Widget build(BuildContext context) => StudioHelpDialog(content: kind.content);
}

/// AppBar용 노란색 「사용법」 버튼 (영어·국어 학습실 공용).
class StudioHelpButton extends StatelessWidget {
  const StudioHelpButton({super.key, required this.content});

  final StudioHelpContent content;

  static const Color yellow = Color(0xFFFFD54F);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '사용법',
      onPressed: () => StudioHelpDialog.show(context, content),
      icon: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: yellow.withValues(alpha: 0.18),
          shape: BoxShape.circle,
          border: Border.all(color: yellow.withValues(alpha: 0.85), width: 1.4),
        ),
        child: const Icon(Icons.help_outline_rounded, color: yellow, size: 22),
      ),
    );
  }
}

/// 사용법 팝업 (우주 테마). 맨 위 학습 순서 카드 + 안내 카드들.
class StudioHelpDialog extends StatelessWidget {
  const StudioHelpDialog({super.key, required this.content});

  final StudioHelpContent content;

  static const Color _accent = StudioHelpButton.yellow;

  static Future<void> show(BuildContext context, StudioHelpContent content) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => StudioHelpDialog(content: content),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heading = content.stepsHeading;
    return CosmicDialogShell(
      title: content.title,
      accentColor: _accent,
      maxWidth: 460,
      showCloseButton: true,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: CosmicDialogShell.primaryButtonStyle(_accent),
          child: const Text('확인'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (heading != null && content.steps.isNotEmpty) ...[
            _StepFlowCard(
              heading: heading,
              steps: content.steps,
              currentSteps: content.currentSteps,
            ),
            const SizedBox(height: 14),
          ],
          for (var i = 0; i < content.sections.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _HelpSectionCard(section: content.sections[i]),
          ],
        ],
      ),
    );
  }
}

/// 학습 순서 카드: 번호 원 + 단계 이름 + 실제 버튼 위치. 현재 화면 단계는 강조.
class _StepFlowCard extends StatelessWidget {
  const _StepFlowCard({
    required this.heading,
    required this.steps,
    required this.currentSteps,
  });

  final String heading;
  final List<StudioHelpStep> steps;
  final Set<int> currentSteps;

  static const Color _yellow = StudioHelpButton.yellow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: _yellow.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _yellow.withValues(alpha: 0.7), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.route_outlined, size: 18, color: _yellow),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  heading,
                  style: const TextStyle(
                    color: _yellow,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < steps.length; i++)
            _StepRow(
              number: i + 1,
              step: steps[i],
              highlighted: currentSteps.contains(i + 1),
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.highlighted,
    required this.isLast,
  });

  final int number;
  final StudioHelpStep step;
  final bool highlighted;
  final bool isLast;

  static const Color _yellow = StudioHelpButton.yellow;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 6),
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
      decoration: BoxDecoration(
        color: highlighted
            ? _yellow.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlighted
              ? _yellow.withValues(alpha: 0.9)
              : Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: highlighted ? _yellow : _yellow.withValues(alpha: 0.22),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$number',
                style: TextStyle(
                  color: highlighted ? Colors.black : _yellow,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlighted ? '${step.title}  · 지금 화면' : step.title,
                  style: TextStyle(
                    color: highlighted ? _yellow : Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  step.where,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.3,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpSectionCard extends StatelessWidget {
  const _HelpSectionCard({required this.section});

  final StudioHelpSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: StudioHelpButton.yellow.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                size: 18,
                color: StudioHelpButton.yellow.withValues(alpha: 0.95),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  section.heading,
                  style: const TextStyle(
                    color: StudioHelpButton.yellow,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            section.body,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
