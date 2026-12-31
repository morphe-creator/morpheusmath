import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';

import 'tech_home_recap_note.dart';
import 'package:morpheusmath/features/social/presentation/revised_classroom_result.dart';
import 'package:morpheusmath/features/social/presentation/social_course_tree.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/unit_select/unit_select_split_view.dart';

enum TechHomeLevel {
  middle('중학교 기술·가정', 'THM'),
  high('고등학교 기술·가정', 'THH');

  const TechHomeLevel(this.label, this.prefix);
  final String label;
  final String prefix;
}

class TechHomeChapter {
  const TechHomeChapter(this.level, this.id, this.title);
  final TechHomeLevel level;
  final String id;
  final String title;
}

class TechHomeCatalog {
  const TechHomeCatalog(this.bundle);
  final AssetBundle bundle;
  static const assetRoot = 'assets/tech_home/';
  static const catalogPath = '${assetRoot}catalog.json';

  Future<List<TechHomeChapter>> chapters() async {
    final node = jsonDecode(await bundle.loadString(catalogPath));
    if (node is! Map<String, dynamic>) {
      throw const FormatException('기술·가정 단원 목록을 읽지 못했어요.');
    }
    final result = <TechHomeChapter>[];
    for (final level in TechHomeLevel.values) {
      final levelChapters = node[level.prefix];
      if (levelChapters is! List || levelChapters.isEmpty) {
        throw FormatException('${level.label} 단원 목록이 비어 있어요.');
      }
      for (final (index, chapter) in levelChapters.indexed) {
        final id = '${level.prefix}-${(index + 1).toString().padLeft(2, '0')}';
        if (chapter is! Map<String, dynamic> ||
            chapter['id'] != id ||
            chapter['title'] is! String ||
            (chapter['title'] as String).trim().isEmpty) {
          throw FormatException('기술·가정 단원 번호 또는 제목 오류: $id');
        }
        result.add(TechHomeChapter(level, id, chapter['title'] as String));
      }
    }
    return List.unmodifiable(result);
  }

  Future<SocialElectiveUnit> load(TechHomeChapter chapter) async {
    final id = chapter.id;
    if (!RegExp('^${chapter.level.prefix}-[0-9]{2}\$').hasMatch(id)) {
      throw FormatException('기술·가정 단원 번호 오류: $id');
    }
    final raw = await bundle.loadString('$assetRoot$id.txt');
    final practice = await bundle.loadString('$assetRoot$id.practice.txt');
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    const titleHeader = '@교과 기술·가정';
    if (!raw
        .split(RegExp(r'\r?\n'))
        .any((line) => line.replaceFirst('\ufeff', '').trim() == titleHeader)) {
      throw FormatException('기술·가정 원고 머리말 누락: $id');
    }
    final assets = manifest.listAssets().toSet();
    registerSocialConceptFigures();
    // The dialogue grammar is shared. Translate only the converter's routing
    // header, not the display label, source TXT or student progress key.
    final converted = convertSocialConceptTxt(
      raw.replaceFirst(titleHeader, '@교과 사회'),
      knownUnitIds: {id},
      assetExists: assets.contains,
    );
    if (!converted.ok) {
      throw FormatException('기술·가정 원고 오류: $id ${converted.issues.join(' / ')}');
    }
    final document = splitConceptRecap(converted.converted);
    final plan = ElemConceptMarkdown.parseDocument(document.body).single.plan;
    final recap = conceptRecapFromSource(converted.converted);
    if (plan == null ||
        plan.unitId != id ||
        plan.steps.isEmpty ||
        recap == null) {
      throw FormatException('기술·가정 대화 또는 마지막 정리 누락: $id');
    }
    final bank = parsePracticeTxt(
      practice,
      expectedUnit: id,
      imageExists: assets.contains,
    );
    final ox = bank.draw(PracticeStage.ox, 10, round: 0);
    if (ox.length != 10 || ox.where((s) => s.truth).length != 5) {
      throw FormatException('기술·가정 OX 문제은행 부족: $id');
    }
    return SocialElectiveUnit(plan, bank, recap);
  }
}

const techHomeAssessmentLabels = {
  PracticeStage.ox: '개념 확인 OX',
  PracticeStage.evidence: '자료 해석',
  PracticeStage.practicalOne: '실전 1 · 적용하기',
  PracticeStage.practicalTwo: '실전 2 · 새 자료',
};

/// Public floor access is kept separate until both complete catalogs pass QA.
class TechHomeClassroom extends StatefulWidget {
  const TechHomeClassroom({super.key});

  @override
  State<TechHomeClassroom> createState() => _TechHomeClassroomState();
}

class _TechHomeClassroomState extends State<TechHomeClassroom> {
  static const _accent = Color(0xff315f57);
  static const _progressSubject = 'tech_home';
  static const _returnLabel = '기술·가정으로 돌아가기';

  AssetBundle? _bundle;
  late TechHomeCatalog _catalog;
  late Future<List<TechHomeChapter>> _chapters;
  TechHomeLevel _level = TechHomeLevel.middle;

  /// 단원별 원고. 단계 카드를 누를 때 읽고, 한 줄 요약에도 쓴다.
  final _units = <String, Future<SocialElectiveUnit>>{};
  final _summaries = <String, String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(bundle, _bundle)) {
      _bundle = bundle;
      _catalog = TechHomeCatalog(bundle);
      _chapters = _catalog.chapters();
    }
  }

  Future<SocialElectiveUnit> _unit(TechHomeChapter chapter) =>
      _units.putIfAbsent(chapter.id, () => _catalog.load(chapter));

  void _loadSummary(TechHomeChapter chapter) {
    if (_summaries.containsKey(chapter.id)) return;
    _summaries[chapter.id] = '';
    _unit(chapter)
        .then((unit) {
          final text = techHomeUnitSummary(unit);
          if (!mounted || text == null) return;
          setState(() => _summaries[chapter.id] = text);
        })
        .catchError((Object _) {
          // 원고 오류는 단계 화면을 열 때 안내한다.
        });
  }

  String _noteSubject(TechHomeLevel level) =>
      'tech_home_${level.prefix.toLowerCase()}';

  bool _done(String unit, String part) =>
      classroomStatus(context, _progressSubject, unit, part, '').isNotEmpty;

  Future<void> _push(WidgetBuilder builder) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: builder));

  List<TechHomeChapter> _allChapters = const [];

  LearningPassSubject _passFor(TechHomeLevel level) {
    final titles = {
      for (final c in _allChapters)
        if (c.level == level) c.id: c.title,
    };
    final pass = level == TechHomeLevel.middle
        ? techHomeMiddlePass(titles)
        : techHomeHighPass(titles);
    LearningPassCatalog.register(pass);
    return pass;
  }

  /// 1차시는 맛보기. 이후 차시는 그 차시 이용권이나 전단원 이용권이 있어야 연다.
  Future<bool> _gate(TechHomeChapter chapter) async {
    final pass = _passFor(chapter.level);
    if (!pass.containsUnit(chapter.id)) return true;
    final started = const [
      'concept',
      'memory',
      'ox',
      'evidence',
      'practicalOne',
      'practicalTwo',
    ].any((part) => _done(chapter.id, part));
    return ensureLearningPassUnit(
      context,
      subject: pass,
      unitId: chapter.id,
      started: started,
      accent: _accent,
    );
  }

  Future<void> _openStage(TechHomeChapter chapter, String part) async {
    if (!await _gate(chapter) || !mounted) return;
    final SocialElectiveUnit data;
    try {
      data = await _unit(chapter);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이 단원의 원고를 불러오지 못했어요.')));
      return;
    }
    if (!mounted) return;
    if (part == 'concept') {
      await _push(
        (route) => SocialConceptDialogueScreen(
          title: chapter.title,
          plan: data.plan,
          recap: data.recap,
          useUnitRecap: false,
          recapImageBuilder: techHomeRecapFigureBuilder(chapter.id, chapter.title),
          finishLabel: _returnLabel,
          onFinish: () {
            classroomResult(route, _progressSubject, chapter.id, 'concept')(
              1,
              1,
            );
            Navigator.of(route).pop();
          },
        ),
      );
      return;
    }
    if (part == 'memory') {
      final recap = data.recap;
      if (recap == null) return;
      await _push(
        (route) => ConceptRecapView(
          title: chapter.title,
          recap: recap,
          imageBuilder: techHomeRecapFigureBuilder(chapter.id, chapter.title),
          finishLabel: _returnLabel,
          onFinish: () {
            classroomResult(route, _progressSubject, chapter.id, 'memory')(
              1,
              1,
            );
            Navigator.of(route).pop();
          },
        ),
      );
      return;
    }
    final stage = PracticeStage.values.singleWhere((s) => s.name == part);
    await _push(
      (_) => AssessmentScreen(
        unit: chapter.title,
        heading: techHomeAssessmentLabels[stage]!,
        mode: switch (stage) {
          PracticeStage.ox => AssessmentMode.ox,
          PracticeStage.evidence ||
          PracticeStage.practicalOne => AssessmentMode.practice1,
          PracticeStage.practicalTwo => AssessmentMode.practice2,
        },
        items: data.items(stage, round: DateTime.now().microsecondsSinceEpoch),
        subjectBadge: '기술·가정',
        subjectAccent: _accent,
        wrongNoteSubject: _noteSubject(chapter.level),
        exitLabel: _returnLabel,
        onCompleted: classroomResult(
          context,
          _progressSubject,
          chapter.id,
          stage.name,
        ),
      ),
    );
  }

  UnitSelectStage _studyStage(
    TechHomeChapter chapter,
    String part,
    String title,
    String description,
    IconData icon,
  ) {
    final done = _done(chapter.id, part);
    return UnitSelectStage(
      id: '${chapter.id}-$part',
      title: title,
      description: description,
      icon: icon,
      completed: done,
      statusLabel: done ? '학습 완료' : '학습 가능',
      tone: done ? UnitSelectChipTone.done : UnitSelectChipTone.todo,
      onOpen: (_) => _openStage(chapter, part),
    );
  }

  UnitSelectStage _practiceStage(TechHomeChapter chapter, PracticeStage stage) {
    final status = classroomStatus(
      context,
      _progressSubject,
      chapter.id,
      stage.name,
      '풀이 가능',
    );
    final done = status != '풀이 가능';
    return UnitSelectStage(
      id: '${chapter.id}-${stage.name}',
      title: techHomeAssessmentLabels[stage]!,
      description: switch (stage) {
        PracticeStage.ox => '문장이 맞는지 판단해요.',
        PracticeStage.evidence => '자료에서 판단의 근거를 찾아요.',
        PracticeStage.practicalOne => '배운 내용을 생활에 적용해요.',
        PracticeStage.practicalTwo => '처음 보는 자료에서도 풀어봐요.',
      },
      icon: switch (stage) {
        PracticeStage.ox => Icons.fact_check_outlined,
        PracticeStage.evidence => Icons.insert_chart_outlined,
        PracticeStage.practicalOne => Icons.edit_outlined,
        PracticeStage.practicalTwo => Icons.task_alt,
      },
      completed: done,
      statusLabel: status,
      tone: done ? UnitSelectChipTone.score : UnitSelectChipTone.todo,
      onOpen: (_) => _openStage(chapter, stage.name),
    );
  }

  UnitSelectUnit _model(TechHomeChapter chapter, int index) {
    _loadSummary(chapter);
    final summary = _summaries[chapter.id];
    final number = int.parse(chapter.id.split('-').last);
    return UnitSelectUnit(
      id: chapter.id,
      number: index + 1,
      title: chapter.title,
      eyebrow: '${chapter.level.label} · $number차시',
      summary: summary == null || summary.isEmpty ? null : summary,
      stages: [
        _studyStage(
          chapter,
          'concept',
          '호롱이와 개념 학습',
          '생활 속 예에서 원리를 찾아봐요.',
          Icons.chat_bubble_outline,
        ),
        _studyStage(
          chapter,
          'memory',
          '기억 카드 · 가리고 떠올리기',
          '정답을 보기 전에 이유부터 떠올려 봐요.',
          Icons.style_outlined,
        ),
        for (final stage in PracticeStage.values)
          _practiceStage(chapter, stage),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => _TechHomePaper(
    title: '기술·가정 학습실',
    child: FutureBuilder<List<TechHomeChapter>>(
      future: _chapters,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('단원 목록을 불러오지 못했어요.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        _allChapters = snapshot.requireData;
        final visible = snapshot.requireData
            .where((chapter) => chapter.level == _level)
            .toList(growable: false);
        final conceptDone = visible
            .where((chapter) => _done(chapter.id, 'concept'))
            .length;
        return UnitSelectSplitView(
          accentColor: _accent,
          segments: [
            for (final level in TechHomeLevel.values)
              UnitSelectSegment(
                id: level,
                label: level == TechHomeLevel.middle ? '중학교' : '고등학교',
              ),
          ],
          selectedSegment: _level,
          onSegmentChanged: (id) {
            if (id is TechHomeLevel) setState(() => _level = id);
          },
          actions: [
            StudyWrongNoteButton(
              subject: _noteSubject(_level),
              title: '${_level.label} 오답노트',
              accent: _accent,
            ),
          ],
          listTitle: _level.label,
          listMeta: '${visible.length}차시 · 개념 완료 $conceptDone',
          legend: '단계별 완료 (개념 · 기억 카드 · OX · 자료 해석 · 실전 1 · 실전 2)',
          units: [
            for (final (index, chapter) in visible.indexed)
              _model(chapter, index),
          ],
        );
      },
    ),
  );
}

/// 상세 카드의 한 줄 요약: 개념 대화 Step 제목을 흐름 순서로 이어 보여 준다.
String? techHomeUnitSummary(SocialElectiveUnit unit) {
  final titles = [
    for (final step in unit.plan.steps)
      if (!step.isIntro && step.title.trim().isNotEmpty) step.title.trim(),
  ];
  if (titles.isEmpty) return null;
  return '${titles.join(' → ')} 순서로 배워요.';
}

class _TechHomePaper extends StatelessWidget {
  const _TechHomePaper({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: socialCourseTreeTheme(context),
    child: Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: child),
    ),
  );
}
