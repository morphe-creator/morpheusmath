// 시험용 객관식은 보기 5개 · 정답 1개 — 중등 과학 v2 (Word · PDF · 앱 시험 공통)
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/exam_choice_extras.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/mid_sci_v2_adapter.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/problem_group.dart';
import 'package:morpheusmath/features/worksheet_export/src/range/worksheet_range.dart';

bool _isOx(List<String> c) => c.length == 2 && c.toSet().containsAll({'O', 'X'});

void main() {
  final units = MidSciV2Adapter().units;

  Map<String, List<String>> short() {
    final m = <String, List<String>>{'중1': [], '중2': [], '중3': []};
    for (final u in units) {
      for (final s in u.sources) {
        for (var i = 0; i < s.capacity; i++) {
          final p = s.problemAt(i);
          if (!p.isChoice || _isOx(p.choices)) continue;
          if (p.choices.length != 5) m[u.course.gradeLabel]!.add('${u.id} · ${p.stem}');
        }
      }
    }
    return m;
  }

  for (final g in ['중1', '중2', '중3']) {
    test('$g 시험용 객관식: 보기 5개 · 중복 없음 · 정답 1개', () {
      for (final u in units.where((u) => u.course.gradeLabel == g)) {
        for (final s in u.sources) {
          for (var i = 0; i < s.capacity; i++) {
            final p = s.problemAt(i);
            if (!p.isChoice || _isOx(p.choices)) continue;
            final tag = '${u.id} · ${p.stem}';
            expect(p.choices.length, 5, reason: '보기 5개 아님: $tag');
            expect(p.choices.toSet().length, 5, reason: '보기 중복: $tag');
            expect(p.answerIndex, inInclusiveRange(0, 4), reason: '정답 위치: $tag');
          }
        }
      }
      expect(short()[g], isEmpty);
    });
  }

  test('고정 문항은 정답 위치가 쏠리지 않고, 수 보기는 오름차순', () {
    final count = List.filled(5, 0);
    var total = 0;
    for (final u in units) {
      for (final s in u.sources.where((s) => !s.isDynamic)) {
        for (var i = 0; i < s.capacity; i++) {
          final p = s.problemAt(i);
          if (!p.isChoice || p.choices.length != 5) continue;
          count[p.answerIndex!]++;
          total++;
          final nums = [for (final c in p.choices) RegExp(r'^(\d+(?:\.\d+)?)').firstMatch(c)?.group(1)];
          if (nums.every((n) => n != null) && p.choices.map((c) => c.replaceFirst(RegExp(r'^[\d.]+'), '').trim()).toSet().length == 1) {
            final v = [for (final n in nums) double.parse(n!)];
            expect([...v]..sort(), v, reason: '수 보기 오름차순 아님: ${p.stem}');
          }
        }
      }
    }
    for (var k = 0; k < 5; k++) {
      expect(count[k] / total, greaterThan(0.08), reason: '정답 ${k + 1}번 비율 낮음 $count / $total');
    }
  });

  test('보강 데이터가 가리키는 문항이 실제로 있다', () {
    final stems = <String>{
      for (final u in units) for (final s in u.sources.where((s) => !s.isDynamic)) for (var i = 0; i < s.capacity; i++) s.problemAt(i).stem,
    };
    // 발문이 시험용으로 다듬어질 수 있으므로 원문 또는 다듬은 발문 중 하나만 있으면 된다.
    var missing = 0;
    for (final k in [...kMidSciExamExtras.keys, ...kMidSciExamExtrasG23.keys]) {
      final ask = k.substring(k.indexOf('|') + 1);
      if (!stems.contains(ask) && !stems.contains(examStemFor(ask))) missing++;
    }
    expect(missing, 0, reason: '보강 키 중 실제 발문이 없는 항목 $missing개');
  });

  test('이어지는 문항 묶음은 범위·셔플과 상관없이 함께 연속 출제되고, 일부만 빠지지 않는다', () {
    final range = WorksheetRange.build(WorksheetRangeSelection(units));
    final expected = <String, int>{};
    for (final u in units) {
      for (final s in u.sources.where((s) => !s.isDynamic)) {
        for (var i = 0; i < s.capacity; i++) {
          final p = s.problemAt(i);
          if (p.groupId != null) expected[p.groupId!] = (expected[p.groupId!] ?? 0) + 1;
        }
      }
    }
    expect(expected, isNotEmpty);
    for (final total in [10, 20, 30]) {
      for (final seed in [1, 2, 7, 17]) {
        final ps = range.pick(range.initialCounts(total), seed: seed);
        expect(ps.length, lessThanOrEqualTo(total));
        for (var i = 0; i < ps.length; i++) {
          final r = ProblemGroup.rangeOf(ps, i);
          if (r == null) continue;
          expect(r.$2 - r.$1, expected[ps[i].groupId!]! - 1, reason: '묶음 크기 seed=$seed total=$total ${ps[i].stem}');
        }
      }
    }
  });

  test('흑점 주기 시험 문항의 정답은 약 11년이다', () {
    final hits = [
      for (final u in units.where((u) => u.title.contains('태양')))
        for (final s in u.sources.where((s) => !s.isDynamic))
          for (var i = 0; i < s.capacity; i++)
            if (s.problemAt(i).isChoice && s.problemAt(i).stem.contains('극대인 때와 다음 극대')) s.problemAt(i)
    ];
    expect(hits, isNotEmpty);
    for (final p in hits) {
      expect(p.choices[p.answerIndex!], '약 11년');
      expect(p.choices.any((c) => c.contains('10년')), isFalse);
    }
  });
}