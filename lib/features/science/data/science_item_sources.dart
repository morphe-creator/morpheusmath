import 'package:morpheusmath/features/science/data/science_buoyancy_sources.dart';
import 'package:morpheusmath/features/science/data/science_density_sources.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 풀·매개변수형으로 출제하는 슬롯의 등록부.
///
/// 새 단원은 아래 [all] 목록에 소스를 추가하는 것만으로 쓴다.
/// 기존 정적 문항(`*_practice.dart`)은 그대로 두고, 같은 문항 id(슬롯)를 이 소스가 대신 채운다.
/// 풀 작성 규칙은 아래 두 예시와 ScienceChoicePool.validate()가 알려 주는 점검 항목을 따른다.
class ScienceItemSources {
  ScienceItemSources._();

  /// 등록된 소스 전부. 같은 슬롯 id는 하나만 둘 수 있다.
  static final List<ScienceItemSource> all = [
    forceDefinition,
    forceCompose,
    // 밀도(P-FL-01)·부력(P-FL-03) 시범 단원: 풀형·생성형 틀.
    ...ScienceDensitySources.all,
    ...ScienceBuoyancySources.all,
  ];

  // ---------------------------------------------------------------------------
  // 보기 풀 예시 — 힘이란 무엇인가 (P-ME-C1-01 연습 11번 슬롯)
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool forceDefinition = ScienceChoicePool(
    slotId: 'P-ME-C1-01-P-11',
    question: '과학에서 말하는 힘에 대한 설명으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(
        id: 'A1',
        text: '물체를 밀거나 당겨서 모양이나 움직임을 바꾸는 작용',
        note: '힘은 눈에 보이지 않지만 모양이나 움직임이 바뀐 것을 보고 알 수 있다.',
      ),
      ScienceChoiceCandidate(
        id: 'A2',
        text: '물체의 모양이나 움직임이 바뀌게 하는 원인',
        note: '모양이나 움직임이 바뀌었다면 그 원인으로 힘이 작용한 것이다.',
        conflictGroup: 'cause',
      ),
      ScienceChoiceCandidate(
        id: 'A3',
        text: '한 물체가 다른 물체를 밀거나 당길 때 생기는 작용',
        note: '힘은 물체끼리 서로 밀고 당기는 작용이라서 상대 물체가 있어야 한다.',
      ),
      ScienceChoiceCandidate(
        id: 'A4',
        text: '움직이는 물체를 멈추거나 방향을 바꾸게 하는 작용',
        note: '힘은 움직임을 시작하게 할 뿐 아니라 멈추게 하거나 방향을 바꾸게도 한다.',
      ),
    ],
    wrongs: [
      ScienceChoiceCandidate(
        id: 'D1',
        text: '물체 안에 얼마나 많은 물질이 들어 있는지를 나타내는 양',
        note: '물체 안에 들어 있는 물질의 양은 질량이다.',
        tag: '질량과 혼동',
      ),
      ScienceChoiceCandidate(
        id: 'D2',
        text: '물체가 얼마나 빠르게 움직이는지를 나타내는 값',
        note: '얼마나 빠르게 움직이는지는 속력이고, 힘은 움직임을 바꾸는 작용이다.',
        tag: '속력과 혼동',
      ),
      ScienceChoiceCandidate(
        id: 'D3',
        text: '물체가 공간을 차지하는 정도를 나타내는 크기',
        note: '물체가 공간을 차지하는 정도는 부피이다.',
        tag: '부피와 혼동',
      ),
      ScienceChoiceCandidate(
        id: 'D4',
        text: '지구가 물체를 아래로 끌어당기는 작용만을 가리키는 말',
        note: '중력은 힘의 한 종류이고 밀기, 당기기 같은 다른 힘도 있다.',
        tag: '힘은 중력뿐이라는 생각',
      ),
      ScienceChoiceCandidate(
        id: 'D5',
        text: '움직이는 물체에만 있고 멈춘 물체에는 없는 것',
        note: '멈춰 있는 물체에도 중력 같은 힘이 작용한다.',
        tag: '움직여야 힘이 있다는 생각',
        conflictsWith: ['A4'],
      ),
      ScienceChoiceCandidate(
        id: 'D6',
        text: '움직이는 물체가 계속 움직이도록 유지해 주는 것',
        note: '힘은 움직임을 유지하는 데가 아니라 움직임을 바꿀 때 필요하다.',
        tag: '움직임을 유지하려면 힘이 필요하다는 생각',
        conflictsWith: ['A4'],
      ),
      ScienceChoiceCandidate(
        id: 'D7',
        text: '물체의 색깔이나 온도를 바꾸는 원인이 되는 것',
        note: '색깔이나 온도가 변하는 것은 힘이 하는 일이 아니다.',
        tag: '힘이 하는 일의 범위를 넓게 생각',
        conflictGroup: 'cause',
      ),
      ScienceChoiceCandidate(
        id: 'D8',
        text: '세기만 있을 뿐 방향은 따지지 않는 양',
        note: '힘은 크기와 방향이 모두 있어서 방향이 다르면 결과도 달라진다.',
        tag: '힘에는 방향이 없다는 생각',
      ),
      ScienceChoiceCandidate(
        id: 'D9',
        text: '서로 닿아 있을 때만 생기고 떨어져 있으면 없는 것',
        note: '닿지 않아도 중력처럼 떨어져서 작용하는 힘이 있다.',
        tag: '닿아야만 힘이 있다는 생각',
      ),
      ScienceChoiceCandidate(
        id: 'D10',
        text: '물체가 몸속에 모아 두었다가 쓰면 줄어드는 것',
        note: '힘은 물체끼리 주고받는 작용이지 물체 안에 모아 두는 것이 아니다.',
        tag: '힘을 물체가 가진 것으로 생각',
      ),
      ScienceChoiceCandidate(
        id: 'D11',
        text: '물체의 단단한 정도를 나타내는 성질',
        note: '단단한 정도는 물질의 성질이고 힘과는 다른 말이다.',
        tag: '물질의 성질과 혼동',
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 매개변수형 예시 — 한 직선 위 두 힘의 알짜힘 (P-ME-C1-07 연습 G1 슬롯)
  // ---------------------------------------------------------------------------
  static const String _right = '오른쪽';
  static const String _left = '왼쪽';

  static String _opposite(String direction) =>
      direction == _right ? _left : _right;

  static String _arrow(String direction) => direction == _right ? '→' : '←';

  static ScienceArrowDirection _direction(String direction) =>
      direction == _right
          ? ScienceArrowDirection.right
          : ScienceArrowDirection.left;

  static String _fmt(int n, String direction) => '$n N ${_arrow(direction)}';

  static bool _same(ScienceParamValues v) => v.s('layout') == 'same';

  /// 알짜힘의 크기.
  static int netMagnitude(ScienceParamValues v) =>
      _same(v) ? v.n('f1') + v.n('f2') : (v.n('f1') - v.n('f2')).abs();

  /// 알짜힘의 방향(오른쪽/왼쪽).
  static String netDirection(ScienceParamValues v) {
    if (_same(v)) return v.s('d1');
    return v.n('f1') > v.n('f2') ? v.s('d1') : _opposite(v.s('d1'));
  }

  static final ScienceParamTemplate forceCompose = ScienceParamTemplate(
    slotId: 'P-ME-C1-07-P-G1',
    variables: [
      ScienceParamVariable.oneOf('layout', ['opposite', 'same']),
      ScienceParamVariable.intRange('f1', min: 2, max: 12),
      ScienceParamVariable.intRange('f2', min: 2, max: 12),
      ScienceParamVariable.oneOf('d1', [_right, _left]),
    ],
    constraint: (v) => v.n('f1') != v.n('f2'),
    question: (v) {
      final d1 = v.s('d1');
      if (_same(v)) {
        return '흑설과 은설이 상자를 모두 $d1으로 밀고 있다. '
            '흑설의 힘은 ${v.n('f1')} N, 은설의 힘은 ${v.n('f2')} N이다. '
            '상자가 받는 알짜힘의 크기와 방향은?';
      }
      return '흑설은 상자를 $d1으로 ${v.n('f1')} N의 힘으로 밀고, '
          '은설은 ${_opposite(d1)}으로 ${v.n('f2')} N의 힘으로 민다. '
          '상자가 받는 알짜힘의 크기와 방향은?';
    },
    correct: (v) => _fmt(netMagnitude(v), netDirection(v)),
    explain: (v, correctText) {
      final f1 = v.n('f1');
      final f2 = v.n('f2');
      if (_same(v)) {
        return '같은 쪽으로 미는 두 힘은 합쳐져 더 세게 민다. '
            '$f1+$f2=${netMagnitude(v)} N이고, 방향은 두 힘이 향하는 ${v.s('d1')}이다.';
      }
      final big = f1 > f2 ? f1 : f2;
      final small = f1 > f2 ? f2 : f1;
      return '반대쪽으로 미는 두 힘은 서로 상쇄되어 차만 남는다. '
          '$big−$small=${netMagnitude(v)} N이고, '
          '더 큰 힘이 향하는 ${netDirection(v)}이 알짜힘의 방향이다.';
    },
    wrongRules: [
      ScienceWrongRule(
        tag: '반대쪽인데 더함',
        build: (v) =>
            _same(v) ? null : _fmt(v.n('f1') + v.n('f2'), netDirection(v)),
        note: (v) => '반대쪽으로 미는 힘은 더하는 것이 아니라 뺀다.',
      ),
      ScienceWrongRule(
        tag: '같은 쪽인데 뺌',
        build: (v) => _same(v)
            ? _fmt((v.n('f1') - v.n('f2')).abs(), netDirection(v))
            : null,
        note: (v) => '같은 쪽으로 미는 힘은 서로 돕기 때문에 뺀 값이 아니라 더한 값이다.',
      ),
      ScienceWrongRule(
        tag: '크기는 맞고 방향이 반대',
        alwaysInclude: true,
        build: (v) => _fmt(netMagnitude(v), _opposite(netDirection(v))),
        note: (v) => _same(v)
            ? '알짜힘의 방향은 두 힘이 함께 향하는 쪽이다.'
            : '알짜힘의 방향은 더 큰 힘이 향하는 쪽이다.',
      ),
      ScienceWrongRule(
        tag: '큰 힘 하나만 봄',
        build: (v) => _fmt(
          v.n('f1') > v.n('f2') ? v.n('f1') : v.n('f2'),
          netDirection(v),
        ),
        note: (v) => '알짜힘은 힘 하나만 보지 않고 두 힘을 함께 따져 구한다.',
      ),
      ScienceWrongRule(
        tag: '작은 힘 하나만 봄',
        build: (v) => _fmt(
          v.n('f1') > v.n('f2') ? v.n('f2') : v.n('f1'),
          netDirection(v),
        ),
        note: (v) => '작은 힘 하나만으로는 알짜힘을 알 수 없다. 두 힘을 함께 따져야 한다.',
      ),
    ],
    diagram: (v) => ScienceForceArrowsDiagram(
      arrows: [
        ScienceForceArrow(
          label: '흑설',
          magnitudeN: v.n('f1'),
          direction: _direction(v.s('d1')),
        ),
        ScienceForceArrow(
          label: '은설',
          magnitudeN: v.n('f2'),
          direction: _direction(_same(v) ? v.s('d1') : _opposite(v.s('d1'))),
        ),
      ],
      netMagnitudeN: netMagnitude(v),
      netDirection: _direction(netDirection(v)),
    ),
  );
}
