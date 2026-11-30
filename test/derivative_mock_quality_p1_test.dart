import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/derivative_bank.dart';
import 'package:morpheusmath/features/math_training/data/derivative_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_text_tidy.dart';
import 'package:morpheusmath/features/math_training/data/derivative_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit22_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit23_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_practice.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';

void main() {
  group('미분 22·23단원 통합 모의', () {
    const mocks = <String, List<String>>{
      'H-DER-20': [
        'src_u01', 'src_u02', 'src_u03', 'src_u04', 'src_u05', 'src_u06',
        'src_u07', 'src_u08', 'src_u09', 'src_u10', 'src_u11', 'src_u12',
        'src_u13', 'src_u14',
      ],
      'H-DER-21': [
        'src_u15', 'src_u16', 'src_u17', 'src_u18', 'src_u19',
        'src_adv_u11', 'src_adv_u13',
      ],
    };
    // 옛 신판 단원 묶음 → 현재 레벨(지침서 부록 A, id 유지).
    const bundleLevels = <String, String>{
      'src_u01': 'H-DER-01', 'src_u02': 'H-DER-02', 'src_u03': 'H-DER-03',
      'src_u04': 'H-DER-17', 'src_u05': 'H-DER-18', 'src_u06': 'H-DER-04',
      'src_u07': 'H-DER-05', 'src_u08': 'H-DER-07', 'src_u09': 'H-DER-08',
      'src_u10': 'H-DER-09', 'src_u11': 'H-DER-10', 'src_u12': 'H-DER-16',
      'src_u13': 'H-DER-11', 'src_u14': 'H-DER-12', 'src_u15': 'H-DER-13',
      'src_u16': 'H-DER-14', 'src_u17': 'H-DER-15', 'src_u18': 'H-DER-19',
      'src_u19': 'H-DER-06',
    };
    const advancedOnly = {'d11_product_extremum', 'd13_letter_interval'};

    test('묶음은 해당 단원 유형 전부를 덮고 심화 유형은 미분23에만 둔다', () {
      final all = {
        ...DerivativeUnit22GeneratorsP1.mockSources,
        ...DerivativeUnit23GeneratorsP1.mockSources,
      };
      for (final entry in bundleLevels.entries) {
        final expected = DerivativePractice.typesFor(entry.value)
            .map((e) => e.id)
            .where((id) => !advancedOnly.contains(id));
        expect(all[entry.key], unorderedEquals(expected), reason: entry.key);
      }
      expect(all['src_adv_u11'], ['d11_product_extremum']);
      expect(all['src_adv_u13'], ['d13_letter_interval']);
      final basicSources = DerivativeUnit22GeneratorsP1.mockSources.values
          .expand((e) => e)
          .toSet();
      expect(basicSources.intersection(advancedOnly), isEmpty);
    });
    const fixedCounts = {'H-DER-20': 24, 'H-DER-21': 15};

    test('지도에서 미분22·23으로 열리고 구현 완료 상태이다', () {
      final byId = {
        for (final level in highCalculusSkillLevels) level.id: level,
      };
      expect(byId['H-DER-20']!.titleKo, '미분22 (미분 기본 통합 모의)');
      expect(byId['H-DER-21']!.titleKo, '미분23 (미분 심화 통합 모의) [심화]');
      expect(byId['H-DER-20']!.implemented, isTrue);
      expect(byId['H-DER-21']!.implemented, isTrue);
      expect(byId['H-DER-20']!.levelNumber, 22);
      expect(byId['H-DER-21']!.levelNumber, 23);
    });

    for (final entry in mocks.entries) {
      final levelId = entry.key;
      final typeIds = entry.value;

      test('$levelId 유형이 신판 흐름과 원천 생성기에 연결된다', () {
        expect(DerivativePractice.handlesLevel(levelId), isTrue);
        expect(
          DerivativePractice.typesFor(levelId).map((e) => e.id),
          orderedEquals(typeIds),
        );
        final sources = levelId == 'H-DER-20'
            ? DerivativeUnit22GeneratorsP1.mockSources
            : DerivativeUnit23GeneratorsP1.mockSources;
        expect(sources.keys, unorderedEquals(typeIds));
        for (final list in sources.values) {
          for (final source in list) {
            expect(
              DerivativeGeneratorsP1.supportedTypeIds,
              contains(source),
              reason: source,
            );
          }
        }
      });

      test('$levelId Word 문항을 5지선다 고정 풀로 옮겼다', () {
        final fixed = DerivativeFixedP1.forLevel(levelId);
        expect(fixed, hasLength(fixedCounts[levelId]));
        for (final problem in fixed) {
          final options = _options(problem.question);
          expect(options, hasLength(5), reason: problem.question);
          expect(options.toSet(), hasLength(5), reason: problem.question);
          expect(problem.answer, '1');
          expect(typeIds, contains(problem.practiceTypeId));
        }
        final used = fixed.map((e) => e.practiceTypeId).toSet();
        expect(used.length, greaterThanOrEqualTo(typeIds.length ~/ 2 + 1));
      });

      for (final type in typeIds) {
        test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상, 유형 ID 유지', () {
          final stems = <String>{};
          final modes = <String>{};
          for (var seed = 0; seed < 120; seed++) {
            final problems = DerivativeGeneratorsP1.generate(
              typeId: type,
              count: 10,
              random: Random(seed * 3571 + type.hashCode),
            );
            expect(problems, isNotEmpty);
            for (final problem in problems) {
              expect(problem.practiceTypeId, type);
              stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
              modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
              expect(_options(problem.question).toSet(), hasLength(5));
            }
          }
          expect(stems.length, greaterThanOrEqualTo(30), reason: type);
          expect(modes.length, greaterThanOrEqualTo(3), reason: type);
        });
      }

      for (final count in const [10, 20, 40]) {
        test('$levelId 전체 $count문항은 유형을 고르게 섞고 중복되지 않는다', () {
          final round = DerivativeBank.round(
            levelId: levelId,
            count: count,
            typeId: '',
            random: Random(4099 + count),
          );
          expect(round, hasLength(count));
          expect(
            round
                .map((e) => DerivativeGeneratorsP1.stemKey(e.question))
                .toSet(),
            hasLength(count),
          );
          final counts = <String, int>{};
          for (final problem in round) {
            counts.update(
              problem.practiceTypeId!,
              (value) => value + 1,
              ifAbsent: () => 1,
            );
          }
          if (count >= typeIds.length) {
            expect(counts.keys, containsAll(typeIds));
          } else {
            expect(counts.keys, hasLength(count));
          }
          final values = counts.values.toList()..sort();
          expect(values.last - values.first, lessThanOrEqualTo(1));
        });
      }

      test('$levelId 개념 페이지는 안내 대화 1개이다', () {
        final pages = DerivativeTheoryP1.pagesFor(levelId);
        expect(pages, hasLength(1));
        expect(TheoryChatPage.looksLike(pages.single), isTrue);
        expect(DerivativeTheoryP1.handles(levelId), isTrue);
      });
    }
  });

  group('미분 신판 전체 문자열 품질', () {
    final forbidden = <String, RegExp>{
      '해당 없음 채움 보기': RegExp('해당 없음'),
      'ASCII 하이픈 음수': RegExp(r'(?<![가-힣A-Za-z_])-\d'),
      '+− 연속 부호': RegExp(r'\+−'),
      '−− 연속 부호': RegExp(r'−−'),
      '계수 1 표기': RegExp(r'(?<![0-9.,/(])1[xt](?![a-z])'),
      'x−(정수) 괄호': RegExp(r'[a-z]−\(\d+\)(?![/\d])'),
      '빈 상수항': RegExp(r'[+−](?=이다|의 도함수|일 때)'),
      '내부 ID·캐럿': RegExp(r'H-DER-|\^'),
    };

    test('모든 유형 생성 문항이 표기·보기 기준을 통과한다', () {
      final hits = <String>[];
      for (final type in DerivativeGeneratorsP1.supportedTypeIds) {
        for (var seed = 0; seed < 30; seed++) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 8,
            random: Random(seed * 104729 + type.hashCode),
          );
          for (final problem in problems) {
            final options = _options(problem.question);
            if (options.length != 5 || options.toSet().length != 5) {
              hits.add('[$type] 보기 중복: ${problem.question}');
            }
            if (DerivativeTextTidy.hasLargeDenominator(problem.question)) {
              hits.add('[$type] 큰 분모: ${problem.question}');
            }
            for (final rule in forbidden.entries) {
              if (rule.value.hasMatch(problem.question)) {
                hits.add('[$type] ${rule.key}: ${problem.question}');
              }
            }
          }
        }
      }
      expect(hits, isEmpty, reason: hits.take(5).join('\n'));
    });

    test('모든 유형이 여러 시드에서 빈 유형 없이 생성된다', () {
      for (final levelId in DerivativePractice.handles) {
        for (final type in DerivativePractice.typesFor(levelId)) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type.id,
            count: 10,
            random: Random(type.id.hashCode),
          );
          expect(problems, hasLength(10), reason: type.id);
        }
      }
    });
  });

  group('표기 정리기', () {
    test('부호·계수·괄호·조사를 정리한다', () {
      expect(DerivativeTextTidy.text('y=1x+−3'), 'y=x−3');
      expect(DerivativeTextTidy.text('f(x)=x²−(−2)x+0'), 'f(x)=x²+2x');
      expect(DerivativeTextTidy.text('(x−(3))²'), '(x−3)²');
      expect(DerivativeTextTidy.text('값 -4를 넣는다'), '값 −4를 넣는다');
      expect(DerivativeTextTidy.text('5−−2'), '5−(−2)');
      expect(DerivativeTextTidy.text('a=10와 b=3를'), 'a=10과 b=3을');
      expect(DerivativeTextTidy.text('(f∘g)(x)와 2(x)'), '(f∘g)(x)와 2x');
      expect(DerivativeTextTidy.text('+(5)/(2)x'), '+(5)/(2)x');
    });

    test('채움 보기를 정수 변형으로 바꾸고 못 바꾸면 버린다', () {
      expect(
        DerivativeTextTidy.fillOptions(['2', '1', '0', '3', '해당 없음 1']),
        ['2', '1', '0', '3', '4'],
      );
      expect(
        DerivativeTextTidy.fillOptions(['가', '나', '다', '라', '해당 없음 1']),
        isNull,
      );
    });
  });
}

List<String> _options(String question) {
  final pattern = RegExp(r'^\d+\.\s*(.+)$');
  return [
    for (final line in question.split('\n'))
      if (pattern.firstMatch(line) case final match?) match.group(1)!,
  ];
}
