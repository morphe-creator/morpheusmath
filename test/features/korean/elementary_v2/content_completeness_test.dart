import 'dart:io';

import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter_test/flutter_test.dart';

const _banned = [
  '클레어', '엘리아', '무명', '홍련', '고양이',
  'TODO', 'TBD', 'FIXME', 'xxx', 'XXX', '자리표시', '임시 문구', '임시문구',
  'lorem', 'dummy', 'placeholder', '은설', '흑설', 'ColorBurst', '컬러버스트',
];

Iterable<String> _chapterStrings(ElemKoChapter ch) sync* {
  yield ch.id;
  yield ch.title;
  yield ch.unitCode;
  yield ch.unitLabel;
  yield ch.playHint;
  yield ch.cardName;
  yield ch.cardCaption;
  yield ch.orbReasonOrDefault;
  yield ch.rewardSaysOrDefault;
  yield* ch.learnedWords;
  for (final s in ch.stories) {
    yield s.title;
    yield s.narration;
    yield s.question;
    yield s.promptBefore;
    yield s.promptAfter;
    yield s.fullSentence;
    for (final c in s.choices) {
      yield c.word;
      yield c.reactionNarration;
      yield c.horongSays;
    }
  }
  for (final it in ch.sentences) {
    yield it.pictureHint;
    yield* it.answer;
    for (final blocks in it.pool.values) {
      yield* blocks;
    }
    yield* it.oddNotes.keys;
    yield* it.oddNotes.values;
  }
  for (final it in ch.detectives) {
    yield it.clue;
    yield* it.lines;
    yield it.correctPunct;
    yield* it.lineOops.values;
    yield* it.punctOops.values;
    yield it.punctWhy;
    if (it.solvedSays != null) yield it.solvedSays!;
  }
}

void main() {
  test('전 24단원이 단원 지도 순서대로 있고 번호·id가 겹치지 않는다', () {
    expect(kElemKoChapters.length, 24);
    expect(kElemKoTerms.map((t) => t.code), ['1-1', '1-2', '2-1', '2-2']);
    final codes = [
      for (final t in kElemKoTerms)
        for (var u = 1; u <= 6; u++) '${t.code}-0$u',
    ];
    expect(kElemKoChapters.map((c) => c.unitCode).toList(), codes);
    expect(kElemKoChapters.map((c) => c.id).toSet().length, 24);
    for (final t in kElemKoTerms) {
      for (final c in t.chapters) {
        expect(c.unitCode.startsWith('${t.code}-'), isTrue, reason: c.unitCode);
        // GradeRewardPolicy 정규식 ^(초|중|고)(\d) 와 학년이 맞아야 한다.
        expect(c.id.startsWith('초${t.grade}-kor-'), isTrue, reason: c.id);
        expect(c.unitLabel, '${t.label} ${int.parse(c.unitCode.substring(4))}단원');
      }
    }
    expect(kForestPicnicChapter.stories, same(kStoryScenes));
    expect(elemKoChapterByCode('2-1-03'), same(kConnectorChapter));
  });

  test('단원 지도 md·docx 번호·제목과 코드가 같다', () {
    final md = File('docs/elementary_korean/초12_국어_단원지도.md').readAsStringSync();
    final rows = RegExp(r'^\| (\d-\d-\d\d) \| ([^|]+) \|', multiLine: true).allMatches(md).toList();
    expect(rows.length, 24);
    for (final m in rows) {
      final ch = elemKoChapterByCode(m.group(1)!);
      expect(ch, isNotNull, reason: m.group(1));
      expect(ch!.title, m.group(2)!.trim(), reason: m.group(1));
    }
    expect(md.contains('| 예정 |'), isFalse, reason: '모든 단원이 채워졌으면 상태가 예정으로 남지 않는다');
    expect(File('docs/elementary_korean/초12_국어_단원지도.docx').existsSync(), isTrue);
  });

  test('챕터 고르기 잠금 규칙: 학기 첫 단원은 열림, 앞 단원을 마치면 다음이 열린다', () {
    final t = kElemKoTerms[2];
    expect(elemKoUnitState(t, 0, {}), ElemKoUnitState.open);
    expect(elemKoUnitState(t, 1, {}), ElemKoUnitState.locked);
    expect(elemKoUnitState(t, 1, {t.chapters[0].id}), ElemKoUnitState.open);
    expect(elemKoUnitState(t, 0, {t.chapters[0].id}), ElemKoUnitState.done);
    expect(elemKoUnitState(t, 5, {}, unlockAll: true), ElemKoUnitState.open);
  });

  test('각 챕터 놀이 문항이 3개 이상이고 빈 자리표시가 없다', () {
    for (final ch in [...kElemKoChapters, ...kElemKoPlusTerm.chapters]) {
      expect(ch.stories.length, greaterThanOrEqualTo(3), reason: ch.unitCode);
      expect(ch.sentences.length, greaterThanOrEqualTo(3), reason: ch.unitCode);
      expect(ch.detectives.length, greaterThanOrEqualTo(3), reason: ch.unitCode);
      expect(ch.learnedWords.length, greaterThanOrEqualTo(3), reason: ch.unitCode);
      expect(ch.title, isNotEmpty);
      expect(ch.cardName, isNotEmpty);
      expect(ch.stories.length, ChapterResult.step1Total, reason: ch.unitCode);
      expect(ch.sentences.length, ChapterResult.step2Total, reason: ch.unitCode);
      expect(ch.detectives.length, ChapterResult.step3Total, reason: ch.unitCode);
      for (final s in ch.stories) {
        expect(s.choices.map((c) => c.word).toSet().length, s.choices.length, reason: '${ch.unitCode} 선택지 중복');
        expect(s.choices.length, greaterThanOrEqualTo(3), reason: '${ch.unitCode} ${s.title}');
        expect(s.choices.where((c) => c.correct), hasLength(1));
        expect(s.narration.trim(), isNotEmpty);
        expect(s.question.trim(), isNotEmpty);
        expect(s.fullSentence.trim(), isNotEmpty);
      }
      for (final it in ch.sentences) {
        expect(it.answer, hasLength(4));
        expect(it.pool.length, 4);
        final all = [for (final k in BlockKind.values) ...it.pool[k]!];
        expect(all.toSet().length, all.length, reason: '${ch.unitCode} 블록 중복');
        for (final b in all.where((b) => !it.answer.contains(b))) {
          expect(it.oddNotes[b], isNotNull, reason: '${ch.unitCode} 엉뚱 블록 힌트 없음: $b');
        }
        for (final kind in BlockKind.values) {
          expect(it.pool[kind]!.length, greaterThanOrEqualTo(3), reason: '${ch.unitCode} $kind');
          expect(it.pool[kind], contains(it.answer[kind.index]));
        }
      }
      for (final it in ch.detectives) {
        expect(it.lines.length, greaterThanOrEqualTo(3));
        expect(it.correctLine, inInclusiveRange(0, it.lines.length - 1));
        expect(kPunctMarks, contains(it.correctPunct));
        for (var i = 0; i < it.lines.length; i++) {
          if (i != it.correctLine) expect(it.lineOops[i], isNotNull, reason: '${ch.unitCode} 대사 반응 없음');
        }
        for (final p in kPunctMarks.where((p) => p != it.correctPunct)) {
          expect(it.punctOops[p], isNotNull, reason: '${ch.unitCode} 부호 반응 없음');
        }
      }
      for (final text in _chapterStrings(ch)) {
        expect(text.trim(), isNotEmpty, reason: ch.unitCode);
        for (final bad in _banned) {
          expect(text.contains(bad), isFalse, reason: '${ch.unitCode} 금지 문구 "$bad": $text');
        }
      }
    }
  });

  test('03 정답 마무리는 다람쥐를 달래는 장면이다', () {
    final first = kDetectiveItems.first;
    expect(first.solvedArt, ArtScene.squirrelComforted);
    expect(first.solvedMood, Mood.smile);
    expect(first.solvedSays, contains('미소'));
  });
}
