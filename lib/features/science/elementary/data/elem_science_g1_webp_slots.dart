import 'dart:ui';

/// Only approved, exact 1:1 WebP assets. Existing vector scenes are fallback
/// and unreviewed/missing slots remain unchanged.
const kElemSciG1WebpSlots = <String, String>{
  'g1-senses-s5': 'assets/images/science/elementary/g1/senses/g1-senses-s5-horongi-star.webp',
  's1-o4': 'assets/images/science/elementary/g1/senses/s1-o4-horongi-rainbow.webp',
};
const kElemSciG1WebpReady = <String>{'g1-senses-s5','s1-o4'};
String? elemSciG1WebpFor(String slotId) =>
    kElemSciG1WebpReady.contains(slotId) ? kElemSciG1WebpSlots[slotId] : null;

/// The hidden object must actually be baked into this exact illustration.
/// These bounds are normalized to the full image; no answer-revealing targets
/// for quizzes. Add future objects with a distinct name and checked rect.
const kElemSciG1HiddenObjects = <String, ({String asset, String name, Rect target})>{
  'g1-senses-s5': (
    asset: 'assets/images/science/elementary/g1/senses/g1-senses-s5-horongi-star.webp',
    name: '보라색 별',
    target: Rect.fromLTWH(.888,.884,.073,.074),
  ),
};
