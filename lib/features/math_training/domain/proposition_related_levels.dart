/// 명제(H-PROP) 개념·해설에서 연결하는 계산 선수 단원.
///
/// Word 「계산 도움」과 같은 역할. 스킬트리 해금을 바꾸지 않고
/// 개념 화면만 열어 보여 준다.
class PropositionRelatedLevel {
  const PropositionRelatedLevel({
    required this.levelId,
    required this.shortLabel,
    required this.hint,
  });

  final String levelId;

  /// 칩에 보이는 짧은 이름 (휴대폰 폭 고려).
  final String shortLabel;

  /// 툴팁·시트 제목용 한 줄.
  final String hint;
}

class PropositionRelatedLevels {
  PropositionRelatedLevels._();

  static const eq05 = PropositionRelatedLevel(
    levelId: 'H-EQ-05',
    shortLabel: '이차부등식',
    hint: '인수분해·부호로 범위 나누기',
  );
  static const eq06 = PropositionRelatedLevel(
    levelId: 'H-EQ-06',
    shortLabel: '절댓값부등식',
    hint: '|x−a|<k / >k 안쪽·바깥',
  );
  static const mIneq18 = PropositionRelatedLevel(
    levelId: 'M-INEQ-18',
    shortLabel: '절댓값부등식(중)',
    hint: '중등 절댓값 부등식 기초',
  );
  static const mEq18 = PropositionRelatedLevel(
    levelId: 'M-EQ-18',
    shortLabel: '절댓값방정식',
    hint: '|ax+b|=c 두 경우로 나누기',
  );

  /// 개념·오답 화면에 칩을 둘 명제 레벨.
  static const targetPropIds = <String>{
    'H-PROP-02',
    'H-PROP-05',
    'H-PROP-06',
    'H-PROP-08',
    'H-PROP-09',
  };

  static List<PropositionRelatedLevel> forPropLevel(String levelId) {
    switch (levelId) {
      case 'H-PROP-02':
        return const [eq05, eq06, mIneq18];
      case 'H-PROP-05':
        return const [eq05, eq06, mEq18, mIneq18];
      case 'H-PROP-06':
        return const [eq05, eq06, mIneq18];
      case 'H-PROP-08':
        return const [eq05, eq06];
      case 'H-PROP-09':
        return const [eq05, eq06, mEq18, mIneq18];
      default:
        return const [];
    }
  }

  static bool showsChips(String levelId) => forPropLevel(levelId).isNotEmpty;

  /// 바로가기 대상 ID가 앱에 실제로 있어야 하는 목록.
  static const List<String> allTargetIds = [
    'H-EQ-05',
    'H-EQ-06',
    'M-INEQ-18',
    'M-EQ-18',
  ];
}
