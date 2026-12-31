import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/tts/english_reading_voice.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';

import 'elementary_horongi_game_screen.dart';
import 'elementary_reading_speaking.dart';
import 'english_eraser_guided_screen.dart';
import 'english_stationery_choice_ladder.dart';
import 'elementary_english_transfer.dart';
import 'elementary_english_split.dart';
import 'english_horongi_find.dart';

part 'elementary_english_reading_modern.dart';

const _assetDirectory = 'assets/english_reading/';
const _lessonAsset = '${_assetDirectory}elementary_pilot.json';
const _previewAsset = '${_assetDirectory}elementary_reviewed_preview.json';
const _expandedAsset =
    '${_assetDirectory}elementary_reading_e1_e6_reviewed.json';
const _lastLessonKey = 'english_reading_last_reviewed_v1';
const _ink = Color(0xff243747);
const _accent = Color(0xff17645e);
const _paper = Color(0xfff8f5e9);

// Multipliers relative to the app's ordinary 0.45 TTS rate.
const _readingSpeeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5];
typedef _RateSpeech = Future<void> Function(String, double, bool Function());
typedef _RoleSpeech = Future<void> Function(String,double,bool Function(),EnglishReadingRole,bool);
EnglishReadingRole _roleAt(ElementaryEnglishLesson lesson,int i) =>
    readingRoleForSpeaker(i < lesson.scriptSpeakers.length ? lesson.scriptSpeakers[i] : null);
String _readingSpeedLabel(double speed) => '${speed == 1 ? '1.0' : speed}×';
Widget _readingSpeedButton(double speed, ValueChanged<double> change) =>
    PopupMenuButton<double>(
      key: const ValueKey('english-reading-speed'),
      tooltip: '재생속도 조절',
      initialValue: speed,
      onSelected: change,
      itemBuilder: (_) => [
        for (final value in _readingSpeeds)
          PopupMenuItem<double>(
            key: ValueKey('english-reading-speed-$value'),
            value: value,
            child: Text(_readingSpeedLabel(value)),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          _readingSpeedLabel(speed),
          style: const TextStyle(
            color: _accent,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
    );

String? _meaningAt(ElementaryEnglishLesson lesson, int i) =>
    i < lesson.fullKo.length ? lesson.fullKo[i]?.trim() : null;
bool _allMeanings(ElementaryEnglishLesson lesson) =>
    lesson.audioLines.isNotEmpty &&
    List.generate(
      lesson.audioLines.length,
      (i) => i,
    ).every((i) => (_meaningAt(lesson, i) ?? '').isNotEmpty);

/// The surrounding school uses a dark theme, but reading uses light paper.
ThemeData _readingPaperTheme(ThemeData surrounding) {
  final palette =
      ColorScheme.fromSeed(
        seedColor: _accent,
        brightness: Brightness.light,
      ).copyWith(
        surface: _paper,
        onSurface: _ink,
        onSurfaceVariant: const Color(0xff405260),
        primary: _accent,
      );
  return ThemeData(colorScheme: palette, useMaterial3: true).copyWith(
    textTheme: surrounding.textTheme.apply(bodyColor: _ink, displayColor: _ink),
    appBarTheme: surrounding.appBarTheme.copyWith(
      backgroundColor: _paper,
      foregroundColor: _ink,
      titleTextStyle: surrounding.appBarTheme.titleTextStyle?.copyWith(
        color: _ink,
      ),
    ),
  );
}

class ElementaryEnglishLesson {
  const ElementaryEnglishLesson({
    required this.grade,
    required this.title,
    required this.scene,
    required this.image,
    required this.hotspot,
    required this.audioLines,
    required this.note,
    required this.question,
    required this.choices,
    required this.answer,
    required this.feedback,
    required this.findLine,
    this.speakingPrompt,
    this.speakingAnswers = const [],
    this.choiceLadder,
    this.intro,
    this.isNarrative = false,
    this.scriptSpeakers = const [],
    this.episodeId,
    this.transfer,
    this.questions = const [],
    this.titleEn,
    this.theme = '일상',
    this.vLevel,
    this.pLevel,
    this.keyExpressions = const [],
    this.fullKo = const [],
    this.hideSceneDuringQuiz = false,
  });

  final int grade, answer;
  final String title, scene, image, note, question, feedback, findLine;
  final List<String> choices, audioLines;
  final Rect hotspot;
  final String? speakingPrompt;
  final List<String> speakingAnswers;
  final String? choiceLadder, intro;
  final bool isNarrative;
  final List<String> scriptSpeakers;
  final String? episodeId;
  final ReadingTransfer? transfer;
  final List<ElementaryEnglishQuestion> questions;
  final String? titleEn, vLevel, pLevel;
  final String theme;
  final List<ElementaryEnglishExpression> keyExpressions;
  final List<String?> fullKo;
  final bool hideSceneDuringQuiz;
  bool get isExpanded => id.startsWith('ER');
  String get displayVLevel => vLevel ?? 'V$grade';
  String get displayPLevel => pLevel ?? 'P$grade';
  List<ElementaryEnglishQuestion> get allQuestions => questions.isNotEmpty
      ? questions
      : [
          ElementaryEnglishQuestion(
            prompt: question,
            choices: choices,
            answerIndex: answer,
            feedback: feedback,
          ),
        ];
  String get id => episodeId ?? 'E$grade-01';

  bool get usesStationeryLadder =>
      grade == 2 &&
      choiceLadder == 'stationery' &&
      answer == 1 &&
      choices.length == 3 &&
      choices[0] == 'a pink eraser' &&
      choices[1] == 'a blue eraser' &&
      choices[2] == 'a blue pencil';

  factory ElementaryEnglishLesson.fromJson(Map<String, dynamic> json) {
    if (json['episodeId'] != null) return _parseExpandedLesson(json);
    final grade = json['grade'] as int;
    String line(String key) {
      final value = (json[key] as String).trim();
      if (value.isEmpty) throw FormatException('Empty $key');
      return value;
    }

    List<String> lines(String key) => List.unmodifiable(
      (json[key] as List<dynamic>).map((e) => (e as String).trim()),
    );

    final image = line('image');
    final episodeId = json['id'] as String?;
    final transfer = json['transfer'] == null
        ? null
        : ReadingTransfer.fromJson(json['transfer'] as Map<String, dynamic>);
    final coords = (json['hotspot'] as List<dynamic>)
        .map((e) => (e as num).toDouble())
        .toList(growable: false);
    final choices = lines('choices');
    final audioLines = lines('audioLines');
    final fullKo = json['fullKo'] == null ? const <String>[] : lines('fullKo');
    if (fullKo.isNotEmpty &&
        (fullKo.length != audioLines.length ||
            fullKo.any((line) => line.isEmpty))) {
      throw const FormatException('Invalid aligned Korean reading lines');
    }
    final speakingPrompt = json['speakingPrompt'] == null
        ? null
        : line('speakingPrompt');
    final speakingAnswers = json['speakingAnswers'] == null
        ? const <String>[]
        : lines('speakingAnswers');
    final speakers = json['scriptSpeakers'] == null
        ? const <String>[]
        : lines('scriptSpeakers');
    final suppliedAnswer = json['answer'];
    final answer = suppliedAnswer is int
        ? suppliedAnswer
        : choices.indexOf(suppliedAnswer);
    if (grade < 1 ||
        grade > 6 ||
        image != 'grade$grade.webp' ||
        (episodeId != null &&
            (!RegExp(r'^E[1-6]-(0[1-9]|1[0-9]|2[0-4])$').hasMatch(episodeId) ||
                !episodeId.startsWith('E$grade-'))) ||
        (transfer != null &&
            (episodeId == null || episodeId.endsWith('-01'))) ||
        coords.length != 4 ||
        coords.any((v) => !v.isFinite || v < 0 || v > 1) ||
        !(coords[2] > 0 && coords[3] > 0) ||
        coords[0] + coords[2] > 1 ||
        coords[1] + coords[3] > 1 ||
        audioLines.isEmpty ||
        audioLines.any((s) => s.isEmpty) ||
        choices.length < 2 ||
        choices.any((s) => s.isEmpty) ||
        choices.toSet().length != choices.length ||
        ((speakingPrompt != null) != speakingAnswers.isNotEmpty) ||
        speakingAnswers.any((s) => s.isEmpty) ||
        (speakers.isNotEmpty &&
            (speakers.length != audioLines.length ||
                speakers.any((s) => s.isEmpty))) ||
        answer < 0 ||
        answer >= choices.length) {
      throw FormatException('Invalid elementary reading lesson: $grade');
    }

    return ElementaryEnglishLesson(
      grade: grade,
      title: line('title'),
      scene: line('scene'),
      image: image,
      hotspot: Rect.fromLTWH(coords[0], coords[1], coords[2], coords[3]),
      audioLines: audioLines,
      note: line('note'),
      question: line('question'),
      choices: choices,
      answer: answer,
      feedback: line('feedback'),
      findLine: transfer == null ? line('findLine') : '',
      speakingPrompt: speakingPrompt,
      speakingAnswers: speakingAnswers,
      choiceLadder: json['choiceLadder'] as String?,
      intro: json['intro'] == null ? null : line('intro'),
      isNarrative: json['isNarrative'] == true,
      scriptSpeakers: episodeId == 'E1-02'
          ? List.unmodifiable(speakers.map((s) => s == '호롱이' ? '엘리아' : s))
          : speakers,
      episodeId: episodeId,
      transfer: transfer,
      fullKo: fullKo,
    );
  }

  static List<ElementaryEnglishLesson> parseCatalog(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final lessons =
        (json['lessons'] as List<dynamic>)
            .map(
              (e) =>
                  ElementaryEnglishLesson.fromJson(e as Map<String, dynamic>),
            )
            .toList()
          ..sort((a, b) => a.grade.compareTo(b.grade));
    if (lessons.length != 6 ||
        lessons.map((e) => e.grade).toSet().length != 6) {
      throw const FormatException('Expected one lesson per grade (1–6)');
    }
    return List.unmodifiable(lessons);
  }
}

class ElementaryEnglishReadingScreen extends StatefulWidget {
  const ElementaryEnglishReadingScreen({
    super.key,
    this.enableReviewedPreview = true,
  });

  final bool enableReviewedPreview;

  @override
  State<ElementaryEnglishReadingScreen> createState() =>
      _ElementaryEnglishReadingScreenState();
}

class _ElementaryEnglishReadingScreenState
    extends State<ElementaryEnglishReadingScreen> {
  late Future<List<ElementaryEnglishLesson>> _lessons;
  bool _travelDismissed = false;
  int? _activeGrade;
  SharedPreferences? _prefs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lessons = _load(DefaultAssetBundle.of(context));
  }

  Future<List<ElementaryEnglishLesson>> _load(AssetBundle bundle) async {
    final sources = await Future.wait([
      bundle.loadString(_lessonAsset),
      if (widget.enableReviewedPreview) bundle.loadString(_previewAsset),
      if (widget.enableReviewedPreview) bundle.loadString(_expandedAsset),
    ]);
    final pilot = ElementaryEnglishLesson.parseCatalog(sources.first);
    if (!widget.enableReviewedPreview) return pilot;
    final json = jsonDecode(sources[1]) as Map<String, dynamic>;
    final reviewed = (json['lessons'] as List)
        .map(
          (entry) =>
              ElementaryEnglishLesson.fromJson(entry as Map<String, dynamic>),
        )
        .toList();
    final expandedJson = jsonDecode(sources[2]) as Map<String, dynamic>;
    final expanded = (expandedJson['lessons'] as List)
        .map(
          (entry) =>
              ElementaryEnglishLesson.fromJson(entry as Map<String, dynamic>),
        )
        .toList();
    if (expanded.length != 200 ||
        expanded.fold<int>(0, (n, e) => n + e.questions.length) != 520 ||
        expanded.any((e) => !e.isExpanded)) {
      throw const FormatException('Invalid expanded reading catalog');
    }
    final all = [...pilot, ...reviewed]..sort((a, b) => a.id.compareTo(b.id));
    all.addAll(expanded);
    if (reviewed.any((e) => e.transfer == null) ||
        all.map((e) => e.id).toSet().length != all.length) {
      throw const FormatException('Invalid preview lesson catalog');
    }
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // Lesson access never depends on local storage availability.
    }
    return List.unmodifiable(all);
  }

  bool _isDone(ElementaryEnglishLesson lesson) =>
      _prefs?.getBool('english_reading_transfer_done_${lesson.id}') ?? false;

  Future<void> _savePreview(String key, Object value) async {
    try {
      if (value is bool) {
        await _prefs?.setBool(key, value);
      } else {
        await _prefs?.setString(key, value as String);
      }
      if (mounted) setState(() {});
    } catch (_) {
      // The learner can finish even if persistence is unavailable.
    }
  }

  Widget _lessonTile(ElementaryEnglishLesson lesson) => Card(
    child: ListTile(
      key: ValueKey('english-reading-episode-${lesson.id}'),
      title: Text(lesson.title),
      subtitle: Text(
        lesson.transfer == null && !lesson.isExpanded
            ? '첫 체험'
            : _isDone(lesson)
            ? '새 장면 완료'
            : '새 장면 연습',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openLesson(lesson),
    ),
  );

  List<ElementaryEnglishLesson> _loadedLessons = const [];

  /// 앞 2편은 맛보기. 이후 편은 그 편 이용권이나 전단원 이용권이 있어야 연다.
  Future<bool> _gateLesson(ElementaryEnglishLesson lesson) async {
    final lessons = [..._loadedLessons]..sort((a, b) => a.id.compareTo(b.id));
    if (lessons.isEmpty) return true;
    final pass = elementaryEnglishReadingPass(
      [for (final l in lessons) l.id],
      {for (final l in lessons) l.id: l.title},
    );
    LearningPassCatalog.register(pass);
    if (!pass.containsUnit(lesson.id)) return true;
    return ensureLearningPassUnit(
      context,
      subject: pass,
      unitId: lesson.id,
      started: _isDone(lesson),
      accent: _accent,
      paper: _paper,
    );
  }

  Future<void> _openLesson(ElementaryEnglishLesson lesson) async {
    if (!await _gateLesson(lesson) || !mounted) return;
    if (lesson.transfer != null || lesson.isExpanded) {
      unawaited(_savePreview(_lastLessonKey, lesson.id));
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _LiveEnglishReadingLesson(
          lesson: lesson,
          onTransferCompleted: () => unawaited(
            _savePreview('english_reading_transfer_done_${lesson.id}', true),
          ),
        ),
      ),
    );
  }

  Widget _travelPostcard(ElementaryEnglishLesson first) => DecoratedBox(
    key: const ValueKey('english-travel-invitation'),
    decoration: BoxDecoration(
      color: const Color(0xfffff7e5),
      border: Border.all(color: const Color(0xffd9b983)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.mail_outline, color: _accent),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '호롱이의 미국 여행',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('미국 자매학교에서 초대장이 왔어요. 엘리아와 호롱이, 그리고 내가 함께 학교를 찾아가요.'),
          const SizedBox(height: 4),
          const Text(
            '호롱이: “목이 마른데, 영어로 뭐라고 부탁하지?”',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton.icon(
                key: const ValueKey('english-travel-start'),
                onPressed: () => _openLesson(first),
                icon: const Icon(Icons.flight_takeoff),
                label: const Text('여행 시작'),
              ),
              TextButton(
                key: const ValueKey('english-travel-skip'),
                onPressed: () => setState(() => _travelDismissed = true),
                child: const Text('학년에서 시작'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => MediaQuery(
      data: MediaQuery.of(context).copyWith(size: bounds.biggest),
      child: Builder(
        builder: (context) => Theme(
          data: _readingPaperTheme(Theme.of(context)),
          child: Scaffold(
            backgroundColor: _paper,
            appBar: _wideReading(MediaQuery.sizeOf(context))
                ? null
                : AppBar(
                    title: const Text('초등 영어 독해 훈련소'),
                    leading: _activeGrade == null
                        ? null
                        : IconButton(
                            key: const ValueKey(
                              'english-reading-back-to-grades',
                            ),
                            tooltip: '단계 목록',
                            onPressed: () =>
                                setState(() => _activeGrade = null),
                            icon: const Icon(Icons.arrow_back),
                          ),
                    foregroundColor: _ink,
                    backgroundColor: _paper,
                  ),
            body: SafeArea(
              left: false,
              right: false,
              child: FutureBuilder<List<ElementaryEnglishLesson>>(
                future: _lessons,
                builder: (context, result) {
                  if (result.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('독해 자료를 열지 못했어요.'),
                          OutlinedButton(
                            onPressed: () => setState(() {
                              _lessons = _load(DefaultAssetBundle.of(context));
                            }),
                            child: const Text('다시 열기'),
                          ),
                        ],
                      ),
                    );
                  }
                  final lessons = result.data;
                  if (lessons == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  _loadedLessons = lessons;
                  if (_wideReading(MediaQuery.sizeOf(context))) {
                    return _EnglishCatalogLand(
                      lessons: lessons,
                      onOpen: _openLesson,
                      isDone: _isDone,
                      lastId: _prefs?.getString(_lastLessonKey),
                    );
                  }
                  final previews = lessons.any((e) => e.transfer != null);
                  final last = lessons
                      .where((e) => e.id == _prefs?.getString(_lastLessonKey))
                      .firstOrNull;
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: ListView(
                        key: ValueKey(_activeGrade),
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_activeGrade == null && !_travelDismissed) ...[
                            _travelPostcard(lessons.first),
                            const SizedBox(height: 14),
                          ],
                          const Text(
                            '그림을 보고, 영어를 듣고, 글에서 답의 단서를 찾아봐요.',
                            style: TextStyle(color: _ink, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          if (_activeGrade != null) ...[
                            Text('초등 $_activeGrade학년 · 수업 고르기'),
                            for (final lesson in lessons.where(
                              (e) => e.grade == _activeGrade,
                            ))
                              _lessonTile(lesson),
                          ] else ...[
                            Text(
                              previews
                                  ? '학년마다 첫 체험과 새 장면 연습을 골라 할 수 있어요.'
                                  : '학년별 체험 1편 · 원하는 단계부터 시작할 수 있어요.',
                            ),
                            if (last != null)
                              OutlinedButton.icon(
                                key: const ValueKey(
                                  'english-reading-resume-episode',
                                ),
                                onPressed: () => _openLesson(last),
                                icon: const Icon(Icons.history),
                                label: Text('이어 하기 · ${last.title}'),
                              ),
                            const SizedBox(height: 12),
                            for (final lesson in lessons.where(
                              (e) => e.transfer == null && !e.isExpanded,
                            ))
                              Card(
                                child: ListTile(
                                  key: ValueKey(
                                    'english-reading-grade-${lesson.grade}',
                                  ),
                                  leading: CircleAvatar(
                                    child: Text('${lesson.grade}'),
                                  ),
                                  title: Text(
                                    '초등 ${lesson.grade}학년 · ${lesson.title}',
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    if (previews) {
                                      setState(
                                        () => _activeGrade = lesson.grade,
                                      );
                                    } else {
                                      _openLesson(lesson);
                                    }
                                  },
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _LiveEnglishReadingLesson extends ConsumerWidget {
  const _LiveEnglishReadingLesson({
    required this.lesson,
    required this.onTransferCompleted,
  });
  final ElementaryEnglishLesson lesson;
  final VoidCallback onTransferCompleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, bounds) => MediaQuery(
        data: MediaQuery.of(context).copyWith(size: bounds.biggest),
        child: Builder(builder: (context) => _buildLesson(context, ref)),
      ),
    );
  }

  Widget _buildLesson(BuildContext context, WidgetRef ref) {
    final tts = ref.read(wordTtsServiceProvider);
    final sound = ref.read(quizSoundServiceProvider);
    if (lesson.isExpanded ||
        (lesson.transfer != null && _wideReading(MediaQuery.sizeOf(context)))) {
      return _ModernReadingLesson(
        lesson: lesson,
        speak: tts.speakEnglish,
        speakKorean: tts.speakKorean,
        speakAtRate: tts.speakEnglishAtRateWhile,
        speakRole: tts.speakReadingRoleAtRateWhile,
        speakKoreanAtRate: (text, rate, guard) =>
            tts.speakKoreanAtRateWhile(text, guard, rate: rate),
        stopSpeaking: tts.stop,
        correctSound: sound.playCorrect,
        onCompleted: onTransferCompleted,
      );
    }
    if (lesson.usesStationeryLadder) {
      return EnglishEraserGuidedScreen(
        title: lesson.title,
        imageAsset: '$_assetDirectory${lesson.image}',
        hotspot: lesson.hotspot,
        speakKorean: tts.speakKorean,
        speakEnglish: tts.speakEnglish,
        stopSpeaking: tts.stop,
        correctSound: sound.playCorrect,
        dialogueCue: (actor) => sound.playDialogueCue(actor.name),
        speakAs: (text,actor,korean,guard) => tts.speakReadingRoleAtRateWhile(
          text, .45, guard, switch(actor.name){
            'elia'=>EnglishReadingRole.elia,
            'student'=>EnglishReadingRole.boy,
            _=>EnglishReadingRole.guide,
          }, korean),
      );
    }
    return ElementaryEnglishLessonScreen(
      lesson: lesson,
      speak: tts.speakEnglish,
      speakAtRate: tts.speakEnglishAtRateWhile,
      speakRole: tts.speakReadingRoleAtRateWhile,
      speakKoreanAtRate: (text, rate, guard) =>
          tts.speakKoreanAtRateWhile(text, guard, rate: rate),
      stopSpeaking: tts.stop,
      correctSound: sound.playCorrect,
      onTransferCompleted: onTransferCompleted,
      onStageGame: lesson.transfer != null
          ? null
          : () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ElementaryHorongiGameScreen(grade: lesson.grade),
              ),
            ),
    );
  }
}

class ElementaryEnglishLessonScreen extends StatefulWidget {
  const ElementaryEnglishLessonScreen({
    super.key,
    required this.lesson,
    required this.speak,
    required this.stopSpeaking,
    required this.correctSound,
    this.speakAtRate,
    this.speakRole,
    this.speakKoreanAtRate,
    this.sceneImage,
    this.sceneAspectRatio = 16 / 9,
    this.speechInput,
    this.onStageGame,
    this.onTransferCompleted,
  });

  final ElementaryEnglishLesson lesson;
  final Future<void> Function(String) speak;
  final _RateSpeech? speakAtRate, speakKoreanAtRate;
  final _RoleSpeech? speakRole;
  final Future<void> Function() stopSpeaking, correctSound;
  final Widget? sceneImage;
  final double sceneAspectRatio;
  final WordSpeechInput? speechInput;
  final VoidCallback? onStageGame, onTransferCompleted;

  @override
  State<ElementaryEnglishLessonScreen> createState() =>
      _ElementaryEnglishLessonScreenState();
}

enum _ReadingTab { script, questions }

class _ElementaryEnglishLessonScreenState
    extends State<ElementaryEnglishLessonScreen>
    with WidgetsBindingObserver {
  final _panelAnchor = GlobalKey();
  _ReadingTab? _tab;
  int _readToken = 0;
  double _speed = 1.0;
  Future<void> _pendingStop = Future<void>.value();
  int? _speakingLine, _selected;
  bool _listening = false, _complete = false, _audioError = false;
  bool _speakingOpen = false;

  ElementaryEnglishLesson get _lesson => widget.lesson;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _readToken++;
    if (_listening) unawaited(_bestEffort(widget.stopSpeaking));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _listening) _cancelSpeech();
  }

  Future<void> _bestEffort(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Optional feedback never blocks the reading flow.
    }
  }

  void _cancelSpeech() {
    _readToken++;
    setState(() {
      _listening = false;
      _speakingLine = null;
    });
    _pendingStop = _bestEffort(widget.stopSpeaking);
  }

  void _changeSpeed(double speed) {
    if (_listening) _cancelSpeech();
    setState(() => _speed = speed);
  }

  Future<void> _play(Iterable<int> lines, {bool bilingual = false}) async {
    if (_listening) {
      _cancelSpeech();
      return;
    }
    final token = ++_readToken;
    setState(() {
      _listening = true;
      _audioError = false;
      _speakingOpen = false;
    });
    final rate = 0.45 * _speed;
    bool active() => mounted && token == _readToken;
    try {
      await _pendingStop;
      for (final line in lines) {
        if (!active()) break;
        setState(() => _speakingLine = line);
        // The injected platform callback guards cancellation during setup.
        final role = _roleAt(_lesson,line);
        if (widget.speakRole != null) {
          await widget.speakRole!(_lesson.audioLines[line],rate,active,role,false);
        } else if (widget.speakAtRate != null) {
          await widget.speakAtRate!(_lesson.audioLines[line], rate, active);
        } else {
          await widget.speak(_lesson.audioLines[line]);
        }
        if (!active()) break;
        final ko = _meaningAt(_lesson, line);
        if (bilingual && ko != null && ko.isNotEmpty) {
          if(widget.speakRole!=null){
            await widget.speakRole!(ko,rate,active,role,true);
          } else {
            await widget.speakKoreanAtRate?.call(ko, rate, active);
          }
        }
      }
    } catch (_) {
      if (mounted && token == _readToken) setState(() => _audioError = true);
    } finally {
      if (mounted && token == _readToken) {
        setState(() {
          _listening = false;
          _speakingLine = null;
        });
      }
    }
  }

  void _choose(int i) {
    if (_complete) return;
    final correct = i == _lesson.answer;
    if (correct && _listening) _cancelSpeech();
    setState(() {
      _selected = i;
      _complete = correct;
      _speakingOpen = false;
    });
    if (correct) unawaited(_bestEffort(widget.correctSound));
  }

  Widget _card({required Widget child}) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xffdfded2)),
    ),
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(14), child: child),
  );

  Widget _previewStationery() {
    const art = [
      ('grade2_blue_pencil.webp', '파란 연필'),
      ('grade2_blue_eraser.webp', '파란 지우개'),
      ('grade2_pink_eraser.webp', '분홍 지우개'),
    ];
    return Row(
      key: const ValueKey('english-reading-stationery-illustrations'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (asset, label) in art)
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.25,
                      child: Image.asset(
                        '$_assetDirectory$asset',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(label, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _previewScene() => _card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        key: const ValueKey('english-reading-preview-scene'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _lesson.scene,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: _ink),
          ),
          const SizedBox(height: 8),
          if (validHorongiTarget(_lesson.hotspot)) ...[
            _findPicture(),
            const SizedBox(height: 8),
          ],
          if (_lesson.transfer!.practiceMap.isNotEmpty)
            ReadingMapPanel(grid: _lesson.transfer!.practiceMap),
          if (_lesson.id == 'E2-06')
            _previewStationery()
          else
            for (final item in _lesson.transfer!.practicePanel)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(item),
                ),
              ),
        ],
      ),
    ),
  );

  void _openTransfer() {
    final exercise = _lesson.transfer;
    if (exercise == null) return;
    if (_listening) _cancelSpeech();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => Theme(
          data: _readingPaperTheme(Theme.of(context)),
          child: ReadingTransferScreen(
            exercise: exercise,
            speak: widget.speak,
            stopSpeaking: widget.stopSpeaking,
            correctSound: widget.correctSound,
            onCompleted: () => widget.onTransferCompleted?.call(),
          ),
        ),
      ),
    );
  }

  Widget _findPicture() => HorongiFindPanel(
    asset: _readingImagePath(_lesson.image),
    target: _lesson.hotspot,
    sceneLabel: _lesson.scene,
    findLine: _lesson.findLine,
    sceneImage: widget.sceneImage,
    sceneAspectRatio: widget.sceneAspectRatio,
    correctSound: widget.correctSound,
  );

  Widget _imagePane() => _lesson.transfer != null
      ? _previewScene()
      : _card(
          child: Column(
            key: const ValueKey('english-reading-image-pane'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _lesson.scene,
                style: const TextStyle(color: _ink, fontSize: 16),
              ),
              const SizedBox(height: 10),
              _findPicture(),
            ],
          ),
        );

  Widget _introPane() {
    final intro = _lesson.intro ?? '그림을 살펴보고 영어를 들어 보자. 어떤 단서가 있는지 생각해 봐.';
    return Column(
      key: const ValueKey('english-reading-intro'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Icon(Icons.lightbulb_outline, color: _accent),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                '호롱이와 읽기 전에',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(intro),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const ValueKey('english-reading-start-script'),
            onPressed: () => _showTab(_ReadingTab.script),
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(_lesson.isNarrative ? '지문 읽기' : '대화 시작'),
          ),
        ),
      ],
    );
  }

  void _showTab(_ReadingTab next) {
    if (_tab == next) return;
    if (_listening) _cancelSpeech();
    setState(() {
      _tab = next;
      _speakingOpen = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || MediaQuery.sizeOf(context).width >= 750) return;
      final pane = _panelAnchor.currentContext;
      if (pane != null) Scrollable.ensureVisible(pane, alignment: 0);
    });
  }

  Widget _tabButton(_ReadingTab tab, String label, String key) {
    final selected = tab == _tab;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: OutlinedButton(
          key: ValueKey(key),
          onPressed: () => _showTab(tab),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: selected ? _accent : _ink,
            backgroundColor: selected ? const Color(0xffe1f4e9) : null,
            side: BorderSide(
              color: selected ? _accent : const Color(0xffcad4d2),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _readingPane() => KeyedSubtree(
    key: _panelAnchor,
    child: _card(
      child: Column(
        key: const ValueKey('english-reading-text-pane'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_tab == null)
            _introPane()
          else ...[
            Row(
              children: [
                _tabButton(
                  _ReadingTab.script,
                  '대본',
                  'english-reading-tab-script',
                ),
                const SizedBox(width: 8),
                _tabButton(
                  _ReadingTab.questions,
                  '문제·보기',
                  'english-reading-tab-questions',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Visibility(
              visible: _tab == _ReadingTab.script,
              maintainState: true,
              child: _scriptPane(),
            ),
            Visibility(
              visible: _tab == _ReadingTab.questions,
              maintainState: true,
              child: _questionPane(),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _scriptPane() => Column(
    key: const ValueKey('english-reading-script-pane'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            _lesson.isNarrative ? '영어 지문 읽기' : '영어로 읽기',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          OutlinedButton.icon(
            key: const ValueKey('english-reading-listen-all'),
            onPressed: () =>
                _play(Iterable.generate(_lesson.audioLines.length)),
            icon: Icon(_listening ? Icons.stop : Icons.volume_up_outlined),
            label: Text(_listening ? '읽어주기 멈춤' : '영어 전체 읽기'),
          ),
          Tooltip(
            message: _allMeanings(_lesson)
                ? '영어 한 문장씩 듣고 한국어 해석 듣기'
                : '문장별 해석 원고 준비 중',
            child: OutlinedButton.icon(
              key: const ValueKey('english-reading-listen-bilingual'),
              onPressed:
                  _allMeanings(_lesson) && widget.speakKoreanAtRate != null
                  ? () => _play(
                      Iterable.generate(_lesson.audioLines.length),
                      bilingual: true,
                    )
                  : null,
              icon: const Icon(Icons.translate),
              label: const Text('영어+해석 읽기'),
            ),
          ),
        ],
      ),
      if (_audioError) const Text('지금은 재생할 수 없어요. 글을 읽고 계속 풀 수 있어요.'),
      for (final (i, line) in _lesson.audioLines.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tileColor: _speakingLine == i
                ? const Color(0xffe5f4ec)
                : _lesson.scriptSpeakers.isEmpty
                ? null
                : _lesson.scriptSpeakers[i] == _lesson.scriptSpeakers.first
                ? const Color(0xffedf5ff)
                : const Color(0xfff9f3e7),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_lesson.scriptSpeakers.isNotEmpty)
                  Text(
                    _lesson.scriptSpeakers[i],
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                Text(
                  line,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    height: 1.45,
                  ),
                ),
              ],
            ),
            trailing: IconButton(
              key: ValueKey('english-reading-listen-$i'),
              tooltip: '${i + 1}번째 문장 읽어주기',
              onPressed: _listening ? null : () => _play([i]),
              icon: const Icon(Icons.volume_up_outlined),
            ),
          ),
        ),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: const Text('호롱이의 읽기 힌트'),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(_lesson.note),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton.icon(
          key: const ValueKey('english-reading-open-questions'),
          onPressed: () => _showTab(_ReadingTab.questions),
          icon: const Icon(Icons.quiz_outlined),
          label: const Text('문제 풀기'),
        ),
      ),
    ],
  );

  Widget _questionPane() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Column(
      key: const ValueKey('english-reading-question-pane'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_lesson.usesStationeryLadder)
          EnglishStationeryChoiceLadder(
            dialogueQuestion: _lesson.question,
            dialogueFeedback: _lesson.feedback,
            speakingPrompt: _lesson.speakingPrompt,
            speakingAnswers: _lesson.speakingAnswers,
            speechInput: widget.speechInput,
            onFinished: () => setState(() => _complete = true),
            onRestart: () => setState(() => _complete = false),
            correctSound: widget.correctSound,
            speak: widget.speak,
            readingActive: _listening || _tab != _ReadingTab.questions,
            onMicOpen: () {
              if (_listening) _cancelSpeech();
            },
          )
        else ...[
          Text(
            _lesson.question,
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          for (final (i, choice) in _lesson.choices.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                key: ValueKey('english-reading-answer-$i'),
                onPressed: _complete ? null : () => _choose(i),
                style: OutlinedButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  minimumSize: const Size.fromHeight(48),
                  disabledForegroundColor: i == _lesson.answer ? _accent : _ink,
                  disabledBackgroundColor: i == _lesson.answer
                      ? const Color(0xffe1f4e9)
                      : null,
                ),
                child: Text(choice),
              ),
            ),
          if (_speakingOpen && !_complete)
            ElementaryReadingSpeaking(
              prompt: _lesson.speakingPrompt!,
              accepted: _lesson.speakingAnswers,
              onCorrect: () => _choose(_lesson.answer),
              onClose: () => setState(() => _speakingOpen = false),
              speechInput: widget.speechInput,
            )
          else if (_lesson.speakingPrompt != null && !_complete)
            TextButton.icon(
              key: const ValueKey('english-reading-open-speech'),
              onPressed: () {
                if (_listening) _cancelSpeech();
                setState(() => _speakingOpen = true);
              },
              icon: const Icon(Icons.mic_none),
              label: const Text('영어로 말해보기 (선택)'),
            ),
          if (_selected != null)
            if (_complete)
              Semantics(
                liveRegion: true,
                child: TweenAnimationBuilder<double>(
                  key: const ValueKey('english-reading-correct'),
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  tween: Tween(begin: reduce ? 1 : .84, end: 1),
                  builder: (context, value, child) =>
                      Transform.scale(scale: value, child: child),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xffe1f4e9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: _accent,
                            size: 32,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text('정답이에요!\n${_lesson.feedback}')),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else
              Semantics(
                liveRegion: true,
                child: Text('다른 보기와 글 속 단서를 비교해서 다시 골라 봐요.'),
              ),
        ],
        if (_complete && _lesson.transfer != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton.icon(
              key: const ValueKey('english-reading-open-transfer'),
              icon: const Icon(Icons.explore_outlined),
              label: const Text('새 장면에서 써보기'),
              onPressed: _openTransfer,
            ),
          ),
        if (_complete && widget.onStageGame != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton.icon(
              key: const ValueKey('english-reading-stage-game'),
              onPressed: () {
                if (_listening) _cancelSpeech();
                widget.onStageGame!();
              },
              icon: const Icon(Icons.sports_esports_outlined),
              label: const Text('마무리 · 호롱이와 영어 미니게임'),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: _readingPaperTheme(Theme.of(context)),
    child: Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        title: Text('초등 ${_lesson.grade}학년 · ${_lesson.title}'),
        actions: [
          if (widget.speakAtRate != null)
            _readingSpeedButton(_speed, _changeSpeed),
        ],
      ),
      body: SafeArea(
        left: false,
        right: false,
        child: ElementaryEnglishSplit(
          material: _imagePane(),
          activity: _readingPane(),
          activityScrollKey: const ValueKey('english-reading-scroll'),
          materialKey: const ValueKey('english-reading-material'),
          activityKey: const ValueKey('english-reading-activity'),
        ),
      ),
    ),
  );
}
