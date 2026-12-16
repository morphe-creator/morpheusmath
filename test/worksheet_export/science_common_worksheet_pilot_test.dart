import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'support.dart';

const _id = 'SCI2-14';
const _pilotIds = [
  'SCI2-14-OX-01',
  'SCI2-14-OX-02',
  'SCI2-14-D01',
  'SCI2-14-P1-02',
  'SCI2-14-P1-03',
  'SCI2-14-P2-01',
];

class _SourcePilotBundle extends CachingAssetBundle {
  static const _files = [
    '${science2FinalDirectory}SCI2-14.txt',
    '${science2FinalDirectory}SCI2-14_summary.txt',
    '${science2FinalDirectory}SCI2-14_summary.webp',
    '${science2FinalDirectory}SCI2-14_assessment.json',
    'assets/images/high_integrated_science/c2/unit04/his_c2u4_magnet.webp',
    'assets/science/eq22_preview/EQ22-05_C2_motor_generator.webp',
    'assets/science/high1/infographics/FG-IENR-05.webp',
  ];

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      for (final path in _files) {
        if (!File(path).existsSync()) throw StateError('Missing asset: $path');
      }
      return const StandardMessageCodec().encodeMessage({
        for (final path in _files)
          path: [
            {'asset': path},
          ],
      })!;
    }
    return ByteData.sublistView(await File(key).readAsBytes());
  }
}

List<ProblemMaterial> _typedMaterial(Map<String, dynamic> raw) {
  final stimulus = raw['stimulus'];
  if (stimulus == null) return const [];
  if (stimulus is! Map || stimulus['type'] != 'table') {
    throw FormatException('Unsupported pilot material: ${raw['id']}');
  }
  final caption = stimulus['note'] as String?;
  return [
    MaterialTable([
      (stimulus['columns'] as List).map((cell) => cell.toString()).toList(),
      for (final row in stimulus['rows'] as List)
        (row as List).map((cell) => cell.toString()).toList(),
    ], caption: caption),
  ];
}

Future<(WorksheetUnitSpec, List<WorksheetProblem>)> _buildPilot() async {
  final bundle = _SourcePilotBundle();
  final catalog = await loadScienceTxtCatalog(bundle);
  final plan = catalog.plans.singleWhere((lesson) => lesson.unitId == _id);
  final summary = await bundle.loadString(finalScienceSummaryPath(_id));
  final bank = await loadScience2Assessment(bundle, _id);
  final originals = <String, AssessmentItem>{
    for (final q in [
      ...bank.ox,
      ...bank.evidence,
      ...bank.first,
      ...bank.second,
    ])
      q.id: q,
  };
  final rawData =
      jsonDecode(
            await bundle.loadString(
              '$science2FinalDirectory${_id}_assessment.json',
            ),
          )
          as Map<String, dynamic>;
  final rawChoices = {
    for (final r in rawData['questions'] as List)
      (r as Map<String, dynamic>)['id'] as String: r,
  };
  final problems = <WorksheetProblem>[
    for (final id in _pilotIds) _toProblem(originals[id]!, rawChoices[id]),
  ];

  // This concept page condenses the approved lesson rather than adding
  // separate textbook content. The exact source summary is checked below.
  expect(summary, contains('전동기는 자기장 속 코일의 전류'));
  const overview = <ConceptBlock>[
    ConceptHeading('움직여서 전기를 얻을까, 전류를 흘려서 움직일까?'),
    ConceptDialogue([
      (DialogueSpeaker.student, '둘 다 자석과 코일이 보이는데, 같은 원리 아닌가요?'),
      (
        DialogueSpeaker.horong,
        '겉모양보다 먼저 넣어 준 에너지를 보세요. 축을 돌린 뒤 전압이 생기면 발전기, 코일에 전류를 보낸 뒤 축이 돌면 전동기예요.',
      ),
    ]),
    ConceptTable(
      [
        ['비교', '발전기', '전동기'],
        ['먼저 한 일', '축을 돌려 코일을 지나는 자기선속을 바꿈', '자기장 속 코일에 전류를 흘려 줌'],
        ['직접 일어난 일', '전자기 유도로 전압이 생김', '코일이 받은 자기력으로 축이 돎'],
        ['에너지 전환', '역학적 에너지 → 전기 에너지', '전기 에너지 → 역학적 에너지'],
      ],
      caption: '어떤 에너지를 먼저 공급했는지 비교하세요.',
      colFlex: [1, 3, 3],
    ),
    ConceptHeading('문제에서 확인할 순서', level: 2),
    ConceptBullets([
      '먼저 움직였는지, 먼저 전류를 흘렸는지 구분하세요.',
      '유도 현상이라면 자기선속이 변하는지 보세요. 같은 코일에서 같은 양이 더 짧은 시간에 변하면 유도 전압이 커져요.',
      '전류를 묻는 경우에는 회로가 닫혀 있는지까지 확인하세요. 열린 회로에도 유도 전압은 생길 수 있어요.',
    ]),
    ConceptKeyBox([
      '발전기: 선속 변화 → 유도 전압. 전동기: 전류가 받는 자기력 → 회전.',
      '같은 극이 같은 자리에서 접근하다가 반대로 멀어지면, 자기선속 변화 방향도 반대가 돼요.',
    ], title: '마지막 정리'),
  ];
  final unit = WorksheetUnitSpec(
    id: plan.unitId,
    badge: plan.unitId,
    title: plan.title,
    subtitle: '발전기와 전동기의 원리를 비교하고, 자기선속 변화와 회로 조건을 적용합니다.',
    course: const WorksheetCourse(
      id: 'science2',
      label: '통합과학2',
      gradeLabel: '고1',
      themeColor: 0xff23655c,
    ),
    summary: [overview[0], overview[2], overview[5]],
    explanation: overview,
    sources: [
      for (final kind in [
        WorksheetProblemKind.conceptCheck,
        WorksheetProblemKind.practice,
      ])
        FixedProblemSource(
          kind: kind,
          label: '통합과학2 $_id',
          problems: [
            for (final p in problems)
              if (p.kind == kind) p,
          ],
        ),
    ],
  );
  return (unit, problems);
}

WorksheetProblem _toProblem(AssessmentItem item, Map<String, dynamic>? raw) {
  final ox = raw == null;
  return WorksheetProblem(
    kind: ox
        ? WorksheetProblemKind.conceptCheck
        : WorksheetProblemKind.practice,
    stem: item.prompt,
    materials: ox ? const [] : _typedMaterial(raw),
    choices: ox ? const ['O', 'X'] : item.options,
    answerIndex: ox ? (item.isTrue ? 0 : 1) : item.correctOption,
    explanation: [item.explanation],
    sourceLabel: item.id,
    dedupeKey: item.id,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Current SCI2-14 pilot renders the common worksheet PDF', () async {
    final (unit, problems) = await _buildPilot();
    expect(problems.map((p) => p.dedupeKey), orderedEquals(_pilotIds));
    expect(problems.map((p) => p.choices.length), [2, 2, 5, 5, 5, 5]);
    expect(
      problems.every(
        (p) =>
            p.answerIndex != null &&
            p.answerIndex! >= 0 &&
            p.answerIndex! < p.choices.length &&
            p.explanation.single.isNotEmpty,
      ),
      isTrue,
    );
    final material = problems[4].materials.single as MaterialTable;
    expect(material.rows.first, ['장치', '먼저 공급한 것', '관찰한 결과']);
    expect(material.rows, hasLength(3));
    expect(problems[4].answerIndex, 1);
    final request = WorksheetRequest(
      unit: unit,
      format: WorksheetFormat.pdf,
      composition: WorksheetComposition.conceptAndProblems,
      docType: WorksheetDocType.explanation,
      counts: const {
        WorksheetProblemKind.conceptCheck: 2,
        WorksheetProblemKind.practice: 4,
      },
      includeAnswers: true,
    );
    final bytes = await WorksheetExporter.render(
      request,
      fonts: pdfFonts(),
      problems: problems,
    );
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    final rawPdf = latin1.decode(bytes);
    final pages = RegExp(r'/Type\s*/Page\b').allMatches(rawPdf).length;
    expect(pages, inInclusiveRange(3, 5));

    final dir = await Directory(
      '${Directory.systemTemp.path}/morpheus_worksheet_pilot_20261213',
    ).create(recursive: true);
    final output = await File(
      '${dir.path}/모페스쿨_과학_공용양식_견본.pdf',
    ).writeAsBytes(bytes, flush: true);
    // ignore: avoid_print
    print('SCIENCE_PILOT ${output.path} pages=$pages bytes=${bytes.length}');
  });
}
