import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_legacy_links.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

/// 숙제·대결 수학을 새 초·중등 학습소에 다시 잇는 작업의 지킴 테스트.
void main() {
  final code = RegExp(r'\b[EMH]-[A-Z]{2,}|\b(add|sub|mul|div)_\d');
  final implemented = {
    for (final l in allSkillLevels)
      if (l.implemented) l.id,
  };

  void walk(HomeworkTreeNode n, void Function(HomeworkTreeNode) f) {
    f(n);
    for (final c in n.children) {
      walk(c, f);
    }
  }

  String? gradeOfLeaf(String id) {
    for (final r in MathHomeworkCatalog.byGrade()) {
      if (r.leafIds.contains(id)) return r.titleKo;
    }
    return null;
  }

  String? unitOfLeaf(String id) {
    for (final r in MathHomeworkCatalog.byGrade()) {
      for (final u in r.children) {
        if (u.leafIds.contains(id)) return u.titleKo;
      }
    }
    return null;
  }

  group('학습소 ↔ 기존 레벨 별칭표', () {
    test('연결된 레벨은 모두 있는 레벨이고 보충 연결은 트리 데이터와 겹치지 않는다', () {
      for (final e in ElemLegacyLinks.byLevel.entries) {
        expect(implemented, contains(e.key));
        expect(e.value, isNotEmpty);
      }
      for (final e in ElemLegacyLinks.supplemental.entries) {
        final grade = e.key.startsWith('중3')
            ? 9
            : e.key.startsWith('중2')
            ? 8
            : 7;
        final tree = ElemCourses.forGrade(grade)!.treeById(e.key);
        expect(tree, isNotNull, reason: e.key);
        for (final id in e.value) {
          expect(implemented, contains(id), reason: id);
          expect(tree!.legacyLevelIds, isNot(contains(id)), reason: id);
          final link = ElemLegacyLinks.forLevel(
            id,
          ).firstWhere((l) => l.treeId == e.key);
          expect(link.supplemental, isTrue);
        }
      }
    });

    test('트리 데이터의 연결은 하나도 빠지지 않는다', () {
      for (final g in ElemLegacyLinks.grades) {
        for (final u in ElemCourses.forGrade(g)!.units) {
          for (final t in u.allTrees) {
            expect(
              ElemLegacyLinks.levelIdsOf(t).take(t.legacyLevelIds.length),
              t.legacyLevelIds,
              reason: t.id,
            );
          }
        }
      }
    });

    test('보이는 이름에 내부 ID·수식 표기가 없다', () {
      for (final links in ElemLegacyLinks.byLevel.values) {
        for (final l in links) {
          expect(l.labelKo, isNot(contains('^{')), reason: l.labelKo);
          expect(code.hasMatch(l.labelKo), isFalse, reason: l.labelKo);
        }
      }
      expect(plainMathTitle('y = ax^{2} + bx + c'), 'y = ax² + bx + c');
      expect(
        ElemLegacyLinks.primaryFor('M-ADD-08')!.labelKo,
        '중3 · 근호를 포함한 식의 계산 · 근호를 포함한 식의 덧셈과 뺄셈',
      );
    });
  });

  group('elem: 숙제 유형 · 최소 버전', () {
    test('단계 ID 규칙과 트리 찾기가 맞다', () {
      expect(ElemHomework.isElemStage('elem:초1-덧뺄-01'), isTrue);
      expect(ElemHomework.isElemStage('add_01'), isFalse);
      expect(ElemHomework.treeIdOf('elem:초1-덧뺄-01'), '초1-덧뺄-01');
      expect(ElemHomework.treeOf('elem:초1-덧뺄-01')?.title, '모으기와 가르기');
      expect(ElemHomework.treeOf('elem:없는-트리'), isNull);
      expect(ElemHomework.unlinkedTrees(), hasLength(60));
    });

    test('최소 버전보다 낮은 앱과 없는 트리는 열 수 없다', () {
      const id = 'elem:초1-덧뺄-01';
      expect(ElemHomework.updateMessage, '앱을 업데이트해 주세요');
      expect(
        ElemHomework.meetsMinVersion(
          requiredVersion: '0.1.4',
          currentVersion: '0.1.3',
          currentBuild: 99,
        ),
        isFalse,
      );
      expect(
        ElemHomework.meetsMinVersion(
          requiredVersion: '0.1.4',
          currentVersion: '0.1.4',
          currentBuild: 32,
        ),
        isTrue,
      );
      expect(ElemHomework.isAvailable(id), isTrue);
      expect(
        ElemHomework.isAvailable(id, minAppVersion: '9.0.0'),
        isFalse,
      );
      expect(ElemHomework.isAvailable('elem:없는-트리'), isFalse);
      expect(ElemHomework.score100(9, 10), 90);
      expect(ElemHomework.score100(0, 0), 0);
    });
  });

  group('숙제 · 학습소별', () {
    test('학습소별 리프는 elem: 트리이고 이름에 내부 코드가 없다', () {
      final gradeLeaves = [
        for (final r in MathHomeworkCatalog.byGrade()) ...r.leafIds,
      ];
      expect(gradeLeaves.toSet(), implemented);
      expect(gradeLeaves.length, implemented.length);

      final center = MathHomeworkCatalog.byCenter();
      expect(center.map((r) => r.titleKo).first, '초등 1학년 수학');
      expect(center.map((r) => r.titleKo).toList().sublist(9),
          ['고1 수학', '고2 수학', '고3 수학']);
      final all = <String>{};
      var treeCount = 0;
      for (final r in center) {
        expect(r.leafIds.toSet().length, r.leafIds.length, reason: r.titleKo);
        all.addAll(r.leafIds);
        walk(r, (n) {
          expect(n.titleKo, isNot(contains('^{')), reason: n.titleKo);
          expect(code.hasMatch(n.titleKo), isFalse, reason: n.titleKo);
          if (n.isLeaf) {
            expect(ElemHomework.isElemStage(n.id), isTrue, reason: n.id);
            expect(ElemHomework.treeOf(n.id), isNotNull, reason: n.id);
            treeCount++;
          }
        });
      }
      expect(treeCount, greaterThan(300));
      expect(all.where(ElemHomework.isElemStage).length, all.length);
      expect(
        MathHomeworkCatalog.rootsFor(MathHomeworkMode.byCenter).length,
        center.length,
      );
      expect(MathHomeworkMode.byCenter.labelKo, '학습소별');
    });

    test('고등은 과목별 실제 단원 순서이고 기존 학습소 진입 ID를 사용한다', () {
      final high = MathHomeworkCatalog.byCenter().skip(9).toList();
      expect(high[0].children.map((r) => r.titleKo), ['공통수학1', '공통수학2']);
      expect(high[1].children.map((r) => r.titleKo), ['대수', '미적분Ⅰ']);
      final h3 = high.last;
      expect(h3.children.map((r) => r.titleKo), ['미적분Ⅱ', '확률과 통계', '기하와 벡터']);
      final prob = h3.children.firstWhere((r) => r.titleKo == '확률과 통계');
      expect(prob.children.map((r) => r.id), ['mathl:12:h3-comb', 'mathl:12:h3-prob', 'mathl:12:h3-stat']);
      for (final r in high) {
        for (final id in r.leafIds) {
          expect(ElemHomework.isHighStage(id), isTrue, reason: id);
          expect(ElemHomework.treeOf(id)?.stages, isNotEmpty, reason: id);
        }
      }
    });

    test('연결되지 않은 새 트리 60개가 학습소별에 들어 있다', () {
      final centerIds = {
        for (final r in MathHomeworkCatalog.byCenter()) ...r.leafIds,
      };
      final unlinked = ElemHomework.unlinkedTrees();
      expect(unlinked, hasLength(60));
      for (final row in unlinked) {
        expect(
          centerIds,
          contains(ElemHomework.stageIdOf(row.tree.id)),
          reason: row.tree.id,
        );
      }
    });

    test('근호 계산 트리는 elem: 리프로 있다', () {
      final m3 = MathHomeworkCatalog.byCenter().firstWhere(
        (r) => r.titleKo == '중3 수학',
      );
      expect(m3.leafIds, contains('elem:중3-근호계산-03'));
    });
  });

  group('숙제 학년 칸', () {
    test('학년이 맞지 않던 9개는 제 학년으로 옮겨지고 ID는 그대로다', () {
      const moved = {
        'mul_10': '초등 3~4학년',
        'div_10': '초등 3~4학년',
        'E-PCT-04': '초등 5~6학년',
        'E-PCT-09': '초등 5~6학년',
        'E-PCT-10': '초등 5~6학년',
        'M-EXP-01': '중1',
        'M-GEO-61': '중2',
        'M-ST-05': '중1',
        'M-ST-06': '중1',
      };
      for (final e in moved.entries) {
        expect(implemented, contains(e.key));
        expect(gradeOfLeaf(e.key), e.value, reason: e.key);
        expect(findSkillLevel(e.key)?.id, e.key);
      }
      expect(unitOfLeaf('mul_10'), '초3 · 2학기');
      expect(unitOfLeaf('M-EXP-01'), '1학기 · 정수와 유리수');
      expect(unitOfLeaf('M-GEO-61'), '2학기 · 삼각형의 성질');
      expect(unitOfLeaf('M-ST-05'), '2학기 · 자료의 정리와 해석');
    });

    test('교과 범위 경계 단계는 학년 칸을 그대로 둔다', () {
      expect(gradeOfLeaf('E-EQ-05'), '초등 5~6학년');
      expect(gradeOfLeaf('M-POLY-07'), '중2');
      expect(gradeOfLeaf('M-POLY-08'), '중2');
      expect(gradeOfLeaf('M-POLY-09'), '중2');
      expect(gradeOfLeaf('E-NUM-06'), '초등 1~2학년');
      expect(gradeOfLeaf('E-MUL-10'), '초등 3~4학년');
      expect(gradeOfLeaf('E-DIV-10'), '초등 3~4학년');
      expect(gradeOfLeaf('E-PAT-01'), '초등 1~2학년');
      expect(gradeOfLeaf('E-ANG-01'), '초등 3~4학년');
      expect(gradeOfLeaf('M-FN-31'), '중1');
    });
  });

  group('대결 수학', () {
    final roots = DuelStageTrees.mathTree(scope: DuelMathScope.mixed);
    final leaves = <HomeworkTreeNode>[];
    for (final r in roots) {
      walk(r, (n) {
        if (n.isLeaf) leaves.add(n);
      });
    }

    test('잎 제목에 내부 코드가 없다', () {
      for (final l in leaves) {
        expect(code.hasMatch(l.titleKo), isFalse, reason: l.titleKo);
      }
      final byId = {for (final l in leaves) l.id: l.titleKo};
      expect(byId['M-ADD-01'], startsWith('덧셈 · '));
      expect(byId['M-DIV-07'], startsWith('나눗셈 · '));
      for (final id in DuelStageTrees.noQuestionHoldIds) {
        expect(byId.containsKey(id), isFalse, reason: id);
      }
    });

    test('최신 고등과 기존 초·중등 학습소가 대결 나무에 있다', () {
      expect(roots.first.titleKo, '고등 수학학습소');
      final labels = roots.map((root) => root.titleKo).toList();
      expect(labels, containsAllInOrder(['초등 학습소', '중등 수학학습소']));
      final labIds = {
        for (final r in DuelStageTrees.elemLabMathTree()) ...r.leafIds,
      };
      final previousLabIds = {
        for (final row in ElemHomework.unlinkedTrees())
          ElemHomework.stageIdOf(row.tree.id),
      };
      expect(previousLabIds, hasLength(60));
      expect(labIds, containsAll(previousLabIds));
      expect(labIds.any(ElemHomework.isHighStage), isTrue);
      for (final id in labIds) {
        expect(ElemHomework.isElemStage(id), isTrue, reason: id);
        expect(leaves.map((l) => l.id), contains(id));
      }
    });

    test('대결 기본·심화는 학습소 기초와 응용 순환을 가른다', () {
      final basic = {
        for (final r in DuelStageTrees.mathTree(scope: DuelMathScope.basic))
          ...r.leafIds,
      };
      final advanced = {
        for (final r in DuelStageTrees.mathTree(scope: DuelMathScope.advanced))
          ...r.leafIds,
      };
      final elemBasic = basic.where(ElemHomework.isElemStage).toSet();
      final elemAdv = advanced.where(ElemHomework.isElemStage).toSet();
      expect(elemBasic, isNotEmpty);
      expect(elemAdv, isNotEmpty);
      expect(elemBasic.intersection(elemAdv), isEmpty);
      final previousLabIds = {
        for (final row in ElemHomework.unlinkedTrees())
          ElemHomework.stageIdOf(row.tree.id),
      };
      expect(previousLabIds, hasLength(60));
      expect({...elemBasic, ...elemAdv}, containsAll(previousLabIds));
      for (final id in elemBasic) {
        expect(ElemHomework.treeOf(id)!.cycle, ElemCycle.foundation, reason: id);
      }
      for (final id in elemAdv) {
        final treeId = ElemHomework.treeIdOf(id)!;
        final advancedStage = ElemAdvanced.parseStageId(treeId);
        if (advancedStage == null) {
          expect(ElemHomework.treeOf(id)!.cycle, ElemCycle.applied, reason: id);
        } else {
          expect(ElemHomework.locate(advancedStage.$1), isNotNull, reason: id);
          expect(advancedStage.$2, greaterThan(0), reason: id);
        }
      }
    });

    test('초·중등 잎은 문항이 나오고 문제만으로 풀 수 있다', () {
      final touchFigure = RegExp(r'꼭짓점|변|높이|∠');
      final band = {for (final l in allSkillLevels) l.id: l.gradeBand};
      var checked = 0;
      for (final leaf in leaves) {
        if (ElemHomework.isElemStage(leaf.id)) continue;
        if (band[leaf.id] == GradeBand.high) continue;
        var qs = DuelMathQuestionFactory.build(leaf.id, rng: Random(1));
        for (var seed = 2; qs.isEmpty && seed <= 3; seed++) {
          qs = DuelMathQuestionFactory.build(leaf.id, rng: Random(seed));
        }
        expect(qs, isNotEmpty, reason: leaf.id);
        checked++;
        for (final q in qs) {
          final p = q.prompt;
          expect(code.hasMatch(p), isFalse, reason: '${leaf.id} $p');
          expect(p, isNot(contains('읽는 법')), reason: leaf.id);
          expect(p, isNot(contains('오른쪽 줄기와 잎 그림')), reason: leaf.id);
          if (!q.hasGeometry && p.contains('터치')) {
            expect(touchFigure.hasMatch(p), isFalse, reason: '${leaf.id} $p');
          }
        }
      }
      expect(checked, greaterThan(600));
    });

    test('줄기와 잎 그림·도수분포표 자료가 문제에 붙는다', () {
      final stem = DuelMathQuestionFactory.build('M-ST-11', rng: Random(4));
      expect(stem, isNotEmpty);
      for (final q in stem) {
        expect(q.prompt, contains('│'), reason: q.prompt);
      }
      final freq = DuelMathQuestionFactory.build('M-ST-02', rng: Random(4));
      expect(freq.any((q) => q.prompt.contains('계급 │ 도수')), isTrue);
      for (final q in freq) {
        expect(q.prompt, isNot(contains('합계')), reason: q.prompt);
      }
    });
  });

  group('온라인 기초 채널', () {
    test('add_01, add_02는 기초 채널에서 빠지고 학습소·레벨에는 남아 있다', () {
      expect(DuelOnlineBands.foundation, isNot(contains('add_01')));
      expect(DuelOnlineBands.foundation, isNot(contains('add_02')));
      expect(DuelOnlineBands.foundation, hasLength(24));
      expect(implemented, containsAll(['add_01', 'add_02']));
      final gradeIds = {
        for (final r in MathHomeworkCatalog.byGrade()) ...r.leafIds,
      };
      expect(gradeIds, containsAll(['add_01', 'add_02']));
    });
  });

  group('새 트리 문항 검산', () {
    const sampleIds = [
      'elem:초1-덧뺄-01',
      'elem:초2-곱셈-03',
      'elem:초3-분소-03',
      'elem:초3-분수-02',
      'elem:초2-세자리-02',
      'elem:초1-수9-02',
      'elem:초2-곱셈-01',
      'elem:중2-순환-01',
      'elem:중3-통계-01',
      'elem:초3-분수-03',
      'elem:초1-수50-01',
      'elem:중2-순환-02',
      'elem:초2-네자리-02',
      'elem:초3-분소-01',
    ];

    test('표본 트리에서 만든 문항의 정답을 직접 계산해 대조한다', () {
      var verified = 0;
      final notes = <String>[];
      for (final id in sampleIds) {
        final tree = ElemHomework.treeOf(id);
        expect(tree, isNotNull, reason: id);
        final problems = tree!.stages.first.buildSet(Random(11), count: 12);
        expect(problems, isNotEmpty, reason: id);
        for (final p in problems) {
          expect(p.isCorrect(p.answer), isTrue, reason: '$id ${p.prompt}');
          expect(code.hasMatch(p.prompt), isFalse, reason: p.prompt);
          final expected = independentAnswer(p.prompt);
          if (expected == null) continue;
          expect(
            p.isCorrect(expected) || answersAgree(p.answer, expected),
            isTrue,
            reason: '$id\nQ: ${p.prompt}\n답: ${p.answer}\n계산: $expected',
          );
          verified++;
          notes.add('$id | ${p.prompt.replaceAll('\n', ' / ')} | ${p.answer} | $expected');
        }
      }
      expect(verified, greaterThanOrEqualTo(12), reason: '검산 $verified개\n${notes.join('\n')}');
      expect(
        {for (final n in notes) n.split(' | ').first}.length,
        greaterThanOrEqualTo(8),
        reason: '트리 다양성 ${{for (final n in notes) n.split(' | ').first}}',
      );
    });

    test('대결용으로 바뀐 새 트리 문항도 정답이 보기 안에 있다', () {
      var withQuestions = 0;
      for (final id in sampleIds) {
        final qs = DuelMathQuestionFactory.build(id, rng: Random(11));
        if (qs.isEmpty) continue;
        withQuestions++;
        for (final q in qs) {
          expect(q.options, hasLength(4), reason: q.prompt);
          expect(q.correctIndex, inInclusiveRange(0, 3));
          expect(code.hasMatch(q.prompt), isFalse, reason: q.prompt);
          expect(q.prompt.contains('터치') && RegExp(r'꼭짓점|변|높이|∠').hasMatch(q.prompt), isFalse);
          final expected = independentAnswer(q.prompt);
          if (expected == null) continue;
          expect(
            answersAgree(q.options[q.correctIndex], expected),
            isTrue,
            reason: '$id ${q.prompt} 보기=${q.options[q.correctIndex]} 계산=$expected',
          );
        }
      }
      expect(withQuestions, greaterThanOrEqualTo(8));
    });
  });
}

/// 문제 글만 보고 직접 계산한 정답. 계산할 수 없으면 null.
String? independentAnswer(String prompt) {
  final s = prompt.replaceAll('−', '-').replaceAll(' ', '');
  final t = s.replaceAll(',', '');

  final gather = RegExp(r'(\d+)[와과](\d+)[를을]모으면얼마').firstMatch(s);
  if (gather != null) {
    return '${int.parse(gather[1]!) + int.parse(gather[2]!)}';
  }
  final split = RegExp(r'(\d+)은(\d+)[와과]□로갈').firstMatch(s);
  if (split != null) {
    return '${int.parse(split[1]!) - int.parse(split[2]!)}';
  }
  final toTen = RegExp(r'(\d+)[와과]몇을모으면10').firstMatch(s);
  if (toTen != null) {
    return '${10 - int.parse(toTen[1]!)}';
  }
  final addToMul = RegExp(r'^(\d+)(?:\+\1)+를곱셈식으로나타내면').firstMatch(t);
  if (addToMul != null) {
    final term = int.parse(addToMul[1]!);
    final parts = t.split('를')[0].split('+');
    if (parts.every((p) => p == '$term')) {
      return '$term × ${parts.length}';
    }
  }
  final repeat = RegExp(r'^((?:\d+\+)+)(\d+)=(\d+)×□').firstMatch(t);
  if (repeat != null) {
    final parts = '${repeat[1]}${repeat[2]}'.split('+');
    return '${parts.length}';
  }
  final timesBox = RegExp(r'(\d+)×(\d+)=□').firstMatch(t);
  if (timesBox != null) {
    return '${int.parse(timesBox[1]!) * int.parse(timesBox[2]!)}';
  }
  final bundles = RegExp(r'(\d+)개씩(\d+)묶음은모두몇개').firstMatch(s);
  if (bundles != null) {
    return '${int.parse(bundles[1]!) * int.parse(bundles[2]!)}';
  }
  final groups = RegExp(r'(\d+)개를(\d+)개씩묶으면몇묶음').firstMatch(s);
  if (groups != null) {
    return '${int.parse(groups[1]!) ~/ int.parse(groups[2]!)}';
  }
  final skip = RegExp(r'(\d+)씩뛰어세었어요.*?([\d,，]+)□').firstMatch(s);
  if (skip != null) {
    final step = int.parse(skip[1]!);
    final nums = skip[2]!.split(RegExp(r'[,，]')).where((e) => e.isNotEmpty).map(int.parse).toList();
    if (nums.isNotEmpty) return '${nums.last + step}';
  }
  final cmMm = RegExp(r'(\d+)cm(\d+)mm=□cm').firstMatch(t);
  if (cmMm != null) {
    final a = int.parse(cmMm[1]!), b = int.parse(cmMm[2]!);
    final v = a + b / 10;
    final out = v.toStringAsFixed(1);
    return out.endsWith('.0') ? out.substring(0, out.length - 2) : out;
  }
  final tenths = RegExp(r'0\.1이(\d+)개이면').firstMatch(t);
  if (tenths != null) {
    final n = int.parse(tenths[1]!);
    final v = n / 10;
    final out = v.toStringAsFixed(1);
    return out.endsWith('.0') ? '${v.toInt()}' : out;
  }
  final fracDec = RegExp(r'(\d+)/10을소수로쓰면').firstMatch(t);
  if (fracDec != null) {
    return '0.${fracDec[1]}';
  }
  final bigger = RegExp(r'더큰수는\?').hasMatch(t);
  if (bigger) {
    return null;
  }
  final leftoverFruit = RegExp(r'귤(\d+)개가운데(\d+)개를').firstMatch(s);
  if (leftoverFruit != null) {
    final n = int.parse(leftoverFruit[1]!), b = int.parse(leftoverFruit[2]!);
    return '$n − $b';
  }
  final bus = RegExp(r'친구(\d+)명이타고있었고,(\d+)명이더').firstMatch(s);
  if (bus != null) {
    final a = int.parse(bus[1]!), b = int.parse(bus[2]!);
    return '$a + $b';
  }
  final placeSum4 = RegExp(r'1000이(\d+)개,100이(\d+)개,10이(\d+)개,1이(\d+)개이면').firstMatch(s);
  if (placeSum4 != null) {
    return '${1000 * int.parse(placeSum4[1]!) + 100 * int.parse(placeSum4[2]!) + 10 * int.parse(placeSum4[3]!) + int.parse(placeSum4[4]!)}';
  }
  final placeSum = RegExp(r'(?<!\d)100이(\d+)개,10이(\d+)개,1이(\d+)개이면').firstMatch(s);
  if (placeSum != null) {
    return '${100 * int.parse(placeSum[1]!) + 10 * int.parse(placeSum[2]!) + int.parse(placeSum[3]!)}';
  }
  final place = RegExp(r'(\d+)에서백의자리의?숫자는').firstMatch(t);
  if (place != null) {
    final n = int.parse(place[1]!);
    return '${(n ~/ 100) % 10}';
  }
  final placeTenVal = RegExp(r'(\d+)에서십의자리숫자\d+은얼마를나타낼').firstMatch(t);
  if (placeTenVal != null) {
    final n = int.parse(placeTenVal[1]!);
    return '${((n ~/ 10) % 10) * 10}';
  }
  final placeThou = RegExp(r'(\d+)에서천의자리의?숫자는').firstMatch(t);
  if (placeThou != null) {
    final n = int.parse(placeThou[1]!);
    return '${(n ~/ 1000) % 10}';
  }
  final decomp = RegExp(r'(\d+)=(\d+)\+□\+(\d+)').firstMatch(t);
  if (decomp != null) {
    return '${int.parse(decomp[1]!) - int.parse(decomp[2]!) - int.parse(decomp[3]!)}';
  }
  final oneBigger = RegExp(r'(\d+)보다1큰수').firstMatch(t);
  if (oneBigger != null) {
    return '${int.parse(oneBigger[1]!) + 1}';
  }
  final oneSmaller = RegExp(r'(\d+)보다1작은수').firstMatch(t);
  if (oneSmaller != null) {
    return '${int.parse(oneSmaller[1]!) - 1}';
  }
  final prev = RegExp(r'(\d+)바로앞의수는').firstMatch(t);
  if (prev != null) {
    return '${int.parse(prev[1]!) - 1}';
  }
  final next = RegExp(r'(\d+)바로다음수는').firstMatch(t);
  if (next != null) {
    return '${int.parse(next[1]!) + 1}';
  }
  final eggs = RegExp(r'10개씩묶음(\d+)개와낱개(\d+)개는몇').firstMatch(s);
  if (eggs != null) {
    return '${10 * int.parse(eggs[1]!) + int.parse(eggs[2]!)}';
  }
  final leftoverTens = RegExp(r'(\d+)은10개씩묶음(\d+)개와낱개몇개').firstMatch(s);
  if (leftoverTens != null) {
    return '${int.parse(leftoverTens[1]!) - 10 * int.parse(leftoverTens[2]!)}';
  }
  final mixedImp = RegExp(r'(\d+)와(\d+)/(\d+)를가분수로').firstMatch(t);
  if (mixedImp != null) {
    final a = int.parse(mixedImp[1]!), b = int.parse(mixedImp[2]!), c = int.parse(mixedImp[3]!);
    return '${a * c + b}/$c';
  }
  final improper = RegExp(r'(\d+)/(\d+)를대분수로').firstMatch(t);
  if (improper != null) {
    final a = int.parse(improper[1]!), b = int.parse(improper[2]!);
    return '${a ~/ b}와 ${a % b}/$b';
  }
  final unitFrac = RegExp(r'(\d+)와(\d+)/(\d+)은1/(\d+)이몇개').firstMatch(t);
  if (unitFrac != null) {
    final a = int.parse(unitFrac[1]!), b = int.parse(unitFrac[2]!);
    final c = int.parse(unitFrac[3]!), d = int.parse(unitFrac[4]!);
    if (c == d) return '${a * c + b}';
    if ((a * c + b) * d % c == 0) return '${(a * c + b) * d ~/ c}';
  }
  final scale = RegExp(r'\{(\d+)/(\d+)\}=\{□/(\d+)\}').firstMatch(t);
  if (scale != null) {
    final a = int.parse(scale[1]!), b = int.parse(scale[2]!), c = int.parse(scale[3]!);
    if (c % b == 0) return '${a * (c ~/ b)}';
  }
  final finiteQ = RegExp(r'\{(\d+)/(\d+)\}을소수로나타내면유한소수와무한소수').firstMatch(t);
  if (finiteQ != null) {
    var a = int.parse(finiteQ[1]!), b = int.parse(finiteQ[2]!);
    final g = a.gcd(b);
    b = b ~/ g;
    while (b % 2 == 0) {
      b ~/= 2;
    }
    while (b % 5 == 0) {
      b ~/= 5;
    }
    return b == 1 ? '유한소수' : '무한소수';
  }
  final fracToDec = RegExp(r'\{(\d+)/(\d+)\}을소수로나타내면\?').firstMatch(t);
  if (fracToDec != null) {
    final a = int.parse(fracToDec[1]!), b = int.parse(fracToDec[2]!);
    final v = a / b;
    var out = v.toStringAsFixed(12);
    out = out.replaceFirst(RegExp(r'0+$'), '');
    if (out.endsWith('.')) out = out.substring(0, out.length - 1);
    return out;
  }
  final avg = RegExp(r'자료([\d,]+)의평균은').firstMatch(s);
  if (avg != null) {
    final xs = avg[1]!.split(',').where((e) => e.isNotEmpty).map(int.parse).toList();
    if (xs.isEmpty) return null;
    final sum = xs.fold<int>(0, (a, b) => a + b);
    if (sum % xs.length == 0) return '${sum ~/ xs.length}';
    return (sum / xs.length).toString();
  }
  final med = RegExp(r'자료([\d,]+)의중앙값은').firstMatch(s);
  if (med != null) {
    final xs = med[1]!.split(',').where((e) => e.isNotEmpty).map(int.parse).toList()
      ..sort();
    if (xs.isEmpty) return null;
    if (xs.length.isOdd) return '${xs[xs.length ~/ 2]}';
    final a = xs[xs.length ~/ 2 - 1], b = xs[xs.length ~/ 2];
    if ((a + b) % 2 == 0) return '${(a + b) ~/ 2}';
    return ((a + b) / 2).toString();
  }
  return null;
}
bool answersAgree(String raw, String expected) {
  String norm(String s) => s
      .trim()
      .replaceAll('−', '-')
      .replaceAll(' ', '')
      .replaceAll('과', '와')
      .replaceAll('×', '*')
      .replaceAll('+', '+');
  if (norm(raw) == norm(expected)) return true;
  final a = double.tryParse(norm(raw));
  final b = double.tryParse(norm(expected));
  if (a != null && b != null && (a - b).abs() < 1e-9) return true;
  return false;
}
