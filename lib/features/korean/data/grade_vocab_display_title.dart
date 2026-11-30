/// 1·2학년 어휘와 3·4학년 어휘에서 이름이 같은 주제.
/// 자료 제목은 그대로 두고, 목록에만 학년을 붙여 구별한다.
const sharedGradeVocabTitles = {
  '맛있는 음식',
  '우리 몸',
  '신나는 놀이',
  '사람과 사이',
};

String annexGrade12VocabDisplayTitle(String title) =>
    sharedGradeVocabTitles.contains(title) ? '1·2 · $title' : title;

String grade34VocabDisplayTitle(String title) =>
    sharedGradeVocabTitles.contains(title) ? '3·4 · $title' : title;
