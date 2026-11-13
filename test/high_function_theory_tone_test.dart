import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 고등 함수 이론 페이지 본문과 개념예제 해설은 반말로 쓴다.
/// 개념예제의 발문·보기는 문제 문장이라 검사하지 않는다.
/// 유리식·유리함수 단원은 high_rational_theory_pages.dart가 만들어서 여기서 뺀다.
/// 좌우 대화형으로 개정된 단원(H-FN-12)은 반말 검사에서 빼고, M-ABS-01과 함께 해요체 검사를 따로 한다.
/// 해요체 기준: 선생님 말·해설 = ~예요/~해요(합쇼체·반말 아님), 학생 질문 = ~에요?/~요?,
/// 요점정리 상자 = 짧은 평서(~이다), 객관식 발문 = ~고르시오., OX 발문 = ~다.
const _revisedDialogueLevels = {'H-FN-12'};

void main() {
  final formal = RegExp(
    r'(습니다|입니다|합니다|됩니다|ㅂ니다|봅시다|합시다|해요|돼요|예요|이에요|세요|(?<!필|중)요[.!?])(?![가-힣])',
  );
  final haera = RegExp(r'[가-힣](한다|이다)\.');
  final quoted = RegExp(r'“[^”]*”|‘[^’]*’');
  final diagram = RegExp(r'__[A-Z_]+:[^\n]*?__');

  test('고등 함수 이론 페이지는 반말이다', () {
    final bad = <String>[];
    var checked = 0;
    for (var n = 1; n <= 51; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      if (!HighFunctionTheoryPages.hasTheory(id)) continue;
      if (_revisedDialogueLevels.contains(id)) continue;
      for (final raw in HighFunctionTheoryPages.pagesFor(id)) {
        if (raw.startsWith('__DIAGRAM:')) continue;
        String text;
        if (TheoryMcPage.looksLike(raw)) {
          final mc = TheoryMcPage.tryParse(raw);
          if (mc == null) continue;
          text = mc.explanation;
        } else {
          text = raw;
        }
        checked++;
        text = text.replaceAll(diagram, ' ').replaceAll(quoted, ' ');
        for (final re in [formal, haera]) {
          for (final m in re.allMatches(text)) {
            final s = (m.start - 24).clamp(0, text.length);
            bad.add('$id …${text.substring(s, m.end).replaceAll('\n', ' ')}');
          }
        }
      }
    }
    expect(checked, greaterThan(60));
    expect(bad, isEmpty, reason: bad.take(40).join('\n'));
  });

  test('H-FN-12·M-ABS-01 개념 대화는 해요체이다', () {
    // 합쇼체(습니다체)·청유 존댓말
    final hapsyo = RegExp(r'(습니다|입니다|합니다|됩니다|ㅂ니다|봅시다|합시다)(?![가-힣])');
    final quotedAny = RegExp(r'"[^"]*"|“[^”]*”|‘[^’]*’');
    String clean(String t) => t
        .replaceAll(diagram, ' ')
        .replaceAll('*', '')
        .replaceAll(quotedAny, ' ');
    // 한글로 끝나는 문장의 마지막 글자는 '요'여야 한다(수식으로 끝나는 문장은 건너뜀).
    List<String> badEndings(String text) {
      final out = <String>[];
      for (final sentence in clean(text).split(RegExp(r'(?<=[.?!])\s+|\n'))) {
        final m = RegExp(r'([가-힣])[.?!]$').firstMatch(sentence.trim());
        if (m == null) continue;
        if (m.group(1) == '요') continue;
        if (sentence.trim() == '네.') continue; // 짧은 맞장구
        if (sentence.trim().endsWith('연습!')) continue; // 「문제 시작」으로 연습!
        out.add(sentence.trim());
      }
      return out;
    }

    final suites = <String, List<String>>{
      'H-FN-12': HighFunctionTheoryPages.pagesFor('H-FN-12'),
      'M-ABS-01': MiddleNumberTheoryPages.pagesFor('M-ABS-01'),
    };
    final bad = <String>[];
    var teacherLines = 0;
    var studentLines = 0;
    var keyBoxes = 0;
    var mcStems = 0;
    var oxStems = 0;
    for (final e in suites.entries) {
      for (final raw in e.value) {
        if (TheoryChatPage.looksLike(raw)) {
          final chat = TheoryChatPage.tryParse(raw);
          if (chat == null) continue;
          for (final t in chat.turns) {
            switch (t.kind) {
              case TheoryChatTurnKind.teacher:
                teacherLines++;
                final text = t.text;
                if (hapsyo.hasMatch(clean(text))) {
                  bad.add('${e.key} 선생님 합쇼체 …$text');
                }
                for (final x in badEndings(text)) {
                  bad.add('${e.key} 선생님 문장끝 …$x');
                }
                if (!RegExp(r'요[.?!]').hasMatch(clean(text))) {
                  bad.add('${e.key} 선생님 해요체 없음 …$text');
                }
              case TheoryChatTurnKind.student:
                studentLines++;
                final text = t.text;
                if (hapsyo.hasMatch(clean(text))) {
                  bad.add('${e.key} 학생 합쇼체 …$text');
                }
                for (final x in badEndings(text)) {
                  bad.add('${e.key} 학생 문장끝 …$x');
                }
              case TheoryChatTurnKind.key:
                keyBoxes++;
                for (final line in t.text.split('\n')) {
                  final c = clean(line);
                  if (hapsyo.hasMatch(c) || RegExp(r'(?<!필|중)요[.!?]').hasMatch(c)) {
                    bad.add('${e.key} 요점정리 …$line');
                  }
                }
              case TheoryChatTurnKind.why:
              case TheoryChatTurnKind.figure:
                if (hapsyo.hasMatch(clean(t.text))) {
                  bad.add('${e.key} 설명 카드·그림 설명 합쇼체 …${t.text}');
                }
            }
          }
        } else if (TheoryMcPage.looksLike(raw)) {
          final mc = TheoryMcPage.tryParse(raw);
          if (mc == null) continue;
          if (hapsyo.hasMatch(clean(mc.explanation))) {
            bad.add('${e.key} 해설 합쇼체 …${mc.explanation}');
          }
          final stem = mc.stem.trim();
          if (mc.options.length == 2) {
            oxStems++;
            if (!stem.endsWith('다.')) bad.add('${e.key} OX 발문 …$stem');
          } else {
            mcStems++;
            if (!stem.endsWith('고르시오.')) bad.add('${e.key} 객관식 발문 …$stem');
          }
          if (hapsyo.hasMatch(stem) || RegExp(r'(?<!필|중)요[.!?]').hasMatch(stem)) {
            bad.add('${e.key} 발문 어투 …$stem');
          }
        }
      }
    }
    expect(teacherLines, greaterThan(30));
    expect(studentLines, greaterThan(30));
    expect(keyBoxes, greaterThan(20));
    expect(mcStems, greaterThan(15));
    expect(oxStems, greaterThan(5));
    expect(bad, isEmpty, reason: bad.take(40).join('\n'));
  });
}
