import 'dart:io';
import 'dart:convert';

import '../lib/templates/practice_txt/practice_txt.dart';

typedef Course = ({
  String label,
  String prefix,
  String dir,
  int count,
  bool science,
});

const specs = <Course>[
  (
    label: '지구시스템과학',
    prefix: 'ESYS22',
    dir: 'earth_system_science_2022',
    count: 15,
    science: true,
  ),
  (
    label: '전자기와 양자',
    prefix: 'EQ22',
    dir: 'eq22_preview',
    count: 17,
    science: true,
  ),
  (
    label: '물질과 에너지',
    prefix: 'ME22',
    dir: 'matter_energy_2022',
    count: 14,
    science: true,
  ),
  (
    label: '화학 반응의 세계',
    prefix: 'RW22',
    dir: 'reaction_world_2022',
    count: 14,
    science: true,
  ),
  (
    label: '세포와 물질대사',
    prefix: 'CM22',
    dir: 'cell_metabolism_2022',
    count: 18,
    science: true,
  ),
  (
    label: '생물의 유전',
    prefix: 'BG22',
    dir: 'biological_inheritance_2022',
    count: 17,
    science: true,
  ),
  (
    label: '세계시민과 지리',
    prefix: 'WCG',
    dir: 'electives_2022',
    count: 13,
    science: false,
  ),
  (
    label: '한국지리 탐구',
    prefix: 'KGT',
    dir: 'electives_2022',
    count: 15,
    science: false,
  ),
  (
    label: '도시의 미래 탐구',
    prefix: 'UFT',
    dir: 'electives_2022',
    count: 12,
    science: false,
  ),
  (
    label: '정치',
    prefix: 'POL',
    dir: 'electives_2022',
    count: 16,
    science: false,
  ),
  (
    label: '법과 사회',
    prefix: 'LAW',
    dir: 'electives_2022',
    count: 13,
    science: false,
  ),
  (
    label: '윤리와 사상',
    prefix: 'THT',
    dir: 'electives_2022',
    count: 17,
    science: false,
  ),
];

final _visual = RegExp(
  r'(?:위(?:의)?|아래(?:의)?|다음(?:의)?|제시된|왼쪽(?:의)?|오른쪽(?:의)?)\s*(?:그림|그래프|삽화|사진|지도|도형)|\[그림|\.webp|\.png|\.jpe?g|<img',
);
final _missingContext = RegExp(
  r'(?:위(?:의)?|아래(?:의)?|다음(?:의)?|이|제시된)\s*(?:표|자료|사료)|\b자료\s*[A-Z]\b|〈자료|<자료',
);
final _skipScope = RegExp(
  r'앞의\s*(?:문항|문제|자료|선택)|이전\s*(?:문항|문제|화면)|앞서\s*(?:읽|풀|살핀)|앱의\s*(?:화면|실험)|직접\s*(?:조작|누르)',
);
final _title = RegExp(r'^@title[ \t]+(.+)$', multiLine: true);
String dartStr(String s) => jsonEncode(s)
    .replaceAll(r'$', r'\$')
    .replaceAll('\u2028', r'\u2028')
    .replaceAll('\u2029', r'\u2029');

typedef Item = ({
  String id,
  String prompt,
  String source,
  List<String> options,
  int correct,
});
typedef Unit = ({
  String id,
  String course,
  String title,
  bool science,
  List<Item> items,
});

void main(List<String> args) {
  if (args.any((arg) => arg != '--check')) {
    stderr.writeln(
      'Usage: dart tool/generate_revised_duel_electives.dart [--check]',
    );
    exitCode = 2;
    return;
  }
  final check = args.contains('--check');
  final units = <Unit>[];
  var failed = false;
  for (final spec in specs) {
    final dir =
        'assets/' + (spec.science ? 'science' : 'social') + '/' + spec.dir;
    final images = Directory(dir)
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name.endsWith('.webp'))
        .toList();
    var count = 0, itemCount = 0;
    for (var n = 1; n <= spec.count; n++) {
      final unitId = spec.prefix + '-' + n.toString().padLeft(2, '0');
      final scope =
          (spec.science ? 'revised-science:' : 'rev-social:') + unitId;
      final conceptFile = File('$dir/$unitId.txt');
      final exerciseFile = File('$dir/$unitId.practice.txt');
      if (!conceptFile.existsSync() || !exerciseFile.existsSync()) {
        // Some existing course menus advertise staged placeholders. Never create
        // a duel zone for a unit without both actual learning assets.
        stderr.writeln('Missing learning assets: $unitId');
        failed = true;
        continue;
      }
      try {
        final title = _title
            .firstMatch(conceptFile.readAsStringSync())
            ?.group(1)
            ?.trim();
        if (title == null || title.isEmpty)
          throw const FormatException('missing @title');
        final bank = parsePracticeTxt(
          exerciseFile.readAsStringSync(),
          expectedUnit: unitId,
          unitPattern: RegExp('^' + RegExp.escape(unitId) + r'$'),
          imageExists: (s) => File(s).existsSync(),
        );
        final seen = <String>{};
        final items = <Item>[];
        String? sourceOf(String? id) {
          if (id == null) return '';
          final source = bank.sources[id];
          // Do not substitute a separate classroom graphic, chart or Venn
          // with a partial caption. Tables rendered here retain every cell.
          if (source == null ||
              source.image != null ||
              source.graph != null ||
              source.venn != null ||
              images.any((name) => name.startsWith(unitId + '_' + id + '_')))
            return null;
          final text = [
            source.title,
            if (source.speaker != null) source.speaker!,
            ...source.body,
            for (final (name, saying) in source.dialogue) '$name: $saying',
            for (final row in source.rows) row.join('  |  '),
          ].join('\n');
          return text.length <= 650 && !_visual.hasMatch(text) ? text : null;
        }

        void add(
          String qid,
          String prompt,
          String? source,
          List<String> options,
          int correct,
        ) {
          prompt = prompt.trim();
          if (source == null ||
              prompt.isEmpty ||
              prompt.length > 420 ||
              _visual.hasMatch(prompt) ||
              _skipScope.hasMatch(prompt) ||
              (_missingContext.hasMatch(prompt) && source.isEmpty) ||
              options.length < 2 ||
              options.length > 5 ||
              options.any((o) => o.trim().isEmpty || _visual.hasMatch(o)) ||
              options
                      .map((o) => o.replaceAll(RegExp(r'\s+'), ''))
                      .toSet()
                      .length !=
                  options.length ||
              correct < 0 ||
              correct >= options.length ||
              !seen.add((prompt + '|' + source).replaceAll(RegExp(r'\s+'), '')))
            return;
          items.add((
            id: '$unitId:$qid',
            prompt: prompt,
            source: source,
            options: options,
            correct: correct,
          ));
        }

        final usedStatements = {
          for (final q in bank.questions)
            for (final (_, id) in q.bogi) id,
        };
        for (final q in bank.questions) {
          final prompt = [
            q.prompt,
            if (q.bogi.isNotEmpty) '〈보기〉',
            for (final (label, id) in q.bogi)
              '$label. ' + bank.statements[id]!.text,
          ].join('\n');
          // If a referenced statement has a different source, its text alone
          // is not enough. A single shared source is retained only once.
          if (q.bogi.any((p) {
            final statement = bank.statements[p.$2]!;
            return statement.sourceId != null &&
                statement.sourceId != q.sourceId;
          }))
            continue;
          final source = sourceOf(q.sourceId);
          final correct = q.answerIndex;
          if (correct != null) {
            add(q.id, prompt, source, q.options, correct);
          } else if (q.answer == 'O' || q.answer == 'X') {
            add(q.id, '다음 문장의 옳고 그름을 판단하세요.\n' + prompt, source, const [
              'O',
              'X',
            ], q.answer == 'O' ? 0 : 1);
          }
        }
        for (final s in bank.statements.values) {
          if (usedStatements.contains(s.id) ||
              (s.stage != PracticeStage.ox &&
                  s.stage != PracticeStage.evidence))
            continue;
          final source = sourceOf(s.sourceId);
          if (source == '' && s.thinker != null && !s.text.contains(s.thinker!))
            continue;
          add(s.id, '다음 문장의 옳고 그름을 판단하세요.\n' + s.text, source, const [
            'O',
            'X',
          ], s.truth ? 0 : 1);
        }
        if (items.length < 10) {
          stderr.writeln(
            '$unitId: only ${items.length} self-contained items; hidden in the app',
          );
          continue;
        }
        units.add((
          id: scope,
          course: spec.label,
          title: title,
          science: spec.science,
          items: items.take(24).toList(),
        ));
        count++;
        itemCount += items.length.clamp(0, 24);
      } catch (e) {
        stderr.writeln('$unitId: $e');
        failed = true;
      }
    }
    stdout.writeln(
      '${spec.label}: $count/${spec.count} units · $itemCount items',
    );
  }
  if (failed) {
    exitCode = 1;
    return;
  }
  // Share repeated passages/tables instead of embedding the same source
  // in every item that references it. Question order and IDs stay unchanged.
  final sharedSources = <String, int>{};
  for (final unit in units) {
    for (final item in unit.items) {
      if (item.source.isNotEmpty) {
        sharedSources.putIfAbsent(item.source, () => sharedSources.length);
      }
    }
  }
  final output = StringBuffer()
    ..writeln(
      '// Generated by tool/generate_revised_duel_electives.dart. Do not edit.',
    )
    ..writeln("import '../../domain/duel_models.dart';")
    ..writeln(
      "typedef RevisedDuelUnit = ({String course,String title,bool science,List<DuelQuestion> items});",
    )
    ..writeln();
  for (final source in sharedSources.entries) {
    output.writeln(
      'const _source${source.value} = ' + dartStr(source.key) + ';',
    );
  }
  output.writeln('const revisedDuelElectiveBank = <String, RevisedDuelUnit>{');
  for (final u in units) {
    output.writeln(
      '  ' +
          dartStr(u.id) +
          ': (course: ' +
          dartStr(u.course) +
          ', title: ' +
          dartStr(u.title) +
          ', science: ${u.science}, items: [',
    );
    for (final q in u.items) {
      output.writeln(
        '    DuelQuestion(id: ' +
            dartStr(q.id) +
            ', prompt: ' +
            dartStr(q.prompt) +
            ', sentence: ' +
            (q.source.isEmpty ? "''" : '_source${sharedSources[q.source]}') +
            ', options: [' +
            q.options.map(dartStr).join(', ') +
            '], correctIndex: ${q.correct}),',
      );
    }
    output.writeln('  ]),');
  }
  output.writeln('};');
  final file = File(
    'lib/features/duel/data/generated/revised_duel_electives.dart',
  );
  if (check) {
    if (!file.existsSync() ||
        file.readAsStringSync().replaceAll('\r\n', '\n') != output.toString()) {
      stderr.writeln('Generated duel bank is stale; rerun without --check.');
      exitCode = 1;
    }
  } else {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(output.toString());
  }
}
