import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/services/korean_read_aloud_session.dart';

void main() {
  test('cancel before speech startup never reads the old question', () async {
    final calls = <String>[];
    final session = KoreanReadAloudSession(
      speak: (text, _) async => calls.add(text),
      stopAudio: () async => calls.add('stop'),
      onChanged: () {},
    );
    final old = session.play('old');
    session.stop();
    final fresh = session.play('new');
    await Future.wait([old, fresh]);
    expect(calls, ['stop', 'new']);
    expect(session.isReading, isFalse);
  });

  test(
    'late completion does not clear playback for the current card',
    () async {
      final old = Completer<void>();
      final fresh = Completer<void>();
      final guards = <bool Function()>[];
      final session = KoreanReadAloudSession(
        speak: (text, guard) {
          guards.add(guard);
          return (text == 'old' ? old : fresh).future;
        },
        stopAudio: () async {},
        onChanged: () {},
      );
      final oldPlay = session.play('old');
      await Future<void>.delayed(Duration.zero);
      session.stop();
      final newPlay = session.play('new');
      await Future<void>.delayed(Duration.zero);
      expect(guards[0](), isFalse);
      expect(guards[1](), isTrue);
      old.complete();
      await oldPlay;
      expect(session.isReading, isTrue);
      fresh.complete();
      await newPlay;
      expect(session.isReading, isFalse);
    },
  );

  test(
    'dispose invalidates pending speech without calling widget updates',
    () async {
      var changes = 0;
      var stops = 0;
      late bool Function() guard;
      final completion = Completer<void>();
      final session = KoreanReadAloudSession(
        speak: (_, current) {
          guard = current;
          return completion.future;
        },
        stopAudio: () async {
          stops++;
        },
        onChanged: () => changes++,
      );
      final play = session.play('문제 문장');
      await Future<void>.delayed(Duration.zero);
      expect(guard(), isTrue);
      session.dispose();
      expect(guard(), isFalse);
      completion.complete();
      await play;
      expect(stops, 1);
      expect(changes, 1);
      expect(session.isReading, isFalse);
    },
  );
}
