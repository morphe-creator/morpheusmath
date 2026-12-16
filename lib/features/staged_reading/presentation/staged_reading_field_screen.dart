import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 독해 훈련소 분야 선택.
class StagedReadingFieldScreen extends StatelessWidget {
  const StagedReadingFieldScreen({super.key, this.track});

  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context) {
    final fields = StagedReadingCatalog.fields.where(
      (field) =>
          track == null ||
          StagedReadingCatalog.stagesFor(field.id).any(track!.containsStage),
    );
    final title = track?.labelKo ?? '독해 훈련소';
    return StagedReadingScaffold(
      title: title,
      body: ListView(
        key: ValueKey('staged-reading-field-${track?.id ?? 'all'}'),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text(
            '읽고 싶은 분야를 고르세요.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          for (final field in fields) ...[
            StagedReadingCard(
              key: ValueKey('staged-reading-field-${field.id}'),
              onTap: () => context.push(
                track == null
                    ? StagedReadingRoutes.fieldOf(
                        field.id,
                        track: field == StagedReadingField.philosophy
                            ? null
                            : StagedReadingTrack.elementary,
                      )
                    : StagedReadingRoutes.trainingOf(
                        field: field.id,
                        track: track!,
                      ),
              ),
              child: _FieldTile(field: field, track: track),
            ),
            const SizedBox(height: 12),
          ],
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              '다른 분야는 곧 열려요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({required this.field, required this.track});

  final StagedReadingField field;
  final StagedReadingTrack? track;

  @override
  Widget build(BuildContext context) {
    final stages = StagedReadingCatalog.stagesFor(field.id);
    final subtitle = field == StagedReadingField.philosophy
        ? track?.fieldSubtitle ?? '계단을 따라 차례로 읽어요.'
        : stages.length == 1
        ? '${stages.first}단계 · 첫 번째 이야기'
        : '${stages.first}~${stages.last}단계 · 계단을 따라 읽어요.';
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: SocialStudyChrome.paperDeep,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.menu_book_outlined,
            color: SocialStudyChrome.seal,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                field.labelKo,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: SocialStudyChrome.inkSoft),
      ],
    );
  }
}
