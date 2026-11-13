import 'dart:convert';
import 'dart:io';

void main() {
  final raw = File('assets/questions/high/H-GEO-01.json').readAsStringSync(encoding: utf8);
  final j = jsonDecode(raw) as Map<String, dynamic>;
  final ps = j['problems'] as List;
  var ok = 0;
  for (final p in ps) {
    final q = p['question'] as String;
    final a = int.parse(p['answer'] as String);
    final lines =
        q.split('\n').where((l) => RegExp(r'^\d+\.\s').hasMatch(l)).toList();
    if (lines.length != 4) throw StateError('opts!=4: $q');
    final opts = lines
        .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
        .toList();
    if (opts.toSet().length != 4) throw StateError('dup: $opts');
    if (a < 1 || a > 4) throw StateError('ans $a');
    // 정답 보기에 π 포함 여부 (호도법 답)
    final correct = opts[a - 1];
    if (!correct.contains('π') && correct != '0') {
      throw StateError('correct missing π: $correct\n$q');
    }
    ok++;
  }
  // sample print
  for (var i = 0; i < 3; i++) {
    stdout.writeln('--- sample $i ---');
    stdout.writeln(ps[i]['question']);
    stdout.writeln('answer=${ps[i]['answer']}');
  }
  stdout.writeln('OK $ok / ${ps.length}');
}
