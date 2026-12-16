import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Current UFT-12 lesson and seven bank items render to shared PDF', () async {
    const path = 'assets/social/electives_2022/UFT-12';
    final concept = convertSocialConceptTxt(
      await File('$path.txt').readAsString(),
      knownUnitIds: const {'UFT-12'},
      assetExists: (name) => File(name).existsSync(),
    );
    expect(concept.ok, isTrue, reason: concept.issues.join('\n'));
    final plan = ElemConceptMarkdown.parseDocument(concept.converted).single.plan!;
    expect(plan.unitId, 'UFT-12');
    expect(plan.steps, hasLength(8));
    final bank = parsePracticeTxt(
      await File('$path.practice.txt').readAsString(), expectedUnit: plan.unitId,
      unitPattern: RegExp(r'^UFT-\d{2}$'),
    );

    ProblemMaterial source(String id) {
      final item = bank.sources[id]!;
      expect(item.body, hasLength(1));
      return MaterialPassage([('', item.body.single)], title: item.title);
    }

    WorksheetProblem statement(String id) {
      final s = bank.statements[id]!;
      final materialId = s.sourceId;
      return WorksheetProblem(
        kind: materialId == null
            ? WorksheetProblemKind.conceptCheck
            : WorksheetProblemKind.practice,
        stem: '${s.text}. 옳으면 O, 틀리면 X를 고르시오.',
        choices: const ['O', 'X'],
        answerIndex: s.truth ? 0 : 1,
        explanation: [
          s.explanation,
          if (s.correction != null) '바른 표현: ${s.correction}',
        ],
        materials: materialId == null ? [] : [source(materialId)],
        groupId: materialId,
        groupLead: '다음 자료를 읽고 물음에 답하시오.',
        dedupeKey: '${plan.unitId}-$id',
      );
    }

    WorksheetProblem choice(String id) {
      final q = bank.questions.singleWhere((q) => q.id == id);
      final materialId = q.sourceId!;
      return WorksheetProblem(
        kind: WorksheetProblemKind.practice,
        stem: q.prompt,
        choices: q.options,
        answerIndex: q.answerIndex,
        explanation: [q.explanation],
        materials: [source(materialId)],
        groupId: materialId,
        groupLead: '다음 자료를 읽고 물음에 답하시오.',
        dedupeKey: '${plan.unitId}-$id',
      );
    }

    final checks = [statement('X03'), statement('X08')];
    final practice = [
      statement('E02'),
      for (final id in ['R01', 'R02', 'F01', 'F02']) choice(id),
    ];
    final items = [...checks, ...practice];
    expect(items.map((q) => q.answerIndex), [0, 1, 1, 2, 3, 0, 1]);
    expect(items.map((q) => q.dedupeKey).toSet(), hasLength(7));

    final blocks = <ConceptBlock>[
      const ConceptHeading('공공성은 누구의 이용 기회를 살피는 걸까요?'),
      ConceptParagraph(plan.steps[2].beats.first.speech),
      const ConceptTable([
        ['참여 과정', '확인할 것'],
        ['제안', '누가 어떤 방식으로 의견을 낼 수 있나요?'],
        ['결정', '예산과 선정 기준이 공개되었나요?'],
        ['확인', '설치 뒤 이용 기회가 실제로 넓어졌나요?'],
      ], caption: '앱 개념: 광장 계획의 시민 참여'),
      const ConceptHeading('유형 익히기: 비용과 목표를 따로 확인해요'),
      const ConceptParagraph('연습용 가상 마을: 예산은 8점이에요. 낮은 경사로는 5점, 휴식 의자는 2점, 조형물은 4점이에요. 우선 목표는 이동이 어려운 주민도 입장하고 쉴 수 있게 하는 것이에요.'),
      const ConceptDialogue([
        (DialogueSpeaker.student, '비용이 제일 적은 시설만 고르면 되나요?'),
        (DialogueSpeaker.horong, '예산은 넘지 말아야 할 한도예요. 그 안에서 주민이 정한 목표를 충족하는지도 따로 살펴요.'),
        (DialogueSpeaker.horong, '경사로와 의자는 7점으로 예산 안에 들어요. 경사로는 입장, 의자는 휴식이라는 두 목표에 각각 도움이 돼요.'),
      ]),
      const ConceptHeading('유형 익히기: 조사 결과가 누구를 대표하는지 살펴요', level: 2),
      const ConceptParagraph('서면으로 답한 20명 중 12명이 찬성했다면 응답자 중 찬성 비율은 60%예요. 전체 주민의 찬성률을 말하려면 누가 응답에서 빠졌는지부터 확인해야 해요.'),
      const ConceptKeyBox([
        '계획에 이름을 올린 것과 결정된 것은 달라요.',
        '비용과 목표를 모두 점검하고, 설치 뒤에는 실제 이용 결과를 확인해요.',
        '응답자 중 비율을 주민 전체의 비율로 곧장 확대하지 않아요.',
      ], title: '마지막 정리'),
    ];
    final unit = WorksheetUnitSpec(
      id: plan.unitId,
      badge: plan.unitId,
      title: plan.title,
      subtitle: '공공성, 시민 참여, 자료에 근거한 판단을 함께 연습해요.',
      course: const WorksheetCourse(
        id: 'social/urban-future', label: '도시의 미래 탐구',
        gradeLabel: '고등', themeColor: 0xff285d58,
      ),
      summary: blocks,
      explanation: blocks,
      sources: [
        FixedProblemSource(kind: WorksheetProblemKind.conceptCheck, label: '개념 OX', problems: checks),
        FixedProblemSource(kind: WorksheetProblemKind.practice, label: '자료 해석과 실전', problems: practice),
      ],
    );
    MaterialImage? banner;
    final bannerPath = Platform.environment['WORKSHEET_BANNER_FILE'];
    if (bannerPath != null && bannerPath.isNotEmpty) {
      final codec = await ui.instantiateImageCodec(await File(bannerPath).readAsBytes());
      try {
        final frame = (await codec.getNextFrame()).image;
        try {
          final png = (await frame.toByteData(format: ui.ImageByteFormat.png))!;
          banner = MaterialImage(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
            frame.width,
            frame.height,
          );
        } finally {
          frame.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
    final req = WorksheetRequest(
      unit: unit,
      format: WorksheetFormat.pdf,
      docType: WorksheetDocType.explanation,
      counts: const {WorksheetProblemKind.conceptCheck: 2, WorksheetProblemKind.practice: 5},
      includeAnswers: true,
    );
    final bytes = await WorksheetExporter.render(
      req, problems: items, fonts: pdfFonts(), closingBanner: banner,
    );
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    final structure = latin1.decode(bytes);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(structure).length, greaterThanOrEqualTo(3));
    final dir = Directory('${Directory.systemTemp.path}/morpheus_worksheet_pilot_20261213');
    await dir.create(recursive: true);
    final out = File('${dir.path}/모페스쿨_사회_공용양식_견본.pdf');
    await out.writeAsBytes(bytes, flush: true);
    expect(await out.length(), bytes.length);
    print(out.path);
  });
}
