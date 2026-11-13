// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main() {
  final dir = 'assets/questions/high';
  final matrixEq = _read('$dir/H-MAT-09.json');
  final systems = _read('$dir/H-MAT-10.json');

  _write('$dir/H-MAT-08.json', matrixEq, {
    'id': 'H-MAT-08',
    'title': 'Lv8. 행렬방정식',
    'sGradeSeconds': 10.0,
  });
  _write('$dir/H-MAT-09.json', systems, {
    'id': 'H-MAT-09',
    'title': 'Lv9. 행렬과 연립방정식',
    'sGradeSeconds': 10.5,
  });
  _write('$dir/H-MAT-10.json', _generateInverseJson(), {
    'id': 'H-MAT-10',
    'title': 'Lv10. 역행렬',
    'sGradeSeconds': 10.0,
  });

  print('Rotated H-MAT-08~10: 역행렬 → Lv10');
}

Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void _write(
  String path,
  Map<String, dynamic> data,
  Map<String, dynamic> meta,
) {
  final out = Map<String, dynamic>.from(data)..addAll(meta);
  File(path).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(out),
  );
}

Map<String, dynamic> _generateInverseJson() {
  final rng = Random(1008);
  final problems = <Map<String, String>>[];
  final used = <String>{};

  while (problems.length < 50) {
    final m = _invertible(rng);
    final det = m[0] * m[3] - m[1] * m[2];
    final stem =
        'A=( ${m[0]}  ${m[1]} )\\n( ${m[2]}  ${m[3]} ) 일 때 A⁻¹의 분모가 되는 det(A)는?';
    if (!used.add(stem)) continue;

    final wrongs = <int>{};
    while (wrongs.length < 3) {
      final d = det + rng.nextInt(9) - 4;
      if (d != det) wrongs.add(d);
    }
    final opts = [det, ...wrongs]..shuffle(rng);
    final ansIdx = opts.indexOf(det) + 1;
    final q = StringBuffer(stem)
      ..writeln()
      ..writeln('1. ${opts[0]}')
      ..writeln('2. ${opts[1]}')
      ..writeln('3. ${opts[2]}')
      ..writeln('4. ${opts[3]}');

    problems.add({
      'question': q.toString().trim(),
      'answer': '$ansIdx',
      'explanation':
          'A⁻¹ = (1/det) × ( d  -b )\\n( -c  a ). det=${m[0]}×${m[3]}-${m[1]}×${m[2]}=$det',
      'hint': '역행렬의 분모는 det(A)입니다. 2×2는 ad-bc.',
    });
  }

  return {
    'grade': 'high',
    'defaultCount': 10,
    'problems': problems,
  };
}

List<int> _invertible(Random rng) {
  while (true) {
    final m = List.generate(4, (_) => rng.nextInt(9) - 4);
    if (m.any((v) => v != 0) && m[0] * m[3] - m[1] * m[2] != 0) return m;
  }
}