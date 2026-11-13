import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_ox.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_answer_tutor.dart';

/// 통합사회식 '자료 O/X → 5지선다' 구조의 시범(고1 통합과학2 IS2-CD-01, 판게아 포함).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const topic = 'IS2-CD-01';
  late List<ScienceOxSet> sets;
  late Map<String, ScienceOxStatement> byText;
  final leak = RegExp(r'\b(?:ST|OX|OXS|OXX)-[A-Z0-9-]+');

  setUpAll(() async {
    await ScienceHigh1Json.loadForLevel('$topic-P');
    sets = ScienceHigh1Json.oxSetsForTopic(topic);
    byText = {
      for (final set in sets)
        for (final s in set.statements) s.text: s,
    };
  });

  List<String> userTexts(SciencePredictItem item) => [
    item.question,
    item.why,
    ...item.choices,
    ...?item.wrongReasons?.whereType<String>(),
  ];

  group('자료 O/X 묶음 데이터', () {
    test('시범 단원은 자료 5개·지문 60개 이상이고 옳음/틀림이 고르다', () {
      expect(sets, hasLength(5));
      final total = sets.fold<int>(0, (a, s) => a + s.statements.length);
      expect(total, greaterThanOrEqualTo(60));
      for (final set in sets) {
        expect(set.trues.length, greaterThanOrEqualTo(5), reason: set.setId);
        expect(set.falses.length, greaterThanOrEqualTo(4), reason: set.setId);
        expect(set.materialTable, isNotNull, reason: set.setId);
      }
    });

    test('판게아 자료는 판게아 시기를 자료에 직접 쓰지 않는다', () {
      final pangaea = sets.firstWhere((s) => s.title.contains('판게아'));
      final material = [
        pangaea.materialText,
        for (final row in [
          pangaea.materialTable!.headers,
          ...pangaea.materialTable!.rows,
        ])
          ...row,
      ].join(' ');
      expect(material, isNot(contains('판게아')));
      // 판게아 시기 지문(옳음·틀림)이 모두 들어 있다.
      expect(
        pangaea.statements.where((s) => s.text.contains('판게아')).length,
        greaterThanOrEqualTo(3),
      );
    });

    test('모든 지문이 자료 글에 그대로 적혀 있지 않다(자료=정답이 아님)', () {
      for (final set in sets) {
        final material = [
          set.materialText,
          for (final row in [
            set.materialTable!.headers,
            ...set.materialTable!.rows,
          ])
            ...row,
        ].join(' ');
        for (final s in set.statements) {
          expect(material.contains(s.text), isFalse, reason: s.id);
        }
      }
    });

    test('사용자에게 보이는 글에 내부 id가 없다', () {
      for (final set in sets) {
        for (final s in set.statements) {
          for (final text in [s.text, s.reason, s.correction]) {
            expect(leak.hasMatch(text), isFalse, reason: s.id);
          }
        }
      }
    });

    test('기존 U01 문항·지문 id와 겹치지 않는다', () async {
      final unit = await ScienceHigh1Json.loadTopic(topic);
      final content = await ScienceHigh1Json.loadOx(topic);
      expect(content!.replaceAdvancedTopics, contains(topic));
      final existing = <String>{
        for (final list in unit.practiceByTopic.values)
          ...list.map((e) => e.id),
        for (final list in unit.examByTopic.values) ...list.map((e) => e.id),
        // 시범 토픽의 기존 심화(A1)는 새 심화로 완전히 교체되므로 겹침 대상이 아니다.
        for (final list in unit.statementsByTopic.values)
          ...list.map((e) => e.id),
      };
      final mine = <String>{
        for (final set in sets) set.setId,
        for (final set in sets) ...set.statements.map((s) => s.id),
        for (final list in content.advancedByTopic.values)
          ...list.map((e) => e.id),
      };
      expect(existing.intersection(mine), isEmpty);
    });

    test('잘못된 JSON은 어느 지문인지 알려 주며 거절한다', () {
      final raw =
          jsonDecode(
                '{"schemaVersion":"1.0","unit":{},"oxSets":[],"advanced":[]}',
              )
              as Map<String, dynamic>;
      Map<String, dynamic> set(List<Map<String, dynamic>> statements) => {
        ...raw,
        'oxSets': [
          {
            'setId': 'OXS-T',
            'topicId': topic,
            'conceptRef': 'IS2-CD-01-T#1',
            'title': '시험',
            'material': {'text': '자료'},
            'statements': statements,
          },
        ],
      };
      Map<String, dynamic> st(int i, bool truth, {String correction = 'c'}) => {
        'id': 'OX-T-$i',
        'text': '지문 $i',
        'isTrue': truth,
        'reason': '이유',
        'correction': truth ? '' : correction,
        'difficulty': '보통',
        'facet': 'f$i',
      };
      List<Map<String, dynamic>> many(int n) => [
        for (var i = 0; i < n; i++) st(i, i.isEven),
      ];
      // 정상
      expect(
        ScienceHigh1Json.parseOx(set(many(8)), source: 't').setsByTopic,
        isNotEmpty,
      );
      // 지문 부족
      expect(
        () => ScienceHigh1Json.parseOx(set(many(7)), source: 't'),
        throwsA(isA<FormatException>()),
      );
      // 틀린 지문에 correction 없음
      final noFix = many(8)..[1] = st(1, false, correction: '');
      expect(
        () => ScienceHigh1Json.parseOx(set(noFix), source: 't'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('OX-T-1'),
          ),
        ),
      );
      // facet이 한 종류
      final oneFacet = [
        for (final s in many(8)) {...s, 'facet': 'same'},
      ];
      expect(
        () => ScienceHigh1Json.parseOx(set(oneFacet), source: 't'),
        throwsA(isA<FormatException>()),
      );
      // 내부 id 누출
      final leaky = many(8)..[0] = {...st(0, true), 'reason': 'ST-IGEO-021 참고'};
      expect(
        () => ScienceHigh1Json.parseOx(set(leaky), source: 't'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('연습: 자료 O/X 회차', () {
    test('20문항, 모든 자료에서 나오고 O/X가 비슷하게 섞인다', () {
      final items = ScienceOxBuilder.practiceSession(
        sets,
        count: 20,
        random: Random(7),
      );
      expect(items, hasLength(20));
      expect(items.map((e) => e.id).toSet(), hasLength(20));
      for (final set in sets) {
        expect(
          items.where((i) => i.question.contains(set.title)).length,
          greaterThanOrEqualTo(2),
          reason: set.title,
        );
      }
      final trueCount = items.where((i) => i.correctIndex == 0).length;
      expect(trueCount, inInclusiveRange(8, 12));
      for (final item in items) {
        expect(item.choices, ['O', 'X']);
        expect(item.keepChoiceOrder, isTrue);
        expect(item.tables, isEmpty, reason: '자료는 문제 위가 아니라 자료 탭에 둔다');
        expect(item.materials, isNotEmpty);
        expect(
          item.question,
          contains(scienceMaterialTabLabel(0, item.materials.length)),
        );
        final s = byText.entries
            .firstWhere((e) => item.question.contains('“${e.key}”'))
            .value;
        expect(item.correctIndex, s.isTrue ? 0 : 1, reason: s.id);
        expect(item.wrongReasons![item.correctIndex], isNull);
        expect(item.wrongReasons![1 - item.correctIndex], isNotEmpty);
        for (final t in userTexts(item)) {
          expect(leak.hasMatch(t), isFalse, reason: item.id);
        }
      }
    });

    test('같은 시드는 같은 회차, 다른 시드는 다른 회차', () {
      List<String> ids(int seed) => ScienceOxBuilder.practiceSession(
        sets,
        random: Random(seed),
      ).map((e) => e.id).toList();
      expect(ids(3), ids(3));
      expect(ids(3), isNot(ids(4)));
    });

    test('요청이 전체보다 많으면 있는 만큼만 내고 중복이 없다', () {
      final items = ScienceOxBuilder.practiceSession(
        sets,
        count: 999,
        random: Random(1),
      );
      final total = sets.fold<int>(0, (a, s) => a + s.statements.length);
      expect(items, hasLength(total));
      expect(items.map((e) => e.id).toSet(), hasLength(total));
    });
  });

  group('실전: O/X 지문에서 만든 5지선다', () {
    ScienceOxSet setOf(SciencePredictItem item) {
      final texts = item.choices.toSet();
      final box = item.tables.isNotEmpty
          ? item.tables.last.rows.map((r) => r[1]).toSet()
          : <String>{};
      return sets.firstWhere(
        (set) => set.statements.any(
          (s) => texts.contains(s.text) || box.contains(s.text),
        ),
      );
    }

    void verify(SciencePredictItem item) {
      expect(item.choices, hasLength(5), reason: item.id);
      expect(item.choices.toSet(), hasLength(5), reason: item.id);
      expect(item.correctIndex, inInclusiveRange(0, 4));
      expect(item.keepChoiceOrder, isTrue);
      expect(item.wrongReasons, hasLength(5));
      expect(item.wrongReasons![item.correctIndex], isNull);
      for (var i = 0; i < 5; i++) {
        if (i != item.correctIndex) {
          expect(item.wrongReasons![i], isNotEmpty, reason: '${item.id}#$i');
        }
      }
      for (final t in userTexts(item)) {
        expect(leak.hasMatch(t), isFalse, reason: item.id);
      }
      final set = setOf(item);
      expect(item.question, contains(set.title));
      // 자료는 문제 위가 아니라 '자료' 탭(자료1, 자료2 …)에 있다.
      expect(item.materials, hasLength(set.materials.length), reason: item.id);
      expect(item.materials.first.table!.headers, set.materialTable!.headers);
      expect(item.question, contains(set.materialRef), reason: item.id);
      for (final m in set.materials) {
        if (m.text.isNotEmpty) {
          expect(item.question.contains(m.text), isFalse, reason: item.id);
        }
      }
      if (item.tables.isNotEmpty) {
        // ㄱㄴㄷ 표는 보기 칸이 좁고 내용 칸이 넓다(1:5).
        expect(item.tables.single.columnFlex, ScienceTheoryTable.boxColumnFlex);
        // ㄱㄴㄷ 조합: 옳은 보기 글자와 정답 선택지가 같아야 한다.
        final rows = item.tables.single.rows;
        final truth = <String>[
          for (final row in rows)
            if (byText[row[1]]!.isTrue) row[0],
        ];
        expect(item.choices[item.correctIndex], truth.join(', '));
        for (final row in rows) {
          expect(set.statements.any((s) => s.text == row[1]), isTrue);
        }
      } else {
        final wantTrue = !item.question.contains('옳지 않은');
        for (var i = 0; i < 5; i++) {
          final s = byText[item.choices[i]]!;
          expect(
            set.statements.contains(s),
            isTrue,
            reason: '${item.id}: 다른 자료의 지문이 섞였다',
          );
          expect(
            s.isTrue == wantTrue,
            i == item.correctIndex,
            reason: '${item.id}#$i',
          );
        }
        final facets = item.choices.map((c) => byText[c]!.facet).toSet();
        expect(facets, hasLength(5), reason: '${item.id}: 겹치는 내용');
      }
    }

    test('모든 시드에서 규칙을 지킨다(같은 자료·정답 1개·보기 5개)', () {
      for (var seed = 1; seed <= 60; seed++) {
        final items = ScienceOxBuilder.examItems(
          sets,
          count: 10,
          random: Random(seed),
        );
        expect(items, hasLength(10), reason: 'seed $seed');
        expect(items.map((e) => e.id).toSet(), hasLength(10));
        items.forEach(verify);
      }
    });

    test('문항 종류 세 가지를 모두 낸다', () {
      final items = [
        for (var seed = 1; seed <= 20; seed++)
          ...ScienceOxBuilder.examItems(sets, count: 6, random: Random(seed)),
      ];
      expect(items.any((i) => i.question.contains('옳은 것은?')), isTrue);
      expect(items.any((i) => i.question.contains('옳지 않은 것은?')), isTrue);
      expect(items.any((i) => i.question.contains('<보기>')), isTrue);
    });

    test('정답 번호가 1~5번에 고르게 나온다', () {
      final counts = List<int>.filled(5, 0);
      var total = 0;
      for (var seed = 1; seed <= 100; seed++) {
        for (final item in ScienceOxBuilder.examItems(
          sets,
          count: 10,
          random: Random(seed),
        )) {
          counts[item.correctIndex]++;
          total++;
        }
      }
      for (var slot = 0; slot < 5; slot++) {
        expect(
          counts[slot] / total,
          inInclusiveRange(0.17, 0.23),
          reason: '정답 ${slot + 1}번 비율 $counts',
        );
      }
    });

    test('같은 시드는 같은 문항, 다른 시드는 다른 조합', () {
      List<String> ids(int seed) => ScienceOxBuilder.examItems(
        sets,
        random: Random(seed),
      ).map((e) => e.id).toList();
      expect(ids(5), ids(5));
      final variants = {for (var s = 1; s <= 10; s++) ids(s).join(',')};
      expect(variants.length, greaterThan(8));
    });

    test('한 번 만든 문항 안에서 같은 지문이 되풀이되지 않는다', () {
      final items = ScienceOxBuilder.examItems(
        sets,
        count: 10,
        random: Random(11),
      );
      final seen = <String>{};
      var repeats = 0;
      for (final item in items) {
        final texts = item.tables.isNotEmpty
            ? item.tables.last.rows.map((r) => r[1])
            : item.choices;
        for (final t in texts) {
          if (!seen.add(t)) repeats++;
        }
      }
      // 지문 73개로 문항 10개(보기 약 47개)를 만든다. 무작위 기대 겹침(약 15)보다 적다.
      expect(repeats, lessThanOrEqualTo(14));
    });
  });

  group('앱 연결(레벨별 문항)', () {
    test('연습은 O/X 20개 뒤에 기존 5지선다(대표 연결)가 붙는다', () {
      final items = ScienceHigh1Json.itemsForLevel(
        '$topic-P',
        random: Random(2),
      );
      expect(items, hasLength(23));
      expect(items.take(20).every((i) => i.choices.length == 2), isTrue);
      expect(items.skip(20).map((i) => i.id), [
        '$topic-PM1',
        '$topic-PM2',
        '$topic-PM3',
      ]);
    });

    test('실전은 기존 5문항 뒤에 O/X에서 만든 10문항이 붙는다', () {
      final items = ScienceHigh1Json.itemsForLevel(
        '$topic-X',
        random: Random(2),
      );
      expect(items, hasLength(15));
      expect(items.take(5).every((i) => i.id.startsWith('$topic-X')), isTrue);
      expect(
        items.skip(5).every((i) => i.id.startsWith('OXX-$topic-')),
        isTrue,
      );
      expect(items.map((e) => e.id).toSet(), hasLength(15));
    });

    test('심화는 기존 A1을 대체한 모의고사형 3문항이고 정답 번호가 고르다', () {
      final items = ScienceHigh1Json.itemsForLevel('$topic-A');
      expect(items.map((e) => e.id), ['$topic-A1', '$topic-A2', '$topic-A3']);
      for (final item in items) {
        expect(item.choices.toSet(), hasLength(5));
        expect(item.imageAsset, isNull);
        expect(item.materials, isNotEmpty);
        // 단순 자료 읽기가 아니라 ㄱㄴㄷ 3개를 함께 따져야 한다.
        expect(item.tables.single.rows, hasLength(3), reason: item.id);
        expect(item.tables.single.columnFlex, [1, 5]);
        expect(item.whyPoints, isNotEmpty);
        // 정답은 하나, 오답마다 이유가 있다.
        expect(item.wrongReasons, hasLength(5));
        expect(item.wrongReasons![item.correctIndex], isNull);
        for (var i = 0; i < 5; i++) {
          if (i != item.correctIndex) {
            expect(item.wrongReasons![i], isNotEmpty);
          }
        }
        for (final t in userTexts(item)) {
          expect(leak.hasMatch(t), isFalse, reason: item.id);
        }
      }
      // 정답 번호가 한 곳에 몰리지 않는다.
      expect(items.map((i) => i.correctIndex).toSet().length, 3);
      // 낡은 자료 읽기형 A1(판게아 시기를 자료에서 읽기)은 더 이상 나오지 않는다.
      expect(items.first.question, contains('자료1'));
    });

    test('심화 A1: 지층 대비 — 화석 생존 기간의 겹침과 표준 화석을 직접 계산해 확인', () {
      // 생존 기간(억 년 전): 나타난 때 → 사라진 때
      const life = {
        'X': [4.0, 2.8],
        'Y': [3.2, 2.0],
        'Z': [2.2, 1.5],
      };
      double len(String k) => life[k]![0] - life[k]![1];
      // ㄱ: 기간이 가장 짧은 Z가 표준 화석으로 가장 적합 → 옳음
      expect(len('Z') < len('X') && len('Z') < len('Y'), isTrue);
      // ㄴ: B(Y, Z 함께)가 쌓일 때 X는 이미 사라짐 → 옳지 않음
      final bStart = min(life['Y']![0], life['Z']![0]); // 겹침 시작(더 늦게 나타난 쪽)
      final bEnd = max(life['Y']![1], life['Z']![1]); // 겹침 끝(더 먼저 사라진 쪽)
      expect(bStart > bEnd, isTrue);
      expect(life['X']![1] > bStart, isTrue);
      // ㄷ: C(Z만)는 2.2~1.5억 년 전 — 중생대(2.5억~0.066억)에 모두 속함 → 옳음
      expect(life['Z']![0] <= 2.5 && life['Z']![1] >= 0.066, isTrue);
      final item = ScienceHigh1Json.itemsForLevel(
        '$topic-A',
      ).firstWhere((i) => i.id == '$topic-A1');
      expect(item.materials, hasLength(2));
      expect(item.choices[item.correctIndex], 'ㄱ, ㄷ');
    });

    test('심화 A2: 화석 분포와 대륙 — 발견되지 않음을 근거로 삼는 보기는 옳지 않다', () {
      final item = ScienceHigh1Json.itemsForLevel(
        '$topic-A',
      ).firstWhere((i) => i.id == '$topic-A2');
      expect(item.materials, hasLength(2));
      expect(item.materials.first.table!.rows.last, contains('발견되지 않음'));
      expect(item.tables.single.rows.first[1], contains('발견되지 않으므로'));
      expect(item.choices[item.correctIndex], 'ㄴ, ㄷ');
    });

    test('심화 A3: 시대 길이 비율 계산(문턱 값 가까운 거짓 보기)', () {
      // 시작 시기(만 년 전)
      const start = {'가': 460000, '나': 54000, '다': 25000, '라': 6600};
      final a = start['가']! - start['나']!; // (가) 길이
      final b = start['나']! - start['다']!; // (나)
      final c = start['다']! - start['라']!; // (다)
      final d = start['라']!; // (라)
      expect(a / 460000, greaterThan(0.8)); // ㄱ 옳음
      expect(c / d, lessThan(3)); // ㄴ 옳지 않음(2.8배)
      expect(c / d, greaterThan(2.7));
      expect(b / d, lessThan(5)); // ㄷ 옳지 않음(4.4배)
      expect(b / d, greaterThan(4));
      final item = ScienceHigh1Json.itemsForLevel(
        '$topic-A',
      ).firstWhere((i) => i.id == '$topic-A3');
      expect(item.choices[item.correctIndex], 'ㄱ');
    });

    test('자료는 화석의 생성 시기·종류(표준 화석 구분)를 정보로 주지 않는다', () {
      final eras = RegExp(r'고생대|중생대|신생대|삼엽충|암모나이트|화폐석|공룡|양치|겉씨|속씨|방추충|매머드');
      for (final set in sets) {
        for (final m in set.materials) {
          final text = [
            m.text,
            if (m.table != null) ...[
              for (final r in [m.table!.headers, ...m.table!.rows]) ...r,
            ],
          ].join(' ');
          if (set.title.contains('수륙') || set.title.contains('구분과 길이')) {
            // 세 시기/시대 이름 자체가 문제의 틀인 자료: 이름은 있어도 짝(시기↔생물)은 없다.
            expect(text.contains('공룡'), isFalse, reason: set.setId);
            continue;
          }
          // 1번 자료는 화석 이름만 주고 그 화석이 살던 시대는 주지 않는다.
          expect(
            RegExp(r'고생대|중생대|신생대').hasMatch(text),
            isFalse,
            reason: set.setId,
          );
          if (!set.title.contains('지층과 화석')) {
            expect(eras.hasMatch(text), isFalse, reason: set.setId);
          }
        }
      }
      // 화석 ↔ 시대 짝은 O/X 지문(암기 확인)에서 묻는다.
      final first = sets.firstWhere((s) => s.title.contains('지층과 화석'));
      expect(
        first.statements.any(
          (s) => s.text.contains('삼엽충') && s.text.contains('고생대'),
        ),
        isTrue,
      );
    });

    test('자료 4번은 자료가 2개이고 탭 이름이 자료1·자료2이다', () {
      final two = sets.where((s) => s.materials.length == 2).toList();
      expect(two, hasLength(1));
      expect(two.single.materialRef, '‘자료1’~‘자료2’ 탭의 자료');
      expect(scienceMaterialTabLabel(0, 2), '자료1');
      expect(scienceMaterialTabLabel(1, 2), '자료2');
      expect(scienceMaterialTabLabel(0, 1), '자료');
      for (final set in sets.where((s) => s.materials.length == 1)) {
        expect(set.materialRef, '‘자료’ 탭의 자료');
      }
    });

    test('심화가 비어 있는 토픽도 정상 처리된다(대체 토픽 + advanced 빈 목록)', () {
      final raw =
          jsonDecode(
                '{"schemaVersion":"1.0","unit":{},"oxSets":[],"advanced":[],'
                '"replaceAdvancedTopics":["$topic"]}',
              )
              as Map<String, dynamic>;
      final good = <String, dynamic>{
        ...raw,
        'oxSets': [
          {
            'setId': 'OXS-E',
            'topicId': topic,
            'conceptRef': 'IS2-CD-01-T#1',
            'title': '시험',
            'materials': [
              {'text': '자료'},
            ],
            'statements': [
              for (var i = 0; i < 8; i++)
                {
                  'id': 'OX-E-$i',
                  'text': '지문 $i',
                  'isTrue': i.isEven,
                  'reason': '이유',
                  'correction': i.isEven ? '' : 'c',
                  'difficulty': '보통',
                  'facet': 'f$i',
                },
            ],
          },
        ],
      };
      final content = ScienceHigh1Json.parseOx(good, source: 't');
      expect(content.replaceAdvancedTopics, {topic});
      expect(content.advancedByTopic[topic] ?? const [], isEmpty);
      // 'advanced' 키가 아예 없어도 된다.
      final noKey = {...good}..remove('advanced');
      expect(
        ScienceHigh1Json.parseOx(noKey, source: 't').advancedByTopic,
        isEmpty,
      );
      // oxSets가 없는 토픽을 대체 대상으로 적으면 거절한다.
      final bad = {
        ...good,
        'replaceAdvancedTopics': ['IS2-CD-99'],
      };
      expect(
        () => ScienceHigh1Json.parseOx(bad, source: 't'),
        throwsA(isA<FormatException>()),
      );
    });

    test('O/X 묶음이 없는 토픽은 기존과 같다', () async {
      await ScienceHigh1Json.loadForLevel('IS2-CD-02-P');
      final p = ScienceHigh1Json.itemsForLevel('IS2-CD-02-P');
      expect(p, hasLength(2));
      expect(p.every((i) => i.choices.length == 5), isTrue);
      expect(ScienceHigh1Json.itemsForLevel('IS2-CD-02-X'), hasLength(4));
      expect(ScienceHigh1Json.hasOxSets('IS2-CD-02'), isFalse);
    });

    test('자산 JSON이 BOM 없는 UTF-8이다', () async {
      final data = await rootBundle.load(
        'assets/science/high1/data/U01_ox.json',
      );
      expect(data.getUint8(0), isNot(0xEF));
    });
  });
}
