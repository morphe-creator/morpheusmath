enum ClassroomSubject { math, english, science, korean, history, social }

/// Standing podium teachers (not 아빠냥). Story/cast sprites stay in [SchoolCast].
class ClassroomTeacher {
  const ClassroomTeacher({
    required this.subject,
    required this.koName,
    required this.romanName,
    required this.spriteAsset,
    required this.look,
    required this.manner,
    required this.announceFollow,
    required this.tapLines,
  });

  final ClassroomSubject subject;
  final String koName;
  final String romanName;
  final String spriteAsset;
  final String look;
  final String manner;
  final String announceFollow;
  final List<String> tapLines;

  String announceLesson(String name) =>
      '오늘의 공부할 내용은 $name입니다. $announceFollow';

  static ClassroomTeacher of(ClassroomSubject subject) => switch (subject) {
        ClassroomSubject.math => math,
        ClassroomSubject.english => english,
        ClassroomSubject.science => science,
        ClassroomSubject.korean => korean,
        ClassroomSubject.history => history,
        ClassroomSubject.social => social,
      };

  /// Math 루엔 (Ruehn)
  static const math = ClassroomTeacher(
    subject: ClassroomSubject.math,
    koName: '루엔',
    romanName: 'Ruehn',
    spriteAsset: 'assets/image/teachers/teacher_math.webp',
    look: 'silver-ash hair, navy blazer, no hat',
    manner: '차분하고 자상, 존댓말. 실수를 나무라지 않고 다시 보게 한다.',
    announceFollow: '천천히 따라오시면 됩니다.',
    tapLines: [
      '숫자는 거짓말하지 않습니다.',
      '막히면 한 줄만 다시 읽어 볼까요?',
    ],
  );

  /// English 이반 (Ivan)
  static const english = ClassroomTeacher(
    subject: ClassroomSubject.english,
    koName: '이반',
    romanName: 'Ivan',
    spriteAsset: 'assets/image/teachers/teacher_english.webp',
    look: 'chestnut + wine streak, burgundy scholar, no hat',
    manner: '나긋하고 이야기꾼, 존댓말. 문장을 이야기로 읽게 한다.',
    announceFollow: '한 문장이 한 이야기입니다.',
    tapLines: [
      '단어를 외우기 전에, 누가 무슨 일을 하는지부터요.',
      '그 문장, 조금만 더 천천히 읽어 볼까요?',
    ],
  );

  /// Science 카엘 (Kael)
  static const science = ClassroomTeacher(
    subject: ClassroomSubject.science,
    koName: '카엘',
    romanName: 'Kael',
    spriteAsset: 'assets/image/teachers/teacher_science.webp',
    look: 'copper hair, glasses, teal lab coat, no hat',
    manner: '들뜨고 친절, 존댓말. 왜?를 먼저 묻는다.',
    announceFollow: '왜 그런지부터 같이 볼까요?',
    tapLines: [
      '같은 부피에서 질량이 밀도입니다.',
      '실험은 틀려도 됩니다. 전제만 잊지 마세요.',
    ],
  );

  /// Korean 하린 (Harin)
  static const korean = ClassroomTeacher(
    subject: ClassroomSubject.korean,
    koName: '하린',
    romanName: 'Harin',
    spriteAsset: 'assets/image/teachers/teacher_korean.webp',
    look: 'dark bun, glasses, ink-navy jacket, no animal ears',
    manner: '차분하고 또박또박, 존댓말. 문장을 소리 내어 읽게 한다.',
    announceFollow: '소리 내어 한 줄씩 가 봅시다.',
    tapLines: [
      '말이 먼저이고, 규칙은 그 말을 적는 약속입니다.',
      '예문을 소리 내어 읽으면 품사가 먼저 보입니다.',
    ],
  );

  /// History 도하 (Doha)
  static const history = ClassroomTeacher(
    subject: ClassroomSubject.history,
    koName: '도하',
    romanName: 'Doha',
    spriteAsset: 'assets/image/teachers/teacher_history.webp',
    look: 'dark bun, glasses, olive cardigan, wooden pointer, no animal ears',
    manner: '차분하고 존댓말. 연표의 앞뒤를 손가락으로 짚는다.',
    announceFollow: '앞과 뒤를 같이 보겠습니다.',
    tapLines: [
      '언제인지를 먼저 고정하면, 왜인지는 그다음에 열립니다.',
      '유물 하나가 한 시대의 생활입니다. 이름부터 맞추고 갑니다.',
    ],
  );

  /// Social 통합사회 담당 교사. 초기에는 기존 교실 디자인으로 미리보기한다.
  static const social = ClassroomTeacher(
    subject: ClassroomSubject.social,
    koName: '도하',
    romanName: 'Doha',
    spriteAsset: 'assets/image/teachers/teacher_history.webp',
    look: 'dark bun, glasses, olive cardigan, wooden pointer, no animal ears',
    manner: '차분하고 연결을 잘 짚어 주는 존댓말. 자료와 개념의 관계를 함께 찾는다.',
    announceFollow: '자료를 읽고 개념을 차근차근 연결해 보겠습니다.',
    tapLines: [
      '한 자료 안에서도 원인과 결과를 나누어 볼 수 있습니다.',
      '국제 사회의 여러 주체가 어떤 역할을 하는지 함께 찾아볼까요?',
    ],
  );
}

/// 루엔's grade lines (존댓말). Used instead of 아빠냥 on math session results.
List<String> ruehnMathResultLines(String grade) {
  return switch (grade.toUpperCase()) {
    'S' => [
        '훌륭합니다. 오늘의 흐름이 아주 좋아요.',
        '이 페이스라면 다음 단원도 든든합니다.',
      ],
    'A' => [
        '잘했어요. 조금만 더 다듬으면 S에 닿습니다.',
        '실수가 적었어요. 이 감각을 기억해 두세요.',
      ],
    'B' => [
        '괜찮습니다. 틀린 곳만 다시 보면 됩니다.',
        '오늘은 여기까지도 충분히 잘한 겁니다.',
      ],
    _ => [
        '결과가 아쉽다고 스스로를 탓하진 말아요.',
        '천천히 다시 가면, 분명 열립니다.',
      ],
  };
}
