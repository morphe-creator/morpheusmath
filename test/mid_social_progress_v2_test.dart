// midsoc_progress_v2: 수학 흐름 노드 진도를 번호 대신 노드 id 로 저장 · 옛 번호 키 1회 이전 (2026-12-05).
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_legacy_nodes.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mid_social_math_units.dart';

Future<SharedPreferences> _prefs([Map<String, Object> v = const {}]) async {
  SharedPreferences.setMockInitialValues(v);
  return SharedPreferences.getInstance();
}

void main() {
  test('단원마다 노드 id 가 겹치지 않는다', () {
    for (final u in kMidSocMathUnitIds) {
      final ids = midSocMathStyleFor(u)!.nodes.map((n) => n.id).toList();
      expect(ids.toSet(), hasLength(ids.length), reason: u);
    }
  });

  test('옛 순서표 = 마무리 · 연습을 뺀 지금 노드 순서(옛 번호와 같은 자리) · 옛 흐름 단원 모두 있음', () {
    for (final e in kMidSocLegacyNodeIds.entries) {
      final now = midSocMathStyleFor(e.key)!.nodes.where((n) => n.requiredForConcept).map((n) => n.id).toList();
      expect(e.value, now, reason: e.key);
    }
    expect(kMidSocLegacyNodeIds.keys.toSet(), containsAll(kMidSocLegacyMathUnitIds));
  });

  test('이전: 옛 번호 키 → 노드 id · 버전 키 · 옛 키는 지우지 않음 · 두 번째는 아무것도 안 함', () async {
    final p = await _prefs({
      'mid_social_v1:ms1-02:math0': true,
      'mid_social_v1:ms1-02:math2': true,
      'mid_social_v1:ms1-02:math6': true,
      'mid_social_v1:ms2-01:math3': true,
      'mid_social_v1:ms2-01:math4': false,
    });
    expect(await MidSocialProgressStore.migrateV2(p), 4);
    expect(p.getBool(MidSocialKeys.progressV2), isTrue);
    expect(MidSocialKeys.progressV2, 'mid_social_v1:midsoc_progress_v2');
    final l = kMidSocLegacyNodeIds['ms1-02']!;
    expect(p.getBool(MidSocialKeys.node('ms1-02', l[0])), isTrue);
    expect(p.getBool(MidSocialKeys.node('ms1-02', 'problem_문제 ①')), isTrue);
    expect(p.getBool(MidSocialKeys.node('ms1-02', 'wrap_최종정리')), isTrue);
    expect(p.getBool(MidSocialKeys.node('ms1-02', l[1])), isNull);
    expect(p.getBool(MidSocialKeys.node('ms2-01', 'concept_개념 ③')), isTrue);
    expect(p.getBool(MidSocialKeys.node('ms2-01', 'concept_개념 ④')), isNull);
    expect(p.getBool(MidSocialKeys.node('ms1-02', 'quiz')), isNull, reason: '새 노드는 안 함으로 시작');
    expect(p.getBool('mid_social_v1:ms1-02:math2'), isTrue, reason: '옛 키는 지우지 않음');
    // 이전 뒤 새로 생긴 옛 키(옛 앱이 같은 기기에서 또 쓴 경우)는 다시 옮기지 않는다.
    await p.setBool('mid_social_v1:ms1-02:math1', true);
    expect(await MidSocialProgressStore.migrateV2(p), 0);
    expect(p.getBool(MidSocialKeys.node('ms1-02', l[1])), isNull);
  });

  test('옛 키가 없으면 버전 키만 남긴다', () async {
    final p = await _prefs();
    expect(await MidSocialProgressStore.migrateV2(p), 0);
    expect(p.getKeys(), {MidSocialKeys.progressV2});
  });

  test('노드를 끼워도 id 진도는 그대로(번호가 밀리지 않음)', () async {
    final p = await _prefs({'mid_social_v1:ms1-03:math3': true});
    final s = midSocMathStyleFor('ms1-03')!;
    final i = s.nodes.indexWhere((n) => n.id == 'concept_개념 ③');
    expect(i, greaterThan(3), reason: '1-03 은 개념 ① 연습이 끼어 번호가 밀림');
    final unit = MidSocialCourses.all.expand((c) => c.units).firstWhere((u) => u.id == 'ms1-03');
    final done = await MidSocialProgressStore(prefs: p).loadNodes(unit, s.nodes.map((n) => n.id));
    expect(done['concept_개념 ③'], isTrue);
    expect(done.entries.where((e) => e.value).map((e) => e.key), ['concept_개념 ③']);
  });
}
