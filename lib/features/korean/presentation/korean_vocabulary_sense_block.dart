import '../data/korean_vocabulary_usage.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_sense_lessons.dart';

/// 뜻마다 풀이, 예문, 있을 때만 유의어를 보여 주고, 보충설명은 아래에 한 번 둔다.
class KoreanVocabularySenseBlock extends StatelessWidget {
  const KoreanVocabularySenseBlock({
    required this.lessons,
    required this.titleColor,
    required this.bodyColor,
    this.compact = false,
    this.hideLoneHeading = false,
    super.key,
  });

  final List<KoreanVocabularySenseLesson> lessons;
  final Color titleColor;
  final Color bodyColor;
  final bool compact;
  final bool hideLoneHeading;

  @override
  Widget build(BuildContext context) {
    if (lessons.isEmpty) return const SizedBox.shrink();
    final titleSize = compact ? 13.0 : 16.0;
    final bodySize = compact ? 13.0 : 16.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < lessons.length; index++) ...[
          if (index > 0) SizedBox(height: compact ? 12 : 16),
          if (!(hideLoneHeading && lessons.length == 1)) ...[
            Text(
              lessons.length == 1 ? '뜻' : '뜻 ${index + 1}',
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w800,
                fontSize: titleSize,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            lessons[index].gloss,
            style: TextStyle(
              color: bodyColor,
              fontSize: bodySize,
              height: 1.45,
            ),
          ),
          if (KoreanVocabularyUsage.visible(lessons[index].example)
              case final example?) ...[
            SizedBox(height: compact ? 8 : 12),
            Text(
              '예문',
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w800,
                fontSize: titleSize,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              example,
              style: TextStyle(
                color: bodyColor,
                fontSize: bodySize,
                height: 1.45,
              ),
            ),
          ],
          if ((lessons[index].synonym ?? '').trim().isNotEmpty) ...[
            SizedBox(height: compact ? 8 : 12),
            Text(
              '유의어',
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w800,
                fontSize: titleSize,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              lessons[index].synonym!.trim(),
              style: TextStyle(
                color: bodyColor,
                fontSize: bodySize,
                height: 1.45,
              ),
            ),
          ],
        ],
        ..._asideNotes(titleSize, bodySize),
      ],
    );
  }

  List<Widget> _asideNotes(double titleSize, double bodySize) {
    final notes = <String>[];
    for (final lesson in lessons) {
      final note = lesson.aside?.trim() ?? '';
      if (note.isNotEmpty && !notes.contains(note)) notes.add(note);
    }
    if (notes.isEmpty) return const <Widget>[];
    return [
      SizedBox(height: compact ? 12 : 16),
      Text(
        '보충설명',
        style: TextStyle(
          color: titleColor,
          fontWeight: FontWeight.w800,
          fontSize: titleSize,
        ),
      ),
      const SizedBox(height: 6),
      for (var index = 0; index < notes.length; index++) ...[
        if (index > 0) const SizedBox(height: 8),
        Text(
          notes[index],
          style: TextStyle(color: bodyColor, fontSize: bodySize, height: 1.45),
        ),
      ],
    ];
  }
}
