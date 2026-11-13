import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 유의어·반의어 항목 — 탭 시 [onSpeak] 콜백
class SynAntEntryTile extends StatelessWidget {
  const SynAntEntryTile({
    super.key,
    required this.entry,
    required this.onSpeak,
    required this.textStyle,
    this.iconSize = 14,
    this.align = TextAlign.left,
  });

  final SynAntEntry entry;
  final ValueChanged<SynAntEntry> onSpeak;
  final TextStyle textStyle;
  final double iconSize;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSpeak(entry),
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Row(
            mainAxisAlignment: align == TextAlign.center
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                Icons.volume_up_outlined,
                size: iconSize,
                color: WordLibraryPalette.moon,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '${entry.en} — ${entry.ko}',
                  textAlign: align,
                  style: textStyle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 유의어·반의어 2열 레이아웃
class SynAntTwoColumn extends StatelessWidget {
  const SynAntTwoColumn({
    super.key,
    required this.synonyms,
    required this.antonyms,
    required this.onSpeak,
    required this.titleStyle,
    required this.itemStyle,
    this.sectionPrefix = '',
    this.iconSize = 14,
    this.titleSpacing = 4,
    this.columnSpacing = 10,
    this.itemSpacing = 2,
  });

  final List<SynAntEntry> synonyms;
  final List<SynAntEntry> antonyms;
  final ValueChanged<SynAntEntry> onSpeak;
  final TextStyle titleStyle;
  final TextStyle itemStyle;
  final String sectionPrefix;
  final double iconSize;
  final double titleSpacing;
  final double columnSpacing;
  final double itemSpacing;

  @override
  Widget build(BuildContext context) {
    Widget column(String title, List<SynAntEntry> items) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$sectionPrefix$title', style: titleStyle),
          SizedBox(height: titleSpacing),
          if (items.isEmpty)
            Text('—', style: itemStyle)
          else
            for (final item in items) ...[
              SynAntEntryTile(
                entry: item,
                onSpeak: onSpeak,
                textStyle: itemStyle,
                iconSize: iconSize,
              ),
              SizedBox(height: itemSpacing),
            ],
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: column('유의어', synonyms)),
          SizedBox(width: columnSpacing),
          Expanded(child: column('반의어', antonyms)),
        ],
      ),
    );
  }
}