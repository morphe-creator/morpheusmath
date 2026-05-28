import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/intro/presentation/intro_screen.dart';
import 'package:morpheusmath/features/language/presentation/language_selection_screen.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/math_training_screen.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/quiz_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/result/quiz_result_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_study_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/word_training_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

abstract final class AppRoutes {
  static const language = '/language';
  static const intro = '/intro';
  static const main = '/main';
  static const mathTraining = '/math-training';
  static const mathQuiz = '/math-training/quiz';
  static const mathResult = '/math-training/result';
  static const wordTraining = '/word-training';
  static const wordQuiz = '/word-training/quiz';
  static const wordStudy = '/word-training/study';
}

final routerProvider = Provider<GoRouter>((ref) {
  final settings = ref.watch(settingsRepositoryProvider);

  return GoRouter(
    initialLocation: settings.isLanguageSelected
        ? AppRoutes.intro
        : AppRoutes.language,
    routes: [
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageSelectionScreen(),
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
        path: AppRoutes.mathTraining,
        builder: (context, state) => const MathTrainingScreen(),
        routes: [
          GoRoute(
            path: 'quiz',
            builder: (context, state) {
              final isWrongPool =
                  state.uri.queryParameters['mode'] == 'wrong';
              final levelId = state.uri.queryParameters['levelId'] ?? 'add_01';
              final count =
                  int.tryParse(state.uri.queryParameters['count'] ?? '20') ??
                  20;
              final isRetry = state.uri.queryParameters['retry'] == '1';
              final extra = state.extra;
              return QuizScreen(
                levelId: isWrongPool ? 'wrong_pool' : levelId,
                problemCount: count,
                retryProblems:
                    extra is List<MathProblem> ? extra : null,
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
                  body: Center(
                    child: Text(l10n?.noResult ?? 'No result'),
                  ),
                );
              }
              return QuizResultScreen(result: extra);
            },
          ),
        ],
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
              final isWrongPool =
                  state.uri.queryParameters['mode'] == 'wrong';
              return WordQuizScreen(
                themeId: themeId,
                count: count,
                isWrongPoolMode: isWrongPool,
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
              return WordStudyScreen(
                themeId: themeId,
                count: count,
              );
            },
          ),
        ],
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
