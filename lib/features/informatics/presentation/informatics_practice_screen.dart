import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/informatics/data/informatics_progress.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_course.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

String informaticsStageTitle(InformaticsPracticeStage stage) => switch (stage) {
  InformaticsPracticeStage.ox => '개념 확인 OX',
  InformaticsPracticeStage.evidence => '자료해석',
  InformaticsPracticeStage.practicalOne => '실전 1 · 내신형',
  InformaticsPracticeStage.practicalTwo => '실전 2 · 새 자료 적용',
};

/// 정보 학습소 O/X · 자료해석 · 실전 1 · 실전 2.
/// 과학·사회와 같은 공용 [AssessmentScreen](두 번 터치 확정 · [보기 | 해설] 탭 ·
/// 글자 크기 단추)에 정보 문항을 옮겨 그린다.
class InformaticsPracticeScreen extends StatelessWidget {
  const InformaticsPracticeScreen({
    super.key,
    required this.practice,
    required this.stage,
    this.course = InformaticsCourse.information,
    this.onSubmitted,
  });

  final InformaticsPractice practice;
  final InformaticsPracticeStage stage;
  final InformaticsCourse course;
  final Future<String?> Function(InformaticsScore)? onSubmitted;

  /// 정보 문항 → 공용 문항. O/X의 구절은 문장 속 순서대로 놓는다.
  static AssessmentItem itemOf(
    InformaticsPractice practice,
    InformaticsQuestion q,
  ) {
    final source = practice.sources[q.sourceId];
    final material = source == null
        ? null
        : (BuildContext _) => InformaticsSourceCard(source: source);
    if (q.stage == InformaticsPracticeStage.ox) {
      final order = List<int>.generate(q.options.length, (i) => i)
        ..sort(
          (a, b) => q.prompt
              .indexOf(q.options[a])
              .compareTo(q.prompt.indexOf(q.options[b])),
        );
      final isTrue = q.answer == 'O';
      final error = q.errorClause == null
          ? null
          : order.indexOf(q.errorClause! - 1);
      return AssessmentItem(
        id: q.id,
        prompt: q.prompt,
        explanation: q.explanation,
        falseClause: isTrue ? null : (error ?? -1),
        correction: q.correction,
        phraseChoices: [for (final i in order) q.options[i]],
        falsePhrase: isTrue || error == null || error < 0 ? null : error,
        material: material,
      );
    }
    return AssessmentItem(
      id: q.id,
      prompt: q.prompt,
      explanation: q.explanation,
      options: q.options,
      correctOption: int.parse(q.answer) - 1,
      material: material,
      wideMaterial:
          source != null && (source.rows.isNotEmpty || source.graph != null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [for (final q in practice.pool(stage)) itemOf(practice, q)];
    final submit = onSubmitted;
    return AssessmentScreen(
      unit: '${course.heading} · ${practice.unitId}',
      heading: informaticsStageTitle(stage),
      mode: switch (stage) {
        InformaticsPracticeStage.ox => AssessmentMode.ox,
        InformaticsPracticeStage.evidence ||
        InformaticsPracticeStage.practicalOne => AssessmentMode.practice1,
        InformaticsPracticeStage.practicalTwo => AssessmentMode.practice2,
      },
      items: items,
      subjectAccent: PaperTokens.informaticsAccent,
      subjectBadge: course.label,
      wrongNoteSubject: course.worksheetId,
      exitLabel: '정보교실로 돌아가기',
      onSubmitted: submit == null
          ? null
          : (correct, total) => submit((correct: correct, total: total)),
    );
  }
}

class InformaticsSourceCard extends StatelessWidget {
  const InformaticsSourceCard({super.key, required this.source});

  final InformaticsSource source;

  static const _body = TextStyle(
    color: PaperTokens.ink,
    fontSize: 16,
    height: 1.5,
  );

  @override
  Widget build(BuildContext context) {
    final rows = source.rows;
    return Card(
      key: ValueKey('informatics-source-${source.id}'),
      color: PaperTokens.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: PaperTokens.border),
      ),
      child: DefaultTextStyle.merge(
        style: _body,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                source.title,
                key: ValueKey('informatics-source-title-${source.id}'),
                style: const TextStyle(
                  color: PaperTokens.ink,
                  fontSize: 17,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                ),
              ),
              for (final line in source.body)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(line, style: _body),
                ),
              if (source.image case final image?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Image.asset(
                    image,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Text('이미지를 열지 못했어요.', style: _body),
                  ),
                ),
              if (source.graph == '막대') ...[
                const SizedBox(height: 10),
                _BarChart(
                  key: ValueKey('informatics-chart-${source.id}'),
                  rows: rows,
                ),
              ],
              if (rows.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    key: ValueKey('informatics-table-${source.id}'),
                    horizontalMargin: 10,
                    columnSpacing: 18,
                    headingRowColor: const WidgetStatePropertyAll(
                      PaperTokens.tableHeader,
                    ),
                    headingTextStyle: const TextStyle(
                      color: PaperTokens.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                    dataTextStyle: const TextStyle(
                      color: PaperTokens.ink,
                      fontSize: 15,
                    ),
                    border: TableBorder.all(
                      color: PaperTokens.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    columns: [
                      for (final header in rows.first)
                        DataColumn(label: Text(header)),
                    ],
                    rows: [
                      for (final row in rows.skip(1))
                        DataRow(
                          cells: [
                            for (final value in row) DataCell(Text(value)),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({super.key, required this.rows});

  final List<List<String>> rows;

  static const _label = TextStyle(
    color: PaperTokens.ink,
    fontSize: 15,
    height: 1.35,
  );

  @override
  Widget build(BuildContext context) {
    final values = rows
        .skip(1)
        .map((r) => double.parse(r[1]))
        .toList(growable: false);
    final min = values.fold<double>(0, math.min);
    final max = values.fold<double>(0, math.max);
    final range = max - min;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '막대그래프 · ${rows.first[1]}',
          style: _label.copyWith(fontWeight: FontWeight.w800),
        ),
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${rows[i + 1][0]} · ${rows[i + 1][1]}', style: _label),
                const SizedBox(height: 2),
                SizedBox(
                  height: 10,
                  child: LayoutBuilder(
                    builder: (_, box) {
                      final width = box.maxWidth;
                      final zero = range == 0 ? 0.0 : (-min / range) * width;
                      final point = range == 0
                          ? 0.0
                          : ((values[i] - min) / range) * width;
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Stack(
                          children: [
                            const Positioned.fill(
                              child: ColoredBox(color: PaperTokens.divider),
                            ),
                            if (point != zero)
                              Positioned(
                                left: math.min(zero, point),
                                width: (point - zero).abs(),
                                top: 0,
                                bottom: 0,
                                child: const ColoredBox(
                                  color: PaperTokens.informaticsAccent,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
