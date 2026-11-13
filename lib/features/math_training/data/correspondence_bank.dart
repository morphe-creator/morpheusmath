import 'dart:math';

import 'package:morpheusmath/features/math_training/data/correspondence_generators.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/correspondence_practice.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수3 연습 문항. 고정 문항과 파라미터 생성기를 섞고, 보기의 위치는 문제마다 다시 정한다.
/// 문제와 보기는 문어체(~다.)로 보여 주고, 해설은 반말을 그대로 둔다.
class CorrespondenceBank {
  CorrespondenceBank._();

  static List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) {
    if (count <= 0) return const [];
    final ids = CorrespondencePractice.parseTypeIds(typeId);
    final selectedIds =
        (ids.isEmpty
              ? [for (final t in CorrespondencePractice.types) t.id]
              : [...ids])
          ..shuffle(random);
    final base = count ~/ selectedIds.length;
    final extra = count % selectedIds.length;
    final used = <String>{};
    final picked = <_CrItem>[];
    for (var i = 0; i < selectedIds.length; i++) {
      final need = base + (i < extra ? 1 : 0);
      picked.addAll(_pick(selectedIds[i], need, random, used));
    }
    final shown = [for (final item in picked) item.toProblem()];
    shown.shuffle(random);
    return FunctionDefinitionBank.arrange(shown, random);
  }

  /// 유형 하나에서 묻는 방식을 돌려 가며 [need]개를 뽑는다. 같은 발문은 한 번만 쓴다.
  static List<_CrItem> _pick(
    String typeId,
    int need,
    Random random,
    Set<String> used,
  ) {
    final fixedList = [
      for (final item in _items)
        if (item.typeId == typeId) item,
    ];
    final out = <_CrItem>[];
    // 고정 문항은 유형마다 덱을 돌려 가며 회차마다 일정 몫을 보장한다.
    final take = FixedDeck.take(
      'cr:$typeId',
      fixedList.length,
      FixedDeck.quota(need, fixedList.length, random),
      random,
      (i) => !used.contains(CorrespondenceGenerators.stemKey(fixedList[i].stem)),
    );
    for (final i in take) {
      used.add(CorrespondenceGenerators.stemKey(fixedList[i].stem));
      out.add(fixedList[i]);
    }
    final groups = <String, List<_CrItem>>{};
    final seen = <String>{
      for (final item in fixedList) CorrespondenceGenerators.stemKey(item.stem),
    };
    for (final item in _generatedItems(typeId, random)) {
      final key = CorrespondenceGenerators.stemKey(item.stem);
      if (used.contains(key) || !seen.add(key)) continue;
      groups.putIfAbsent(item.mode, () => []).add(item);
    }
    final order = groups.keys.toList()..shuffle(random);
    for (final list in groups.values) {
      list.shuffle(random);
    }
    while (out.length < need) {
      var added = false;
      for (final mode in order) {
        final list = groups[mode]!;
        if (list.isEmpty) continue;
        final item = list.removeLast();
        used.add(CorrespondenceGenerators.stemKey(item.stem));
        out.add(item);
        added = true;
        if (out.length == need) break;
      }
      if (!added) break;
    }
    if (out.length < need) {
      final rest = [
        for (final item in fixedList)
          if (!used.contains(CorrespondenceGenerators.stemKey(item.stem))) item,
      ]..shuffle(random);
      for (final item in rest) {
        if (out.length >= need) break;
        used.add(CorrespondenceGenerators.stemKey(item.stem));
        out.add(item);
      }
    }
    return out;
  }
  static List<MathProblem> fixedPoolForAudit() => [
    for (final item in _items) item.toProblem(),
  ];

  /// 시험·측정용: 생성 문항과 고정 문항의 묻는 방식 이름별 개수.
  static Map<String, int> modeCountsForAudit(String typeId, Random random) {
    final out = <String, int>{};
    for (final item in [
      for (final item in _items)
        if (item.typeId == typeId) item,
      ..._generatedItems(typeId, random),
    ]) {
      out[item.mode] = (out[item.mode] ?? 0) + 1;
    }
    return out;
  }
  static final _items = <_CrItem>[
    _cr(
      typeId: 'meaning',
      stem: '일대일대응의 뜻으로 옳은 것은?',
      correct: '일대일함수이고 치역이 공역과 같다',
      wrong: [
        '일대일함수이면 일대일대응이다',
        '치역과 공역이 같으면 일대일대응이다',
        '함수이면 일대일대응이다',
        '그래프가 직선이면 일대일대응이다',
      ],
      left: '일대일, 그리고 치역 = 공역',
      right:
          '일대일함수이면서 치역이 공역과 같으면 일대일대응이야. '
          '일대일이라는 것만으로, 또는 치역이 공역과 같다는 것만으로는 부족해.',
    ),
    _cr(
      typeId: 'meaning',
      stem: '다음 중 일대일대응의 뜻과 맞지 않는 것은?',
      correct: '치역이 공역보다 작아도 일대일대응이다',
      wrong: [
        '일대일대응이면 일대일함수이다',
        '일대일대응이면 치역이 공역과 같다',
        '공역의 원소가 모두 함숫값으로 나와야 한다',
        '서로 다른 x의 함숫값은 서로 달라야 한다',
      ],
      left: '공역에 남은 원소가 있으면 아니야',
      right:
          '치역이 공역보다 작으면 공역의 원소가 함숫값으로 나오지 않은 것이야. '
          '그러면 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'meaning',
      stem:
          '정의역이 {1,2}이고 공역이 {4,5}이며 f(1)=4, f(2)=5야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 {4,5}이다',
      wrong: [
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 공역이 둘이다',
        '치역이 {1,2}이다',
        '일대일이 아니므로 일대일대응이 아니다',
      ],
      left: '치역 {4,5} = 공역',
      right:
          'f(1)=4, f(2)=5야. x마다 값은 하나이고 함숫값이 서로 달라. '
          '치역 {4,5}가 공역과 같으므로 일대일대응이야.',
    ),
    _cr(
      typeId: 'meaning',
      stem:
          '정의역이 {1,2}이고 공역이 {4,5,6}이며 f(1)=4, f(2)=5야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일함수이지만 일대일대응은 아니다. 6이 치역에 없다',
      wrong: [
        '일대일대응이다. 화살표가 x마다 하나다',
        '함수가 아니다. 6이 남았다',
        '치역이 공역과 같다',
        '일대일이 아니다. y가 둘이다',
      ],
      left: '6이 치역에 없음',
      right:
          'f(1)=4, f(2)=5야. 함숫값이 서로 달라 일대일함수야. '
          '다만 6은 함숫값으로 나오지 않아. 치역은 {4,5}이고 공역은 {4,5,6}이야. '
          '일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'meaning',
      stem:
          '정의역이 {1,2,3}이고 공역이 {4,5}이며 f(1)=4, f(2)=5, f(3)=4야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '치역은 공역과 같지만 일대일이 아니므로 일대일대응이 아니다',
      wrong: [
        '일대일대응이다. 치역이 {4,5}이다',
        '함수가 아니다. 4가 두 번 나왔다',
        '일대일함수이고 일대일대응이다',
        '공역이 둘이라 함수가 아니다',
      ],
      left: 'f(1)=f(3)=4',
      right:
          '나온 값은 4와 5뿐이므로 치역은 {4,5}이고 공역과 같아. '
          '다만 f(1)=4, f(3)=4라서 1과 3이 다르고 일대일이 아니야. '
          '그래서 일대일대응이 아니야. 값은 하나씩이라 함수야.',
    ),
    _cr(
      typeId: 'meaning',
      stem: '일대일대응과 일대일함수의 관계로 옳은 것은?',
      correct: '일대일대응이면 일대일함수이다',
      wrong: [
        '일대일함수이면 일대일대응이다',
        '두 말은 같은 뜻이다',
        '일대일대응이면 함수가 아니다',
        '치역만 보면 일대일대응인지 안다',
      ],
      left: '일대일대응은 일대일을 포함',
      right:
          '일대일대응이면 일대일함수야. 거기에 치역이 공역과 같다는 조건이 더 있어. '
          '일대일함수만으로는 공역에 남은 원소가 있을 수 있어 일대일대응이 아닐 수 있어.',
    ),
    _cr(
      typeId: 'meaning',
      stem: '정의역이 {3}이고 공역이 {1}이며 f(3)=1일 때, 이 함수에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 서로 다른 두 x가 없고 공역의 1이 나왔다',
      wrong: [
        '정의역이 한 점이라 일대일대응이 아니다',
        '함수가 아니다. 점이 하나다',
        '치역이 공역과 달라 일대일대응이 아니다',
        '공역이 하나라 함수가 아니다',
      ],
      left: '치역 {1} = 공역',
      right:
          '정의역의 원소는 3뿐이야. 서로 다른 두 x가 없으므로 일대일이야. '
          'f(3)=1이고 공역의 1이 함숫값으로 나왔어. 치역이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'meaning',
      stem:
          '정의역이 {3}이고 공역이 {1,2}이며 f(3)=1일 때, 이 함수에 대한 설명으로 옳은 것은?',
      correct: '일대일이지만 일대일대응은 아니다. 2가 치역에 없다',
      wrong: [
        '일대일대응이다. x가 하나다',
        '함수가 아니다. 2가 남았다',
        '치역이 {1,2}이다',
        '일대일이 아니다. 공역이 둘이다',
      ],
      left: '2가 치역에 없음',
      right:
          'x는 3뿐이라 일대일이야. f(3)=1이야. '
          '2는 함숫값으로 나오지 않아 치역은 {1}이고 공역은 {1,2}이야. '
          '일대일대응은 아니야. 공역에 원소가 남았다는 이유로 함수가 아닌 것은 아니야.',
    ),
    _cr(
      typeId: 'meaning',
      stem: '일대일대응인지 확인할 때 볼 일로 옳은 것은?',
      correct: '일대일인지와 치역이 공역과 같은지를 함께 본다',
      wrong: [
        '일대일인지만 보면 된다',
        '치역이 공역과 같은지만 보면 된다',
        '그래프가 직선인지만 보면 된다',
        '정의역의 원소 개수만 보면 된다',
      ],
      left: '두 조건을 함께',
      right:
          '볼 조건은 두 가지야. 일대일인지, 그리고 치역이 공역과 같은지야. '
          '하나만 맞아도 일대일대응이 아닐 수 있어.',
    ),
    _cr(
      typeId: 'meaning',
      stem: '치역이 공역과 같아도 일대일대응이 아닐 수 있는 이유로 옳은 것은?',
      correct: '서로 다른 x의 함숫값이 같을 수 있어서',
      wrong: [
        '치역이 공역과 같으면 항상 일대일대응이라서',
        '공역이 있으면 함수가 아니라서',
        '함숫값이 양수라서',
        '정의역이 실수라서',
      ],
      left: '치역 = 공역만으로는 부족',
      right:
          '필요한 조건은 두 가지야. 치역이 공역과 같아도, '
          '서로 다른 x가 같은 함숫값을 가지면 일대일이 아니야. '
          '그러면 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {1,2,3}, 공역 {4,5,6}이고 화살표가 1→4, 2→5, 3→6이야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 {4,5,6}이다',
      wrong: [
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. y가 셋이다',
        '치역이 {1,2,3}이다',
        '6이 빠져 일대일대응이 아니다',
      ],
      left: 'y가 4, 5, 6으로 모두 나옴',
      right:
          'x는 1, 2, 3으로 서로 다르고 값은 하나씩이야. '
          'y는 4, 5, 6으로 서로 다르므로 일대일이야. '
          '치역 {4,5,6}이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {1,2,3}, 공역 {4,5,6,7}이고 화살표가 1→4, 2→5, 3→6이야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일함수이지만 일대일대응은 아니다. 7이 치역에 없다',
      wrong: [
        '일대일대응이다. y가 서로 다르다',
        '함수가 아니다. 7이 남았다',
        '치역이 {4,5,6,7}이다',
        '일대일이 아니다. y가 셋이다',
      ],
      left: '7이 치역에 없음',
      right:
          '화살표는 x마다 하나이고 y는 4, 5, 6으로 서로 달라. 일대일함수야. '
          '7은 함숫값으로 나오지 않아. 치역은 {4,5,6}이고 공역은 {4,5,6,7}이야. '
          '일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {1,2,3}, 공역 {4,5}이고 화살표가 1→4, 2→5, 3→4야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '치역은 {4,5}로 공역과 같지만 일대일이 아니라 일대일대응이 아니다',
      wrong: [
        '일대일대응이다. 치역이 공역과 같다',
        '함수가 아니다. 4가 두 번 나왔다',
        '일대일함수이다. x마다 값이 하나다',
        '치역이 {1,2,3}이다',
      ],
      left: 'f(1)=f(3)=4',
      right:
          '값은 하나씩이라 함수야. 나온 y는 4와 5라서 치역은 {4,5}이고 공역과 같아. '
          '다만 f(1)=4, f(3)=4라 일대일이 아니야. 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '화살표가 1→2, 1→5, 2→5야. 공역은 {2,5}이야. '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '함수가 아니다. x=1의 값이 둘이다',
      wrong: [
        '일대일대응이다. 치역이 공역과 같다',
        '함수이지만 일대일대응은 아니다',
        '일대일함수이다. y가 2와 5다',
        '함수이다. 5가 두 번 나와도 된다',
      ],
      left: 'x=1에서 화살표가 둘',
      right:
          'x=1에서 2로도 가고 5로도 가. 한 x의 값이 둘이야. '
          '그래서 함수가 아니야. 함수가 아니므로 일대일대응도 아니야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {0,2,5}, 공역 {3,8}이고 화살표가 0→3, 2→3, 5→8이야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '함수이지만 일대일이 아니므로 일대일대응이 아니다. 치역은 {3,8}이다',
      wrong: [
        '일대일대응이다. 치역이 공역과 같다',
        '함수가 아니다. 3이 두 번 나왔다',
        '치역이 {0,2,5}이다',
        '일대일함수이고 일대일대응이다',
      ],
      left: '0과 2의 값이 같아',
      right:
          'x는 0, 2, 5로 서로 다르고 값은 하나씩이라 함수야. '
          'f(0)=3, f(2)=3이라 일대일은 아니야. 치역은 {3,8}로 공역과 같아. '
          '그래도 일대일이 아니므로 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'arrow',
      stem: '정의역이 {1,2,3}일 때, 다음 중 일대일대응인 것은?',
      correct: '공역 {4,5,8}이고 (1,4), (2,5), (3,8)',
      wrong: [
        '공역 {4,5,8}이고 (1,4), (2,4), (3,8)',
        '공역 {4,7}이고 (1,4), (2,7), (3,4)',
        '공역 {2,5,6}이고 (1,2), (1,5), (3,6)',
        '공역 {4,5,6,8}이고 (1,4), (2,5), (3,8)',
      ],
      left: 'y가 4, 5, 8로 공역과 같음',
      right:
          '(1,4), (2,5), (3,8)은 x도 y도 서로 다르고 치역이 공역 {4,5,8}과 같아. '
          '일대일대응이야. 같은 y가 두 번 나오거나, 한 x에서 y가 둘이거나, '
          '공역에 남은 원소가 있으면 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {2,4,6}, 공역 {1,3,5}이고 함숫값이 차례로 1, 3, 5야. '
          '각 x의 값은 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 {1,3,5}이다',
      wrong: [
        '일대일이지만 5가 빠졌다',
        '함수가 아니다. 정의역이 짝수이다',
        '치역이 {2,4,6}이다',
        '일대일이 아니다. y가 홀수이다',
      ],
      left: '치역 {1,3,5} = 공역',
      right:
          'x는 2, 4, 6이고 값은 1, 3, 5야. 서로 다르므로 일대일이야. '
          '치역 {1,3,5}가 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {1,2,4}, 공역 {3,6,8}이고 화살표가 1→3, 2→6, 4→8이야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. y가 3, 6, 8로 서로 다르다',
      wrong: [
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 점이 세 개이다',
        '치역이 {1,2,4}이다',
        '8이 한 번만 나와 함수가 아니다',
      ],
      left: '치역 {3,6,8} = 공역',
      right:
          '1, 2, 4는 각각 3, 6, 8을 하나씩 골라. y가 서로 다르므로 일대일이야. '
          '치역이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {1,2,3}, 공역 {4,5,6}이고 화살표가 1→4, 2→5, 3→4야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일도 아니고 6이 치역에 없어 일대일대응이 아니다',
      wrong: [
        '일대일대응이다. 화살표가 x마다 하나다',
        '함수가 아니다. 4가 두 번 나왔다',
        '치역이 {4,5,6}이라 일대일대응이다',
        '일대일이므로 일대일대응이다',
      ],
      left: 'f(1)=f(3), 6은 없음',
      right:
          '값은 하나씩이라 함수야. f(1)=4, f(3)=4라 일대일이 아니야. '
          '6은 함숫값으로 나오지 않아 치역은 {4,5}이야. '
          '일대일도 아니고 치역도 공역과 같지 않아.',
    ),
    _cr(
      typeId: 'arrow',
      stem:
          '정의역 {1,3,5}, 공역 {2,4,9}이고 화살표가 1→2, 3→4, 5→9야. '
          '각 x의 화살표는 하나야. 이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 {2,4,9}이다',
      wrong: [
        '일대일이지만 9가 공역 밖에 있다',
        '함수가 아니다. y가 셋이다',
        '치역이 {1,3,5}이다',
        '9가 함숫값이라 일대일이 아니다',
      ],
      left: 'y가 2, 4, 9로 모두 나옴',
      right:
          'x는 1, 3, 5로 서로 다르고 y는 2, 4, 9로 서로 달라. '
          '9는 공역 안에 있어. 치역이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=2x+1을 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 실수 전체이다',
      wrong: [
        '일대일이지만 치역이 실수 전체가 아니다',
        '함수가 아니다. 기울기가 있다',
        '치역이 {1,2}이다',
        '일대일이 아니다. f(1)=3이라서',
      ],
      left: '기울기 2, 치역은 실수',
      right:
          'f(1)=3, f(2)=5, f(3)=7이야. 기울기가 0이 아니라 일대일이야. '
          '어떤 실수를 골라도 그 값이 나오는 x가 있어 치역이 실수 전체야. '
          '공역과 같으므로 일대일대응이야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          '오른쪽 그래프는 꼭짓점이 (1,−2)인 포물선 y=f(x)야. '
          '정의역과 공역은 실수 전체이고, 가로선 y=0을 그어 볼 때 옳은 것은?',
      correct: '두 점에서 만나므로 일대일이 아니고 일대일대응도 아니다',
      wrong: [
        '한 점에서 만나므로 일대일대응이다',
        '세로선과 두 번 만나 함수가 아니다',
        '포물선은 항상 일대일대응이다',
        '치역이 공역과 같으면 일대일이다',
      ],
      left: '가로선 y=0과 두 교점',
      right:
          'y=(x−1)²−2에서 y=0을 만들면 x=1±√2라서 두 점에서 만나. '
          '그래프가 함수인지는 세로선으로 보고, 일대일인지는 가로선으로 봐. '
          '두 점에서 만나므로 일대일이 아니고 일대일대응도 아니야. 그래프는 함수야.',
      marks: ['quad', '1', '1', '-2'],
    ),
    _cr(
      typeId: 'range',
      stem:
          '오른쪽 그래프는 점 (−2,1)에서 시작해 점 (−1,2)를 지나는 '
          'y=f(x)의 그래프야. 정의역은 {x | x≥−2}, 공역은 {y | y≥1}이고, '
          '가로선 y=3에 대한 설명으로 옳은 것은?',
      correct: '한 점에서 만나고 치역이 공역과 같아 일대일대응이다',
      wrong: [
        '두 점에서 만나므로 일대일이 아니다',
        '치역이 y≤1이라 공역과 다르다',
        '세로선과 두 번 만나 함수가 아니다',
        '가로선과 만나지 않아 치역이 비어 있다',
      ],
      left: '시작점 (−2,1), 증가하는 곡선',
      right:
          '그래프는 x가 커질수록 y도 커져서 가로선 y=3과 한 점에서 만나. '
          '시작점이 (−2,1)이고 위로 계속 올라가므로 치역은 {y | y≥1}이야. '
          '따라서 일대일이고 치역이 공역과 같아 일대일대응이야.',
      marks: ['sqrt', '1', '-2', '1', '1', '-1', '2'],
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=x²이고 정의역이 x≥0, 공역이 0 이상인 실수일 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 일대일이고 치역이 공역과 같다',
      wrong: [
        '일대일이지만 −1이 공역에 없다',
        '함수가 아니다. 정의역을 잘랐다',
        '치역이 실수 전체라 공역과 다르다',
        '일대일이 아니다. f(1)=f(−1)이다',
      ],
      left: '−1은 정의역 밖',
      right:
          '−1은 정의역에 없어. 이 범위에서 x가 커지면 x²도 커져 일대일이야. '
          '0 이상인 수가 모두 나오므로 치역이 공역과 같아. 일대일대응이야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=x²을 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일도 아니고 치역이 공역과 같지 않아 일대일대응이 아니다',
      wrong: [
        '일대일대응이다. 제곱은 실수에서 정해진다',
        '일대일이지만 음의 값이 안 나온다',
        '치역이 공역과 같아 일대일만 보면 된다',
        '함수가 아니다. f(1)=f(−1)이다',
      ],
      left: 'f(1)=f(−1), −1은 안 나옴',
      right:
          'f(1)=1, f(−1)=1이라 일대일이 아니야. '
          '−1은 함숫값으로 나오지 않아 치역이 실수 전체와 달라. '
          '일대일대응이 아니야. x마다 값은 하나이므로 함수야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=x²이고 정의역이 x≥0, 공역이 실수 전체일 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일이지만 일대일대응은 아니다. −1이 치역에 없다',
      wrong: [
        '일대일대응이다. 정의역을 잘랐다',
        '함수가 아니다. 음의 x가 없다',
        '치역이 실수 전체이다',
        '일대일이 아니다. f(1)=1이다',
      ],
      left: '−1이 치역에 없음',
      right:
          '정의역이 x≥0이면 −1은 정의역에 없어 f(1)과 같은 값을 내지 않아. 일대일이야. '
          '다만 −1은 함숫값으로 나오지 않아. 치역이 실수 전체인 공역과 달라 '
          '일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=−x를 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 실수 전체이다',
      wrong: [
        '일대일이지만 음수는 안 나온다',
        '함수가 아니다. 부호가 바뀐다',
        '치역이 0 이상이다',
        '기울기가 음수라 일대일이 아니다',
      ],
      left: 'f(2)=−2, f(−2)=2',
      right:
          'f(1)=−1, f(−1)=1, f(2)=−2야. 서로 다른 x의 함숫값이 달라. '
          '4는 x=−4에서 나와. 치역이 실수 전체라 일대일대응이야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=4를 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '함수이지만 일대일대응은 아니다. 치역은 {4}이다',
      wrong: [
        '일대일대응이다. 값이 하나로 정해진다',
        '함수가 아니다. 상수이다',
        '치역이 실수 전체이다',
        '일대일함수이다. f(0)=f(1)이다',
      ],
      left: 'f(0)=f(1)=4',
      right:
          'f(0)=4, f(1)=4야. x마다 값은 하나이므로 함수야. '
          '서로 다른 x의 함숫값이 같고, 치역은 {4}이야. '
          '공역인 실수 전체와 달라 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=x³을 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. x가 커지면 y도 커지고 치역이 실수 전체이다',
      wrong: [
        '곡선이라 일대일대응이 아니다',
        '일대일이지만 음수는 안 나온다',
        '함수가 아니다. 세제곱이다',
        '치역이 0 이상이다',
      ],
      left: 'f(−2)=−8, f(2)=8',
      right:
          'f(−2)=−8, f(2)=8이야. x가 커지면 함숫값도 커져 일대일이야. '
          '음수와 양수가 모두 나오므로 치역이 실수 전체야. 일대일대응이야. '
          '곡선이라는 이유만으로 일대일대응이 아닌 것은 아니야.',
    ),
    _cr(
      typeId: 'range',
      stem:
          'f(x)=|x|를 실수 전체에서 실수 전체로 보낼 때, '
          '치역과 일대일대응에 대한 설명으로 옳은 것은?',
      correct: '일대일도 아니고 치역이 공역과 같지 않아 일대일대응이 아니다',
      wrong: [
        '일대일대응이다. 절대값은 하나로 정해진다',
        '일대일이지만 음수는 안 나온다',
        '치역이 실수 전체이다',
        '함수가 아니다. |2|=|−2|이다',
      ],
      left: '|2|=|−2|=2',
      right:
          '|2|=2, |−2|=2야. 서로 다른 x의 함숫값이 같아. '
          '−1은 함숫값으로 나오지 않아 치역이 실수 전체와 달라. '
          '일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'expr',
      stem: '실수 전체에서 실수 전체로 보낼 때, 다음 중 일대일대응인 것은?',
      correct: 'f(x)=3x+1',
      wrong: ['f(x)=x²', 'f(x)=|x|', 'f(x)=4', 'f(x)=x²+1'],
      left: '3x+1만 두 조건을 채움',
      right:
          'f(x)=3x+1은 기울기가 0이 아니라 일대일이고 치역이 실수 전체야. '
          'x²과 x²+1, |x|는 서로 다른 x가 같은 값을 내고 음수가 나오지 않아. '
          'f(x)=4의 치역은 {4}이야.',
    ),
    _cr(
      typeId: 'expr',
      stem: '실수 전체에서 실수 전체로 보낼 때, 다음 중 일대일대응이 아닌 것은?',
      correct: 'f(x)=x²+2',
      wrong: ['f(x)=−3x+2', 'f(x)=x', 'f(x)=−x', 'f(x)=5x'],
      left: 'x²+2만 두 조건이 깨짐',
      right:
          'f(1)=3, f(−1)=3이라 f(x)=x²+2는 일대일이 아니고, 2보다 작은 수가 나오지 않아. '
          '나머지 일차식은 기울기가 0이 아니라 일대일이고 치역이 실수 전체야.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          'f(x)=−2x+5를 실수 전체에서 실수 전체로 보낼 때, '
          '일대일대응인 이유로 옳은 것은?',
      correct: '기울기가 0이 아니고 치역이 실수 전체라서',
      wrong: [
        '함숫값이 항상 양수라서',
        '그래프가 곡선이라서',
        '공역을 다 채우지 않아도 되어서',
        '정의역이 한 점이라서',
      ],
      left: 'f(1)=3, f(2)=1',
      right:
          'f(1)=3, f(2)=1이야. 기울기가 0이 아니라 일대일이야. '
          '일차식의 치역은 실수 전체라 공역과 같아. 일대일대응이야.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          'f(x)=6을 실수 전체에서 실수 전체로 보낼 때, '
          '이 함수에 대한 설명으로 옳은 것은?',
      correct: '함수이지만 일대일대응은 아니다. 치역은 {6}이다',
      wrong: [
        '일대일대응이다. 식이 있다',
        '함수가 아니다. 상수이다',
        '치역이 실수 전체이다',
        '일대일함수이다. 값이 하나다',
      ],
      left: 'f(0)=f(1)=6',
      right:
          'f(0)=6, f(1)=6이야. x마다 값은 하나이므로 함수야. '
          '치역은 {6}이라 공역과 같지 않고, 서로 다른 x의 함숫값도 같아. '
          '일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          'f(x)=|x−3|을 실수 전체에서 실수 전체로 보낼 때, '
          '일대일대응이 아닌 이유로 옳은 것은?',
      correct: 'f(2)=f(4)=1이고 −1이 치역에 없기 때문이다',
      wrong: [
        '절대값이라 함수가 아니기 때문이다',
        '치역이 실수 전체이기 때문이다',
        '일대일이기 때문이다',
        '기울기가 0이 아니기 때문이다',
      ],
      left: 'f(2)=f(4)=1',
      right:
          'f(2)=1, f(4)=1이야. 서로 다른 x의 함숫값이 같아. '
          '−1은 함숫값으로 나오지 않아. 일대일도 아니고 치역도 공역과 같지 않아.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          'f(x)=x를 실수 전체에서 실수 전체로 보낼 때, '
          '이 함수에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. f(1)=1, f(−1)=−1이고 치역이 실수 전체이다',
      wrong: [
        '일대일이지만 치역이 0 이상이다',
        '함수가 아니다. 식이 x뿐이다',
        '치역이 {1}이다',
        '일대일이 아니다. f(1)=f(−1)이다',
      ],
      left: 'f(1)=1, f(−1)=−1',
      right:
          'f(1)=1, f(−1)=−1이야. 서로 다른 x의 함숫값이 달라. '
          '어떤 실수도 자기 자신으로 나오므로 치역이 실수 전체야. 일대일대응이야.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          'f(x)=−x³을 실수 전체에서 실수 전체로 보낼 때, '
          '이 함수에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. x가 커지면 y는 줄고 치역이 실수 전체이다',
      wrong: [
        '곡선이라 일대일대응이 아니다',
        '일대일이지만 양수는 안 나온다',
        '함수가 아니다. 부호가 있다',
        '치역이 0 이상이다',
      ],
      left: 'f(−1)=1, f(1)=−1',
      right:
          'f(−1)=1, f(1)=−1이야. x가 커지면 함숫값은 줄어 일대일이야. '
          '양수와 음수가 모두 나오므로 치역이 실수 전체야. 일대일대응이야.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          'f(x)=(x−2)²을 실수 전체에서 실수 전체로 보낼 때, '
          '일대일대응이 아닌 이유로 옳은 것은?',
      correct: 'f(1)=f(3)=1이고 음의 값은 나오지 않기 때문이다',
      wrong: [
        '제곱이라 함수가 아니기 때문이다',
        '치역이 실수 전체이기 때문이다',
        '일대일이기 때문이다',
        '꼭짓점이 하나이기 때문이다',
      ],
      left: 'f(1)=f(3)=1',
      right:
          'f(1)=1, f(3)=1이야. 서로 다른 x의 함숫값이 같아. '
          '−1은 함숫값으로 나오지 않아. 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'expr',
      stem:
          '실수 전체에서 실수 전체로 보낼 때, f(x)=5x와 f(x)=5를 비교한 설명으로 옳은 것은?',
      correct: '5x만 일대일대응이다',
      wrong: [
        '둘 다 일대일대응이다',
        '5만 일대일대응이다',
        '둘 다 일대일대응이 아니다',
        '함수인 것은 5x뿐이다',
      ],
      left: '5x는 채우고 5는 {5}',
      right:
          'f(x)=5x는 기울기가 0이 아니라 일대일이고 치역이 실수 전체야. '
          'f(x)=5는 f(0)=5, f(1)=5라서 치역이 {5}이야. 함수이지만 일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'expr',
      stem: '실수 전체에서 실수 전체로 보낼 때, 다음 다섯 함수 중 일대일대응인 것은?',
      correct: 'f(x)=−4x+3',
      wrong: ['f(x)=|x+1|', 'f(x)=−4', 'f(x)=(x+1)²', 'f(x)=x²−4'],
      left: '−4x+3만 두 조건을 채움',
      right:
          'f(x)=−4x+3은 기울기가 0이 아니라 일대일이고 치역이 실수 전체야. '
          '|x+1|과 (x+1)², x²−4는 서로 다른 x가 같은 값을 내. '
          'f(x)=−4의 치역은 {−4}이야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=x²이고 정의역이 x≥0, 공역이 0 이상인 실수일 때, '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. −1은 정의역에 없고 치역이 공역과 같다',
      wrong: [
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 정의역을 잘랐다',
        '치역이 실수 전체이다',
        '일대일이 아니다. 제곱이라서',
      ],
      left: '정의역과 공역을 함께 자름',
      right:
          '−1은 정의역에 없어. x≥0에서 x가 커지면 x²도 커져 일대일이야. '
          '0 이상인 수가 모두 나오므로 치역이 공역과 같아. 일대일대응이야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=x²이고 정의역이 x≥0인 채로 공역만 실수 전체로 바꾸면, 옳은 것은?',
      correct: '일대일이지만 일대일대응은 아니다. −3이 치역에 없다',
      wrong: [
        '일대일대응이다. 정의역을 잘랐다',
        '함수가 아니다. 음의 x가 없다',
        '치역이 실수 전체이다',
        '일대일이 아니다. f(1)=f(2)이다',
      ],
      left: '공역만 실수 전체',
      right:
          '정의역은 x≥0이라 일대일은 그대로야. '
          '−3은 함숫값으로 나오지 않아. 공역을 실수 전체로 키우면 치역과 공역이 달라져 '
          '일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=x²의 정의역은 실수 전체인 채로 공역만 0 이상인 실수로 바꾸면, 옳은 것은?',
      correct: '치역은 공역과 같지만 f(2)=f(−2)라 일대일대응이 아니다',
      wrong: [
        '공역을 줄였으므로 일대일대응이다',
        '함수가 아니다. 공역을 바꿨다',
        '일대일이 되어 일대일대응이다',
        '−2가 공역에 없어 함수가 아니다',
      ],
      left: '공역만 0 이상',
      right:
          '0 이상인 수는 함숫값으로 나오므로 치역은 공역과 같아. '
          '다만 f(2)=4, f(−2)=4야. −2는 정의역에 있어. '
          '일대일이 아니므로 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          '화살표 1→4, 2→5, 3→7에서 각 x의 화살표는 하나이고 공역이 {4,5,7}일 때, '
          '옳은 것은?',
      correct: '일대일대응이다. 치역이 {4,5,7}이다',
      wrong: [
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 점이 세 개이다',
        '치역이 {1,2,3}이다',
        '7이 두 번 나와 일대일이 아니다',
      ],
      left: '치역 {4,5,7} = 공역',
      right:
          'y는 4, 5, 7로 서로 달라. 치역이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'codomain',
      stem: '같은 화살표 1→4, 2→5, 3→7의 공역을 {4,5,6,7}로 바꾸면, 옳은 것은?',
      correct: '일대일은 그대로이고 일대일대응은 아니다. 6이 치역에 없다',
      wrong: [
        '공역이 커져도 일대일대응은 그대로이다',
        '함수가 아니게 된다',
        '일대일이 아니게 된다',
        '치역이 {4,5,6,7}이 된다',
      ],
      left: '6을 공역에 넣음',
      right:
          '화살표는 바뀌지 않았으므로 일대일은 그대로야. '
          '6은 함숫값으로 나오지 않아. 공역만 커져 일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=2x+1이고 정의역이 {1,2,3}, 공역이 {3,5,7}일 때, '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 치역이 {3,5,7}이다',
      wrong: [
        '일대일이지만 공역이 유한이라 일대일대응이 아니다',
        '함수가 아니다. 일차식이다',
        '치역이 실수 전체이다',
        'f(1)=f(2)라 일대일이 아니다',
      ],
      left: 'f(1)=3, f(2)=5, f(3)=7',
      right:
          'f(1)=3, f(2)=5, f(3)=7이야. 함숫값이 서로 달라. '
          '치역 {3,5,7}이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=2x+1, 정의역 {1,2,3}인 함수의 공역만 실수 전체로 바꾸면, 옳은 것은?',
      correct: '일대일은 그대로이고 일대일대응은 아니다. 치역이 실수 전체가 아니다',
      wrong: [
        '공역을 실수로 바꾸면 일대일대응이 된다',
        '함수가 아니게 된다',
        '일대일이 아니게 된다',
        '치역이 실수 전체가 된다',
      ],
      left: '치역은 그대로 {3,5,7}',
      right:
          '함숫값은 3, 5, 7로 그대로라 일대일은 유지돼. '
          '공역을 실수 전체로 키우면 대부분의 실수가 치역에 없어. '
          '그래서 일대일대응이 아닌 이유야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=|x|이고 정의역이 x≥0, 공역이 0 이상인 실수일 때, '
          '이 대응에 대한 설명으로 옳은 것은?',
      correct: '일대일대응이다. 이 범위에서 |x|=x이고 치역이 공역과 같다',
      wrong: [
        '일대일이지만 일대일대응은 아니다',
        '함수가 아니다. 절대값이다',
        '치역이 음수도 포함한다',
        '|3|=|−3|이라 일대일이 아니다',
      ],
      left: 'x≥0이면 |x|=x',
      right:
          '−3은 정의역에 없어. x≥0이면 |x|=x라서 x가 커지면 함숫값도 커져. '
          '0 이상인 수가 모두 나오므로 치역이 공역과 같아. 일대일대응이야.',
    ),
    _cr(
      typeId: 'codomain',
      stem:
          'f(x)=|x|의 정의역은 실수 전체인 채로 공역만 0 이상인 실수로 두면, 옳은 것은?',
      correct: '치역은 공역과 같지만 |2|=|−2|라 일대일대응이 아니다',
      wrong: [
        '공역이 0 이상이라 일대일대응이다',
        '함수가 아니다. 공역을 바꿨다',
        '음수가 치역에 있어 공역과 다르다',
        '일대일함수이다. 공역을 맞췄다',
      ],
      left: '|2|=|−2|=2',
      right:
          '0 이상인 수는 |x|의 함숫값으로 나오므로 치역은 공역과 같아. '
          '다만 |2|=2, |−2|=2야. 일대일이 아니므로 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'codomain',
      stem: '정의역 {1}, 공역 {4}, f(1)=4인 대응의 공역에 5를 넣어 {4,5}로 바꾸면, 옳은 것은?',
      correct: '일대일은 그대로이고 일대일대응은 아니다. 5가 치역에 없다',
      wrong: [
        '공역을 키워도 일대일대응이다',
        '함수가 아니게 된다',
        '일대일이 아니게 된다',
        '치역이 {4,5}가 된다',
      ],
      left: '5가 치역에 없음',
      right:
          'f(1)=4는 그대로라 일대일이야. 5는 함숫값으로 나오지 않아. '
          '공역이 {4,5}가 되면 치역 {4}와 달라 일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'count',
      stem: '유한집합에서 정의역의 원소가 3개, 공역의 원소가 4개일 때 옳은 것은?',
      correct: '일대일대응이 될 수 없다. 공역의 하나가 반드시 빠진다',
      wrong: [
        '함수가 될 수 없다. 개수가 다르다',
        '개수만 다르면 언제나 일대일대응이다',
        '일대일이면 반드시 일대일대응이다',
        '공역이 더 크면 일대일이 될 수 없다',
      ],
      left: '화살표 3개, 공역 4개',
      right:
          '함숫값은 많아야 3개야. 공역의 원소가 4개이면 하나는 함숫값으로 나오지 않아. '
          '그래서 일대일대응이 될 수 없어. 함수는 될 수 있어.',
    ),
    _cr(
      typeId: 'count',
      stem: '유한집합에서 정의역의 원소가 4개, 공역의 원소가 3개일 때 옳은 것은?',
      correct: '일대일이 될 수 없어 일대일대응도 될 수 없다',
      wrong: [
        '함수가 될 수 없다. 개수가 다르다',
        '치역이 공역과 같으면 일대일대응이다',
        '개수가 달라도 일대일대응이 된다',
        '공역이 더 작으면 일대일대응이다',
      ],
      left: 'x 4개, 자리 3개',
      right:
          'x가 4개이고 함숫값이 들어갈 자리가 3개야. 서로 다른 x 중 적어도 둘은 '
          '같은 함숫값을 가져. 일대일이 될 수 없고, 일대일대응도 될 수 없어.',
    ),
    _cr(
      typeId: 'count',
      stem: '유한집합에서 정의역과 공역의 원소 개수가 같을 때 옳은 것은?',
      correct: '일대일이면 치역도 공역과 같아 일대일대응이다',
      wrong: [
        '개수가 같으면 항상 일대일대응이다',
        '개수가 같으면 일대일이 될 수 없다',
        '개수가 같으면 함수가 아니다',
        '치역은 볼 필요가 없다',
      ],
      left: '개수가 같고 일대일',
      right:
          '개수가 같고 일대일이면 함숫값이 서로 달라, 공역의 원소가 빠지지 않아. '
          '그래서 일대일대응이야. 개수만 같고 같은 함숫값이 있으면 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'count',
      stem:
          '정의역 {1,2,3}, 공역 {4,5,6}, f(1)=4, f(2)=4, f(3)=5일 때 옳은 것은?',
      correct: '개수가 같아도 일대일대응이 아니다. f(1)=f(2)이다',
      wrong: [
        '개수가 같으므로 일대일대응이다',
        '함수가 아니다. 4가 두 번 나왔다',
        '치역이 {4,5,6}이라 일대일대응이다',
        '일대일함수이다. 개수가 같다',
      ],
      left: 'f(1)=f(2)=4',
      right:
          '원소 개수는 둘 다 3개야. 다만 f(1)=4, f(2)=4라 일대일이 아니야. '
          '6은 함숫값으로 나오지 않아 치역은 {4,5}이야. 일대일대응이 아니야.',
    ),
    _cr(
      typeId: 'count',
      stem: '정의역이 {1,2}이고 공역이 {4,5,6,8}일 때 옳은 것은?',
      correct: '일대일대응이 될 수 없다. 공역이 정의역보다 많다',
      wrong: [
        '일대일로 만들면 일대일대응이 된다',
        '함수가 될 수 없다. 공역이 더 많다',
        '공역이 많으면 일대일대응이다',
        '치역이 공역과 같아질 수 있다',
      ],
      left: 'x 2개, 공역 4개',
      right:
          '함숫값은 많아야 2개야. 공역의 원소가 4개이면 둘 이상이 남아. '
          '일대일로 맞춰도 일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'count',
      stem: '정의역이 {1,2,3,5}이고 공역이 {4,7}일 때 옳은 것은?',
      correct: '일대일이 될 수 없어 일대일대응이 될 수 없다',
      wrong: [
        '함수가 될 수 없다. 정의역이 더 많다',
        '공역이 더 작아도 일대일대응이 된다',
        '일대일이면 치역이 공역보다 커진다',
        '정의역이 4개라 함수가 아니다',
      ],
      left: 'x 4개, 공역 2개',
      right:
          'x가 4개이고 공역의 원소가 4와 7, 두 개야. '
          '서로 다른 x 중 적어도 둘은 같은 함숫값을 가져. '
          '일대일이 될 수 없어 일대일대응도 될 수 없어.',
    ),
    _cr(
      typeId: 'count',
      stem: '유한집합에서 정의역과 공역이 각각 5개이고 그 함수가 일대일함수일 때, 옳은 것은?',
      correct: '일대일대응이다. 개수가 같고 일대일이므로 치역이 공역과 같다',
      wrong: [
        '일대일만으로는 일대일대응인지 알 수 없다',
        '개수가 같아도 치역은 더 작다',
        '함수가 아니다. 개수가 같다',
        '공역의 하나가 반드시 빠진다',
      ],
      left: '5개이고 일대일',
      right:
          '원소 개수가 같고 함숫값이 서로 다르면, 공역의 원소가 빠지지 않아. '
          '치역이 공역과 같아 일대일대응이야.',
    ),
    _cr(
      typeId: 'count',
      stem:
          '유한집합에서 정의역과 공역이 각각 5개이지만 같은 함숫값을 가진 x가 있을 때, '
          '옳은 것은?',
      correct: '일대일대응이 아니다. 개수가 같아도 일대일이 아니다',
      wrong: [
        '개수가 같으므로 일대일대응이다',
        '함수가 아니다. 개수가 같다',
        '치역이 공역보다 크다',
        '일대일함수이다. 개수가 같다',
      ],
      left: '같은 함숫값이 있음',
      right:
          '같은 함숫값이 있으면 일대일이 아니야. '
          '원소 개수가 같아도 공역의 하나는 함숫값으로 나오지 않아. '
          '그래서 일대일대응이 아닌 이유야.',
    ),
    _cr(
      typeId: 'count',
      stem: '정의역이 {2,4}이고 공역이 {1,3,5}일 때 옳은 것은?',
      correct: '일대일로 맞춰도 일대일대응은 아니다. 공역의 하나가 남는다',
      wrong: [
        '일대일로 맞추면 일대일대응이다',
        '함수가 될 수 없다. 공역이 더 많다',
        '치역이 반드시 {2,4}이다',
        '공역이 더 많으면 일대일이 아니다',
      ],
      left: 'x 2개, 공역 3개',
      right:
          '함숫값은 많아야 2개이고 공역의 원소는 3개야. '
          '일대일로 맞춰도 공역의 하나는 남아. 일대일대응은 아니야.',
    ),
    _cr(
      typeId: 'count',
      stem: '다음 중 일대일대응이 될 수 있는 원소 개수는?',
      correct: '정의역 3개, 공역 3개',
      wrong: [
        '정의역 2개, 공역 5개',
        '정의역 6개, 공역 3개',
        '정의역 4개, 공역 7개',
        '정의역 8개, 공역 1개',
      ],
      left: '개수가 같아야 해',
      right:
          '유한집합에서 일대일대응이 되려면 정의역과 공역의 원소 개수가 같아야 해. '
          '3개와 3개이면, 일대일로 보낼 때 치역이 공역과 같아. '
          '개수가 다른 경우는 일대일대응이 아니야. 같은 개수가 조건이야.',
    ),

    // 치역과 공역이 같은지 확인 (Word 신규 유형)
    _cr(
      typeId: 'bij_range_eq',
      stem: '정의역과 공역이 모두 실수 전체인 함수 f(x)=2x+1에 대한 설명으로 옳은 것은?',
      correct: '치역이 실수 전체이므로 공역과 같다',
      wrong: [
        '치역이 {y|y≥1}이므로 공역과 다르다',
        '치역이 {y|y>1}이므로 공역과 다르다',
        '일대일이 아니므로 치역과 공역이 다르다',
        'x=0일 때만 치역이 공역과 같다',
      ],
      left: '기울기 2≠0',
      right: '기울기가 0이 아닌 일차함수는 모든 실수 y에 대응하는 x가 있어. 치역은 실수 전체이고 공역과 같아.',
    ),
    _cr(
      typeId: 'bij_range_eq',
      stem: 'f(x)=x²의 정의역과 공역이 모두 실수 전체일 때, 치역과 공역에 대한 설명으로 옳은 것은?',
      correct: '치역은 {y|y≥0}이고 공역과 다르다',
      wrong: [
        '치역은 실수 전체이고 공역과 같다',
        '치역은 {y|y≤0}이고 공역과 같다',
        '치역은 {y|y>0}이고 공역과 같다',
        '치역은 {y|y≥0}이고 공역과 같다',
      ],
      left: 'x²≥0',
      right: 'x²은 0 이상이라 치역은 {y|y≥0}이야. 공역 실수 전체와 달라.',
    ),
    _cr(
      typeId: 'bij_range_eq',
      stem: 'X={1,2,3}, Y={1,2,3,4}인 일대일함수 f에 대해 치역과 공역에 대한 설명으로 옳은 것은?',
      correct: '치역의 원소는 3개이고 공역과 다르다',
      wrong: [
        '치역의 원소는 4개이고 공역과 같다',
        '치역의 원소는 3개이고 공역과 같다',
        '치역의 원소는 4개이고 공역과 다르다',
        '치역과 공역의 관계는 알 수 없다',
      ],
      left: 'n(X)=3, n(Y)=4',
      right: '일대일함수라 치역의 원소는 3개야. 공역은 4개라 같을 수 없어.',
    ),
    _cr(
      typeId: 'bij_range_eq',
      stem: '정의역과 공역이 모두 실수 전체일 때, 다음 중 치역과 공역이 같은 것은?',
      correct: 'f(x)=−3x+2',
      wrong: ['f(x)=x²+1', 'f(x)=|x|', 'f(x)=4', 'f(x)=−x²'],
      left: '기울기가 0이 아닌 일차식',
      right: '−3x+2는 기울기가 0이 아닌 일차함수라 치역이 실수 전체야. 나머지는 치역이 실수 전체가 아니야.',
    ),
    _cr(
      typeId: 'bij_range_eq',
      stem: 'f(x)=x+1의 정의역이 {x|0≤x≤2}, 공역이 {y|1≤y≤4}일 때, 치역과 공역에 대한 설명으로 옳은 것은?',
      correct: '치역은 {y|1≤y≤3}이고 공역과 다르다',
      wrong: [
        '치역은 {y|1≤y≤4}이고 공역과 같다',
        '치역은 {y|1≤y≤3}이고 공역과 같다',
        '치역은 {y|0≤y≤2}이고 공역과 다르다',
        '치역은 {y|0≤y≤2}이고 공역과 같다',
      ],
      left: 'f(0)=1, f(2)=3',
      right: 'f(0)=1, f(2)=3이고 증가해. 치역은 {y|1≤y≤3}이야. 공역은 {y|1≤y≤4}라 달라.',
    ),

    // 공역을 줄여 일대일대응 만들기 (Word 신규 유형)
    _cr(
      typeId: 'bij_shrink_codomain',
      stem: 'f(x)=x²의 정의역이 {x|x≥0}이고 공역이 실수 전체이다. 공역을 줄여 f가 일대일대응이 되게 할 때, 줄인 공역은?',
      correct: '{y|y≥0}',
      wrong: ['{y|y≤0}', '{y|y>0}', '{y|y≥1}', '실수 전체'],
      left: '일대일이므로 치역만 남긴다',
      right: 'x≥0에서 x²은 일대일이고 치역은 {y|y≥0}이야. 공역을 이것으로 줄여.',
    ),
    _cr(
      typeId: 'bij_shrink_codomain',
      stem: 'f(x)=(x−1)²+2의 정의역이 {x|x≥1}이고 공역이 실수 전체이다. 공역을 줄여 f가 일대일대응이 되게 할 때, 줄인 공역은?',
      correct: '{y|y≥2}',
      wrong: ['{y|y≥1}', '{y|y≥3}', '{y|y≤2}', '{y|y≥0}'],
      left: '꼭짓점 (1, 2)',
      right: 'x≥1에서 증가하고 최솟값이 f(1)=2야. 치역은 {y|y≥2}이야.',
    ),
    _cr(
      typeId: 'bij_shrink_codomain',
      stem: 'f(x)=−x²+3의 정의역이 {x|x≥0}이고 공역이 실수 전체이다. 공역을 줄여 f가 일대일대응이 되게 할 때, 줄인 공역은?',
      correct: '{y|y≤3}',
      wrong: ['{y|y≥3}', '{y|y≤0}', '{y|y<3}', '{y|y≤4}'],
      left: '위로 볼록, 최댓값 3',
      right: 'x≥0에서 감소하고 최댓값이 f(0)=3이야. 치역은 {y|y≤3}이야.',
    ),
    _cr(
      typeId: 'bij_shrink_codomain',
      stem: 'X={1,2,3}, Y={a,b,c,d}이고 f(1)=a, f(2)=b, f(3)=d인 일대일함수 f를 일대일대응으로 만들려면 공역에서 어느 원소를 빼야 하는가?',
      correct: 'c',
      wrong: ['a', 'b', 'd', '빼지 않아도 된다'],
      left: '함숫값 a, b, d',
      right: '함숫값으로 쓰이지 않은 공역의 원소는 c뿐이야. c를 빼면 치역과 공역이 같아져.',
    ),
    _cr(
      typeId: 'bij_shrink_codomain',
      stem: 'f(x)=2x−1의 정의역이 {x|1≤x≤3}이고 공역이 실수 전체이다. 공역을 줄여 f가 일대일대응이 되게 할 때, 줄인 공역은?',
      correct: '{y|1≤y≤5}',
      wrong: ['{y|1≤y≤3}', '{y|−1≤y≤5}', '{y|1≤y≤6}', '{y|2≤y≤5}'],
      left: 'f(1)=1, f(3)=5',
      right: 'f(1)=1, f(3)=5이고 증가해. 치역은 {y|1≤y≤5}이야.',
    ),  ];
}

List<_CrItem> _generatedItems(String typeId, Random random) {
  return [
    for (final g in CorrespondenceGenerators.generate(
      typeId: typeId,
      count: 90,
      random: random,
    ))
      _cr(
        typeId: g.typeId,
        stem: g.stem,
        correct: g.correct,
        wrong: g.wrong,
        left: g.left,
        right: g.right,
        mode: g.mode,
      ),
  ];
}

_CrItem _cr({
  required String typeId,
  required String stem,
  required String correct,
  required List<String> wrong,
  required String left,
  required String right,
  List<String>? marks,
  String mode = 'fixed',
}) {
  if (wrong.length < 4) {
    throw StateError('보기 수가 부족하다: $stem');
  }
  final options = [wrong[0], correct, wrong[1], wrong[2], wrong[3]];
  if (options.toSet().length != 5) {
    throw StateError('보기가 겹친다: $stem');
  }
  return _CrItem(
    typeId: typeId,
    stem: stem,
    options: options,
    answer: 2,
    left: left,
    right: right,
    marks: marks,
    mode: mode,
  );
}

class _CrItem {
  const _CrItem({
    required this.typeId,
    required this.stem,
    required this.options,
    required this.answer,
    required this.left,
    required this.right,
    this.marks,
    this.mode = 'fixed',
  });

  final String typeId;
  final String stem;
  final List<String> options;
  final int answer;
  final String left;
  final String right;
  final List<String>? marks;
  final String mode;

  MathProblem toProblem() {
    final shownStem = _formal(stem);
    final shownOptions = [for (final o in options) _formal(o)];
    final correctText = shownOptions[answer - 1];
    final buf = StringBuffer(shownStem.trimRight())..writeln();
    for (var i = 0; i < shownOptions.length; i++) {
      buf.writeln('${i + 1}. ${shownOptions[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$answer',
      explanation: DualPaneText.encode(
        '【이 문제 풀이】\n묻는 것: ${shownStem.split('\n').first}\n볼 것: ${_fixDigitJosa(left)}',
        '① 문제의 조건과 대응을 확인해.\n'
            '② ${_fixDigitJosa(right.replaceAll('=-', '=−'))}\n'
            '③ 따라서 ${_answerSentence(correctText)}\n'
            '※ 일대일 조건과 치역이 공역 전체인지 따로 확인해.',
        polish: false,
      ),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
      geometryExtras: marks == null
          ? null
          : GeometryDiagramExtras(
              kind: GeometryDiagramKind.rationalLimitGraph,
              labels: const ['', 'teach'],
              markedSides: marks!,
              role: GeometryDiagramRole.essential,
            ),
    );
  }
}
/// 문제와 보기에 남은 반말 종결을 문어체로 바꾼다.
String _formal(String text) {
  return text.split('\n').map((line) {
    var v = line;
    v = v.replaceAll('아니야', '아니다');
    v = v.replaceAllMapped(
      RegExp(r'((?![아어해여])[가-힣]|[0-9)\}\]])야(?!\s*[하한할해])(?=[\.\s,\?]|$)'),
      (m) => '${m[1]}이다',
    );
    v = v.replaceAllMapped(RegExp(r'이이다'), (m) => '이다');
    v = v.replaceAll(RegExp(r'나와(?=\.|$)'), '나온다');
    v = v.replaceAll(RegExp(r'만족해(?=\.|$)'), '만족한다');
    v = v.replaceAllMapped(
      RegExp(r'일대일(?!함수|대응)이(?=다|고|므로|면|기|지만|라)'),
      (m) => '일대일함수이',
    );
    v = v.replaceAll(RegExp(r'일대일(?!함수|대응)이(?=\s)'), '일대일함수가');
    v = v.replaceAll(RegExp(r'일대일(?!함수|대응)은'), '일대일함수는');
    v = v.replaceAll(RegExp(r'일대일(?!함수|대응)도'), '일대일함수도');
    v = v.replaceAll(RegExp(r'일대일(?!함수|대응)로'), '일대일함수로');    v = v.replaceAll(RegExp(r'아니(?:라서|어서)$'), '아니기 때문이다');
    v = v.replaceAll(RegExp(r'때문에$'), '때문이다');
    v = v.replaceAll(RegExp(r'(?:이)?라서$'), '이기 때문이다');
    v = v.replaceAllMapped(RegExp(r'(없|같)(어|아)서$'), (m) => '${m[1]}기 때문이다');
    v = v.replaceAll(RegExp(r'(?<!함수)일대일이지만'), '일대일함수이지만');
    v = v.replaceAll('하나다', '하나이다');
    v = v.replaceAll('둘이다', '둘이다');
    v = v.replaceAll(RegExp(r'있어서$'), '있기 때문이다');
    v = v.replaceAll(RegExp(r'포함돼$'), '포함된다');
    v = v.replaceAll(RegExp(r'봐$'), '본다');
    v = v.replaceAll(RegExp(r'있어(?=\.|$)'), '있다');
    v = v.replaceAll(RegExp(r'없어(?=\.|$)'), '없다');
    return _fixDigitJosa(v.replaceAll('=-', '=−'));
  }).join('\n');
}

/// 숫자 뒤 조사를 받침에 맞게 고친다. (1이, 2가, 3은, 4는 ...)
String _fixDigitJosa(String text) {
  const withBatchim = '013678';
  const pairs = <String, List<String>>{
    '이': ['이', '가'],
    '가': ['이', '가'],
    '은': ['은', '는'],
    '는': ['은', '는'],
    '을': ['을', '를'],
    '를': ['을', '를'],
    '과': ['과', '와'],
    '와': ['과', '와'],
  };
  final fixed = text.replaceAll(RegExp(r'(?<=[≥≤<>=(,| ])-(?=[0-9])'), '−').replaceAllMapped(RegExp(r'([2459])이(어야|야|라)'), (m) => '${m[1]}${m[2] == '어야' ? '여야' : m[2]}');
  return fixed.replaceAllMapped(RegExp(r'([036])로(?=[ ,.도만]|$)'), (m) => '${m[1]}으로').replaceAllMapped(
    RegExp(r'([0-9])(이|가|은|는|을|를|과|와)(?=[ ,.도만]|$)'),
    (m) {
      final pair = pairs[m[2]]!;
      return '${m[1]}${withBatchim.contains(m[1]!) ? pair[0] : pair[1]}';
    },
  );
}

String _answerSentence(String text) {
  var value = text.trim();
  if (RegExp(r'[.!?]$').hasMatch(value)) return value;
  if (!RegExp(r'(이다|아니다|다)$').hasMatch(value)) {
    final last = value.codeUnitAt(value.length - 1);
    final isHangul = last >= 0xAC00 && last <= 0xD7A3;
    final isDigit = last >= 0x30 && last <= 0x39;
    final noBatchim = isHangul
        ? (last - 0xAC00) % 28 == 0
        : isDigit && '2459'.contains(value[value.length - 1]);
    value += noBatchim ? '야' : '이야';
  }
  return '$value.';
}
