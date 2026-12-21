import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/main/data/classroom_lobby.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/classroom_door_chooser.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/problem_studio_launch_dialog.dart';
import 'package:morpheusmath/features/korean/presentation/korean_passage_studio_launch_dialog.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_lab_entry_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_auto_recommend_lobby_card.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_lab_entry_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_course_screen.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/presentation/steady_plan_lobby_card.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_lobby_card.dart';

export 'package:morpheusmath/features/main/data/classroom_teachers.dart'
    show ClassroomSubject;

class ClassroomHubScreen extends StatefulWidget {
  const ClassroomHubScreen.math({super.key})
    : title = '수학학습실',
      subject = ClassroomSubject.math,
      imageAsset = 'assets/image/intro/classroom_math_empty.webp';

  const ClassroomHubScreen.english({super.key})
    : title = '영어학습실',
      subject = ClassroomSubject.english,
      imageAsset = 'assets/image/intro/classroom_english_empty.webp';

  const ClassroomHubScreen.science({super.key})
    : title = '과학학습실',
      subject = ClassroomSubject.science,
      imageAsset = 'assets/image/intro/classroom_science_empty.webp';

  const ClassroomHubScreen.korean({super.key})
    : title = '국어학습실',
      subject = ClassroomSubject.korean,
      imageAsset = 'assets/image/intro/classroom_korean_v3.webp';

  const ClassroomHubScreen.history({super.key})
    : title = '역사학습실',
      subject = ClassroomSubject.history,
      imageAsset = 'assets/image/intro/classroom_history_v3.webp';

  const ClassroomHubScreen.social({super.key})
    : title = '사회학습실',
      subject = ClassroomSubject.social,
      imageAsset = 'assets/image/intro/classroom_history_v3.webp';

  final String title;
  final ClassroomSubject subject;
  final String imageAsset;

  static const imageSize = Size(1536, 1024);

  /// 수학교실 칠판에 실전학습소를 보일지. false여도 라우트와 진입 코드는 남긴다.
  static const bool showMathPracticalExamDoor = false;

  /// Inner green of each chalkboard (inset from frame / tray / teacher).
  Rect get activeBoardNorm => switch (subject) {
    ClassroomSubject.math => const Rect.fromLTRB(0.338, 0.192, 0.908, 0.468),
    ClassroomSubject.english => const Rect.fromLTRB(0.392, 0.248, 0.778, 0.492),
    ClassroomSubject.science => const Rect.fromLTRB(0.322, 0.205, 0.838, 0.470),
    ClassroomSubject.korean => const Rect.fromLTRB(0.258, 0.222, 0.678, 0.548),
    ClassroomSubject.history => const Rect.fromLTRB(0.298, 0.212, 0.662, 0.532),
    ClassroomSubject.social => const Rect.fromLTRB(0.298, 0.212, 0.662, 0.532),
  };

  String get starRoomId => switch (subject) {
    ClassroomSubject.math => LobbyStarRooms.classroomMath,
    ClassroomSubject.english => LobbyStarRooms.classroomEnglish,
    ClassroomSubject.science => LobbyStarRooms.classroomScience,
    ClassroomSubject.korean => LobbyStarRooms.classroomKorean,
    ClassroomSubject.history => LobbyStarRooms.classroomHistory,
    ClassroomSubject.social => LobbyStarRooms.classroomSocial,
  };

  @override
  State<ClassroomHubScreen> createState() => _ClassroomHubScreenState();
}

class _ClassroomHubScreenState extends State<ClassroomHubScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _exitCtrl;
  late final Animation<double> _exitScale;
  late final Animation<double> _exitFade;
  bool _leaving = false;
  bool _announcing = false;

  @override
  void initState() {
    super.initState();
    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _exitScale = Tween<double>(
      begin: 1.0,
      end: 1.10,
    ).animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeInCubic));
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _exitCtrl,
        curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
      ),
    );
  }

  @override
  void dispose() {
    _exitCtrl.dispose();
    super.dispose();
  }

  Future<void> _backToLobby() async {
    if (_leaving) return;
    await HapticFeedback.lightImpact();
    if (!mounted) return;
    setState(() => _leaving = true);
    await _exitCtrl.forward();
    if (!mounted) return;
    context.go(ClassroomLobby.routeFor(widget.subject));
  }

  Future<void> _announceThenGo(Future<void> Function() go) async {
    if (_announcing || _leaving) return;
    await HapticFeedback.lightImpact();
    if (!mounted) return;
    setState(() {
      _announcing = true;
    });
    try {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      await go();
    } finally {
      // 학습/제작소에서 교실로 돌아오면 버튼이 계속 잠기지 않도록 항상 해제.
      if (mounted && _announcing) {
        setState(() => _announcing = false);
      }
    }
  }

  Future<bool> _isAdminAccount() async {
    final prefs = await SharedPreferences.getInstance();
    return AdminConfig.isAdminFromPrefs(prefs);
  }

  Future<void> _showComingSoon() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '준비중입니다!',
        accentColor: const Color(0xFFFBBF24),
        maxWidth: 360,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFBBF24),
              foregroundColor: Colors.black87,
            ),
            child: const Text('확인'),
          ),
        ],
        child: const Text(
          '이 학습소는 아직 준비 중이에요.\n개발자 계정에서만 미리 볼 수 있어요.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
        ),
      ),
    );
  }

  /// 고르는 창이 열린 칸은 문 열림 연출(0.7초) 없이 바로 창을 띄운다.
  Future<void> _openChooserAction(Future<void> Function() open) async {
    if (_announcing || _leaving) return;
    setState(() => _announcing = true);
    try {
      await open();
    } finally {
      if (mounted && _announcing) setState(() => _announcing = false);
    }
  }

  Future<void> _openElementaryKoreanChooser() async {
    final pick = await ClassroomDoorChooser.show<_ElemKoreanDoor>(
      context,
      title: '초등 국어학습소',
      subtitle: '오늘은 무엇을 공부할까요?',
      options: const [
        ClassroomDoorOption(
          key: ValueKey('korean-door-elem-main'),
          value: _ElemKoreanDoor.main,
          label: '메인 학습',
          caption: '초1~6 국어 코스',
          icon: Icons.auto_stories_outlined,
        ),
        ClassroomDoorOption(
          key: ValueKey('korean-door-elem-reading'),
          value: _ElemKoreanDoor.reading,
          label: '초등 독해',
          caption: '단계별 비문학 읽기',
          icon: Icons.menu_book_outlined,
        ),
        ClassroomDoorOption(
          key: ValueKey('korean-door-elem-vocab'),
          value: _ElemKoreanDoor.vocabulary,
          label: '초등 어휘',
          caption: '3·4학년 · 고학년 낱말',
          icon: Icons.translate_rounded,
        ),
      ],
    );
    if (pick == null || !mounted) return;
    switch (pick) {
      case _ElemKoreanDoor.main:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ElemKoLabEntryScreen()),
        );
      case _ElemKoreanDoor.reading:
        context.go(
          StagedReadingRoutes.trainingOf(track: StagedReadingTrack.elementary),
        );
      case _ElemKoreanDoor.vocabulary:
        context.go(KoreanVocabularyScope.elementary.location);
    }
  }

  Future<void> _openNonfictionTrainingChooser() async {
    final pick = await ClassroomDoorChooser.show<_NonfictionDoor>(
      context,
      title: '비문학 훈련소',
      subtitle: '학년을 골라 주세요. 하던 곳부터 이어져요.',
      options: const [
        ClassroomDoorOption(
          key: ValueKey('korean-door-nonfiction-elementary'),
          value: _NonfictionDoor.elementary,
          label: '초등',
          caption: '초등 독해 훈련',
          icon: Icons.menu_book_outlined,
        ),
        ClassroomDoorOption(
          key: ValueKey('korean-door-nonfiction-middle'),
          value: _NonfictionDoor.middle,
          label: '중등',
          caption: '중등 독해 훈련',
          icon: Icons.auto_stories_outlined,
        ),
        ClassroomDoorOption(
          key: ValueKey('korean-door-nonfiction-high'),
          value: _NonfictionDoor.high,
          label: '고등',
          caption: NonfictionLabels.highSchoolTraining,
          icon: Icons.account_tree_outlined,
        ),
      ],
    );
    if (pick == null || !mounted) return;
    switch (pick) {
      case _NonfictionDoor.elementary:
        context.go(
          StagedReadingRoutes.trainingOf(track: StagedReadingTrack.elementary),
        );
      case _NonfictionDoor.middle:
        context.go(
          StagedReadingRoutes.trainingOf(track: StagedReadingTrack.middle),
        );
      case _NonfictionDoor.high:
        context.go(AppRoutes.nonfictionLineage);
    }
  }

  List<_BoardAction> _subjectEntryActions(
    SubjectLabKind kind,
    List<_BoardAction> existing,
  ) {
    return [
      ...existing,
      _BoardAction(
        label: '중고등 ${kind.label}학습소',
        icon: Icons.school_outlined,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SubjectLabEntryScreen(kind: kind),
            ),
          );
        },
      ),
    ];
  }


  @override
  Widget build(BuildContext context) {
    final content = contentSizeOf(context);

    final existingDestinations = switch (widget.subject) {
      ClassroomSubject.math => [
        _BoardAction(
          label: '초등 학습소',
          icon: Icons.auto_stories_outlined,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ElemLabEntryScreen(),
              ),
            );
          },
        ),
        _BoardAction(
          label: '구 연산학습소',
          icon: Icons.calculate_outlined,
          onPressed: () async {
            context.go(AppRoutes.mathTraining);
          },
        ),
        if (ClassroomHubScreen.showMathPracticalExamDoor)
          _BoardAction(
            label: '실전학습소',
            badge: '준비중',
            icon: Icons.fact_check_outlined,
            onPressed: () async {
              if (!await _isAdminAccount()) {
                await _showComingSoon();
                return;
              }
              if (!context.mounted) return;
              context.go(AppRoutes.mathPracticalExam);
            },
          ),
        _BoardAction(
          label: '그래프 연구소',
          icon: Icons.show_chart_outlined,
          onPressed: () async {
            context.go(AppRoutes.mathGraphLab);
          },
        ),
        _BoardAction(
          label: 'AI 오답노트',
          icon: Icons.note_alt_outlined,
          onPressed: () async {
            context.push(AppRoutes.aiWrongNote);
          },
        ),
        _BoardAction(
          label: '중고등 수학학습소',
          icon: Icons.school_outlined,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MidLabEntryScreen(showSubjectPickerOnEntry: true),
              ),
            );
          },
        ),
      ],
      ClassroomSubject.english => [
        _BoardAction(
          label: '영어 독해 훈련소',
          icon: Icons.library_books_outlined,
          onPressed: () async {
            context.push(AppRoutes.elementaryEnglishReading);
          },
        ),
        _BoardAction(
          label: '단어학습소',
          icon: Icons.menu_book_outlined,
          onPressed: () async {
            context.go(AppRoutes.wordTraining);
          },
        ),
        _BoardAction(
          label: '문법학습소',
          icon: Icons.spellcheck_outlined,
          onPressed: () async {
            context.go(AppRoutes.grammarTraining);
          },
        ),
        _BoardAction(
          label: '실전영작훈련',
          icon: Icons.edit_note_outlined,
          onPressed: () async {
            context.go(AppRoutes.englishComboWriting);
          },
        ),
        _BoardAction(
          label: '영어문제 제작소',
          icon: Icons.auto_stories_outlined,
          onPressed: () async {
            await ProblemStudioLaunchDialog.show(context);
          },
        ),
      ],
      ClassroomSubject.science => [
        _BoardAction(
          label: '초등 과학학습소',
          icon: Icons.auto_stories_outlined,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ElemScienceLabEntryScreen(),
              ),
            );
          },
        ),
        _BoardAction(
          label: '과학실험소',
          icon: Icons.science_outlined,
          onPressed: () async {
            context.go(AppRoutes.scienceLab);
          },
        ),
      ],
      ClassroomSubject.korean => [
        _BoardAction(
          label: '초등 국어학습소',
          icon: Icons.auto_stories_outlined,
          opensChooser: true,
          onPressed: _openElementaryKoreanChooser,
        ),
        _BoardAction(
          label: '비문학 훈련소',
          icon: Icons.menu_book_outlined,
          opensChooser: true,
          onPressed: _openNonfictionTrainingChooser,
        ),
        _BoardAction(
          label: '어휘훈련소',
          icon: Icons.translate_rounded,
          onPressed: () async {
            // 중·고등 어휘만 보인다. 초3~6 어휘는 「초등 국어학습소 → 초등 어휘」에서 연다.
            context.go(KoreanVocabularyScope.secondary.location);
          },
        ),
        _BoardAction(
          label: '문법학습소',
          icon: Icons.menu_book_outlined,
          onPressed: () async {
            context.go(AppRoutes.koreanGrammar);
          },
        ),
        _BoardAction(
          label: '비문학 분석실',
          icon: Icons.chrome_reader_mode_outlined,
          onPressed: () async {
            await KoreanPassageStudioLaunchDialog.show(context);
          },
        ),
      ],
      ClassroomSubject.history => [
        _BoardAction(
          label: '역사학습소',
          icon: Icons.account_balance_outlined,
          onPressed: () async {
            context.go(AppRoutes.historyTraining);
          },
        ),
        _BoardAction(
          label: '한국사 연표',
          icon: Icons.timeline_outlined,
          onPressed: () async {
            context.go(AppRoutes.historyTimeline);
          },
        ),
      ],
      ClassroomSubject.social => [
        _BoardAction(
          label: '초등 사회학습소',
          icon: Icons.map_outlined,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ElemSocialCourseScreen(),
              ),
            );
          },
        ),
      ],
    };

    final destinations = switch (widget.subject) {
      ClassroomSubject.science => _subjectEntryActions(SubjectLabKind.science, existingDestinations),
      ClassroomSubject.social => _subjectEntryActions(SubjectLabKind.social, existingDestinations),
      _ => existingDestinations,
    };



    final plateW = (content.width * 0.26).clamp(176.0, 248.0) * 0.7;
    final recommendationW = (plateW * 1.03).clamp(132.0, 184.0);
    final Widget? recommendationCard = switch (widget.subject) {
      ClassroomSubject.math => MathAutoRecommendLobbyCard(
        width: recommendationW,
      ),
      ClassroomSubject.history => SteadyPlanLobbyCard(
        classroom: SteadyPlanClassroom.history,
        width: recommendationW,
      ),
      ClassroomSubject.social => SteadyPlanLobbyCard(
        classroom: SteadyPlanClassroom.social,
        width: recommendationW,
      ),
      ClassroomSubject.korean => StagedReadingLobbyCard(width: recommendationW),
      _ => null,
    };

    return Scaffold(
      backgroundColor: const Color(0xFF2A2118),
      body: AnimatedBuilder(
        animation: _exitCtrl,
        builder: (context, child) {
          return Opacity(
            opacity: _exitFade.value,
            child: Transform.scale(
              scale: _exitScale.value,
              alignment: Alignment.center,
              child: child,
            ),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: LobbyStarClaim(roomId: widget.starRoomId),
            ),
            Positioned.fill(
              child: Image.asset(
                widget.imageAsset,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final painted = coverDestinationRect(
                  viewport: constraints.biggest,
                  imageSize: ClassroomHubScreen.imageSize,
                );
                final board = _mapNormRect(painted, widget.activeBoardNorm);
                // 국어 칠판은 칸이 다섯 개(맨 위 초등 국어학습소 + 2×2)라, 커버 크롭된 좁은 폰에서도 글자가 화면 안에 남게 보이는 칠판 영역만 쓴다.
                var menuRect = board;
                if (widget.subject == ClassroomSubject.korean) {
                  final visible = Rect.fromLTWH(
                    0,
                    0,
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final clipped = board.intersect(visible);
                  if (!clipped.isEmpty) menuRect = clipped;
                }
                final padL = menuRect.width * 0.035;
                final padT = menuRect.height * 0.10;
                final padR = menuRect.width * 0.035;
                final padB = menuRect.height * 0.12;
                return Stack(
                  children: [
                    Positioned.fromRect(
                      rect: menuRect,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(padL, padT, padR, padB),
                        child: _ChalkBoardMenu(
                          actions: destinations,
                          featuredFirst: widget.subject == ClassroomSubject.korean && destinations.length >= 5,
                          enabled: !_announcing && !_leaving,
                          onTap: (action) => action.opensChooser
                              ? _openChooserAction(action.onPressed)
                              : _announceThenGo(action.onPressed),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            Positioned.fill(
              child: SafeArea(
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: math.min(10.0, content.width * 0.012),
                          top: math.min(4.0, content.height * 0.006),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ClassroomNameplate(
                              subject: widget.subject,
                              label: widget.title,
                              width: plateW,
                            ),
                            if (recommendationCard != null) ...[
                              SizedBox(
                                height: (content.height * 0.004).clamp(
                                  2.0,
                                  5.0,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: plateW * 0.015),
                                child: recommendationCard,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (widget.subject == ClassroomSubject.science)
                      const Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: _ConstructionNotice(),
                        ),
                      ),
                    Positioned(
                      top: math.min(8.0, content.height * 0.012),
                      right: math.min(10.0, content.width * 0.012),
                      child: ClassroomDoorExitButton(onTap: _backToLobby),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConstructionNotice extends StatelessWidget {
  const _ConstructionNotice();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE6FFF3C4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD89B24), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_outlined,
                size: 17,
                color: Color(0xFF8A5A00),
              ),
              SizedBox(width: 6),
              Text(
                '공사를 아직 진행하고 있습니다.',
                style: TextStyle(
                  color: Color(0xFF5A3A00),
                  fontSize: 13,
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

/// Subject-themed hanging plate. Hangul is Flutter text, not baked into the PNG.
class _ClassroomNameplate extends StatelessWidget {
  const _ClassroomNameplate({
    required this.subject,
    required this.label,
    required this.width,
  });

  final ClassroomSubject subject;
  final String label;
  final double width;

  String get _asset => switch (subject) {
    ClassroomSubject.math => 'assets/image/intro/plate_math.webp',
    ClassroomSubject.english => 'assets/image/intro/plate_english.webp',
    ClassroomSubject.science => 'assets/image/intro/plate_science.webp',
    ClassroomSubject.korean => 'assets/image/intro/plate_korean.webp',
    ClassroomSubject.history => 'assets/image/intro/plate_history.webp',
    ClassroomSubject.social => 'assets/image/intro/plate_history.webp',
  };

  Color get _ink => switch (subject) {
    ClassroomSubject.korean => const Color(0xFF2A1608),
    ClassroomSubject.history => const Color(0xFF3A2210),
    ClassroomSubject.social => const Color(0xFF3A2210),
    ClassroomSubject.science => const Color(0xFFFFF6D8),
    ClassroomSubject.math => const Color(0xFFFFE7A0),
    ClassroomSubject.english => const Color(0xFFFFF1C4),
  };

  /// Fractions of the full plate image, including hanging chains.
  EdgeInsets get _textFrac => switch (subject) {
    ClassroomSubject.math => const EdgeInsets.fromLTRB(0.40, 0.38, 0.10, 0.10),
    ClassroomSubject.english => const EdgeInsets.fromLTRB(
      0.36,
      0.36,
      0.10,
      0.12,
    ),
    ClassroomSubject.science => const EdgeInsets.fromLTRB(
      0.34,
      0.36,
      0.08,
      0.10,
    ),
    ClassroomSubject.korean => const EdgeInsets.fromLTRB(
      0.34,
      0.38,
      0.12,
      0.12,
    ),
    ClassroomSubject.history => const EdgeInsets.fromLTRB(
      0.16,
      0.42,
      0.10,
      0.14,
    ),
    ClassroomSubject.social => const EdgeInsets.fromLTRB(
      0.16,
      0.42,
      0.10,
      0.14,
    ),
  };

  double get _aspect => switch (subject) {
    ClassroomSubject.math => 1024 / 672,
    ClassroomSubject.english => 985 / 651,
    ClassroomSubject.science => 1001 / 735,
    ClassroomSubject.korean => 1064 / 652,
    ClassroomSubject.history => 965 / 729,
    ClassroomSubject.social => 965 / 729,
  };

  @override
  Widget build(BuildContext context) {
    final frac = _textFrac;
    final lightInk = _ink.computeLuminance() > 0.45;
    return ExcludeSemantics(
      key: ValueKey('classroom-nameplate-${subject.name}'),
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: _aspect,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _asset,
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                    filterQuality: FilterQuality.medium,
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      constraints.maxWidth * frac.left,
                      constraints.maxHeight * frac.top,
                      constraints.maxWidth * frac.right,
                      constraints.maxHeight * frac.bottom,
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            inherit: false,
                            color: _ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            height: 1.1,
                            letterSpacing: 0.55,
                            fontFamilyFallback: AppTypography.fontFallback,
                            decoration: TextDecoration.none,
                            shadows: lightInk
                                ? const [
                                    Shadow(
                                      color: Color(0xF21A0C04),
                                      offset: Offset(0, 1),
                                      blurRadius: 2.2,
                                    ),
                                  ]
                                : const [
                                    Shadow(
                                      color: Color(0x66FFF8E8),
                                      offset: Offset(0, 0.5),
                                      blurRadius: 1.4,
                                    ),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

enum _ElemKoreanDoor { main, reading, vocabulary }

enum _NonfictionDoor { elementary, middle, high }

class _BoardAction {
  const _BoardAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.badge,
    this.opensChooser = false,
  });

  final String label;
  final String? badge;

  /// true면 문 열림 연출 없이 바로 고르는 창을 띄운다.
  final bool opensChooser;
  final IconData icon;
  final Future<void> Function() onPressed;
}

/// Lays lesson lines on the wide chalkboard: 1 centered, 2 stacked, 3 as 2+1, 4 as 2×2, 5 as 2×2 plus a full-width last row.
/// [featuredFirst]가 켜지고 칸이 5개 이상이면 첫 칸을 가로 전체로 두고, 나머지는 기존 격자(국어는 초등 국어학습소 + 2×2)로 둔다.
class _ChalkBoardMenu extends StatelessWidget {
  const _ChalkBoardMenu({
    required this.actions,
    required this.enabled,
    required this.onTap,
    this.featuredFirst = false,
  });

  final List<_BoardAction> actions;
  final bool featuredFirst;
  final bool enabled;
  final ValueChanged<_BoardAction> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final raw = actions;
        final lead = featuredFirst && raw.length >= 5 ? raw.first : null;
        final gridActions = lead == null ? raw : raw.sublist(1);
        final n = gridActions.length;
        if (raw.isEmpty) return const SizedBox.shrink();

        // 역사 2칸은 위·아래(학습소 → 연표)
        final cols = n <= 2 ? 1 : 2;
        final rows = n == 0 ? 0 : (n + cols - 1) ~/ cols;
        final gapX = math.max(8.0, constraints.maxWidth * 0.03);
        final gapY = math.max(6.0, constraints.maxHeight * 0.07);
        final cellW = cols == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - gapX * (cols - 1)) / cols;
        final totalRows = rows + (lead != null ? 1 : 0);
        final rawCellH = totalRows == 0
            ? constraints.maxHeight
            : (constraints.maxHeight - gapY * (totalRows - 1)) / totalRows;
        final lineH = math.min(rawCellH, 76.0);
        final iconSize = (lineH * 0.42).clamp(14.0, 26.0);
        final fontSize = (lineH * 0.36).clamp(13.0, 22.0);

        Widget cell(int i) {
          return _ChalkLessonLine(
            action: gridActions[i],
            iconSize: iconSize,
            fontSize: fontSize,
            enabled: enabled,
            onTap: () => onTap(gridActions[i]),
          );
        }

        Widget featuredLine(_BoardAction action) {
          return SizedBox(
            height: lineH,
            width: double.infinity,
            child: _ChalkLessonLine(
              action: action,
              iconSize: iconSize,
              fontSize: fontSize,
              enabled: enabled,
              onTap: () => onTap(action),
            ),
          );
        }

        if (n == 1) {
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.84,
                maxHeight: lineH,
              ),
              child: cell(0),
            ),
          );
        }

        final rowWidgets = <Widget>[];
        var i = 0;
        var rowIndex = 0;
        while (i < n) {
          final take = math.min(cols, n - i);
          if (rowIndex > 0) rowWidgets.add(SizedBox(height: gapY));
          if (take < cols && n >= 5) {
            // 마지막 한 칸은 칠판 가로를 다 써서, '중고등 수학학습소'처럼 긴 이름도 글자 크기를 유지한다.
            rowWidgets.add(SizedBox(height: lineH, width: double.infinity, child: cell(i)));
          } else if (take < cols) {
            rowWidgets.add(
              SizedBox(
                height: lineH,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: cellW, height: lineH, child: cell(i)),
                  ],
                ),
              ),
            );
          } else {
            rowWidgets.add(
              SizedBox(
                height: lineH,
                child: Row(
                  children: [
                    for (var k = 0; k < take; k++) ...[
                      if (k > 0) SizedBox(width: gapX),
                      Expanded(child: cell(i + k)),
                    ],
                  ],
                ),
              ),
            );
          }
          i += take;
          rowIndex++;
        }

        if (lead != null) {
          rowWidgets.insertAll(0, [featuredLine(lead), SizedBox(height: gapY)]);
        }

        return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: rowWidgets),
        );
      },
    );
  }
}

/// Painted-on chalk lesson line — no pill / HubMenuButton chrome.
class _ChalkLessonLine extends StatelessWidget {
  const _ChalkLessonLine({
    required this.action,
    required this.iconSize,
    required this.fontSize,
    required this.onTap,
    required this.enabled,
  });

  final _BoardAction action;
  final double iconSize;
  final double fontSize;
  final VoidCallback onTap;
  final bool enabled;

  static const _chalk = Color(0xFFF6EED4);

  @override
  Widget build(BuildContext context) {
    final gap = fontSize * 0.42;
    final underlineH = math.max(4.0, fontSize * 0.22);

    return HubTapObject(
      enabled: enabled,
      haptic: HubHapticKind.light,
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: fontSize * 0.25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  action.icon,
                  size: iconSize,
                  color: _chalk.withValues(alpha: 0.88),
                ),
                SizedBox(width: gap),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          action.label,
                          maxLines: 1,
                          style: TextStyle(
                            color: _chalk,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 1.05,
                            height: 1.1,
                            shadows: const [
                              Shadow(color: Color(0x99000000), blurRadius: 2),
                              Shadow(color: Color(0x66F6EED4), blurRadius: 6),
                            ],
                          ),
                        ),
                        if (action.badge != null) ...[
                          SizedBox(width: fontSize * 0.45),
                          Text(
                            action.badge!,
                            maxLines: 1,
                            style: TextStyle(
                              color: const Color(0xFFFBBF24),
                              fontSize: fontSize * 0.72,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: math.max(2.0, fontSize * 0.12)),
            SizedBox(
              height: underlineH,
              width: double.infinity,
              child: const CustomPaint(painter: _ChalkDustUnderline()),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChalkDustUnderline extends CustomPainter {
  const _ChalkDustUnderline();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final y = size.height * 0.45;
    final paint = Paint()
      ..color = const Color(0x99F6EED4)
      ..strokeWidth = math.max(1.1, size.height * 0.28)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(size.width * 0.10, y);
    path.quadraticBezierTo(
      size.width * 0.5,
      y + size.height * 0.28,
      size.width * 0.90,
      y - size.height * 0.12,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Rect _mapNormRect(Rect painted, Rect normalized) {
  return Rect.fromLTRB(
    painted.left + painted.width * normalized.left,
    painted.top + painted.height * normalized.top,
    painted.left + painted.width * normalized.right,
    painted.top + painted.height * normalized.bottom,
  );
}
