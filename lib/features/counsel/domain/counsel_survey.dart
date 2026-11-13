/// 상담신청서 설문. 1단계 주제 → 2~3단계 흔한 상황 → 마지막에 직접 작성.
enum CounselTopic { friends, family, school, other }

class CounselSurveyChoice {
  const CounselSurveyChoice({
    required this.id,
    required this.label,
    this.children = const [],
  });

  final String id;
  final String label;
  final List<CounselSurveyChoice> children;

  bool get isLeaf => children.isEmpty;
}

abstract final class CounselSurvey {
  static const topics = <CounselSurveyChoice>[
    CounselSurveyChoice(
      id: 'friends',
      label: '친구',
      children: [
        CounselSurveyChoice(
          id: 'friends.awkward',
          label: '사이가 어색해졌어요',
          children: [
            CounselSurveyChoice(id: 'friends.awkward.quiet', label: '요즘 말을 덜 하게 됐어요'),
            CounselSurveyChoice(id: 'friends.awkward.timing', label: '같이 있을 타이밍을 모르겠어요'),
            CounselSurveyChoice(id: 'friends.awkward.othergroup', label: '다른 친구들하고만 있는 것 같아요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'friends.fight',
          label: '다툼이나 오해가 있었어요',
          children: [
            CounselSurveyChoice(id: 'friends.fight.words', label: '말 때문에 상처가 됐어요'),
            CounselSurveyChoice(id: 'friends.fight.secret', label: '비밀이 새나간 것 같아요'),
            CounselSurveyChoice(id: 'friends.fight.sorry', label: '먼저 말하기가 어려워요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'friends.alone',
          label: '혼자인 느낌이 들어요',
          children: [
            CounselSurveyChoice(id: 'friends.alone.lunch', label: '점심·쉬는 시간이 허전해요'),
            CounselSurveyChoice(id: 'friends.alone.new', label: '새 친구를 사귀기가 어려워요'),
            CounselSurveyChoice(id: 'friends.alone.leftout', label: '모임에 끼지 못한 것 같아요'),
          ],
        ),
      ],
    ),
    CounselSurveyChoice(
      id: 'family',
      label: '가족',
      children: [
        CounselSurveyChoice(
          id: 'family.nag',
          label: '잔소리나 기대가 부담돼요',
          children: [
            CounselSurveyChoice(id: 'family.nag.score', label: '성적 이야기를 자주 들어요'),
            CounselSurveyChoice(id: 'family.nag.compare', label: '다른 사람과 비교되는 느낌이에요'),
            CounselSurveyChoice(id: 'family.nag.future', label: '장래 이야기가 무거워요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'family.talk',
          label: '말하기가 어려워요',
          children: [
            CounselSurveyChoice(id: 'family.talk.busy', label: '이야기할 시간이 잘 안 맞아요'),
            CounselSurveyChoice(id: 'family.talk.mood', label: '분위기 때문에 말을 아껴요'),
            CounselSurveyChoice(id: 'family.talk.notheard', label: '내 말이 잘 안 닿는 느낌이에요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'family.space',
          label: '집에서의 마음이 복잡해요',
          children: [
            CounselSurveyChoice(id: 'family.space.quiet', label: '집에 있으면 숨고 싶어요'),
            CounselSurveyChoice(id: 'family.space.fight', label: '식구들 사이가 날카로워요'),
            CounselSurveyChoice(id: 'family.space.miss', label: '보고 싶은 사람이 있어요'),
          ],
        ),
      ],
    ),
    CounselSurveyChoice(
      id: 'school',
      label: '학교',
      children: [
        CounselSurveyChoice(
          id: 'school.grade',
          label: '공부가 마음에 안 들어요',
          children: [
            CounselSurveyChoice(id: 'school.grade.drop', label: '성적이 떨어진 것 같아요'),
            CounselSurveyChoice(id: 'school.grade.hard', label: '수업을 따라가기가 버거워요'),
            CounselSurveyChoice(id: 'school.grade.worry', label: '시험이 벌써 걱정돼요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'school.life',
          label: '학교생활이 불편해요',
          children: [
            CounselSurveyChoice(id: 'school.life.teacher', label: '선생님과 어색해요'),
            CounselSurveyChoice(id: 'school.life.rule', label: '규칙이나 분위기가 답답해요'),
            CounselSurveyChoice(id: 'school.life.tired', label: '하루가 끝나면 너무 지쳐요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'school.club',
          label: '자리·관계가 흔들려요',
          children: [
            CounselSurveyChoice(id: 'school.club.seat', label: '반에서 내 자리가 애매해요'),
            CounselSurveyChoice(id: 'school.club.group', label: '모둠 활동이 힘들어요'),
            CounselSurveyChoice(id: 'school.club.present', label: '발표나 앞에 서는 일이 싫어요'),
          ],
        ),
      ],
    ),
    CounselSurveyChoice(
      id: 'other',
      label: '기타',
      children: [
        CounselSurveyChoice(
          id: 'other.mood',
          label: '마음이 복잡해요',
          children: [
            CounselSurveyChoice(id: 'other.mood.fog', label: '이유를 잘 모르겠어요'),
            CounselSurveyChoice(id: 'other.mood.small', label: '작은 일에도 오래 남아요'),
            CounselSurveyChoice(id: 'other.mood.ok', label: '괜찮은데 가끔 울컥해요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'other.habit',
          label: '생활 리듬이 흔들려요',
          children: [
            CounselSurveyChoice(id: 'other.habit.sleep', label: '잠이 잘 안 와요'),
            CounselSurveyChoice(id: 'other.habit.phone', label: '폰을 오래 보게 돼요'),
            CounselSurveyChoice(id: 'other.habit.plan', label: '할 일을 미루게 돼요'),
          ],
        ),
        CounselSurveyChoice(
          id: 'other.talk',
          label: '그냥 이야기하고 싶어요',
          children: [
            CounselSurveyChoice(id: 'other.talk.listen', label: '들어 주는 사람이 필요해요'),
            CounselSurveyChoice(id: 'other.talk.cheer', label: '응원이 필요해요'),
            CounselSurveyChoice(id: 'other.talk.sort', label: '생각을 정리하고 싶어요'),
          ],
        ),
      ],
    ),
  ];

  static CounselSurveyChoice? find(String id, [List<CounselSurveyChoice>? pool]) {
    final list = pool ?? topics;
    for (final c in list) {
      if (c.id == id) return c;
      final nested = find(id, c.children);
      if (nested != null) return nested;
    }
    return null;
  }

}
