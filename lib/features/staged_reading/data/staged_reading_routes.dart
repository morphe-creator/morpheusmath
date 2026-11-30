/// 단계별 훈련 경로. 분야(field) 키를 항상 포함한다.
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';

abstract final class StagedReadingRoutes {
  static const root = '/nonfiction-training/staged';
  static const trackQuery = 'track';

  static StagedReadingTrack? trackOf(GoRouterState state) =>
      StagedReadingTrack.tryParse(state.uri.queryParameters[trackQuery]);

  static StagedReadingTrack? trackOfContext(BuildContext context) =>
      trackOf(GoRouterState.of(context));

  static String _withTrack(String path, StagedReadingTrack? track) {
    if (track == null) return path;
    return '$path?$trackQuery=${track.id}';
  }

  static String rootOf({StagedReadingTrack? track}) => _withTrack(root, track);

  /// 학년군에 맞는 단계 선택 트리를 연다. 특정 첫 단계로 강제하지 않는다.
  static String trainingOf({
    String field = 'philosophy',
    required StagedReadingTrack track,
  }) => fieldOf(field, track: track);

  static String fieldOf(String field, {StagedReadingTrack? track}) =>
      _withTrack('$root/$field', track);

  static String stageOf(String field, int stage, {StagedReadingTrack? track}) =>
      _withTrack('$root/$field/stage/$stage', track);

  static String unitOf(
    String field,
    String unitId, {
    StagedReadingTrack? track,
  }) => _withTrack('$root/$field/unit/$unitId', track);

  static String quizOf(
    String field,
    String unitId, {
    StagedReadingTrack? track,
  }) => _withTrack('${unitOf(field, unitId)}/quiz', track);

  static String writingOf(
    String field,
    String unitId, {
    StagedReadingTrack? track,
  }) => _withTrack('${unitOf(field, unitId)}/writing', track);

  static String todayOf(String field, {StagedReadingTrack? track}) =>
      _withTrack('$root/$field/today', track);

  static String stageDiagnosticOf(
    String field,
    int completedStage, {
    StagedReadingTrack? track,
  }) => _withTrack('$root/$field/stage-diagnostic/$completedStage', track);
}
