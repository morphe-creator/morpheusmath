const kDormStudyDayBg = 'assets/image/intro/dorm_study_day.webp';
const kDormStudyNightBg = 'assets/image/intro/dorm_study_night.webp';

/// Day is local hour in [6, 19): 06:00–18:59. Night otherwise.
bool isDormStudyDay(DateTime now) {
  final hour = now.hour;
  return hour >= 6 && hour < 19;
}

String dormStudyBgAsset(DateTime now) {
  return isDormStudyDay(now) ? kDormStudyDayBg : kDormStudyNightBg;
}

enum DormStudyMate { eunseol, heukseol }

const kDormStudyLinesEunseolDay = <String>[
  '아직은 공부하기 좋은 시간인데?',
  '이 장만 끝까지 가면 개운할 것 같아.',
  '햇살 있을 때 계산이 더 잘 풀려.',
  '한 문제만 더, 손 안 풀리게.',
  '복습은 지금이 딱이야.',
  '처음의 시작은 같아. 누구나 불안해.',
  '불안함을 없애는 건 도망이 아니라, 작은 도전을 해 보는 거야.',
  '친구 관계도 중요하지만, 내가 나를 돌보지 못하면 좋은 친구가 되기도 어렵지 않을까?',
  '남이 앞서 보일수록 내 노트를 한 줄 더 채우자. 비교는 공부를 대신해 주지 않으니까.',
  '모르는 건 부끄러운 게 아니야. 모른 채로 넘기는 게 나중에 더 큰 벽이 돼.',
  '완벽하게 시작하려고 기다리면 시작할 날이 오지 않아. 오늘은 첫 문제면 충분해.',
  '집중이 안 되는 날에도 책상 앞에 앉은 기록은 남아. 그 기록이 다음 시작을 쉽게 해.',
  '틀린 답은 네가 부족하다는 판정이 아니라, 다시 볼 위치를 알려 주는 표시야.',
  '공부가 잘되는 날만 믿지 말고, 잘 안되는 날의 나도 조금은 믿어 주자.',
  '도움을 청하는 건 의존이 아니야. 같이 풀고 다시 혼자 해 보는 연습이야.',
  '오늘의 작은 완료가 내일의 자신감을 만든대. 그러니까 한 칸만 채워 보자.',
];

const kDormStudyLinesHeukseolDay = <String>[
  '공부하기 좋은 시간을 걱정하는 데 쓰면, 걱정만 남는다. 지금 한 문제.',
  '오후에 밀면 밤에 더 쌓여.',
  '틀린 거부터 다시 적어 둘게.',
  '오늘은 이 단원만 깔끔하게.',
  '창가 쪽이 집중이 잘 된다.',
  '처음부터 잘하는 사람은 드물다. 시작하지 않는 사람만 늘 제자리다.',
  '불안은 사라진 뒤에 움직이는 감정이 아니다. 움직인 뒤에 작아지는 감정이다.',
  '친구가 필요하다는 말로 내 할 일을 미루지 마. 스스로에게 좋은 사람이 되는 것도 관계의 시작이다.',
  '남의 속도는 자료가 아니다. 네가 오늘 풀 수 있는 문제 수가 자료다.',
  '재능을 의심하는 시간보다 오답의 원인을 한 줄로 쓰는 시간이 더 정확하다.',
  '계획을 다시 세우는 건 쉽지. 이제 계획표에서 오늘 할 칸을 실제로 지워.',
  '집중이 안 된다는 말은 상태 설명이지 면죄부가 아니다. 10분만 측정해 봐.',
  '틀린 문제를 피하면 자존심은 잠깐 편하지만 실력은 그대로다.',
  '모르는 걸 감추는 건 실력을 지키는 일이 아니다. 약점을 고정하는 일이다.',
  '쉬어도 된다. 다만 쉬는 시간과 포기하는 시간을 같은 이름으로 부르지는 마.',
  '오늘 한 문제를 끝냈는지부터 확인해. 기분은 그다음에 평가하면 된다.',
];

const kDormStudyLinesEunseolNight = <String>[
  '이것까지만 깔끔하게 정리하고 자야지.',
  '이번에는 더 잘하고 싶어. 조금만 더...',
  '눈은 무거운데, 한 줄만 더.',
  '내일 아침에 펼칠 페이지만 접어 둘게.',
  '불 켜 둔 채로 자면 안 되지. 이것만.',
  '오늘 못한 걸 밤새 벌주지는 말자. 내일 다시 시작할 자리를 남겨 두자.',
  '불안한 마음으로 세운 결심보다, 내일 첫 문제를 정해 두는 게 더 오래 간대.',
  '친구에게 답장하지 못한 마음과 공부를 못한 마음을 한꺼번에 자책하지 말자. 하나씩 보면 돼.',
  '오늘의 실패가 내일의 이름표가 되지는 않아. 다만 어디서 멈췄는지는 적어 두자.',
  '잠을 줄여서 얻은 한 시간보다, 맑은 아침의 삼십 분이 더 정직할 때도 있어.',
  '잘하고 싶은 마음은 소중해. 그렇지만 잘해야만 소중한 사람인 건 아니야.',
  '내일의 나는 오늘의 나를 대신해 주지 않아. 대신 오늘의 나는 내일의 나에게 첫 단서를 남길 수 있어.',
  '정리되지 않은 책상보다 정리되지 않은 생각이 더 피곤해. 내일 할 일 세 가지만 적자.',
  '걱정을 없애려고 하지 말고, 걱정한 채로도 할 수 있는 작은 일을 고르자.',
  '끝까지 버티는 것만 용기는 아니야. 잘 자고 다시 오는 것도 용기야.',
  '오늘 여기까지 왔으면 충분히 애썼어. 내일의 시작을 망치지 않는 마무리까지 하자.',
];

const kDormStudyLinesHeukseolNight = <String>[
  '오늘 할 양을 밤에 갑자기 늘리는 건 계획이 아니라 불안의 협상이다.',
  '이번에는 더 잘하고 싶다면, 더 늦게까지가 아니라 더 정확하게 틀려야 한다.',
  '밤은 조용해서 오답이 잘 보여.',
  '내일 첫 칸에 이거 옮기자.',
  '슬슬 불 줄이고, 마지막 한 문제.',
  '처음 시작할 때 불안한 건 정상이다. 그런데 내일도 시작을 미루면 불안만 연습하게 된다.',
  '친구가 나를 알아주길 기다리기 전에, 나는 내 친구의 말을 제대로 듣고 있는지 생각해 봐.',
  '오늘의 점수로 내일의 가능성을 계산하지 마. 점수는 결과고, 복습은 원인이다.',
  '자신감이 생기면 도전하는 게 아니다. 도전한 기록이 쌓여서 자신감처럼 보이는 거다.',
  '계속 걱정되는 문제는 머릿속에 두지 말고 문제 번호와 막힌 지점을 적어. 불안도 자료화할 수 있다.',
  '피곤한데도 무작정 버티는 건 성실함이 아니라 판단 보류일 수 있다. 지금은 자는 게 맞는지 결정해.',
  '내일의 나에게 맡길 일은 한두 개만 남겨. 너무 많이 남기면 부탁이 아니라 빚이 된다.',
  '남과 비교해서 생긴 조급함은 남이 해결해 주지 않는다. 네 오답 하나부터 처리해.',
  '실수하지 않으려는 사람은 새로운 문제를 피한다. 성장하려면 틀릴 범위를 정해 두는 편이 낫다.',
  '오늘의 마무리는 감상이 아니라 준비다. 책을 덮기 전에 내일 첫 행동을 정해.',
];

List<String> dormStudyLinesFor(DormStudyMate mate, {required bool isDay}) {
  return switch (mate) {
    DormStudyMate.eunseol when isDay => kDormStudyLinesEunseolDay,
    DormStudyMate.eunseol => kDormStudyLinesEunseolNight,
    DormStudyMate.heukseol when isDay => kDormStudyLinesHeukseolDay,
    DormStudyMate.heukseol => kDormStudyLinesHeukseolNight,
  };
}

/// Cycles so the same tap does not always repeat the last line.
String nextDormStudyLine(List<String> lines, int tapCount) {
  if (lines.isEmpty) return '';
  return lines[tapCount % lines.length];
}

String dormStudyMateLabel(DormStudyMate mate) {
  return switch (mate) {
    DormStudyMate.eunseol => '은설',
    DormStudyMate.heukseol => '흑설',
  };
}
