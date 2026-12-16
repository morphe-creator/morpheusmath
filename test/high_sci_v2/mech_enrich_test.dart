// 2026-12-04 보강 회귀 테스트: 핵심 용어 카드 · 한자 0 · 호롱이 길잡이 · 표 색 규칙 · 실험실 유지
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:morpheusmath/features/science/high_sci_v2/mech_units/catalog.dart';
import 'package:morpheusmath/features/science/high_sci_v2/units/plus/plus_kit.dart';
import 'mech_all_units_test.dart' show unitTexts;

final _hanja = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF\uF900-\uFAFF]');
final _caretInText = RegExp(r'\\text\{[^}]*\^');

List<TableSpec> _glossTables(ScreenSpec s) => [
      for (final m in s.materials)
        if (m is TableSpec && m.rows.isNotEmpty && m.rows.first.join('|') == kGlossHead.join('|')) m,
    ];

void main() {
  test('역학과 에너지 6단원: 핵심 용어 카드 1장 · 6~8개 · 2탭 · 개념대화 직전', () {
    expect(allUnits.length, 6);
    for (final u in allUnits) {
      final idx = [for (var i = 0; i < u.concept.length; i++) if (_glossTables(u.concept[i]).isNotEmpty) i];
      expect(idx.length, 1, reason: '${u.badge} 용어 카드 1장');
      expect(idx.single, u.concept.length - 2, reason: '${u.badge} 용어 카드는 개념대화 직전');
      final ts = _glossTables(u.concept[idx.single]);
      expect(ts.length, 2, reason: '${u.badge} 2탭');
      final n = ts.fold<int>(0, (a, t) => a + t.rows.length - 1);
      expect(n, inInclusiveRange(6, 8), reason: '${u.badge} 용어 수 $n');
      for (final t in ts) {
        expect(t.hiRows, isEmpty);
        for (final r in t.rows.skip(1)) {
          expect(r.length, 2);
          expect(r.every((c) => c.trim().isNotEmpty), isTrue);
        }
      }
    }
  });

  test('한자 0 · \\text{} 안 ^ 0', () {
    for (final u in allUnits) {
      for (final t in unitTexts(u)) {
        expect(_hanja.hasMatch(t), isFalse, reason: '${u.badge} 한자: $t');
        expect(_caretInText.hasMatch(t), isFalse, reason: '${u.badge} \\text 안 ^ : $t');
      }
    }
  });

  test('호롱이 길잡이: 모든 실전 문항 + 마지막은 모의고사형 심화(합답형)', () {
    final hardAnswers = <String>{};
    for (final u in allUnits) {
      expect(u.mock.length, greaterThanOrEqualTo(3), reason: '${u.badge} 실전 ≥ 3');
      for (final it in u.mock) {
        final g = it.guide;
        expect(g, isNotNull, reason: '${u.badge} ${it.title} 길잡이');
        expect([g!.type, g.approach, g.read].every((s) => s.trim().length >= 8), isTrue, reason: '${u.badge} ${it.title}');
      }
      final last = u.mock.last;
      expect(last.guide!.level, '모의고사형 심화', reason: u.badge);
      expect(last.title.startsWith('심화'), isTrue, reason: u.badge);
      expect(last.form, MockForm.combo);
      expect(last.boxes.length, 3);
      final (opts, a) = mockOptions(last);
      hardAnswers.add(opts[a]);
      for (final it in u.mock.take(u.mock.length - 1)) {
        expect(it.guide!.level, '내신 실전');
      }
    }
    expect(hardAnswers.length, greaterThanOrEqualTo(4), reason: '심화 정답 분포 $hardAnswers');
  });

  test('보강 뒤에도 인터랙션 실험실 유지 (역학-01 · 02)', () {
    expect(allUnits[0].lab?.kind, LabKind.torqueSeesaw);
    expect(allUnits[1].lab?.kind, LabKind.projectileLauncher);
  });

  test('표 색 규칙: 흰 바탕 · 머리줄 #F8FAFC · 글자 #1A2332', () {
    final src = File('lib/templates/node_v2/template.dart').readAsStringSync();
    expect(src.contains('0xFFF8FAFC'), isTrue);
    expect(src.contains('0xFF1A2332'), isTrue);
  });
}
