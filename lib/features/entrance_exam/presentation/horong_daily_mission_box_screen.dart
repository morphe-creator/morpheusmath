import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/entrance_exam/data/horong_daily_mission_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_application_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_select_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_cloud_push.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_memory_orb_plate.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_owl_badge.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 로비 미션함·구슬 접시에서 오늘의 미션함을 연다.
Future<void> openHorongDailyMissionBox(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const HorongDailyMissionBoxScreen(),
    ),
  );
}

class HorongDailyMissionBoxScreen extends ConsumerStatefulWidget {
  const HorongDailyMissionBoxScreen({super.key});

  @override
  ConsumerState<HorongDailyMissionBoxScreen> createState() =>
      _HorongDailyMissionBoxScreenState();
}

class _HorongDailyMissionBoxScreenState
    extends ConsumerState<HorongDailyMissionBoxScreen> {
  var _ready = false;
  int _lastOrbCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final box = await ref
        .read(horongDailyMissionControllerProvider.notifier)
        .refreshToday();
    if (!mounted) return;
    if (_ready && box.orbCount > _lastOrbCount) {
      scheduleEntranceExamCloudPush(ref);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('기억의 구슬을 하나 달아 두었어.')),
      );
    }
    setState(() {
      _ready = true;
      _lastOrbCount = box.orbCount;
    });
  }

  Future<void> _openExam() async {
    final grade = ref.read(learnerGradeRepositoryProvider).load();
    if (!mounted) return;
    if (grade == null || grade == LearnerGradeChoice.none) {
      await Navigator.of(context).push(
        EntranceApplicationScreen.route(firstVisit: true),
      );
    } else {
      await Navigator.of(context).push(EntranceSubjectSelectScreen.route());
    }
    if (mounted) await _refresh();
  }

  Future<void> _openSlot(HorongDailyMissionSlot slot) async {
    if (slot.done) return;
    if (!slot.known || slot.levelId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이 단원은 아직 열 수 없어요.')),
      );
      return;
    }
    final opened = await openHorongMissionSlot(context, slot);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이 단원은 아직 열 수 없어요.')),
      );
      return;
    }
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final box = ref.watch(horongDailyMissionControllerProvider);
    final empty = box.needsEntranceExam;
    return MathDiagnosticPaperScaffold(
      title: '오늘의 미션함',
      bottom: Row(
        children: [
          if (true) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: _openExam,
                child: Text(empty ? '입학 진단 시작' : '진단 보러 가기'),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('닫기'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HorongOwlBadge(size: 64),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF6EA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: SocialStudyChrome.line),
                  ),
                  child: Text(
                    empty
                        ? '아직 입학 진단을 한 과목이 없어. 원서를 내고 한 과목만 먼저 진단해 볼래?'
                        : (box.allComplete
                            ? '오늘 편지를 다 열어 주었네. 기억의 구슬을 가지 끝에 달아 두었어.'
                            : '있잖아, 오늘 편지 왔어. 봉투를 하나씩 열어 볼래?'),
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      height: 1.45,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          HorongMemoryOrbPlate(box: box),
          const SizedBox(height: 14),
          if (empty)
            const Text(
              '진단을 끝낸 과목의 연산·어휘·비문학과, 통지표에서 약한 단원 추천이 미션함에 담긴다.',
              style: TextStyle(color: SocialStudyChrome.inkSoft, height: 1.45),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final slot in box.slots)
                  SizedBox(
                    width: 160,
                    child: _EnvelopeCard(
                      slot: slot,
                      onOpen: () => _openSlot(slot),
                      onDone: () async {
                        await ref
                            .read(horongDailyMissionControllerProvider.notifier)
                            .markSlotDone(slot.kind);
                        await _refresh();
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EnvelopeCard extends StatelessWidget {
  const _EnvelopeCard({
    required this.slot,
    required this.onOpen,
    required this.onDone,
  });

  final HorongDailyMissionSlot slot;
  final VoidCallback onOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final color = Color(horongMissionColorOf(slot.kind));
    return Material(
      color: color.withValues(alpha: slot.done ? 0.55 : 1),
      borderRadius: BorderRadius.circular(12),
      elevation: slot.done ? 0 : 3,
      child: InkWell(
        onTap: slot.done ? null : onOpen,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 190,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 18,
                  width: double.infinity,
                  child: CustomPaint(painter: _FlapPainter()),
                ),
                const SizedBox(height: 8),
                Text(
                  slot.envelopeTitleKo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  slot.envelopeSubtitleKo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
                const Spacer(),
                Text(
                  slot.done
                      ? '✓ 완료'
                      : (slot.kind == HorongMissionKind.recommended
                          ? '성적표 추천'
                          : '열어 보기 ▸'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!slot.done) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onDone,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('완료했어요'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlapPainter extends CustomPainter {
  const _FlapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x33000000);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<bool> openHorongMissionSlot(
  BuildContext context,
  HorongDailyMissionSlot slot,
) async {
  final id = slot.levelId;
  if (id.isEmpty) return false;
  final count = slot.kind == HorongMissionKind.arithmetic
      ? 10
      : (slot.kind == HorongMissionKind.recommended ? 5 : 10);
  if (findSkillLevel(id) != null) {
    await context.push(
      '${AppRoutes.mathQuiz}?levelId=${Uri.encodeQueryComponent(id)}&count=$count',
    );
    return true;
  }
  final area = switch (slot.subject) {
    EntranceSubject.korean => slot.kind == HorongMissionKind.nonfiction
        ? EntranceArea.koreanNonfiction
        : EntranceArea.koreanVocab,
    EntranceSubject.english => EntranceArea.englishVocab,
    _ => null,
  };
  final location = horongMissionLocation(id, area);
  if (location == null) return false;
  await context.push(location);
  return true;
}

/// [tryOpenEntranceUnit]과 같은 경로를 문자열로 돌려, 돌아올 때까지 기다린다.
String? horongMissionLocation(String levelId, EntranceArea? area) {
  if (levelId.isEmpty) return null;
  if (NonfictionCatalog.byId(levelId) != null) {
    return '${AppRoutes.nonfictionTraining}/quiz/$levelId';
  }
  if (levelId.startsWith('E-GR-')) {
    return '${AppRoutes.grammarTraining}/practice?levelId=$levelId';
  }
  if (levelId.startsWith('HST3-')) {
    return '${AppRoutes.historyWorld}/quiz?unit=$levelId&layer=practice';
  }
  if (levelId.startsWith('HST1-') || levelId.startsWith('HST2-')) {
    return '${AppRoutes.historyTopic}?levelId=$levelId';
  }
  if (levelId.startsWith('AV12-')) return AppRoutes.childrenLearning;
  if (levelId.startsWith('MV34-') ||
      levelId.startsWith('KV-') ||
      levelId.contains('korean') ||
      levelId.startsWith('high') ||
      levelId.startsWith('mid')) {
    return AppRoutes.koreanVocabulary;
  }
  if (area == EntranceArea.englishVocab) {
    return '${AppRoutes.wordQuiz}?theme=$levelId&count=10';
  }
  if (area == EntranceArea.koreanVocab ||
      area == EntranceArea.koreanNonfiction) {
    return area == EntranceArea.koreanNonfiction
        ? null
        : AppRoutes.koreanVocabulary;
  }
  return null;
}
