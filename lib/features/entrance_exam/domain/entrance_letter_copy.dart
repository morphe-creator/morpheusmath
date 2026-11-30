import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';

/// 호롱(하얀 부엉이)이 보내는 짧은 편지 본문. 통지표 결과를 살짝만 짚는다.
String entranceHorongLetterBody({
  required EntranceSubject subject,
  required EntranceSubjectResult result,
  String studentName = '',
}) {
  final who = studentName.trim().isEmpty ? '너' : studentName.trim();
  final subjectName = subject.labelKo;
  final weak = result.weakItemScores;
  final weakName = weak.isEmpty
      ? null
      : (weak.first.titleKo.isNotEmpty ? weak.first.titleKo : weak.first.laneTitle);
  final head = switch (result.verdict) {
    EntranceVerdict.ahead =>
      '잘했어, $who. $subjectName을(를) 거의 다 맞혔네. 네 학년 문제를 든든히 지나왔어.',
    EntranceVerdict.onLevel =>
      '수고했어, $who. $subjectName은(는) 네 학년 수준이야. 이 페이스면 매일 학습이 잘 맞을 거야.',
    EntranceVerdict.below =>
      '천천히 가도 돼, $who. $subjectName은(는) 한 단계 아래 개념부터 같이 채워 보자.',
  };
  final goal = weakName == null
      ? '내일부터는 ${result.startStep.labelKo}에서 시작하자.'
      : '오늘은 $weakName부터 보면 좋아. 시작 단계는 ${result.startStep.labelKo}야.';
  final scoreLine = '$subjectName ${result.score}점 · ${result.verdict.labelKo}.';
  return '$head\n$scoreLine\n$goal\n창가에서, 호롱';
}

/// 첫 과목 진단을 끝낸 뒤에 이야기 1화 안내를 붙인다.
String entranceHorongStoryUnlockLine() =>
    '그리고… 내 이야기 1화를 열어 두었어. 편지하던 창가에서 잠깐 들어 볼래?';
