import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/shop/presentation/store_product_block_screen.dart';
import 'package:morpheusmath/features/profile/presentation/profile_setup_screen.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/intro/presentation/intro_screen.dart';
import 'package:morpheusmath/features/language/presentation/language_selection_screen.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/children_learning_annex_screen.dart';
import 'package:morpheusmath/features/main/presentation/floor2_hub_screen.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/presentation/counsel_desk_screen.dart';
import 'package:morpheusmath/features/counsel/presentation/counsel_room_screen.dart';
import 'package:morpheusmath/features/counsel/presentation/floor3_hub_screen.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/floor5/presentation/floor5_hub_screen.dart';
import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_cute_motion.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_result.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_lab_screen.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_session_screen.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_result_screen.dart';
import 'package:morpheusmath/features/memory_archive/presentation/memory_archive_screen.dart';
import 'package:morpheusmath/features/counsel/presentation/teachers_office_screen.dart';
import 'package:morpheusmath/features/counsel/presentation/developer_inbox_screen.dart';
import 'package:morpheusmath/features/settings/presentation/developer_tts_voices_screen.dart';
import 'package:morpheusmath/features/counsel/presentation/study_psych_test_screen.dart';
import 'package:morpheusmath/features/counsel/presentation/supporter_lounge_screen.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_gate_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_setup_screen.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/presentation/steady_plan_setup_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_study_hub_screen.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_diary_screen.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_hub_screen.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_mine_screen.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_planner_screen.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_study_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/function_graph_lab_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_hub_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/math_training_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/math_advanced_training_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/practical_exam_training_screen.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/quiz_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/result/quiz_result_screen.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/presentation/verb_conjugation_intro_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/verb_conjugation_quiz_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/verb_conjugation_study_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speaking_test_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_study_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_training_screen.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_training_screen.dart';
import 'package:morpheusmath/features/english_combo_writing/presentation/combo_writing_map_screen.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_theory_screen.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_concept_lesson_screen.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/grammar_lesson_registry.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_practice_screen.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/boat_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/cart_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/fall_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/gas_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/optics_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/pile_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/electric_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/flame_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/heat_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/pressure_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/projectile_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/redox_lab_screen.dart';
import 'package:morpheusmath/features/science/presentation/titration_lab_screen.dart';
import 'package:morpheusmath/features/science/domain/electric_lab.dart';
import 'package:morpheusmath/features/science/domain/heat_flow.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_topic_screen.dart';
import 'package:morpheusmath/features/science/presentation/science_statement_screen.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_grammar_topic_screen.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_grammar_training_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/features/exam/curriculum_exam_session_screen.dart';
import 'package:morpheusmath/features/exam/curriculum_exam_setup_screen.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';
import 'package:morpheusmath/features/history/presentation/history_exam_session_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_exam_setup_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_timeline_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_topic_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_training_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_wrong_note_screen.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/history/presentation/history_world_classroom_screen.dart';

import 'package:morpheusmath/features/social/presentation/social_dialogue_classroom_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_training_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_notes_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_quiz_screen.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_wrong_note_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/nonfiction_corner_hub_screen.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_daily_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_field_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_quiz_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_stage_diagnostic_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_stairs_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_list_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_writing_screen.dart';
import 'package:morpheusmath/features/science/presentation/science_training_screen.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/shop/presentation/shop_screen.dart';
import 'package:morpheusmath/features/social/presentation/admin_gift_screen.dart';
import 'package:morpheusmath/features/social/presentation/admin_star_anomalies_screen.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_screen.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_screen.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/presentation/duel_hub_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_online_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_online_create_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_create_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_play_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_result_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_wrong_note_list_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_wrong_note_studio_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

CustomTransitionPage<void> classroomHubPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: const Duration(milliseconds: 560),
    reverseTransitionDuration: const Duration(milliseconds: 420),
    child: child,
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.12, end: 1.0).animate(curved),
          alignment: Alignment.center,
          child: child,
        ),
      );
    },
  );
}

abstract final class AppRoutes {
  static const language = '/language';
  static const intro = '/intro';
  static const profileSetup = '/profile-setup';
  static const main = '/main';
  static const studyPlan = '/study-plan';
  static const steadyPlanSetup = '/study-plan/steady';
  static const mathDiagnostic = '/math-diagnostic';
  static const lobbyStudyHub = '/lobby/study-hub';
  static const lobbyFloor2 = '/lobby/floor2';
  static const lobbyFloor3 = '/lobby/floor3';
  static const lobbyFloor4 = '/lobby/floor4';
  static const lobbyFloor5 = '/lobby/floor5';
  static const lounge = '/lobby/floor4/lounge';
  static const iqLab = '/lobby/floor4/iq';
  static const iqSession = '/lobby/floor4/iq/session';
  static const iqResult = '/lobby/floor4/iq/result';
  static const memoryArchive = '/lobby/floor4/archive';
  static const teachersOffice = '/lobby/teachers-office';
  static const lobbyDorm = '/lobby/dorm';
  static const dormMine = '/lobby/dorm/mine';
  static const dormStudy = '/lobby/dorm/study';

  /// 리다이렉트 전용 옛 경로(→ dormMine). 딥링크·복원 호환용이라 유지하고,
  /// 사용량 확인 전에는 지우지 않는다.
  static const dormRoom = '/lobby/dorm/room';
  static const dormDiary = '/lobby/dorm/diary';
  static const dormPlanner = '/lobby/dorm/planner';
  static const counselDesk = '/counsel/desk';
  static const counselLounge = '/counsel/lounge';
  static const counselPsych = '/counsel/psych';
  static const counsel = '/counsel/:id';

  static String counselOf(CounselCharacterId id) => '/counsel/${id.wireId}';
  static const classroomMath = '/classroom/math';
  static const classroomEnglish = '/classroom/english';
  static const classroomScience = '/classroom/science';
  static const classroomKorean = '/classroom/korean';
  static const classroomHistory = '/classroom/history';
  static const classroomSocial = '/classroom/social';
  static const socialIntegratedNew = '/social-dialogue-classroom';

  /// 옛 통합사회 구현이지만 **도달 가능**하다(숙제·평가 파라미터 포함).
  /// 도달 가능한 옛 코드는 현재 제품으로 취급해 보안·보상·평가 정책을
  /// 새 구현과 같은 기준으로 감사해야 한다. 임의로 지우지 않는다.
  static const socialIntegrated = '/social-training/integrated-2';
  static const historyTraining = '/history-training';

  /// 역사학습소에서 들어가는 세계사 교실. 중등·고등 과정을 고른다.
  static const historyWorldClassroom = '/history-training/world-class';

  /// 중등 세계사(HST3-) 학습 지도. 통합사회 화면을 world: true로 재사용한다.
  static const historyWorld = '/history-training/world';
  static const historyTopic = '/history-training/topic';
  static const historyTimeline = '/history-training/timeline';
  static const historyWrongNote = '/history-training/wrong-note';
  static const historyExam = '/history-training/exam';
  static const historyExamSession = '/history-training/exam/session';
  static const curriculumExam = '/curriculum-exam';
  static const curriculumExamSession = '/curriculum-exam/session';
  static const mathTraining = '/math-training';
  static const mathEarlyPlay = '/math-early-play';

  /// 리다이렉트 전용 옛 경로(전역 redirect가 classroomMath로 보냄).
  /// 아래 builder는 현재 도달할 수 없지만 복원 상태 호환을 위해 유지한다.
  static const mathAdvancedTraining = '/math-advanced';
  static const mathPracticalExam = '/math-practical';
  static const mathGraphLab = '/math-graph-lab';
  static const mathGraphLabLinear = '/math-graph-lab/linear';
  static const mathGraphLabQuadratic = '/math-graph-lab/quadratic';
  static const mathGraphLabCubic = '/math-graph-lab/cubic';
  static const mathGraphLabQuartic = '/math-graph-lab/quartic';
  static const mathGraphLabAbsolute = '/math-graph-lab/absolute';
  static const mathGraphLabRational = '/math-graph-lab/rational';
  static const mathGraphLabRadical = '/math-graph-lab/radical';
  static const mathGraphLabExponential = '/math-graph-lab/exponential';
  static const mathGraphLabLog = '/math-graph-lab/log';
  static const mathGraphLabTrig = '/math-graph-lab/trig';
  static const mathGraphLabCircle = '/math-graph-lab/circle';
  static const mathQuiz = '/math-training/quiz';
  static const mathResult = '/math-training/result';
  static const elementaryEnglishReading = '/english-reading/elementary';
  static const wordTraining = '/word-training';
  static const wordQuiz = '/word-training/quiz';
  static const wordStudy = '/word-training/study';
  static const verbConjStudy = '/word-training/conj-study';
  static const verbConjQuiz = '/word-training/conj-quiz';
  static const verbConjIntro = '/word-training/conj-intro';
  static const grammarTraining = '/grammar-training';

  /// 본관 영어 「실전영작훈련」(여러 문법을 한 문장에).
  static const englishComboWriting = '/english-combo-writing';
  static const koreanGrammar = '/korean-grammar';
  static const koreanHangul = '/korean-hangul';
  static const koreanVocabulary = '/korean-vocabulary';

  /// 고등 비문학 훈련소 허브. 국어 칠판 입구는 계보(/nonfiction-training/lineage)로 바로 간다. 이 라우트는 유지한다.
  static const nonfictionTraining = '/nonfiction-training';

  /// 고등 비문학 훈련소 「철학 계보」 트리.
  static const nonfictionLineage = '/nonfiction-training/lineage';
  static const nonfictionNotes = '/nonfiction-training/notes';
  static const nonfictionQuiz = '/nonfiction-training/quiz';
  static const nonfictionWrongNote = '/nonfiction-training/wrong-note';

  /// 초등·중등 독해 훈련소 분야 선택. query track=elementary|middle.
  static const stagedReading = '/nonfiction-training/staged';
  static const childrenLearning = '/children-learning';
  static const koreanGrammarTopic = '/korean-grammar/topic';
  static const scienceTraining = '/science-training';
  static const scienceTopic = '/science-training/topic';
  static const scienceStatements = '/science-training/statements';
  static const scienceLab = '/science-lab';
  static const scienceCartLab = '/science-lab/cart-lab';
  static const scienceBoatLab = '/science-lab/boat-lab';
  static const scienceFallLab = '/science-lab/fall-lab';
  static const sciencePileLab = '/science-lab/pile-lab';
  static const scienceGasLab = '/science-lab/gas-lab';
  static const scienceMirrorLab = '/science-lab/mirror-lab';
  static const scienceLensLab = '/science-lab/lens-lab';
  static const scienceTitrationLab = '/science-lab/titration-lab';
  static const scienceRedoxLab = '/science-lab/redox-lab';
  static const scienceFlameLab = '/science-lab/flame-lab';
  static const scienceHeatLab = '/science-lab/heat-lab';
  static const sciencePressureLab = '/science-lab/pressure-lab';
  static const scienceElectricLab = '/science-lab/electric-lab';
  static const scienceProjectileLab = '/science-lab/projectile-lab';
  static const shop = '/shop';

  /// 리다이렉트 전용 옛 경로(전역 redirect가 intro로 보냄).
  /// 이전 빌드 복원 상태 해제용이라 사용량 확인 전에는 지우지 않는다.
  static const storeProductsMissing = '/store-products';
  static const progressFriends = '/progress-friends';
  static const learningStatus = '/learning-status';
  static const guardianReport = '/guardian-report';
  static const duel = '/duel';
  static const duelFriends = '/duel/friends';
  static const duelOnline = '/duel/online';
  static const duelOnlineBand = '/duel/online/:band';
  static const duelOnlineCreate = '/duel/online/:band/create';
  static String duelOnlineBandOf(String band) => '/duel/online/$band';
  static String duelOnlineCreateOf(String band) => '/duel/online/$band/create';
  static const duelCreate = '/duel/create';
  static const duelLobby = '/duel/lobby/:roomId';
  static const duelPlay = '/duel/play/:roomId';
  static const duelResult = '/duel/result/:roomId';
  static String duelLobbyOf(String roomId) => '/duel/lobby/$roomId';
  static String duelPlayOf(String roomId) => '/duel/play/$roomId';
  static String duelResultOf(String roomId) => '/duel/result/$roomId';
  static const adminGift = '/admin/gift';
  static const adminStarAnomalies = '/admin/star-anomalies';
  static const adminDeveloperInbox = '/admin/developer-inbox';
  static const adminTtsVoices = '/admin/tts-voices';
  static const aiWrongNote = '/ai-wrong-note';
  static const aiWrongNoteStudio = '/ai-wrong-note/studio';
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final viewportNavigationObserverProvider = Provider<ViewportNavigationObserver>(
  (ref) {
    final observer = ViewportNavigationObserver();
    ref.onDispose(observer.dispose);
    return observer;
  },
);

final routerProvider = Provider<GoRouter>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    observers: [ref.watch(viewportNavigationObserverProvider)],
    initialLocation: !settings.isLanguageSelected
        ? AppRoutes.language
        : (ref.read(profileRepositoryProvider).isSetupComplete
              ? AppRoutes.intro
              : AppRoutes.profileSetup),
    redirect: (context, state) {
      final settings = ref.read(settingsRepositoryProvider);
      final profile = ref.read(profileRepositoryProvider);
      final loc = state.matchedLocation;
      if (!settings.isLanguageSelected) {
        return loc == AppRoutes.language ? null : AppRoutes.language;
      }
      if (!profile.isSetupComplete) {
        // profileSetupComplete redirect
        return loc == AppRoutes.profileSetup ? null : AppRoutes.profileSetup;
      }
      if (loc == AppRoutes.profileSetup) {
        return AppRoutes.intro;
      }
      // 이전 빌드에서 상품 미등록 화면에 남은 복원 상태도 즉시 해제한다.
      if (loc == AppRoutes.storeProductsMissing) {
        return AppRoutes.intro;
      }
      if (loc == AppRoutes.mathAdvancedTraining) {
        return AppRoutes.classroomMath;
      }
      // Local learning is still accessible; only clearly online-only routes are gated.
      if (FamilyAccessPolicy.isRouteBlocked(state.uri.path)) {
        return AppRoutes.intro;
      }
      // The old calculation lab is only available from developer settings.
      // Existing quiz/result links remain for historical homework and drill compatibility.
      if (state.uri.path == AppRoutes.mathTraining &&
          !(ref.read(googleAccountProvider)?.isAdmin ?? false)) {
        return AppRoutes.classroomMath;
      }
      final prefs = ref.read(sharedPreferencesProvider);
      if (loc == AppRoutes.mathPracticalExam &&
          !AdminConfig.isAdminFromPrefs(prefs)) {
        return AppRoutes.classroomMath;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageSelectionScreen(),
      ),

      GoRoute(
        path: AppRoutes.profileSetup,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ProfileSetupScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.storeProductsMissing,
        builder: (context, state) => const StoreProductBlockScreen(),
      ),
      GoRoute(
        path: AppRoutes.intro,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const IntroScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.main,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const MainHubScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.studyPlan,
        builder: (context, state) {
          final raw = state.uri.queryParameters['classroom'];
          final classroom = switch (raw) {
            'history' => SteadyPlanClassroom.history,
            'social' => SteadyPlanClassroom.social,
            _ => null,
          };
          return StudyPlanGateScreen(
            subjectId: state.uri.queryParameters['subject'],
            classroom: classroom,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.steadyPlanSetup,
        builder: (context, state) {
          final raw = state.uri.queryParameters['classroom'];
          final classroom = switch (raw) {
            'history' => SteadyPlanClassroom.history,
            'social' => SteadyPlanClassroom.social,
            _ => null,
          };
          return SteadyPlanSetupScreen(classroom: classroom);
        },
      ),
      GoRoute(
        path: AppRoutes.mathDiagnostic,
        builder: (context, state) => const MathDiagnosticSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.lobbyStudyHub,
        builder: (context, state) => const LobbyStudyHubScreen(),
      ),
      GoRoute(
        path: AppRoutes.lobbyFloor2,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const Floor2HubScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lobbyFloor3,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const Floor3HubScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lobbyFloor4,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const Floor4HubScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lobbyFloor5,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const Floor5HubScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lounge,
        pageBuilder: (context, state) => pvpCutePage(
          key: state.pageKey,
          name: state.name,
          child: const LoungeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.iqLab,
        builder: (context, state) => const IqLabScreen(),
      ),
      GoRoute(
        path: AppRoutes.iqSession,
        builder: (context, state) {
          final extra = state.extra;
          final args = extra is IqSessionArgs ? extra : IqSessionArgs.fresh();
          return IqSessionScreen(args: args);
        },
      ),
      GoRoute(
        path: AppRoutes.iqResult,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is IqResult) {
            return IqResultScreen(result: extra);
          }
          return const IqLabScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.memoryArchive,
        builder: (context, state) => const MemoryArchiveScreen(),
      ),
      GoRoute(
        path: AppRoutes.teachersOffice,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const TeachersOfficeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lobbyDorm,
        pageBuilder: (context, state) =>
            classroomHubPage(key: state.pageKey, child: const DormHubScreen()),
      ),
      GoRoute(
        path: AppRoutes.dormMine,
        pageBuilder: (context, state) =>
            classroomHubPage(key: state.pageKey, child: const DormMineScreen()),
      ),
      GoRoute(
        path: AppRoutes.dormStudy,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const DormStudyScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.dormRoom,
        redirect: (context, state) => AppRoutes.dormMine,
      ),
      GoRoute(
        path: AppRoutes.dormDiary,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: DormDiaryScreen(dayKey: state.uri.queryParameters['day']),
        ),
      ),
      GoRoute(
        path: AppRoutes.dormPlanner,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: DormPlannerScreen(dayKey: state.uri.queryParameters['day']),
        ),
      ),
      GoRoute(
        path: AppRoutes.counselDesk,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const CounselDeskScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.counselLounge,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const SupporterLoungeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.counselPsych,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const StudyPsychTestScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.counsel,
        pageBuilder: (context, state) {
          final id = CounselCharacterId.tryParse(state.pathParameters['id']);
          if (id == null) {
            return classroomHubPage(
              key: state.pageKey,
              child: const CounselDeskScreen(),
            );
          }
          return classroomHubPage(
            key: state.pageKey,
            child: CounselRoomScreen(characterId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.classroomMath,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const ClassroomHubScreen.math(),
        ),
      ),
      GoRoute(
        path: AppRoutes.classroomEnglish,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const ClassroomHubScreen.english(),
        ),
      ),
      GoRoute(
        path: AppRoutes.classroomScience,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const ClassroomHubScreen.science(),
        ),
      ),
      GoRoute(
        path: AppRoutes.classroomKorean,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const ClassroomHubScreen.korean(),
        ),
      ),
      GoRoute(
        path: AppRoutes.classroomHistory,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const ClassroomHubScreen.history(),
        ),
      ),
      GoRoute(
        path: AppRoutes.mathAdvancedTraining,
        builder: (context, state) => const MathAdvancedTrainingScreen(),
      ),
      GoRoute(
        path: AppRoutes.mathEarlyPlay,
        builder: (context, state) => EarlyMathPlayScreen(
          backRoute: state.uri.queryParameters['from'] == 'annex'
              ? AppRoutes.childrenLearning
              : null,
        ),
      ),
      GoRoute(
        path: InformaticsClassroomScreen.route,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const InformaticsClassroomScreen(),
        ),
      ),
      GoRoute(
        path: SecondLanguageHubScreen.route,
        redirect: (context, state) {
          final isDeveloper = AdminConfig.isAdminEmail(
            ref.read(googleAccountProvider)?.email,
          );
          // 기본값 true: 일반 학생도 제2외국어관에 들어간다(2026-12-22 개방).
          if (Floor5HubScreen.secondLanguageReadyByBuild || isDeveloper) {
            return null;
          }
          return AppRoutes.lobbyFloor5;
        },
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const SecondLanguageHubScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.classroomSocial,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const ClassroomHubScreen.social(),
        ),
      ),
      GoRoute(
        path: AppRoutes.socialIntegratedNew,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: SocialDialogueClassroomScreen(
            term: switch (state.uri.queryParameters['term']) {
              '1' => 1,
              '2' => 2,
              _ => null,
            },
          ),
        ),
        routes: [
          GoRoute(
            path: 'lesson',
            builder: (context, state) => SocialIntegratedNotesScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
              openDialogue: true,
              openOx: state.uri.queryParameters['mode'] == 'ox',
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.socialIntegrated,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const SocialIntegratedTrainingScreen(),
        ),
        routes: [
          GoRoute(
            path: 'statements',
            builder: (context, state) => ScienceStatementScreen(
              topicId: state.uri.queryParameters['topicId'] ?? 'IS2-CD-01',
            ),
          ),
          GoRoute(
            path: 'quiz',
            builder: (context, state) => SocialIntegratedQuizScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
              layerName: state.uri.queryParameters['layer'] ?? '',
              homeworkMode: state.uri.queryParameters['homework'] == '1',
              assignmentId: state.uri.queryParameters['assignmentId'],
              assessmentId: state.uri.queryParameters['assessment'],
              assessmentUnits: state.uri.queryParameters['units'] ?? '',
              assessmentCount:
                  int.tryParse(state.uri.queryParameters['count'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: 'notes',
            builder: (context, state) => SocialIntegratedNotesScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
              openDialogue: state.uri.queryParameters['dialogue'] == '1',
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.nonfictionTraining,
        pageBuilder: (context, state) => classroomHubPage(
          key: state.pageKey,
          child: const NonfictionCornerHubScreen(),
        ),
        routes: [
          GoRoute(
            path: 'notes/:unitId',
            builder: (context, state) => NonfictionNotesScreen(
              unitId: state.pathParameters['unitId'] ?? '',
            ),
          ),
          GoRoute(
            path: 'quiz/:unitId',
            builder: (context, state) {
              final extra = state.extra;
              return NonfictionQuizScreen(
                unitId: state.pathParameters['unitId'] ?? '',
                layerName: state.uri.queryParameters['layer'],
                retryRecords: extra is List<NonfictionWrongRecord>
                    ? extra
                    : null,
              );
            },
          ),
          GoRoute(
            path: 'wrong-note',
            builder: (context, state) => const NonfictionWrongNoteScreen(),
          ),
          GoRoute(
            path: 'lineage',
            pageBuilder: (context, state) => classroomHubPage(
              key: state.pageKey,
              child: const NonfictionTrainingScreen(),
            ),
          ),
          GoRoute(
            path: 'staged',
            redirect: (context, state) {
              final track = StagedReadingRoutes.trackOf(state);
              if (state.uri.path == StagedReadingRoutes.root &&
                  track != null &&
                  track != StagedReadingTrack.high) {
                return StagedReadingRoutes.trainingOf(track: track);
              }
              return null;
            },
            builder: (context, state) => StagedReadingFieldScreen(
              track: StagedReadingRoutes.trackOf(state),
            ),
            routes: [
              GoRoute(
                path: ':field',
                builder: (context, state) {
                  final track = StagedReadingRoutes.trackOf(state);
                  final field = state.pathParameters['field'] ?? '';
                  return StagedReadingStairsScreen(
                    fieldId: field,
                    track: track,
                  );
                },
                routes: [
                  GoRoute(
                    path: 'today',
                    builder: (context, state) => StagedReadingDailyScreen(
                      fieldId: state.pathParameters['field'] ?? '',
                      track: StagedReadingRoutes.trackOf(state),
                    ),
                  ),
                  GoRoute(
                    path: 'stage-diagnostic/:completedStage',
                    builder: (context, state) =>
                        StagedReadingStageDiagnosticScreen(
                          fieldId: state.pathParameters['field'] ?? '',
                          completedStage:
                              int.tryParse(
                                state.pathParameters['completedStage'] ?? '',
                              ) ??
                              1,
                          track: StagedReadingRoutes.trackOf(state),
                        ),
                  ),
                  GoRoute(
                    path: 'stage/:stage',
                    builder: (context, state) => StagedReadingUnitListScreen(
                      fieldId: state.pathParameters['field'] ?? '',
                      stage:
                          int.tryParse(state.pathParameters['stage'] ?? '') ??
                          1,
                      track: StagedReadingRoutes.trackOf(state),
                    ),
                  ),
                  GoRoute(
                    path: 'unit/:unitId',
                    builder: (context, state) => StagedReadingUnitScreen(
                      fieldId: state.pathParameters['field'] ?? '',
                      unitId: state.pathParameters['unitId'] ?? '',
                    ),
                    routes: [
                      GoRoute(
                        path: 'quiz',
                        builder: (context, state) => StagedReadingQuizScreen(
                          fieldId: state.pathParameters['field'] ?? '',
                          unitId: state.pathParameters['unitId'] ?? '',
                        ),
                      ),
                      GoRoute(
                        path: 'writing',
                        builder: (context, state) => StagedReadingWritingScreen(
                          fieldId: state.pathParameters['field'] ?? '',
                          unitId: state.pathParameters['unitId'] ?? '',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.mathPracticalExam,
        builder: (context, state) => const PracticalExamTrainingScreen(),
      ),
      GoRoute(
        path: AppRoutes.mathGraphLab,
        builder: (context, state) => const GraphLabHubScreen(),
        routes: [
          GoRoute(
            path: 'linear',
            builder: (context, state) => const FunctionGraphLabScreen.linear(),
          ),
          GoRoute(
            path: 'quadratic',
            builder: (context, state) =>
                const FunctionGraphLabScreen.quadratic(),
          ),
          GoRoute(
            path: 'cubic',
            builder: (context, state) => const FunctionGraphLabScreen.cubic(),
          ),
          GoRoute(
            path: 'quartic',
            builder: (context, state) => const FunctionGraphLabScreen.quartic(),
          ),
          GoRoute(
            path: 'absolute',
            builder: (context, state) =>
                const FunctionGraphLabScreen.absolute(),
          ),
          GoRoute(
            path: 'rational',
            builder: (context, state) =>
                const FunctionGraphLabScreen.rational(),
          ),
          GoRoute(
            path: 'radical',
            builder: (context, state) => const FunctionGraphLabScreen.radical(),
          ),
          GoRoute(
            path: 'exponential',
            builder: (context, state) =>
                const FunctionGraphLabScreen.exponential(),
          ),
          GoRoute(
            path: 'log',
            builder: (context, state) => const FunctionGraphLabScreen.log(),
          ),
          GoRoute(
            path: 'trig',
            builder: (context, state) => const FunctionGraphLabScreen.trig(),
          ),
          GoRoute(
            path: 'circle',
            builder: (context, state) => const FunctionGraphLabScreen.circle(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.mathTraining,
        builder: (context, state) => const MathTrainingScreen(),
        routes: [
          GoRoute(
            path: 'quiz',
            builder: (context, state) {
              final isWrongPool = state.uri.queryParameters['mode'] == 'wrong';
              final levelId = state.uri.queryParameters['levelId'] ?? 'add_01';
              final count =
                  int.tryParse(state.uri.queryParameters['count'] ?? '20') ??
                  20;
              final isRetry = state.uri.queryParameters['retry'] == '1';
              final extra = state.extra;
              return QuizScreen(
                levelId: isWrongPool ? 'wrong_pool' : levelId,
                problemCount: count,
                retryProblems: extra is List<MathProblem> ? extra : null,
                isRetryMode: isRetry,
                isWrongPoolMode: isWrongPool,
              );
            },
          ),
          GoRoute(
            path: 'result',
            builder: (context, state) {
              final extra = state.extra;
              if (extra is! QuizSessionResult) {
                final l10n = AppLocalizations.of(context);
                return Scaffold(
                  body: Center(child: Text(l10n?.noResult ?? 'No result')),
                );
              }
              return QuizResultScreen(result: extra);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.elementaryEnglishReading,
        builder: (context, state) => const ElementaryEnglishReadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.wordTraining,
        builder: (context, state) => const WordTrainingScreen(),
        routes: [
          GoRoute(
            path: 'quiz',
            builder: (context, state) {
              final themeId = state.uri.queryParameters['theme'] ?? 'emotions';
              final count =
                  int.tryParse(state.uri.queryParameters['count'] ?? '20') ??
                  20;
              final isWrongPool = state.uri.queryParameters['mode'] == 'wrong';
              final vocabMode =
                  WordVocabMode.tryParse(state.uri.queryParameters['vocab']) ??
                  WordVocabMode.basic;
              final testFormat =
                  WordTestFormat.tryParse(
                    state.uri.queryParameters['format'],
                  ) ??
                  WordTestFormat.subjective;
              final themesRaw = state.uri.queryParameters['themes'] ?? '';
              final themeIds = themesRaw
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              if (!isWrongPool && testFormat == WordTestFormat.speaking) {
                return WordSpeakingTestScreen(
                  themeIds: themeIds.isEmpty ? [themeId] : themeIds,
                  count: count,
                );
              }
              return WordQuizScreen(
                themeId: themeId,
                count: count,
                isWrongPoolMode: isWrongPool,
                vocabMode: vocabMode,
                testFormat: testFormat,
                themeIds: themeIds,
              );
            },
          ),
          GoRoute(
            path: 'study',
            builder: (context, state) {
              final themeId = state.uri.queryParameters['theme'] ?? 'emotions';
              final count =
                  int.tryParse(state.uri.queryParameters['count'] ?? '20') ??
                  20;
              final vocabMode =
                  WordVocabMode.tryParse(state.uri.queryParameters['vocab']) ??
                  WordVocabMode.basic;
              return WordStudyScreen(
                themeId: themeId,
                count: count,
                vocabMode: vocabMode,
              );
            },
          ),
          GoRoute(
            path: 'conj-study',
            builder: (context, state) {
              final themeId =
                  state.uri.queryParameters['theme'] ?? 'verb_conj_aaa1';
              final count =
                  int.tryParse(state.uri.queryParameters['count'] ?? '20') ??
                  20;
              return VerbConjugationStudyScreen(themeId: themeId, count: count);
            },
          ),
          GoRoute(
            path: 'conj-quiz',
            builder: (context, state) {
              final themeId =
                  state.uri.queryParameters['theme'] ?? 'verb_conj_aaa1';
              final themesParam = state.uri.queryParameters['themes'] ?? '';
              final themeIds = themesParam
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              final count =
                  int.tryParse(state.uri.queryParameters['count'] ?? '20') ??
                  20;
              final testFormat =
                  WordTestFormat.tryParse(
                    state.uri.queryParameters['format'],
                  ) ??
                  WordTestFormat.multipleChoice;
              final comprehensive =
                  state.uri.queryParameters['comprehensive'] == '1' ||
                  themeIds.length > 1;
              return VerbConjugationQuizScreen(
                themeId: themeId,
                themeIds: themeIds,
                count: count,
                testFormat: testFormat,
                comprehensive: comprehensive,
              );
            },
          ),
          GoRoute(
            path: 'conj-intro',
            builder: (context, state) => const VerbConjugationIntroScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.grammarTraining,
        builder: (context, state) => const GrammarTrainingScreen(),
        routes: [
          GoRoute(
            path: 'theory',
            builder: (context, state) {
              final levelId =
                  state.uri.queryParameters['levelId'] ?? 'E-GR-B-00-T';
              return hasGrammarLesson(levelId)
                  ? GrammarConceptLessonScreen(levelId: levelId)
                  : GrammarTheoryScreen(levelId: levelId);
            },
          ),
          GoRoute(
            path: 'practice',
            builder: (context, state) {
              final levelId =
                  state.uri.queryParameters['levelId'] ?? 'E-GR-B-00-P';
              return GrammarPracticeScreen(levelId: levelId);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.englishComboWriting,
        builder: (context, state) => const ComboWritingMapScreen(),
      ),
      GoRoute(
        path: AppRoutes.koreanGrammar,
        builder: (context, state) => const KoreanGrammarTrainingScreen(),
        routes: [
          GoRoute(
            path: 'topic',
            builder: (context, state) {
              final levelId =
                  state.uri.queryParameters['levelId'] ?? 'KG-PH-01-T';
              return KoreanGrammarTopicScreen(levelId: levelId);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.koreanHangul,
        builder: (context, state) => const KoreanHangulLearningScreen(),
      ),
      GoRoute(
        path: AppRoutes.koreanVocabulary,
        builder: (context, state) {
          // ?scope=elementary(초등 어휘) / secondary(중·고등), ?grade=12(1·2학년 어휘 바로 열기).
          final scope = KoreanVocabularyScope.parse(
            state.uri.queryParameters[KoreanVocabularyScope.queryKey],
          );
          final grade12 = state.uri.queryParameters['grade'] == '12';
          return KoreanVocabularyTreeScreen(
            scope: scope,
            initialGrade12: grade12,
            initialGrade34:
                scope == KoreanVocabularyScope.elementary && !grade12,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.childrenLearning,
        builder: (context, state) => const ChildrenLearningAnnexScreen(),
      ),
      GoRoute(
        path: AppRoutes.historyTraining,
        builder: (context, state) => const HistoryTrainingScreen(),
        routes: [
          GoRoute(
            path: 'world-class',
            builder: (context, state) => const HistoryWorldClassroomScreen(),
          ),
          GoRoute(
            path: 'world',
            builder: (context, state) =>
                const SocialIntegratedTrainingScreen(world: true),
            routes: [
              GoRoute(
                path: 'quiz',
                builder: (context, state) => SocialIntegratedQuizScreen(
                  unitId: state.uri.queryParameters['unit'] ?? '',
                  layerName: state.uri.queryParameters['layer'] ?? '',
                  homeworkMode: state.uri.queryParameters['homework'] == '1',
                  assignmentId: state.uri.queryParameters['assignmentId'],
                ),
              ),
              GoRoute(
                path: 'notes',
                builder: (context, state) => SocialIntegratedNotesScreen(
                  unitId: state.uri.queryParameters['unit'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'timeline',
            builder: (context, state) => const HistoryTimelineScreen(),
          ),
          GoRoute(
            path: 'topic',
            builder: (context, state) {
              final levelId =
                  state.uri.queryParameters['levelId'] ?? 'HST2-111-01-T';
              return HistoryTopicScreen(
                key: ValueKey(levelId),
                levelId: levelId,
              );
            },
          ),
          GoRoute(
            path: 'wrong-note',
            builder: (context, state) {
              final classroom = HistoryWrongClassroom.parse(
                state.uri.queryParameters['classroom'],
              );
              return HistoryWrongNoteScreen(
                key: ValueKey('history-wrong-note-${classroom.name}'),
                classroom: classroom,
              );
            },
          ),
          GoRoute(
            path: 'exam',
            builder: (context, state) {
              final tree = historyExamTreeFromName(
                state.uri.queryParameters['tree'],
              );
              return HistoryExamSetupScreen(
                key: ValueKey('history-exam-${tree.name}'),
                tree: tree,
              );
            },
            routes: [
              GoRoute(
                path: 'session',
                builder: (context, state) {
                  final extra = state.extra;
                  if (extra is CurriculumExamSessionArgs &&
                      extra.items.isNotEmpty) {
                    return CurriculumExamSessionScreen(args: extra);
                  }
                  if (extra is HistoryExamSessionArgs &&
                      extra.items.isNotEmpty) {
                    return HistoryExamSessionScreen(args: extra);
                  }
                  final tree = historyExamTreeFromName(
                    state.uri.queryParameters['tree'],
                  );
                  return HistoryExamSetupScreen(
                    key: ValueKey('history-exam-${tree.name}'),
                    tree: tree,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.curriculumExam,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is CurriculumExamSetupArgs) {
            return CurriculumExamSetupScreen(args: extra);
          }
          return const SizedBox.shrink();
        },
        routes: [
          GoRoute(
            path: 'session',
            builder: (context, state) {
              final extra = state.extra;
              if (extra is CurriculumExamSessionArgs &&
                  extra.items.isNotEmpty) {
                return CurriculumExamSessionScreen(args: extra);
              }
              if (extra is CurriculumExamSetupArgs) {
                return CurriculumExamSetupScreen(args: extra);
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.scienceTraining,
        builder: (context, state) => const ScienceTrainingScreen(),
        routes: [
          GoRoute(
            path: 'statements',
            builder: (context, state) => ScienceStatementScreen(
              topicId: state.uri.queryParameters['topicId'] ?? 'IS2-CD-01',
            ),
          ),
          GoRoute(
            path: 'topic',
            builder: (context, state) {
              final levelId =
                  state.uri.queryParameters['levelId'] ?? 'P-ME-C1-01-T';
              if (MechEnergyCatalog.isEyLevel(levelId)) {
                return EyTopicScreen(levelId: levelId);
              }
              return ScienceTopicScreen(levelId: levelId);
            },
          ),
          GoRoute(
            path: 'cart-lab',
            redirect: (context, state) =>
                '${AppRoutes.scienceCartLab}${state.uri.hasQuery ? '?${state.uri.query}' : ''}',
          ),
          GoRoute(
            path: 'boat-lab',
            redirect: (context, state) => AppRoutes.scienceBoatLab,
          ),
          GoRoute(
            path: 'fall-lab',
            redirect: (context, state) => AppRoutes.scienceFallLab,
          ),
          GoRoute(
            path: 'pile-lab',
            redirect: (context, state) => AppRoutes.sciencePileLab,
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.scienceLab,
        builder: (context, state) =>
            const ScienceTrainingScreen(campus: ScienceCampus.lab),
        routes: [
          GoRoute(
            path: 'cart-lab',
            builder: (context, state) {
              final paneName =
                  state.uri.queryParameters['pane'] ?? 'experiment';
              final pane = CartLabPane.values.firstWhere(
                (value) => value.name == paneName,
                orElse: () => CartLabPane.experiment,
              );
              return CartLabScreen(initialPane: pane);
            },
          ),
          GoRoute(
            path: 'boat-lab',
            builder: (context, state) => const BoatLabScreen(),
          ),
          GoRoute(
            path: 'fall-lab',
            builder: (context, state) => const FallLabScreen(),
          ),
          GoRoute(
            path: 'pile-lab',
            builder: (context, state) => const PileLabScreen(),
          ),
          GoRoute(
            path: 'gas-lab',
            builder: (context, state) => const GasLabScreen(),
          ),
          GoRoute(
            path: 'mirror-lab',
            builder: (context, state) => const OpticsLabScreen.mirrors(),
          ),
          GoRoute(
            path: 'lens-lab',
            builder: (context, state) => const OpticsLabScreen.lenses(),
          ),
          GoRoute(
            path: 'titration-lab',
            builder: (context, state) => const TitrationLabScreen(),
          ),
          GoRoute(
            path: 'redox-lab',
            builder: (context, state) => const RedoxLabScreen(),
          ),
          GoRoute(
            path: 'flame-lab',
            builder: (context, state) => const FlameLabScreen(),
          ),
          GoRoute(
            path: 'heat-lab',
            builder: (context, state) {
              final mode = state.uri.queryParameters['mode'];
              return HeatLabScreen(
                initialMode: mode == 'expand'
                    ? HeatLabMode.expand
                    : HeatLabMode.paths,
              );
            },
          ),
          GoRoute(
            path: 'pressure-lab',
            builder: (context, state) => const PressureLabScreen(),
          ),
          GoRoute(
            path: 'projectile-lab',
            builder: (context, state) => const ProjectileLabScreen(),
          ),
          GoRoute(
            path: 'electric-lab',
            builder: (context, state) {
              final mode = state.uri.queryParameters['mode'];
              return ElectricLabScreen(
                initialMode: switch (mode) {
                  'circuit' => ElectricMode.circuit,
                  'magnet' => ElectricMode.magnet,
                  _ => ElectricMode.charge,
                },
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.adminGift,
        redirect: (context, state) {
          final email = ref.read(googleAccountProvider)?.email;
          if (!AdminConfig.isAdminEmail(email)) return AppRoutes.main;
          return null;
        },
        builder: (context, state) => const AdminGiftScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminStarAnomalies,
        redirect: (context, state) {
          final email = ref.read(googleAccountProvider)?.email;
          if (!AdminConfig.isAdminEmail(email)) return AppRoutes.main;
          return null;
        },
        builder: (context, state) => const AdminStarAnomaliesScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminDeveloperInbox,
        redirect: (context, state) {
          final email = ref.read(googleAccountProvider)?.email;
          if (!AdminConfig.isAdminEmail(email)) return AppRoutes.main;
          return null;
        },
        builder: (context, state) => const DeveloperInboxScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminTtsVoices,
        redirect: (context, state) {
          final email = ref.read(googleAccountProvider)?.email;
          if (!AdminConfig.isAdminEmail(email)) return AppRoutes.main;
          return null;
        },
        builder: (context, state) => const DeveloperTtsVoicesScreen(),
      ),
      GoRoute(
        path: AppRoutes.shop,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ShopScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.aiWrongNote,
        builder: (context, state) => const AiWrongNoteListScreen(),
        routes: [
          GoRoute(
            path: 'studio',
            builder: (context, state) {
              final extra = state.extra;
              final fromExtra = extra is String && extra.isNotEmpty
                  ? extra
                  : null;
              return AiWrongNoteStudioScreen(
                recordKey: fromExtra ?? state.uri.queryParameters['key'],
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.progressFriends,
        builder: (context, state) => const ProgressFriendsScreen(),
      ),
      GoRoute(
        path: AppRoutes.learningStatus,
        builder: (context, state) => const LearningStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.guardianReport,
        builder: (context, state) => const GuardianReportScreen(),
      ),
      GoRoute(
        path: AppRoutes.duel,
        builder: (context, state) => const DuelHubScreen(),
      ),
      GoRoute(
        path: AppRoutes.duelFriends,
        builder: (context, state) => const DuelFriendHubScreen(),
      ),
      GoRoute(
        path: AppRoutes.duelOnline,
        builder: (context, state) => const DuelOnlineScreen(),
      ),
      GoRoute(
        path: AppRoutes.duelOnlineCreate,
        builder: (context, state) {
          final band = DuelOnlineBand.fromWire(state.pathParameters['band']);
          if (band == null) return const DuelOnlineScreen();
          return DuelOnlineCreateScreen(band: band);
        },
      ),
      GoRoute(
        path: AppRoutes.duelOnlineBand,
        builder: (context, state) {
          final band = DuelOnlineBand.fromWire(state.pathParameters['band']);
          if (band == null) return const DuelOnlineScreen();
          return DuelOnlineChannelScreen(band: band);
        },
      ),
      GoRoute(
        path: AppRoutes.duelCreate,
        builder: (context, state) => const DuelCreateScreen(),
      ),
      GoRoute(
        path: AppRoutes.duelLobby,
        builder: (context, state) =>
            DuelLobbyScreen(roomId: state.pathParameters['roomId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.duelPlay,
        builder: (context, state) =>
            DuelPlayScreen(roomId: state.pathParameters['roomId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.duelResult,
        builder: (context, state) =>
            DuelResultScreen(roomId: state.pathParameters['roomId'] ?? ''),
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        body: Center(
          child: Text(
            l10n?.errorPageNotFound(state.uri.toString()) ??
                'Page not found: ${state.uri}',
          ),
        ),
      );
    },
  );
});
