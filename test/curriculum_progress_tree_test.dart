import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  test('진도별 탭 목록은 교과 학기만 두고 개념 탭을 섞지 않는다', () {
    final labels = [
      for (final tab in CurriculumProgressTab.values)
        if (CurriculumProgressTree.lanesFor(tab).isNotEmpty) tab.labelKo,
    ];
    expect(labels, isNot(contains('수와 연산')));
    expect(labels, isNot(contains('방정식')));
    expect(labels, isNot(contains('행렬')));
    expect(labels, contains('확률과 통계'));
    expect(labels, contains('중1 1학기'));
  });

  test('진도별 탭마다 2022 단원 행과 기존 레벨이 있다', () {
    for (final tab in CurriculumProgressTab.values) {
      if (tab == CurriculumProgressTab.geometrySelect) continue;
      final lanes = CurriculumProgressTree.lanesFor(tab);
      expect(lanes, isNotEmpty, reason: tab.labelKo);
      final levels = CurriculumProgressTree.levelsFor(tab);
      expect(levels, isNotEmpty, reason: tab.labelKo);
      expect(levels.every((l) => l.id.isNotEmpty), isTrue);
    }
  });

  test('중1 1학기는 소인수분해가 맨 앞, 정비례·반비례가 뒤에 온다 (5줄)', () {
    final lanes = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    );
    final titles = lanes.map((l) => l.title).toList();
    // 2026-11-13: 일차방정식+활용, 좌표평면과 그래프+정비례·반비례를 한 줄로 합쳐 5줄.
    expect(titles, [
      '소인수분해',
      '정수와 유리수',
      '문자와 식',
      '일차방정식',
      '좌표평면과 그래프',
    ]);
    final coordinate = lanes.last.levelIds;
    expect(coordinate.indexOf('M-FN-03'), greaterThan(coordinate.indexOf('M-FN-30')));
    expect(coordinate.last, 'M-FN-32');
  });

  test('정비례·반비례는 중1, 일차함수 본편은 중2', () {
    final m1 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    ).firstWhere((l) => l.title == '좌표평면과 그래프');
    expect(m1.levelIds, containsAll(['M-FN-03', 'M-FN-31', 'M-FN-32']));
    final linear = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term1,
    ).firstWhere((l) => l.title == '일차함수');
    expect(linear.levelIds, isNot(contains('M-FN-03')));
    expect(linear.levelIds, isNot(contains('M-FN-31')));
    expect(linear.levelIds, contains('M-FN-05'));
    expect(curriculumPlacementFor('M-FN-03')?.unit, '정비례와 반비례');
    expect(curriculumPlacementFor('M-FN-03')?.course, '중1 수학');
  });

  test('중1 통계는 자료 정리, 대푯값·분산은 중3', () {
    final m1 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term2,
    );
    final stats = m1.firstWhere((l) => l.title.contains('자료'));
    expect(stats.levelIds, isNot(contains('M-ST-05')));
    expect(stats.levelIds, isNot(contains('M-ST-06')));
    expect(stats.levelIds, contains('M-ST-01'));
    expect(stats.levelIds, contains('M-ST-11'));
    expect(stats.levelIds, isNot(contains('M-ST-07')));
    final m3Lane = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle3Term2,
    ).firstWhere((l) => l.title == '통계');
    expect(m3Lane.levelIds.first, 'M-ST-05');
    expect(m3Lane.levelIds, containsAll(['M-ST-05', 'M-ST-06', 'M-ST-07', 'M-ST-10']));
    expect(
      curriculumPlacementFor('M-ST-05')?.course,
      '중3 수학',
    );
    expect(
      curriculumPlacementFor('M-ST-01')?.course,
      '중1 수학',
    );
  });

  test('일차함수 39–42는 중2, 이차 12–28·38은 중3', () {
    final linear = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term1,
    ).firstWhere((l) => l.title == '일차함수');
    expect(linear.levelIds, contains('M-FN-39'));
    expect(linear.levelIds, contains('M-FN-42'));
    expect(linear.levelIds, isNot(contains('M-FN-03')));
    expect(linear.levelIds, isNot(contains('M-FN-12')));
    final quad = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle3Term1,
    ).firstWhere((l) => l.title == '이차함수');
    expect(quad.levelIds, contains('M-FN-12'));
    expect(quad.levelIds, contains('M-FN-38'));
    expect(curriculumPlacementFor('M-FN-39')?.unit, '일차함수');
    expect(curriculumPlacementFor('M-FN-12')?.unit, '이차함수');
  });

  test('중2 연립과 중1 일차방정식을 가르고, 공수1에 행렬이 있다', () {
    final m1Eq = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    ).firstWhere((l) => l.title == '일차방정식').levelIds;
    expect(m1Eq, contains('M-EQ-01'));
    expect(m1Eq, isNot(contains('M-EQ-08')));
    final sys = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term1,
    ).firstWhere((l) => l.title.contains('연립')).levelIds;
    expect(sys, contains('M-EQ-08'));
    final common1 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.commonMath1,
    ).map((l) => l.title).toList();
    expect(common1.first, '다항식');
    expect(common1, contains('행렬'));
  });

  test('진도별 탭은 2022 학년·과목 순서이다', () {
    expect(
      CurriculumProgressTab.values.map((t) => t.labelKo).toList(),
      [
        '초1',
        '초2',
        '초3',
        '초4',
        '초5',
        '초6',
        '중1 1학기',
        '중1 2학기',
        '중2 1학기',
        '중2 2학기',
        '중3 1학기',
        '중3 2학기',
        '공통수학1',
        '공통수학2',
        '대수',
        '미적분Ⅰ',
        '확률과 통계',
        '기하',
      ],
    );
    final common2 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.commonMath2,
    ).map((l) => l.title).toList();
    expect(common2, ['도형의 방정식', '집합과 명제', '함수와 그래프']);
    final algebra = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.algebra,
    ).map((l) => l.title).toList();
    expect(algebra, ['지수함수와 로그함수', '삼각함수', '수열']);
  });

  test('공통수학1 경우의 수에 순열·조합을 포함하고 확통 트리와 중복하지 않는다', () {
    final common1 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.commonMath1,
    );
    final counting = common1.firstWhere((l) => l.title == '경우의 수');
    expect(counting.levelIds, contains('H-PR-01'));
    expect(counting.levelIds, contains('H-PE-01'));
    expect(counting.levelIds, contains('H-CB-01'));

    final stats = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.probabilityStats,
    );
    expect(stats.map((l) => l.title), isNot(contains('순열과 조합')));
    expect(stats.expand((l) => l.levelIds), isNot(contains('H-PE-01')));
    expect(stats.expand((l) => l.levelIds), isNot(contains('H-CB-01')));
  });

  test('학년별에만 있던 레벨이 진도 행에 연결된다', () {
    // 2026-11-17: 「초등」 탭을 초1~초6으로 나눔. 약수와 배수는 초5 1학기.
    final e5t1 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.elementary5,
    ).firstWhere((l) => l.title == '1학기');
    expect(e5t1.levelIds, containsAll(['E-MUL-11', 'E-MUL-12']));
    final e2t1 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.elementary2,
    ).firstWhere((l) => l.title == '1학기');
    expect(e2t1.levelIds.last, 'E-DATA-01');
    final e5t2 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.elementary5,
    ).firstWhere((l) => l.title == '2학기');
    expect(e5t2.levelIds.last, 'E-DATA-08');

    final linear = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    ).firstWhere((l) => l.title == '일차방정식');
    expect(linear.levelIds, contains('M-EQ-18'));
    expect(linear.levelIds, isNot(contains('M-EQ-08')));

    final chance = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term2,
    ).firstWhere((l) => l.title == '경우의 수와 확률');
    expect(chance.levelIds, containsAll(['M-PR-16', 'M-PR-17', 'M-PR-18', 'M-PR-19']));
    expect(
      chance.levelIds,
      [
        'M-PR-01',
        'M-PR-02',
        'M-PR-03',
        'M-PR-04',
        'M-PR-13',
        'M-PR-05',
        'M-PR-18',
        'M-PR-06',
        'M-PR-19',
        'M-PR-07',
        'M-PR-08',
        'M-PR-09',
        'M-PR-10',
        'M-PR-11',
        'M-PR-14',
        'M-PR-16',
        'M-PR-15',
        'M-PR-12',
        'M-PR-17',
      ],
    );

    final factors = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    ).firstWhere((l) => l.title == '소인수분해');
    expect(factors.levelIds, containsAll(['M-DIVM-09', 'M-DIVM-11']));
    expect(factors.levelIds, isNot(contains('M-DIVM-10')));

    final highEq = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.commonMath1,
    ).firstWhere((l) => l.title == '방정식과 부등식');
    expect(highEq.levelIds, contains('H-EQ-23'));
    expect(highEq.levelIds, isNot(contains('H-EQ-24')));

    final integers = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    ).firstWhere((l) => l.title == '정수와 유리수');
    expect(integers.levelIds, isNot(contains('M-ADD-07')));
  });

  test('고등 방정식 행은 진도와 같은 H-EQ를 도구 순서로 보여 준다', () {
    final section = equationSkillTreeSections.firstWhere(
      (s) => s.branch == EquationSkillBranch.systemEquation,
    );
    expect(section.levelIds, [
      'H-EQ-01',
      'H-EQ-02',
      'H-EQ-03',
      'H-EQ-04',
      'H-EQ-05',
      'H-EQ-06',
      'H-EQ-07',
      'H-EQ-08',
      'H-EQ-09',
      'H-EQ-10',
      'H-EQ-11',
      'H-EQ-12',
      'H-EQ-13',
      'H-EQ-14',
      'H-EQ-15',
      'H-EQ-16',
      'H-EQ-17',
      'H-EQ-18',
      'H-EQ-19',
      'H-EQ-20',
      'H-EQ-21',
      'H-EQ-22',
      'H-EQ-23',
    ]);
    final linear = equationSkillTreeSections.firstWhere(
      (s) => s.branch == EquationSkillBranch.linearEquation,
    );
    expect(linear.levelIds, hasLength(18));
  });

  testWidgets('고등 방정식 행 문구', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context)!;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(
      EquationSkillBranch.systemEquation.label(l10n),
      '고등 방정식·부등식',
    );
  });
}
