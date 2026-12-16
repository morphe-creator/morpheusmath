import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_exam.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_learning_pass.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_curriculum.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_domains.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 국어 문법학습소 맵. 사회학습소와 같은 종이 배경과 노드를 쓴다.
class KoreanGrammarTrainingScreen extends ConsumerStatefulWidget {
  const KoreanGrammarTrainingScreen({super.key});

  @override
  ConsumerState<KoreanGrammarTrainingScreen> createState() =>
      _KoreanGrammarTrainingScreenState();
}

class _KoreanGrammarTrainingScreenState
    extends ConsumerState<KoreanGrammarTrainingScreen> {
  late final ScrollController _scrollController;

  static const double _nodeSpacing = 164;
  static const double _nodeWidth = 146;
  static const double _zoneGap = 150;
  static const double _pathAmplitude = 36;
  static const double _mapStartPadding = 108;
  static const double _mapEndPadding = 180;

  KoreanGrammarDomain _domain = KoreanGrammarDomain.phoneme;

  List<ScienceMapZone> get _zones {
    final ids = _domain.zoneIds;
    return [
      for (final zone in KoreanGrammarForest.zones)
        if (ids.contains(zone.id)) zone,
    ];
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<double> _zoneStarts(double scale) {
    final starts = <double>[];
    var x = _mapStartPadding * scale;
    for (final zone in _zones) {
      starts.add(x);
      x +=
          math.max(zone.levels.length, 1) * _nodeSpacing * scale +
          _zoneGap * scale;
    }
    return starts;
  }

  double _mapWidth(double scale) {
    final starts = _zoneStarts(scale);
    if (starts.isEmpty) return 400;
    final last = _zones.last;
    return starts.last +
        math.max(last.levels.length, 1) * _nodeSpacing * scale +
        _mapEndPadding * scale;
  }

  Offset _nodePoint(
    int zoneIndex,
    int localIndex,
    double height,
    double scale,
  ) {
    final starts = _zoneStarts(scale);
    final x = starts[zoneIndex] + localIndex * _nodeSpacing * scale;
    final wave = math.sin(localIndex * 0.72 + zoneIndex * 0.35 + 0.4);
    return Offset(x, height * 0.50 + wave * _pathAmplitude * scale);
  }

  List<Offset> _allPoints(double height, double scale) {
    final points = <Offset>[];
    for (var z = 0; z < _zones.length; z++) {
      for (var i = 0; i < _zones[z].levels.length; i++) {
        points.add(_nodePoint(z, i, height, scale));
      }
    }
    return points;
  }

  void _selectDomain(KoreanGrammarDomain domain) {
    if (_domain == domain) return;
    setState(() => _domain = domain);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  /// 개념은 개념 별, 연습과 총괄평가는 연습 별. 같은 단원은 기록을 공유한다.
  int? _starsOf(LessonMasteryStore store, ScienceLevel level) {
    final stage = level.isTheory ? LessonStage.concept : LessonStage.practice;
    return store.bestStars(
      LessonTrack.koreanGrammar,
      lessonChapterKey(LessonTrack.koreanGrammar, level.id),
      stage,
    );
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.classroomKorean);
    }
  }

  Future<void> _openLevel(ScienceLevel level) async {
    if (!level.playable) return;
    await context.push<void>(
      '${AppRoutes.koreanGrammarTopic}?levelId=${level.id}',
    );
    // 단원에서 돌아오면 저장된 별을 다시 읽어 맵을 새로 그린다.
    if (!mounted) return;
    setState(() {});
  }

  void _showLevelSheet(ScienceLevel level, Color accent, int? stars) {
    final place = koreanGrammarPlacementOf(level.id);
    final caption = koreanGrammarNodeCaption(level);
    final screen = MediaQuery.sizeOf(context);
    final dialogWidth = (screen.width * 0.86).clamp(320.0, 720.0);
    final dialogHeight = (screen.height * 0.82).clamp(420.0, 760.0);
    showDialog<void>(
      context: context,
      barrierColor: SocialStudyChrome.ink.withValues(alpha: 0.46),
      builder: (ctx) {
        return Dialog(
          backgroundColor: SocialStudyChrome.paperCard,
          insetPadding: EdgeInsets.symmetric(
            horizontal: responsiveScaled(context, phone: 22, tablet: 36),
            vertical: responsiveScaled(context, phone: 28, tablet: 36),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: SocialStudyChrome.line),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: dialogWidth,
              maxHeight: dialogHeight,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${level.unitIndex}단원 · ${_zoneTitleOf(level)}',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (stars != null) ...[
                    const SizedBox(height: 8),
                    AchievementStarRow(stars: stars),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    caption,
                    key: ValueKey('grammar-dialog-title-${level.id}'),
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    place.note,
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    level.subtitleKo,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    level.goalKo,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        key: const ValueKey('grammar-dialog-close'),
                        onPressed: () => Navigator.of(ctx).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: SocialStudyChrome.inkSoft,
                        ),
                        child: const Text('닫기'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const ValueKey('grammar-dialog-start'),
                        onPressed: level.playable
                            ? () {
                                Navigator.pop(ctx);
                                unawaited(_openLevel(level));
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          // 국어 학습소 맵의 민트색(0xFF80CBC4)과 맞춘다.
                          backgroundColor: const Color(0xFF80CBC4),
                          foregroundColor: SocialStudyChrome.ink,
                          disabledBackgroundColor: SocialStudyChrome.paperDeep,
                          disabledForegroundColor: SocialStudyChrome.inkSoft,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          level.playable ? '${level.kindLabelKo} 시작' : '준비 중',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _zoneTitleOf(ScienceLevel level) {
    for (final zone in KoreanGrammarForest.zones) {
      for (final item in zone.levels) {
        if (item.id == level.id) return zone.titleKo;
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(lessonMasteryStoreProvider);
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomKorean);
      },
      child: Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(
              painter: _GrammarPaperPainter(),
              child: SizedBox.expand(),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GrammarHeader(
                    subtitle: _domain.subtitleKo,
                    onBack: _leave,
                    onExam: () => context.push(
                      AppRoutes.curriculumExam,
                      extra: KoreanGrammarExam.setupArgs(_domain),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    child: SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final domain in KoreanGrammarDomain.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: _PaperChip(
                                label: domain.titleKo,
                                selected: _domain == domain,
                                onTap: () => _selectDomain(domain),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final height = math.max(constraints.maxHeight, 320.0);
                        final mapScale = responsiveValue(
                          context: context,
                          phone: 1.0,
                          tablet: 1.18,
                        );
                        final mapWidth = _mapWidth(mapScale);
                        final points = _allPoints(height, mapScale);
                        final starts = _zoneStarts(mapScale);
                        return PannableMapViewport(
                          horizontalController: _scrollController,
                          horizontalPhysics: const BouncingScrollPhysics(),
                          child: SizedBox(
                            width: mapWidth,
                            height: height,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: Size(mapWidth, height),
                                  painter: _GrammarRoutePainter(
                                    nodeCount: points.length,
                                    xForIndex: (i) => points[i].dx,
                                    yForIndex: (i) => points[i].dy,
                                  ),
                                ),
                                for (var z = 0; z < _zones.length; z++)
                                  Positioned(
                                    left: starts[z] - 24,
                                    top: 8,
                                    child: _ZoneBanner(zone: _zones[z]),
                                  ),
                                for (var z = 0; z < _zones.length; z++)
                                  for (
                                    var i = 0;
                                    i < _zones[z].levels.length;
                                    i++
                                  )
                                    Positioned(
                                      left:
                                          _nodePoint(
                                            z,
                                            i,
                                            height,
                                            mapScale,
                                          ).dx -
                                          _nodeWidth * mapScale / 2,
                                      top:
                                          _nodePoint(
                                            z,
                                            i,
                                            height,
                                            mapScale,
                                          ).dy -
                                          46 * mapScale,
                                      child: _GrammarNode(
                                        level: _zones[z].levels[i],
                                        number: i + 1,
                                        accent: Color(_zones[z].accentValue),
                                        stars: _starsOf(
                                          store,
                                          _zones[z].levels[i],
                                        ),
                                        scale: mapScale,
                                        onTap: () => _showLevelSheet(
                                          _zones[z].levels[i],
                                          Color(_zones[z].accentValue),
                                          _starsOf(store, _zones[z].levels[i]),
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GrammarHeader extends ConsumerWidget {
  const _GrammarHeader({
    required this.subtitle,
    required this.onBack,
    required this.onExam,
  });

  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onExam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(gamificationRepositoryProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: '국어 교실',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: SocialStudyChrome.ink,
            style: IconButton.styleFrom(
              backgroundColor: SocialStudyChrome.paperCard,
              side: const BorderSide(color: SocialStudyChrome.line),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '국어 문법학습소',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          StudyWrongNoteButton(subject: koreanGrammarMiddlePassSubject().id,
            title: '중등 국어 문법', accent: SocialStudyChrome.seal,
            iconOnly: MediaQuery.sizeOf(context).width < 600),
          LearningPassChip(
            subject: koreanGrammarMiddlePassSubject(),
            accent: SocialStudyChrome.seal,
            paper: SocialStudyChrome.paperCard,
            compact: true,
            onChanged: () async {
              // 공용 id와 함께 국어문법 bool 키(서버 treePasses.koreanGrammarMiddle)도 켠다.
              await ref.read(lessonMasteryStoreProvider).markKoreanGrammarMiddleOwned();
              ref.invalidate(lessonMasteryStoreProvider);
              try {
                ref.read(cloudSyncServiceProvider).pushTreePasses().ignore();
              } catch (_) {}
            },
          ),
          const SizedBox(width: 8),
          TextButton(
            key: const ValueKey('korean-grammar-exam-open'),
            onPressed: onExam,
            style: TextButton.styleFrom(
              foregroundColor: SocialStudyChrome.seal,
              backgroundColor: SocialStudyChrome.paperCard,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: const BorderSide(color: SocialStudyChrome.line),
            ),
            child: const Text(
              '모의시험',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          _GrammarWalletChip(
            blue: wallet.blueStars,
            red: wallet.redStars,
            onTap: () => context.push(AppRoutes.shop),
          ),
        ],
      ),
    );
  }
}

class _GrammarWalletChip extends StatelessWidget {
  const _GrammarWalletChip({
    required this.blue,
    required this.red,
    required this.onTap,
  });

  final int blue;
  final int red;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SocialStudyChrome.paperCard,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: const ValueKey('grammar-wallet'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: SocialStudyChrome.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                size: 16,
                color: Color(0xFF38BDF8),
              ),
              const SizedBox(width: 2),
              Text(
                '하늘별 $blue',
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: SocialStudyChrome.seal,
              ),
              const SizedBox(width: 2),
              Text(
                '만능별 $red',
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaperChip extends StatelessWidget {
  const _PaperChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: selected ? Colors.white : SocialStudyChrome.ink,
        backgroundColor: selected
            ? SocialStudyChrome.seal
            : SocialStudyChrome.paperCard,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: SocialStudyChrome.line),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

class _ZoneBanner extends StatelessWidget {
  const _ZoneBanner({required this.zone});

  final ScienceMapZone zone;

  @override
  Widget build(BuildContext context) {
    final accent = Color(zone.accentValue);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SocialStudyChrome.paperCard.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_outlined, color: accent, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zone.titleKo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      zone.subtitleKo,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrammarNode extends StatelessWidget {
  const _GrammarNode({
    required this.level,
    required this.number,
    required this.accent,
    required this.stars,
    required this.onTap,
    required this.scale,
  });

  final ScienceLevel level;
  final int number;
  final Color accent;
  final int? stars;
  final VoidCallback onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final open = level.playable;
    final ring = open ? accent : SocialStudyChrome.line;
    final played = stars != null;
    final filled = stars ?? 0;
    final letter = played ? SocialStudyChrome.gradeLetter(filled) : null;
    final caption = koreanGrammarNodeCaption(level);
    return SizedBox(
      key: ValueKey('grammar-node-${level.id}'),
      width: _KoreanGrammarTrainingScreenState._nodeWidth * scale,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: _KoreanGrammarTrainingScreenState._nodeWidth * scale,
                height: 92 * scale,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (open && letter != null)
                      OverflowBox(
                        maxWidth: 130,
                        maxHeight: 110,
                        child: Text(
                          letter,
                          key: ValueKey('grammar-grade-${level.id}'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: accent.withValues(alpha: 0.42),
                            fontSize: 100 * scale,
                            fontWeight: FontWeight.w900,
                            height: 0.8,
                          ),
                        ),
                      ),
                    Container(
                      width: 58 * scale,
                      height: 58 * scale,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SocialStudyChrome.paperCard.withValues(
                          alpha: open ? 0.62 : 1,
                        ),
                        border: Border.all(color: ring, width: open ? 3 : 1.5),
                      ),
                      child: open
                          ? Text(
                              '$number',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w900,
                                fontSize: 20 * scale,
                              ),
                            )
                          : Icon(
                              Icons.lock_outline_rounded,
                              color: SocialStudyChrome.inkSoft,
                              size: 24 * scale,
                            ),
                    ),
                    if (open)
                      Positioned(
                        top: 0,
                        child: Row(
                          key: ValueKey('grammar-node-stars-${level.id}'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < 3; i++)
                              Icon(
                                i < filled
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 13,
                                color: const Color(0xFFE0A106),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 4 * scale),
              Text(
                caption,
                key: ValueKey('grammar-node-title-${level.id}'),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: open
                      ? SocialStudyChrome.ink
                      : SocialStudyChrome.inkSoft,
                  fontSize: 11 * scale,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrammarPaperPainter extends CustomPainter {
  const _GrammarPaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = SocialStudyChrome.paper,
    );
    final rule = Paint()
      ..color = SocialStudyChrome.line.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var y = 22.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    final globe = Paint()
      ..color = SocialStudyChrome.seal.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final center = Offset(size.width * 0.82, size.height * 0.42);
    final radius = math.min(size.width, size.height) * 0.22;
    canvas.drawCircle(center, radius, globe);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radius * 0.72, height: radius * 2),
      globe,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      globe,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GrammarRoutePainter extends CustomPainter {
  _GrammarRoutePainter({
    required this.nodeCount,
    required this.xForIndex,
    required this.yForIndex,
  });

  final int nodeCount;
  final double Function(int index) xForIndex;
  final double Function(int index) yForIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCount < 2) return;
    final path = Path();
    for (var i = 0; i < nodeCount; i++) {
      final point = Offset(xForIndex(i), yForIndex(i));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        final previous = Offset(xForIndex(i - 1), yForIndex(i - 1));
        final control = Offset(
          (previous.dx + point.dx) / 2,
          (previous.dy + point.dy) / 2,
        );
        path.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = SocialStudyChrome.seal.withValues(alpha: 0.38),
    );
  }

  @override
  bool shouldRepaint(covariant _GrammarRoutePainter oldDelegate) =>
      oldDelegate.nodeCount != nodeCount;
}
