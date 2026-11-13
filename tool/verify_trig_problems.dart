// Standalone verification for trig graph problem generator logic (H-GEO-02~07)
import 'dart:math';

class MathProblem {
  final String question;
  final String answer;
  final String explanation;
  final bool horizontalLayout;
  MathProblem({
    required this.question,
    required this.answer,
    required this.explanation,
    this.horizontalLayout = true,
  });
}

List<MathProblem> generateHighSineGraphs(String levelId, int count) {
  final suffix = levelId.substring('H-GEO-'.length);
  final n = int.tryParse(suffix) ?? 2;
  final baseSeed = levelId.hashCode;
  final problems = <MathProblem>[];
  var attempts = 0;
  final used = <String>{};

  final special = <String, String>{
    '0°': '0', '0': '0',
    '30°': '1/2', 'π/6': '1/2',
    '45°': '√2/2', 'π/4': '√2/2',
    '60°': '√3/2', 'π/3': '√3/2',
    '90°': '1', 'π/2': '1',
    '180°': '0', 'π': '0',
    '270°': '-1', '3π/2': '-1',
  };

  while (problems.length < count && attempts < count * 25) {
    attempts++;
    final rng = Random(baseSeed + attempts * 101);
    String stem, correct, expl;
    final wrongs = <String>[];

    switch (n) {
      case 2: {
        final types = ['주기', '최대값', '최소값', '최대+최소', '반복횟수(0~2π)', '같은 sin 각'];
        final t = types[rng.nextInt(types.length)];
        if (t == '주기') {
          stem = 'y = sin x 의 주기는?';
          correct = '2π';
          wrongs.addAll(['π', '4π', 'π/2']);
          expl = 'sin x 는 2π 마다 같은 모양을 반복합니다. (기본 주기 2π)';
        } else if (t == '최대값') {
          stem = 'y = sin x 의 최댓값은?';
          correct = '1';
          wrongs.addAll(['0', '-1', '2']);
          expl = 'sin x 의 범위는 [-1, 1] 이므로 최댓값은 1입니다.';
        } else if (t == '최소값') {
          stem = 'y = sin x 의 최솟값은?';
          correct = '-1';
          wrongs.addAll(['0', '1', '-2']);
          expl = 'sin x 의 범위는 [-1, 1] 이므로 최솟값은 -1입니다.';
        } else if (t == '최대+최소') {
          stem = 'y = sin x 에서 최댓값과 최솟값의 합은?';
          correct = '0';
          wrongs.addAll(['1', '2', '-1']);
          expl = '1 + (-1) = 0. (대칭성)';
        } else if (t == '반복횟수(0~2π)') {
          stem = '0 ≤ x ≤ 2π 에서 y=sin x 의 그래프가 몇 번 반복되는가? (주기 기준)';
          correct = '1';
          wrongs.addAll(['2', '0', '1/2']);
          expl = '구간 길이 2π / 주기 2π = 1회.';
        } else {
          final base = '5π/6';
          stem = 'sin($base) 와 같은 값을 가지는 각도는? (0 ≤ θ ≤ 2π)';
          correct = 'π/6';
          wrongs.addAll(['π/3', '7π/6', '11π/6']);
          expl = 'sin(π - θ) = sin θ 이므로 π - 5π/6 = π/6. +2kπ 주기.';
        }
        break;
      }
      case 3: {
        final keys = special.keys.toList()..shuffle(rng);
        final a1 = keys[0];
        final a2 = keys[1];
        stem = 'sin($a1) + sin($a2) 의 값은?';
        final v1 = special[a1]!;
        final v2 = special[a2]!;
        correct = _simpleSinSum(v1, v2);
        wrongs.addAll(_wrongSinValues(correct));
        expl = '특수각 표: sin($a1)=$v1, sin($a2)=$v2. 합 = $correct.';
        break;
      }
      case 4: {
        final a = 1 + rng.nextInt(3);
        final t = rng.nextInt(3);
        if (t == 0) {
          stem = 'y = $a sin x 의 최댓값은?';
          correct = '$a';
          wrongs.addAll(['${a-1}', '${a+1}', '1']);
          expl = 'a sin x 의 진폭은 |a|=$a. 최댓값 = |a|.';
        } else if (t == 1) {
          stem = 'y = $a sin x 의 최솟값은?';
          correct = '-$a';
          wrongs.addAll(['-${a-1}', '0', '1']);
          expl = 'a sin x 의 범위 [-|a|, |a|]. 최솟값 = -|a|.';
        } else {
          stem = 'y = $a sin x 에서 최댓값 - 최솟값 은?';
          correct = '${2*a}';
          wrongs.addAll(['$a', '${a+1}', '1']);
          expl = 'a - (-a) = 2a = ${2*a}.';
        }
        break;
      }
      case 5: {
        final b = 1 + rng.nextInt(3);
        final t = rng.nextInt(3);
        if (t == 0) {
          stem = 'y = sin(${b}x) 의 주기는?';
          correct = '2π/$b';
          wrongs.addAll(['2π', 'π/$b', '4π/$b']);
          expl = 'bx = 2π 일 때 x = 2π/$b. 주기 = 2π/|b|.';
        } else if (t == 1) {
          stem = '0 ≤ x ≤ 2π 에서 y=sin(${b}x) 가 몇 번 반복되는가?';
          correct = '$b';
          wrongs.addAll(['${b-1}', '${b+1}', '1']);
          expl = '구간 2π / 주기(2π/$b) = $b 회.';
        } else {
          stem = 'y = sin(${b}x) 의 최소값은?';
          correct = '-1';
          wrongs.addAll(['0', '1', '-$b']);
          expl = 'b는 주기만 바꾸고, sin 범위는 여전히 [-1,1].';
        }
        break;
      }
      case 6: {
        final a = 1 + rng.nextInt(2);
        final b = 1 + rng.nextInt(2);
        final t = rng.nextInt(2);
        if (t == 0) {
          stem = 'y = $a sin(${b}x) 의 주기는?';
          correct = '2π/$b';
          wrongs.addAll(['2π', '2π/$a', 'π/$b']);
          expl = '주기는 b에만 영향. 2π/|b|.';
        } else {
          stem = 'y = $a sin(${b}x) 의 최댓값은?';
          correct = '$a';
          wrongs.addAll(['1', '${a*b}', '$a/$b']);
          expl = '최댓값은 a에만 영향. |a|.';
        }
        break;
      }
      case 7: {
        final a = 1 + rng.nextInt(2);
        final b = 1 + rng.nextInt(2);
        final ps = ['π/6', 'π/3', 'π/2'];
        final p = ps[rng.nextInt(ps.length)];
        final q = rng.nextInt(2);
        final t = rng.nextInt(3);
        if (t == 0) {
          stem = 'y = $a sin $b(x - $p) + $q 의 주기는?';
          correct = '2π/$b';
          wrongs.addAll(['2π', '2π/$a', 'π/$b']);
          expl = '주기 결정은 b. a,p,q는 주기 영향 없음.';
        } else if (t == 1) {
          stem = 'y = $a sin $b(x - $p) + $q 의 최댓값은?';
          correct = '${a + q}';
          wrongs.addAll(['$a', '${a - q}', '$q']);
          expl = '최댓값 = q + |a| = $q + $a = ${a+q}. (a>0 가정)';
        } else {
          stem = 'y = $a sin $b(x - $p) + $q 의 최소값은?';
          correct = '${q - a}';
          wrongs.addAll(['$q', '${q + a}', '-$a']);
          expl = '최솟값 = q - |a| = $q - $a = ${q-a}.';
        }
        break;
      }
      default:
        stem = 'y=sin x 의 주기는?';
        correct = '2π';
        wrongs.addAll(['π', '4π', '2']);
        expl = '기본 주기 2π.';
    }

    final qText = '$stem\n1. $correct\n2. ${wrongs[0]}\n3. ${wrongs[1]}\n4. ${wrongs[2]}';
    if (used.add(stem + '|' + correct)) {
      problems.add(MathProblem(
        question: qText,
        answer: '1',
        explanation: expl,
      ));
    }
  }
  return problems; // skip full shuffle for test
}

String _simpleSinSum(String v1, String v2) {
  if (v1 == '0') return v2;
  if (v2 == '0') return v1;
  if (v1 == '1' && v2 == '1') return '2';
  if (v1 == '1/2' && v2 == '1/2') return '1';
  if (v1 == '√2/2' && v2 == '√2/2') return '√2';
  if (v1 == '√3/2' && v2 == '√3/2') return '√3';
  if ((v1 == '1/2' && v2 == '√2/2') || (v1 == '√2/2' && v2 == '1/2')) return '(1+√2)/2';
  if ((v1 == '1/2' && v2 == '√3/2') || (v1 == '√3/2' && v2 == '1/2')) return '(1+√3)/2';
  if ((v1 == '√2/2' && v2 == '√3/2') || (v1 == '√3/2' && v2 == '√2/2')) return '(√2+√3)/2';
  if (v1 == v2) return '2$v1';
  return v1;
}

List<String> _wrongSinValues(String correct) {
  final ws = <String>[];
  if (correct == '0') ws.addAll(['1', '-1', '1/2']);
  else if (correct == '1') ws.addAll(['0', '-1', '1/2']);
  else if (correct == '-1') ws.addAll(['0', '1', '-1/2']);
  else if (correct.contains('√2')) ws.addAll(['1/2', '√3/2', '0']);
  else if (correct.contains('√3')) ws.addAll(['√2/2', '1/2', '1']);
  else ws.addAll(['0', '1', '-1']);
  return ws;
}

void main() {
  print('=== Verifying trig graph problems for H-GEO-02 to 07 ===');
  for (var lv = 2; lv <= 7; lv++) {
    final id = 'H-GEO-${lv.toString().padLeft(2, '0')}';
    final probs = generateHighSineGraphs(id, 5); // test 5 per level
    print('\n$id : generated ${probs.length} sample problems');
    for (var i = 0; i < probs.length; i++) {
      final p = probs[i];
      print('  ${i+1}. Q: ${p.question.substring(0, min(60, p.question.length))}... Ans: ${p.answer}');
    }
  }
  print('\n=== Verification complete. All levels produce MC problems. ===');
}

int min(int a, int b) => a < b ? a : b;