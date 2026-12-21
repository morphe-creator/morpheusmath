import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/templates/response/paper_tokens.dart';

import '../data/high_int_science_txt.dart';

const scienceMaterialTypeUnits = {'SCI2-11', 'SCI2-12'};
// Publish an individually reviewed unit here only after explicit approval.
const approvedScienceMaterialTypeUnits = <String>{};
const scienceMaterialTypeLabel = '유형별 정복하기';

typedef MaterialSource = ({
  String title,
  List<String> headings,
  List<List<String>> rows,
  String note,
  bool trend,
  bool foodWeb,
});
typedef MaterialStatement = ({String text, bool answer, String reason});
typedef MaterialGroup = ({
  String title,
  List<String> guide,
  MaterialSource source,
  List<MaterialStatement> ox,
});
typedef MaterialTypeRound = ({
  List<MaterialGroup> types,
  String finalStem,
  List<String> options,
  int correct,
  String explanation,
  MaterialSource finalSource,
});

class MaterialTypeLesson {
  const MaterialTypeLesson(this.rounds);
  final List<MaterialTypeRound> rounds;
  List<MaterialGroup> get types => rounds.first.types;
  String get finalStem => rounds.first.finalStem;
  List<String> get options => rounds.first.options;
  int get correct => rounds.first.correct;
  String get explanation => rounds.first.explanation;
  MaterialSource get finalSource => rounds.first.finalSource;
}

Future<MaterialTypeLesson> loadMaterialTypeLesson(
  AssetBundle bundle,
  String unit,
) async => parseMaterialTypeLesson(
  await bundle.loadString('$science2FinalDirectory${unit}_material_types.json'),
  unit,
);

MaterialTypeLesson parseMaterialTypeLesson(String raw, String unit) {
  Never invalid() => throw FormatException('자료 유형 원고가 올바르지 않아요: $unit');
  Map<String, dynamic> object(Object? v) =>
      v is Map<String, dynamic> ? v : invalid();
  String text(Object? v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : invalid();
  List<dynamic> list(Object? v) => v is List && v.isNotEmpty ? v : invalid();
  List<String> lines(Object? v) => list(v).map(text).toList(growable: false);
  MaterialSource source(Object? v) {
    final s = object(v);
    final columns = lines(s['columns']);
    final rows = list(s['rows']).map(lines).toList(growable: false);
    if (columns.length < 2 || rows.any((r) => r.length != columns.length))
      invalid();
    final trend = s['chart'] == true;
    if (trend &&
        (rows.length < 2 ||
            columns.length > 5 ||
            rows.any(
              (r) => r.skip(1).any((v) => double.tryParse(v)?.isFinite != true),
            )))
      invalid();
    return (
      title: text(s['title']),
      headings: columns,
      rows: rows,
      note: text(s['note']),
      trend: trend,
      foodWeb: s['kind'] == 'foodWeb',
    );
  }

  final root = object(jsonDecode(raw));
  if (root['unit'] != unit) invalid();

  final rounds = root['rounds'];
  if (rounds != null) {
    final entries = list(rounds);
    if (entries.length != 6) invalid();
    return MaterialTypeLesson(
      List.unmodifiable(
        entries.map((entry) {
          final v = object(entry);
          if (v.containsKey('rounds')) invalid();
          return parseMaterialTypeLesson(jsonEncode(v), unit).rounds.single;
        }),
      ),
    );
  }

  MaterialGroup group(Map<String, dynamic> entry) {
    final ox = list(entry['ox'])
        .map((value) {
          final v = object(value);
          final mark = v['answer'];
          if (mark != 'O' && mark != 'X') invalid();
          return (
            text: text(v['statement']),
            answer: mark == 'O',
            reason: text(v['explanation']),
          );
        })
        .toList(growable: false);
    final correctOx = ox.where((item) => item.answer).length;
    if (ox.length < 2 ||
        ox.length > 8 ||
        (correctOx * 2 - ox.length).abs() > 1 ||
        ox.map((item) => item.text).toSet().length != ox.length)
      invalid();
    return (
      title: text(entry['title']),
      guide: lines(entry['guide']),
      source: source(entry['stimulus']),
      ox: ox,
    );
  }

  final extra = root['additionalTypes'];
  final types = [
    group(root),
    if (extra != null)
      for (final entry in list(extra)) group(object(entry)),
  ];
  if (types.length > 5 ||
      types.map((type) => type.title).toSet().length != types.length)
    invalid();
  final finalItem = object(root['finalQuestion']);
  final options = lines(finalItem['options']);
  final key = finalItem['answerIndex'];
  if (options.length != 5 ||
      options.toSet().length != options.length ||
      key is! int ||
      key < 0 ||
      key >= options.length)
    invalid();
  return MaterialTypeLesson([
    (
      types: List.unmodifiable(types),
      finalStem: text(finalItem['stem']),
      options: options,
      correct: key,
      explanation: text(finalItem['explanation']),
      finalSource: source(finalItem['stimulus']),
    ),
  ]);
}

class ScienceMaterialTypeScreen extends StatefulWidget {
  const ScienceMaterialTypeScreen({required this.lesson, super.key});
  final MaterialTypeLesson lesson;

  @override
  State<ScienceMaterialTypeScreen> createState() => _ScienceMaterialTypeState();
}

class _ScienceMaterialTypeState extends State<ScienceMaterialTypeScreen> {
  var _round = 0;
  MaterialTypeRound get _lesson => widget.lesson.rounds[_round];
  var _type = 0;
  var _step = 0;
  final Map<(int, int), bool> _answers = {};
  int? _answer;
  bool get _done => _answer != null;
  MaterialGroup? get _current =>
      _type >= _lesson.types.length ? null : _lesson.types[_type];
  bool get _oxPage => _current != null && _step > 0;
  bool? get _picked => _answers[(_type, _step)];

  Widget _page() {
    final lesson = _lesson;
    final group = _current;
    if (_step == 0 && group != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xffeef5f7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xffc7dce4)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _MaterialGuideSpeaker(label: '호롱이와 자료 읽기'),
                  const SizedBox(height: 10),
                  for (final (index, text) in group.guide.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${index + 1}. $text'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => setState(() => _step = 1),
            child: const Text('자료 OX 시작'),
          ),
        ],
      );
    }
    if (group != null) {
      final item = group.ox[_step - 1];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('자료 OX $_step / ${group.ox.length}'),
          const SizedBox(height: 8),
          Text(
            item.text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final (label, value) in [
                ('O · 맞다', true),
                ('X · 아니다', false),
              ])
                OutlinedButton(
                  onPressed: _picked == null
                      ? () => setState(() => _answers[(_type, _step)] = value)
                      : null,
                  child: Text(label),
                ),
            ],
          ),
        ],
      );
    }
    final count = lesson.types.fold<int>(0, (n, group) => n + group.ox.length);
    final score = lesson.types.indexed.fold<int>(
      0,
      (n, entry) =>
          n +
          entry.$2.ox.indexed
              .where((p) => _answers[(entry.$1, p.$1 + 1)] == p.$2.answer)
              .length,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          lesson.finalStem,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        for (final (index, option) in lesson.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
              onPressed: _done ? null : () => setState(() => _answer = index),
              child: Text('${index + 1}. $option'),
            ),
          ),
        if (_done) ...[
          _feedback(
            _answer == lesson.correct,
            '정답 ${lesson.correct + 1}번. ${lesson.explanation}',
          ),
          const SizedBox(height: 10),
          Text('자료 OX $score / $count'),
          if (widget.lesson.rounds.length > 1)
            FilledButton(
              onPressed: () => setState(() {
                _round = (_round + 1) % widget.lesson.rounds.length;
                _type = 0;
                _step = 0;
                _answers.clear();
                _answer = null;
              }),
              child: const Text('다음 보기 묶음'),
            ),
          OutlinedButton(
            onPressed: () => setState(() {
              _type = 0;
              _step = 0;
              _answers.clear();
              _answer = null;
            }),
            child: const Text('자료부터 다시 보기'),
          ),
        ],
      ],
    );
  }

  Widget _interpretation() {
    final group = _current!;
    final item = group.ox[_step - 1];
    if (_picked == null) return const Text('근거 해석은 O 또는 X를 고른 뒤에 열려요.');
    final last = _step == group.ox.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _feedback(_picked == item.answer, item.reason),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => setState(() {
            if (last) {
              _type++;
              _step = 0;
            } else {
              _step++;
            }
          }),
          child: Text(
            !last
                ? '다음 OX'
                : _type + 1 < _lesson.types.length
                ? '다음 유형 분석'
                : '마지막 자료 분석',
          ),
        ),
      ],
    );
  }

  Widget _feedback(bool ok, String text) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: ok ? PaperTokens.correctBg : PaperTokens.wrongBg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MaterialGuideSpeaker(label: '호롱이의 근거 설명'),
        const SizedBox(height: 6),
        Text(
          '${ok ? '정답' : '다시 짚어봐요'} · $text',
          style: TextStyle(
            color: ok ? PaperTokens.correctInk : PaperTokens.wrongInk,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    final group = _current;
    final heading = group == null
        ? '최종 시험 문제'
        : '유형 분석 ${_type + 1} / ${lesson.types.length}${_oxPage ? ' · OX' : ''}';
    return Theme(
      data: PaperTheme.of(context),
      child: Scaffold(
        appBar: AppBar(title: const Text(scienceMaterialTypeLabel)),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, size) {
              final visual = _SourceCard(
                source: group?.source ?? lesson.finalSource,
              );
              final exercise = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(heading, style: Theme.of(context).textTheme.titleLarge),
                  if (widget.lesson.rounds.length > 1)
                    Text(
                      '보기 묶음 ${_round + 1} / ${widget.lesson.rounds.length}',
                    ),
                  const SizedBox(height: 6),
                  if (group != null)
                    Text(
                      group.title,
                      style: const TextStyle(color: PaperTokens.inkMuted),
                    ),
                  const SizedBox(height: 12),
                  _page(),
                ],
              );
              final wide =
                  size.maxWidth >= 720 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 22;
              final viewKey = ValueKey((_round, _type, _step));
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView(
                        key: ValueKey(('left', viewKey)),
                        padding: const EdgeInsets.all(16),
                        children: [_oxPage ? exercise : visual],
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: ListView(
                        key: ValueKey(('right', viewKey)),
                        padding: const EdgeInsets.all(16),
                        children: _oxPage
                            ? [
                                _interpretation(),
                                const SizedBox(height: 12),
                                visual,
                              ]
                            : [exercise],
                      ),
                    ),
                  ],
                );
              }

              return SingleChildScrollView(
                key: viewKey,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    visual,
                    const SizedBox(height: 14),
                    exercise,
                    if (_oxPage) ...[
                      const SizedBox(height: 12),
                      _interpretation(),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

const _seriesColors = [
  Color(0xFF235A99),
  Color(0xFF9B4329),
  Color(0xFF20675D),
  Color(0xFF653F77),
];

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source});
  final MaterialSource source;
  @override
  Widget build(BuildContext context) {
    final values = source.trend
        ? source.rows.map((r) => r.skip(1).map(double.parse).toList()).toList()
        : const <List<double>>[];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(source.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (source.trend) ...[
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (var i = 1; i < source.headings.length; i++)
                    Text(
                      '● ${source.headings[i]}',
                      style: TextStyle(
                        color: _seriesColors[i - 1],
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              Semantics(
                image: true,
                label: '선 그래프. 정확한 값은 아래 표에서 확인할 수 있어요.',
                child: SizedBox(
                  height: 124,
                  child: CustomPaint(painter: _TrendLines(values)),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text(source.rows.first.first)),
                  Flexible(
                    child: Text(
                      source.rows.last.first,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            if (source.foodWeb)
              Semantics(
                image: true,
                label: source.rows.map((r) => r.join(' ')).join('. '),
                child: const _FoodWebDiagram(),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: const WidgetStatePropertyAll(
                    PaperTokens.tableHeader,
                  ),
                  columnSpacing: 15,
                  horizontalMargin: 9,
                  columns: [
                    for (final h in source.headings)
                      DataColumn(
                        label: Text(
                          h,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                  rows: [
                    for (final row in source.rows)
                      DataRow(
                        cells: [for (final cell in row) DataCell(Text(cell))],
                      ),
                  ],
                ),
              ),
            if (source.trend)
              const Text('그림의 가로 위치는 표의 행 순서예요. 정확한 값은 표에서 확인하세요.'),
            const SizedBox(height: 8),
            Text(
              source.note,
              style: const TextStyle(color: PaperTokens.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendLines extends CustomPainter {
  const _TrendLines(this.rows);
  final List<List<double>> rows;
  @override
  void paint(Canvas canvas, Size size) {
    final numbers = rows.expand((r) => r);
    final bottom = math.min(0.0, numbers.reduce(math.min));
    final top = math.max(bottom + 1, numbers.reduce(math.max));
    final grid = Paint()..color = PaperTokens.border;
    const inset = 8.0;
    for (var y = 0; y <= 4; y++) {
      final pos = inset + (size.height - 2 * inset) * y / 4;
      canvas.drawLine(
        Offset(inset, pos),
        Offset(size.width - inset, pos),
        grid,
      );
      if (y == 0 || y == 4) {
        final value = top - (top - bottom) * y / 4;
        final label = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1),
            style: const TextStyle(color: PaperTokens.inkMuted, fontSize: 10),
          ),
        )..layout();
        label.paint(canvas, Offset(0, y == 0 ? 0 : size.height - 14));
      }
    }
    for (var s = 0; s < rows.first.length; s++) {
      final marks = <Offset>[
        for (var r = 0; r < rows.length; r++)
          Offset(
            26 + (size.width - 38) * r / (rows.length - 1),
            size.height -
                inset -
                (size.height - 2 * inset) *
                    (rows[r][s] - bottom) /
                    (top - bottom),
          ),
      ];
      final ink = Paint()
        ..color = _seriesColors[s]
        ..strokeWidth = 2;
      for (var i = 1; i < marks.length; i++) {
        canvas.drawLine(marks[i - 1], marks[i], ink);
      }
      for (final p in marks) {
        canvas.drawCircle(p, 3, ink);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLines oldDelegate) =>
      oldDelegate.rows != rows;
}

class _MaterialGuideSpeaker extends StatelessWidget {
  const _MaterialGuideSpeaker({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const CircleAvatar(
        radius: 17,
        backgroundColor: Color(0xffdbe8ee),
        foregroundImage: AssetImage(
          'assets/images/high_integrated_science/common/horong_avatar.webp',
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xff183744),
          ),
        ),
      ),
    ],
  );
}

class _FoodWebDiagram extends StatelessWidget {
  const _FoodWebDiagram();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('(가)', style: TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(
        height: 42,
        child: CustomPaint(painter: _FoodWebPainter(chain: true)),
      ),
      SizedBox(height: 9),
      Text('(나)', style: TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(height: 165, child: CustomPaint(painter: _FoodWebPainter())),
    ],
  );
}

class _FoodWebPainter extends CustomPainter {
  const _FoodWebPainter({this.chain = false});
  final bool chain;
  static const names = ['풀', '메뚜기', '개구리', '뱀', '매', '어치', '들쥐'];
  static const edges = [
    (0, 1),
    (1, 2),
    (2, 3),
    (0, 6),
    (1, 5),
    (6, 3),
    (5, 4),
    (3, 4),
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final coords = chain
        ? const [
            Offset(.12, .50),
            Offset(.37, .50),
            Offset(.63, .50),
            Offset(.88, .50),
          ]
        : const [
            Offset(.103, .50),
            Offset(.348, .67),
            Offset(.578, .42),
            Offset(.755, .17),
            Offset(.892, .61),
            Offset(.621, .86),
            Offset(.342, .13),
          ];
    final pts = coords
        .map((o) => Offset(o.dx * size.width, o.dy * size.height))
        .toList();
    final w = math.min(25.0, size.width * .087);
    const h = 13.0;
    final ink = Paint()
      ..color = const Color(0xff276457)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final (i, j) in (chain ? edges.take(3) : edges)) {
      final d = pts[j] - pts[i];
      final unit = d / d.distance;
      final room = math.min(
        w / math.max(unit.dx.abs(), .001),
        h / math.max(unit.dy.abs(), .001),
      );
      final from = pts[i] + unit * (room + 2);
      final tip = pts[j] - unit * (room + 2);
      if ((tip - from).dx * d.dx + (tip - from).dy * d.dy < 0) continue;
      canvas.drawLine(from, tip, ink);
      final n = Offset(-unit.dy, unit.dx);
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo((tip - unit * 7 + n * 3.5).dx, (tip - unit * 7 + n * 3.5).dy)
          ..lineTo((tip - unit * 7 - n * 3.5).dx, (tip - unit * 7 - n * 3.5).dy)
          ..close(),
        ink,
      );
    }
    for (var i = 0; i < pts.length; i++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: pts[i], width: w * 2, height: h * 2),
        const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = const Color(0xffe5f3ee));
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xff579285),
      );
      final t = TextPainter(
        text: TextSpan(
          text: names[i],
          style: TextStyle(
            color: const Color(0xff133d35),
            fontSize: math.min(13, w * .53),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: w * 2);
      t.paint(canvas, pts[i] - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_FoodWebPainter oldDelegate) => oldDelegate.chain != chain;
}
