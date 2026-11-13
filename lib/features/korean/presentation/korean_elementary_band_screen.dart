import 'package:flutter/material.dart';

import 'package:morpheusmath/features/korean_grammar/data/korean_elementary_word_export.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_curriculum.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_elementary_topic_screen.dart';

/// 별관의 초등 3~4학년 국어. 문법학습소 학년별에 두었던 주제다.
class KoreanElementaryBandScreen extends StatelessWidget {
  const KoreanElementaryBandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topics = KoreanElementaryGrammar.topicsFor(
      KoreanElementaryGradeBand.grade3to4,
    );
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('3~4학년 국어'),
        backgroundColor: const Color(0xFFEAF8FF),
        foregroundColor: const Color(0xFF12345B),
        elevation: 0,
        actions: const [KoreanElementaryGrammarWordSaveButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const Text(
            '맞춤법, 낱말, 문장을 하나씩 읽어 봐요.',
            style: TextStyle(
              color: Color(0xFF294966),
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          for (final topic in topics)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  key: ValueKey('annex-elementary-${topic.id}'),
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => KoreanElementaryTopicScreen(topic: topic),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF9ED7F2),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFF75D1F5),
                          child: Text(
                            '${topic.order}',
                            style: const TextStyle(
                              color: Color(0xFF12345B),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                koreanElementaryNodeCaption(topic),
                                style: const TextStyle(
                                  color: Color(0xFF12345B),
                                  fontWeight: FontWeight.w900,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                topic.subtitle,
                                style: const TextStyle(
                                  color: Color(0xFF294966),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFF287BC1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
