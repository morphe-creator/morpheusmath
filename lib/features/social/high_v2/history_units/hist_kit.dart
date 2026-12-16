// ════════════════════════════════════════════════════════════════════
//  역사 과목 원고 도구 (UI 코드 아님) — 사회 공용 도구(soc_kit) + 연표 Step
//  연표 Step: 실제 사건 연표(자료 2)에서 두 사건을 골라 "몇 년 뒤인가"를 묻는다.
//   · 변형 = 사건 쌍(i < j) — 연도는 모두 실제 연도라 사실이 바뀌지 않는다.
//   · 기원전 → 기원후를 건너면 0년이 없으므로 (기원전 a년 → b년) = a + b − 1 년.
// ════════════════════════════════════════════════════════════════════
import 'package:morpheusmath/features/social/high_v2/history_units/soc_kit.dart';

export 'package:morpheusmath/features/social/high_v2/history_units/soc_kit.dart';

/// 연도 표기: 음수 = 기원전
String yr(int y) => y < 0 ? '기원전 ${-y}년' : '$y년';

/// 두 연도 사이 햇수 (0년 없음)
int span(int a, int b) => (a < 0 && b > 0) ? b - a - 1 : b - a;

TableSpec _chron(List<(String, int)> ev, {Set<int> hi = const {}, String? cap}) => TableSpec([
      ['연도', '사건'],
      for (final e in ev) [yr(e.$2), e.$1],
    ], colFlex: const [3, 7], dense: true, hiRows: {for (final h in hi) h + 1: kGreen}, caption: cap);

/// 연표형 Step: events 는 연대순(오래된 것 먼저), 서로 다른 연도.
StepSpec spanStep({
  required SubjArea area,
  required String title,
  required String kind,
  IconData icon = Icons.timeline_rounded,
  required String hint,
  required PassageSpec intro,
  required List<(String, int)> events,
  required String bubble,
  required Ex e1,
  required Ex e2,
  required Ck c1,
  required Ck c2,
  int i0 = 0,
  int j0 = 1,
}) {
  assert([for (var k = 1; k < events.length; k++) events[k].$2 > events[k - 1].$2].every((e) => e));
  final r = rule([R('i', 0, events.length - 1), R('j', 0, events.length - 1)], {'i': i0, 'j': j0}, valid: (p) => p['i']! < p['j']!, (p) {
    final i = p['i']!, j = p['j']!;
    final (an, a) = events[i];
    final (bn, b) = events[j];
    final ans = span(a, b);
    final cross = a < 0 && b > 0;
    return pi(
      stem: '자료 2의 연표에서 **$an**부터 **$bn**까지는 몇 년이 지났는가?',
      q: [intro, _chron(events)],
      sol: [intro, _chron(events, hi: {i, j}, cap: '${yr(a)} → ${yr(b)}')],
      correct: ans,
      wrong: [ans + 1, if (a < 0 && b < 0) -a + -b, if (cross) (b + a).abs()],
      fill: 10,
      unit: '년',
      bubble: bubble,
      steps: [
        '$an = ${yr(a)}, $bn = ${yr(b)}',
        cross
            ? '기원전에서 기원후로 넘어가면 0년이 없어요 → ${-a} + $b − 1'
            : (a < 0 ? '기원전은 숫자가 클수록 옛날 → ${-a} − ${-b}' : '$b − $a'),
        '= **$ans년**  → 정답',
      ],
      trap: cross
          ? '${-a} + $b = ${-a + b}년으로 세기 쉬워요. 기원전 1년 다음 해가 바로 1년이라 **1을 빼야** 해요.'
          : (a < 0 ? '기원전 연도를 더해 ${-a + -b}년으로 세기 쉬워요. 기원전은 **숫자가 작아질수록 최근**이라 빼야 해요.' : '두 해를 모두 세어 ${ans + 1}년으로 답하기 쉬워요. 햇수는 **뒤 연도 − 앞 연도**예요.'),
    );
  });
  return numStep(
    area: area,
    title: title,
    kind: kind,
    icon: icon,
    hint: hint,
    q: [intro, _chron(events)],
    sol: [intro, _chron(events, hi: {i0, j0}, cap: '${yr(events[i0].$2)} → ${yr(events[j0].$2)}')],
    e1: e1,
    e2: e2,
    c1: c1,
    c2: c2,
    rule: r,
  );
}
