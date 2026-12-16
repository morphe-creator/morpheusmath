// T-231 시험 범위 생성기: 다단원 묶기 · 소단원 · 난이도 · 이용권 없는 단원 심화 제외.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';
import 'package:morpheusmath/templates/mock_exam/mock_exam.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final id in [WorksheetAdapterIds.midSciV2, WorksheetAdapterIds.midSocialV2, WorksheetAdapterIds.elemSocial]) {
    test('$id: 탭 · 소단원 · 이용권 매핑', () {
      final groups = worksheetRangeGroups(id);
      expect(groups, isNotEmpty);
      for (final g in groups) {
        for (final u in g.units) {
          expect(u.topics, isNotEmpty, reason: u.id);
          expect(worksheetPassOf(u), isNotNull, reason: u.id);
        }
      }
    });
  }

  test('중등 과학: 두 대단원 묶기 · 난이도 필터 · 고르게 뽑기', () {
    final g1 = worksheetRangeGroups(WorksheetAdapterIds.midSciV2).first.units;
    final units = [g1[0], g1[1]];
    final mixed = WorksheetRange.build(WorksheetRangeSelection(units));
    final probs = mixed.pick(mixed.initialCounts(12), seed: 7);
    expect(probs.length, 12);
    expect(probs.map((p) => p.kind).toSet().length, greaterThan(1));
    expect(mixed.spec.title, contains('외 1개 단원'));

    for (final m in [WorksheetDifficultyMode.easy, WorksheetDifficultyMode.normal, WorksheetDifficultyMode.hard]) {
      final r = WorksheetRange.build(WorksheetRangeSelection(units, mode: m));
      final ps = r.pick(r.initialCounts(10), seed: 3);
      expect(ps, isNotEmpty, reason: m.name);
      for (final p in ps) {
        expect(difficultyOf(p), m.only, reason: '${m.name} ${p.sourceLabel}');
      }
    }
  });

  test('소단원 일부만 고르면 다른 소단원 문항 · 개념은 빠진다', () {
    final u = worksheetRangeGroups(WorksheetAdapterIds.midSciV2).first.units.first;
    final keep = u.topics.first;
    final r = WorksheetRange.build(WorksheetRangeSelection([u], topics: {u.id: {keep}}));
    final ps = r.pick(r.capacity.split(r.capacity.maxTotal), seed: 1);
    for (final p in ps) {
      expect(p.topic == null || p.topic == keep, isTrue, reason: p.sourceLabel);
    }
    final full = WorksheetRange.build(WorksheetRangeSelection([u]));
    expect(r.spec.summary.length, lessThan(full.spec.summary.length));
  });

  test('이용권 없는 단원은 심화(어려움) 제외', () {
    final g1 = worksheetRangeGroups(WorksheetAdapterIds.midSciV2).first.units;
    final sel = WorksheetRangeSelection([g1[0], g1[1]], mode: WorksheetDifficultyMode.hard);
    expect(sel.wantsHard, isTrue);
    final r = WorksheetRange.build(sel.copyWith(noHardUnitIds: {g1[1].id}));
    final all = WorksheetRange.build(sel);
    expect(r.capacity.maxTotal, lessThanOrEqualTo(all.capacity.maxTotal));
    expect(r.spec.sources.every((s) => !s.label.startsWith('${g1[1].badge} ·') || s.kind != WorksheetProblemKind.essay), isTrue);
    expect(WorksheetRangeSelection([g1[0]], mode: WorksheetDifficultyMode.normal).wantsHard, isFalse);
  });

  test('앱 모의시험: 문항 변환 · 채점 · 영역 분석', () {
    final g1 = worksheetRangeGroups(WorksheetAdapterIds.midSciV2).first.units;
    final range = WorksheetRange.build(WorksheetRangeSelection([g1[0], g1[1]], mode: WorksheetDifficultyMode.easy));
    final items = worksheetRangeExamItems(range, 10, seed: 5);
    expect(items.length, 10);
    expect(items.every((i) => i.isChoice && i.area.isNotEmpty), isTrue);
    final spec = MockExamSpec(title: 't', items: items);
    final ans = MockExamAnswers();
    for (var i = 0; i < items.length; i++) {
      ans.choice[i] = i < 7 ? items[i].answerIndex! : (items[i].answerIndex! + 1) % items[i].choices.length;
    }
    final sc = MockExamScore(spec, ans);
    expect(sc.right, 7);
    expect(sc.score, 70);
    expect(sc.areas().where((a) => !a.sub).length, 2);
  });
}
