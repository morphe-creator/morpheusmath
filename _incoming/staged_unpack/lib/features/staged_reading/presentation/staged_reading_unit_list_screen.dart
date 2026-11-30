import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 한 단계의 단원과 통합 평가 목록.
class StagedReadingUnitListScreen extends StatelessWidget {
  const StagedReadingUnitListScreen({
    super.key,
    required this.fieldId,
    required this.stage,
  });

  final String fieldId;
  final int stage;

  @override
  Widget build(BuildContext context) {
    final units = StagedReadingCatalog.regularUnits(fieldId, stage);
    final exams = StagedReadingCatalog.exams(fieldId, stage);
    final field = StagedReadingField.byId(fieldId);
    final fieldLabel = field?.labelKo ?? '단계별 훈련';

    return StagedReadingScaffold(
      title: '$fieldLabel $stage단계',
      body: ListView(
        key: ValueKey('staged-reading-unit-list-$fieldId-$stage'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (units.isEmpty && exams.isEmpty)
            const Text(
              '아직 열린 단원이 없어요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          for (final unit in units) ...[
            StagedReadingCard(
              key: ValueKey('staged-reading-unit-${unit.id}'),
              onTap: () => context.push(
                StagedReadingRoutes.unitOf(fieldId, unit.id),
              ),
              child: _UnitRow(
                badge: unit.number.toString().padLeft(2, '0'),
                title: unit.displayTitle,
                subtitle: '문제 ${unit.questions.length}'
                    '${unit.writings.isEmpty ? '' : ' · 생각 쓰기 ${unit.writings.length}'}',
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (exams.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Text(
                '통합 평가',
                style: TextStyle(
                  color: SocialStudyChrome.seal,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            for (final exam in exams) ...[
              StagedReadingCard(
                key: ValueKey('staged-reading-unit-${exam.id}'),
                onTap: () => context.push(
                  StagedReadingRoutes.unitOf(fieldId, exam.id),
                ),
                child: _UnitRow(
                  badge: exam.number == 101 ? 'A' : 'B',
                  title: exam.displayTitle,
                  subtitle: '문제 ${exam.questions.length}',
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _UnitRow extends StatelessWidget {
  const _UnitRow({
    required this.badge,
    required this.title,
    required this.subtitle,
  });

  final String badge;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: SocialStudyChrome.paperDeep,
          foregroundColor: SocialStudyChrome.ink,
          child: Text(
            badge,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: SocialStudyChrome.inkSoft),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: SocialStudyChrome.inkSoft),
      ],
    );
  }
}
