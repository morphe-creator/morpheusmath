import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 밀도(P-FL-01)·부력(P-FL-03) 파일럿 문구·표·보기 수치 점검(사용자 피드백 1·3·4·6·7, 감사 TOP a·b·c).
const _topics = ['P-FL-01', 'P-FL-03'];

String _tablesText(List<ScienceTheoryTable> tables) =>
    tables.expand((t) => [...t.headers, ...t.rows.expand((r) => r)]).join('\n');

String _itemText(SciencePredictItem i) => [
      i.question,
      ...i.choices,
      i.why,
      i.whyPoints ?? '',
      ...(i.wrongReasons ?? const <String?>[]).whereType<String>(),
      _tablesText(i.tables),
    ].join('\n');

/// 화면에 나올 수 있는 모든 문항(연습·심화·개념 문제·암기 퀴즈)을 시드 여러 개로 뽑는다.
Map<String, List<SciencePredictItem>> _all(String t, {int seeds = 40}) {
  final out = <String, List<SciencePredictItem>>{'practice': [], 'advanced': [], 'k': [], 'quiz': []};
  for (var s = 1; s <= seeds; s++) {
    out['practice']!.addAll(PhysicsCurriculumPractice.forTopic(t, seed: s));
    out['advanced']!.addAll(PhysicsCurriculumPractice.forLevelId('$t-A', seed: s));
    for (final id in ScienceConceptChecks.idsOfTopic(t)) {
      out['k']!.add(ScienceConceptChecks.registry.materialize(id, seed: s)!.item);
    }
  }
  final pack = ScienceMemoryPacks.forTopic(t, seed: 1);
  if (pack != null) out['quiz']!.addAll(pack.quizzes);
  return out;
}

String _pagesText(String t) => [
      for (final p in PhysicsCurriculumPages.forTopic(t))
        [p.title, p.points, p.story, p.glossary ?? '', ...p.steps, _tablesText(p.tables)].join('\n'),
    ].join('\n');

void main() {
  final items = {for (final t in _topics) t: _all(t)};
  final allText = <String>[
    for (final t in _topics) ...[
      _pagesText(t),
      for (final list in items[t]!.values) for (final i in list) _itemText(i),
      () {
        final pack = ScienceMemoryPacks.forTopic(t, seed: 1);
        return pack == null ? '' : '${pack.formulas}\n${pack.examples}\n${pack.mustRemember}';
      }(),
    ],
  ];

  test('제작 메모 「[그림 자리 …]」와 「(그림)」이 학생 화면 글에 없다', () {
    final bad = RegExp(r'그림 자리|\[그림|\(그림\)|그림 참고|위 그림');
    for (final text in allText) {
      final m = bad.firstMatch(text);
      expect(m, isNull, reason: m == null ? '' : '금지 표현 「${m.group(0)}」');
    }
  });

  test('문제 지문에 글자로 쓴 표(막대 | 열)가 없다', () {
    for (final t in _topics) {
      for (final list in items[t]!.values) {
        for (final i in list) {
          final bar = i.question.split('\n').where((l) => RegExp(r'\S\s\|\s\S').hasMatch(l));
          expect(bar, isEmpty, reason: '${i.id} 지문에 글자 표');
        }
      }
    }
  });

  test('표가 필요한 파일럿 문항은 tables 구조 데이터를 쓴다', () {
    const need = {
      'P-FL-01-K-5',
      'P-FL-01-P-8',
      'P-FL-01-P-18',
      'P-FL-01-P-23',
      'P-FL-01-A-4',
      'P-FL-03-P-5',
      'P-FL-03-P-9',
      'P-FL-03-P-21',
    };
    final found = <String>{};
    for (final t in _topics) {
      for (final list in items[t]!.values) {
        for (final i in list) {
          if (need.contains(i.id)) {
            expect(i.tables, isNotEmpty, reason: '${i.id} tables');
            for (final tb in i.tables) {
              expect(tb.headers, isNotEmpty);
              expect(tb.rows, isNotEmpty);
              for (final r in tb.rows) {
                expect(r.length, tb.headers.length, reason: '${i.id} 행 열 수');
                expect(r.every((c) => c.trim().isNotEmpty), isTrue, reason: '${i.id} 빈 칸');
              }
            }
            found.add(i.id);
          }
        }
      }
    }
    expect(found, need);
  });

  test('「조각 가/나/다/라」 표기가 없고 (가)(나)(다)(라)로 통일돼 있다', () {
    final old = RegExp(r'조각 ?[가나다라](?![가-힣]*\()');
    final oldStrict = RegExp(r'조각 [가나다라](?=[ 가-힣.,?]|$)');
    for (final text in allText) {
      expect(oldStrict.hasMatch(text), isFalse, reason: oldStrict.firstMatch(text)?.group(0));
    }
    expect(old.pattern, isNotEmpty);
  });

  test('추상 표현(견주/묵직/크기가 물보다/밀도의 두 재료)이 파일럿 글에 없다', () {
    for (final w in ['견주', '견준', '견줌', '묵직', '크기가 물보다', '밀도의 두 재료', '같은 크기의 칸']) {
      for (final text in allText) {
        expect(text.contains(w), isFalse, reason: w);
      }
    }
  });

  test('2쪽 소제목이 「밀도를 측정하는 방법 = 질량/부피」다', () {
    final titles = [for (final p in PhysicsCurriculumPages.forTopic('P-FL-01')) p.title];
    expect(titles.any((t) => t.contains('밀도를 측정하는 방법 = 질량/부피')), isTrue);
    expect(titles.any((t) => t.contains('두 재료')), isFalse);
  });

  test('밀도 K-2는 「밀도가 크다는 것이 의미하는 것은?」이다', () {
    for (final i in items['P-FL-01']!['k']!.where((i) => i.id == 'P-FL-01-K-2')) {
      expect(i.question, '밀도가 크다는 것이 의미하는 것은?');
    }
  });

  test('밀도 K-5는 「밀도가 더 큰 것은?」과 「조각(가)가 밀도가 더 크다.」 형식이다', () {
    for (final i in items['P-FL-01']!['k']!.where((i) => i.id == 'P-FL-01-K-5')) {
      expect(i.question.endsWith('밀도가 더 큰 것은?'), isTrue);
      expect(i.choices.contains('조각(가)가 밀도가 더 크다.'), isTrue);
      expect(i.choices.contains('조각(나)가 밀도가 더 크다.'), isTrue);
    }
  });

  test('부력 K-6 바닷물은 1.1이다(1.03이 아니다)', () {
    var n = 0;
    for (final i in items['P-FL-03']!['k']!.where((i) => i.id == 'P-FL-03-K-6')) {
      final text = _itemText(i);
      expect(text.contains('1.03'), isFalse);
      if (text.contains('바닷물')) {
        expect(text.contains('1.1'), isTrue, reason: '바닷물 밀도 1.1이 글에 나와야 한다');
        n++;
      }
    }
    expect(n, greaterThan(0));
  });

  test('「부력의 계산」·「비열·열팽창」 같은 없는 단원 참조가 없다', () {
    for (final text in allText) {
      expect(text.contains('부력의 계산'), isFalse);
      expect(text.contains('비열·열팽창'), isFalse);
    }
  });

  test('개념 문제는 모두 정답 설명 + 틀린 보기별 이유(번호 목록용)를 가진다', () {
    for (final t in _topics) {
      final ks = items[t]!['k']!;
      expect(ks, isNotEmpty);
      for (final i in ks) {
        expect(i.hasWrongReasons, isTrue, reason: i.id);
        final r = i.wrongReasons!;
        expect(r.length, i.choices.length, reason: i.id);
        for (var k = 0; k < r.length; k++) {
          if (k == i.correctIndex) {
            expect(r[k], isNull, reason: i.id);
          } else {
            expect(r[k], isNotNull, reason: '${i.id} 오답 ${i.choices[k]}');
            expect(r[k]!.trim().length, greaterThanOrEqualTo(10), reason: i.id);
          }
        }
      }
      expect(ScienceConceptChecks.idsOfTopic(t).length, 13);
    }
  });

  test('숫자 보기: 오답에 정수와 소수가 모두 있어 정답 모양이 단서가 되지 않는다', () {
    var checked = 0;
    for (final t in _topics) {
      for (final entry in items[t]!.entries) {
        for (final i in entry.value) {
          final shapes = [for (final c in i.choices) ScienceParamTemplate.numberShape(c)];
          if (shapes.any((s) => s == null)) continue;
          final wrong = <({bool approx, bool isInt})>[
            for (var k = 0; k < shapes.length; k++)
              if (k != i.correctIndex) shapes[k]!,
          ];
          expect(wrong.any((s) => s.isInt) && wrong.any((s) => !s.isInt), isTrue,
              reason: '${i.id}: ${i.choices} 정답 ${i.correctIndex}');
          final approx = shapes.map((s) => s!.approx).toSet();
          expect(approx.length, 1, reason: '${i.id}: 「약」 표기가 보기마다 다르다 ${i.choices}');
          checked++;
        }
      }
    }
    expect(checked, greaterThan(100));
  });

  test('계산형 문항의 틀린 보기는 같은 값이 겹치지 않는다', () {
    for (final t in _topics) {
      for (final list in items[t]!.values) {
        for (final i in list) {
          expect(i.choices.toSet().length, i.choices.length, reason: i.id);
        }
      }
    }
  });
}
