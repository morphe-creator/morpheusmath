// 초3~6 국어 개념 교실 + 1·2학년 더하기 — 내용 완성도·성취기준 지도 검사.
import 'dart:io';

import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter_test/flutter_test.dart';

const _banned = [
  '클레어', '엘리아', '무명', '홍련', '고양이',
  'TODO', 'TBD', 'FIXME', 'xxx', 'XXX', '자리표시', '임시 문구', '임시문구',
  'lorem', 'dummy', 'placeholder', '은설', '흑설', 'ColorBurst', '컬러버스트',
];

/// 2022 개정 국어과 성취기준(초3~4 30개, 초5~6 34개).
const _std34 = {
  '01': 6, '02': 6, '03': 5, '04': 5, '05': 5, '06': 3,
};
const _std56 = {
  '01': 7, '02': 5, '03': 6, '04': 6, '05': 6, '06': 4,
};

Iterable<String> _unitStrings(UpperKoUnit u) sync* {
  yield u.id;
  yield u.title;
  yield u.goal;
  yield* u.learnedWords;
  if (u.advancedNote != null) yield u.advancedNote!;
  for (final c in u.cards) {
    yield c.title;
    yield* c.lines.map((l) => l.text);
    yield* c.board;
  }
  for (final p in u.problems) {
    yield p.stem;
    yield* p.options;
    yield p.explain;
    yield p.hint;
    if (p.passage != null) yield p.passage!;
  }
}

Set<String> _expected(String prefix, Map<String, int> m) => {
      for (final e in m.entries)
        for (var i = 1; i <= e.value; i++) '$prefix${e.key}-${i.toString().padLeft(2, '0')}',
    };

void main() {
  test('초3~6: 학기마다 6단원, 번호·id가 겹치지 않고 학년과 id가 맞는다', () {
    expect(kUpper34Terms.map((t) => t.code), ['3-1', '3-2', '4-1', '4-2']);
    expect(kUpper56Terms.map((t) => t.code), ['5-1', '5-2', '6-1', '6-2']);
    expect(kUpperUnits.length, 48);
    expect(kUpperUnits.map((u) => u.id).toSet().length, 48);
    for (final t in [...kUpper34Terms, ...kUpper56Terms]) {
      expect(t.units.length, 6, reason: t.code);
      for (var i = 0; i < 6; i++) {
        final u = t.units[i];
        expect(u.unitCode, '${t.code}-0${i + 1}');
        expect(u.grade, t.grade);
        expect(u.semester, t.semester);
        expect(RegExp(r'^(초|중|고)(\d)').firstMatch(u.id)!.group(2), '${t.grade}', reason: u.id);
        expect(u.id.startsWith('초${t.grade}-kor-'), isTrue, reason: u.id);
      }
    }
  });

  test('2022 개정 성취기준을 학년군마다 빠짐없이 다룬다', () {
    final got34 = {for (final t in kUpper34Terms) for (final u in t.units) ...u.standards};
    final got56 = {for (final t in kUpper56Terms) for (final u in t.units) ...u.standards};
    final want34 = _expected('4국', _std34);
    final want56 = _expected('6국', _std56);
    expect(want34.length, 30);
    expect(want56.length, 34);
    expect(want34.difference(got34), isEmpty, reason: '초3~4 빠진 성취기준');
    expect(want56.difference(got56), isEmpty, reason: '초5~6 빠진 성취기준');
    expect(got34.difference(want34), isEmpty, reason: '초3~4 없는 코드');
    expect(got56.difference(want56), isEmpty, reason: '초5~6 없는 코드');
  });

  test('단원마다 개념(뜻→왜→기억) 3장 + 문제 6개 이상, 문제 모양 3가지 이상, 정답이 맞는 칸에 있다', () {
    for (final u in kUpperUnits) {
      expect(u.cards.map((c) => c.kind).toList(), ConceptKind.values, reason: u.unitCode);
      for (final c in u.cards) {
        expect(c.lines.length, greaterThanOrEqualTo(3), reason: '${u.unitCode} ${c.title}');
        expect(c.board.length, greaterThanOrEqualTo(2), reason: '${u.unitCode} ${c.title}');
      }
      // 「뜻」은 호롱이가 말을 걸며 연다(「왜」는 대개 학생의 물음으로 연다).
      expect(u.cards[0].lines.first.horong, isTrue, reason: '${u.unitCode} 뜻 카드는 호롱이가 먼저');
      expect(u.cards.take(2).every((c) => c.lines.any((l) => !l.horong)), isTrue, reason: '${u.unitCode} 학생 대사');
      expect(u.problems.length, greaterThanOrEqualTo(6), reason: u.unitCode);
      expect(u.problems.map((p) => p.type).toSet().length, greaterThanOrEqualTo(3), reason: u.unitCode);
      expect(u.learnedWords.length, greaterThanOrEqualTo(3), reason: u.unitCode);
      expect(u.domains, isNotEmpty);
      if (u.problems.any((p) => p.advanced)) expect(u.advancedNote, isNotNull, reason: '${u.unitCode} 심화 까닭');
      for (final p in u.problems) {
        expect(p.options.toSet().length, p.options.length, reason: '${u.unitCode} 선택지 중복: ${p.stem}');
        switch (p.type) {
          case ProblemType.ox:
            expect(p.options, ['O', 'X']);
            expect(p.answer, inInclusiveRange(0, 1));
          case ProblemType.order:
            expect(p.answer, -1);
            expect(p.options.length, inInclusiveRange(3, 5));
            expect([...p.display]..sort(), List.generate(p.options.length, (i) => i), reason: '${u.unitCode} 섞기');
            expect(p.display, isNot(List.generate(p.options.length, (i) => i)), reason: '${u.unitCode} 이미 정답 순서');
          case ProblemType.choice:
          case ProblemType.pick:
            expect(p.options.length, inInclusiveRange(3, 5), reason: p.stem);
            expect(p.answer, inInclusiveRange(0, p.options.length - 1), reason: p.stem);
        }
      }
      for (final s in _unitStrings(u)) {
        expect(s.trim(), isNotEmpty, reason: u.unitCode);
        for (final bad in _banned) {
          expect(s.contains(bad), isFalse, reason: '${u.unitCode} 금지 문구 "$bad": $s');
        }
      }
    }
  });

  test('초3~6 잠금 규칙은 1~2학년과 같다', () {
    final t = kUpper56Terms[1];
    expect(upperUnitState(t, 0, {}), UpperUnitState.open);
    expect(upperUnitState(t, 1, {}), UpperUnitState.locked);
    expect(upperUnitState(t, 1, {t.units[0].id}), UpperUnitState.open);
    expect(upperUnitState(t, 0, {t.units[0].id}), UpperUnitState.done);
    expect(upperUnitState(t, 5, {}, unlockAll: true), UpperUnitState.open);
  });

  test('1·2학년 더하기 6단원: 번호·id·학년이 맞고 찾기로 꺼낼 수 있다', () {
    final plus = kElemKoPlusTerm.chapters;
    expect(plus.length, 6);
    expect(plus.map((c) => c.unitCode), ['P-01', 'P-02', 'P-03', 'P-04', 'P-05', 'P-06']);
    expect(plus.map((c) => c.id).toSet().length, 6);
    expect({...plus.map((c) => c.id)}.intersection({...kElemKoChapters.map((c) => c.id)}), isEmpty);
    for (final c in plus) {
      expect(RegExp(r'^초[12]-kor-').hasMatch(c.id), isTrue, reason: c.id);
      expect(elemKoChapterByCode(c.unitCode), same(c));
    }
    expect(plus.map((c) => c.cover).toSet().length, 6, reason: '표지 그림이 겹치지 않는다');
    expect(kElemKo12AllTerms.last.code, 'P');
  });

  test('단원 지도 md·docx가 코드와 같다(초34·초56·1·2 더하기)', () {
    void check(String path, List<(String, String)> want) {
      final md = File('docs/elementary_korean/$path.md').readAsStringSync();
      final rows = RegExp(r'^\| ((?:\d-\d|P)-\d\d) \| ([^|]+) \|', multiLine: true).allMatches(md).map((m) => (m.group(1)!, m.group(2)!.trim())).toList();
      expect(rows, want, reason: path);
      expect(File('docs/elementary_korean/$path.docx').existsSync(), isTrue, reason: path);
    }

    check('초34_국어_단원지도', [for (final t in kUpper34Terms) for (final u in t.units) (u.unitCode, u.title)]);
    check('초56_국어_단원지도', [for (final t in kUpper56Terms) for (final u in t.units) (u.unitCode, u.title)]);
    check('초12_더하기_단원지도', [for (final c in kElemKoPlusTerm.chapters) (c.unitCode, c.title)]);
    for (final u in kUpperUnits) {
      expect(File('docs/elementary_korean/units/${u.unitCode}_${u.title.replaceAll(' ', '_').replaceAll('·', '').replaceAll(',', '')}.docx').existsSync(), isTrue, reason: u.unitCode);
    }
  });
}
