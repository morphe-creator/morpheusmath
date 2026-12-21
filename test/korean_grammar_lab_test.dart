import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_catalog.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_memory.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';

const _applied = [
  'KG-PH-01',
  'KG-PH-02',
  'KG-PH-03',
  'KG-PH-04',
  'KG-PH-05',
  'KG-PH-06',
  'KG-WD-01',
  'KG-WD-02',
  'KG-WD-03',
  'KG-WD-04',
  'KG-WD-05',
  'KG-WD-06',
  'KG-WD-07',
  'KG-WD-08',
  'KG-ST-01',
  'KG-ST-02',
  'KG-ST-03',
  'KG-ST-04',
  'KG-ST-05',
  'KG-ST-06',
  'KG-DC-01',
  'KG-DC-02',
  'KG-DC-03',
  'KG-OR-01',
  'KG-OR-02',
  'KG-OR-03',
  'KG-OR-04',
  'KG-HS-01',
  'KG-HS-02',
  'KG-HS-03',
  'KG-HS-04',
];

void main() {
  test('개정 맵이 개념·연습 쌍을 이루고 옛 HN·끝소리 자리는 없다', () {
    final ids = KoreanGrammarForest.allLevels.map((l) => l.id).toSet();
    expect(ids.contains('KG-HN-01-T'), isFalse);
    expect(ids.contains('KG-PH-07-T'), isFalse);
    expect(
      KoreanGrammarForest.allLevels
          .firstWhere((l) => l.id == 'KG-PH-02-T')
          .titleKo,
      '자음의 체계',
    );
    expect(
      KoreanGrammarForest.allLevels
          .firstWhere((l) => l.id == 'KG-HS-01-T')
          .titleKo,
      contains('시대'),
    );

    for (final level in KoreanGrammarForest.allLevels.where(
      (l) => l.isTheory,
    )) {
      final topic = KoreanGrammarForest.topicIdOf(level.id);
      expect(ids.contains('$topic-P'), isTrue, reason: topic);
      final pages = KoreanGrammarPages.forTopic(topic);
      expect(pages, isNotEmpty, reason: topic);
      expect(pages.last.title, '요약', reason: topic);
      expect(
        pages.every((p) => !p.story.contains('은설') && !p.story.contains('흑설')),
        isTrue,
        reason: topic,
      );
      expect(
        KoreanGrammarPractice.forTopic(topic).length,
        greaterThanOrEqualTo(5),
      );
      final memory = KoreanGrammarMemory.forTopic(topic);
      expect(memory, isNotNull, reason: topic);
      expect(memory!.quizzes.length, greaterThanOrEqualTo(3), reason: topic);
    }
  });

  test('음운과 음절 함정: 음성≠음운, 첫자리 ㅇ, 표·칩', () {
    final ps = KoreanGrammarPractice.forTopic('KG-PH-01');
    expect(ps.length, 16);
    expect(ps.any((p) => p.why.contains('감기') && p.why.contains('음성')), isTrue);
    final ot = ps.singleWhere((p) => p.id == 'KG-PH-01-P-11');
    expect(ot.question, contains('옷'));
    expect(ot.choices[ot.correctIndex], contains('모음 뒤에 자음'));
    expect(
      ot.why,
      contains(RegExp(r'(초성의|첫자리) ㅇ.*소리가 없어서.*음운으로 보지 않')),
    );
    final pages = KoreanGrammarPages.forTopic('KG-PH-01');
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.contains('음성/음운')), isTrue);
  });

  test('자음 체계: ㅅ 거센 칸 없음, ㅎ 세기 구분 없음, 울림 네 글자', () {
    final ps = KoreanGrammarPractice.forTopic('KG-PH-02');
    expect(ps.length, 16);
    expect(ps.any((p) => p.why.contains('거센') && p.why.contains('없')), isTrue);
    expect(ps.any((p) => p.why.contains('ㅎ') && p.why.contains('울림')), isTrue);
    final pages = KoreanGrammarPages.forTopic('KG-PH-02');
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.points.contains('ㅅ의 거센 칸은 없다')), isTrue);
    expect(
      pages.every(
        (p) => !p.points.contains('예사<된<거센') && !p.story.contains('약함→강함'),
      ),
      isTrue,
    );
  });

  test('모음 체계: 에와 애, 마흔은 19+21, 의만 내려옴', () {
    final ps = KoreanGrammarPractice.forTopic('KG-PH-03');
    expect(ps.length, 15);
    final pages = KoreanGrammarPages.forTopic('KG-PH-03');
    expect(pages.any((p) => p.points.contains('에와 애는 높이로만')), isTrue);
    expect(pages.any((p) => p.points.contains('자음 19 + 모음 21')), isTrue);
    expect(pages.any((p) => p.points.contains('의만 내려오는')), isTrue);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
  });

  test('네 갈래: 된소리=교체, 거센소리=축약, 꽃≠닭', () {
    final ps = KoreanGrammarPractice.forTopic('KG-PH-04');
    expect(ps.length, greaterThanOrEqualTo(12));
    final pages = KoreanGrammarPages.forTopic('KG-PH-04');
    expect(pages.any((p) => p.points.contains('된소리되기 = 교체')), isTrue);
    expect(pages.any((p) => p.points.contains('거센소리되기 = 축약')), isTrue);
    expect(
      pages.any((p) => p.story.contains('닭') && p.story.contains('탈락')),
      isTrue,
    );
  });

  test('교체: 종로≠신라, ㅎ 분리, 견디다 반례', () {
    final pages = KoreanGrammarPages.forTopic('KG-PH-05');
    expect(
      pages.any((p) => p.points.contains('신라') && p.points.contains('종로')),
      isTrue,
    );
    expect(pages.any((p) => p.points.contains('ㅎ은 일반 대표음화 표에서 분리')), isTrue);
    expect(
      (pages.expand((p) => [...p.story.split('\n'), p.glossary ?? '']).join())
          .contains('견디다'),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-PH-05');
    expect(ps.length, 14);
  });

  test('탈락·첨가·축약: 밟다 ㄼ, 닫히다 -히-, 색연필 첨가+비음화', () {
    final pages = KoreanGrammarPages.forTopic('KG-PH-06');
    expect(pages.any((p) => p.points.contains('밟다는 ㄼ')), isTrue);
    expect(pages.any((p) => p.story.contains('피동 접미사')), isTrue);
    expect(
      pages.any((p) => p.points.contains('색연필') && p.points.contains('비음화')),
      isTrue,
    );
    expect(pages.any((p) => p.points.contains('냇가')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-PH-06');
    expect(ps.length, 15);
    final gap = ps.singleWhere((p) => p.id == 'KG-PH-06-P-15');
    expect(gap.question, contains('값'));
    expect(gap.choices[gap.correctIndex], contains('ㅅ이 빠져서'));
  });

  test('형태소: 야는 자립·실질, 어간은 의존·실질, 의존 명사≠의존 형태소', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-01');
    expect(
      pages.any((p) => p.story.contains('야') && p.story.contains('자립')),
      isTrue,
    );
    expect(pages.any((p) => p.points.contains('어간은 실질이면서 의존')), isTrue);
    expect(
      pages.any((p) => p.story.contains('의존 명사') && p.story.contains('자립')),
      isTrue,
    );
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-WD-01');
    expect(ps.length, 14);
    expect(
      ps.any((p) => p.why.contains('이형태') || p.question.contains('이/가')),
      isTrue,
    );
    expect(ps.any((p) => p.question.contains('야')), isTrue);
    expect(
      KoreanGrammarForest.allLevels
          .firstWhere((l) => l.id == 'KG-WD-01-T')
          .titleKo,
      '형태소',
    );
  });

  test('어근·어간: 치솟다 두 자리, 높이≠높아서, 굴절 접사로 묶지 않음', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-02');
    expect(
      pages.any(
        (p) => p.points.contains('어근 솟-') && p.points.contains('어간 치솟-'),
      ),
      isTrue,
    );
    expect(
      pages.any((p) => p.points.contains('높이') && p.points.contains('높아서')),
      isTrue,
    );
    expect(
      pages.every((p) => !p.points.contains('굴절 접사') || p.story.contains('구별')),
      isTrue,
    );
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-WD-02');
    expect(ps.length, 15);
    expect(
      ps.any((p) => p.question.contains('치솟다') || p.why.contains('치솟')),
      isTrue,
    );
    expect(
      ps.any((p) => p.question.contains('높이') && p.question.contains('높아서')),
      isTrue,
    );
  });

  test('단일어·복합어: 어근 수, 파생≠합성, 뛰어나다 연결 어미', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-03');
    expect(pages.any((p) => p.points.contains('어근 하나 = 단일어')), isTrue);
    expect(pages.any((p) => p.points.contains('복합어')), isTrue);
    expect(pages.any((p) => p.story.contains('연결 어미')), isTrue);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-WD-03');
    expect(ps.length, 14);
    expect(ps.any((p) => p.question.contains('뛰어나다')), isTrue);
    expect(ps.any((p) => p.why.contains('연결 어미')), isTrue);
  });

  test('합성어 갈래: 통사·융합, 거짓말쟁이 파생, 코웃음 합성', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-04');
    expect(
      pages.any((p) => p.points.contains('통사적') && p.points.contains('비통사적')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('거짓말쟁이') && p.story.contains('파생')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('코웃음') && p.story.contains('합성')),
      isTrue,
    );
    expect(
      pages.any((p) => p.points.contains('밤낮') && p.points.contains('융합')),
      isTrue,
    );
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-WD-04');
    expect(ps.length, 16);
    expect(ps.any((p) => p.question.contains('거짓말쟁이')), isTrue);
    expect(ps.any((p) => p.question.contains('손쉽다')), isTrue);
  });

  test('한 단어의 뜻: 세 층, 다의≠동음, 큰 아버지 집은 문장의 중의', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-05');
    expect(
      pages.any((p) => p.points.contains('지시적') && p.points.contains('함축적')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('다의어') && p.story.contains('손')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('동음이의어') && p.story.contains('배')),
      isTrue,
    );
    expect(pages.any((p) => p.story.contains('큰 아버지 집')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-WD-05');
    expect(ps.length, 13);
    expect(ps.any((p) => p.question.contains('사과')), isTrue);
  });

  test('의미 관계: 유의≠동의, 상보·정도·방향, 사과와 배는 반의 아님', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-06');
    expect(
      pages.any((p) => p.points.contains('상보') && p.points.contains('정도')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('살다') && p.story.contains('죽다')),
      isTrue,
    );
    expect(
      pages.any(
        (p) => p.story.contains('사과와 배') && p.story.contains('반대가 아니라'),
      ),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-WD-06');
    expect(ps.length, 13);
    expect(
      ps.any((p) => p.question.contains('죽이다') || p.why.contains('살해')),
      isTrue,
    );
  });

  test('품사: 뜻·기능·형식, 성분과 다른 층, 보조용언 보다', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-07');
    expect(pages.any((p) => p.points.contains('뜻·기능·형식')), isTrue);
    expect(pages.any((p) => p.story.contains('문장 성분')), isTrue);
    expect(
      pages.any((p) => p.story.contains('먹어 보다') && p.story.contains('보조용언')),
      isTrue,
    );
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-WD-07');
    expect(ps.length, 5);
    expect(
      ps.any(
        (p) =>
            p.question.contains('의존 명사') ||
            p.choices.any((c) => c.contains('의존 명사')),
      ),
      isTrue,
    );
  });

  test('수식언·조사·어종: 새≠높은, 이다 서술격, 코감기 혼종', () {
    final pages = KoreanGrammarPages.forTopic('KG-WD-08');
    expect(
      pages.any((p) => p.points.contains('관형사') && p.points.contains('부사')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('이다') && p.story.contains('서술격')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('코감기') && p.story.contains('혼종')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('높은') && p.story.contains('새')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-WD-08');
    expect(ps.length, 5);
    expect(
      ps.any((p) => p.why.contains('책상') && p.why.contains('한자어')),
      isTrue,
    );
  });

  test('한 줄 정리는 본문에서 떼어 이전·다음 행에 둔다', () {
    final s = splitScienceStory(
      '앞 말입니다.\n한 줄 정리: 자리를 묻는 일이 성분입니다.\n꾸미는 말은 관형어와 부사어입니다.',
    );
    expect(s.oneLiner, '자리를 묻는 일이 성분입니다.');
    expect(s.body.contains('한 줄 정리'), isFalse);
    expect(s.body.contains('앞 말'), isTrue);
    expect(s.body.contains('관형어'), isTrue);
    final page = KoreanGrammarPages.forTopic('KG-ST-01').first;
    expect(splitScienceStory(page.story).oneLiner, isNotNull);
  });

  test('주성분: 품사≠성분, 목적어, 보어는 되다·아니다', () {
    final pages = KoreanGrammarPages.forTopic('KG-ST-01');
    expect(pages.any((p) => p.points.contains('품사 ≠ 성분')), isTrue);
    expect(pages.any((p) => p.story.contains('물을 동생이 마신다')), isTrue);
    expect(
      pages.any((p) => p.story.contains('되다') && p.story.contains('보어')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('학생이다') && p.story.contains('서술어')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-ST-01');
    expect(ps.length, 12);
  });

  test('부속·독립: 관형어 새, 필수적 은행에, 독립어', () {
    final pages = KoreanGrammarPages.forTopic('KG-ST-02');
    expect(
      pages.any((p) => p.points.contains('관형어') && p.points.contains('부사어')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('은행에') && p.story.contains('필수적')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('철수야') && p.story.contains('독립어')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-ST-02');
    expect(ps.length, 11);
  });

  test('짜임: 홑·이어진·안은, 서술절 코끼리', () {
    final pages = KoreanGrammarPages.forTopic('KG-ST-03');
    expect(
      pages.any((p) => p.points.contains('홑') && p.points.contains('겹')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('종속') && p.story.contains('오면')),
      isTrue,
    );
    expect(pages.any((p) => p.story.contains('코끼리는 코가 길다')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-ST-03');
    expect(ps.length, 11);
  });

  test('종결·높임·시제: 청유, 주체 -시-, 오겠다 추측', () {
    final pages = KoreanGrammarPages.forTopic('KG-ST-04');
    expect(pages.any((p) => p.points.contains('청유')), isTrue);
    expect(
      pages.any((p) => p.story.contains('-시-') && p.story.contains('주체')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('오겠다') && p.story.contains('추측')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-ST-04');
    expect(ps.length, 13);
  });

  test('피동·사동·부정·중의: 보이다 둘, 말다, 아름다운 그녀의 옷', () {
    final pages = KoreanGrammarPages.forTopic('KG-ST-05');
    expect(
      pages.any((p) => p.story.contains('산이 보인다') && p.story.contains('사동')),
      isTrue,
    );
    expect(pages.any((p) => p.story.contains('말다')), isTrue);
    expect(pages.any((p) => p.story.contains('아름다운 그녀의 옷')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-ST-05');
    expect(ps.length, 12);
    expect(
      ps.any((p) => p.question.contains('보이다') || p.why.contains('피동')),
      isTrue,
    );
  });

  test('인용 표현: 라고·이라고, 다고·냐고·라고·자고, -대·-래·-재·-냬', () {
    final ids = KoreanGrammarForest.allLevels.map((l) => l.id).toList();
    expect(ids.indexOf('KG-ST-06-T'), ids.indexOf('KG-ST-05-P') + 1);
    expect(ids.indexOf('KG-ST-06-P'), ids.indexOf('KG-ST-06-T') + 1);
    expect(ids.indexOf('KG-ST-R1-P'), ids.indexOf('KG-ST-06-P') + 1);
    expect(
      KoreanGrammarForest.allLevels
          .firstWhere((l) => l.id == 'KG-ST-06-T')
          .titleKo,
      '인용 표현',
    );

    final pages = KoreanGrammarPages.forTopic('KG-ST-06');
    expect(pages.length, 7);
    expect(pages.first.title, startsWith('핵심'));
    expect(pages.any((p) => p.story.contains('이라고')), isTrue);
    expect(
      pages.any((p) => p.story.contains('냐고') && p.story.contains('자고')),
      isTrue,
    );
    expect(pages.where((p) => p.tables.isNotEmpty).length, 3);
    final text = [
      for (final p in pages) '${p.story}${p.points}${p.glossary}',
    ].join();
    expect(text.contains('오냬'), isFalse);
    expect(text.contains('했냬'), isTrue);

    final ps = KoreanGrammarPractice.forTopic('KG-ST-06');
    expect(ps.length, 15);
    expect(
      [for (final p in ps) p.id],
      [for (var i = 1; i <= 15; i++) 'KG-ST-06-P-$i'],
    );
    expect(ps.any((p) => p.choices.any((c) => c.contains('오냬'))), isFalse);
    expect(KoreanGrammarMemory.forTopic('KG-ST-06')!.quizzes.length, 4);

    final st03 = KoreanGrammarPages.forTopic('KG-ST-03');
    expect(st03.any((p) => p.story.contains('‘그가 내일 온다고’가 인용절')), isTrue);
    expect(
      KoreanGrammarPractice.forTopic(
        'KG-ST-03',
      ).firstWhere((p) => p.id == 'KG-ST-03-P-8').why,
      '‘그가 내일 온다고’가 인용절입니다.',
    );
  });

  test('담화와 발화 상황: 문장≠담화, 불이야, 그는 주어이자 앞말', () {
    final pages = KoreanGrammarPages.forTopic('KG-DC-01');
    expect(pages.any((p) => p.points.contains('문장 ≠ 담화')), isTrue);
    expect(pages.any((p) => p.story.contains('불이야')), isTrue);
    expect(
      pages.any((p) => p.story.contains('그는 학생이다') && p.story.contains('주어')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-DC-01');
    expect(ps.length, 12);
  });

  test('지시·대용·접속·생략: 그이, 그래서≠와서, 했어', () {
    final pages = KoreanGrammarPages.forTopic('KG-DC-02');
    expect(
      pages.any((p) => p.points.contains('지시') && p.points.contains('대용')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('그이') && p.story.contains('민수')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('그래서') && p.story.contains('와서')),
      isTrue,
    );
    expect(pages.any((p) => p.story.contains('했어')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-DC-02');
    expect(ps.length, 12);
  });

  test('담화 종류: 대화/독백, 줄래 요청, 공손≠높임', () {
    final pages = KoreanGrammarPages.forTopic('KG-DC-03');
    expect(
      pages.any((p) => p.points.contains('대화') && p.points.contains('독백')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('닫아 줄래') && p.story.contains('요청')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('공손') && p.story.contains('높임')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-DC-03');
    expect(ps.length, 12);
    expect(
      ps.any((p) => p.question.contains('줄래') || p.why.contains('요청')),
      isTrue,
    );
  });

  test('맞춤법 두 축: 소리대로+어법에 맞게, 굳이, 먹어', () {
    final pages = KoreanGrammarPages.forTopic('KG-OR-01');
    expect(
      pages.any(
        (p) => p.points.contains('소리대로') && p.points.contains('어법에 맞게'),
      ),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('굳이') && p.story.contains('구지')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('먹어') && p.story.contains('먹-')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-OR-01');
    expect(ps.length, 10);
  });

  test('사이시옷·두음·준말: 햇볕, 여자/남녀, 뭘', () {
    final pages = KoreanGrammarPages.forTopic('KG-OR-02');
    expect(
      pages.any((p) => p.story.contains('햇볕') && p.story.contains('초점')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('여자') && p.story.contains('남녀')),
      isTrue,
    );
    expect(pages.any((p) => p.story.contains('뭘')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-OR-02');
    expect(ps.length, 10);
  });

  test('띄어쓰기: 조사 붙임, 할 수 있다, 하고 싶다', () {
    final pages = KoreanGrammarPages.forTopic('KG-OR-03');
    expect(pages.any((p) => p.points.contains('조사는 붙인다')), isTrue);
    expect(pages.any((p) => p.story.contains('할 수 있다')), isTrue);
    expect(
      pages.any(
        (p) => p.story.contains('하고 싶다') && p.story.contains('붙여 쓰지 않'),
      ),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-OR-03');
    expect(ps.length, 10);
  });

  test('표준어·외래어·로마자: 막일, 피자, Busan', () {
    final pages = KoreanGrammarPages.forTopic('KG-OR-04');
    expect(
      pages.any((p) => p.story.contains('막노동') && p.story.contains('막일')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('피자') && p.story.contains('삐자')),
      isTrue,
    );
    expect(pages.any((p) => p.story.contains('Busan')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-OR-04');
    expect(ps.length, 9);
    expect(
      ps.any(
        (p) =>
            p.question.contains('부산') ||
            p.why.contains('Busan') ||
            p.choices.any((c) => c.contains('부산') || c.contains('Busan')),
      ),
      isTrue,
    );
  });

  test('시대와 자료: 고대~현대, 훈민정음 후기 중세, 향찰', () {
    final pages = KoreanGrammarPages.forTopic('KG-HS-01');
    expect(
      pages.any((p) => p.points.contains('고대') && p.points.contains('중세')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('1443') && p.story.contains('1446')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('향찰') && p.story.contains('이두')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-HS-01');
    expect(ps.length, 10);
  });

  test('중세 음운: 아래아, 합용≠각자, 방점', () {
    final pages = KoreanGrammarPages.forTopic('KG-HS-02');
    expect(pages.any((p) => p.points.contains('아래아')), isTrue);
    expect(
      pages.any((p) => p.story.contains('합용') && p.story.contains('각자')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('방점') && p.story.contains('상성')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-HS-02');
    expect(ps.length, 10);
  });

  test('중세 단어·문장: 바블, -삽-, 어리다', () {
    final pages = KoreanGrammarPages.forTopic('KG-HS-03');
    expect(pages.any((p) => p.story.contains('바블')), isTrue);
    expect(
      pages.any((p) => p.story.contains('-삽-') && p.story.contains('객체')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('어리다') && p.story.contains('어리석다')),
      isTrue,
    );
    final ps = KoreanGrammarPractice.forTopic('KG-HS-03');
    expect(ps.length, 9);
  });

  test('근대 변화: 아래아 소실, 디나다→지나다, 바블→밥을', () {
    final pages = KoreanGrammarPages.forTopic('KG-HS-04');
    expect(
      pages.any((p) => p.story.contains('디나다') && p.story.contains('지나다')),
      isTrue,
    );
    expect(
      pages.any((p) => p.story.contains('바블') && p.story.contains('밥을')),
      isTrue,
    );
    expect(pages.any((p) => p.points.contains('아래아')), isTrue);
    final ps = KoreanGrammarPractice.forTopic('KG-HS-04');
    expect(ps.length, 10);
  });

  test('단원 총괄평가는 원고 세트 문항을 심화 별로 둔다', () {
    final ids = KoreanGrammarForest.allLevels.map((l) => l.id).toSet();
    expect(ids.contains('KG-PH-R1-P'), isTrue);
    expect(ids.contains('KG-PH-R1-T'), isFalse);
    expect(
      KoreanGrammarForest.byId('KG-PH-R1-P')!.kind,
      ScienceNodeKind.advanced,
    );
    expect(KoreanGrammarPractice.forTopic('KG-PH-R1').length, 22);
    expect(KoreanGrammarPractice.forTopic('KG-PH-R2').length, 22);
    expect(KoreanGrammarPractice.forTopic('KG-WD-R1').length, 27);
    expect(KoreanGrammarPractice.forTopic('KG-WD-R2').length, 26);
    expect(KoreanGrammarPractice.forTopic('KG-ST-R1').length, 28);
    expect(KoreanGrammarPractice.forTopic('KG-ST-R2').length, 27);
    expect(KoreanGrammarPractice.forTopic('KG-DC-R1').length, 22);
    expect(KoreanGrammarPractice.forTopic('KG-DC-R2').length, 22);
    expect(KoreanGrammarPractice.forTopic('KG-OR-R1').length, 23);
    expect(KoreanGrammarPractice.forTopic('KG-OR-R2').length, 23);
    expect(KoreanGrammarPractice.forTopic('KG-HS-R1').length, 24);
    expect(KoreanGrammarPractice.forTopic('KG-HS-R2').length, 23);
    final ph = KoreanGrammarPractice.forTopic('KG-PH-R1');
    expect(ph.any((p) => p.question.contains('닫히다')), isTrue);
    expect(
      ph.any((p) => p.why.contains('축약') && p.why.contains('구개음화')),
      isTrue,
    );
    final wd = KoreanGrammarPractice.forTopic('KG-WD-R1');
    expect(wd.any((p) => p.question.contains('형태소')), isTrue);
  });

  test('반영된 단원은 용어정리와 표·칩을 가진다', () {
    for (final topic in _applied) {
      final pages = KoreanGrammarPages.forTopic(topic);
      expect(
        pages.every((p) => (p.glossary ?? '').trim().isNotEmpty),
        isTrue,
        reason: topic,
      );
      expect(
        pages.any((p) => p.tables.isNotEmpty || p.steps.isNotEmpty),
        isTrue,
        reason: topic,
      );
    }
  });
}
