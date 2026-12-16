// 단원별 문항 생성 가능 수(자동 최대치) 검증 + 표 저장 (임시 폴더 capacity_table.tsv)
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  test('모든 어댑터 · 모든 단원: 최대치 ≤ 50, 유형별 합 = 최대치, split 일관', () {
    final rows = <String>['adapter\tunits\tmin\tmax\tfixed_only_units\tdynamic_units\tfixed_pool_range\tgenerator_pool_range'];
    for (final a in registry.adapters) {
      expect(a.units, isNotEmpty, reason: a.id);
      final caps = [for (final u in a.units) WorksheetCapacity.of(u)];
      for (final (i, c) in caps.indexed) {
        final u = a.units[i];
        expect(c.maxTotal, inInclusiveRange(1, WorksheetCapacity.hardCap), reason: '${u.id} $c');
        expect(c.maxConceptCheck + c.maxPractice + c.maxEssay, greaterThanOrEqualTo(c.maxTotal));
        // 고정 풀은 정확히 센다: 생성기가 없으면 최대치 = min(50, 고정 문항 수)
        if (!c.isDynamicGenerator) expect(c.maxTotal, c.fixedPool < 50 ? c.fixedPool : 50, reason: u.id);
        for (final t in [1, 4, 6, 10, c.maxTotal]) {
          final s = c.split(t);
          expect(s.values.fold<int>(0, (x, y) => x + y), t > c.maxTotal ? c.maxTotal : t, reason: '${u.id} split($t)');
          for (final k in WorksheetProblemKind.values) {
            expect(s[k]!, lessThanOrEqualTo(c.maxFor(k)));
          }
        }
        expect(c.presets.last.total, c.maxTotal);
      }
      final mx = [for (final c in caps) c.maxTotal];
      int rng(Iterable<int> v, bool lo) => v.isEmpty ? 0 : v.reduce((x, y) => lo ? (x < y ? x : y) : (x > y ? x : y));
      rows.add([
        a.id,
        a.units.length,
        rng(mx, true),
        rng(mx, false),
        caps.where((c) => !c.isDynamicGenerator).length,
        caps.where((c) => c.isDynamicGenerator).length,
        '${rng(caps.map((c) => c.fixedPool), true)}–${rng(caps.map((c) => c.fixedPool), false)}',
        '${rng(caps.map((c) => c.generatorPool), true)}–${rng(caps.map((c) => c.generatorPool), false)}',
      ].join('\t'));
      final per = ['unit\tbadge\tmax\tcc\tpr\tes\tfixed\tgen\tdynamic'];
      for (final (i, c) in caps.indexed) {
        per.add([a.units[i].id, a.units[i].badge, c.maxTotal, c.maxConceptCheck, c.maxPractice, c.maxEssay, c.fixedPool, c.generatorPool, c.isDynamicGenerator].join('\t'));
      }
      File('${outDir('capacity').path}/${a.id}.tsv').writeAsStringSync('${per.join('\n')}\n');
    }
    File('${outDir('capacity').path}/capacity_table.tsv').writeAsStringSync('${rows.join('\n')}\n');
  });

  test('고정 풀 과목(중등 · 초등 사회 v2)은 생성기 없음, 고등 템플릿 과목은 생성기', () {
    for (final u in registry.allUnits.where((u) => u.id.startsWith('g3-soc') || u.badge.startsWith('중사'))) {
      expect(WorksheetCapacity.of(u).isDynamicGenerator, isFalse, reason: u.id);
    }
    final m = WorksheetCapacity.of(registry.unitById('통사1-08')!);
    expect(m.isDynamicGenerator, isTrue);
    expect(m.maxTotal, 50);
  });
}
