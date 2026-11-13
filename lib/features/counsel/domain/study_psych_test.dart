import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';

/// 학습 마음 테스트. 의료 진단이 아니라 서포터 매칭용.
class StudyPsychChoice {
  const StudyPsychChoice({required this.label, required this.characterId});

  final String label;
  final CounselCharacterId characterId;
}

class StudyPsychQuestion {
  const StudyPsychQuestion({required this.prompt, required this.choices});

  final String prompt;
  final List<StudyPsychChoice> choices;
}

class StudyPsychResult {
  const StudyPsychResult({
    required this.winner,
    required this.scores,
    required this.answers,
  });

  final CounselCharacterId winner;
  final Map<CounselCharacterId, int> scores;
  final List<int> answers;

  CounselCharacter get character => CounselCharacter.of(winner);
}

abstract final class StudyPsychTest {
  static const disclaimer =
      '이 검사는 학습 습관을 알아보는 학교 상담 콘텐츠입니다. 의료·심리 진단이 아닙니다.';

  static const questions = <StudyPsychQuestion>[
    StudyPsychQuestion(
      prompt: '문제가 안 풀릴 때 나는',
      choices: [
        StudyPsychChoice(label: '잠깐 쉬고 마음부터 가라앉힌다', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '할 일을 쪼개서 다시 짠다', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '어디서 막혔는지 식을 되짚는다', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '쉬운 문제부터 다시 속도를 낸다', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '점수가 기대보다 낮으면',
      choices: [
        StudyPsychChoice(label: '괜찮아, 오늘은 여기까지라고 스스로를 달랜다', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '틀린 유형을 표로 정리한다', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '해설을 읽고 원인을 한 줄 적는다', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '바로 한 세트 더 푼다', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '공부 친구가 있으면 좋은 점은',
      choices: [
        StudyPsychChoice(label: '혼자가 아니라서 안심이 된다', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '일정 관리가 된다', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '설명을 들을 수 있다', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '같이 하니까 안 지루하다', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '시험 전날 밤에 나는',
      choices: [
        StudyPsychChoice(label: '조급해지지 않게 호흡을 고른다', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '내일 순서표를 점검한다', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '핵심만 다시 연결해 본다', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '가벼운 문제로 감을 살린다', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '내가 제일 힘든 순간은',
      choices: [
        StudyPsychChoice(label: '혼자라는 느낌이 들 때', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '뭐부터 할지 모를 때', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '왜 틀린지 모를 때', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '의욕이 바닥날 때', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '서포터에게 제일 듣고 싶은 말은',
      choices: [
        StudyPsychChoice(label: '천천히 가도 돼', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '오늘은 이것만 하자', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '이 부분이 이렇게 연결된 거야', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '한 판만 더 해보자', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '오답노트를 쓴다면',
      choices: [
        StudyPsychChoice(label: '힘들었던 마음도 한 줄 적는다', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '날짜·단원·다시 볼 날을 적는다', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '틀린 이유와 바른 풀이를 적는다', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '짧게 적고 바로 비슷한 문제를 푼다', characterId: CounselCharacterId.haon),
      ],
    ),
    StudyPsychQuestion(
      prompt: '주말 공부 스타일은',
      choices: [
        StudyPsychChoice(label: '무리하지 않는 짧은 집중', characterId: CounselCharacterId.mir),
        StudyPsychChoice(label: '시간표를 먼저 그린다', characterId: CounselCharacterId.sora),
        StudyPsychChoice(label: '막힌 개념 하나를 끝까지', characterId: CounselCharacterId.rian),
        StudyPsychChoice(label: '게임처럼 세트를 깨 나간다', characterId: CounselCharacterId.haon),
      ],
    ),
  ];

  static const _tieOrder = [
    CounselCharacterId.mir,
    CounselCharacterId.sora,
    CounselCharacterId.rian,
    CounselCharacterId.haon,
  ];

  static StudyPsychResult score(List<int> answers) {
    assert(answers.length == questions.length);
    final scores = {
      for (final id in _tieOrder) id: 0,
    };
    for (var i = 0; i < answers.length; i++) {
      final choiceIndex = answers[i];
      final choices = questions[i].choices;
      final id = choices[choiceIndex.clamp(0, choices.length - 1)].characterId;
      scores[id] = (scores[id] ?? 0) + 1;
    }
    var winner = _tieOrder.first;
    var best = -1;
    for (final id in _tieOrder) {
      final n = scores[id] ?? 0;
      if (n > best) {
        best = n;
        winner = id;
      }
    }
    return StudyPsychResult(winner: winner, scores: scores, answers: answers);
  }

  static String readingFor(CounselCharacterId id) => switch (id) {
        CounselCharacterId.mir =>
          '너는 마음이 먼저 풀려야 머리가 열리는 타입이야. '
              '점수가 낮아도 네가 게으른 게 아니야. 숨 고르고, 작은 성공부터 모으면 돼. '
              '미르는 옆에 앉아 천천히 같이 갈게.',
        CounselCharacterId.sora =>
          '너는 길이 보이면 가는 타입이야. 막히는 건 실력이 없어서가 아니라 '
              '한 번에 너무 많은 걸 올려 둬서일 때가 많아. '
              '오늘은 세 가지만. 소라가 순서를 적어 줄게.',
        CounselCharacterId.rian =>
          '너는 이유를 알면 다시 서는 타입이야. 틀린 문제를 덮지 말고 '
              '어디서 끊겼는지만 찾자. 연결이 보이면 다음은 짧아져. '
              '리안이 같이 되짚을게.',
        CounselCharacterId.haon =>
          '너는 리듬이 생기면 속도가 나는 타입이야. 의욕이 떨어질 때 '
              '길게 고민하기보다 한 세트를 깨는 쪽이 잘 맞아. '
              '하온이랑 한 판만 더 하자.',
        _ => '천천히 이야기해 보자.',
      };
}
