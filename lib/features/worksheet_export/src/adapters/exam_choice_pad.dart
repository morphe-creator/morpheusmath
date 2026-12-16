/// 시험용 객관식 보기 보강: 보기 5개 · 정답 1개. O/X · ㄱㄴㄷ 조합은 그대로 둔다.
class ExamChoices {
  const ExamChoices(this.choices, this.correct);
  final List<String> choices;
  final int correct;
}

final _numLead = RegExp(r'^(\d+(?:\.\d+)?)(.*)$');
final _gaOnly = RegExp(r'^[ㄱ-ㅎ,\.·~\s]+$');

int stableChoiceHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7fffffff;
  }
  return h;
}

bool isOxChoices(List<String> c) {
  if (c.length != 2) return false;
  final s = c.map((e) => e.trim().toUpperCase().replaceAll(' ', '')).toSet();
  return s.containsAll({'O', 'X'}) || s.containsAll({'○', '✕'}) || s.containsAll({'맞아요', '틀려요'});
}

bool isGaNaDaChoices(List<String> c) => c.isNotEmpty && c.every(_gaOnly.hasMatch);

/// [extra] 오답을 더해 5지선다로 만든다. 수 보기는 오름차순, 그 밖에는 [key] 로 정답 위치를 흩는다.
ExamChoices padExamChoices(List<String> choices, int correct, {List<String> extra = const [], String key = ''}) {
  if (choices.isEmpty) return ExamChoices(choices, correct);
  if (isOxChoices(choices) || isGaNaDaChoices(choices)) return ExamChoices(choices, correct);
  final idx = correct.clamp(0, choices.length - 1);
  final right = choices[idx];
  final wrongs = <String>[];
  void add(String s) {
    final t = s.trim();
    if (t.isNotEmpty && t != right && !wrongs.contains(t) && !choices.contains(t) || (choices.contains(t) && t != right && !wrongs.contains(t))) {
      if (t != right && !wrongs.contains(t)) wrongs.add(t);
    }
  }

  for (var i = 0; i < choices.length; i++) {
    if (i != idx) add(choices[i]);
  }
  for (final e in extra) {
    add(e);
  }
  while (wrongs.length > 4) {
    wrongs.removeLast();
  }
  // 수 보기 채우기
  final ms = [for (final c in [right, ...wrongs]) _numLead.firstMatch(c.trim())];
  final units = [for (final m in ms) m?.group(2)?.trim()];
  if (ms.every((m) => m != null) && units.toSet().length == 1 && wrongs.length < 4) {
    final unit = ms.first!.group(2)!;
    final vals = {for (final m in ms) double.parse(m!.group(1)!)};
    final base = double.parse(_numLead.firstMatch(right.trim())!.group(1)!);
    var k = 1;
    while (wrongs.length < 4 && k < 40) {
      for (final v in [base + k, base - k, base + 2 * k, base * (k + 1), if (base > k) base - 2 * k]) {
        if (v > 0 && !vals.contains(v)) {
          final label = '${v == v.roundToDouble() ? v.toInt() : v}$unit';
          if (label != right && !wrongs.contains(label)) {
            wrongs.add(label);
            vals.add(v);
          }
        }
        if (wrongs.length >= 4) break;
      }
      k++;
    }
  }
  if (wrongs.length < 4) return ExamChoices(choices, idx);
  final four = wrongs.take(4).toList();
  final all = [right, ...four];
  final numMs = [for (final c in all) _numLead.firstMatch(c.trim())];
  if (numMs.every((m) => m != null) && {for (final m in numMs) m!.group(2)!.trim()}.length == 1) {
    all.sort((a, b) => double.parse(_numLead.firstMatch(a.trim())!.group(1)!).compareTo(double.parse(_numLead.firstMatch(b.trim())!.group(1)!)));
    return ExamChoices(all, all.indexOf(right));
  }
  final pos = stableChoiceHash(key.isEmpty ? right : key) % 5;
  return ExamChoices([...four.take(pos), right, ...four.skip(pos)], pos);
}