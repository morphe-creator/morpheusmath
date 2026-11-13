import 'dart:math';

/// 12시간 시계의 시와 분. 12시는 0분에서 시작한다.
class ClockTime {
  const ClockTime({required this.hour, required this.minute});

  final int hour;
  final int minute;

  int get minutesFromNoon {
    final wrapped = hour % 12;
    return wrapped * 60 + minute;
  }

  String get label => minute == 0 ? '$hour시' : '$hour시 $minute분';

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// [total]분을 12시간 안으로 되돌려 시와 분으로 만든다.
ClockTime clockFromMinutes(int total) {
  const span = 12 * 60;
  var minutes = total % span;
  if (minutes < 0) minutes += span;
  final hourPart = minutes ~/ 60;
  return ClockTime(hour: hourPart == 0 ? 12 : hourPart, minute: minutes % 60);
}

/// 시작 시각에 시와 분을 더한다. 12시를 지나면 1시로 이어진다.
ClockTime addClockTime(ClockTime start, {int hours = 0, int minutes = 0}) {
  return clockFromMinutes(start.minutesFromNoon + hours * 60 + minutes);
}

/// 애니메이션이 따라갈 분. 가까운 방향으로 되돌리지 않고 더한 만큼 앞으로 간다.
double clockHandMinutes({
  required ClockTime start,
  required int addHours,
  required int addMinutes,
  required double t,
}) {
  return start.minutesFromNoon + (addHours * 60 + addMinutes) * t;
}

/// 시침 숫자 안쪽에 붙는 분. 1은 5분, 2는 10분, 12는 60분이다.
int clockGuideMinute(int hour) {
  final mark = hour % 12;
  return mark == 0 ? 60 : mark * 5;
}

/// 현재 분침을 0분으로 보고, 시계 바깥 안내선에 표시할 경과 분이다.
class ClockMinuteHint {
  const ClockMinuteHint({required this.clockMinute, required this.elapsed});

  final int clockMinute;
  final int elapsed;
}

List<ClockMinuteHint> clockMinuteHints(int currentMinute) {
  final minute = ((currentMinute % 60) + 60) % 60;
  return [
    for (var elapsed = 0; elapsed < 60; elapsed += 5)
      ClockMinuteHint(clockMinute: (minute + elapsed) % 60, elapsed: elapsed),
  ];
}

enum EarlyMathClockLevel {
  onHour(1, '정각 읽기'),
  halfHour(2, '30분 읽기'),
  fiveMinute(3, '5분 단위 읽기'),
  fiveMinuteAfter(4, '5분 단위로 몇 분 뒤'),
  tens(5, '10~20분 뒤'),
  withinHour(6, '60분 안');

  const EarlyMathClockLevel(this.number, this.blurb);

  final int number;
  final String blurb;

  String get activityId => 'clock_$number';
}

class EarlyMathClockProblem {
  const EarlyMathClockProblem({
    required this.level,
    required this.start,
    required this.addHours,
    required this.addMinutes,
    required this.answer,
    required this.choices,
    required this.prompt,
  });

  final EarlyMathClockLevel level;
  final ClockTime start;
  final int addHours;
  final int addMinutes;
  final ClockTime answer;
  final List<ClockTime> choices;
  final String prompt;
}

EarlyMathClockProblem rollEarlyMathClock({
  required Random random,
  required EarlyMathClockLevel level,
  ClockTime? avoidAnswer,
}) {
  for (var attempt = 0; attempt < 24; attempt++) {
    final problem = _rollOnce(random, level);
    if (avoidAnswer == null || problem.answer != avoidAnswer) return problem;
  }
  return _rollOnce(random, level);
}

EarlyMathClockProblem _rollOnce(Random random, EarlyMathClockLevel level) {
  final start = _startTime(random, level);
  final (hours, minutes) = _offset(random, level);
  final answer = addClockTime(start, hours: hours, minutes: minutes);
  return EarlyMathClockProblem(
    level: level,
    start: start,
    addHours: hours,
    addMinutes: minutes,
    answer: answer,
    choices: earlyMathClockChoices(
      random: random,
      answer: answer,
      start: start,
      addHours: hours,
      addMinutes: minutes,
    ),
    prompt: _prompt(level, minutes),
  );
}

ClockTime _startTime(Random random, EarlyMathClockLevel level) {
  final minute = switch (level) {
    EarlyMathClockLevel.onHour => 0,
    EarlyMathClockLevel.halfHour => 30,
    _ => random.nextInt(12) * 5,
  };
  return ClockTime(hour: random.nextInt(12) + 1, minute: minute);
}

(int, int) _offset(Random random, EarlyMathClockLevel level) {
  switch (level) {
    case EarlyMathClockLevel.onHour:
    case EarlyMathClockLevel.halfHour:
    case EarlyMathClockLevel.fiveMinute:
      return (0, 0);
    case EarlyMathClockLevel.fiveMinuteAfter:
      const values = [5, 10, 15, 20, 25, 30];
      return (0, values[random.nextInt(values.length)]);
    case EarlyMathClockLevel.tens:
      const values = [10, 15, 20];
      return (0, values[random.nextInt(values.length)]);
    case EarlyMathClockLevel.withinHour:
      return (0, (random.nextInt(11) + 1) * 5);
  }
}

String _prompt(EarlyMathClockLevel level, int minutes) {
  switch (level) {
    case EarlyMathClockLevel.onHour:
      return '지금 몇 시일까?';
    case EarlyMathClockLevel.halfHour:
      return '지금 몇 시 30분일까?';
    case EarlyMathClockLevel.fiveMinute:
      return '지금 몇 시 몇 분일까?';
    default:
      return '$minutes분 뒤에는 몇 시 몇 분일까?';
  }
}

/// 정답을 포함한 서로 다른 시각 4개. 정답이 항상 첫 칸은 아니다.
List<ClockTime> earlyMathClockChoices({
  required Random random,
  required ClockTime answer,
  required ClockTime start,
  required int addHours,
  required int addMinutes,
}) {
  final pool = <ClockTime>[];
  void offer(ClockTime time) {
    if (time == answer || pool.contains(time)) return;
    pool.add(time);
  }

  offer(start);
  offer(addClockTime(start, minutes: addMinutes));
  offer(addClockTime(start, hours: addHours));
  for (final shift in [5, -5, 10, -10, 15, -15, 30, -30, 60, -60]) {
    offer(addClockTime(answer, minutes: shift));
  }
  var step = 5;
  while (pool.length < 3 && step < 12 * 60) {
    offer(addClockTime(answer, minutes: step));
    offer(addClockTime(answer, minutes: -step));
    step += 5;
  }
  pool.shuffle(random);
  return [...pool.take(3), answer]..shuffle(random);
}
