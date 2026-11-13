// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

void main() {
  _write('H-PE-07', _pe07());
  _write('H-PE-08', _pe08());
}

void _write(String id, List<Map<String, String>> problems) {
  final file = File('assets/questions/high/$id.json');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  json['problems'] = problems;
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('repaired $id (${problems.length})');
}

Map<String, String> _p(String q, String a, String e) => {
  'question': '$q =',
  'answer': a,
  'explanation': e,
};

int _fact(int n) {
  var result = 1;
  for (var i = 2; i <= n; i++) {
    result *= i;
  }
  return result;
}

List<Map<String, String>> _pe07() {
  final cases = <Map<String, String>>[];
  for (var n = 5; n <= 9; n++) {
    final nMinus2 = n - 2;
    final nMinus3 = n - 3;
    final nMinus1 = n - 1;
    final oneFixed = _fact(n - 2) * 2;
    cases.add(
      _p(
        '$n명을 세울 때 A가 맨 앞이고 B·C가 이웃하는 경우의 수',
        'BC블록 $nMinus2!×2! = $oneFixed',
        'A를 맨 앞에 고정하면 남은 $nMinus1개 대상 중 B·C를 한 블록으로 보아 $nMinus2!×2! = $oneFixed',
      ),
    );
    final lastFixed = _fact(n - 2) * 2;
    cases.add(
      _p(
        '$n명을 세울 때 D가 맨 뒤이고 A·B가 이웃하는 경우의 수',
        'AB블록 $nMinus2!×2! = $lastFixed',
        'D를 맨 뒤에 고정하고 A·B를 블록으로 묶으면 $nMinus2!×2! = $lastFixed',
      ),
    );
    final twoFixed = _fact(n - 3) * 2;
    cases.add(
      _p(
        '$n명을 세울 때 A가 맨 앞, B가 맨 뒤, C·D가 이웃하는 경우의 수',
        'CD블록 $nMinus3!×2! = $twoFixed',
        'A·B를 양 끝에 고정하고 C·D를 블록으로 묶으면 $nMinus3!×2! = $twoFixed',
      ),
    );
    final eitherEnd = 2 * _fact(n - 2) * 2;
    cases.add(
      _p(
        '$n명을 세울 때 A가 양 끝 중 한 곳에 있고 B·C가 이웃하는 경우의 수',
        '2×BC블록 $nMinus2!×2! = $eitherEnd',
        'A의 끝자리 선택 2가지, B·C 블록 내부 2가지, 나머지 배열 $nMinus2! → $eitherEnd',
      ),
    );
  }
  return cases.take(20).toList();
}

List<Map<String, String>> _pe08() {
  final cases = <Map<String, String>>[];
  for (var n = 5; n <= 9; n++) {
    final abNear = _fact(n - 1) * 2;
    final abCdNear = _fact(n - 2) * 4;
    cases.add(
      _p(
        '$n명을 세울 때 A·B는 이웃, C·D는 이웃하지 않는 경우의 수',
        'AB이웃 $abNear − AB·CD이웃 $abCdNear = ${abNear - abCdNear}',
        'A·B가 이웃하는 전체에서 C·D도 이웃하는 경우를 뺍니다.',
      ),
    );
    final abNearAll = _fact(n - 1) * 2;
    final abcConsecutive = _fact(n - 2) * 2;
    cases.add(
      _p(
        '$n명을 세울 때 A·B는 이웃, A·C는 이웃하지 않는 경우의 수',
        'AB이웃 $abNearAll − ABC연속 $abcConsecutive = ${abNearAll - abcConsecutive}',
        'A·B가 이웃하는 경우에서 A·C까지 연속으로 붙는 경우를 제외합니다.',
      ),
    );
    final abCdNearOnly = _fact(n - 2) * 4;
    final efTogether = n >= 6 ? _fact(n - 3) * 8 : 0;
    cases.add(
      _p(
        '$n명을 세울 때 A·B는 이웃, C·D는 이웃, E·F는 이웃하지 않는 경우의 수',
        n >= 6
            ? 'AB·CD이웃 $abCdNearOnly − EF도 이웃 $efTogether = ${abCdNearOnly - efTogether}'
            : 'E·F 조건 없음, AB·CD이웃 $abCdNearOnly',
        n >= 6
            ? 'AB, CD를 각각 블록으로 묶은 뒤 EF까지 이웃하는 경우를 뺍니다.'
            : '5명에서는 E·F 한 쌍 조건을 따로 만들 수 없어 두 블록 조건만 계산합니다.',
      ),
    );
    final abNearNotEnd = abNear - 2 * _fact(n - 2) * 2;
    final endBlock = 2 * _fact(n - 2) * 2;
    cases.add(
      _p(
        '$n명을 세울 때 A·B는 이웃하고, 그 블록이 양 끝에 오지 않는 경우의 수',
        'AB이웃 $abNear − 양끝 블록 $endBlock = $abNearNotEnd',
        'A·B 블록 전체에서 블록이 맨 앞 또는 맨 뒤에 오는 경우를 제외합니다.',
      ),
    );
  }
  return cases.take(20).toList();
}
