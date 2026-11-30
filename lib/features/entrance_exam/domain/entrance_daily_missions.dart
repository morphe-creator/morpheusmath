import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';

/// 로비 미션함·학습 허브에 올릴 오늘 첫 미션 한 줄.
class EntranceDailyMissionItem {
  const EntranceDailyMissionItem({
    required this.subject,
    required this.firstMissionLevelId,
    required this.titleKo,
    required this.score,
  });

  final EntranceSubject subject;
  final String? firstMissionLevelId;
  final String titleKo;
  final int score;
}

/// 진단 완료 과목만 미션에 넣고, 진단 전 과목은 「진단 보러 가기」로 남긴다.
class EntranceDailyMissionBoard {
  const EntranceDailyMissionBoard({
    required this.unlocked,
    required this.pendingDiagnosis,
  });

  /// 이미 진단을 끝낸 과목. [firstMissionLevelId]를 첫 미션으로 쓴다.
  final List<EntranceDailyMissionItem> unlocked;

  /// 로비에 「진단 보러 가기」를 띄울 과목(선택 과목 제외).
  final List<EntranceSubject> pendingDiagnosis;

  bool get hasUnlocked => unlocked.isNotEmpty;
}

EntranceDailyMissionBoard entranceDailyMissionBoard({
  required EntranceExamState state,
  EntranceBand? band,
}) {
  final unlocked = <EntranceDailyMissionItem>[
    for (final subject in state.unlockedDailySubjects)
      EntranceDailyMissionItem(
        subject: subject,
        firstMissionLevelId: state.firstMissionLevelIdOf(subject),
        titleKo: _missionTitle(state, subject),
        score: state.statusOf(subject).result?.score ?? 0,
      ),
  ];
  final pending = band == null
      ? const <EntranceSubject>[]
      : state.pendingDiagnosisSubjects(band);
  return EntranceDailyMissionBoard(
    unlocked: unlocked,
    pendingDiagnosis: pending,
  );
}

String _missionTitle(EntranceExamState state, EntranceSubject subject) {
  final result = state.statusOf(subject).result;
  final id = result?.firstMissionLevelId;
  if (id != null && id.isNotEmpty) {
    final weak = result!.weakItemScores.where((w) => w.levelId == id);
    if (weak.isNotEmpty) {
      final w = weak.first;
      if (w.titleKo.isNotEmpty) return w.titleKo;
      if (w.laneTitle.isNotEmpty) return w.laneTitle;
    }
    for (final item in result.itemScores) {
      if (item.levelId == id && item.titleKo.isNotEmpty) return item.titleKo;
    }
    return id;
  }
  return '${subject.labelKo} 첫 미션';
}
