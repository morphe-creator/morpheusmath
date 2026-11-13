import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';

void main() {
  final integral = highCalculusSkillLevels
      .where((level) => level.category == OperationCategory.integral)
      .toList();

  const expectedOrder = <String>[
    'H-INT-01',
    'H-INT-02',
    'H-INT-03',
    'H-INT-13',
    'H-INT-14',
    'H-INT-14-1',
    'H-INT-04',
    'H-INT-05',
    'H-INT-06',
    'H-INT-07',
    'H-INT-15',
    'H-INT-15-1',
    'H-INT-08',
    'H-INT-16',
    'H-INT-17',
    'H-INT-17-1',
    'H-INT-09',
    'H-INT-10',
    'H-INT-18',
    'H-INT-18-1',
    'H-INT-11',
    'H-INT-19',
    'H-INT-19-1',
    'H-INT-12',
    'H-INT-20',
    'H-INT-20-1',
  ];

  const expectedTitles = <String, String>{
    'H-INT-01': '적분1 (부정적분의 뜻)',
    'H-INT-02': '적분2 (다항함수의 부정적분)',
    'H-INT-03': '적분3 (부정적분의 성질)',
    'H-INT-13': '적분4 (도함수로 함수 구하기)',
    'H-INT-14': '적분5 (관계식·구간식으로 함수 구하기)',
    'H-INT-14-1': '적분6 (부정적분과 함수 결정) [심화]',
    'H-INT-04': '적분7 (정적분의 뜻)',
    'H-INT-05': '적분8 (다항함수의 정적분)',
    'H-INT-06': '적분9 (미적분학의 기본정리)',
    'H-INT-07': '적분10 (정적분의 성질)',
    'H-INT-15': '적분11 (구간별·절댓값·대칭·주기 함수의 정적분)',
    'H-INT-15-1': '적분12 (정적분 계산 종합) [심화]',
    'H-INT-08': '적분13 (정적분으로 정의된 함수)',
    'H-INT-16': '적분14 (정적분을 포함한 등식)',
    'H-INT-17': '적분15 (정의된 함수의 극값·최대최소·극한)',
    'H-INT-17-1': '적분16 (정적분으로 정의된 함수) [심화]',
    'H-INT-09': '적분17 (곡선과 x축 사이 넓이)',
    'H-INT-10': '적분18 (두 곡선 사이 넓이)',
    'H-INT-18': '적분19 (접선과 넓이·넓이가 같은 경우)',
    'H-INT-18-1': '적분20 (넓이 활용) [심화]',
    'H-INT-11': '적분21 (속도와 거리)',
    'H-INT-19': '적분22 (방향 전환·되돌아옴·속도 그래프·던진 물체)',
    'H-INT-19-1': '적분23 (속도와 거리) [심화]',
    'H-INT-12': '적분24 (적분 종합)',
    'H-INT-20': '적분25 (적분 통합 모의 · 기본)',
    'H-INT-20-1': '적분26 (적분 통합 모의) [심화]',
  };

  test('적분 지도는 Word 진도순이며 지도 번호가 순서대로 붙는다', () {
    expect(integral.map((level) => level.id), expectedOrder);
    expect(
      integral.map((level) => level.levelNumber),
      List<int>.generate(expectedOrder.length, (index) => index + 1),
    );
    expect(integral.map((level) => level.id).toSet(), hasLength(integral.length));
    final byId = {for (final level in integral) level.id: level};
    expectedTitles.forEach((id, title) {
      expect(byId[id]!.titleKo, title, reason: id);
    });
  });

  test('심화와 모의 속성이 번호 매김 뒤에도 보존된다', () {
    final byId = {for (final level in integral) level.id: level};
    final expectedParents = <String, String>{
      'H-INT-14-1': 'H-INT-14',
      'H-INT-15-1': 'H-INT-15',
      'H-INT-17-1': 'H-INT-17',
      'H-INT-18-1': 'H-INT-18',
      'H-INT-19-1': 'H-INT-19',
      'H-INT-20-1': 'H-INT-20',
    };
    for (final entry in expectedParents.entries) {
      expect(byId[entry.key]!.isAdvanced, isTrue, reason: entry.key);
      expect(byId[entry.key]!.advancedOf, entry.value, reason: entry.key);
      expect(byId[entry.key]!.titleKo, contains('[심화]'), reason: entry.key);
    }
    expect(byId['H-INT-20']!.kind, SkillLevelKind.mock);
    expect(byId['H-INT-20-1']!.kind, SkillLevelKind.mock);
    expect(byId['H-INT-20']!.isAdvanced, isFalse);
    for (final level in integral) {
      expect(level.implemented, isTrue, reason: level.id);
    }
  });

  test('심화는 부모가 클리어되어야 열리고 다음 기본 칸을 막지 않는다', () {
    for (var index = 0; index < integral.length; index++) {
      final level = integral[index];
      if (!level.isAdvanced) continue;
      expect(
        isMathLevelUnlocked(
          levels: integral,
          index: index,
          unlockAll: false,
          isCleared: (_) => false,
        ),
        isFalse,
        reason: level.id,
      );
      expect(
        isMathLevelUnlocked(
          levels: integral,
          index: index,
          unlockAll: false,
          isCleared: (id) => id == level.advancedOf,
        ),
        isTrue,
        reason: level.id,
      );
    }

    final definiteMeaningIndex = integral.indexWhere(
      (level) => level.id == 'H-INT-04',
    );
    // 새 순서에서 정적분의 뜻(H-INT-04)의 선수는 H-INT-14다.
    expect(
      isMathLevelUnlocked(
        levels: integral,
        index: definiteMeaningIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-INT-14',
      ),
      isTrue,
    );
    expect(
      isMathLevelUnlocked(
        levels: integral,
        index: definiteMeaningIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-INT-03',
      ),
      isFalse,
    );

    final mockIndex = integral.indexWhere((level) => level.id == 'H-INT-20');
    expect(
      isMathLevelUnlocked(
        levels: integral,
        index: mockIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-INT-12',
      ),
      isTrue,
    );
  });

  test('이미 기록이 있는 칸은 새 선수가 비어도 다시 잠기지 않는다', () {
    final definiteMeaningIndex = integral.indexWhere(
      (level) => level.id == 'H-INT-04',
    );
    expect(
      isMathLevelUnlocked(
        levels: integral,
        index: definiteMeaningIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-INT-04',
      ),
      isTrue,
    );

    // 01~12만 클리어한 기존 진도: 이미 푼 칸은 열려 있고, 새 칸 13은 선수 03이 있어 열린다.
    // 14는 13을 아직 안 풀었으므로 잠긴다.
    final clearedLegacy = {
      for (var i = 1; i <= 12; i++) 'H-INT-${i.toString().padLeft(2, '0')}',
    };
    bool unlocked(String id) => isMathLevelUnlocked(
      levels: integral,
      index: integral.indexWhere((level) => level.id == id),
      unlockAll: false,
      isCleared: clearedLegacy.contains,
    );
    expect(unlocked('H-INT-04'), isTrue);
    expect(unlocked('H-INT-08'), isTrue);
    expect(unlocked('H-INT-12'), isTrue);
    expect(unlocked('H-INT-13'), isTrue);
    expect(unlocked('H-INT-14'), isFalse);
    expect(unlocked('H-INT-15'), isTrue); // 선수 H-INT-07이 클리어됨
    expect(unlocked('H-INT-16'), isTrue); // 선수 H-INT-08이 클리어됨
    expect(unlocked('H-INT-17'), isFalse); // 선수 H-INT-16은 아직 없음
  });
}
