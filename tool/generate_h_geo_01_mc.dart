// H-GEO-01 삼각비(호도법): 도→라디안 변환 4지 객관식 생성
// π 필기 입력이 어려워 객관식으로 구성
// Run: dart run tool/generate_h_geo_01_mc.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// (도, 라디안 정답, 해설 보강 힌트)
const _items = <(num deg, String rad, String note)>[
  (180, 'π', '180° = π (반원)'),
  (90, 'π/2', '90° = π/2 (직각)'),
  (45, 'π/4', '45° = π/4'),
  (60, 'π/3', '60° = π/3'),
  (30, 'π/6', '30° = π/6'),
  (120, '2π/3', '120° = 2π/3'),
  (135, '3π/4', '135° = 3π/4'),
  (150, '5π/6', '150° = 5π/6'),
  (270, '3π/2', '270° = 3π/2'),
  (360, '2π', '360° = 2π (한 바퀴)'),
  (210, '7π/6', '210° = 7π/6'),
  (225, '5π/4', '225° = 5π/4'),
  (240, '4π/3', '240° = 4π/3'),
  (300, '5π/3', '300° = 5π/3'),
  (315, '7π/4', '315° = 7π/4'),
  (330, '11π/6', '330° = 11π/6'),
  (15, 'π/12', '15° = π/12'),
  (75, '5π/12', '75° = 5π/12'),
  (105, '7π/12', '105° = 7π/12'),
  (165, '11π/12', '165° = 11π/12'),
  (195, '13π/12', '195° = 13π/12'),
  (285, '19π/12', '285° = 19π/12'),
  (22.5, 'π/8', '22.5° = π/8'),
  (67.5, '3π/8', '67.5° = 3π/8'),
  (112.5, '5π/8', '112.5° = 5π/8'),
  (157.5, '7π/8', '157.5° = 7π/8'),
  (36, 'π/5', '36° = π/5'),
  (72, '2π/5', '72° = 2π/5'),
  (144, '4π/5', '144° = 4π/5'),
  (18, 'π/10', '18° = π/10'),
  (54, '3π/10', '54° = 3π/10'),
  (108, '3π/5', '108° = 3π/5'),
  (216, '6π/5', '216° = 6π/5'),
  (252, '7π/5', '252° = 7π/5'),
  (288, '8π/5', '288° = 8π/5'),
  (324, '9π/5', '324° = 9π/5'),
  (405, '9π/4', '405° = 9π/4'),
  (495, '11π/4', '495° = 11π/4'),
  (585, '13π/4', '585° = 13π/4'),
  (675, '15π/4', '675° = 15π/4'),
  (45, 'π/4', '22.5°×2 = 45° = π/4'), // stem override below
  (180, 'π', '36°×5 = 180° = π'),
  (720, '4π', '720° = 4π'),
  (1080, '6π', '1080° = 6π'),
  (1440, '8π', '1440° = 8π'),
  (45, 'π/4', '15°×3 = 45° = π/4'),
  (300, '5π/3', '75°×4 = 300° = 5π/3'),
  (112.5, '5π/8', '112.5° = 5π/8'),
  (157.5, '7π/8', '157.5° = 7π/8'),
  (337.5, '15π/8', '337.5° = 15π/8'),
];

/// 문항 stem ( deg 표기와 다른 서술형 문항용 )
const _stemOverrides = <int, String>{
  40: '22.5° × 2 를 라디안으로 나타내면?',
  41: '36° × 5 를 라디안으로 나타내면?',
  45: '15° × 3 를 라디안으로 나타내면?',
  46: '75° × 4 를 라디안으로 나타내면?',
};

const _pool = <String>[
  'π',
  '2π',
  '3π',
  '4π',
  '6π',
  '8π',
  'π/2',
  'π/3',
  'π/4',
  'π/5',
  'π/6',
  'π/8',
  'π/10',
  'π/12',
  '2π/3',
  '2π/5',
  '3π/2',
  '3π/4',
  '3π/5',
  '3π/8',
  '3π/10',
  '4π/3',
  '4π/5',
  '5π/2',
  '5π/3',
  '5π/4',
  '5π/6',
  '5π/8',
  '5π/12',
  '6π/5',
  '7π/4',
  '7π/5',
  '7π/6',
  '7π/8',
  '7π/12',
  '8π/5',
  '9π/4',
  '9π/5',
  '11π/4',
  '11π/6',
  '11π/12',
  '13π/4',
  '13π/12',
  '15π/4',
  '15π/8',
  '19π/12',
];

int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = x % y;
    x = y;
    y = t;
  }
  return x == 0 ? 1 : x;
}

/// 기약 분수 형태의 nπ/d (n=1 → π/d, d=1 → nπ)
String? _fmtRad(int n, int d) {
  if (n <= 0 || d <= 0) return null;
  final g = _gcd(n, d);
  n ~/= g;
  d ~/= g;
  if (d == 1) return n == 1 ? 'π' : '${n}π';
  if (n == 1) return 'π/$d';
  return '$nπ/$d';
}

List<String> _nearMisses(String correct) {
  final out = <String>[];
  void add(String? s) {
    if (s == null || s.isEmpty || s == correct || out.contains(s)) return;
    out.add(s);
  }

  final mN = RegExp(r'^(\d+)π$').firstMatch(correct);
  final mF = RegExp(r'^(\d+)?π/(\d+)$').firstMatch(correct);
  if (correct == 'π') {
    add('2π');
    add('π/2');
    add('π/3');
    add('3π/2');
  } else if (mN != null) {
    final n = int.parse(mN.group(1)!);
    add(_fmtRad(n + 1, 1));
    if (n > 1) add(_fmtRad(n - 1, 1));
    add(_fmtRad(n, 2));
    add('π');
    add('2π');
  } else if (mF != null) {
    final n = int.parse(mF.group(1) ?? '1');
    final d = int.parse(mF.group(2)!);
    add(_fmtRad(n, d + 1));
    if (d > 2) add(_fmtRad(n, d - 1));
    add(_fmtRad(n + 1, d));
    if (n > 1) add(_fmtRad(n - 1, d));
    // 이웃 특수각
    for (final c in ['π/2', 'π/3', 'π/4', 'π/6', '2π/3', '3π/4', 'π', '2π']) {
      add(c);
    }
  }
  return out;
}

List<String> _fourOptions(String correct, Random rng) {
  final seen = <String>{correct};
  final opts = <String>[correct];

  void tryAdd(String s) {
    if (opts.length >= 4) return;
    final t = s.trim();
    if (t.isEmpty || !seen.add(t)) return;
    opts.add(t);
  }

  for (final w in _nearMisses(correct)) {
    tryAdd(w);
  }
  final pool = List<String>.from(_pool)..shuffle(rng);
  for (final p in pool) {
    tryAdd(p);
  }
  var i = 0;
  while (opts.length < 4) {
    tryAdd('${3 + i}π/${5 + i}');
    i++;
    if (i > 40) {
      tryAdd('fallback$i');
      break;
    }
  }
  if (opts.length != 4 || !opts.contains(correct)) {
    throw StateError('bad options for $correct: $opts');
  }
  opts.shuffle(rng);
  return List<String>.from(opts);
}

String _degLabel(num deg) {
  if (deg == deg.roundToDouble()) return '${deg.round()}°';
  return '$deg°';
}

String _expl(num deg, String rad, String note) {
  return '【기본 원리】 각도(°) → 라디안: deg × (π/180).\n'
      '왜? 180° = π rad (반원 호의 길이).\n'
      '과정: ${_degLabel(deg)} × (π/180) = $rad\n'
      '의미: $note\n'
      '검증: 180°→π, 90°→π/2, 360°→2π.\n'
      '정답: $rad';
}

void main() {
  final rng = Random(20260714);
  final problems = <Map<String, dynamic>>[];

  for (var i = 0; i < _items.length; i++) {
    final (deg, rad, note) = _items[i];
    final stem = _stemOverrides[i] ??
        '${_degLabel(deg)}를 라디안으로 나타내면?';
    final opts = _fourOptions(rad, rng);
    final idx = opts.indexOf(rad);
    if (idx < 0) {
      stderr.writeln('FATAL: $rad not in $opts');
      exit(1);
    }
    problems.add({
      'question':
          '$stem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
      'answer': '${idx + 1}',
      'explanation': _expl(deg, rad, note),
    });
  }

  // 검증
  for (final p in problems) {
    final q = p['question'] as String;
    final a = int.parse(p['answer'] as String);
    final lines = q
        .split('\n')
        .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
        .toList();
    if (lines.length != 4) {
      stderr.writeln('bad option count: $q');
      exit(1);
    }
    final texts = lines
        .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
        .toList();
    if (texts.toSet().length != 4) {
      stderr.writeln('dup options: $texts');
      exit(1);
    }
    if (a < 1 || a > 4) {
      stderr.writeln('bad answer index $a');
      exit(1);
    }
  }

  final json = {
    'id': 'H-GEO-01',
    'grade': 'high',
    'title': 'Lv1 삼각비(호도법)',
    'sGradeSeconds': 8.0,
    'defaultCount': 10,
    'answerPrefix': '',
    'symbols': <String>[],
    'multipleChoiceGridLayout': true,
    'note': '4지 객관식 — π 필기 입력 대신 선택. 로드 시 보기 순서 재셔플 가능.',
    'problems': problems,
  };

  final path = 'assets/questions/high/H-GEO-01.json';
  File(path).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    encoding: utf8,
  );
  stdout.writeln('Wrote ${problems.length} MC problems → $path');
}
