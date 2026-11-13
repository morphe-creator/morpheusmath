import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_generators.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수1 연습 문항. 보기는 반말 문장으로 두고, 위치만 문제마다 다시 정한다.
class FunctionDefinitionBank {
  FunctionDefinitionBank._();

  static List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) {
    if (count <= 0) return const [];
    final ids = FunctionDefinitionPractice.parseTypeIds(typeId);
    final isFull = FunctionDefinitionPractice.isFullSelection(ids);
    final selectedIds = isFull
        ? FunctionDefinitionPractice.types.map((type) => type.id).toList()
        : ids;
    final queue = _typeQueue(
      selectedIds: selectedIds,
      count: count,
      random: random,
      isFull: isFull,
    );
    final shown = <MathProblem>[];
    final usedKeys = <String>{};
    final usedModes = <String, Set<String>>{};

    MathProblem? pickFor(String id) {
      final modeSet = usedModes.putIfAbsent(id, () => <String>{});
      final fixed = [
        for (final item in _items)
          if (item.typeId == id) item.toProblem(),
      ]..shuffle(random);
      final generated = FunctionDefinitionGenerators.supportedTypeIds.contains(id)
          ? FunctionDefinitionGenerators.generate(
              typeId: id,
              count: 16,
              random: random,
            )
          : const <MathProblem>[];
      final pool = [...fixed, ...generated];
      MathProblem? fallback;
      for (final problem in pool) {
        final key = _stemKeyOf(problem);
        if (usedKeys.contains(key)) continue;
        final mode = FunctionDefinitionGenerators.askModeOf(problem.question);
        if (modeSet.contains(mode)) {
          fallback ??= problem;
          continue;
        }
        usedKeys.add(key);
        modeSet.add(mode);
        return problem;
      }
      if (fallback != null) {
        usedKeys.add(_stemKeyOf(fallback));
        return fallback;
      }
      return null;
    }

    for (final id in queue) {
      final picked = pickFor(id);
      if (picked != null) shown.add(picked);
    }
    return arrange(shown, random);
  }

  static String _stemKeyOf(MathProblem problem) =>
      _rawStemKey(problem.question);

  static String _rawStemKey(String question) {
    final lines = question.split('\n');
    final stem = <String>[];
    for (final line in lines) {
      if (RegExp(r'^\d+\.\s').hasMatch(line)) break;
      stem.add(line.trim());
    }
    var key = stem.join(' ').replaceAll(RegExp(r'\s+'), ' ');
    key = key.replaceAll(RegExp(r'\(식 묶음 \d+\)'), '');
    key = key.replaceAll(RegExp(r'\(보기 묶음 \d+\)'), '');
    key = key.replaceAll(RegExp(r', 보기 [가나다AB]'), '');
    key = key.replaceAll(RegExp(r'보기 [가나다AB]의 '), '');
    return key.trim();
  }

  /// 전체 모드에서는 유형을 한 번씩, 빠진 유형은 회차마다 무작위. 선택 모드는 고르게 분배.
  static List<String> _typeQueue({
    required List<String> selectedIds,
    required int count,
    required Random random,
    required bool isFull,
  }) {
    if (selectedIds.isEmpty || count <= 0) return const [];
    final ids = [...selectedIds]..shuffle(random);
    if (isFull) {
      if (count <= ids.length) return ids.take(count).toList();
    } else if (ids.length >= count) {
      return ids.take(count).toList();
    }
    final base = count ~/ ids.length;
    final extra = count % ids.length;
    final remain = <String, int>{
      for (var i = 0; i < ids.length; i++)
        ids[i]: base + (i < extra ? 1 : 0),
    };
    final out = <String>[];
    var last = '';
    while (out.length < count) {
      var choices = [
        for (final e in remain.entries)
          if (e.value > 0 && e.key != last) e.key,
      ];
      if (choices.isEmpty) {
        choices = [
          for (final e in remain.entries)
            if (e.value > 0) e.key,
        ];
      }
      if (choices.isEmpty) break;
      final pick = choices[random.nextInt(choices.length)];
      out.add(pick);
      remain[pick] = remain[pick]! - 1;
      last = pick;
    }
    return out;
  }

  /// 정답 문장은 유지하고, 문제마다 보기 위치만 다시 정한다.
  static List<MathProblem> arrange(List<MathProblem> problems, Random random) {
    final slots = _answerSlots(problems.length, random);
    return [
      for (var i = 0; i < problems.length; i++)
        _placeAnswerAt(problems[i], slots[i], random),
    ];
  }

  /// 번호별 개수 차 ≤1, 같은 번호 3연속 금지, 2연속 ≤2곳, 주기 패턴 금지.
  static List<int> _answerSlots(int count, Random random) {
    if (count <= 0) return const [];
    for (var attempt = 0; attempt < 120; attempt++) {
      final slots = _tryAnswerSlots(count, random);
      if (slots != null) return slots;
    }
    final base = <int>[for (var i = 0; i < count; i++) (i % 5) + 1];
    for (var i = 2; i < base.length; i++) {
      if (base[i] == base[i - 1] && base[i] == base[i - 2]) {
        base[i] = (base[i] % 5) + 1;
      }
    }
    return base;
  }

  static List<int>? _tryAnswerSlots(int count, Random random) {
    final target = List<int>.filled(5, count ~/ 5);
    for (var i = 0; i < count % 5; i++) {
      target[i]++;
    }
    final bag = <int>[
      for (var s = 1; s <= 5; s++)
        for (var k = 0; k < target[s - 1]; k++) s,
    ]..shuffle(random);
    final slots = <int>[];
    while (bag.isNotEmpty) {
      var placed = false;
      for (var i = 0; i < bag.length; i++) {
        final s = bag[i];
        if (!_canAppend(slots, s)) continue;
        slots.add(s);
        bag.removeAt(i);
        placed = true;
        break;
      }
      if (!placed) return null;
    }
    return _noPeriod(slots) ? slots : null;
  }

  static bool _canAppend(List<int> slots, int s) {
    if (slots.isNotEmpty && slots.last == s) {
      var doubles = 0;
      for (var i = 1; i < slots.length; i++) {
        if (slots[i] == slots[i - 1]) doubles++;
      }
      if (doubles >= 2) return false;
      if (slots.length >= 2 && slots[slots.length - 1] == slots[slots.length - 2]) {
        return false; // would make 3-in-a-row
      }
    }
    return true;
  }

  static bool _noPeriod(List<int> slots) {
    for (final p in [2, 3, 4, 5]) {
      if (slots.length < p * 2) continue;
      final head = slots.sublist(0, p);
      var periodic = true;
      for (var i = 0; i < slots.length; i++) {
        if (slots[i] != head[i % p]) {
          periodic = false;
          break;
        }
      }
      if (periodic) return false;
    }
    return true;
  }

  static MathProblem _placeAnswerAt(
    MathProblem problem,
    int slot,
    Random random,
  ) {
    final lines = problem.question.split('\n');
    final stem = <String>[];
    final options = <String>[];
    final numbered = RegExp(r'^(\d+)\.\s*(.+)$');
    for (final line in lines) {
      final match = numbered.firstMatch(line);
      if (match == null) {
        if (options.isEmpty) stem.add(line);
        continue;
      }
      options.add(match.group(2)!);
    }
    final index = int.tryParse(problem.answer);
    if (index == null ||
        (options.length != 4 && options.length != 5) ||
        slot < 1 ||
        slot > 5 ||
        index < 1 ||
        index > options.length) {
      return problem;
    }
    final effectiveSlot = slot > options.length
        ? ((slot - 1) % options.length) + 1
        : slot;
    final correct = options[index - 1];
    final rest = <String>[
      for (var i = 0; i < options.length; i++)
        if (i != index - 1) options[i],
    ]..shuffle(random);
    final placed = List<String>.filled(options.length, '');
    placed[effectiveSlot - 1] = correct;
    var restIndex = 0;
    for (var i = 0; i < placed.length; i++) {
      if (i == effectiveSlot - 1) continue;
      placed[i] = rest[restIndex];
      restIndex++;
    }
    final question = StringBuffer(stem.join('\n').trimRight());
    for (var i = 0; i < placed.length; i++) {
      question
        ..writeln()
        ..write('${i + 1}. ${placed[i]}');
    }
    return MathProblem(
      question: question.toString(),
      answer: '$effectiveSlot',
      explanation: problem.explanation,
      hint: problem.hint,
      intermediateSteps: problem.intermediateSteps,
      symbols: problem.symbols,
      horizontalLayout: problem.horizontalLayout,
      answerPrefix: problem.answerPrefix,
      functionExtras: problem.functionExtras,
      geometryExtras: problem.geometryExtras,
      animalCounter: problem.animalCounter,
      fractionShading: problem.fractionShading,
      isOxQuiz: problem.isOxQuiz,
      blackboardPages: problem.blackboardPages,
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
      practiceTypeId: problem.practiceTypeId,
    );
  }

  static final _items = <_FnItem>[
    _FnItem(
      typeId: 'def',
      stem: '함수가 되려면 어떤 조건이 있어야 해?',
      options: [
        '정의역의 각 x는 공역의 y를 하나만 골라.',
        '공역의 y는 빠짐없이 한 번은 선택받아야 해.',
        '서로 다른 x는 서로 다른 y만 골라야 해.',
        '치역은 공역과 언제나 같은 집합이어야 해.',
        'x 하나가 y를 여러 개 골라도 함수는 돼.',
      ],
      answer: 1,
      left: '각 x는 y 하나',
      right:
          '함수의 핵심 조건은 정의역의 각 x가 공역의 원소 정확히 하나에 대응하는 것이야. '
          '공역을 다 채우거나 y가 서로 달라야 하는 것은 함수의 조건이 아니야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: '이 대응 중에서 함수인 것은?',
      options: [
        'f(1)→2, f(1)→3, f(2)→4',
        'f(1)→2, f(2)→2, f(3)→4',
        'f(1)→2, f(2)→3, 3은 대응 없음',
        'f(1)→2와 f(1)→4, f(2)→3',
        '1은 대응 없음, f(2)→3, f(3)→4',
      ],
      answer: 2,
      left: 'x마다 화살표 하나',
      right:
          '여러 x가 같은 y를 선택해도 괜찮지만, 각 x는 반드시 y 하나에만 대응해야 해. '
          '1, 2, 3이 각각 하나씩만 고르므로 이 대응은 함수야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: '함수가 아닌 경우는 어떤 거야?',
      options: [
        '서로 다른 x가 같은 y를 골라도 함수가 아니야.',
        '공역에 선택받지 않은 y가 있어도 함수가 아니야.',
        '한 x가 서로 다른 y 둘을 골라도 함수가 아니야.',
        '치역이 공역보다 작으면 그것만으로 함수가 아니야.',
        '나온 y가 하나뿐이면 그것만으로 함수가 아니야.',
      ],
      answer: 3,
      left: '한 x에 y가 둘',
      right:
          '하나의 x에서 y가 둘 이상 나오면 함수의 정의를 어겨. '
          '여러 x가 같은 y를 고르거나 공역이 남으면 그것만으로 함수가 아니라고 하지 않아.',
    ),
    _FnItem(
      typeId: 'def',
      stem: '모든 x가 y=5만 고르면, 맞는 말은?',
      options: [
        '같은 y를 골랐으니 이것만으로 함수가 아니야.',
        '함수야. 실제로 선택된 값은 5뿐이야.',
        'y가 하나뿐이면 이 관계는 일대일대응이야.',
        '공역에는 5 하나만 들어 있어야 해.',
        '정의역의 원소도 5 하나만 있어야 해.',
      ],
      answer: 2,
      left: '같은 y만 골라도 함수',
      right:
          '여러 x가 같은 y를 선택하는 것은 허용되므로 함수이며, 실제로 선택된 값은 5뿐이야. '
          '치역은 {5}이야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: '함수가 되려면 반드시 있어야 하는 것은?',
      options: [
        '치역은 공역과 언제나 같은 집합이어야 해.',
        'x 개수와 y 개수는 반드시 같아야 해.',
        '정의역의 각 x는 공역의 y를 하나만 골라.',
        '공역의 모든 y는 한 번씩만 선택받아야 해.',
        '정의역과 공역은 둘 다 수의 집합이어야 해.',
      ],
      answer: 3,
      left: '각 x에 y가 하나',
      right:
          '함수의 필수 조건은 정의역의 각 원소에 공역의 원소가 정확히 하나 대응하는 것이야. '
          '치역이 공역과 같아야 하는 것은 아니야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: 'X={1,2,3,4}에서 Y={a,b,c}로의 대응 중 함수인 것은?',
      options: [
        '1→a, 2→b, 3→c',
        '1→b, 2→c, 3→b, 4→b',
        '1→a, 2→b, 2→c, 3→c, 4→a',
        '1→a, 2→b, 3→d, 4→c',
        '1→a, 2→a, 3→b, 4→c, 4→a',
      ],
      answer: 2,
      left: '1, 2, 3, 4가 Y 안에서 하나씩',
      right: '1, 2, 3, 4가 모두 Y 안의 원소를 하나씩 고르는 대응은 두 번째야. 같은 b가 여러 번 선택받아도 괜찮아.',
    ),
    _FnItem(
      typeId: 'def',
      stem: 'X={1,2,3}에서 Y={a,b,c,d}로의 함수는 모두 몇 개인가?',
      options: ['12', '16', '24', '48', '64'],
      answer: 5,
      left: '각 x마다 Y의 원소 4개 중 하나',
      right: '1, 2, 3이 각각 4가지 중 하나를 고르므로 4×4×4=64개야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: 'X={1,2,3,4}에서 Y={1,2,3}으로의 함수 f 중 f(1)=f(2)인 함수는 모두 몇 개인가?',
      options: ['9', '18', '24', '27', '81'],
      answer: 4,
      left: 'f(1)을 정하면 f(2)는 같은 값',
      right: 'f(1)=f(2)의 공통값은 3가지, f(3)은 3가지, f(4)도 3가지라서 3×3×3=27개야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: 'X={1,2,3}에서 Y={1,2,3,4}로의 함수 f 중 f(1)≠f(2)인 함수는 모두 몇 개인가?',
      options: ['12', '16', '24', '48', '64'],
      answer: 4,
      left: 'f(1)은 4가지, f(2)는 다른 3가지',
      right: 'f(1)은 4가지, f(2)는 다른 3가지, f(3)은 4가지라서 4×3×4=48개야.',
    ),
    _FnItem(
      typeId: 'def',
      stem: 'X={1,2,3}에서 Y={1,2,3,4,5}로의 함수 f 중 f(1)<f(2)인 함수는 모두 몇 개인가?',
      options: ['20', '25', '40', '50', '100'],
      answer: 4,
      left: '서로 다른 두 값을 고르면 작은 값이 f(1)',
      right: 'f(1)<f(2)가 되도록 서로 다른 두 값을 작은 값, 큰 값의 순서로 고르는 방법은 10가지야. f(3)은 5가지이므로 10×5=50개야.',
    ),
    _FnItem(
      typeId: 'names',
      stem:
          '정의역 X={1,2,3,4}, 공역 Y={2,4,6,8}에서 '
          'f(1)→2, f(2)→4, f(3)→4, f(4)→6일 때 치역은?',
      options: ['{1,2,3,4}', '{2,4}', '{2,4,6}', '{2,4,6,8}', '{4}'],
      answer: 3,
      left: '치역은 실제로 선택된 y',
      right: '실제로 선택된 y는 2, 4, 6이야. 치역은 {2,4,6}이고, 공역에 남은 8은 치역에 넣지 않아.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '공역은 어떤 집합이야?',
      options: [
        '화살표가 도착한 y만 모은 집합이야.',
        '함수에 넣는 x를 모두 모은 집합이야.',
        '선택받을 수 있는 y를 모아 둔 집합이야.',
        '치역과 언제나 같아야만 하는 집합이야.',
        '정의역과 같이 들어 있는 원소의 집합이야.',
      ],
      answer: 3,
      left: '공역은 y의 후보 전체',
      right: '공역은 대응의 도착 집합 전체이며, 실제 선택 여부와 무관한 후보 전체야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '정의역은 어떤 집합이야?',
      options: [
        '실제로 선택받은 y를 모은 집합이야.',
        '선택될 수 있는 y 후보의 집합이야.',
        '함수에 넣는 x를 모두 모은 집합이야.',
        '공역에서 선택되지 않은 y의 집합이야.',
        '실제로 나온 함숫값만 모은 집합이야.',
      ],
      answer: 3,
      left: '정의역은 넣는 x 전체',
      right: '정의역은 함수에 넣는 x의 집합이야. 실제로 나온 y는 치역이야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '공역이 {0,1,2,3,4}이고 치역이 {1,3}이면, 맞는 말은?',
      options: [
        '치역이 더 작으면 함수가 될 수 없어.',
        '공역과 치역은 반드시 같은 집합이야.',
        '공역의 0, 2, 4는 선택되지 않았어.',
        '정의역은 반드시 {1,3}이어야 해.',
        '치역도 공역과 같은 {0,1,2,3,4}야.',
      ],
      answer: 3,
      left: '공역이 남아도 함수',
      right: '공역의 원소가 모두 선택될 필요는 없으므로 0, 2, 4가 선택되지 않아도 함수가 될 수 있어.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '함수 f:X→Y에서 X={−1,0,1}, Y={0,1,2,3}이고 f(x)=x²일 때 치역은?',
      options: ['{−1,0,1}', '{0,1}', '{0,1,2}', '{0,1,2,3}', '{1}'],
      answer: 2,
      left: '넣은 값으로 치역을 모음',
      right: 'x=−1, 0, 1을 넣으면 함수값은 1, 0, 1이므로 치역은 {0,1}이야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '치역이 공역과 같다는 말은 무슨 뜻이야?',
      options: [
        '모든 x가 서로 다른 y를 고른다는 뜻이야.',
        '공역의 y가 모두 한 번 이상 선택된다는 뜻이야.',
        '정의역이랑 공역이 같은 집합이라는 뜻이야.',
        'x 개수와 y 개수가 서로 같다는 뜻이야.',
        '나오는 함숫값이 모두 0이라는 뜻이야.',
      ],
      answer: 2,
      left: '치역=공역은 모두 선택',
      right: '치역이 공역과 같으면 공역의 모든 원소가 실제로 한 번 이상 선택된 것이야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: 'X={1,2,3}, Y={a,b,c,d}이고 1→a, 2→a, 3→c야. 공역의 원소 수와 치역의 원소 수는?',
      options: ['3,2', '3,4', '4,2', '4,3', '4,4'],
      answer: 3,
      left: '공역 4, 치역 2',
      right: '공역 Y는 a, b, c, d로 4개이고, 실제로 선택된 값은 a, c 두 개야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '정의역이 {−2,−1,0,1,2}인 함수 f(x)=x²−1의 치역의 원소 수는?',
      options: ['1', '2', '3', '4', '5'],
      answer: 3,
      left: '함숫값 3, 0, −1, 0, 3',
      right: '치역은 중복을 지운 {−1,0,3}이므로 원소는 3개야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '정의역이 {x | −1≤x≤2}인 함수 f(x)=3x+1의 치역은?',
      options: [
        '{y | −2≤y≤7}',
        '{y | −1≤y≤2}',
        '{y | −3≤y≤6}',
        '{y | −2≤y≤6}',
        '{y | −2≤y≤5}',
      ],
      answer: 1,
      left: '증가하는 일차함수의 양 끝값',
      right: 'f(−1)=−2이고 f(2)=7이야. 기울기가 양수이므로 치역은 {y | −2≤y≤7}이야.',
    ),
    _FnItem(
      typeId: 'names',
      stem: '정의역과 치역에 대해 맞는 말은?',
      options: [
        '정의역은 언제나 치역과 같은 집합이야.',
        '치역은 언제나 정의역 안에 들어 있어.',
        '정의역은 넣는 값이고, 치역은 나온 값이야.',
        '공역은 함수에 넣는 x를 모은 집합이야.',
        '치역은 선택받지 못한 y만 모아 둔 집합이야.',
      ],
      answer: 3,
      left: '정의역은 넣는 값, 치역은 나온 값',
      right: '정의역은 넣는 값이고, 치역은 실제로 나온 값의 집합이야.',
    ),
    _graph('circle', '원', '원 안쪽 x마다 위·아래 두 점이 있어. 끝점에서는 점이 하나야.', 3, [
      'x>0인 모든 x',
      'x=0 한 곳뿐',
      '원의 왼쪽 끝과 오른쪽 끝 사이의 x',
      '모든 실수 x',
      'x<0인 모든 x',
    ]),
    _graph('vline', '수직선 x=2', 'x=2 위에는 y가 무수히 많아. 다른 x에는 점이 없어.', 5, [
      'x>2인 모든 x',
      '모든 실수 x',
      'x≠2인 모든 x',
      '그런 x가 없다',
      'x=2 한 곳뿐',
    ]),
    _graph(
      'sideParabola',
      '옆으로 열린 포물선',
      '꼭짓점 x=0에서는 y가 하나, x>0에서는 위·아래 둘이야.',
      2,
      ['모든 실수 x', 'x>0인 모든 x', 'x<0인 모든 x', 'x=0 한 곳뿐', 'x≠0인 모든 x'],
    ),
    _graph('ellipse', '타원', '양 끝 사이의 x마다 점이 둘이야.', 1, [
      '타원의 왼쪽 끝과 오른쪽 끝 사이의 x',
      'x=0 한 곳뿐',
      '모든 실수 x',
      'x>0인 모든 x',
      '타원의 오른쪽 끝점의 x 한 곳뿐',
    ]),
    _graph('absY', 'x=|y|', 'x=2이면 y=2, −2야. x=0에서는 y=0 하나야.', 4, [
      'x=0 한 곳뿐',
      '모든 실수 x',
      'x≠0인 모든 x',
      'x>0인 모든 x',
      'x<0인 모든 x',
    ]),
    _graph(
      'crossLines',
      'y=x와 y=−x',
      'x≠0이면 y=x와 y=−x가 서로 다른 값이야. x=0에서는 둘 다 0이라 점이 하나야.',
      3,
      ['x=0 한 곳뿐', 'x>0인 모든 x', 'x≠0인 모든 x', '모든 실수 x', '그런 x가 없다'],
    ),
    _graph('vsegment', '수직선분', '선분은 한 x 위에 있고 y만 변해. 아래·위 끝은 y좌표야.', 5, [
      '모든 실수 x',
      'x>0인 모든 x',
      '그런 x가 없다',
      '선분의 아래 끝과 위 끝 사이의 x',
      '선분이 놓인 x 한 곳뿐',
    ]),
    _graph('twoPoints', '두 점', '두 점이 모두 y축 위에 있어서 x=0에 y가 둘이야.', 2, [
      'x≠0인 모든 x',
      'x=0 한 곳뿐',
      '모든 실수 x',
      '그런 x가 없다',
      'x>0인 모든 x',
    ]),
    _graph('sideS', '옆으로 누운 S', 'S자가 접힌 구간에서는 세로선이 세 번 만나.', 1, [
      'S자가 접힌 가운데 구간의 x',
      '곡선 전체의 모든 x',
      'x=0 한 곳뿐',
      '그런 x가 없다',
      '곡선의 맨 오른쪽 끝의 x 한 곳뿐',
    ]),
    _graph(
      'twoParabolas',
      '두 포물선',
      '위 포물선과 아래 포물선이 모든 x에 하나씩 있어서 어느 x에서든 y가 둘이야.',
      4,
      ['x>0인 모든 x', 'x=0 한 곳뿐', 'x≠0인 모든 x', '모든 실수 x', '그런 x가 없다'],
    ),
    _FnItem(
      typeId: 'expr',
      stem: 'y²=x+1이 y를 x의 함수로 못 적는 이유는?',
      options: [
        'x가 음수가 될 수 있어서 함수가 아니야.',
        'x=3이면 y가 2와 −2로 둘이라서 그래.',
        '곧은 직선이 아니라서 함수가 아니라고 해.',
        'y가 0이 될 수도 있어서 함수가 아니야.',
        '정의역이 유한집합이 아니라서 함수가 아니야.',
      ],
      answer: 2,
      left: 'x=3에서 y가 둘',
      right: 'x=3이면 y²=4이므로 y=2와 −2가 동시에 가능해. 그래서 이 식은 y를 x의 함수로 나타내지 못해.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: 'x=y²이 y를 x의 함수로 못 적는 이유는?',
      options: [
        'x=1이면 y가 1과 −1로 둘이라서 그래.',
        'y가 음수가 될 수 있어서 함수가 아니야.',
        'x가 제곱으로 적혀 있어서 함수가 아니야.',
        '원점을 지난다는 이유만으로 함수가 아니야.',
        '치역이 작다는 이유만으로 함수가 아니야.',
      ],
      answer: 1,
      left: 'x=1에서 y가 둘',
      right: 'x=1이면 y=1 또는 −1이므로 하나의 x에 y가 두 개야. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: 'x²+y²=16에서 맞는 말은?',
      options: [
        '이 식은 y를 x의 함수로 적을 수 있어.',
        'x=0이면 y가 4와 −4라서 함수가 아니야.',
        'y는 언제나 양수로만 나온다고 봐야 해.',
        'x가 정해지면 y도 언제나 하나만 나와.',
        '그래프가 직선이라서 함수가 된다고 해.',
      ],
      answer: 2,
      left: 'x=0에서 y가 둘',
      right: '원 전체에서는 x=0에 y=4, −4가 모두 존재해. 그래서 y를 x의 함수로 나타내지 못해.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: 'y=±(x−2)가 함수가 아닌 이유는?',
      options: [
        '이상한 점은 x=2 하나라고 보면 돼.',
        'x≠2인 모든 x에서 y가 둘이야.',
        'x가 음수가 될 수 있어서 함수가 아니야.',
        '그래프가 직선 두 개라서 함수가 아니야.',
        'y가 0이 될 수도 있어서 함수가 아니야.',
      ],
      answer: 2,
      left: 'x≠2마다 y가 둘',
      right: 'x가 2가 아닌 모든 값에서 +와 − 두 값이 생겨. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: 'y²=(x−1)²에서 맞는 말은?',
      options: [
        'y는 언제나 x−1 하나만 나온다고 봐.',
        'y는 언제나 1−x 하나만 나온다고 봐.',
        'x≠1에서 y는 x−1과 그 반대, 둘이야.',
        '식을 고치지 않아도 함수로 볼 수 있어.',
        '정의역으로 쓸 수 있는 수가 하나도 없어.',
      ],
      answer: 3,
      left: 'x≠1에서 y가 둘',
      right: '제곱을 풀면 y=±(x−1)이므로 x≠1에서 두 y가 생겨. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: '|y|=x+2가 함수가 아닌 이유는?',
      options: [
        'x=−2에서는 y가 0 하나로만 정해져.',
        'x가 −2보다 크면 y는 양수와 음수, 둘이야.',
        '절댓값이 보인다는 이유만으로 함수가 아니야.',
        'x가 음수가 될 수 있어서 함수가 아니야.',
        'y가 양수가 될 수 있어서 함수가 아니야.',
      ],
      answer: 2,
      left: 'x>−2에서 부호가 둘',
      right: 'x>−2에서는 |y|가 양수이므로 y가 양수와 음수 두 값으로 나뉘어. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: '이 중에서 y가 x의 함수인 식은?',
      options: ['y²=x+4', 'x=y²+1', 'x²+y²=9', 'y=√(x+1), x≥−1', '|y|=x'],
      answer: 4,
      left: '제곱근은 x마다 y 하나',
      right:
          '제곱근 식은 x≥−1에서 각 x에 음이 아닌 값 하나가 정해지므로 함수야. '
          '나머지는 어떤 x에서 y가 두 개 생겨.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: '이 중에서 y가 x의 함수가 아닌 식은?',
      options: ['y=3x−2', 'y=x²−4x', 'y=|x+1|', 'y³=x', 'y²=x²+1'],
      answer: 5,
      left: '모든 x에서 y가 둘',
      right:
          'y²=x²+1이면 모든 x에서 양의 값과 음의 값 두 개가 생겨. '
          '나머지 식은 x 하나에 y가 하나만 나와.',
    ),
    _FnItem(
      typeId: 'expr',
      stem:
          '〈보기〉에서 y를 x의 함수로 나타낼 수 있는 식만을 있는 대로 고른 것은?\n'
          'ㄱ. y²=x²  ㄴ. x²y=4  ㄷ. y=|x−2|',
      options: ['ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄱ, ㄴ, ㄷ', 'ㄴ, ㄷ', 'ㄴ'],
      answer: 4,
      left: 'x를 정했을 때 y가 하나인지',
      right:
          'ㄱ은 x≠0에서 y가 ±x 두 개라 함수가 아니야. ㄴ은 y=4/x², ㄷ은 y=|x−2|라서 각각 y가 하나야. 따라서 ㄴ, ㄷ이야.',
    ),
    _FnItem(
      typeId: 'expr',
      stem: '같은 x에서 y가 둘 생길 수 있는 식은?',
      options: ['y=2x+5', 'y=x²−1', 'y=|x−3|', 'x=y²−2', 'y=x³+x'],
      answer: 4,
      left: 'y에 대해 풀면 부호가 둘',
      right: 'x=y²−2를 y에 대해 보면 y가 양수와 음수 두 값으로 가능해. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '함수 f(x)=(2x+1)/(x²−x−6)의 정의역에 속하지 않는 모든 실수 x의 합은?',
      options: ['−5', '−1', '1', '2', '5'],
      answer: 3,
      left: '분모 (x−3)(x+2)=0',
      right: '분모가 0인 x=3, −2가 정의역에서 빠져. 두 값의 합은 1이야.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '함수 f(x)=(x+1)/(x²−6x+k)의 정의역에서 제외되는 x가 2와 b일 때 k+b의 값은?',
      options: ['6', '8', '10', '12', '14'],
      answer: 4,
      left: '분모의 두 근이 2와 b',
      right:
          'x=2를 분모에 넣으면 4−12+k=0이라 k=8이야. 분모는 (x−2)(x−4)이므로 b=4, 따라서 k+b=12야.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '정의역 X={1,2,3}에서 이 식이 함수가 되려면 a는?\nf(x)=(1)/(x−a)',
      options: ['a=1', 'a=2', 'a=3', 'a∉{1,2,3}', '모든 실수 a'],
      answer: 4,
      left: '정의역의 x에서 분모 ≠ 0',
      right: '정의역의 어떤 x에서도 분모가 0이 되면 안 되므로 a는 1, 2, 3이 아니어야 해.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '정의역이 모든 실수일 때 이 식이 함수가 되려면 a는?\nf(x)=(1)/(x²+a)',
      options: ['a<0', 'a=0', 'a>0', 'a≤0', '모든 a'],
      answer: 3,
      left: 'x²+a가 0이 되지 않음',
      right: 'x²≥0이므로 x²+a가 모든 실수 x에서 0이 되지 않으려면 a>0이어야 해.',
    ),
    _FnItem(
      typeId: 'rational',
      stem:
          '이 표에서 치역은?\n'
          'x: −2, −1, 0, 1\n'
          'f(x): 3, 1, 0, 1',
      options: [
        '치역은 {0,1,3}',
        '치역은 {−2,−1,0,1}',
        '치역은 {1,3}',
        '치역은 {0,1,2,3}',
        '치역은 모든 실수',
      ],
      answer: 1,
      left: '나온 f(x)만 모으기',
      right:
          '표에서 실제로 나온 함수값은 3, 1, 0, 1이야. '
          '중복을 한 번만 쓰면 치역은 {0,1,3}이야.',
    ),
    _FnItem(
      typeId: 'rational',
      stem:
          '이 표의 정의역과 치역은?\n'
          'x: −2, −1, 0, 1\n'
          'f(x): 4, 1, 0, 1',
      options: [
        '정의역 {−2,−1,0,1}, 치역 {0,1,4}',
        '정의역 {0,1,4}, 치역 {−2,−1,0,1}',
        '정의역 {−2,−1,0,1}, 치역 {1,4}',
        '정의역은 실수 전체, 치역은 {0,1,4}',
        '정의역과 치역이 모두 실수 전체',
      ],
      answer: 1,
      left: 'x가 정의역, 나온 값이 치역',
      right: '표의 x 네 개가 정의역이고, 실제 함수값 4, 1, 0, 1에서 중복을 지우면 치역은 {0,1,4}야.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '이 식의 정의역은?\nf(x) = (x−2) / ((x−2)(x+1))',
      options: [
        '실수 전체로 잡아도 돼.',
        'x가 −1만 아니면 돼.',
        'x가 2만 아니면 돼.',
        'x가 −1도 2도 아니면 돼.',
        'x가 2보다 크기만 하면 돼.',
      ],
      answer: 4,
      left: '약분 전의 0을 뺀다',
      right: '약분되더라도 원래 식에서 분모가 0이 되는 x=2와 x=−1은 정의역에서 제외돼.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '정의역 X={−2,−1,1,2}에서 f(x)=x²−1일 때 치역은?',
      options: [
        '치역은 {0,3}',
        '치역은 {−2,−1,1,2}',
        '치역은 {1,3}',
        '치역은 {0,1,3}',
        '치역은 모든 실수',
      ],
      answer: 1,
      left: '집합의 x에서 나온 값',
      right:
          'x=−2, 2에서는 f(x)=3이고 x=−1, 1에서는 f(x)=0이야. '
          '따라서 치역은 {0,3}이야.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '정의역을 실수 전체로 잡아도 되는 식은?',
      options: [
        'f(x)=(1)/(x)',
        'f(x)=(1)/(x²−1)',
        'f(x)=(1)/(x²+1)',
        'f(x)=(x)/(x−2)',
        'f(x)=(1)/((x−3)²)',
      ],
      answer: 3,
      left: '분모 x²+1은 0이 아님',
      right: 'x²+1은 0이 되지 않으므로 모든 실수에서 정의돼. 나머지는 분모가 0이 되는 x가 있어.',
    ),
    _FnItem(
      typeId: 'rational',
      stem: '정의역이 x≥0인 실수일 때 이 식이 함수가 되려면 a는?\nf(x)=(1)/(x+a)',
      options: ['a<0', 'a=0', 'a>0', 'a≤0', '모든 a'],
      answer: 3,
      left: 'x=−a가 정의역 밖',
      right: 'x≥0에서 x+a가 0이 되는 x=−a가 정의역에 들어오지 않으려면 a>0이어야 해.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '이 구간식에 대해 맞는 말은?\n'
          'f(x) = ⎧ x+1  (x<0)\n'
          '       ⎩ 2x   (x≥0)',
      options: [
        '빈 구간이 있어서 함수가 아니야.',
        '모든 실수 x에 값이 하나씩 있어 함수야.',
        'x=0에서 값이 두 개라 함수가 아니야.',
        'x<0에서는 값이 없어서 함수가 아니야.',
        '식이 두 개라서 그것만으로 함수가 아니야.',
      ],
      answer: 2,
      left: '구간이 겹치지 않고 빈틈이 없음',
      right: 'x<0과 x≥0은 겹치지 않고 모든 실수를 덮으므로 각 x가 정확히 한 식을 사용해. 그래서 함수야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '이 구간식에 대해 맞는 말은?\n'
          'f(x) = ⎧ x+1  (x≤1)\n'
          '       ⎩ 2x   (x≥1)',
      options: [
        'x=1에서 값이 둘이라 함수가 아니야.',
        'x=1에서 두 식 모두 2라서 함수야.',
        'x=1은 정의역에 없어서 함수가 아니야.',
        '구간이 겹치면 그것만으로 함수가 아니야.',
        '치역이 둘이라는 이유만으로 함수가 아니야.',
      ],
      answer: 2,
      left: '경계에서 두 식의 값이 같음',
      right:
          'x=1이 두 조건에 모두 들어가지만, 첫 식은 1+1=2, 둘째 식은 2·1=2야. '
          '최종 함수값은 하나이므로 함수야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '이 구간식이 함수가 아닌 이유는?\n'
          'f(x) = ⎧ x+1  (x≤1)\n'
          '       ⎩ 3x   (x≥1)',
      options: [
        'x=0에서는 값이 없어서 그래.',
        'x=1에서 2와 3이 같이 나와.',
        'x>1에서는 값이 없어서 그래.',
        '일차식이라는 이유만으로 함수가 아니야.',
        'y가 음수라는 이유만으로 함수가 아니야.',
      ],
      answer: 2,
      left: 'x=1에서 값이 둘',
      right: 'x=1에서 첫 식은 2, 둘째 식은 3이므로 하나의 x에 서로 다른 y 두 개가 생겨. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '정의역이 모든 실수일 때 다음 관계가 함수가 아닌 이유는?\n'
          'f(x) = ⎧ x+1  (x<1)\n'
          '       ⎩ 2x   (x>1)',
      options: [
        'x=1에서 함수값이 없어.',
        'x=1에서는 값이 둘이라서 그래.',
        'x<1에서는 값이 둘이라서 그래.',
        'x>1에서는 값이 둘이라서 그래.',
        '식이 두 개라서 함수가 아니야.',
      ],
      answer: 1,
      left: 'x=1이 어느 구간에도 없음',
      right: 'x=1은 어느 조건에도 포함되지 않아 정의역의 한 값에 함수값이 없어. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '이 구간식에 대해 맞는 말은?\n'
          'f(x) = ⎧ 2x+1  (x≤0)\n'
          '       ⎩ x²+3 (x>0)',
      options: [
        'x=0에서 두 식을 같이 써서 함수가 아니야.',
        '모든 실수에서 각 x의 값이 하나라 함수야.',
        'x>0에서는 값이 둘이라 함수가 아니야.',
        '이차식이라는 이유만으로 함수가 아니야.',
        '치역이 공역과 달라서 함수가 아니야.',
      ],
      answer: 2,
      left: '경계는 첫 식만',
      right: '경계 x=0은 첫 식에만 포함되고, 그 외에도 각 x가 정확히 하나의 식을 사용해. 그래서 함수야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '다음 관계가 모든 실수에서 함수가 되도록 하는 a의 값은?\n'
          'f(x) = ⎧ x+1   (x≤a)\n'
          '       ⎩ 2x−1  (x≥a)',
      options: ['0', '1', '2', '3', '모든 실수'],
      answer: 3,
      left: '경계 x=a에서 값이 같음',
      right: '겹치는 x=a에서 두 식의 값이 같아야 하므로 a+1=2a−1, 따라서 a=2야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '다음 관계가 모든 실수에서 함수가 되도록 하는 a의 값은?\n'
          'f(x) = ⎧ 3x−2   (x≤a)\n'
          '       ⎩ −x+14  (x≥a)',
      options: ['2', '3', '4', '5', '모든 실수'],
      answer: 3,
      left: 'x=a에서 두 식의 값이 같아야 함',
      right: '3a−2=−a+14에서 4a=16이므로 a=4야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '모든 실수에서 함수인 다음 f에 대하여 f(−1)의 값은?\n'
          'f(x) = ⎧ ax−3  (x≤2)\n'
          '       ⎩ −x+7  (x≥2)',
      options: ['−9', '−7', '−5', '5', '7'],
      answer: 2,
      left: 'x=2에서 a를 정한 뒤 f(−1) 계산',
      right: '2a−3=−2+7=5이므로 a=4야. −1≤2이므로 f(−1)=4·(−1)−3=−7이야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '이 구간식이 함수가 아닌 이유는?\n'
          'f(x) = ⎧ x    (x≤0)\n'
          '       ⎩ x+2  (x≥−1)',
      options: [
        '[−1,0]에서 두 식이 겹치고 값이 달라.',
        'x=0만 보면 값이 하나도 없어.',
        'x가 −1보다 작으면 값이 없어.',
        '식이 두 개라서 그것만으로 함수가 아니야.',
        'x가 음수라서 그것만으로 함수가 아니야.',
      ],
      answer: 1,
      left: '겹친 구간에서 값이 다름',
      right: '−1≤x≤0에서 두 조건이 겹치며 두 식 x와 x+2가 서로 다른 값을 주므로 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'piece',
      stem:
          '이 구간식에 대해 맞는 말은?\n'
          'f(x) = ⎧ x²   (x<0)\n'
          '       ⎨ −x   (x=0)\n'
          '       ⎩ x+1  (x>0)',
      options: [
        '겹치거나 빈 곳이 있어서 함수가 아니야.',
        'x=0에서는 값이 없어서 함수가 아니야.',
        '각 실수가 조건 하나에만 들어가 함수야.',
        '식이 세 개라서 그것만으로 함수가 아니야.',
        'x<0에서는 y가 둘이라 함수가 아니야.',
      ],
      answer: 3,
      left: '세 구간이 실수를 나누어 덮음',
      right: 'x<0, x=0, x>0이 서로 겹치지 않고 모든 실수를 덮으므로 함수야. x=0에서는 −x=0 하나야.',
    ),
    _graphYes('line', '직선', '기울기가 양수인 직선이라서 x, y 모두 모든 실수야.', 5, [
      '정의역이 x≥0이다',
      '치역이 y≥0이다',
      'x가 커지면 y가 작아진다',
      '세로선과 두 번 만나는 곳이 있다',
      '정의역과 치역이 모두 실수 전체이다',
    ]),
    _graphYes(
      'upParabola',
      '위로 열린 포물선',
      'x마다 y가 하나야. 꼭짓점보다 아래의 y는 나오지 않아.',
      2,
      [
        '치역이 실수 전체이다',
        '정의역은 실수 전체이고 치역은 꼭짓점 아래쪽에 한계가 있다',
        '정의역이 x≥0이다',
        '치역에 위쪽 한계가 있다',
        'x와 −x에서 y가 달라서 함수가 아니다',
      ],
    ),
    _graphYes('absX', 'y=|x|', '|x|는 0 이상이야. x<0에서도 y는 하나야.', 1, [
      '치역은 y≥0이다',
      '치역은 실수 전체이다',
      'x<0에서는 y가 둘이다',
      '치역은 y≤0이다',
      '정의역이 x≥0이다',
    ]),
    _graphYes(
      'hline',
      '가로선 y=2',
      '모든 x에서 y가 같아서 상수함수야. 이 가로선은 x축과 만나지 않아.',
      4,
      [
        '일대일함수이다',
        '정의역이 한 값뿐이다',
        'x에 따라 y가 달라진다',
        '치역이 한 값뿐인 상수함수이다',
        'x축과 두 번 만난다',
      ],
    ),
    _graphYes('pointsOk', '세 점', '세 점의 x가 모두 달라서 함수고, y도 서로 달라.', 3, [
      '정의역이 실수 전체이다',
      '치역의 원소는 두 개이다',
      '정의역의 원소가 세 개이고 함숫값이 모두 다르다',
      '세 점의 x좌표가 모두 같다',
      'x가 서로 달라서 함수가 아니다',
    ]),
    _graphYes('sqrtRay', '오른쪽 제곱근', '곡선이 원점에서 시작해 오른쪽 위로 올라가.', 5, [
      '정의역은 실수 전체이다',
      '치역은 y≤0이다',
      'x가 커지면 y가 작아진다',
      'x<0에서도 점이 있다',
      '정의역은 x≥0, 치역은 y≥0이다',
    ]),
    _graphYes('cubic', '세제곱 곡선', '세제곱 곡선은 원점을 지나며 계속 올라가.', 2, [
      'x축과 만나지 않는다',
      'x가 커질수록 y도 계속 커진다',
      '치역에 아래쪽 한계가 있다',
      'x와 −x에서 y가 같다',
      'x>0에서만 점이 있다',
    ]),
    _graphYes('step', '계단', '세 가로 선분 사이에 비어 있는 x 구간이 있어.', 1, [
      '정의역에 점이 없는 x 구간이 있고 함숫값은 세 가지이다',
      '정의역은 실수 전체이다',
      '함숫값은 한 가지뿐이다',
      '세로선과 두 번 만나는 곳이 있다',
      '치역이 y≥0이다',
    ]),
    _graphYes('onePoint', '점 하나', 'x가 하나이고 y도 하나라서 함수야.', 4, [
      '함수가 아니다',
      '정의역이 실수 전체이다',
      '치역이 실수 전체이다',
      '정의역의 원소가 하나뿐인 함수이다',
      '치역에 원소가 없다',
    ]),
    _graphYes('rayLine', '오른쪽 위로 가는 반직선', '원점이 속이 빈 점이라 x=0은 정의역에 없어.', 3, [
      '정의역은 x≥0이다',
      '치역은 y<0이다',
      '정의역은 x>0이고 원점은 포함되지 않는다',
      '정의역은 실수 전체이다',
      '원점에서 y가 둘이다',
    ]),
    _FnItem(
      typeId: 'value',
      stem: 'f(x)=2x+1일 때 f(3)의 값은?',
      options: ['5', '6', '7', '8', '4'],
      answer: 3,
      left: '3을 식에 넣음',
      right: 'f(3)=2·3+1=7이야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: 'f(x)=x²−1일 때 f(−2)의 값은?',
      options: ['−3', '5', '3', '−5', '4'],
      answer: 3,
      left: '−2를 제곱한 뒤 1을 뺌',
      right: 'f(−2)=(−2)²−1=4−1=3이야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: '다음 표에서 f(1)의 값은?\nx: 0, 1, 2\ny: 4, 7, 4',
      options: ['0', '4', '7', '2', '11'],
      answer: 3,
      left: 'x=1의 칸을 읽음',
      right: '표에서 x=1의 함숫값은 7이야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: '순서쌍 (1,4), (2,4), (3,7)에서 f(2)의 값은?',
      options: ['1', '2', '7', '4', '3'],
      answer: 4,
      left: 'x=2인 쌍의 y',
      right: '(2,4)이므로 f(2)=4야. (1,4)와 y가 같아도 x는 달라.',
    ),
    _FnItem(
      typeId: 'value',
      stem: '순서쌍 (1,2), (1,5), (2,3)이 함수가 아닌 이유는?',
      options: [
        'y=2가 두 번 나왔다는 이유만으로 그래.',
        'x=1에 y=2와 y=5가 함께 있어서 그래.',
        '점이 세 개라는 이유만으로 함수가 아니야.',
        '2가 3에 대응한다는 이유만으로 그래.',
        '치역이 {2,3,5}라는 이유만으로 그래.',
      ],
      answer: 2,
      left: 'x=1에 y가 둘',
      right: '(1,2)와 (1,5)는 같은 x에 y가 둘이야. 그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: '순서쌍 (1,2), (3,2), (4,5)에서 맞는 말은?',
      options: [
        '같은 y가 있어서 함수가 아니야.',
        '함수이고 치역은 {2,5}야.',
        '함수이고 치역은 {1,3,4}야.',
        '점이 세 개라서 함수가 아니야.',
        '정의역은 {2,5}라고 봐야 해.',
      ],
      answer: 2,
      left: 'x는 다르고 나온 y는 2와 5',
      right: 'x는 1, 3, 4로 서로 달라. 나온 y는 2와 5이므로 함수이고 치역은 {2,5}이야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: 'f(x)=|x−2|일 때 f(0)의 값은?',
      options: ['0', '−2', '2', '4', '1'],
      answer: 3,
      left: '0에서 2까지의 거리',
      right: 'f(0)=|0−2|=2야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: '다음 중 함수인 순서쌍은?',
      options: [
        '(1,2), (1,4)',
        '(2,3), (2,5), (4,5)',
        '(0,1), (1,1), (2,4)',
        '(3,0), (3,1)',
        '(−1,2), (−1,3), (0,2)',
      ],
      answer: 3,
      left: 'x가 0, 1, 2로 서로 다름',
      right: '(0,1), (1,1), (2,4)는 x가 서로 달라. 나머지는 같은 x에 y가 둘이야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: '순서쌍 (0,1), (2,1), (3,4)의 정의역은?',
      options: ['{1,4}', '{0,2,3}', '{0,1,2,3,4}', '{1}', '{2,3}'],
      answer: 2,
      left: '정의역은 나온 x',
      right: '쌍의 앞자리는 0, 2, 3이야. 정의역은 {0,2,3}이야.',
    ),
    _FnItem(
      typeId: 'value',
      stem: 'f(x)=x²이고 정의역이 {−1,0,2}일 때 치역은?',
      options: ['{−1,0,2}', '{0,1,4}', '{1,4}', '{0,4}', '{−1,0,4}'],
      answer: 2,
      left: '넣은 값의 제곱을 모음',
      right: 'f(−1)=1, f(0)=0, f(2)=4이므로 치역은 {0,1,4}이야.',
    ),
    _FnItem(
      typeId: 'model',
      stem: '다음 함수모형 중 함수인 것은?',
      options: [
        '1 > f(1) > 2, 1 > f(1) > 3, 2 > f(2) > 4',
        '1 > f(1) > 2, 2 > f(2) > 2, 3 > f(3) > 4',
        '1 > f(1) > 2, 2 > f(2) > 3, 3의 오른쪽이 없음',
        '1 > f(1) > 2, 1 > f(1) > 4, 2 > f(2) > 3',
        '1의 오른쪽이 없음, 2 > f(2) > 3, 3 > f(3) > 4',
      ],
      answer: 2,
      left: '왼쪽마다 오른쪽 하나',
      right:
          '1은 2를, 2는 2를, 3은 4를 하나씩 골랐어. '
          '같은 2가 두 번 선택받아도 왼쪽마다 오른쪽이 하나이므로 함수야.',
    ),
    _FnItem(
      typeId: 'model',
      stem:
          '함수모형이 1 > f(1) > a, 2 > f(2) > b, 3 > f(3) > a이고 '
          '공역이 {a,b,c}일 때 치역은?',
      options: ['{a,b,c}', '{1,2,3}', '{a,b}', '{a}', '{b,c}'],
      answer: 3,
      left: '선택받은 a와 b',
      right:
          '선택받은 원소는 a와 b야. c는 공역에 남아 있어도 치역에는 들어가지 않아. '
          '치역은 {a,b}이야.',
    ),
    _FnItem(
      typeId: 'model',
      stem: '다음 함수모형 중 함수가 아닌 것은?',
      options: [
        'a > f(a) > 1, b > f(b) > 1, c > f(c) > 2',
        'p > f(p) > s, q > f(q) > t, r > f(r) > s',
        '1 > f(1) > m, 2 > f(2) > m, 3 > f(3) > n',
        'a > f(a) > 3, a > f(a) > 5, b > f(b) > 3',
        'k > f(k) > 4, m > f(m) > 4, n > f(n) > 4',
      ],
      answer: 4,
      left: 'a의 오른쪽이 둘',
      right:
          'a의 오른쪽에 3과 5가 함께 있어. '
          '같은 왼쪽이 두 원소를 고르면 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'model',
      stem: '함수모형 2 > f(2) > 7에서 오른쪽 7은 뭐야?',
      options: [
        '정의역에서 고르는 값을 말해.',
        '선택받은 Y의 값을 말해.',
        '고르지 않고 남은 값을 말해.',
        '공역에 있는 값 전체를 말해.',
        '정의역에 있는 값의 개수를 말해.',
      ],
      answer: 2,
      left: '오른쪽은 선택받은 원소',
      right:
          '2 > f(2) > 7에서 왼쪽 2는 X의 원소이고, '
          '오른쪽 7은 그 원소가 고른 Y의 원소야.',
    ),
    _FnItem(
      typeId: 'model',
      stem: '함수모형 a > f(a) > 4에서 왼쪽 a는 뭐야?',
      options: [
        '공역에서 선택받은 값을 말해.',
        '치역에만 들어 있는 값을 말해.',
        '정의역에서 고르는 값을 말해.',
        '선택받지 못하고 남은 값을 말해.',
        '함숫값이 둘로 갈라진 값을 말해.',
      ],
      answer: 3,
      left: '왼쪽은 고르는 원소',
      right:
          'a > f(a) > 4에서 왼쪽 a는 고르는 쪽, 곧 정의역의 원소야. '
          '오른쪽 4가 선택받은 원소야.',
    ),
    _FnItem(
      typeId: 'model',
      stem:
          '함수모형 1 > f(1) > 4, 2 > f(2) > 4, 3의 오른쪽이 비어 있어. '
          '맞는 말은?',
      options: [
        '함수야. 1과 2가 같은 4를 골랐어.',
        '함수가 아니야. 3이 아무 값도 안 골랐어.',
        '함수야. 오른쪽이 비어도 된다고 봐.',
        '함수가 아니야. 4가 두 번 나왔어.',
        '함수야. 공역의 값이 하나여도 돼.',
      ],
      answer: 2,
      left: '3이 고르지 않음',
      right:
          '3의 오른쪽이 비어 있으면 그 원소는 Y의 원소를 고르지 않은 것이야. '
          '그래서 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'model',
      stem:
          '함수모형 1 > f(1) > a, 1 > f(1) > b, 2 > f(2) > a에서 '
          '맞는 말은?',
      options: [
        '함수야. a가 두 번 선택받았다고 봐.',
        '함수야. 2는 a 하나만 골랐다고 봐.',
        '함수가 아니야. 문자가 양쪽에 있어서 그래.',
        '함수가 아니야. 1이 a와 b를 같이 골랐어.',
        '함수야. 줄이 세 개라서 된다고 봐.',
      ],
      answer: 4,
      left: '1이 a와 b를 같이 고름',
      right:
          '1의 오른쪽에 a와 b가 함께 있어. '
          '한 원소가 Y의 원소를 둘 골랐으므로 함수가 아니야.',
    ),
    _FnItem(
      typeId: 'model',
      stem:
          '함수모형 1 > f(1) > c, 2 > f(2) > c, 3 > f(3) > c이고 '
          '공역이 {a,b,c}일 때 치역은?',
      options: ['{a,b,c}', '{1,2,3}', '{a,c}', '{c}', '공집합'],
      answer: 4,
      left: '선택받은 원소는 c',
      right:
          '선택받은 원소는 c뿐이야. a와 b는 공역에 남아 있고 치역에는 들어가지 않아. '
          '치역은 {c}이야.',
    ),
    _FnItem(
      typeId: 'model',
      stem: '정의역이 {1,2,3,4}인 함수모형에서 각 줄은 어떻게 적어야 해?',
      options: [
        '왼쪽마다 오른쪽이 정확히 하나야.',
        '왼쪽마다 오른쪽이 둘 이상이어야 해.',
        '오른쪽 값이 모두 달라야만 해.',
        '왼쪽 개수와 공역 개수가 같아야 해.',
        '오른쪽이 빈 줄이 있어도 괜찮아.',
      ],
      answer: 1,
      left: '왼쪽 넷이 각각 하나',
      right:
          '정의역의 1, 2, 3, 4가 각각 오른쪽을 하나씩 가져야 함수야. '
          '오른쪽이 서로 달라도 되고, 같아도 돼.',
    ),
    _FnItem(
      typeId: 'model',
      stem: '함수모형 1 > f(1) > 3, 2 > f(2) > 5, 3 > f(3) > 3일 때 f(2)는?',
      options: ['1', '2', '3', '5', '8'],
      answer: 4,
      left: '2의 오른쪽이 f(2)',
      right: '2 > f(2) > 5이므로 f(2)는 5야. 1과 3이 모두 3을 골라도 f(2)는 5야.',
    ),
    ..._mapTableFunctionItems,
    ..._codomainRangeMythItems,
  ];
}

final _mapTableFunctionItems = <_FnItem>[
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={1,2,3}, Y={a,b,c}에서 대응 1→a, 2→a, 3→b에 대한 설명으로 옳은 것은?',
    options: [
      '함수가 아니다. 같은 y가 반복된다.',
      '함수이다. 각 x에 y가 하나씩 있다.',
      '함수가 아니다. c가 쓰이지 않았다.',
      '함수가 아니다. 공역과 치역이 다르다.',
      '함수이다. 서로 다른 x는 다른 y로 간다.',
    ],
    answer: 2,
    left: '1, 2, 3의 오른쪽을 하나씩 확인',
    right: '1, 2, 3 모두 Y 안의 값을 하나씩 가져. 같은 a가 반복되어도 되고 c가 선택받지 않아도 되므로 함수야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={1,2}, Y={3,4}에서 대응 1→3, 1→4, 2→3은 함수인가?',
    options: [
      '함수이다. 모든 y가 한 번씩 나왔다.',
      '함수가 아니다. 4가 선택받았다.',
      '함수이다. 치역이 {3,4}이다.',
      '함수가 아니다. 정의역이 더 작다.',
      '함수가 아니다. 1에 y값이 둘이다.',
    ],
    answer: 5,
    left: 'x=1의 오른쪽이 둘',
    right: 'x=1에 3과 4가 함께 대응하므로 한 x의 y값이 둘이야. 따라서 함수가 아니야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={−1,0,1}, Y={0,1}에서 대응 −1→1, 0→0, 1→1은 함수인가?',
    options: [
      '함수이다. 정의역의 각 원소에 값이 하나씩 있다.',
      '함수가 아니다. 1이 두 번 선택받았다.',
      '함수가 아니다. X와 Y의 원소 수가 다르다.',
      '함수가 아니다. 음수가 정의역에 있다.',
      '함수이다. 모든 함숫값이 서로 다르다.',
    ],
    answer: 1,
    left: '−1, 0, 1이 하나씩 선택',
    right: '각 x에 y가 하나씩 있어. 서로 다른 x가 같은 1을 골라도 함수야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={a,b,c}, Y={1,2}에서 대응 a→1, b→2만 주어졌을 때 옳은 것은?',
    options: [
      '함수이다. Y가 모두 선택받았다.',
      '함수이다. a와 b의 값이 다르다.',
      '함수가 아니다. c의 함숫값이 없다.',
      '함수가 아니다. 공역의 원소가 적다.',
      '함수이다. 치역과 공역이 같다.',
    ],
    answer: 3,
    left: 'c의 오른쪽이 비어 있음',
    right: '정의역의 c가 Y의 원소를 하나도 고르지 않았으므로 함수가 아니야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={1,2,3}, Y={a,b}에서 대응 1→a, 2→c, 3→b에 대한 설명은?',
    options: [
      '함수이다. 각 x에 값이 하나씩 있다.',
      '함수가 아니다. c는 공역 Y의 원소가 아니다.',
      '함수가 아니다. a와 b가 모두 선택받았다.',
      '함수이다. 치역은 {a,b,c}이다.',
      '함수가 아니다. 정의역의 원소가 더 많다.',
    ],
    answer: 2,
    left: '화살표 끝은 Y 안에 있어야 함',
    right: '2가 고른 c는 공역 Y={a,b} 안에 없으므로 X에서 Y로의 함수가 아니야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={1,2,3,4}, Y={0}에서 모든 x가 0에 대응할 때 옳은 것은?',
    options: [
      '함수가 아니다. 같은 값이 네 번 나온다.',
      '함수가 아니다. Y의 원소가 하나뿐이다.',
      '함수이다. 각 x에 0 하나가 대응한다.',
      '함수이다. 서로 다른 x의 값이 다르다.',
      '함수가 아니다. 치역이 공역과 같다.',
    ],
    answer: 3,
    left: '모든 x가 0 하나를 고름',
    right: '각 x에 함숫값 0이 정확히 하나씩 있으므로 상수함수야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: '대응표 x: 1,2,3 / y: 4,5,6이 나타내는 관계에 대한 설명은?',
    options: [
      '함수이다. 각 x의 y값이 하나씩 있다.',
      '함수가 아니다. y값이 모두 다르다.',
      '함수가 아니다. 원소가 세 개뿐이다.',
      '함수이다. 정의역과 치역이 같다.',
      '함수가 아니다. 공역이 제시되지 않았다.',
    ],
    answer: 1,
    left: '표의 각 열에서 x와 y를 한 쌍으로',
    right: '1, 2, 3에 4, 5, 6이 하나씩 대응하므로 함수야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: '대응표 x: 1,1,2 / y: 3,5,4가 함수가 아닌 이유는?',
    options: [
      'x=2의 y값이 4이기 때문이다.',
      'y값 3과 5가 다르기 때문이다.',
      'x=1에 y값 3과 5가 함께 있기 때문이다.',
      '정의역의 원소가 두 개이기 때문이다.',
      '치역의 원소가 세 개이기 때문이다.',
    ],
    answer: 3,
    left: '같은 x=1이 두 줄에 있음',
    right: 'x=1에 y=3과 y=5가 함께 대응하므로 함숫값이 하나로 정해지지 않아.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={p,q,r}, Y={1,2,3,4}에서 p→2, q→2, r→4일 때 옳은 것은?',
    options: [
      '함수가 아니며 치역은 {1,3}이다.',
      '함수이며 치역은 {2,4}이다.',
      '함수가 아니며 2는 한 번만 선택된다.',
      '함수이며 치역은 {1,2,3,4}이다.',
      '함수가 아니며 r의 값이 없다.',
    ],
    answer: 2,
    left: 'p, q, r은 하나씩, 실제 값은 2와 4',
    right: '각 x에 값이 하나씩 있으므로 함수이고, 실제로 나온 값은 2와 4라서 치역은 {2,4}야.',
  ),
  _FnItem(
    typeId: 'map_table_fn',
    stem: 'X={1,2,3}인 대응표가 함수가 되기 위한 조건으로 옳은 것은?',
    options: [
      '1, 2, 3마다 Y의 값이 정확히 하나 있어야 한다.',
      'Y의 모든 원소가 반드시 선택받아야 한다.',
      '1, 2, 3의 함숫값은 모두 달라야 한다.',
      'X와 Y의 원소 수가 반드시 같아야 한다.',
      '치역과 공역은 반드시 같은 집합이어야 한다.',
    ],
    answer: 1,
    left: '정의역 원소마다 정확히 하나',
    right: '함수의 조건은 정의역의 각 원소가 공역 안의 값을 정확히 하나씩 갖는 것이야.',
  ),
];

final _codomainRangeMythItems = <_FnItem>[
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: 'X={1,2}, Y={3,4,5}, f(1)=3, f(2)=4일 때 공역과 치역에 대한 설명으로 옳은 것은?',
    options: [
      '치역은 {3,4}이고 공역은 {3,4,5}이다.',
      '치역은 {3,4,5}이고 공역은 {3,4}이다.',
      '치역과 공역은 언제나 같다.',
      '치역에는 정의역의 원소 1, 2가 들어간다.',
      '5가 선택받지 않아 함수가 아니다.',
    ],
    answer: 1,
    left: '공역은 Y, 치역은 실제 값',
    right: '공역은 Y={3,4,5}이고 실제 함숫값은 3과 4뿐이라 치역은 {3,4}야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: 'X={1,2,3}, Y={a,b,c,d}, f(1)=a, f(2)=a, f(3)=c일 때 치역은?',
    options: ['{a,c}', '{a,a,c}', '{a,b,c,d}', '{1,2,3}', '{b,d}'],
    answer: 1,
    left: '실제로 나온 a와 c를 한 번씩',
    right: '실제 함숫값은 a, a, c이고 집합에서는 같은 a를 한 번만 적으므로 치역은 {a,c}야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: '공역이 {−1,0,1,2}이고 모든 x의 함숫값이 1일 때 치역은?',
    options: ['{−1,0,1,2}', '{1}', '{0,1}', '정의역과 같다', '공집합'],
    answer: 2,
    left: '실제로 선택받은 값은 1뿐',
    right: '모든 함숫값이 1이므로 치역은 원소 하나인 {1}이야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: '함수 f:X→Y의 치역에 대한 설명으로 옳은 것은?',
    options: [
      '정의역의 원소를 모두 모은 집합이다.',
      '공역에서 실제로 선택받은 원소의 집합이다.',
      '공역보다 항상 원소가 많은 집합이다.',
      '공역과 언제나 같은 집합이다.',
      '함수의 식에 들어 있는 계수의 집합이다.',
    ],
    answer: 2,
    left: '치역은 실제 함숫값의 집합',
    right: '공역 Y 중에서 정의역의 원소가 실제로 고른 값만 모은 집합이 치역이야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: '함수 f:X→Y에서 언제나 성립하는 포함 관계는?',
    options: ['정의역⊂치역', '공역⊂치역', '치역⊂공역', '공역⊂정의역', '정의역=공역'],
    answer: 3,
    left: '함숫값은 Y 안에서 나옴',
    right: '모든 함숫값은 공역 Y의 원소이므로 치역은 공역의 부분집합이야. 같을 수도 있어.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: 'X={0,1,2}, Y={0,1,2,3,4}, f(x)=x²일 때 치역은?',
    options: ['{0,1,4}', '{0,1,2,3,4}', '{0,1,2}', '{1,4}', '{0,2,4}'],
    answer: 1,
    left: '0², 1², 2²를 모음',
    right: 'f(0)=0, f(1)=1, f(2)=4이므로 치역은 {0,1,4}야. Y 전체는 공역이야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: 'X={−1,0,1}, Y={0,1}, f(x)=x²일 때 옳은 것은?',
    options: [
      '치역과 공역은 모두 {0,1}이다.',
      '치역은 {−1,0,1}이다.',
      '공역은 {−1,0,1}이다.',
      'f(−1)=f(1)이므로 함수가 아니다.',
      '치역은 {1}이다.',
    ],
    answer: 1,
    left: '실제 값 0과 1이 공역을 모두 채움',
    right: '함숫값은 1, 0, 1이라 치역은 {0,1}이고, 공역 Y도 {0,1}이야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: '치역이 공역보다 작은 함수에 대한 설명으로 옳은 것은?',
    options: [
      '함수가 될 수 없다.',
      '정의역에 값이 없는 원소가 있다.',
      '공역에 선택받지 못한 원소가 있을 수 있다.',
      '한 x에 y가 둘 이상 있다.',
      '정의역과 공역의 원소 수가 같다.',
    ],
    answer: 3,
    left: '공역에 남는 원소는 허용',
    right: '치역이 공역보다 작다는 것은 공역에 선택받지 못한 원소가 있다는 뜻일 뿐이야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: '함수 f:X→Y에서 Y를 부르는 이름은?',
    options: ['정의역', '치역', '공역', '함숫값', '순서쌍'],
    answer: 3,
    left: 'Y는 선택받을 수 있는 전체 집합',
    right: '미리 정해 둔 도착 집합 Y를 공역이라고 해. 실제로 선택받은 부분은 치역이야.',
  ),
  _FnItem(
    typeId: 'codomain_range_myth',
    stem: '공역과 치역이 같은 경우에 대한 설명으로 옳은 것은?',
    options: [
      '공역의 모든 원소가 적어도 한 번 선택받았다.',
      '정의역과 공역의 원소 수가 반드시 같다.',
      '함숫값이 모두 서로 달라야 한다.',
      '모든 x가 같은 y를 골라야 한다.',
      '이 관계는 함수가 될 수 없다.',
    ],
    answer: 1,
    left: '공역을 빠짐없이 실제 값으로 사용',
    right: '치역과 공역이 같다는 것은 공역의 모든 원소가 실제 함숫값으로 적어도 한 번 나왔다는 뜻이야.',
  ),
];

_FnItem _graphYes(
  String sketch,
  String caption,
  String right,
  int answer,
  List<String> options,
) {
  return _FnItem(
    typeId: 'yesGraph',
    stem: '이 그래프가 나타내는 함수에 대해 옳은 것은?',
    options: options,
    answer: answer,
    left: '세로선으로 그래프를 살펴봐.',
    right: right,
    sketch: sketch,
    sketchCaption: caption,
  );
}

_FnItem _graph(
  String sketch,
  String caption,
  String right,
  int answer,
  List<String> options,
) {
  return _FnItem(
    typeId: 'graph',
    stem: '이 그래프는 y를 x의 함수로 나타내지 못한다.\n한 x에 y가 둘 이상인 x는?',
    options: options,
    answer: answer,
    left: '한 x에 y가 둘 이상인 구간을 그림에서 찾아.',
    right: right,
    sketch: sketch,
    sketchCaption: caption,
  );
}

class _FnItem {
  const _FnItem({
    required this.typeId,
    required this.stem,
    required this.options,
    required this.answer,
    required this.left,
    required this.right,
    this.sketch,
    this.sketchCaption,
  });

  final String typeId;
  final String stem;
  final List<String> options;
  final int answer;
  final String left;
  final String right;
  final String? sketch;
  final String? sketchCaption;

  MathProblem toProblem() {
    final visibleOptions = options;
    final formalStem = _formalStem(stem);
    final formalOptions = [
      for (final option in visibleOptions) _formalOption(option),
    ];
    final correctText = formalOptions[answer - 1];
    final buf = StringBuffer(formalStem.trimRight());
    for (var i = 0; i < formalOptions.length; i++) {
      buf
        ..writeln()
        ..write('${i + 1}. ${formalOptions[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$answer',
      explanation: DualPaneText.encode(
        '【이 문제 풀이】\n묻는 것: ${formalStem.split('\n').first}\n볼 것: $left',
        '① 문제의 조건과 대응을 확인해.\n'
            '② $right\n'
            '③ 따라서 ${_answerSentence(correctText)}\n'
            '※ 같은 값이 반복되는지보다 각 x가 하나를 고르는지를 먼저 봐.',
        polish: false,
      ),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
      geometryExtras: sketch == null
          ? null
          : GeometryDiagramExtras(
              kind: GeometryDiagramKind.relationSketch,
              labels: [sketch!, sketchCaption ?? sketch!],
              role: GeometryDiagramRole.essential,
            ),
    );
  }
}

String _formalStem(String text) {
  var value = text.trimRight();
  final lines = value.split('\n');
  lines[0] = _formalQuestionLine(lines[0]);
  return lines.join('\n');
}

String _formalQuestionLine(String line) {
  var value = line.trimRight();
  if (value.endsWith('해?')) {
    return '${value.substring(0, value.length - 2)}것인가?';
  }
  if (value.endsWith('야?')) {
    return '${value.substring(0, value.length - 2)}인가?';
  }
  if (value.endsWith('뭐야?')) {
    return '${value.substring(0, value.length - 3)}무엇인가?';
  }
  if (value.endsWith('인가?') || value.endsWith('것인가?') || value.endsWith('고르시오.')) {
    return value;
  }
  if (value.endsWith('?')) return value;
  if (!value.endsWith('.') && !value.endsWith('다') && !value.endsWith('까?')) {
    // leave statements
  }
  return value;
}

String _formalOption(String text) {
  var value = text.trim();
  value = value.replaceAll('이야.', '이다.');
  value = value.replaceAll('이야', '이다');
  value = value.replaceAll('아니야.', '아니다.');
  value = value.replaceAll('아니야', '아니다');
  value = value.replaceAll('해야 해.', '해야 한다.');
  value = value.replaceAll('해야 해', '해야 한다');
  value = value.replaceAll('되면 돼.', '되면 된다.');
  value = value.replaceAll('보면 돼.', '보면 된다.');
  value = value.replaceAll('고르면 돼.', '고르면 된다.');
  value = value.replaceAll('확인해.', '확인한다.');
  value = value.replaceAll('찾아.', '찾는다.');
  value = value.replaceAll('말해.', '말한다.');
  if (value.endsWith('해.')) {
    value = '${value.substring(0, value.length - 2)}한다.';
  }
  if (value.endsWith('야.')) {
    value = '${value.substring(0, value.length - 2)}다.';
  }
  if (value.endsWith('거야.')) {
    value = '${value.substring(0, value.length - 3)}것이다.';
  }
  if (value.endsWith('그래.')) {
    value = '${value.substring(0, value.length - 3)}그렇다.';
  }
  if (!RegExp(r'[.!?다]$').hasMatch(value) &&
      !value.contains('→') &&
      value.length > 2 &&
      !RegExp(r'^\d').hasMatch(value) &&
      !value.startsWith('{') &&
      !value.startsWith('a') &&
      value != '공역' &&
      value != '정의역' &&
      value != '치역' &&
      value != '함숫값' &&
      value != '순서쌍') {
    // short labels left as-is
  }
  return value;
}

String _answerSentence(String text) {
  var value = text.trim();
  if (RegExp(r'[.!?]$').hasMatch(value)) return value;
  if (!value.endsWith('다') && !value.endsWith('요')) value = '$value이다';
  return '$value.';
}
