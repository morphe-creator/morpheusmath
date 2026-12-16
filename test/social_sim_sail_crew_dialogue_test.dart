import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_crew_dialogue.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_lodging.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Lisbon lodging and the six newly placed crew assets decode', () async {
    final paths = [
      sailLisbonLodgingArt,
      for (final role in ['navigator', 'sailor'])
        for (final rank in ['C', 'B', 'A']) sailCompanionPortrait(role, rank),
    ];
    for (final path in paths) {
      final data = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(data);
      try {
        final frame = await codec.getNextFrame();
        try {
          expect(
            frame.image.width > frame.image.height,
            path == sailLisbonLodgingArt,
          );
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
  });

  test('situational lines stay stable on rebuild and rotate by encounter', () {
    for (final cue in SailCrewCue.values) {
      final first = sailCrewBeat(cue, encounter: 0);
      expect(sailCrewBeat(cue, encounter: 0), first);
      expect(sailCompanions.any((c) => c.id == first.role), isTrue);
      expect(first.text, isNotEmpty);
      if (cue != SailCrewCue.townFirstVisit) {
        expect(sailCrewBeat(cue, encounter: 1).text, isNot(first.text));
      }
    }
    expect(sailCompanions.first.id, 'secretary');
    expect(sailCompanions.first.name, '바이올렛');
  });

  test(
    'both original Violet rank assets decode; B has no forced replacement',
    () async {
      for (final rank in ['C', 'A']) {
        final data = await File(sailVioletPortrait(rank)!).readAsBytes();
        final codec = await ui.instantiateImageCodec(data);
        try {
          final frame = await codec.getNextFrame();
          try {
            expect(frame.image.height, greaterThan(frame.image.width));
          } finally {
            frame.image.dispose();
          }
        } finally {
          codec.dispose();
        }
      }
      expect(sailVioletPortrait('B'), isNull);
    },
  );
}
