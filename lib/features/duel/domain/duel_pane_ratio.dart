import 'package:morpheusmath/features/social/domain/homework_models.dart';

/// 대결 객관식(왼쪽 발문, 오른쪽 보기) 칸의 가로 비율.
abstract final class DuelPaneRatio {
  /// (발문 flex, 보기 flex). 역사는 보기가 발문보다 길어 2:3으로 보기 칸을 넓힌다.
  /// 다른 과목은 예전 그대로 11:10.
  static (int, int) questionChoices(HomeworkSubject subject) =>
      subject == HomeworkSubject.history ? (2, 3) : (11, 10);
}
