import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_korean_vocabulary_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/duel/data/duel_word_question_factory.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/presentation/duel_create_screen.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_handwriting_pane.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

DuelQuestion _q(
  String id,
  String answer, {
  String prompt = 'p',
  List<String> accepted = const [],
}) => DuelQuestion(
  id: id,
  prompt: prompt,
  sentence: '',
  options: [answer, 'x', 'y', 'z'],
  correctIndex: 0,
  accepted: accepted,
);

Map<String, dynamic> _roomDoc(String subject, {String? mode}) => {
  'hostUid': 'h',
  'status': 'waiting',
  'subject': subject,
  'stageIds': ['s'],
  'stageTitles': ['t'],
  'questions': const [],
  'settingsLocked': true,
  'members': const {},
  'maxPlayers': 4,
  'answerMode': ?mode,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('방 설정 answerMode', () {
    test('값이 없는 예전 방은 객관식', () {
      final room = DuelRoom.fromDoc('r', _roomDoc('word'));
      expect(room.answerMode, DuelAnswerMode.choice);
      expect(DuelAnswerMode.fromWire(null), DuelAnswerMode.choice);
      expect(DuelAnswerMode.fromWire('weird'), DuelAnswerMode.choice);
    });

    test('국어 어휘·영어 단어 방은 필기 입력을 읽고 다른 과목은 객관식으로 둔다', () {
      expect(
        DuelRoom.fromDoc('r', _roomDoc('word', mode: 'handwriting')).answerMode,
        DuelAnswerMode.handwriting,
      );
      final kv = DuelRoom.fromDoc(
        'r',
        _roomDoc('koreanVocab', mode: 'handwriting'),
      );
      expect(kv.answerMode, DuelAnswerMode.handwriting);
      expect(kv.withQuestions(const []).answerMode, DuelAnswerMode.handwriting);
      expect(
        DuelRoom.fromDoc('r', _roomDoc('math', mode: 'handwriting')).answerMode,
        DuelAnswerMode.choice,
      );
      expect(DuelAnswerMode.handwriting.wire, 'handwriting');
    });

    test('필기 선택은 국어 어휘·영어 단어에만', () {
      for (final s in HomeworkSubject.values) {
        final ok =
            s == HomeworkSubject.koreanVocab || s == HomeworkSubject.word;
        expect(DuelAnswerMode.supports(s), ok, reason: s.name);
        expect(
          DuelAnswerMode.effective(s, DuelAnswerMode.handwriting),
          ok ? DuelAnswerMode.handwriting : DuelAnswerMode.choice,
        );
      }
    });

    test('객관식 문항의 다른 정답(accepted)은 직렬화 후에도 남는다', () {
      final q = _q('a', 'big', accepted: const ['large']);
      final back = DuelQuestion.fromMap(q.toMap());
      expect(back.accepted, ['large']);
      expect(back.isBuild, isFalse);
      expect(_q('b', 'cat').toMap().containsKey('accepted'), isFalse);
    });
  });

  group('채점 정규화', () {
    test('공백·대소문자·문장부호 무시', () {
      expect(DuelWrittenAnswer.accepts('  Apple ', ['apple']), isTrue);
      expect(DuelWrittenAnswer.accepts('ICE CREAM', ['ice-cream']), isTrue);
      expect(DuelWrittenAnswer.accepts("dont", ["don't"]), isTrue);
      expect(DuelWrittenAnswer.accepts('설 레 다.', ['설레다']), isTrue);
      expect(DuelWrittenAnswer.accepts('aple', ['apple']), isFalse);
      expect(DuelWrittenAnswer.accepts('  ', ['apple']), isFalse);
    });

    test('동의어도 맞다', () {
      final q = _q('a', 'big', accepted: const ['large', 'Big']);
      expect(DuelWrittenAnswer.answersOf(q), ['big', 'large']);
      expect(
        DuelWrittenAnswer.accepts('Large', DuelWrittenAnswer.answersOf(q)),
        isTrue,
      );
    });

    test('쓰기에 맞지 않는 문항 거르기', () {
      const w = HomeworkSubject.word;
      const k = HomeworkSubject.koreanVocab;
      expect(DuelWrittenAnswer.usable(_q('1', 'apple'), w), isTrue);
      expect(DuelWrittenAnswer.usable(_q('2', 'look after'), w), isTrue);
      expect(DuelWrittenAnswer.usable(_q('3', 'a/an'), w), isFalse);
      expect(DuelWrittenAnswer.usable(_q('4', 'run (away)'), w), isFalse);
      expect(DuelWrittenAnswer.usable(_q('5', '사과'), w), isFalse);
      expect(DuelWrittenAnswer.usable(_q('6', '가르치다'), k), isTrue);
      expect(DuelWrittenAnswer.usable(_q('7', '-하다'), k), isFalse);
      expect(DuelWrittenAnswer.usable(_q('8', '가다, 오다'), k), isFalse);
      expect(DuelWrittenAnswer.usable(_q('9', '7'), HomeworkSubject.math),
          isFalse);
      final ids = DuelWrittenAnswer.ambiguousIds([
        _q('a', 'big', prompt: '큰'),
        _q('b', 'large', prompt: '큰'),
        _q('c', 'cat', prompt: '고양이'),
        _q('d', 'cat', prompt: '고양이'),
      ]);
      expect(ids, {'a', 'b'});
    });

    test('도움말: 초성, 첫 글자와 글자 수', () {
      expect(
        DuelWrittenAnswer.hintOf('설레다', HomeworkSubject.koreanVocab),
        'ㅅ ㄹ ㄷ',
      );
      expect(
        DuelWrittenAnswer.hintOf('apple', HomeworkSubject.word),
        'a _ _ _ _  (5글자)',
      );
    });
  });

  group('실제 데이터로 필기 문항 거르기', () {
    test('국어 어휘', () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final roots = await DuelStageTrees.forSubject(
        HomeworkSubject.koreanVocab,
      );
      final stageIds = [for (final r in roots) ...r.leafIds];
      final pool = <DuelQuestion>[];
      for (final id in stageIds) {
        pool.addAll(
          DuelKoreanVocabularyQuestionFactory.build(
            stageId: id,
            entries: entries,
            rng: Random(1),
          ),
        );
      }
      final unique = {for (final q in pool) q.id: q}.values.toList();
      final notWritable = unique
          .where((q) => !DuelWrittenAnswer.usable(q, HomeworkSubject.koreanVocab))
          .length;
      final ambiguous = DuelWrittenAnswer.ambiguousIds(unique).length;
      // ignore: avoid_print
      print(
        'HW_REPORT koreanVocab stages=${stageIds.length} total=${unique.length} '
        'notWritable=$notWritable ambiguous=$ambiguous',
      );
      expect(unique.length - notWritable - ambiguous, greaterThan(0));

      final built = DuelQuestionFactory.build(
        subject: HomeworkSubject.koreanVocab,
        stageIds: stageIds.take(3).toList(),
        count: 10,
        seed: 7,
        koreanVocabularyEntries: entries,
        answerMode: DuelAnswerMode.handwriting,
      );
      expect(built, isNotEmpty);
      for (final q in built) {
        expect(
          DuelWrittenAnswer.usable(q, HomeworkSubject.koreanVocab),
          isTrue,
          reason: q.answerLabel,
        );
      }
    });

    test('영어 단어', () async {
      final themes = await wordRepository.loadThemes();
      final roots = await DuelStageTrees.forSubject(HomeworkSubject.word);
      final stageIds = [for (final r in roots) ...r.leafIds];
      final pool = <DuelQuestion>[];
      for (final id in stageIds) {
        pool.addAll(
          DuelWordQuestionFactory.build(
            stageId: id,
            rng: Random(1),
            themes: themes,
          ),
        );
      }
      final unique = {for (final q in pool) q.id: q}.values.toList();
      final notWritable = unique
          .where((q) => !DuelWrittenAnswer.usable(q, HomeworkSubject.word))
          .length;
      final ambiguous = DuelWrittenAnswer.ambiguousIds(unique).length;
      final withSyn = unique.where((q) => q.accepted.isNotEmpty).length;
      // ignore: avoid_print
      print(
        'HW_REPORT word stages=${stageIds.length} total=${unique.length} '
        'notWritable=$notWritable ambiguous=$ambiguous withSynonyms=$withSyn',
      );
      expect(unique.length - notWritable - ambiguous, greaterThan(0));

      final built = DuelQuestionFactory.build(
        subject: HomeworkSubject.word,
        stageIds: stageIds.take(3).toList(),
        count: 10,
        seed: 7,
        wordThemes: themes,
        answerMode: DuelAnswerMode.handwriting,
      );
      expect(built, isNotEmpty);
      for (final q in built) {
        expect(DuelWrittenAnswer.usable(q, HomeworkSubject.word), isTrue);
      }
      // 객관식 방은 거르지 않는다.
      final choice = DuelQuestionFactory.build(
        subject: HomeworkSubject.word,
        stageIds: stageIds.take(3).toList(),
        count: 10,
        seed: 7,
        wordThemes: themes,
      );
      expect(choice.length, greaterThanOrEqualTo(built.length));
    });
  });

  group('필기 칸 배치', () {
    Widget arena(Widget pane) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ko'),
      home: Scaffold(
        appBar: AppBar(
          toolbarHeight: 44,
          title: const Text('대전 중'),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(3),
            child: SizedBox(height: 3),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(flex: 10, child: SizedBox()),
                const SizedBox(width: 12),
                Expanded(
                  flex: 11,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: pane,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    for (final size in const [
      Size(640, 360),
      Size(800, 360),
      Size(740, 300),
      Size(1280, 800),
    ]) {
      for (final ink in [true, false]) {
        testWidgets('${size.width}x${size.height} ink=$ink 넘치지 않음', (
          tester,
        ) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            arena(
              DuelHandwritingPane(
                korean: true,
                enabled: true,
                inkAvailable: ink,
                onSubmit: (_) {},
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('duel-hw-submit')), findsOneWidget);
          expect(
            find.byKey(
              Key(ink ? 'duel-hw-ink-mode' : 'duel-hw-keyboard-mode'),
            ),
            findsOneWidget,
          );
        });
      }
    }

    testWidgets('인식 글자를 고친 뒤 제출', (tester) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? submitted;
      await tester.pumpWidget(
        arena(
          DuelHandwritingPane(
            korean: false,
            enabled: true,
            inkAvailable: true,
            onSubmit: (v) => submitted = v,
          ),
        ),
      );
      final submit = find.byKey(const Key('duel-hw-submit'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.enterText(find.byKey(const Key('duel-hw-field')), 'Apple ');
      await tester.pump();
      await tester.tap(submit);
      await tester.pump();
      expect(submitted, 'Apple');
      // 자판으로 바꾸기
      await tester.tap(find.byKey(const Key('duel-hw-toggle')));
      await tester.pump();
      expect(find.byKey(const Key('duel-hw-keyboard-mode')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('답하기 고르기 칩', (tester) async {
      var mode = DuelAnswerMode.choice;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => DuelAnswerModePicker(
                value: mode,
                onChanged: (m) => setState(() => mode = m),
              ),
            ),
          ),
        ),
      );
      expect(find.text('객관식'), findsOneWidget);
      expect(find.text('필기 입력'), findsOneWidget);
      await tester.tap(find.byKey(const Key('duel-answer-mode-handwriting')));
      await tester.pump();
      expect(mode, DuelAnswerMode.handwriting);
    });
  });
}
