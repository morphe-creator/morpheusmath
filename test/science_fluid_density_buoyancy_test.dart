// ignore_for_file: avoid_print

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/physics_topic_practice.dart';
import 'package:morpheusmath/features/science/data/science_buoyancy_sources.dart';
import 'package:morpheusmath/features/science/data/science_density_sources.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/data/science_middle1.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 밀도(P-FL-01)·부력(P-FL-03) 시범 단원: 풀형·생성형 틀 검증, 생성형 값 전수 재계산(초안 기준표와 대조),
/// 슬롯·문항 수, 길이 균형(정답 단독 최장 0.3 이내, 단원 평균), 금지어.
/// 실행: flutter test test/science_fluid_density_buoyancy_test.dart
void main() {
  final units = <String, _Unit>{
    'P-FL-01': _Unit(
      topic: 'P-FL-01',
      sources: ScienceDensitySources.all,
      pages: 8,
      items: 23,
      pools: 11,
      gens: 5,
      figurePlaceholders: 10,
    ),
    'P-FL-03': _Unit(
      topic: 'P-FL-03',
      sources: ScienceBuoyancySources.all,
      pages: 7,
      items: 24,
      pools: 14,
      gens: 5,
      figurePlaceholders: 15,
    ),
  };

  test('두 단원의 풀형·생성형 틀은 validate()가 비어 있다', () {
    for (final unit in units.values) {
      expect(unit.sources.length, unit.pools + unit.gens, reason: unit.topic);
      for (final s in unit.sources) {
        expect(s.validate(), isEmpty, reason: s.slotId);
        expect(ScienceItemRegistry.instance.sourceFor(s.slotId), isNotNull, reason: s.slotId);
      }
    }
  });

  test('풀형 틀의 후보 수는 초안과 같고, 모든 풀이 오답 후보 하한(8개)을 채운다', () {
    for (final unit in units.values) {
      for (final s in unit.sources.whereType<ScienceChoicePool>()) {
        final expected = _poolCounts[s.slotId]!;
        expect(s.corrects.length, expected[0], reason: s.slotId);
        expect(s.wrongs.length, expected[1], reason: s.slotId);
        expect(s.wrongs.length, greaterThanOrEqualTo(ScienceChoicePool.minWrongs), reason: s.slotId);
      }
    }
  });

  test('풀형 틀마다 정답이 단독 최장 보기인 비율이 0.3 이내이고 조합이 충분하다', () {
    for (final unit in units.values) {
      for (final s in unit.sources.whereType<ScienceChoicePool>()) {
        final report = ScienceChoiceBalance.analyzePool(s, draws: 2000);
        expect(report.stats.longestRatio, lessThanOrEqualTo(ScienceChoiceBalance.targetLongestRatio), reason: '${s.slotId} 최장 비율');
        expect(report.stats.bigGapRatioOfAll, lessThanOrEqualTo(ScienceChoiceBalance.targetBigGapRatio), reason: '${s.slotId} 8자 이상');
        final signatures = {
          for (var seed = 0; seed < 200; seed++)
            s.materialize(ScienceItemSlots.randomFor(seed, s.slotId), seed: seed).signature,
        };
        expect(signatures.length, greaterThan(50), reason: '${s.slotId} 조합 가짓수');
      }
    }
  });

  test('연습 문항 수 20~40, 슬롯 id가 실제 문항 id와 같고 구체화해도 개수·순서가 같다', () {
    for (final unit in units.values) {
      final raw = unit.topic == 'P-FL-01' ? PhysicsTopicPractice.density : PhysicsTopicPractice.buoyancy;
      expect(raw.length, unit.items, reason: unit.topic);
      expect(raw.length, inInclusiveRange(20, 40));
      final ids = [for (final i in raw) i.id];
      expect(ids.toSet().length, ids.length);
      for (var n = 0; n < ids.length; n++) {
        expect(ids[n], '${unit.topic}-P-${n + 1}');
      }
      for (final s in unit.sources) {
        expect(ids, contains(s.slotId));
      }
      final served = PhysicsCurriculumPractice.forTopic(unit.topic, seed: 5);
      expect([for (final i in served) i.id], ids);
      expect(served.length - unit.sources.length, raw.length - unit.pools - unit.gens);
      for (final i in served) {
        expect(i.choices.length, 4, reason: i.id);
        expect(i.choices.toSet().length, 4, reason: i.id);
        expect(i.correctIndex, inInclusiveRange(0, 3), reason: i.id);
        expect(i.why.trim(), isNotEmpty);
      }
    }
  });

  test('생성형 틀: 모든 값 세트가 초안 기준표(지문·정답·오답·해설)와 같다', () {
    var checked = 0;
    for (final unit in units.values) {
      for (final t in unit.sources.whereType<ScienceParamTemplate>()) {
        final expected = _oracle[t.slotId]!;
        final sets = t.allValueSets().toList();
        expect(sets.length, expected.length, reason: t.slotId);
        for (var i = 0; i < sets.length; i++) {
          final v = sets[i];
          final e = expected[i];
          final right = t.correct(v);
          expect(t.question(v), e[0], reason: '${t.slotId} #${i + 1} 지문');
          expect(right, e[1], reason: '${t.slotId} #${i + 1} 정답');
          final wrongs = t.wrongCandidates(v).map((c) => c.value).toSet();
          expect(wrongs, (e[2] as List<String>).toSet(), reason: '${t.slotId} #${i + 1} 오답');
          expect(t.explain(v, right), e[3], reason: '${t.slotId} #${i + 1} 해설');
          final m = t.materializeWith(v, Random(i + 1));
          expect(m.item.choices.length, 4);
          final shown = t.mixNumberFormat
              ? {right, for (final w in wrongs) ScienceParamTemplate.harmonizeApprox(w, right)}
              : {right, ...wrongs};
          expect(m.item.choices.toSet().difference(shown), isEmpty);
          expect(m.item.choices[m.item.correctIndex], right);
          expect(m.item.why, e[3]);
          checked++;
        }
      }
    }
    print('fluid generated value sets checked: $checked');
  });

  test('개념 쪽: 쪽 수·마지막 쪽 제목·그림 수·그림 경로 규칙, 표는 4열 이하', () {
    for (final unit in units.values) {
      final pages = PhysicsCurriculumPages.forTopic(unit.topic);
      expect(pages.length, unit.pages, reason: unit.topic);
      expect(pages.last.title, '요약');
      var figures = 0;
      final seenAssets = <String>{};
      for (var pi = 0; pi < pages.length; pi++) {
        final p = pages[pi];
        expect(p.title.trim(), isNotEmpty);
        expect(p.points.trim(), isNotEmpty, reason: p.title);
        expect(p.story.trim(), isNotEmpty, reason: p.title);
        expect(p.story.contains('한 줄 정리'), isFalse);
        expect(p.points.contains('그림 자리'), isFalse, reason: '요점 칸에 그림 자리 글이 없다: ${p.title}');
        expect(p.story.contains('그림 자리'), isFalse, reason: p.title);
        figures += p.figures.length;
        final prefix = '${(pi + 1).toString().padLeft(2, '0')}_';
        for (var fi = 0; fi < p.figures.length; fi++) {
          final f = p.figures[fi];
          expect(RegExp(r'^assets/science/img/P-FL-0[13]/\d\d_\d\.webp$').hasMatch(f.asset), isTrue, reason: f.asset);
          expect(f.asset.startsWith('assets/science/img/${unit.topic}/'), isTrue, reason: f.asset);
          expect(f.asset.endsWith('/$prefix${fi + 1}.webp'), isTrue, reason: f.asset);
          expect(seenAssets.add(f.asset), isTrue, reason: '경로 중복 ${f.asset}');
          expect(f.placeholder.trim(), isNotEmpty, reason: f.asset);
          expect(f.placeholder.startsWith('['), isFalse, reason: f.asset);
          expect(f.caption.trim(), isNotEmpty, reason: f.asset);
          expect(f.notes, isNotEmpty, reason: f.asset);
          expect(f.notes.length, lessThanOrEqualTo(4), reason: f.asset);
          for (final n in f.notes) {
            expect(n.label.trim(), isNotEmpty, reason: f.asset);
            expect(n.text.trim(), isNotEmpty, reason: f.asset);
            expect(n.label.length, lessThanOrEqualTo(14), reason: '${f.asset} ${n.label}');
            expect(n.text.length, lessThanOrEqualTo(80), reason: '${f.asset} ${n.label}');
          }
        }
        for (final t in p.tables) {
          expect(t.headers.length, lessThanOrEqualTo(4), reason: p.title);
          for (final r in t.rows) {
            expect(r.length, t.headers.length, reason: p.title);
          }
        }
      }
      expect(figures, unit.figurePlaceholders, reason: unit.topic);
    }
  });

  test('이야기 칸은 짧은 문단으로 나뉘어 있다(목록·상자 문단 제외 170자 이하)', () {
    for (final unit in units.values) {
      for (final p in PhysicsCurriculumPages.forTopic(unit.topic)) {
        final paras = p.story.split('\n\n');
        for (final para in paras) {
          expect(para.trim(), isNotEmpty, reason: p.title);
          final isList = para.contains('\n· ');
          final isBox = para.startsWith('「');
          if (!isList && !isBox) {
            expect(para.length, lessThanOrEqualTo(170), reason: '${p.title} / $para');
          }
        }
        // 한 문단에는 문장이 많아야 3개 정도(마침표·물음표 기준 4개 이하).
        for (final para in paras) {
          if (para.contains('\n· ') || para.startsWith('「')) continue;
          final sentences = RegExp(r'[.?!](?=\s|$)').allMatches(para).length;
          expect(sentences, lessThanOrEqualTo(4), reason: '${p.title} / $para');
        }
      }
    }
  });

  test('심화 4개, 암기 퀴즈 6개(보기 4개), 정답 위치가 한쪽으로 몰리지 않는다', () {
    for (final unit in units.values) {
      final adv = PhysicsCurriculumPractice.forLevelId('${unit.topic}-A', seed: 1);
      expect(adv.length, 4, reason: unit.topic);
      final quizzes = ScienceMemoryPacks.forTopic(unit.topic)!.quizzes;
      expect(quizzes.length, 6, reason: unit.topic);
      for (final q in [...adv, ...quizzes]) {
        expect(q.choices.length, 4, reason: q.id);
        expect(q.choices.toSet().length, 4, reason: q.id);
        expect(q.why.trim(), isNotEmpty);
      }
      for (var n = 0; n < 6; n++) {
        expect(quizzes[n].id, '${unit.topic}-M-${n + 1}');
      }
    }
  });

  test('길이 균형: 정답이 단독 최장 보기인 비율(비교 가능 문항 기준)이 단원 전체로 0.3 이내', () {
    for (final unit in units.values) {
      final raw = unit.topic == 'P-FL-01' ? PhysicsTopicPractice.density : PhysicsTopicPractice.buoyancy;
      final slotIds = {for (final s in unit.sources) s.slotId};
      var correctLongest = 0;
      var comparable = 0;
      final over = <String>[];
      for (final s in unit.sources) {
        final stats = ScienceChoiceBalance.measure(ScienceChoiceBalance.simulate(s, draws: 2000));
        correctLongest += stats.correctLongest;
        comparable += stats.comparable;
        if (stats.longestRatio > ScienceChoiceBalance.targetLongestRatio) {
          over.add('${s.slotId}=${stats.longestRatio.toStringAsFixed(2)}');
        }
      }
      // 한 슬롯을 2000번 뽑은 만큼과 고정 문항 1개를 같은 무게로 맞춘다.
      final fixed = [for (final i in raw) if (!slotIds.contains(i.id)) i];
      var fixedLongest = 0;
      var fixedComparable = 0;
      for (final i in fixed) {
        if (ScienceChoiceBalance.hasUniqueLongest(i)) fixedComparable++;
        if (ScienceChoiceBalance.isCorrectUniquelyLongest(i)) fixedLongest++;
      }
      final slotWeight = comparable / unit.sources.length;
      final ratio = (correctLongest + fixedLongest * slotWeight) /
          (comparable + fixedComparable * slotWeight);
      print('${unit.topic} 정답 단독 최장 비율(틀+고정 가중)=${ratio.toStringAsFixed(3)} 고정 ${fixed.length}개 중 단독 최장 $fixedLongest 틀별 0.3 초과=$over');
      expect(ratio, lessThanOrEqualTo(ScienceChoiceBalance.targetLongestRatio), reason: unit.topic);
      final adv = PhysicsCurriculumPractice.forLevelId('${unit.topic}-A', seed: 1);
      final quizzes = ScienceMemoryPacks.forTopic(unit.topic)!.quizzes;
      for (final group in [adv, quizzes]) {
        // 문항 수가 적어(심화 4·퀴즈 6) 동률 문항을 빼면 표본이 너무 작다. 전체 문항 대비로 본다.
        final cl = group.where(ScienceChoiceBalance.isCorrectUniquelyLongest).length;
        expect(cl / group.length, lessThanOrEqualTo(ScienceChoiceBalance.targetLongestRatio), reason: unit.topic);
      }
    }
  });

  test('금지어: 쪽·문항·풀 후보·생성형 전체 값·심화·퀴즈 어디에도 없다', () {
    final banned = <RegExp>[
      for (final w in ['족보', '2015', '2022', '본길', '옆길', '숙제', '교육과정', '중1', '중2', '중3', '중학', '학년', '선수', '개발', '쉽게 ?따라', 'TODO', '임시', '샘플', '이 단원', '남는 손', '중력 이웃', '실험 별', '도형 틀', '값 세트', '표 틀'])
        RegExp(w),
      RegExp('(?<![가-힣])(?:이|다음|옆|뒤|이웃) 별(?!자리|빛|똥)'),
      RegExp('[흑은]설\\s*:'),
      RegExp('흑설|은설'),
      RegExp('(?<![가-힣])앱'),
      RegExp('[\u4e00-\u9fff]'),
    ];
    var texts = 0;
    void scan(String where, String text) {
      texts++;
      for (final re in banned) {
        expect(re.hasMatch(text), isFalse, reason: '$where: ${re.pattern} / $text');
      }
    }
    for (final unit in units.values) {
      for (final p in PhysicsCurriculumPages.forTopic(unit.topic)) {
        scan('page ${p.title}', '${p.title}\n${p.points}\n${p.story}');
        for (final f in p.figures) {
          scan('figure ${f.asset}', '${f.placeholder}\n${f.caption}');
          for (final n in f.notes) {
            scan('note ${f.asset}', '${n.label}\n${n.text}');
          }
          scan('takeaway ${f.asset}', f.takeaway);
        }
        for (final t in p.tables) {
          scan('table ${p.title}', [...t.headers, for (final r in t.rows) ...r].join('\n'));
        }
      }
      final raw = unit.topic == 'P-FL-01' ? PhysicsTopicPractice.density : PhysicsTopicPractice.buoyancy;
      for (final i in [
        ...raw,
        ...PhysicsCurriculumPractice.forLevelId('${unit.topic}-A', seed: 1),
        ...ScienceMemoryPacks.forTopic(unit.topic)!.quizzes,
      ]) {
        scan(i.id, '${i.question}\n${i.choices.join('\n')}\n${i.why}');
      }
      for (final s in unit.sources) {
        if (s is ScienceChoicePool) {
          scan(s.slotId, s.question);
          for (final c in [...s.corrects, ...s.wrongs]) {
            scan('${s.slotId} ${c.id}', '${c.text}\n${c.note}\n${c.tag ?? ''}');
          }
        } else if (s is ScienceParamTemplate) {
          for (final v in s.allValueSets()) {
            final m = s.materializeWith(v, Random(1));
            scan('${s.slotId} $v', '${m.item.question}\n${m.item.choices.join('\n')}\n${m.item.why}');
          }
        }
      }
    }
    print('fluid forbidden-word scan: $texts texts');
  });

  test('밀도(P-FL-01)는 옛 유체 구역에, 중1 개정으로 옮긴 압력(P-FL-02)·부력(P-FL-03)은 중1 6·5단원에 한 곳씩만 나온다', () {
    final zones = {for (final z in PhysicsForest.learningZones) z.id: z};
    final fluid = zones['fluid']!;
    final ids = [for (final l in fluid.levels) l.id];
    expect(ids.first, 'P-FL-01-T');
    expect(ids.indexOf('P-FL-01-T'), lessThan(ids.indexOf('P-FL-01-P')));
    expect(ids.indexOf('P-FL-01-P'), lessThan(ids.indexOf('P-FL-01-A')));
    // 중1 교육과정 개정(ScienceMiddle1Curriculum)으로 P-FL-02는 중1 6단원, P-FL-03은 5단원 구역으로 옮겨 갔다.
    // 레벨 id는 그대로이고, 옛 유체 구역에서는 빠진다.
    expect(ids, isNot(contains('P-FL-02-T')));
    expect(ids, isNot(contains('P-FL-03-T')));
    List<String> idsOf(String zoneId) => [
      for (final l in zones[zoneId]!.levels) l.id,
    ];
    expect(idsOf('middle1-u06'), contains('P-FL-02-T'));
    expect(idsOf('middle1-u05'), contains('P-FL-03-T'));
    // 비어 버린 「밀도」 구역은 맵에서 보이지 않는다(구역 id는 목록에 남아 있다).
    expect(zones.containsKey('density'), isFalse);
    expect(PhysicsDomain.physics.zoneIds, contains('density'));
    // 중1 개정 병합 뒤에는 빈 「밀도」 구역이 목록에서도 빠진다. 남아 있더라도 비어 있어야 한다.
    expect(
      PhysicsForest.zones.any((z) => z.id == 'density' && z.levels.isNotEmpty),
      isFalse,
    );
    // 같은 레벨이 두 구역에 나오지 않고, 밀도 레벨 id는 그대로 세 개다.
    final all = [for (final l in PhysicsForest.allLevels) l.id];
    expect(all.toSet().length, all.length);
    final den = all.where((id) => PhysicsForest.topicIdOf(id) == 'P-FL-01');
    expect(den.toSet(), {'P-FL-01-T', 'P-FL-01-P', 'P-FL-01-A'});
    for (final id in den) {
      expect(ScienceMiddle1.ofId(id), isTrue, reason: id);
    }
    for (final z in PhysicsForest.zones) {
      if (z.id == 'fluid') continue;
      expect(
        z.levels.any((l) => PhysicsForest.topicIdOf(l.id) == 'P-FL-01'),
        isFalse,
        reason: z.id,
      );
    }
  });
}

class _Unit {
  const _Unit({
    required this.topic,
    required this.sources,
    required this.pages,
    required this.items,
    required this.pools,
    required this.gens,
    required this.figurePlaceholders,
  });

  final String topic;
  final List<ScienceItemSource> sources;
  final int pages;
  final int items;
  final int pools;
  final int gens;
  final int figurePlaceholders;
}

/// 풀형 틀의 [정답 후보 수, 오답 후보 수] (승인된 초안).
const Map<String, List<int>> _poolCounts = {
  'P-FL-01-P-1': [3, 12],
  'P-FL-01-P-3': [3, 11],
  'P-FL-01-P-5': [3, 8],
  'P-FL-01-P-7': [3, 10],
  'P-FL-01-P-10': [3, 8],
  'P-FL-01-P-11': [3, 8],
  'P-FL-01-P-14': [3, 9],
  'P-FL-01-P-15': [3, 8],
  'P-FL-01-P-16': [3, 8],
  'P-FL-01-P-19': [3, 9],
  'P-FL-01-P-20': [3, 8],
  'P-FL-03-P-1': [3, 8],
  'P-FL-03-P-2': [3, 8],
  'P-FL-03-P-3': [3, 9],
  'P-FL-03-P-4': [3, 8],
  'P-FL-03-P-7': [3, 8],
  'P-FL-03-P-8': [3, 8],
  'P-FL-03-P-10': [3, 9],
  'P-FL-03-P-12': [3, 8],
  'P-FL-03-P-13': [3, 9],
  'P-FL-03-P-15': [3, 8],
  'P-FL-03-P-16': [3, 8],
  'P-FL-03-P-17': [3, 8],
  'P-FL-03-P-20': [3, 8],
  'P-FL-03-P-24': [3, 8],
};

/// 생성형 틀의 값 세트별 [지문, 정답, 오답 3개, 해설] (승인된 초안의 정답 검산표를 파이썬으로 계산한 값).
const Map<String, List<List<Object>>> _oracle = {
  'P-FL-01-P-2': [
      ['질량이 60 g이고 부피가 20 cm³인 조각의 밀도는?', '3 g/cm³', ['80 g/cm³', '1200 g/cm³', '약 0.33 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 60÷20=3이므로 3 g/cm³이다. 1 cm³마다 3 g씩 들어 있다는 뜻이다.'],
      ['질량이 45 g이고 부피가 15 cm³인 조각의 밀도는?', '3 g/cm³', ['60 g/cm³', '675 g/cm³', '약 0.33 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 45÷15=3이므로 3 g/cm³이다. 1 cm³마다 3 g씩 들어 있다는 뜻이다.'],
      ['질량이 84 g이고 부피가 12 cm³인 조각의 밀도는?', '7 g/cm³', ['96 g/cm³', '1008 g/cm³', '약 0.14 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 84÷12=7이므로 7 g/cm³이다. 1 cm³마다 7 g씩 들어 있다는 뜻이다.'],
      ['질량이 27 g이고 부피가 10 cm³인 조각의 밀도는?', '2.7 g/cm³', ['37 g/cm³', '270 g/cm³', '약 0.37 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 27÷10=2.7이므로 2.7 g/cm³이다. 1 cm³마다 2.7 g씩 들어 있다는 뜻이다.'],
      ['질량이 54 g이고 부피가 20 cm³인 조각의 밀도는?', '2.7 g/cm³', ['74 g/cm³', '1080 g/cm³', '약 0.37 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 54÷20=2.7이므로 2.7 g/cm³이다. 1 cm³마다 2.7 g씩 들어 있다는 뜻이다.'],
      ['질량이 92 g이고 부피가 100 cm³인 조각의 밀도는?', '0.92 g/cm³', ['192 g/cm³', '9200 g/cm³', '약 1.09 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 92÷100=0.92이므로 0.92 g/cm³이다. 1 cm³마다 0.92 g씩 들어 있다는 뜻이다.'],
      ['질량이 30 g이고 부피가 40 cm³인 조각의 밀도는?', '0.75 g/cm³', ['70 g/cm³', '1200 g/cm³', '약 1.33 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 30÷40=0.75이므로 0.75 g/cm³이다. 1 cm³마다 0.75 g씩 들어 있다는 뜻이다.'],
      ['질량이 200 g이고 부피가 160 cm³인 조각의 밀도는?', '1.25 g/cm³', ['360 g/cm³', '32000 g/cm³', '0.8 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 200÷160=1.25이므로 1.25 g/cm³이다. 1 cm³마다 1.25 g씩 들어 있다는 뜻이다.'],
      ['질량이 96 g이고 부피가 8 cm³인 조각의 밀도는?', '12 g/cm³', ['104 g/cm³', '768 g/cm³', '약 0.08 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 96÷8=12이므로 12 g/cm³이다. 1 cm³마다 12 g씩 들어 있다는 뜻이다.'],
      ['질량이 36 g이고 부피가 48 cm³인 조각의 밀도는?', '0.75 g/cm³', ['84 g/cm³', '1728 g/cm³', '약 1.33 g/cm³'], '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 36÷48=0.75이므로 0.75 g/cm³이다. 1 cm³마다 0.75 g씩 들어 있다는 뜻이다.'],
  ],
  'P-FL-01-P-8': [
      ['질량이 60 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '3 g/cm³', ['1.2 g/cm³', '약 0.86 g/cm³', '약 0.33 g/cm³', '20 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 70−50=20 mL, 곧 20 cm³이다. 60÷20=3이므로 3 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
      ['질량이 50 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '2 g/cm³', ['1.25 g/cm³', '약 0.77 g/cm³', '0.5 g/cm³', '25 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 65−40=25 mL, 곧 25 cm³이다. 50÷25=2이므로 2 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
      ['질량이 81 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '2.7 g/cm³', ['1.35 g/cm³', '0.9 g/cm³', '약 0.37 g/cm³', '30 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 90−60=30 mL, 곧 30 cm³이다. 81÷30=2.7이므로 2.7 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
      ['질량이 158 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '7.9 g/cm³', ['6.32 g/cm³', '약 3.51 g/cm³', '약 0.13 g/cm³', '20 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 45−25=20 mL, 곧 20 cm³이다. 158÷20=7.9이므로 7.9 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
      ['질량이 100 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '4 g/cm³', ['약 3.33 g/cm³', '약 1.82 g/cm³', '0.25 g/cm³', '25 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 55−30=25 mL, 곧 25 cm³이다. 100÷25=4이므로 4 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
      ['질량이 12 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '0.8 g/cm³', ['약 0.27 g/cm³', '0.2 g/cm³', '1.25 g/cm³', '15 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 60−45=15 mL, 곧 15 cm³이다. 12÷15=0.8이므로 0.8 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
      ['질량이 270 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?', '9 g/cm³', ['5.4 g/cm³', '약 3.38 g/cm³', '약 0.11 g/cm³', '30 g/cm³'], '돌의 부피는 물이 밀려 오른 만큼이라 80−50=30 mL, 곧 30 cm³이다. 270÷30=9이므로 9 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.'],
  ],
  'P-FL-01-P-12': [
      ['질량 85 g, 부피 100 cm³인 물체를 물(밀도 1.0 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '액체 위로 떠오른다', ['바닥까지 가라앉는다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 85÷100=0.85 g/cm³로, 물(1.0)보다 작아서 같은 부피의 물보다 가벼워 뜬다.'],
      ['질량 85 g, 부피 100 cm³인 물체를 에탄올(밀도 0.79 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '바닥까지 가라앉는다', ['액체 위로 떠오른다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 85÷100=0.85 g/cm³로, 에탄올(0.79)보다 커서 같은 부피의 에탄올보다 무거워 가라앉는다.'],
      ['질량 270 g, 부피 100 cm³인 물체를 물(밀도 1.0 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '바닥까지 가라앉는다', ['액체 위로 떠오른다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 270÷100=2.7 g/cm³로, 물(1.0)보다 커서 같은 부피의 물보다 무거워 가라앉는다.'],
      ['질량 790 g, 부피 100 cm³인 물체를 수은(밀도 13.6 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '액체 위로 떠오른다', ['바닥까지 가라앉는다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 790÷100=7.9 g/cm³로, 수은(13.6)보다 작아서 같은 부피의 수은보다 가벼워 뜬다.'],
      ['질량 100 g, 부피 100 cm³인 물체를 물(밀도 1.0 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '액체 속 중간에 머문다', ['액체 위로 떠오른다', '바닥까지 가라앉는다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 100÷100=1 g/cm³로, 물(1.0)보다 같아서 두 힘이 같아 그 자리에 머문다.'],
      ['질량 30 g, 부피 40 cm³인 물체를 물(밀도 1.0 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '액체 위로 떠오른다', ['바닥까지 가라앉는다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 30÷40=0.75 g/cm³로, 물(1.0)보다 작아서 같은 부피의 물보다 가벼워 뜬다.'],
      ['질량 96 g, 부피 80 cm³인 물체를 물(밀도 1.0 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '바닥까지 가라앉는다', ['액체 위로 떠오른다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 96÷80=1.2 g/cm³로, 물(1.0)보다 커서 같은 부피의 물보다 무거워 가라앉는다.'],
      ['질량 45 g, 부피 50 cm³인 물체를 식용유(밀도 0.92 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?', '액체 위로 떠오른다', ['바닥까지 가라앉는다', '액체 속 중간에 머문다', '밀도만으로는 알 수 없다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 45÷50=0.9 g/cm³로, 식용유(0.92)보다 작아서 같은 부피의 식용유보다 가벼워 뜬다.'],
  ],
  'P-FL-01-P-13': [
      ['질량이 같은 철 덩어리(7.9 g/cm³)와 알루미늄 덩어리(2.7 g/cm³)가 있다. 부피가 더 큰 쪽은?', '알루미늄 덩어리', ['철 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'], '부피=질량÷밀도라서 질량이 같으면 밀도가 작은 쪽의 부피가 크다. 알루미늄이 철보다 밀도가 작으므로 알루미늄 덩어리의 부피가 더 크다.'],
      ['부피가 같은 구리 덩어리(9.0 g/cm³)와 납 덩어리(11.3 g/cm³)가 있다. 질량이 더 큰 쪽은?', '납 덩어리', ['구리 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'], '질량=밀도×부피라서 부피가 같으면 밀도가 큰 쪽이 무겁다. 납이 구리보다 밀도가 크므로 납 덩어리의 질량이 더 크다.'],
      ['질량이 같은 금 덩어리(19.3 g/cm³)와 구리 덩어리(9.0 g/cm³)가 있다. 부피가 더 큰 쪽은?', '구리 덩어리', ['금 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'], '부피=질량÷밀도라서 질량이 같으면 밀도가 작은 쪽의 부피가 크다. 구리이 금보다 밀도가 작으므로 구리 덩어리의 부피가 더 크다.'],
      ['질량이 같은 에탄올 덩어리(0.79 g/cm³)와 물 덩어리(1.0 g/cm³)가 있다. 부피가 더 큰 쪽은?', '에탄올 덩어리', ['물 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'], '부피=질량÷밀도라서 질량이 같으면 밀도가 작은 쪽의 부피가 크다. 에탄올이 물보다 밀도가 작으므로 에탄올 덩어리의 부피가 더 크다.'],
      ['부피가 같은 얼음 덩어리(0.92 g/cm³)와 물 덩어리(1.0 g/cm³)가 있다. 질량이 더 큰 쪽은?', '물 덩어리', ['얼음 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'], '질량=밀도×부피라서 부피가 같으면 밀도가 큰 쪽이 무겁다. 물이 얼음보다 밀도가 크므로 물 덩어리의 질량이 더 크다.'],
      ['부피가 같은 수은 덩어리(13.6 g/cm³)와 철 덩어리(7.9 g/cm³)가 있다. 질량이 더 큰 쪽은?', '수은 덩어리', ['철 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'], '질량=밀도×부피라서 부피가 같으면 밀도가 큰 쪽이 무겁다. 수은이 철보다 밀도가 크므로 수은 덩어리의 질량이 더 크다.'],
  ],
  'P-FL-01-P-18': [
      ['네 조각의 질량과 부피를 재어 표에 적었다. 같은 물질로 만들어졌을 가능성이 가장 큰 두 조각은?', '조각(가)와 조각(라)', ['조각(다)와 조각(라)', '조각(가)와 조각(다)', '조각(가)와 조각(나)'], '같은 물질이면 밀도(질량÷부피)가 같다. 조각(가) 4, 조각(나) 2.7, 조각(다) 1, 조각(라) 4이므로 조각(가)와 조각(라)가 같아 같은 물질일 가능성이 가장 크다.'],
      ['네 조각의 질량과 부피를 재어 표에 적었다. 같은 물질로 만들어졌을 가능성이 가장 큰 두 조각은?', '조각(가)와 조각(다)', ['조각(나)와 조각(다)', '조각(나)와 조각(라)', '조각(가)와 조각(나)'], '같은 물질이면 밀도(질량÷부피)가 같다. 조각(가) 0.9, 조각(나) 1.2, 조각(다) 0.9, 조각(라) 2.5이므로 조각(가)와 조각(다)가 같아 같은 물질일 가능성이 가장 크다.'],
      ['네 조각의 질량과 부피를 재어 표에 적었다. 같은 물질로 만들어졌을 가능성이 가장 큰 두 조각은?', '조각(가)와 조각(다)', ['조각(가)와 조각(나)', '조각(나)와 조각(다)', '조각(가)와 조각(라)'], '같은 물질이면 밀도(질량÷부피)가 같다. 조각(가) 3, 조각(나) 4, 조각(다) 3, 조각(라) 2이므로 조각(가)와 조각(다)가 같아 같은 물질일 가능성이 가장 크다.'],
      ['네 조각의 질량과 부피를 재어 표에 적었다. 같은 물질로 만들어졌을 가능성이 가장 큰 두 조각은?', '조각(가)와 조각(다)', ['조각(나)와 조각(라)', '조각(가)와 조각(나)', '조각(가)와 조각(라)'], '같은 물질이면 밀도(질량÷부피)가 같다. 조각(가) 7.9, 조각(나) 2.7, 조각(다) 7.9, 조각(라) 1.2이므로 조각(가)와 조각(다)가 같아 같은 물질일 가능성이 가장 크다.'],
  ],
  'P-FL-03-P-5': [
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '2 N', ['3 N', '5 N', '8 N', '0.6 N', '4 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 5−3=2이므로 부력은 2 N이다. 눈금이 줄어든 만큼이 부력이다.'],
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '3 N', ['5 N', '8 N', '13 N', '0.63 N', '6.5 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 8−5=3이므로 부력은 3 N이다. 눈금이 줄어든 만큼이 부력이다.'],
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '4 N', ['2 N', '6 N', '8 N', '0.33 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 6−2=4이므로 부력은 4 N이다. 눈금이 줄어든 만큼이 부력이다.'],
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '5 N', ['4 N', '9 N', '13 N', '0.44 N', '6.5 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 9−4=5이므로 부력은 5 N이다. 눈금이 줄어든 만큼이 부력이다.'],
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '3 N', ['7 N', '10 N', '17 N', '0.7 N', '8.5 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 10−7=3이므로 부력은 3 N이다. 눈금이 줄어든 만큼이 부력이다.'],
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '5 N', ['2 N', '7 N', '9 N', '0.29 N', '4.5 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 7−2=5이므로 부력은 5 N이다. 눈금이 줄어든 만큼이 부력이다.'],
      ['용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?', '3 N', ['9 N', '12 N', '21 N', '0.75 N', '10.5 N'], '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 12−9=3이므로 부력은 3 N이다. 눈금이 줄어든 만큼이 부력이다.'],
  ],
  'P-FL-03-P-9': [
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '아래로 가라앉으며, 합친 힘은 아래쪽 2 N이다', ['위로 떠오르며, 합친 힘은 위쪽 2 N이다', '아래로 가라앉으며, 합친 힘은 아래쪽 8 N이다', '그 자리에 머물며, 합친 힘은 0 N이다'], '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 2 N만 남는다. 남는 힘이 아래쪽이라 물체는 아래로 가라앉는다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '위로 떠오르며, 합친 힘은 위쪽 2 N이다', ['아래로 가라앉으며, 합친 힘은 아래쪽 2 N이다', '위로 떠오르며, 합친 힘은 위쪽 8 N이다', '그 자리에 머물며, 합친 힘은 0 N이다'], '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 2 N만 남는다. 남는 힘이 위쪽이라 물체는 위로 떠오른다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '아래로 가라앉으며, 합친 힘은 아래쪽 4 N이다', ['위로 떠오르며, 합친 힘은 위쪽 4 N이다', '아래로 가라앉으며, 합친 힘은 아래쪽 8 N이다', '그 자리에 머물며, 합친 힘은 0 N이다'], '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 4 N만 남는다. 남는 힘이 아래쪽이라 물체는 아래로 가라앉는다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '위로 떠오르며, 합친 힘은 위쪽 4 N이다', ['아래로 가라앉으며, 합친 힘은 아래쪽 4 N이다', '위로 떠오르며, 합친 힘은 위쪽 8 N이다', '그 자리에 머물며, 합친 힘은 0 N이다'], '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 4 N만 남는다. 남는 힘이 위쪽이라 물체는 위로 떠오른다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '그 자리에 머물며, 합친 힘은 0 N이다', ['위로 떠오르며, 합친 힘은 위쪽 4 N이다', '아래로 가라앉으며, 합친 힘은 아래쪽 4 N이다', '위로 떠오르며, 합친 힘은 위쪽 8 N이다'], '두 힘은 크기가 같고 방향이 반대라 합치면 0이다. 합친 힘이 0이므로 물체는 움직이지 않고 그 자리에 머문다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '아래로 가라앉으며, 합친 힘은 아래쪽 3 N이다', ['위로 떠오르며, 합친 힘은 위쪽 3 N이다', '아래로 가라앉으며, 합친 힘은 아래쪽 11 N이다', '그 자리에 머물며, 합친 힘은 0 N이다'], '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 3 N만 남는다. 남는 힘이 아래쪽이라 물체는 아래로 가라앉는다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '위로 떠오르며, 합친 힘은 위쪽 4 N이다', ['아래로 가라앉으며, 합친 힘은 아래쪽 4 N이다', '위로 떠오르며, 합친 힘은 위쪽 10 N이다', '그 자리에 머물며, 합친 힘은 0 N이다'], '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 4 N만 남는다. 남는 힘이 위쪽이라 물체는 위로 떠오른다.'],
      ['물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?', '그 자리에 머물며, 합친 힘은 0 N이다', ['위로 떠오르며, 합친 힘은 위쪽 5 N이다', '아래로 가라앉으며, 합친 힘은 아래쪽 5 N이다', '위로 떠오르며, 합친 힘은 위쪽 10 N이다'], '두 힘은 크기가 같고 방향이 반대라 합치면 0이다. 합친 힘이 0이므로 물체는 움직이지 않고 그 자리에 머문다.'],
  ],
  'P-FL-03-P-11': [
      ['코르크(0.2 g/cm³) 재질의 작은 물체를 물(1.0 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '물 위로 떠오른다', ['바닥까지 가라앉는다', '물속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 코르크의 밀도 0.2가 물의 1.0보다 작아 같은 부피의 물보다 가볍다. 부력이 중력보다 커서 뜬다.'],
      ['철(7.9 g/cm³) 재질의 작은 물체를 물(1.0 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '바닥까지 가라앉는다', ['물 위로 떠오른다', '물속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 철의 밀도 7.9가 물의 1.0보다 커서 같은 부피의 물보다 무겁다. 중력이 부력보다 커서 가라앉는다.'],
      ['철(7.9 g/cm³) 재질의 작은 물체를 수은(13.6 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '수은 위로 떠오른다', ['바닥까지 가라앉는다', '수은 속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 철의 밀도 7.9가 수은의 13.6보다 작아 같은 부피의 수은보다 가볍다. 부력이 중력보다 커서 뜬다.'],
      ['얼음(0.92 g/cm³) 재질의 작은 물체를 물(1.0 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '물 위로 떠오른다', ['바닥까지 가라앉는다', '물속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 얼음의 밀도 0.92가 물의 1.0보다 작아 같은 부피의 물보다 가볍다. 부력이 중력보다 커서 뜬다.'],
      ['얼음(0.92 g/cm³) 재질의 작은 물체를 에탄올(0.79 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '바닥까지 가라앉는다', ['에탄올 위로 떠오른다', '에탄올 속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 얼음의 밀도 0.92가 에탄올의 0.79보다 커서 같은 부피의 에탄올보다 무겁다. 중력이 부력보다 커서 가라앉는다.'],
      ['알루미늄(2.7 g/cm³) 재질의 작은 물체를 물(1.0 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '바닥까지 가라앉는다', ['물 위로 떠오른다', '물속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 알루미늄의 밀도 2.7가 물의 1.0보다 커서 같은 부피의 물보다 무겁다. 중력이 부력보다 커서 가라앉는다.'],
      ['납(11.3 g/cm³) 재질의 작은 물체를 수은(13.6 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '수은 위로 떠오른다', ['바닥까지 가라앉는다', '수은 속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 납의 밀도 11.3가 수은의 13.6보다 작아 같은 부피의 수은보다 가볍다. 부력이 중력보다 커서 뜬다.'],
      ['금(19.3 g/cm³) 재질의 작은 물체를 수은(13.6 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '바닥까지 가라앉는다', ['수은 위로 떠오른다', '수은 속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 금의 밀도 19.3가 수은의 13.6보다 커서 같은 부피의 수은보다 무겁다. 중력이 부력보다 커서 가라앉는다.'],
      ['어떤 플라스틱(1.0 g/cm³) 재질의 작은 물체를 물(1.0 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '물속 중간에 머문다', ['물 위로 떠오른다', '바닥까지 가라앉는다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 어떤 플라스틱의 밀도 1.0가 물의 1.0보다 같아 부력과 중력이 같다. 그래서 그 자리에 머문다.'],
      ['구리(9.0 g/cm³) 재질의 작은 물체를 수은(13.6 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '수은 위로 떠오른다', ['바닥까지 가라앉는다', '수은 속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 구리의 밀도 9.0가 수은의 13.6보다 작아 같은 부피의 수은보다 가볍다. 부력이 중력보다 커서 뜬다.'],
      ['얼음(0.92 g/cm³) 재질의 작은 물체를 바닷물(1.1 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?', '바닷물 위로 떠오른다', ['바닥까지 가라앉는다', '바닷물 속 중간에 머문다', '질량을 알아야 판단할 수 있다'], '뜨고 가라앉음은 밀도를 비교하여 안다. 얼음의 밀도 0.92가 바닷물의 1.1보다 작아 같은 부피의 바닷물보다 가볍다. 부력이 중력보다 커서 뜬다.'],
  ],
  'P-FL-03-P-21': [
      ['물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?', 'B가 더 크다', ['A가 더 크다', '두 물체가 같다', '표만으로는 알 수 없다'], '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 B의 부력이 더 크다. 질량은 상관없다.'],
      ['물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?', '두 물체가 같다', ['A가 더 크다', 'B가 더 크다', '표만으로는 알 수 없다'], '두 물체의 부피가 100 cm³로 같아 밀어낸 물의 양이 같다. 질량이 달라도 부력은 같다.'],
      ['물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?', 'A가 더 크다', ['B가 더 크다', '두 물체가 같다', '표만으로는 알 수 없다'], '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 A의 부력이 더 크다. 질량은 상관없다.'],
      ['물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?', 'A가 더 크다', ['B가 더 크다', '두 물체가 같다', '표만으로는 알 수 없다'], '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 A의 부력이 더 크다. 질량은 상관없다.'],
      ['물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?', '두 물체가 같다', ['A가 더 크다', 'B가 더 크다', '표만으로는 알 수 없다'], '두 물체의 부피가 60 cm³로 같아 밀어낸 물의 양이 같다. 질량이 달라도 부력은 같다.'],
      ['물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?', 'A가 더 크다', ['B가 더 크다', '두 물체가 같다', '표만으로는 알 수 없다'], '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 A의 부력이 더 크다. 질량은 상관없다.'],
  ],
  'P-FL-03-P-22': [
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 790 g, 속 빈 부분까지 합친 전체 부피가 1000 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '물 위에 떠오른다', ['바닥까지 가라앉는다', '물속 중간에 머문다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 790÷1000=0.79 g/cm³이고 물의 1.0보다 작아 같은 부피의 물보다 가벼우니 뜬다.'],
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 790 g, 속 빈 부분까지 합친 전체 부피가 200 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '바닥까지 가라앉는다', ['물 위에 떠오른다', '물속 중간에 머문다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 790÷200=3.95 g/cm³이고 물의 1.0보다 커서 같은 부피의 물보다 무거우니 가라앉는다.'],
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 500 g, 속 빈 부분까지 합친 전체 부피가 500 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '물속 중간에 머문다', ['물 위에 떠오른다', '바닥까지 가라앉는다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 500÷500=1 g/cm³이고 물의 1.0보다 같아 두 힘이 같으니 그 자리에 머문다.'],
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 300 g, 속 빈 부분까지 합친 전체 부피가 400 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '물 위에 떠오른다', ['바닥까지 가라앉는다', '물속 중간에 머문다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 300÷400=0.75 g/cm³이고 물의 1.0보다 작아 같은 부피의 물보다 가벼우니 뜬다.'],
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 600 g, 속 빈 부분까지 합친 전체 부피가 450 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '바닥까지 가라앉는다', ['물 위에 떠오른다', '물속 중간에 머문다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 600÷450=1.33 g/cm³이고 물의 1.0보다 커서 같은 부피의 물보다 무거우니 가라앉는다.'],
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 79 g, 속 빈 부분까지 합친 전체 부피가 100 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '물 위에 떠오른다', ['바닥까지 가라앉는다', '물속 중간에 머문다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 79÷100=0.79 g/cm³이고 물의 1.0보다 작아 같은 부피의 물보다 가벼우니 뜬다.'],
      ['얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 1200 g, 속 빈 부분까지 합친 전체 부피가 1000 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?', '바닥까지 가라앉는다', ['물 위에 떠오른다', '물속 중간에 머문다', '그릇 속을 알아야 판단할 수 있다'], '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 1200÷1000=1.2 g/cm³이고 물의 1.0보다 커서 같은 부피의 물보다 무거우니 가라앉는다.'],
  ],
};
