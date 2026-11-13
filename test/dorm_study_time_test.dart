import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_study_copy.dart';

void main() {
  test('hour 10 uses day study asset, hour 22 uses night', () {
    expect(isDormStudyDay(DateTime(2026, 9, 3, 10)), isTrue);
    expect(
      dormStudyBgAsset(DateTime(2026, 9, 3, 10)),
      kDormStudyDayBg,
    );
    expect(isDormStudyDay(DateTime(2026, 9, 3, 22)), isFalse);
    expect(
      dormStudyBgAsset(DateTime(2026, 9, 3, 22)),
      kDormStudyNightBg,
    );
  });

  test('day window is [6, 19)', () {
    expect(isDormStudyDay(DateTime(2026, 9, 3, 5, 59)), isFalse);
    expect(isDormStudyDay(DateTime(2026, 9, 3, 6)), isTrue);
    expect(isDormStudyDay(DateTime(2026, 9, 3, 18, 59)), isTrue);
    expect(isDormStudyDay(DateTime(2026, 9, 3, 19)), isFalse);
  });

  test('speech lists non-empty for both characters both times', () {
    for (final mate in DormStudyMate.values) {
      for (final isDay in [true, false]) {
        final lines = dormStudyLinesFor(mate, isDay: isDay);
        expect(lines, isNotEmpty, reason: '$mate isDay=$isDay');
        expect(nextDormStudyLine(lines, 0), isNotEmpty);
        expect(nextDormStudyLine(lines, 0), lines.first);
        expect(nextDormStudyLine(lines, lines.length), lines.first);
        if (lines.length > 1) {
          expect(nextDormStudyLine(lines, 1), isNot(lines.first));
        }
      }
    }
  });
}
