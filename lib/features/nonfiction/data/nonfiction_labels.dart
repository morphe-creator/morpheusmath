/// 학생에게 보이는 고등 비문학·공유 이용권 이름.
/// 코드 ID·라우트·진도 키는 바꾸지 않는다.
abstract final class NonfictionLabels {
  static const highSchoolTraining = '고등 비문학 훈련소';

  static const treePass = '비문학 학습 자유이용권';

  static const treePassUsing = '비문학 학습 자유이용권을 이용 중이에요.';

  static const treePassEffect =
      '고등 비문학의 별도 실전문제를 열 수 있어요. 고등 비문학과 초등·중등독해 훈련소에서 문제를 풀 때 하늘별이 차감되지 않아요.';

  static const treePassOpened = '비문학 학습 자유이용권을 열었어요. 문제를 이용할 때 하늘별이 차감되지 않습니다.';

  static String treePassOffer(int cost) =>
      '만능별 $cost개로 비문학 학습 자유이용권을 엽니다.\n$treePassEffect';

  static String shareUnit(String title) => '모페스쿨 고등 비문학 훈련소 $title';
}
