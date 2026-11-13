import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/ai_request_progress_dialog.dart';

/// AI 요청 진행 중 부족 항목 표시용.
class AiRequestGap {
  const AiRequestGap({
    required this.label,
    required this.current,
    required this.target,
  });

  final String label;
  final int current;
  final int target;

  int get remaining => (target - current).clamp(0, target);
  bool get isSatisfied => current >= target;
  double get progress => target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}

/// 진행 팝업에 표시할 스냅샷.
class AiRequestProgressSnapshot {
  const AiRequestProgressSnapshot({
    required this.taskTitle,
    required this.attempt,
    required this.maxAttempts,
    required this.statusMessage,
    required this.gaps,
    this.isRunning = true,
    this.isComplete = false,
    this.isFailed = false,
    this.errorMessage,
  });

  final String taskTitle;
  final int attempt;
  final int maxAttempts;
  final String statusMessage;
  final List<AiRequestGap> gaps;
  final bool isRunning;
  final bool isComplete;
  final bool isFailed;
  final String? errorMessage;

  factory AiRequestProgressSnapshot.initial(String taskTitle, int maxAttempts) {
    return AiRequestProgressSnapshot(
      taskTitle: taskTitle,
      attempt: 0,
      maxAttempts: maxAttempts,
      statusMessage: 'AI 분석 준비 중...',
      gaps: const [],
    );
  }

  AiRequestProgressSnapshot copyWith({
    int? attempt,
    String? statusMessage,
    List<AiRequestGap>? gaps,
    bool? isRunning,
    bool? isComplete,
    bool? isFailed,
    String? errorMessage,
  }) {
    return AiRequestProgressSnapshot(
      taskTitle: taskTitle,
      attempt: attempt ?? this.attempt,
      maxAttempts: maxAttempts,
      statusMessage: statusMessage ?? this.statusMessage,
      gaps: gaps ?? this.gaps,
      isRunning: isRunning ?? this.isRunning,
      isComplete: isComplete ?? this.isComplete,
      isFailed: isFailed ?? this.isFailed,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// 한 번의 AI 시도 결과.
class AiRequestStepResult<T> {
  const AiRequestStepResult({
    required this.value,
    required this.isComplete,
    required this.shouldRetry,
    required this.gaps,
    required this.statusMessage,
  });

  final T value;
  final bool isComplete;
  final bool shouldRetry;
  final List<AiRequestGap> gaps;
  final String statusMessage;
}

/// 단일 AI 시도 콜백 컨텍스트.
class AiRequestStepContext {
  const AiRequestStepContext({
    required this.attempt,
    required this.maxAttempts,
    required this.report,
  });

  final int attempt;
  final int maxAttempts;
  final void Function(AiRequestProgressSnapshot snapshot) report;
}

/// AI 요청을 최대 [maxAttempts]회 재시도하며 진행 팝업을 표시합니다.
class AiRequestRunner {
  AiRequestRunner._();

  static const defaultMaxAttempts = 5;

  static Future<T?> runWithProgress<T>({
    required BuildContext context,
    required String taskTitle,
    int maxAttempts = defaultMaxAttempts,
    Color accentColor = const Color(0xFF81C784),
    bool showProgress = true,
    required Future<AiRequestStepResult<T>> Function(AiRequestStepContext step) onStep,
  }) async {
    final notifier = ValueNotifier(
      AiRequestProgressSnapshot.initial(taskTitle, maxAttempts),
    );

    if (!context.mounted) {
      throw StateError('화면이 더 이상 유효하지 않습니다.');
    }

    if (showProgress) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AiRequestProgressDialog(
          notifier: notifier,
          accentColor: accentColor,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }

    T? lastValue;
    Object? lastError;

    try {
      for (var attempt = 1; attempt <= maxAttempts; attempt++) {
        notifier.value = notifier.value.copyWith(
          attempt: attempt,
          isRunning: true,
          isComplete: false,
          isFailed: false,
          errorMessage: null,
          statusMessage: attempt == 1
              ? 'AI 분석 중...'
              : '$attempt차 재분석 — 부족한 항목 보충 중...',
        );

        try {
          final result = await onStep(
            AiRequestStepContext(
              attempt: attempt,
              maxAttempts: maxAttempts,
              report: (snap) => notifier.value = snap,
            ),
          );

          lastValue = result.value;
          notifier.value = notifier.value.copyWith(
            attempt: attempt,
            statusMessage: result.statusMessage,
            gaps: result.gaps,
            isComplete: result.isComplete,
            isRunning: !result.isComplete,
          );

          if (result.isComplete || !result.shouldRetry) break;
        } catch (e) {
          lastError = e;
          if (attempt >= maxAttempts) rethrow;
          notifier.value = notifier.value.copyWith(
            attempt: attempt,
            statusMessage: '$attempt차 실패 — ${attempt + 1}차 재시도 예정...',
            isRunning: true,
          );
          await Future<void>.delayed(const Duration(milliseconds: 900));
        }
      }

      notifier.value = notifier.value.copyWith(
        isComplete: true,
        isRunning: false,
        statusMessage: notifier.value.statusMessage.contains('실패')
            ? '완료 (일부 항목 보충됨)'
            : notifier.value.statusMessage,
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));

      if (showProgress && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (lastValue == null && lastError != null) {
        Error.throwWithStackTrace(lastError, StackTrace.current);
      }
      return lastValue;
    } catch (e) {
      notifier.value = notifier.value.copyWith(
        isRunning: false,
        isFailed: true,
        isComplete: false,
        errorMessage: e.toString(),
        statusMessage: 'AI 분석 실패',
      );
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (showProgress && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      rethrow;
    } finally {
      notifier.dispose();
    }
  }
}