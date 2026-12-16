import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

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
    final raw = await bundle.loadString('${assetRoot}$id.txt');
    final practice = await bundle.loadString('${assetRoot}$id.practice.txt');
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
  AssetBundle? _bundle;
  late TechHomeCatalog _catalog;
  late Future<List<TechHomeChapter>> _chapters;
  TechHomeLevel _level = TechHomeLevel.middle;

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('기술·가정 학습실')),
    body: SafeArea(
      child: FutureBuilder<List<TechHomeChapter>>(
        future: _chapters,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('단원 목록을 불러오지 못했어요.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final visible = snapshot.requireData
              .where((chapter) => chapter.level == _level)
              .toList(growable: false);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final level in TechHomeLevel.values)
                    ChoiceChip(
                      key: ValueKey(level),
                      label: Text(
                        level == TechHomeLevel.middle ? '중학교' : '고등학교',
                      ),
                      selected: _level == level,
                      onSelected: (_) => setState(() => _level = level),
                    ),
                ],
              ),
              for (final chapter in visible)
                ListTile(
                  key: ValueKey(chapter.id),
                  title: Text(chapter.title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          _TechHomeLesson(chapter: chapter, catalog: _catalog),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _TechHomeLesson extends StatefulWidget {
  const _TechHomeLesson({required this.catalog, required this.chapter});
  final TechHomeCatalog catalog;
  final TechHomeChapter chapter;

  @override
  State<_TechHomeLesson> createState() => _TechHomeLessonState();
}

class _TechHomeLessonState extends State<_TechHomeLesson> {
  late final Future<SocialElectiveUnit> _data = widget.catalog.load(
    widget.chapter,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.chapter.title)),
    body: SafeArea(
      child: FutureBuilder<SocialElectiveUnit>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('이 단원의 원고를 불러오지 못했어요.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.requireData;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                title: const Text('호롱이와 개념 학습'),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (dialogueContext) => SocialConceptDialogueScreen(
                      title: widget.chapter.title,
                      plan: data.plan,
                      recap: data.recap,
                      useUnitRecap: false,
                      finishLabel: '기술·가정으로 돌아가기',
                      onFinish: () => Navigator.of(dialogueContext).pop(),
                    ),
                  ),
                ),
              ),
              if (data.recap case final recap?)
                ListTile(
                  title: const Text('기억 카드 · 가리고 떠올리기'),
                  subtitle: const Text('정답을 보기 전에 이유부터 떠올려 봐요.'),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (recapContext) => ConceptRecapView(
                        title: widget.chapter.title,
                        recap: recap,
                        finishLabel: '학습 메뉴로 돌아가기',
                        onFinish: () => Navigator.of(recapContext).pop(),
                      ),
                    ),
                  ),
                ),
              for (final stage in PracticeStage.values)
                ListTile(
                  title: Text(techHomeAssessmentLabels[stage]!),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => AssessmentScreen(
                        unit: widget.chapter.title,
                        heading: techHomeAssessmentLabels[stage]!,
                        mode: switch (stage) {
                          PracticeStage.ox => AssessmentMode.ox,
                          PracticeStage.evidence ||
                          PracticeStage.practicalOne =>
                            AssessmentMode.practice1,
                          PracticeStage.practicalTwo =>
                            AssessmentMode.practice2,
                        },
                        items: data.items(
                          stage,
                          round: DateTime.now().microsecondsSinceEpoch,
                        ),
                        subjectBadge: '기술·가정',
                        subjectAccent: const Color(0xff315f57),
                        wrongNoteSubject:
                            'tech_home_${widget.chapter.level.prefix.toLowerCase()}',
                        exitLabel: '기술·가정으로 돌아가기',
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
