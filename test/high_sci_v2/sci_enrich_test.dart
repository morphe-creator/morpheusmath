// 2026-12-04 보강 회귀 테스트: 핵심 용어 카드 · 한자 0 · 호롱이 길잡이 · 표 색 규칙 · 오류 수정 고정
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:morpheusmath/features/science/high_sci_v2/units/catalog.dart';
import 'package:morpheusmath/features/science/high_sci_v2/units/plus/plus_kit.dart';
import 'sci_all_units_test.dart' show unitTexts;

final _hanja = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF\uF900-\uFAFF]');
final _caretInText = RegExp(r'\\text\{[^}]*\^');

List<TableSpec> _glossTables(ScreenSpec s) => [
      for (final m in s.materials)
        if (m is TableSpec && m.rows.isNotEmpty && m.rows.first.join('|') == kGlossHead.join('|')) m,
    ];

void main() {
  test('30단원 중 선택과학 24단원: 핵심 용어 카드 1장 · 6~8개 · 2탭 · 개념대화 직전', () {
    expect(allUnits.length, 24);
    for (final u in allUnits) {
      final idx = [for (var i = 0; i < u.concept.length; i++) if (_glossTables(u.concept[i]).isNotEmpty) i];
      expect(idx.length, 1, reason: '${u.badge} 용어 카드 1장');
      expect(idx.single, u.concept.length - 2, reason: '${u.badge} 용어 카드는 개념대화 직전');
      final ts = _glossTables(u.concept[idx.single]);
      expect(ts.length, 2, reason: '${u.badge} 2탭');
      final n = ts.fold<int>(0, (a, t) => a + t.rows.length - 1);
      expect(n, inInclusiveRange(6, 8), reason: '${u.badge} 용어 수 $n');
      for (final t in ts) {
        expect(t.hiRows, isEmpty, reason: '${u.badge} 용어 표는 강조 줄 없이 흰 바탕');
        for (final r in t.rows.skip(1)) {
          expect(r.length, 2);
          expect(r.every((c) => c.trim().isNotEmpty), isTrue);
        }
      }
    }
  });

  test('한자 0 · \\text{} 안 ^ 0 (윗첨자는 수식 표기로만)', () {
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
        expect([g!.type, g.approach, g.read].every((s) => s.trim().length >= 8), isTrue, reason: '${u.badge} ${it.title} 길잡이 내용');
      }
      final last = u.mock.last;
      expect(last.guide!.level, '모의고사형 심화', reason: u.badge);
      expect(last.title.startsWith('심화'), isTrue, reason: u.badge);
      expect(last.form, MockForm.combo, reason: '${u.badge} 심화는 합답형');
      expect(last.boxes.length, 3);
      final (opts, a) = mockOptions(last);
      hardAnswers.add(opts[a]);
      for (final it in u.mock.take(u.mock.length - 1)) {
        expect(it.guide!.level, '내신 실전', reason: '${u.badge} ${it.title}');
      }
    }
    expect(hardAnswers.length, greaterThanOrEqualTo(4), reason: '심화 정답 분포 $hardAnswers');
  });

  test('수치형 선지는 오름차순', () {
    final num = RegExp(r'^-?[\d.]+');
    for (final u in allUnits) {
      for (final it in u.mock.where((e) => e.form != MockForm.combo)) {
        final v = [for (final c in it.choices) double.tryParse(num.stringMatch(c.replaceAll(',', '')) ?? '')];
        if (v.any((e) => e == null)) continue;
        for (var i = 1; i < v.length; i++) {
          expect(v[i]! >= v[i - 1]!, isTrue, reason: '${u.badge} ${it.title} ${it.choices}');
        }
      }
    }
  });

  test('표 색 규칙: 흰 바탕 · 머리줄 #F8FAFC · 글자 #1A2332 · 주제색은 테두리만', () {
    final src = File('lib/templates/node_v2/template.dart').readAsStringSync();
    expect(src.contains('0xFFF8FAFC'), isTrue);
    expect(src.contains('0xFF1A2332'), isTrue);
  });

  test('오류 수정 고정: 화학Ⅰ-06 이온 표기 · 자료 제목', () {
    final u = allUnits.firstWhere((e) => e.badge.contains('화학') && e.badge.endsWith('06'));
    final redox = u.mock.firstWhere((e) => e.title.contains('적정'));
    expect(redox.title, contains('표 + 막대'));
    expect(redox.materials.whereType<BarSpec>(), isNotEmpty);
    expect(redox.stem.contains('Fe^{'), isFalse);
    expect(redox.stem.contains(r'\text{Fe}^{2+}') || redox.stem.contains('Fe}^{2+}'), isTrue, reason: redox.stem);
  });
}
