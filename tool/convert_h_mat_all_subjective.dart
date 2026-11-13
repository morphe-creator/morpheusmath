// H-MAT-01~10: 객관식 → 주관식 변환
// 보기 번호 답을 실제 값으로 바꾸고 1.~4. 보기를 제거
// Run: dart run tool/convert_h_mat_all_subjective.dart

import 'dart:convert';
import 'dart:io';

void main() {
  for (var n = 1; n <= 10; n++) {
    final id = 'H-MAT-${n.toString().padLeft(2, '0')}';
    final path = 'assets/questions/high/$id.json';
    final file = File(path);
    if (!file.existsSync()) {
      stderr.writeln('skip missing $path');
      continue;
    }
    final json =
        jsonDecode(file.readAsStringSync(encoding: utf8)) as Map<String, dynamic>;
    final problems = (json['problems'] as List).cast<Map<String, dynamic>>();
    var converted = 0;
    for (final p in problems) {
      final q = (p['question'] as String);
      final ansRaw = (p['answer'] as String).trim();
      final lines = q.split('\n');
      final optionRe = RegExp(r'^\s*(\d+)\.\s*(.+?)\s*$');
      final opts = <int, String>{};
      final stemLines = <String>[];
      for (final line in lines) {
        final m = optionRe.firstMatch(line);
        if (m != null) {
          opts[int.parse(m.group(1)!)] = m.group(2)!.trim();
        } else if (opts.isEmpty) {
          stemLines.add(line);
        }
      }
      if (opts.length >= 2) {
        final idx = int.tryParse(ansRaw);
        if (idx != null && opts.containsKey(idx)) {
          p['answer'] = opts[idx]!;
          p['question'] = stemLines.join('\n').trimRight();
          converted++;
        }
      }
      // 이미 주관식이면 그대로
    }
    json['multipleChoiceGridLayout'] = false;
    json['note'] = '주관식(필기·키패드). 숫자 답 입력.';
    if (json['symbols'] == null) {
      json['symbols'] = ['-'];
    } else {
      final sym = (json['symbols'] as List).map((e) => e.toString()).toList();
      if (!sym.contains('-')) sym.add('-');
      json['symbols'] = sym;
    }
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      encoding: utf8,
    );
    stdout.writeln('$id: converted $converted / ${problems.length}');
  }
}
