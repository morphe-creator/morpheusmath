import 'dart:math';
import 'package:flutter/material.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

class ScienceUnitAssessment {
  const ScienceUnitAssessment({
    required this.title,
    required this.caption,
    required this.ox,
    required this.one,
    required this.two,
    this.keyPrefix = 'science-unit-mode',
    this.mixPracticeMaterials = false,
  });
  final String title, caption, keyPrefix;
  final List<AssessmentItem> ox, one, two;
  final bool mixPracticeMaterials;

  List<AssessmentItem> bank(AssessmentMode mode) => switch (mode) {
    AssessmentMode.ox => ox,
    AssessmentMode.practice1 => one,
    AssessmentMode.practice2 => two,
  };

  int sessionSize(AssessmentMode mode) => mode == AssessmentMode.ox ? 10 : 5;

  bool ready(AssessmentMode mode) {
    final items = bank(mode);
    if (mode == AssessmentMode.ox) {
      final yes = items.where((q) => q.isTrue).length;
      return yes >= 5 && items.length - yes >= 5;
    }
    return items.length >= sessionSize(mode);
  }

  List<AssessmentItem> select(AssessmentMode mode, [Random? random]) {
    if (!ready(mode)) return const [];
    final rng = random ?? Random();
    final items = bank(mode);
    if (mode == AssessmentMode.ox) {
      final yes = items.where((q) => q.isTrue).toList()..shuffle(rng);
      final no = items.where((q) => !q.isTrue).toList()..shuffle(rng);
      return [...yes.take(5), ...no.take(5)]..shuffle(rng);
    }
    if (mixPracticeMaterials && items.length >= 7) {
      final base = items.take(5).toList()..shuffle(rng);
      final transfer = items.skip(5).toList()..shuffle(rng);
      return [...base.take(3), ...transfer.take(2)];
    }
    return items.length == 5
        ? items
        : (items.toList()..shuffle(rng)).take(5).toList();
  }
}

class ScienceAssessmentMenu extends StatelessWidget {
  const ScienceAssessmentMenu({super.key, required this.assessment});
  final ScienceUnitAssessment assessment;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F1E7),
    appBar: AppBar(title: Text('${assessment.title} · 문제 연습')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            assessment.caption,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
          ),
          const SizedBox(height: 14),
          for (final mode in AssessmentMode.values)
            Card(
              child: ListTile(
                key: ValueKey('${assessment.keyPrefix}-${mode.name}'),
                enabled: assessment.ready(mode),
                leading: Icon(switch (mode) {
                  AssessmentMode.ox => Icons.fact_check_outlined,
                  AssessmentMode.practice1 => Icons.analytics_outlined,
                  AssessmentMode.practice2 => Icons.science_outlined,
                }),
                title: Text(
                  mode.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  assessment.ready(mode)
                      ? '${mode.purpose} · ${assessment.bank(mode).length}개 중 ${assessment.sessionSize(mode)}문항'
                      : '문항 준비 중',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: !assessment.ready(mode)
                    ? null
                    : () {
                        final selected = assessment.select(mode);
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => AssessmentScreen(
                              unit: assessment.title,
                              mode: mode,
                              items: List.unmodifiable(selected),
                            ),
                          ),
                        );
                      },
              ),
            ),
        ],
      ),
    ),
  );
}

class ScienceEvidenceCards extends StatelessWidget {
  const ScienceEvidenceCards({
    super.key,
    required this.title,
    required this.cards,
  });
  final String title;
  final List<(String, String)> cards;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      for (final (heading, body) in cards)
        Card(
          color: const Color(0xFFF5F1E7),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(body),
              ],
            ),
          ),
        ),
    ],
  );
}
