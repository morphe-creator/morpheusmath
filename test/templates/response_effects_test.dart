// 답변 대응 시각 효과: 도장 4종 · 흔들림 · 콤보 배지 · 소리 연결(앱 효과음 서비스).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/response/response.dart';

ResponseOutcome _o(ResponseVerdict v, ResponseMark? m, {int streak = 0}) => ResponseOutcome(
      verdict: v, mark: m, feedback: '', next: ResponseNext.proceed, tries: 0, streak: streak);

class _RecSound implements ResponseSound {
  final played = <ResponseVerdict>[];
  @override
  void play(ResponseOutcome outcome) => played.add(outcome.verdict);
}

void main() {
  testWidgets('정답 동그라미 · 세모 · 빗금 · 물음표 도장이 그려지고 콤보 배지는 3연속부터', (tester) async {
    for (final (v, m) in const [
      (ResponseVerdict.correct, ResponseMark.circle),
      (ResponseVerdict.correctAfterRetry, ResponseMark.triangle),
      (ResponseVerdict.wrong, ResponseMark.slash),
      (ResponseVerdict.dontKnow, ResponseMark.question),
    ]) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: ResponseFeedbackLayer(outcome: _o(v, m), attempt: 1, child: const SizedBox(width: 300, height: 200)),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('response-stamp-${m.name}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ResponseComboBadge(combo: 2))));
    expect(find.textContaining('연속 정답'), findsNothing);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ResponseComboBadge(combo: 5))));
    await tester.pumpAndSettle();
    expect(find.text('5연속 정답!'), findsOneWidget);
  });

  testWidgets('오답이면 살짝 흔들렸다가 제자리로 돌아온다', (tester) async {
    Widget build(int attempt) => MaterialApp(
          home: Scaffold(
            body: ResponseFeedbackLayer(
              outcome: _o(ResponseVerdict.wrong, ResponseMark.slash),
              attempt: attempt,
              child: const SizedBox(key: ValueKey('q'), width: 100, height: 50),
            ),
          ),
        );
    await tester.pumpWidget(build(1));
    final start = tester.getTopLeft(find.byKey(const ValueKey('q')));
    await tester.pumpWidget(build(2));
    await tester.pump(const Duration(milliseconds: 40));
    final mid = tester.getTopLeft(find.byKey(const ValueKey('q')));
    expect((mid.dx - start.dx).abs(), greaterThan(0));
    expect((mid.dx - start.dx).abs(), lessThanOrEqualTo(6.01));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const ValueKey('q'))), start);
  });

  test('소리 연결은 판정 종류만 넘긴다(재생 여부는 앱 효과음 설정이 정한다)', () {
    final s = _RecSound();
    s.play(_o(ResponseVerdict.correct, ResponseMark.circle));
    const SilentResponseSound().play(_o(ResponseVerdict.wrong, ResponseMark.slash));
    expect(s.played, [ResponseVerdict.correct]);
  });
}
