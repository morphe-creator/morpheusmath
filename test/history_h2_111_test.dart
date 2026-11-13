import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_111.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_112.dart';

void main() {
  test('연습·개념 퀴즈 보기는 다시 불러도 같은 자리이고 정답 글자가 유지된다', () {
    const topicId = 'HST2-111-01';
    final original = HistoryPracticeH2111.forTopic(topicId);
    final first = HistoryPractice.forTopic(topicId);
    final second = HistoryPractice.forTopic(topicId);
    expect(first, isNotEmpty);
    expect(first.length, original.length);
    expect(
      first.map((e) => e.choices.toList()),
      second.map((e) => e.choices.toList()),
    );
    expect(
      first.map((e) => e.correctIndex),
      second.map((e) => e.correctIndex),
    );
    for (var i = 0; i < original.length; i++) {
      expect(
        first[i].choices[first[i].correctIndex],
        original[i].choices[original[i].correctIndex],
      );
    }

    final memoryA = HistoryMemory.forTopic(topicId);
    final memoryB = HistoryMemory.forTopic(topicId);
    expect(memoryA, isNotNull);
    expect(memoryA!.quizzes, isNotEmpty);
    expect(
      memoryA.quizzes.map((e) => e.choices.toList()),
      memoryB!.quizzes.map((e) => e.choices.toList()),
    );
    expect(
      memoryA.quizzes.map((e) => e.correctIndex),
      memoryB.quizzes.map((e) => e.correctIndex),
    );
  });

  test('역사 다음 단원은 개념 다음 연습, 연습 다음 주제 개념이다', () {
    expect(HistoryForest.nextPlayableId('HST2-111-01-T'), 'HST2-111-01-P');
    expect(HistoryForest.nextPlayableId('HST2-111-01-P'), 'HST2-111-02-T');
    expect(HistoryForest.nextCtaLabel('HST2-111-01-T'), '연습하기');
    expect(HistoryForest.nextCtaLabel('HST2-111-01-P'), '다음 개념');
    expect(HistoryForest.nextPlayableId('HST2-642-04-P'), isNull);
  });

  test('중등·고등 트리가 갈라진다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-111'));
    expect(HistoryTree.foundation.zoneIds, isNot(contains('hs-111')));
    expect(HistoryTree.standard.zoneIds, contains('hs-111'));
    expect(HistoryTree.standard.zoneIds, isNot(contains('h2-111')));
  });

  test('역사② 1-1-1 세 토픽이 개념·연습 쌍이다', () {
    for (final id in ['HST2-111-01', 'HST2-111-02', 'HST2-111-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
      }
      final items = HistoryPracticeH2111.forTopic(id);
      expect(items.length, greaterThanOrEqualTo(6), reason: id);
    }
  });

  test('청동기 [내용]: 생활 문항·제정일치·고인돌 보기별 해설', () {
    final p2 = HistoryPracticeH2111.forTopic('HST2-111-02');
    expect(p2.first.question.contains('생활'), isTrue);
    expect(p2.first.question.contains('벼농사'), isFalse);
    final theocracy = p2.firstWhere(
      (q) => q.question.contains('제정일치') || q.choices.contains('제정일치'),
    );
    expect(theocracy.why.contains('골품'), isTrue);
    expect(theocracy.why.contains('사출도'), isTrue);
    expect(theocracy.why.contains('제정 분리'), isTrue);
    final dolmen = p2.firstWhere((q) => q.choices.contains('고인돌'));
    expect(dolmen.why.contains('굴식'), isTrue);
    expect(dolmen.why.contains('적석목곽'), isTrue);
    expect(dolmen.why.contains('오층석탑'), isTrue);
    for (final page in HistoryPages.forTopic('HST2-111-02')) {
      expect(page.points.contains('한 칸'), isFalse, reason: page.title);
      expect(page.story.contains('한 상자'), isFalse, reason: page.title);
    }
  });

  test('고조선 [내용]: 8조법·표지 유물·연도 보기별 해설', () {
    final p3 = HistoryPracticeH2111.forTopic('HST2-111-03');
    expect(
      p3.any((q) => q.why.contains('경국대전') && q.why.contains('반량전')),
      isTrue,
    );
    expect(
      p3.any((q) => q.why.contains('세형') && q.why.contains('빗살무늬')),
      isTrue,
    );
    expect(
      p3.any(
        (q) =>
            q.why.contains('노비') &&
            q.why.contains('1책 12법') &&
            q.why.contains('상해'),
      ),
      isTrue,
    );
    expect(
      p3.any(
        (q) =>
            q.question.contains('멸망 연도') &&
            q.why.contains('신라') &&
            q.why.contains('194'),
      ),
      isTrue,
    );
    for (final page in HistoryPages.forTopic('HST2-111-03')) {
      expect(page.points.contains('한 칸'), isFalse, reason: page.title);
      expect(page.story.contains('한 상자'), isFalse, reason: page.title);
      expect(
        (page.glossary ?? '').contains('한 칸'),
        isFalse,
        reason: page.title,
      );
    }
  });

  test('구석기·신석기 문항은 명칭이 아니라 방식·생활을 묻는다', () {
    final p1 = HistoryPracticeH2111.forTopic('HST2-111-01');
    expect(p1.first.question.contains('돌을 사용한 방식'), isTrue);
    expect(p1.first.question.contains('이름'), isFalse);
    expect(
      p1.any((q) => q.question.contains('주먹도끼') && q.question.contains('이름')),
      isFalse,
    );
    expect(p1.length, 12);
  });

  test('1-1-1 함정: 움집·세형 동검·12배', () {
    final p1 = HistoryPracticeH2111.forTopic('HST2-111-01');
    expect(
      p1.any(
        (q) => q.choices.any((c) => c.contains('움집')) && q.why.contains('막집'),
      ),
      isTrue,
    );
    final p3 = HistoryPracticeH2111.forTopic('HST2-111-03');
    expect(p3.any((q) => q.why.contains('세형')), isTrue);
    expect(p3.any((q) => q.why.contains('12배')), isTrue);
  });

  test('역사② 1-1-2 세 토픽이 개념·연습 쌍이다', () {
    for (final id in ['HST2-112-01', 'HST2-112-02', 'HST2-112-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      final items = HistoryPractice.forTopic(id);
      expect(items.length, greaterThanOrEqualTo(6), reason: id);
    }
  });

  test('1-1-2 함정: 청동↔철, 영고≠동맹, 목지국=마한', () {
    final p1 = HistoryPractice.forTopic('HST2-112-01');
    expect(
      p1.any((q) => q.why.contains('철') && q.question.contains('청동')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-112-02');
    expect(p2.any((q) => q.why.contains('영고') && q.why.contains('동맹')), isTrue);
    expect(
      p2.any((q) => q.why.contains('12배') && q.why.contains('부여')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-112-03');
    expect(
      p3.any(
        (q) => q.why.contains('마한') && q.choices.any((c) => c.contains('목지국')),
      ),
      isTrue,
    );
    expect(p3.any((q) => q.why.contains('제정')), isTrue);
  });

  test('첫 다섯 주제는 주제별 10문항 이상이며 보기와 정답이 유효하다', () {
    const ids = [
      'HST2-111-01',
      'HST2-111-02',
      'HST2-111-03',
      'HST2-112-01',
      'HST2-112-02',
    ];
    for (final id in ids) {
      final items = HistoryPractice.forTopic(id);
      expect(items.length, greaterThanOrEqualTo(10), reason: id);
      for (final item in items) {
        expect(item.choices.length, 4, reason: item.id);
        expect(item.choices.toSet().length, 4, reason: '${item.id} 보기 중복');
        expect(item.correctIndex, inInclusiveRange(0, 3), reason: item.id);
      }
    }
  });

  test('보기 순서를 섞어도 정답과 해설 번호가 함께 이동하고, 다시 불러도 자리가 같다', () {
    const marks = ['①', '②', '③', '④'];
    const topicIds = [
      'HST2-111-01',
      'HST2-111-02',
      'HST2-111-03',
      'HST2-112-01',
      'HST2-112-02',
    ];
    final raw = [
      for (final id in topicIds)
        ...(id.startsWith('HST2-111')
            ? HistoryPracticeH2111.forTopic(id)
            : HistoryPracticeH2112.forTopic(id)),
    ];
    final rawById = {for (final item in raw) item.id: item};
    var moved = 0;

    for (final id in topicIds) {
      final first = HistoryPractice.forTopic(id);
      final second = HistoryPractice.forTopic(id);
      expect(
        first.map((e) => e.choices.toList()),
        second.map((e) => e.choices.toList()),
        reason: '$id 보기 자리 고정',
      );
      for (final item in first) {
        final source = rawById[item.id]!;
        expect(
          item.choices[item.correctIndex],
          source.choices[source.correctIndex],
          reason: '${item.id} 정답 보존',
        );
        if (item.why.contains('정답은 ')) {
          expect(
            item.why.contains('정답은 ${marks[item.correctIndex]}'),
            isTrue,
            reason: '${item.id} 해설 번호',
          );
        }
        if (item.choices.join('|') != source.choices.join('|')) {
          moved += 1;
        }
      }
    }
    expect(moved, greaterThan(0));
  });

  test('첫 다섯 주제의 확인된 사실·표현 오류가 다시 들어오지 않는다', () {
    final bronzeWhy = HistoryPracticeH2111.forTopic(
      'HST2-111-02',
    ).map((item) => item.why).join('\n');
    expect(bronzeWhy.contains('적석목곽분은 나무 덧널 주위에 돌을 쌓은 신라'), isTrue);
    expect(bronzeWhy.contains('고구려 초기의 무덤'), isFalse);
    expect(bronzeWhy.contains('통일 신라 이후 불교 건축'), isFalse);

    final ironMemory = HistoryMemory.forTopic('HST2-112-01')!;
    expect(ironMemory.quizzes.any((q) => q.why.contains('청동기와 철기에도')), isTrue);

    final buyeoGoguryeoPages = HistoryPages.forTopic('HST2-112-02');
    final text = [
      for (final page in buyeoGoguryeoPages) page.points,
      for (final page in buyeoGoguryeoPages) page.story,
    ].join('\n');
    expect(text.contains('장가갈 집'), isFalse);
    expect(text.contains('초기 왕가 = 소노부'), isTrue);
    expect(text.contains('절도죄는 부여 12배 배상'), isTrue);
  });
  test('다음 다섯 주제도 주제별 10문항 이상이며 보기가 유효하다', () {
    for (final id in const [
      'HST2-112-03',
      'HST2-121-01',
      'HST2-121-02',
      'HST2-121-03',
      'HST2-122-01',
    ]) {
      final items = HistoryPractice.forTopic(id);
      expect(items.length, greaterThanOrEqualTo(10), reason: id);
      for (final item in items) {
        expect(item.choices.length, 4, reason: item.id);
        expect(item.choices.toSet().length, 4, reason: '${item.id} 보기 중복');
        expect(item.correctIndex, inInclusiveRange(0, 3), reason: item.id);
      }
    }
  });
  test('다음 다섯 주제의 확인된 오류와 과도한 단정이 다시 들어오지 않는다', () {
    String pageText(String id) => HistoryPages.forTopic(id)
        .expand((page) => [page.points, page.story, page.glossary ?? ''])
        .join('\n');
    final east = pageText('HST2-112-03');
    final goguryeo = pageText('HST2-121-01');
    final baekje = pageText('HST2-121-02');
    final peak = pageText('HST2-122-01');
    expect(east.contains('여자아이를 데려와 키우고'), isFalse);
    expect(east.contains('5월·10월 제천 행사'), isTrue);
    expect(goguryeo.contains('옥저·동예 정복'), isFalse);
    expect(goguryeo.contains('형제가 아니라 아들이 왕위를 받습니다'), isFalse);
    expect(goguryeo.contains('동생 산상왕'), isTrue);
    expect(baekje.contains('기원전 17년'), isFalse);
    expect(baekje.contains('기원전 18년'), isTrue);
    expect(baekje.contains('고이왕이 목지국을 병합합니다'), isFalse);
    expect(peak.contains('중국과 나란히 서겠다는 말'), isFalse);
  });

  test('역사② 1-2-1 세 토픽이 개념·연습 쌍이다', () {
    for (final id in ['HST2-121-01', 'HST2-121-02', 'HST2-121-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      final items = HistoryPractice.forTopic(id);
      expect(items.length, greaterThanOrEqualTo(6), reason: id);
    }
  });

  test('1-2-1 함정: 상속 원칙과 산상왕, 고국원왕, 박석김, 광개토대왕', () {
    final p1 = HistoryPractice.forTopic('HST2-121-01');
    expect(
      p1.any((q) => q.why.contains('동생 산상왕') && q.question.contains('왕위')),
      isTrue,
    );
    expect(
      p1.any((q) => q.why.contains('고국원왕') && q.question.contains('전사')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-121-03');
    expect(
      p3.any(
        (q) => q.why.contains('이씨') && q.choices.any((c) => c.contains('김')),
      ),
      isTrue,
    );
    expect(
      p3.any((q) => q.why.contains('광개토') && q.why.contains('근초고')),
      isTrue,
    );
  });

  test('역사② 1-2-2 세 토픽이 개념·연습 쌍이다', () {
    for (final id in ['HST2-122-01', 'HST2-122-02', 'HST2-122-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('1-2-2 함정: 평양≠국내성, 웅진≠사비, 성왕≠무령, 마립간≠왕', () {
    final p1 = HistoryPractice.forTopic('HST2-122-01');
    expect(
      p1.any((q) => q.why.contains('평양') && q.why.contains('국내성')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-122-02');
    expect(p2.any((q) => q.why.contains('웅진') && q.why.contains('사비')), isTrue);
    expect(
      p2.any((q) => q.why.contains('마립간') && q.choices.contains('왕')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-122-03');
    expect(
      p3.any((q) => q.why.contains('성왕') && q.why.contains('무령왕')),
      isTrue,
    );
  });

  test('역사② 1-3-1 세 토픽이 개념·연습 쌍이다', () {
    for (final id in ['HST2-131-01', 'HST2-131-02', 'HST2-131-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('1-3-1 함정: 황룡사=신라, 대향로=도교, 스에키=가야, 혜자≠담징', () {
    final p1 = HistoryPractice.forTopic('HST2-131-01');
    expect(
      p1.any((q) => q.question.contains('황룡사') && q.why.contains('신라')),
      isTrue,
    );
    expect(
      p1.any((q) => q.why.contains('도교') && q.question.contains('대향로')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-131-03');
    expect(
      p3.any((q) => q.why.contains('가야') && q.question.contains('스에키')),
      isTrue,
    );
    expect(p3.any((q) => q.why.contains('혜자') && q.why.contains('담징')), isTrue);
  });

  test('역사② 2-1-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-211'));
    for (final id in ['HST2-211-01', 'HST2-211-02', 'HST2-211-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('2-1-1 함정: 복속 거절, 살수≠안시성, 을지문덕, 당 태종', () {
    final p1 = HistoryPractice.forTopic('HST2-211-01');
    expect(
      p1.any((q) => q.why.contains('거절') && q.question.contains('복속')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-211-02');
    expect(
      p2.any((q) => q.why.contains('612') && q.why.contains('안시성')),
      isTrue,
    );
    expect(p2.any((q) => q.choices.contains('을지문덕')), isTrue);
    final p3 = HistoryPractice.forTopic('HST2-211-03');
    expect(
      p3.any((q) => q.question.contains('안시성') || q.choices.contains('안시성')),
      isTrue,
    );
  });

  test('역사② 2-1-2 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-212'));
    for (final id in ['HST2-212-01', 'HST2-212-02', 'HST2-212-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('2-1-2 함정: 백강=왜, 대동강 이남, 지배층=고구려계', () {
    final p1 = HistoryPractice.forTopic('HST2-212-01');
    expect(
      p1.any((q) => q.why.contains('왜') && q.question.contains('백강')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-212-02');
    expect(p2.any((q) => q.why.contains('대동강')), isTrue);
    final p3 = HistoryPractice.forTopic('HST2-212-03');
    expect(
      p3.any((q) => q.why.contains('말갈') && q.why.contains('고구려')),
      isTrue,
    );
  });

  test('역사② 2-2-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-221'));
    for (final id in ['HST2-221-01', 'HST2-221-02', 'HST2-221-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('2-2-1 함정: 진골≠성골, 시중≠상대등, 무왕≠문왕', () {
    final p1 = HistoryPractice.forTopic('HST2-221-01');
    expect(p1.any((q) => q.why.contains('진골') && q.why.contains('성골')), isTrue);
    final p2 = HistoryPractice.forTopic('HST2-221-02');
    expect(
      p2.any((q) => q.why.contains('시중') && q.why.contains('상대등')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-221-03');
    expect(p3.any((q) => q.why.contains('무왕') && q.why.contains('문왕')), isTrue);
  });

  test('역사② 2-2-2 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-222'));
    for (final id in ['HST2-222-01', 'HST2-222-02', 'HST2-222-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('2-2-2 함정: 김헌창≠농민, 선종, 거란≠여진', () {
    final p1 = HistoryPractice.forTopic('HST2-222-01');
    expect(
      p1.any((q) => q.why.contains('원종') && q.why.contains('김헌창')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-222-02');
    expect(p2.any((q) => q.choices.contains('선종')), isTrue);
    final p3 = HistoryPractice.forTopic('HST2-222-03');
    expect(p3.any((q) => q.why.contains('거란') && q.why.contains('여진')), isTrue);
  });

  test('역사② 2-3-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-231'));
    for (final id in ['HST2-231-01', 'HST2-231-02', 'HST2-231-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('2-3-1 함정: 선종≠교종, 주자감≠국학, 신라방≠신라소', () {
    final p1 = HistoryPractice.forTopic('HST2-231-01');
    expect(p1.any((q) => q.why.contains('선종') && q.why.contains('교종')), isTrue);
    final p2 = HistoryPractice.forTopic('HST2-231-02');
    expect(
      p2.any((q) => q.why.contains('주자감') && q.why.contains('국학')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-231-03');
    expect(
      p3.any((q) => q.why.contains('신라방') && q.why.contains('신라소')),
      isTrue,
    );
  });

  test('역사② 3-1-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-311'));
    for (final id in ['HST2-311-01', 'HST2-311-02', 'HST2-311-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-1-1 함정: 신라≠후백제, 고구려≠고조선, 최승로≠쌍기', () {
    final p1 = HistoryPractice.forTopic('HST2-311-01');
    expect(
      p1.any((q) => q.why.contains('신라') && q.why.contains('후백제')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-311-02');
    expect(
      p2.any((q) => q.why.contains('고구려') && q.why.contains('고조선')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-311-03');
    expect(
      p3.any((q) => q.why.contains('최승로') && q.why.contains('쌍기')),
      isTrue,
    );
  });

  test('역사② 3-1-2 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-312'));
    for (final id in ['HST2-312-01', 'HST2-312-02', 'HST2-312-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-1-2 함정: 2성≠3성, 주현군≠주진군, 잡과≠승과', () {
    final p1 = HistoryPractice.forTopic('HST2-312-01');
    expect(p1.any((q) => q.why.contains('2성') && q.why.contains('3성')), isTrue);
    final p2 = HistoryPractice.forTopic('HST2-312-02');
    expect(
      p2.any((q) => q.why.contains('주진군') && q.why.contains('주현군')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-312-03');
    expect(p3.any((q) => q.why.contains('잡과') && q.why.contains('승과')), isTrue);
  });

  test('역사② 3-1-3 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-313'));
    for (final id in ['HST2-313-01', 'HST2-313-02', 'HST2-313-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-1-3 함정: 김부식≠이자겸, 이의방≠이의민, 정방≠중방', () {
    final p1 = HistoryPractice.forTopic('HST2-313-01');
    expect(
      p1.any((q) => q.why.contains('김부식') && q.why.contains('이자겸')),
      isTrue,
    );
    final p2 = HistoryPractice.forTopic('HST2-313-02');
    expect(
      p2.any((q) => q.why.contains('이의방') && q.why.contains('이의민')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-313-03');
    expect(p3.any((q) => q.why.contains('정방') && q.why.contains('중방')), isTrue);
  });

  test('역사② 3-2-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-321'));
    for (final id in ['HST2-321-01', 'HST2-321-02', 'HST2-321-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-2-1 함정: 거란≠송, 양규≠강조, 일본≠여진', () {
    final p1 = HistoryPractice.forTopic('HST2-321-01');
    expect(p1.any((q) => q.why.contains('거란') && q.why.contains('송')), isTrue);
    expect(p1.any((q) => q.why.contains('양규') && q.why.contains('강조')), isTrue);
    final p3 = HistoryPractice.forTopic('HST2-321-03');
    expect(p3.any((q) => q.why.contains('일본') && q.why.contains('여진')), isTrue);
  });

  test('역사② 3-2-2 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-322'));
    for (final id in ['HST2-322-01', 'HST2-322-02', 'HST2-322-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-2-2 함정: 거란≠여진, 강화도≠개경, 삼별초≠별무반', () {
    final p1 = HistoryPractice.forTopic('HST2-322-01');
    expect(p1.any((q) => q.why.contains('거란') && q.why.contains('여진')), isTrue);
    expect(
      p1.any((q) => q.why.contains('강화도') && q.why.contains('개경')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-322-03');
    expect(
      p3.any((q) => q.why.contains('삼별초') && q.why.contains('별무반')),
      isTrue,
    );
  });

  test('역사② 3-3-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-331'));
    for (final id in ['HST2-331-01', 'HST2-331-02', 'HST2-331-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-3-1 함정: 전하≠폐하, 음서≠과거, 권문세족≠신진 사대부', () {
    final p1 = HistoryPractice.forTopic('HST2-331-01');
    expect(p1.any((q) => q.why.contains('전하') && q.why.contains('폐하')), isTrue);
    final p2 = HistoryPractice.forTopic('HST2-331-02');
    expect(p2.any((q) => q.why.contains('음서') && q.why.contains('과거')), isTrue);
    expect(
      p2.any((q) => q.why.contains('권문세족') && q.why.contains('신진 사대부')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-331-03');
    expect(
      p3.any((q) => q.why.contains('권문세족') && q.why.contains('신진 사대부')),
      isTrue,
    );
  });

  test('역사② 3-3-2 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-332'));
    for (final id in ['HST2-332-01', 'HST2-332-02', 'HST2-332-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-3-2 함정: 왜구≠홍건적, 정몽주≠정도전', () {
    final p2 = HistoryPractice.forTopic('HST2-332-02');
    expect(
      p2.any((q) => q.why.contains('왜구') && q.why.contains('홍건적')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-332-03');
    expect(
      p3.any((q) => q.why.contains('정몽주') && q.why.contains('정도전')),
      isTrue,
    );
  });

  test('역사② 3-4-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-341'));
    for (final id in ['HST2-341-01', 'HST2-341-02', 'HST2-341-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('3-4-1 함정: 백정 고려≠조선, 의천≠지눌, 삼국사기≠삼국유사, 경천사 원≠송', () {
    final p1 = HistoryPractice.forTopic('HST2-341-01');
    expect(p1.any((q) => q.why.contains('고려') && q.why.contains('조선')), isTrue);
    final p2 = HistoryPractice.forTopic('HST2-341-02');
    expect(p2.any((q) => q.why.contains('의천') && q.why.contains('지눌')), isTrue);
    expect(
      p2.any((q) => q.why.contains('삼국사기') && q.why.contains('삼국유사')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-341-03');
    expect(p3.any((q) => q.why.contains('원') && q.why.contains('송')), isTrue);
  });

  test('역사② 4-1-1 세 토픽이 개념·연습 쌍이다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-411'));
    for (final id in ['HST2-411-01', 'HST2-411-02', 'HST2-411-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in pages) {
        expect(p.points.contains('^'), isFalse);
        expect(p.story.contains('^'), isFalse);
        expect((p.glossary ?? '').trim(), isNotEmpty, reason: '$id 용어정리');
      }
      expect(
        HistoryPractice.forTopic(id).length,
        greaterThanOrEqualTo(6),
        reason: id,
      );
    }
  });

  test('4-1-1 함정: 호패법 태종≠세종, 관찰사≠수령, 3포≠무역소', () {
    final p1 = HistoryPractice.forTopic('HST2-411-01');
    expect(p1.any((q) => q.why.contains('태종') && q.why.contains('세종')), isTrue);
    final p2 = HistoryPractice.forTopic('HST2-411-02');
    expect(
      p2.any((q) => q.why.contains('관찰사') && q.why.contains('수령')),
      isTrue,
    );
    final p3 = HistoryPractice.forTopic('HST2-411-03');
    expect(
      p3.any((q) => q.why.contains('3포') && q.why.contains('무역소')),
      isTrue,
    );
  });

  test('고등한국사 DualPane이 앱 카탈로그에 연결된다', () {
    const ids = [
      'HST1-111-01',
      'HST1-121-01',
      'HST1-131-01',
      'HST1-134-03',
    ];
    for (final id in ids) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue, reason: id);
      expect(HistoryForest.byId('$id-P')?.playable, isTrue, reason: id);
      final pages = HistoryPages.forTopic(id);
      expect(pages.length, greaterThanOrEqualTo(5), reason: id);
      final items = HistoryPractice.forTopic(id);
      expect(items.length, greaterThanOrEqualTo(6), reason: id);
      expect(HistoryMemory.forTopic(id), isNotNull, reason: id);
      final blob = [
        for (final p in pages) '${p.points}\n${p.story}\n${p.glossary ?? ''}',
        for (final q in items) q.why,
      ].join('\n');
      expect(blob.contains('혼동하지 않습니다'), isFalse, reason: id);
      expect(blob.contains('시험에서 구분'), isFalse, reason: id);
      expect(blob.contains('꼭 구분하기'), isFalse, reason: id);
    }
    expect(
      HistoryPages.forTopic('HST1-131-01')
          .any((p) => p.story.contains('[조심하기]')),
      isTrue,
    );
  });

  test('중등한국사 4-2-1부터 6-4-2까지 앱에 연결된다', () {
    expect(HistoryTree.foundation.zoneIds, contains('h2-421'));
    expect(HistoryTree.foundation.zoneIds, contains('h2-441'));
    expect(HistoryTree.foundation.zoneIds, contains('h2-642'));
    expect(HistoryTree.foundation.zoneIds.last, 'h2-642');
    for (final id in ['HST2-421-01', 'HST2-441-01', 'HST2-642-03']) {
      expect(HistoryForest.byId('$id-T')?.playable, isTrue, reason: id);
      expect(HistoryPages.forTopic(id), isNotEmpty, reason: id);
      expect(HistoryPractice.forTopic(id), isNotEmpty, reason: id);
    }
  });
}
