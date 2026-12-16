import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_mock_iii.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_12.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_plain_text.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_math_text.dart';

Iterable<String> _strings(EyUnit u) sync* {
  yield u.title;
  for (final s in u.sections) {
    yield s.title;
    for (final b in s.points) {
      yield b.title;
      yield* b.lines;
    }
    for (final t in s.turns) {
      yield t.text;
      yield* t.lines;
    }
    if (s.formula != null) {
      yield s.formula!.title;
      yield* s.formula!.lines;
    }
  }
  for (final f in u.figures.values) {
    yield f.caption;
  }
  for (final i in [...u.conceptItems, ...u.practiceItems]) {
    yield i.label;
    yield i.stem;
    yield i.solution;
    yield i.note;
    yield* i.choices;
    yield* i.wrongReasons.whereType<String>();
  }
}

/// 다른 단원을 번호나 위치로만 가리키는 말(다음 단원, 앞 단원, 3단원, 4A의 …).
final _unitRef = RegExp(
  r'(다음 단원|그다음 단원|앞 단원|이전 단원|지난 단원|\d+[AB]?\s?단원|'
  r'(^|[^A-Za-z가-힣\-])([1-9]|1[0-6])[AB](에서|의|와|과|로|까지)|단진동 단원|'
  r'대단원\s?[ⅠⅡⅢ]|[ⅠⅡⅢ]-\d|[ⅠⅡⅢ]의 |앞 대단원|다음 대단원)',
);

void main() {
  test(
    'reviewed spring items append without changing the original sequence',
    () {
      final unit = MechEnergyCatalog.unitFor('P-EY-12-P')!;
      expect(unit.topicId, eyUnit12.topicId);
      expect(unit.conceptItems, same(eyUnit12.conceptItems));
      expect(
        unit.basicItems.map((item) => item.id),
        eyUnit12.basicItems.map((item) => item.id),
      );
      expect(
        unit.typeItems.take(15).map((item) => item.id),
        eyUnit12.typeItems.map((item) => item.id),
      );
      expect(unit.typeItems.skip(15).map((item) => item.id), [
        'T-16',
        'T-17',
        'T-18',
      ]);
      expect(
        unit.typeItems.skip(15).map((item) => item.choices[item.correctIndex]),
        ['0.012 J, 0.012 J', '0.10 m, 0.15 J', '8:3, 1:1'],
      );
      expect(MechEnergyCatalog.kindOf('P-EY-12-P'), EyNodeKind.type);
    },
  );

  test('용수철 에너지의 설명과 평가가 수평·연직 조건을 구분한다', () {
    final unit = MechEnergyCatalog.unitFor('P-EY-12')!;
    final check = unit.conceptItems.singleWhere((item) => item.id == '개념7');
    expect(check.stem, contains('일정한 높이'));
    expect(check.choices[check.correctIndex], 'O');
    expect(check.solution, contains('연직 진동에서는 높이도 달라져'));
    final vertical = unit.sections.singleWhere((s) => s.title.startsWith('7.'));
    final script = vertical.turns.map((turn) => turn.text).join(' ');
    expect(script, contains('운동·탄성 퍼텐셜·중력 퍼텐셜'));
    expect(script, contains('x_{0}+x'));
    expect(script, contains('두 퍼텐셜 에너지의 합'));
    expect(unit.figures['E3']!.caption, contains('수평'));
    final practice = unit.practiceItems.where(
      (item) => ['B-08', 'T-09', 'T-10'].contains(item.id),
    );
    expect(practice.length, 3);
    expect(practice.every((item) => item.stem.contains('수평면')), isTrue);
    final mockItems = [
      ...eyMockIII1.slots.singleWhere((s) => s.id == 'M1-05').variants,
      ...eyMockIII2.slots.singleWhere((s) => s.id == 'M2-04').variants,
    ];
    expect(mockItems.length, 6);
    expect(mockItems.every((item) => item.stem.contains('수평면')), isTrue);
    final elastic = mockItems.singleWhere((item) => item.id == 'M2-04-1');
    expect(elastic.solution, contains('탄성 퍼텐셜 에너지는'));
    expect(elastic.solution, isNot(contains('운동 에너지는')));
  });

  test('대단원 Ⅰ·Ⅱ·Ⅲ 21개 학습 단위(1A~16)가 입력되어 있다', () {
    expect(MechEnergyCatalog.units.map((u) => u.topicId).toList(), [
      for (final t in [
        '01A',
        '01B',
        '02A',
        '02B',
        '03A',
        '03B',
        '04A',
        '04B',
        '05',
        '06',
        '07',
        '08A',
        '08B',
        '09',
        '10',
        '11',
        '12',
        '13',
        '14',
        '15',
        '16',
      ])
        'P-EY-$t',
    ]);
    expect(MechEnergyCatalog.groups.map((g) => g.units.length).toList(), [
      10,
      6,
      5,
    ]);
    expect(MechEnergyCatalog.unitFor('P-EY-08B-B')?.title, '이상 기체의 상태 방정식');
    expect(MechEnergyCatalog.unitFor('P-EY-16-P')?.title, '정상파와 악기');
    expect(MechEnergyCatalog.unitFor('P-EY-17-T'), isNull);
    expect(MechEnergyCatalog.unitFor('P-EY-02A-P')?.title, '포물선 운동');
    expect(MechEnergyCatalog.unitFor('P-EY-03A-B')?.title, '등속 원운동');
    expect(MechEnergyCatalog.unitFor('P-EY-06-T')?.title, '등가 원리와 휘어진 시공간');
  });

  for (final u in MechEnergyCatalog.units) {
    group(u.topicId, () {
      test('절마다 왼쪽 요점(핵심·왜 그럴까?·기억할 것)과 오른쪽 문답이 있다', () {
        final first = MechEnergyCatalog.groups.first.units;
        expect(
          u.sections.length,
          first.contains(u) && u.topicId != 'P-EY-06' ? 7 : 10,
        );
        for (final s in u.sections) {
          final kinds = s.points.map((b) => b.kind).toSet();
          expect(kinds, containsAll(EyPointKind.values), reason: s.title);
          for (final b in s.points) {
            expect(b.lines, isNotEmpty, reason: '${s.title} ${b.title}');
          }
          if (s.isSummary) {
            expect(s.turns.length, greaterThanOrEqualTo(5));
          } else {
            expect(s.turns.any((t) => t.kind == EyTurnKind.student), isTrue);
            expect(s.turns.any((t) => t.kind == EyTurnKind.teacher), isTrue);
          }
        }
        expect(u.sections.first.title, '왜 필요할까?');
        expect(u.sections.last.isSummary, isTrue);
      });

      test('그림은 id로만 걸고 파일이 있다([도형 보기] 전용)', () {
        for (final s in u.sections) {
          for (final t in s.turns.where((t) => t.kind == EyTurnKind.figure)) {
            expect(
              u.figures.containsKey(t.figureId),
              isTrue,
              reason: t.figureId,
            );
          }
        }
        for (final f in u.figures.values) {
          expect(f.asset, startsWith('assets/science/img/${u.topicId}/'));
          expect(File(f.asset).existsSync(), isTrue, reason: f.asset);
        }
        for (final i in [...u.conceptItems, ...u.practiceItems]) {
          if (i.figureId != null) {
            expect(u.figures.containsKey(i.figureId), isTrue, reason: i.id);
          }
          // 그래프 보기 문항: 보기 5개마다 그림 1개, 섞어도 정답 그림이 따라간다.
          if (i.choiceFigureIds.isNotEmpty) {
            expect(i.hasChoiceFigures, isTrue, reason: i.id);
            for (final id in i.choiceFigureIds) {
              expect(u.figures.containsKey(id), isTrue, reason: '${i.id} $id');
            }
            final s = i.shuffledChoices();
            expect(
              s.choiceFigureIds[s.correctIndex],
              i.choiceFigureIds[i.correctIndex],
              reason: i.id,
            );
            expect(s.choices[s.correctIndex], i.choices[i.correctIndex]);
          }
        }
      });

      test('개념 8 · 기본 10 · 유형 10~24, 문항 형식이 맞다', () {
        expect(u.conceptItems.length, 8);
        final basic = u.practiceItems.where((i) => i.kind == EyItemKind.basic);
        final type = u.practiceItems.where((i) => i.kind == EyItemKind.type);
        expect(basic.length, 10);
        // 20261122 그래프 문항 보강으로 2A는 유형 24개까지 늘었다.
        expect(type.length, inInclusiveRange(10, 24));
        expect(u.basicItems.length, basic.length);
        expect(u.typeItems.length, type.length);
        final ids = <String>{};
        for (final i in [...u.conceptItems, ...u.practiceItems]) {
          expect(ids.add(i.id), isTrue, reason: i.id);
          expect(
            i.choices.length == 5 || i.choices.length == 2,
            isTrue,
            reason: i.id,
          );
          expect(i.choices.toSet().length, i.choices.length, reason: i.id);
          expect(i.correctIndex, inInclusiveRange(0, i.choices.length - 1));
          expect(i.wrongReasons.length, i.choices.length, reason: i.id);
          expect(i.wrongReasons[i.correctIndex], isNull, reason: i.id);
          expect(i.solution.trim(), isNotEmpty, reason: i.id);
        }
      });

      test('금지어·내부 ID·원본 수식 표기가 화면 글자에 없다', () {
        const banned = ['은설', '흑설', '고양이', 'P-EY-', 'P-ME-', r'$'];
        for (final s in _strings(u)) {
          for (final b in banned) {
            expect(s.contains(b), isFalse, reason: '$b in $s');
          }
          expect(_unitRef.hasMatch(s), isFalse, reason: '단원 번호·위치 표현: $s');
          final visible = EyMath.visibleText(s);
          for (final raw in [r'\', '^{', '_{', '{', '}']) {
            expect(visible.contains(raw), isFalse, reason: '$raw in $s');
          }
        }
      });
    });
  }

  group('통합 모의 Ⅰ·Ⅱ·Ⅲ-M1·M2', () {
    test('20칸 × 변형 3, 칸이 그 대단원 단원을 가리키고 그림이 있다', () {
      expect(MechEnergyCatalog.mocks.map((m) => m.id).toList(), [
        'P-EY-I-M1',
        'P-EY-I-M2',
        'P-EY-II-M1',
        'P-EY-II-M2',
        'P-EY-III-M1',
        'P-EY-III-M2',
      ]);
      for (final m in MechEnergyCatalog.mocks) {
        final g = MechEnergyCatalog.groupOf(m.id)!;
        expect(g.mocks, contains(m));
        final topics = g.units.map((u) => u.topicId).toSet();
        expect(m.slots.length, 20, reason: m.id);
        final ids = <String>{};
        for (final slot in m.slots) {
          expect(slot.variants.length, 3, reason: slot.id);
          expect(slot.unitTopics, isNotEmpty);
          expect(topics, containsAll(slot.unitTopics), reason: slot.id);
          for (final i in slot.variants) {
            expect(ids.add(i.id), isTrue, reason: i.id);
            expect(i.kind, EyItemKind.mock);
            expect(i.choices.length, 5, reason: i.id);
            expect(i.choices.toSet().length, 5, reason: i.id);
            expect(i.wrongReasons[i.correctIndex], isNull, reason: i.id);
            expect(i.wrongReasons.whereType<String>().length, 4, reason: i.id);
            if (i.figureId != null) {
              final f = m.figures[i.figureId];
              expect(f, isNotNull, reason: i.id);
              expect(File(f!.asset).existsSync(), isTrue, reason: f.asset);
            }
            for (final t in [
              i.stem,
              i.solution,
              ...i.choices,
              ...i.wrongReasons.whereType<String>(),
            ]) {
              expect(t.contains(r'$'), isFalse, reason: t);
              expect(_unitRef.hasMatch(t), isFalse, reason: t);
              final visible = EyMath.visibleText(t);
              for (final raw in [r'\', '^{', '_{', '{', '}']) {
                expect(visible.contains(raw), isFalse, reason: '$raw in $t');
              }
            }
          }
        }
        // 정답 자리가 한쪽으로 몰리지 않는다.
        final pos = <int, int>{};
        for (final i in m.allItems) {
          pos[i.correctIndex] = (pos[i.correctIndex] ?? 0) + 1;
        }
        expect(pos.length, 5, reason: m.id);
        final paper = m.paper((slot, n) => slot % n);
        expect(paper.length, MechEnergyCatalog.mockQuestionCount);
      }
    });

    test('과학 모의시험 범위 「역학과 에너지」의 문항은 글자 표기로 나온다', () {
      final pool = MechEnergyCatalog.examPool();
      // 통합 모의 6개 × 20칸 × 변형 3개. 그림 문항도 [도형 보기] 팝업으로 낸다.
      expect(pool.length, 360);
      for (final g in MechEnergyCatalog.groups) {
        final part = MechEnergyCatalog.examPool(g.zoneId);
        expect(part.length, 120, reason: g.zoneId);
        for (final i in part) {
          expect(
            g.mocks.any((m) => i.id.startsWith('${m.id}-')),
            isTrue,
            reason: i.id,
          );
        }
      }
      expect(pool.map((i) => i.id).toSet().length, pool.length);
      for (final i in pool) {
        for (final t in [i.question, i.why, ...i.choices]) {
          for (final raw in [r'\', '^{', '_{', '{', '}', r'$']) {
            expect(t.contains(raw), isFalse, reason: '$raw in $t');
          }
        }
        expect(i.choices.length, 5);
        expect(i.correctIndex, inInclusiveRange(0, 4));
        // 본문 인라인 그림은 쓰지 않는다.
        expect(i.imageAsset, isNull, reason: i.id);
        expect(i.sceneAsset, isNull, reason: i.id);
        if (i.hasPopupFigure) {
          expect(i.popupFigureAsset, startsWith('assets/science/img/P-EY-'));
          expect(i.popupFigureCaption.trim(), isNotEmpty, reason: i.id);
          for (final raw in [r'\', '^{', '_{', '{', '}', r'$']) {
            expect(
              i.popupFigureCaption.contains(raw),
              isFalse,
              reason: '$raw in ${i.popupFigureCaption}',
            );
          }
        } else {
          expect(i.popupFigureCaption, isEmpty, reason: i.id);
        }
      }
      // 그림 문항 20칸 × 변형 3개(Ⅰ-M1 2·4·5·11·15·19, Ⅰ-M2 1·5·6·13·17·20,
      // Ⅱ-M1 7·14, Ⅱ-M2 5·9·10·11·13·14, Ⅲ-M1 6, Ⅲ-M2 5). 20261122: Ⅱ-M1 14, Ⅱ-M2 13,
      // Ⅲ-M1 6(파형 그래프), Ⅲ-M2 5(위치-시간 그래프)를 그래프 칸으로 바꿈. 22칸 × 3 = 66.
      final figured = pool.where((i) => i.hasPopupFigure).toList();
      expect(figured.length, 66);
      final slots = <String>{};
      for (final g in MechEnergyCatalog.groups) {
        for (final m in g.mocks) {
          for (final (n, s) in m.slots.indexed) {
            if (s.variants.any((v) => v.figureId != null)) {
              slots.add('${m.id}#${n + 1}');
              expect(
                s.variants.every((v) => v.figureId != null),
                isTrue,
                reason: '${m.id} ${n + 1}',
              );
            }
          }
        }
      }
      expect(slots, {
        for (final n in [2, 4, 5, 11, 15, 19]) 'P-EY-I-M1#$n',
        for (final n in [1, 5, 6, 13, 17, 20]) 'P-EY-I-M2#$n',
        for (final n in [7, 14]) 'P-EY-II-M1#$n',
        for (final n in [5, 9, 10, 11, 13, 14]) 'P-EY-II-M2#$n',
        'P-EY-III-M1#6',
        'P-EY-III-M2#5',
      });
      expect(
        MechEnergyCatalog.examPool(
          'mech-energy-wave',
        ).where((i) => i.hasPopupFigure).length,
        6,
      );
      expect(EyPlainText.of(r'v=\sqrt{\frac{GM}{r}}'), 'v=√(GM/r)');
      expect(
        EyPlainText.of(r'10\,m s^{-2}'.replaceAll(r'\,', ' ')),
        '10 m s⁻²',
      );
      expect(EyPlainText.of(r'F_{장력}'), 'F장력');
    });
  });

  test('수식 해석: 첨자·분수·근호·벡터', () {
    final n = EyMath.parse(
      r'R=\sqrt{F_{1}^{2}+F_{2}^{2}}, a=\frac{F_{net}}{m}, \vec{F}',
    );
    expect(n.whereType<EyMathSqrt>().length, 1);
    expect(n.whereType<EyMathFrac>().length, 1);
    expect(n.whereType<EyMathVec>().length, 1);
    expect(EyMath.visibleText(r'F_{장력}'), 'F장력');
    expect(EyMath.visibleText(r'5 m s^{-2}'), '5 m s-2');
  });
}
