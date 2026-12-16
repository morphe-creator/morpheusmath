import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_lab_model.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_lab_specs.dart';

void main() {
  test(
    '29 lab bindings match original TXT Step numbers and actual parsed titles',
    () {
      expect(informaticsLabSpecs.length, 29);
      expect(informaticsLabSpecs.values.map((s) => s.id).toSet().length, 29);
      expect(informaticsLabSpecs['INF-01'], isNull);
      for (final spec in informaticsLabSpecs.values) {
        final source = File(
          'docs/informatics_pilot/units/${spec.unitId}.txt',
        ).readAsStringSync();
        expect(source, contains('## Step ${spec.step} ${spec.stepTitle}'));
        final plan = parseInformaticsConcept(
          source,
          imageExists: (_) => true,
        ).lesson.plan!;
        expect(
          plan.steps.where((s) => s.title.trim() == spec.stepTitle),
          hasLength(1),
          reason: spec.id,
        );
      }
    },
  );

  test(
    'all finite input combinations produce bounded deterministic output',
    () {
      var checks = 0;
      for (final spec in informaticsLabSpecs.values) {
        void check(List<String> inputs) {
          if (inputs.length < spec.controls.length) {
            for (final option in spec.controls[inputs.length].skip(1)) {
              check([...inputs, option]);
            }
            return;
          }
          final log = runInformaticsLab(spec, inputs);
          expect(log, equals(runInformaticsLab(spec, inputs)), reason: spec.id);
          expect(log, isNotEmpty);
          expect(log.length, lessThan(25));
          checks++;
        }

        check([]);
        expect(
          () => runInformaticsLab(spec, ['지원하지 않는 입력']),
          throwsFormatException,
        );
      }
      expect(checks, 438);
    },
  );

  test(
    'INF-27 isolates equal accuracy, alert tradeoffs, and undefined recall',
    () {
      final spec = informaticsLabSpecs['INF-27']!;
      final cautious = runInformaticsLab(spec, ['정상 7 / 이상 3', '신중하게 경보']);
      final broad = runInformaticsLab(spec, ['정상 7 / 이상 3', '넉넉히 경보']);
      expect(
        cautious,
        containsAll([
          '정확도: 80%',
          '이상 재현율: 66.7%',
          '누락 5점·오탐 1점이면 오류 비용 6점',
          '누락 1점·오탐 4점이면 오류 비용 5점',
        ]),
      );
      expect(
        broad,
        containsAll([
          '정확도: 80%',
          '이상 재현율: 100%',
          '누락 5점·오탐 1점이면 오류 비용 2점',
          '누락 1점·오탐 4점이면 오류 비용 8점',
        ]),
      );
      expect(
        runInformaticsLab(spec, ['정상 10 / 이상 0', '넉넉히 경보']),
        contains('이상 재현율: 미정의 (실제 이상 없음)'),
      );
    },
  );

  test(
    'original worked examples reproduce their numerically verifiable outcomes',
    () {
      List<String> defaults(String id) {
        final spec = informaticsLabSpecs[id]!;
        return runInformaticsLab(spec, spec.initialInputs());
      }

      expect(defaults('INF-02').last, contains('조회 성공'));
      expect(
        defaults('INF-04'),
        containsAllInOrder([
          '23 lx → 켜짐',
          '28 lx → 켜짐',
          '34 lx → 켜짐',
          '36 lx → 꺼짐',
        ]),
      );
      expect(defaults('INF-05').last, contains('800비트'));
      expect(defaults('INF-06'), contains('반복 쌍: A3B2C4'));
      expect(defaults('INF-07'), contains('2칸 이동: ECV'));
      expect(defaults('INF-10').last, '평균 22.8점 · 중앙값 4.0점');
      expect(defaults('INF-13'), contains('회전 1: 1·3·2·4'));
      expect(defaults('INF-15').last, 'x의 새 값: 5 (int)');
      expect(defaults('INF-16').last, '출력: 2 3');
      expect(defaults('INF-17').last, '파일 상태: AB');
      expect(defaults('INF-18').last, '[1][0] = 3');
      expect(defaults('INF-19').last, '출력: 불합격');
      expect(defaults('INF-20').last, '종료: 4회 · 합 10');
      expect(defaults('INF-21').last, '최종 반환: 12 (출력 명령 없음)');
      expect(defaults('INF-22').last, '객체 #1 A: 100점 · 객체 #2 B: 60점');
      expect(defaults('INF-25').last, contains('교집합 ∅'));
      expect(defaults('INF-27'), containsAll(['정확도: 99%', '이상 재현율: 0%']));
      expect(
        defaults('INF-30').last,
        contains('실제 링크 방문·로그인·인증 정보 입력은 하지 않아요.'),
      );
    },
  );
}
