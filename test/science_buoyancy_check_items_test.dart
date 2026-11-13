import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/science_buoyancy_check_sources.dart';
import 'package:morpheusmath/features/science/data/science_buoyancy_sources.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_item_sources.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 부력 이론 노드의 개념 문제 13개(`P-FL-03-K-1`~`K-13`)를 점검한다.
void main() {
  final sources = ScienceBuoyancyCheckSources.all;

  /// 한 소스의 문항을 넓게 뽑는다(풀은 시드 여러 개, 생성형은 값 조합 전부).
  List<SciencePredictItem> drawAll(ScienceItemSource s, {int pool = 300}) {
    if (s is ScienceParamTemplate) {
      var n = 0;
      return [
        for (final v in s.allValueSets()) s.materializeWith(v, Random(n++)).item,
      ];
    }
    return ScienceChoiceBalance.simulate(s, draws: pool);
  }

  String textOf(SciencePredictItem i) =>
      '${i.question}\n${i.choices.join('\n')}\n${i.why}\n'
      '${(i.wrongReasons ?? const <String?>[]).whereType<String>().join('\n')}\n'
      '${i.tables.expand((t) => [...t.headers, ...t.rows.expand((r) => r)]).join('\n')}';

  group('문항 구성', () {
    test('13개이고 id가 K-1~K-13이며 쪽 배치와 맞는다', () {
      expect(sources.length, 13);
      expect(
        sources.map((s) => s.slotId).toList(),
        [for (var i = 1; i <= 13; i++) 'P-FL-03-K-$i'],
      );
      expect(sources.whereType<ScienceParamTemplate>().length, 4);
      expect(sources.whereType<ScienceChoicePool>().length, 9);

      final pages = PhysicsCurriculumPages.forTopic('P-FL-03');
      final byPage = [
        for (var i = 0; i < 6; i++) pages[i].checkIds,
      ];
      expect(byPage, [
        ['P-FL-03-K-1', 'P-FL-03-K-2'],
        ['P-FL-03-K-3'],
        ['P-FL-03-K-4', 'P-FL-03-K-5'],
        ['P-FL-03-K-6', 'P-FL-03-K-7', 'P-FL-03-K-8'],
        ['P-FL-03-K-9', 'P-FL-03-K-10', 'P-FL-03-K-11'],
        ['P-FL-03-K-12', 'P-FL-03-K-13'],
      ]);
      expect(pages.length, 7);
      expect(pages[6].checkIds, isEmpty);
    });

    test('등록부와 도우미가 13개를 모두 돌려준다', () {
      expect(ScienceConceptChecks.idsOfTopic('P-FL-03').length, 13);
      expect(ScienceConceptChecks.countOf('P-FL-03'), 13);
      for (final s in sources) {
        expect(ScienceConceptChecks.isCheckId(s.slotId), isTrue);
        final item = ScienceConceptChecks.itemFor(s.slotId)!;
        expect(item.choices.length, 4);
        expect(item.id, s.slotId);
      }
      expect(ScienceConceptChecks.itemFor('P-FL-03-P-1'), isNull);
      expect(ScienceConceptChecks.isCheckId('P-FL-03-P-1'), isFalse);
    });

    test('연습·대결·기존 소스와 id가 겹치지 않고 기존 등록부에 들어 있지 않다', () {
      final practiceIds = {
        for (final i in PhysicsCurriculumPractice.forTopic('P-FL-03')) i.id,
      };
      final existing = {for (final s in ScienceItemSources.all) s.slotId};
      for (final s in sources) {
        expect(practiceIds.contains(s.slotId), isFalse, reason: s.slotId);
        expect(existing.contains(s.slotId), isFalse, reason: s.slotId);
      }
      for (final id in practiceIds) {
        expect(id.contains('-K-'), isFalse, reason: id);
      }
    });

    test('모든 소스의 검증 목록이 비어 있다', () {
      for (final s in sources) {
        expect(s.validate(), isEmpty, reason: s.slotId);
      }
    });
  });

  group('보기 길이·정답 위치 균형', () {
    for (final s in sources) {
      test('${s.slotId} 정답이 가장 긴 비율 0.3 이하, 정답 위치 22~28%', () {
        final items = ScienceChoiceBalance.simulate(s, draws: 2000);
        final stats = ScienceChoiceBalance.measure(items);
        expect(
          stats.longestRatio,
          lessThanOrEqualTo(ScienceChoiceBalance.targetLongestRatio),
          reason: s.slotId,
        );
        final pos = ScienceChoiceBalance.positionShares(items, 4);
        for (final share in pos) {
          expect(share, inInclusiveRange(0.22, 0.28), reason: '${s.slotId} $pos');
        }
      });
    }
  });

  group('글 규칙', () {
    final forbidden = <String, RegExp>{
      '족보': RegExp('족보'),
      '2015': RegExp('2015'),
      '2022': RegExp('2022'),
      '본길': RegExp('본길'),
      '옆길': RegExp('옆길'),
      '숙제': RegExp('숙제'),
      '교육과정': RegExp('교육과정'),
      '중1': RegExp('중1|중학교 ?1학년'),
      '별': RegExp('(?<![가-힣])(?:이|다음|옆|뒤|이웃) 별(?!자리|빛|똥)'),
      'TODO': RegExp('TODO|임시|샘플'),
      '앱': RegExp('(?<![가-힣])앱'),
      '한자': RegExp('[\u4e00-\u9fff]'),
    };
    final soft = RegExp(r'(해요|이에요|예요|네요|세요|죠|어요|아요|까요)[.?!]?\s*$');

    test('금지어가 없고 문제·보기·해설이 ~다체이다', () {
      for (final s in sources) {
        for (final item in drawAll(s)) {
          final text = textOf(item);
          forbidden.forEach((label, re) {
            expect(re.hasMatch(text), isFalse, reason: '${s.slotId} $label');
          });
          expect(item.question.trim().endsWith('?'), isTrue, reason: s.slotId);
          for (final line in text.split('\n')) {
            expect(soft.hasMatch(line.trim()), isFalse, reason: '${s.slotId}: $line');
          }
          // 개념 문제는 정답 설명(why)과 보기별 '틀린 이유'(wrongReasons)를 따로 둔다.
          expect(item.hasWrongReasons, isTrue, reason: '${s.slotId} 틀린 이유 없음');
          expect(item.why.length, inInclusiveRange(20, 130), reason: s.slotId);
          final reasons = item.wrongReasons!;
          expect(reasons.length, item.choices.length, reason: s.slotId);
          for (var k = 0; k < reasons.length; k++) {
            if (k == item.correctIndex) {
              expect(reasons[k], isNull, reason: s.slotId);
            } else {
              expect(reasons[k]!.length, inInclusiveRange(10, 130), reason: '${s.slotId} ${item.choices[k]}');
            }
          }
        }
      }
    });

    test('연습 문항과 질문 문장이 겹치지 않는다', () {
      final practice = <String>{};
      for (final i in PhysicsCurriculumPractice.forTopic('P-FL-03')) {
        practice.add(i.question);
      }
      for (final s in ScienceBuoyancySources.all) {
        for (final i in drawAll(s)) {
          practice.add(i.question);
        }
      }
      for (final s in sources) {
        for (final i in drawAll(s)) {
          expect(practice.contains(i.question), isFalse, reason: i.question);
        }
      }
    });
  });

  group('생성형 검산', () {
    double num_(String s) => double.parse(RegExp(r'[\d.]+').firstMatch(s)!.group(0)!);

    test('K-4 잠긴 부피(cm³)÷100 = 부력(N)', () {
      final re = RegExp(r'부피가 (\d+) cm³인 돌');
      var n = 0;
      for (final i in drawAll(ScienceBuoyancyCheckSources.k4)) {
        final want = int.parse(re.firstMatch(i.question)!.group(1)!) / 100;
        final right = i.choices[i.correctIndex];
        expect(right.endsWith(' N'), isTrue, reason: i.question);
        expect(num_(right), closeTo(want, 0.001), reason: i.question);
        for (var k = 0; k < i.choices.length; k++) {
          if (k != i.correctIndex) {
            expect(i.choices[k] == right, isFalse, reason: i.question);
          }
        }
        n++;
      }
      expect(n, greaterThanOrEqualTo(8));
    });

    test('K-6 밀도가 가장 큰 액체가 정답', () {
      final re = RegExp(r'\(([\d.]+) g/cm³\)');
      var n = 0;
      for (final i in drawAll(ScienceBuoyancyCheckSources.k6)) {
        final dens = [
          for (final c in i.choices) double.parse(re.firstMatch(c)!.group(1)!),
        ];
        final maxD = dens.reduce(max);
        expect(dens[i.correctIndex], maxD, reason: i.choices.join(' / '));
        expect(dens.where((d) => d == maxD).length, 1, reason: i.choices.join(' / '));
        n++;
      }
      expect(n, greaterThanOrEqualTo(8));
    });

    test('K-8 떠 있는 물체: 질량(g)÷100 = 부력(N)', () {
      final re = RegExp(r'질량이 (\d+) g인 나무토막');
      for (final i in drawAll(ScienceBuoyancyCheckSources.k8)) {
        final want = int.parse(re.firstMatch(i.question)!.group(1)!) / 100;
        expect(num_(i.choices[i.correctIndex]), closeTo(want, 0.001), reason: i.question);
        expect(i.choices[i.correctIndex].endsWith(' N'), isTrue, reason: i.question);
      }
    });

    test('K-10 평균 밀도 = 전체 질량÷전체 부피', () {
      final re = RegExp(r'전체 질량이 (\d+) g이고 .* 전체 부피가 (\d+) cm³');
      for (final i in drawAll(ScienceBuoyancyCheckSources.k10)) {
        final m = re.firstMatch(i.question)!;
        final want = int.parse(m.group(1)!) / int.parse(m.group(2)!);
        expect(num_(i.choices[i.correctIndex]), closeTo(want, 0.005), reason: i.question);
        for (var k = 0; k < i.choices.length; k++) {
          if (k != i.correctIndex) {
            expect((num_(i.choices[k]) - want).abs() > 0.005, isTrue, reason: i.question);
          }
        }
      }
    });
  });
}
