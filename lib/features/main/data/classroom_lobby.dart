import 'package:morpheusmath/features/main/data/classroom_teachers.dart';

/// 교실 문과 ‘로비로’ 나가기가 같은 층을 보게 한다.
///
/// 1층: 국어학습실 · 수학교실 · 영어교실 (`/main`)
/// 2층: 과학학습실 · 역사학습실 · 사회학습실 (`/lobby/floor2`)
///
/// 경로 문자열은 [AppRoutes] 와 같아야 한다. 라우터를 import 하지 않아
/// `app_router` ↔ 교실 화면 순환을 막는다.
abstract final class ClassroomLobby {
  static const floor1Route = '/main';
  static const floor2Route = '/lobby/floor2';

  static String routeFor(ClassroomSubject subject) => switch (subject) {
        ClassroomSubject.science ||
        ClassroomSubject.history ||
        ClassroomSubject.social =>
          floor2Route,
        ClassroomSubject.math ||
        ClassroomSubject.english ||
        ClassroomSubject.korean =>
          floor1Route,
  };
}
