import 'package:morpheusmath/features/history/data/history_world_catalog.dart';

/// 세계사 교실에 늘어놓는 과정 한 줄.
///
/// 고등 세계사 본편이 생기면 이 목록에 항목을 추가하거나,
/// 이미 있는 고등 항목에 [route]만 채우면 된다.
class HistoryWorldClassroomCourse {
  const HistoryWorldClassroomCourse({
    required this.id,
    required this.titleKo,
    required this.subtitleKo,
    this.route,
    this.comingSoonLabel = '준비 중',
  });

  /// 안정적인 아이디. 위젯 키와 이후 진도 연결에 쓴다.
  final String id;

  final String titleKo;
  final String subtitleKo;

  /// 학습 지도 경로. 비어 있으면 아직 준비 중이다.
  /// 중등 경로는 [AppRoutes.historyWorld]와 같은 `/history-training/world`.
  final String? route;

  final String comingSoonLabel;

  bool get isAvailable => route != null && route!.isNotEmpty;
}

/// 교실 화면 제목.
const historyWorldClassroomTitleKo = '세계사 교실';

const historyWorldClassroomSubtitleKo = '중등·고등 세계사 과정을 고릅니다.';

/// 세계사 교실 과정 목록. 순서가 화면 순서이다.
const historyWorldClassroomCourses = <HistoryWorldClassroomCourse>[
  HistoryWorldClassroomCourse(
    id: 'middle',
    titleKo: historyWorldLabelKo,
    subtitleKo: '2022 개정 중학교 역사① 세계사',
    route: '/history-training/world',
  ),
  HistoryWorldClassroomCourse(
    id: 'high',
    titleKo: '고등 세계사',
    subtitleKo: '고등학교 세계사 과정',
  ),
];
