import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 학습 중 언제든 열어 보는 용어정리.
class GrammarGlossaryView extends StatelessWidget {
  const GrammarGlossaryView({super.key, required this.entries});

  final List<GrammarGlossaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Text(
        '이 단원에 따로 모아 둔 용어는 아직 없습니다.',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.75),
          fontSize: scaledFont(context, 14),
          height: 1.45,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in entries)
          Padding(
            padding: EdgeInsets.only(bottom: scaledSpacing(context, 12)),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(scaledSpacing(context, 10)),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF80DEEA).withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.term,
                    style: TextStyle(
                      color: const Color(0xFF80DEEA),
                      fontWeight: FontWeight.w800,
                      fontSize: scaledFont(context, 15),
                    ),
                  ),
                  SizedBox(height: scaledSpacing(context, 6)),
                  Text(
                    entry.definition,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.94),
                      fontSize: scaledFont(context, 14),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> showGrammarGlossarySheet(
  BuildContext context, {
  required List<GrammarGlossaryEntry> entries,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A2A3A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            scaledSpacing(context, 16),
            scaledSpacing(context, 12),
            scaledSpacing(context, 16),
            scaledSpacing(context, 20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    '용어정리',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: scaledFont(context, 17),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text(
                      '닫기',
                      style: TextStyle(color: Color(0xFF80DEEA)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: scaledSpacing(context, 8)),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
                ),
                child: SingleChildScrollView(
                  child: GrammarGlossaryView(entries: entries),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
