import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/calculus_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_limit_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  group('미적분 이론 dual — 전 레벨', () {
    test('극한 H-LIM-01~15', () {
      for (var i = 1; i <= 15; i++) {
        final id = 'H-LIM-${i.toString().padLeft(2, '0')}';
        expect(HighCalculusLimitTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighCalculusLimitTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        expect(HighCalculusLimitTheoryPages.headerTitle(id), isNotEmpty);
      }
    });

    test('연속 H-CONT-01~10', () {
      for (var i = 1; i <= 10; i++) {
        final id = 'H-CONT-${i.toString().padLeft(2, '0')}';
        expect(
          HighCalculusContinuityTheoryPages.hasTheory(id),
          isTrue,
          reason: id,
        );
        final pages = HighCalculusContinuityTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
      }
    });

    test('미분 기존 H-DER-01~18과 신규 H-DER-22·23', () {
      for (var i = 1; i <= 18; i++) {
        final id = 'H-DER-${i.toString().padLeft(2, '0')}';
        expect(
          HighCalculusDerivativeTheoryPages.hasTheory(id),
          isTrue,
          reason: id,
        );
        final pages = HighCalculusDerivativeTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          if ({
            'H-DER-01',
            'H-DER-02',
            'H-DER-03',
            'H-DER-17',
            'H-DER-18',
            'H-DER-04',
            'H-DER-05',
            'H-DER-06',
            'H-DER-07',
            'H-DER-08',
            'H-DER-09',
            'H-DER-10',
            'H-DER-16',
            'H-DER-11',
            'H-DER-12',
            'H-DER-13',
            'H-DER-14',
            'H-DER-15',
            'H-DER-19',
          }.contains(id)) {
            expect(
              TheoryChatPage.looksLike(p) || TheoryMcPage.looksLike(p),
              isTrue,
              reason: '$id page',
            );
            continue;
          }
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
      }

      for (final id in const ['H-DER-22', 'H-DER-23', 'H-DER-16', 'H-DER-11', 'H-DER-12', 'H-DER-13', 'H-DER-14', 'H-DER-15']) {
        expect(HighCalculusDerivativeTheoryPages.hasTheory(id), isTrue);
        final pages = HighCalculusDerivativeTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4));
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(
            TheoryChatPage.looksLike(p) || TheoryMcPage.looksLike(p),
            isTrue,
            reason: '$id page',
          );
        }
      }
    });

    test('미분 설명은 요점을 복사하지 않고 단원 원본의 대화체를 따른다', () {
      for (final n in [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12,
        13,
        14,
        15,
        16,
        17,
      ]) {
        final id = 'H-DER-${n.toString().padLeft(2, '0')}';
        if ({
          'H-DER-01',
          'H-DER-02',
          'H-DER-03',
          'H-DER-04',
          'H-DER-17',
          'H-DER-08',
          'H-DER-09',
          'H-DER-10',
        }.contains(id)) {
          continue;
        }
        final pages = HighCalculusDerivativeTheoryPages.pagesFor(id);
        var prosePages = 0;
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          final chat = TheoryChatPage.tryParse(p);
          if (chat != null) {
            final explanation = chat.turns
                .where(
                  (turn) =>
                      turn.kind != TheoryChatTurnKind.student &&
                      turn.kind != TheoryChatTurnKind.figure,
                )
                .map((turn) => turn.text)
                .join('\n');
            expect(explanation, isNotEmpty, reason: id);
            if (id == 'H-DER-07') {
              expect(
                RegExp(r'요[.?!]').hasMatch(explanation),
                isTrue,
                reason: '$id 설명은 Word 원본의 해요체를 따라야 함: $explanation',
              );
              prosePages++;
              continue;
            }
            expect(
              RegExp(
                r'(습니다|입니다|됩니다|합니다|해요|돼요|예요|거예요|보세요|하세요|ㅂ니다)',
              ).hasMatch(explanation),
              isFalse,
              reason: '$id 설명에 존댓말이 섞이면 안 됨: $explanation',
            );
            expect(
              RegExp(
                r'(이야|야[.?!,\n ]|해[.?!,\n ]|돼[.?!,\n ]|봐[.?!,\n ]|보자[.?!,\n ]|지[.?!,\n ]|아[.?!,\n ]|어[.?!,\n ]|가[.?!,\n ])',
              ).hasMatch(explanation),
              isTrue,
              reason: '$id 설명에 비존댓말 대화체가 있어야 함: $explanation',
            );
            prosePages++;
            continue;
          }
          final pane = DualPaneText.tryParse(p);
          expect(pane, isNotNull, reason: id);
          final right = pane!.right;
          if (id == 'H-DER-07') {
            expect(
              RegExp(r'요[.?!]').hasMatch(right),
              isTrue,
              reason: '$id 해설은 Word 원본의 해요체를 따라야 함: $right',
            );
            prosePages++;
            continue;
          }
          expect(
            RegExp(
              r'(습니다|입니다|됩니다|합니다|해요|돼요|예요|거예요|보세요|하세요|ㅂ니다)',
            ).hasMatch(right),
            isFalse,
            reason: '$id 설명에 존댓말이 섞이면 안 됨: $right',
          );
          expect(
            RegExp(
              r'(이야|야[.?!,\n ]|해[.?!,\n ]|돼[.?!,\n ]|봐[.?!,\n ]|보자[.?!,\n ]|지[.?!,\n ]|아[.?!,\n ]|어[.?!,\n ]|가[.?!,\n ])',
            ).hasMatch(right),
            isTrue,
            reason: '$id 설명에 비존댓말 대화체가 있어야 함: $right',
          );
          prosePages++;
        }
        expect(prosePages, greaterThanOrEqualTo(4), reason: id);
      }
    });

    test('극한 설명은 존댓말 없이 비격식 대화체로', () {
      final honorific = RegExp(
        r'(습니다|입니다|됩니다|합니다|해요|돼요|예요|이에요|거예요|보세요|하세요|ㅂ니다)',
      );
      final informal = RegExp(
        r'(이야|야[.?!,\n ]|해[.?!,\n ]|돼[.?!,\n ]|봐[.?!,\n ]|어[.?!,\n ]|아[.?!,\n ]|지[.?!,\n ])',
      );
      for (var n = 1; n <= 15; n++) {
        final id = 'H-LIM-${n.toString().padLeft(2, '0')}';
        var informalPages = 0;
        for (final page in HighCalculusLimitTheoryPages.pagesFor(id)) {
          if (page.startsWith('__DIAGRAM:')) continue;
          final pane = DualPaneText.tryParse(page);
          expect(pane, isNotNull, reason: id);
          final right = pane!.right;
          expect(
            honorific.hasMatch(right),
            isFalse,
            reason: '$id 설명에 존댓말이 섞이면 안 됨: $right',
          );
          if (informal.hasMatch(right)) informalPages++;
        }
        expect(informalPages, greaterThan(0), reason: '$id 비격식 대화체 설명 없음');
      }
    });

    test('적분 H-INT-01~12', () {
      for (var i = 1; i <= 12; i++) {
        final id = 'H-INT-${i.toString().padLeft(2, '0')}';
        expect(
          HighCalculusIntegralTheoryPages.hasTheory(id),
          isTrue,
          reason: id,
        );
        final pages = HighCalculusIntegralTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          // 신판 Word(적분 26단원)로 이식한 단원은 대화형·개념문제 페이지다.
          if (IntegralTheoryP1.handles(id)) {
            expect(
              TheoryChatPage.looksLike(p) || TheoryMcPage.looksLike(p),
              isTrue,
              reason: '$id page',
            );
            continue;
          }
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
      }
    });

    test('레벨 목록과 theory 대응', () {
      for (final level in highCalculusSkillLevels) {
        if (!level.implemented) continue;
        final id = level.id;
        final has =
            HighCalculusLimitTheoryPages.hasTheory(id) ||
            HighCalculusContinuityTheoryPages.hasTheory(id) ||
            HighCalculusDerivativeTheoryPages.hasTheory(id) ||
            HighCalculusIntegralTheoryPages.hasTheory(id);
        expect(has, isTrue, reason: id);
      }
    });

    test('극한 다이어그램 마커 유지', () {
      final lim01 = HighCalculusLimitTheoryPages.pagesFor('H-LIM-01');
      expect(lim01.any((p) => p.contains('__DIAGRAM:')), isTrue);
      final lim10 = HighCalculusLimitTheoryPages.pagesFor('H-LIM-10');
      expect(lim10.any((p) => p.contains('__DIAGRAM:')), isTrue);
    });

    List<String> pagesOf(String id) {
      if (HighCalculusLimitTheoryPages.hasTheory(id)) {
        return HighCalculusLimitTheoryPages.pagesFor(id);
      }
      if (HighCalculusContinuityTheoryPages.hasTheory(id)) {
        return HighCalculusContinuityTheoryPages.pagesFor(id);
      }
      if (HighCalculusDerivativeTheoryPages.hasTheory(id)) {
        return HighCalculusDerivativeTheoryPages.pagesFor(id);
      }
      return HighCalculusIntegralTheoryPages.pagesFor(id);
    }

    test('CONT·DER·INT 핵심 단원에 그래프 마커', () {
      final ids = <String>[
        for (var i = 1; i <= 15; i++) 'H-LIM-${i.toString().padLeft(2, '0')}',
        for (var i = 1; i <= 10; i++) 'H-CONT-${i.toString().padLeft(2, '0')}',
        for (var i = 5; i <= 12; i++) 'H-DER-${i.toString().padLeft(2, '0')}',
        for (var i = 4; i <= 11; i++) 'H-INT-${i.toString().padLeft(2, '0')}',
      ];
      for (final id in ids) {
        if (IntegralTheoryP1.handles(id)) continue;
        // 신판 21단원 몫의 미분법 Word에는 그래프 자료가 없고,
        // 공식 유도·정의역·약분 범위만 다룬다.
        if (id == 'H-DER-06') continue;
        final pages = pagesOf(id);
        expect(pages.any((p) => p.contains('__DIAGRAM:')), isTrue, reason: id);
      }
    });

    test('평균값 정리 이후 미분 그래프 마커가 실제 도형으로 연결', () {
      for (final n in [10, 11, 12, 13, 14, 15, 16, 17]) {
        final id = 'H-DER-${n.toString().padLeft(2, '0')}';
        final pages = HighCalculusDerivativeTheoryPages.pagesFor(id);
        final markers = <String>[];
        for (final page in pages) {
          markers.addAll(
            RegExp(
              r'__DIAGRAM:[^\s]+__',
            ).allMatches(page).map((m) => m.group(0)!),
          );
        }
        expect(markers, isNotEmpty, reason: id);
        for (final marker in markers.where((m) => m.contains('calc_'))) {
          expect(
            CalculusTheoryDiagrams.extrasFor(marker),
            isNotNull,
            reason: '$id $marker',
          );
        }
      }
      final motion = HighCalculusDerivativeTheoryPages.pagesFor(
        'H-DER-12',
      ).join('\n');
      for (final marker in const [
        'der16_motion_quantities',
        'der16_direction_change',
        'der16_speed_acceleration',
        'der16_displacement_distance',
      ]) {
        final token = '__DIAGRAM:${marker}__';
        expect(motion, contains(token));
        expect(CalculusTheoryDiagrams.extrasFor(token), isNotNull);
      }
    });

    test('미적분 개념정리: lim (x→ 괄호 표기 없이 lim_{} 사용', () {
      String bagOf(List<String> pages) => pages.join('\n');
      for (var i = 1; i <= 15; i++) {
        final id = 'H-LIM-${i.toString().padLeft(2, '0')}';
        final t = bagOf(HighCalculusLimitTheoryPages.pagesFor(id));
        expect(t.contains('lim ('), isFalse, reason: id);
        expect(t.contains('lim(x'), isFalse, reason: id);
      }
      for (var i = 1; i <= 10; i++) {
        final id = 'H-CONT-${i.toString().padLeft(2, '0')}';
        final t = bagOf(HighCalculusContinuityTheoryPages.pagesFor(id));
        expect(t.contains('lim ('), isFalse, reason: id);
      }
      for (var i = 1; i <= 17; i++) {
        final id = 'H-DER-${i.toString().padLeft(2, '0')}';
        final t = bagOf(HighCalculusDerivativeTheoryPages.pagesFor(id));
        expect(t.contains('lim ('), isFalse, reason: id);
      }
      final squeeze = bagOf(HighCalculusLimitTheoryPages.pagesFor('H-LIM-13'));
      expect(squeeze.contains('f(x)'), isTrue);
      expect(squeeze.contains('g(x)'), isTrue);
      expect(squeeze.contains('h(x)'), isTrue);
      expect(squeeze.contains('f≤g≤h'), isFalse);
    });

    test('미적분 문항: lim (x→ 괄호 표기 금지 · 샌드위치는 f(x)', () {
      final gen = HighCalculusProblemGenerator(random: null);
      final ids = <String>[
        for (var i = 1; i <= 15; i++) 'H-LIM-${i.toString().padLeft(2, '0')}',
        for (var i = 1; i <= 10; i++) 'H-CONT-${i.toString().padLeft(2, '0')}',
        for (var i = 1; i <= 17; i++) 'H-DER-${i.toString().padLeft(2, '0')}',
        for (var i = 1; i <= 12; i++) 'H-INT-${i.toString().padLeft(2, '0')}',
      ];
      for (final id in ids) {
        final ps = gen.generate(id, 8);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          final blob = '${p.question}\n${p.explanation}';
          expect(blob.contains('lim ('), isFalse, reason: '$id ${p.question}');
        }
      }
      final squeeze = gen.generate('H-LIM-13', 24);
      var hasFxIneq = 0;
      for (final p in squeeze) {
        expect(p.question.contains('f≤g≤h'), isFalse, reason: p.question);
        if (p.question.contains('f(x)') && p.question.contains('g(x)')) {
          hasFxIneq++;
        }
      }
      expect(hasFxIneq, greaterThan(0));
    });

    test('H-LIM-01 개념예제·마무리예제 구조', () {
      final pages = HighCalculusLimitTheoryPages.pagesFor('H-LIM-01');
      final mcs = [
        for (final p in pages)
          if (TheoryMcPage.looksLike(p)) TheoryMcPage.tryParse(p),
      ].whereType<TheoryMcPage>().toList();
      expect(mcs.where((m) => m.badge == '개념예제').length, 4);
      expect(mcs.where((m) => m.badge.startsWith('마무리예제')).length, 6);
      final conceptIdx = [
        for (final m in mcs)
          if (m.badge == '개념예제') m.correctIndex,
      ];
      expect(conceptIdx.toSet().length, greaterThan(1));
      expect(mcs.any((m) => m.stem.contains('연속인 점')), isFalse);
      expect(
        mcs.any(
          (m) =>
              m.options.any((o) => o.contains('분자 a') && o.contains('(x−p)')),
        ),
        isTrue,
      );
      expect(
        mcs.any(
          (m) => m.stem.contains('−2/(x−1)') || m.stem.contains('-2/(x−1)'),
        ),
        isTrue,
      );
      // 【유형별 예제】는 연산 문제와 같은 5지선다라 4지 검사에서 뺀다.
      for (final m in mcs.where((m) => !m.badge.startsWith('유형별 예제'))) {
        expect(m.options.length, 4);
        expect(m.correctIndex, inInclusiveRange(0, 3));
        expect(m.stem.contains('lim ('), isFalse);
        expect(m.stem.contains('lim(x'), isFalse);
        expect(DualPaneText.tryParse(m.explanation), isNotNull);
      }
      expect(pages.any((p) => p.contains('__DIAGRAM:')), isTrue);
    });

    test('H-LIM-01 연습 20문항 고유 · DualPane 해설', () {
      final gen = HighCalculusProblemGenerator();
      final ps = gen.generate('H-LIM-01', 20);
      expect(ps.length, 20);
      final stems = ps.map((p) => p.question.split('\n1.').first).toSet();
      expect(stems.length, 20);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(p.question.contains('lim ('), isFalse);
      }
    });

    test('오른쪽 설명에서 다이어그램 토큰 분리', () {
      const raw =
          '그래프에서 x가 1로 다가가면 곡선이 높이 2로 모여.\n열린 원은 함숫값이 없어.\n\n__DIAGRAM:piece_hole__';
      final split = TheoryDiagramMarker.extract(raw);
      expect(split.marker, '__DIAGRAM:piece_hole__');
      expect(split.prose.contains('높이 2'), isTrue);
      expect(split.prose.contains('__DIAGRAM'), isFalse);
      expect(TheoryDiagramMarker.isSubstantialProse(split.prose), isTrue);
      expect(TheoryDiagramMarker.isSubstantialProse(''), isFalse);
    });
  });

  group('미적분 문제 생성 스모크', () {
    final gen = HighCalculusProblemGenerator();

    test('대표 레벨 생성', () {
      for (final id in [
        'H-LIM-01',
        'H-LIM-10',
        'H-CONT-01',
        'H-DER-01',
        'H-DER-04',
        'H-INT-01',
        'H-INT-05',
      ]) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(p.explanation.trim(), isNotEmpty, reason: id);
        }
      }
    });
  });
}
