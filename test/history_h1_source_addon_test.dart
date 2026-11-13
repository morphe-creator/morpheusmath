import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_131.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_221.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_222.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_223.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_232.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_233.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_241.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_244.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_323.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_362.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_412.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_421.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_422.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_431.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_131.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_221.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_222.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_223.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_232.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_233.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_234.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_241.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_244.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_322.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_323.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_362.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_412.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_421.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_422.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_431.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

void main() {
  void expectSourceSurface(SciencePredictItem item) {
    expect(item.question.contains('우리역사넷'), isFalse, reason: item.id);
    expect(item.question.contains('사료'), isFalse, reason: item.id);
    expect(item.why.contains('우리역사넷'), isFalse, reason: item.id);
    expect(item.choices.length, 4, reason: item.id);
    expect(item.choices.toSet().length, 4, reason: item.id);
    expect(item.whyPoints, isNotNull, reason: item.id);
  }

  test('훈요 연습은 기존 6문항에 조문 해석 2문항을 더 둔다', () {
    final raw = HistoryPracticeH1131.forTopic('HST1-131-02');
    final shown = HistoryPractice.forTopic('HST1-131-02');
    expect(raw.length, 8);
    expect(shown.length, 8);
    expect(shown.map((e) => e.id), raw.map((e) => e.id));
  });

  test('훈요 제3조 문항은 적장자 원칙과 차자 계승을 읽고 맏아들만과 섞지 않는다', () {
    final item = HistoryPracticeH1131.forTopic(
      'HST1-131-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제3조'), isTrue);
    expect(item.choices[item.correctIndex], contains('차자'));
    expect(
      item.choices.any((c) => c.contains('맏아들만')),
      isTrue,
    );
    expect(item.choices[item.correctIndex].contains('맏아들만'), isFalse);
    expect(item.choices.any((c) => c.contains('시무 28조')), isTrue);
    expect(item.choices.any((c) => c.contains('묘청')), isTrue);
  });

  test('훈요 제4·5조 문항은 거란 배척·서경 중시이지 금 사대나 천도가 아니다', () {
    final item = HistoryPracticeH1131.forTopic(
      'HST1-131-02',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제4조'), isTrue);
    expect(item.question.contains('제5조'), isTrue);
    expect(item.choices[item.correctIndex], contains('거란'));
    expect(item.choices[item.correctIndex], contains('서경'));
    expect(item.choices[item.correctIndex].contains('금에 사대'), isFalse);
    expect(item.choices.any((c) => c.contains('금에 사대')), isTrue);
    expect(item.choices.any((c) => c.contains('서경 천도')), isTrue);
  });

  test('DualPane 훈요 제3조는 원자 불초 시 차자를 적고 맏아들만으로 줄이지 않는다', () {
    final page = HistoryPagesH1131.forTopic('HST1-131-02').firstWhere(
      (p) => p.title.contains('훈요'),
    );
    expect(page.story.contains('맏아들이 왕자리를 이을 것'), isFalse);
    expect(page.story.contains('차자'), isTrue);
    expect(page.story.contains('불초하면'), isTrue);
  });

  test('대한국 국제 연습은 기존 6문항에 조문 해석 1문항을 더 둔다', () {
    expect(HistoryPracticeH1234.forTopic('HST1-234-02').length, 7);
    expect(HistoryPractice.forTopic('HST1-234-02').length, 7);
  });

  test('대한국 국제 제1·2·4조는 자주 명분과 전제·민권 봉쇄를 한 해석으로 묶는다', () {
    final item = HistoryPracticeH1234.forTopic(
      'HST1-234-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.question.contains('제4조'), isTrue);
    expect(item.choices[item.correctIndex], contains('전제'));
    expect(item.choices[item.correctIndex], contains('민권'));
    expect(item.choices.any((c) => c.contains('헌의 6조')), isTrue);
    expect(item.choices[item.correctIndex].contains('헌의 6조'), isFalse);
    expect(item.choices.any((c) => c.contains('홍범')), isTrue);
  });

  test('을사늑약 연습은 기존 6문항에 을사·의정서 조문 해석 2문항을 더 둔다', () {
    expect(HistoryPracticeH1241.forTopic('HST1-241-02').length, 8);
    expect(HistoryPractice.forTopic('HST1-241-02').length, 8);
  });

  test('을사 제1·2·3조는 외교권 박탈을 읽고 의정서·정미·총독부와 섞지 않는다', () {
    final item = HistoryPracticeH1241.forTopic(
      'HST1-241-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.question.contains('제3조'), isTrue);
    expect(item.choices[item.correctIndex], contains('외교권'));
    expect(item.choices[item.correctIndex], contains('오로지 외교'));
    expect(item.choices.any((c) => c.contains('한일 의정서')), isTrue);
    expect(item.choices.any((c) => c.contains('정미')), isTrue);
    expect(item.choices.any((c) => c.contains('총독부')), isTrue);
    expect(item.choices[item.correctIndex].contains('총독부'), isFalse);
    expect(item.choices[item.correctIndex].contains('차관'), isFalse);
  });

  test('3·1 만세 연습은 기존 6문항에 선언 해석 1문항을 더 둔다', () {
    expect(HistoryPracticeH1322.forTopic('HST1-322-02').length, 7);
    expect(HistoryPractice.forTopic('HST1-322-02').length, 7);
  });

  test('기미 선언 문항은 비폭력 독립을 읽고 의병·2·8·문화 통치와 섞지 않는다', () {
    final item = HistoryPracticeH1322.forTopic(
      'HST1-322-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('독립국'), isTrue);
    expect(item.question.contains('공약'), isTrue);
    expect(item.choices[item.correctIndex], contains('비폭력'));
    expect(item.choices.any((c) => c.contains('의병')), isTrue);
    expect(item.choices.any((c) => c.contains('2·8')), isTrue);
    expect(item.choices.any((c) => c.contains('문화 통치')), isTrue);
    expect(item.choices[item.correctIndex].contains('의병'), isFalse);
  });

  test('카이로 연습은 기존 6문항에 카이로·포츠담·건국 강령 조문 해석 3문항을 더 둔다', () {
    expect(HistoryPracticeH1362.forTopic('HST1-362-03').length, 9);
    expect(HistoryPractice.forTopic('HST1-362-03').length, 9);
  });

  test('카이로 한국 조항은 최초 약속과 시기 유보를 읽고 즉시 독립·얄타·소련과 섞지 않는다', () {
    final item = HistoryPracticeH1362.forTopic(
      'HST1-362-03',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('적절한 시기'), isTrue);
    expect(item.question.contains('노예'), isTrue);
    expect(item.choices[item.correctIndex], contains('적절한 시기'));
    expect(item.choices[item.correctIndex], contains('신탁'));
    expect(item.choices.any((c) => c.contains('즉시')), isTrue);
    expect(item.choices.any((c) => c.contains('얄타')), isTrue);
    expect(item.choices.any((c) => c.contains('소련')), isTrue);
    expect(item.choices[item.correctIndex].contains('얄타'), isFalse);
    expect(item.choices[item.correctIndex].contains('즉시'), isFalse);
  });

  test('DualPane 카이로는 적당한 시기의 여지를 적고 신탁을 광복 뒤로만 미루지 않는다', () {
    final page = HistoryPagesH1362.forTopic('HST1-362-03').firstWhere(
      (p) => p.title.contains('카이로'),
    );
    expect(page.story.contains('신탁의 논쟁은 광복 뒤의 장입니다'), isFalse);
    expect(page.story.contains('적당한 시기'), isTrue);
    expect(page.story.contains('여지'), isTrue);
  });

  test('한일 의정서 문항은 제3조 명분과 제4조 기지를 읽고 을사·정미·병합과 섞지 않는다', () {
    expect(HistoryPracticeH1241.forTopic('HST1-241-02').length, 8);
    final item = HistoryPracticeH1241.forTopic(
      'HST1-241-02',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제3조'), isTrue);
    expect(item.question.contains('제4조'), isTrue);
    expect(item.choices[item.correctIndex], contains('명분'));
    expect(item.choices[item.correctIndex], contains('군사 기지'));
    expect(item.choices.any((c) => c.contains('을사')), isTrue);
    expect(item.choices.any((c) => c.contains('정미')), isTrue);
    expect(item.choices.any((c) => c.contains('병합')), isTrue);
    expect(item.choices[item.correctIndex].contains('외교권'), isFalse);
  });

  test('DualPane 한일 의정서는 제3조 보증과 제4조 수용을 함께 적는다', () {
    final page = HistoryPagesH1241.forTopic('HST1-241-02').firstWhere(
      (p) => p.title.contains('한일 의정서'),
    );
    expect(page.story.contains('제3조'), isTrue);
    expect(page.story.contains('제4조'), isTrue);
    expect(page.story.contains('군략상'), isTrue);
  });

  test('정미 7조약 문항은 통감 지도·차관을 읽고 을사·의정서·병합과 섞지 않는다', () {
    expect(HistoryPracticeH1241.forTopic('HST1-241-03').length, 8);
    expect(HistoryPractice.forTopic('HST1-241-03').length, 8);
    final item = HistoryPracticeH1241.forTopic(
      'HST1-241-03',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제5조'), isTrue);
    expect(item.choices[item.correctIndex], contains('차관'));
    expect(item.choices[item.correctIndex], contains('통감'));
    expect(item.choices.any((c) => c.contains('을사')), isTrue);
    expect(item.choices.any((c) => c.contains('한일 의정서')), isTrue);
    expect(item.choices.any((c) => c.contains('총독부')), isTrue);
    expect(item.choices[item.correctIndex].contains('외교권만'), isFalse);
  });

  test('병합 조약 문항은 통치권 영구 양여를 읽고 을사·정미·의정서와 섞지 않는다', () {
    final item = HistoryPracticeH1241.forTopic(
      'HST1-241-03',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.choices[item.correctIndex], contains('병합'));
    expect(item.choices[item.correctIndex], contains('통치권'));
    expect(item.choices.any((c) => c.contains('을사')), isTrue);
    expect(item.choices.any((c) => c.contains('정미')), isTrue);
    expect(item.choices.any((c) => c.contains('한일 의정서')), isTrue);
    expect(item.choices[item.correctIndex].contains('외교권만'), isFalse);
  });

  test('포츠담 문항은 카이로 재확인과 무조건 항복을 읽고 최초·소련 서명·즉시 독립과 섞지 않는다', () {
    final item = HistoryPracticeH1362.forTopic(
      'HST1-362-03',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제8항'), isTrue);
    expect(item.question.contains('제13항'), isTrue);
    expect(item.choices[item.correctIndex], contains('카이로'));
    expect(item.choices[item.correctIndex], contains('무조건 항복'));
    expect(item.choices.any((c) => c.contains('최초')), isTrue);
    expect(item.choices.any((c) => c.contains('소련')), isTrue);
    expect(item.choices.any((c) => c.contains('즉시')), isTrue);
    expect(item.choices[item.correctIndex].contains('최초'), isFalse);
  });

  test('DualPane 포츠담은 카이로 조항 이행을 적는다', () {
    final page = HistoryPagesH1362.forTopic('HST1-362-03').firstWhere(
      (p) => p.title.contains('얄타와 포츠담'),
    );
    expect(page.story.contains('카이로의 조항'), isTrue);
    expect(page.story.contains('무조건 항복'), isTrue);
  });

  test('홍범 14조 문항은 대청 자주와 왕실·국정 분리를 읽고 일본 의존·을미·대한국 국제와 섞지 않는다', () {
    expect(HistoryPracticeH1232.forTopic('HST1-232-02').length, 7);
    expect(HistoryPractice.forTopic('HST1-232-02').length, 7);
    final item = HistoryPracticeH1232.forTopic(
      'HST1-232-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('청국에 의부'), isTrue);
    expect(item.question.contains('왕실 사무'), isTrue);
    expect(item.choices[item.correctIndex], contains('청'));
    expect(item.choices[item.correctIndex], contains('왕실'));
    expect(item.choices.any((c) => c.contains('일본에 대한 의존')), isTrue);
    expect(item.choices.any((c) => c.contains('을미')), isTrue);
    expect(item.choices.any((c) => c.contains('대한국 국제')), isTrue);
    expect(item.choices[item.correctIndex].contains('일본에 대한 의존'), isFalse);
  });

  test('헌의 6조 문항은 전제황권을 달래기로 읽고 대한국 국제·만민·홍범과 섞지 않는다', () {
    expect(HistoryPracticeH1233.forTopic('HST1-233-03').length, 7);
    expect(HistoryPractice.forTopic('HST1-233-03').length, 7);
    final item = HistoryPracticeH1233.forTopic(
      'HST1-233-03',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('전제황권'), isTrue);
    expect(item.question.contains('중추원'), isTrue);
    expect(item.choices[item.correctIndex], contains('달래'));
    expect(item.choices[item.correctIndex], contains('입헌'));
    expect(item.choices.any((c) => c.contains('대한국 국제')), isTrue);
    expect(item.choices.any((c) => c.contains('만민')), isTrue);
    expect(item.choices.any((c) => c.contains('홍범')), isTrue);
    expect(item.choices[item.correctIndex].contains('무한 군권'), isFalse);
  });

  test('DualPane 헌의 6조는 제1조를 황제 달래기로 적는다', () {
    final page = HistoryPagesH1233.forTopic('HST1-233-03').firstWhere(
      (p) => p.title.contains('헌의 6조'),
    );
    expect(page.story.contains('달래'), isTrue);
    expect(page.story.contains('중추원'), isTrue);
  });

  test('조미 조약 문항은 거중 조정·관세와 영사 재판권을 읽고 무관세·군사 원조·강화도와 섞지 않는다', () {
    expect(HistoryPracticeH1221.forTopic('HST1-221-03').length, 7);
    expect(HistoryPractice.forTopic('HST1-221-03').length, 7);
    final item = HistoryPracticeH1221.forTopic(
      'HST1-221-03',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1관'), isTrue);
    expect(item.question.contains('제5관'), isTrue);
    expect(item.question.contains('제4관'), isTrue);
    expect(item.choices[item.correctIndex], contains('거중 조정'));
    expect(item.choices[item.correctIndex], contains('영사'));
    expect(item.choices.any((c) => c.contains('무관세')), isTrue);
    expect(item.choices.any((c) => c.contains('군대를 보내')), isTrue);
    expect(item.choices.any((c) => c.contains('강화도')), isTrue);
    expect(item.choices[item.correctIndex].contains('무관세'), isFalse);
  });

  test('DualPane 거중 조정은 주선이지 군사 원조가 아니라고 적는다', () {
    final page = HistoryPagesH1221.forTopic('HST1-221-03').firstWhere(
      (p) => p.title.contains('거중'),
    );
    expect(page.story.contains('군대를 보내'), isTrue);
    expect(page.story.contains('주선'), isTrue);
  });

  test('갑신 정강 문항은 사대 청산·문벌·내각을 읽고 홍범·헌의·폐정과 섞지 않는다', () {
    expect(HistoryPracticeH1223.forTopic('HST1-223-02').length, 8);
    expect(HistoryPractice.forTopic('HST1-223-02').length, 8);
    final item = HistoryPracticeH1223.forTopic(
      'HST1-223-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('조공의 허례'), isTrue);
    expect(item.question.contains('문벌'), isTrue);
    expect(item.choices[item.correctIndex], contains('갑신'));
    expect(item.choices.any((c) => c.contains('홍범')), isTrue);
    expect(item.choices.any((c) => c.contains('헌의')), isTrue);
    expect(item.choices.any((c) => c.contains('폐정')), isTrue);
    expect(item.choices[item.correctIndex].contains('홍범'), isFalse);
  });

  test('DualPane 갑신 정강은 14개조 제1·2·13조를 적는다', () {
    final page = HistoryPagesH1223.forTopic('HST1-223-02').firstWhere(
      (p) => p.title.contains('개혁 정강'),
    );
    expect(page.story.contains('제1조'), isTrue);
    expect(page.story.contains('제13조'), isTrue);
    expect(page.story.contains('홍범 14조'), isTrue);
  });

  test('시모노세키 문항은 자주 명분과 랴오둥·타이완을 읽고 진짜 독립·홍콩·홍범과 섞지 않는다', () {
    expect(HistoryPracticeH1232.forTopic('HST1-232-01').length, 7);
    expect(HistoryPractice.forTopic('HST1-232-01').length, 7);
    final item = HistoryPracticeH1232.forTopic(
      'HST1-232-01',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.choices[item.correctIndex], contains('명분'));
    expect(item.choices[item.correctIndex], contains('랴오둥'));
    expect(item.choices.any((c) => c.contains('진짜 완전 독립')), isTrue);
    expect(item.choices.any((c) => c.contains('홍콩')), isTrue);
    expect(item.choices.any((c) => c.contains('홍범')), isTrue);
    expect(item.choices[item.correctIndex].contains('홍콩'), isFalse);
  });

  test('DualPane 시모노세키는 자주를 청 종주권 단절 명분으로 적는다', () {
    final page = HistoryPagesH1232.forTopic('HST1-232-01').firstWhere(
      (p) => p.title.contains('시모노세키'),
    );
    expect(page.story.contains('완전무결한 독립 자주'), isTrue);
    expect(page.story.contains('명분'), isTrue);
    expect(page.story.contains('종주권'), isTrue);
  });

  test('칙령 제41호 문항은 석도=독도를 읽고 시마네현·죽도=독도·간도와 섞지 않는다', () {
    expect(HistoryPracticeH1244.forTopic('HST1-244-01').length, 8);
    expect(HistoryPractice.forTopic('HST1-244-01').length, 8);
    final item = HistoryPracticeH1244.forTopic(
      'HST1-244-01',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.choices[item.correctIndex], contains('석도(독도)'));
    expect(item.choices.any((c) => c.contains('시마네현')), isTrue);
    expect(item.choices.any((c) => c.contains('죽도가 독도')), isTrue);
    expect(item.choices.any((c) => c.contains('간도')), isTrue);
    expect(item.choices[item.correctIndex].contains('시마네현'), isFalse);
  });

  test('DualPane 칙령 제41호는 죽도와 석도를 가른다', () {
    final page = HistoryPagesH1244.forTopic('HST1-244-01').firstWhere(
      (p) => p.title.contains('칙령'),
    );
    expect(page.story.contains('죽도'), isTrue);
    expect(page.story.contains('석도가 독도'), isTrue);
  });

  test('제물포 문항은 전보·경비병을 읽고 톈진·장정·한성과 섞지 않는다', () {
    expect(HistoryPracticeH1222.forTopic('HST1-222-03').length, 7);
    expect(HistoryPractice.forTopic('HST1-222-03').length, 7);
    final item = HistoryPracticeH1222.forTopic(
      'HST1-222-03',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제4관'), isTrue);
    expect(item.question.contains('제5관'), isTrue);
    expect(item.choices[item.correctIndex], contains('공사관 경비'));
    expect(item.choices[item.correctIndex], contains('한성'));
    expect(item.choices.any((c) => c.contains('톈진')), isTrue);
    expect(item.choices.any((c) => c.contains('조청 장정')), isTrue);
    expect(item.choices.any((c) => c.contains('한성 조약')), isTrue);
    expect(item.choices[item.correctIndex].contains('톈진'), isFalse);
  });

  test('DualPane 제물포는 제4관 전보와 제5관 경비 명분을 적는다', () {
    final page = HistoryPagesH1222.forTopic('HST1-222-03').firstWhere(
      (p) => p.title.contains('제물포'),
    );
    expect(page.story.contains('제4관'), isTrue);
    expect(page.story.contains('전보'), isTrue);
    expect(page.story.contains('제5관'), isTrue);
    expect(page.story.contains('명분'), isTrue);
  });

  test('톈진 문항은 철수·파병 통지를 읽고 제물포·한성·베이징과 섞지 않는다', () {
    final item = HistoryPracticeH1223.forTopic(
      'HST1-223-02',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제3조'), isTrue);
    expect(item.choices[item.correctIndex], contains('재파병'));
    expect(item.choices[item.correctIndex], contains('청일'));
    expect(item.choices.any((c) => c.contains('제물포')), isTrue);
    expect(item.choices.any((c) => c.contains('한성 조약')), isTrue);
    expect(item.choices.any((c) => c.contains('베이징')), isTrue);
    expect(item.choices[item.correctIndex].contains('제물포'), isFalse);
  });

  test('DualPane 톈진은 제3조를 청일전쟁의 구실로 적는다', () {
    final page = HistoryPagesH1223.forTopic('HST1-223-02').firstWhere(
      (p) => p.title.contains('톈진'),
    );
    expect(page.story.contains('제3조'), isTrue);
    expect(page.story.contains('청일전쟁'), isTrue);
    expect(page.story.contains('한성'), isTrue);
  });

  test('포츠머스 문항은 지도·보호·감리를 읽고 을사·가쓰라·영일과 섞지 않는다', () {
    expect(HistoryPracticeH1241.forTopic('HST1-241-01').length, 8);
    expect(HistoryPractice.forTopic('HST1-241-01').length, 8);
    final item = HistoryPracticeH1241.forTopic(
      'HST1-241-01',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.question.contains('지도'), isTrue);
    expect(item.question.contains('보호'), isTrue);
    expect(item.question.contains('감리'), isTrue);
    expect(item.choices[item.correctIndex], contains('대한 제국 없이'));
    expect(item.choices.any((c) => c.contains('을사')), isTrue);
    expect(item.choices.any((c) => c.contains('가쓰라')), isTrue);
    expect(item.choices.any((c) => c.contains('영일')), isTrue);
    expect(item.choices[item.correctIndex].contains('을사'), isFalse);
  });

  test('DualPane 포츠머스는 지도·보호·감리를 적고 을사와 가른다', () {
    final page = HistoryPagesH1241.forTopic('HST1-241-01').firstWhere(
      (p) => p.title.contains('포츠머스'),
    );
    expect(page.story.contains('지도'), isTrue);
    expect(page.story.contains('보호'), isTrue);
    expect(page.story.contains('감리'), isTrue);
    expect(page.story.contains('대한 제국과 맺은 조약이 아닙니다'), isTrue);
  });

  test('가쓰라 문항은 필리핀·한국을 읽고 영일·포츠머스·을사와 섞지 않는다', () {
    final item = HistoryPracticeH1241.forTopic(
      'HST1-241-01',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('필리핀'), isTrue);
    expect(item.question.contains('종주권'), isTrue);
    expect(item.choices[item.correctIndex], contains('필리핀'));
    expect(item.choices[item.correctIndex], contains('한국'));
    expect(item.choices.any((c) => c.contains('영일')), isTrue);
    expect(item.choices.any((c) => c.contains('포츠머스')), isTrue);
    expect(item.choices.any((c) => c.contains('을사')), isTrue);
    expect(item.choices[item.correctIndex].contains('영일'), isFalse);
  });

  test('DualPane 가쓰라는 종주권·외교 제한을 적고 영국과 가른다', () {
    final page = HistoryPagesH1241.forTopic('HST1-241-01').firstWhere(
      (p) => p.title.contains('가쓰라'),
    );
    expect(page.story.contains('종주권'), isTrue);
    expect(page.story.contains('필리핀'), isTrue);
    expect(page.story.contains('제2차 영일 동맹'), isTrue);
  });

  test('태정관 문항은 본방 무관을 읽고 시마네현·칙령·정계비와 섞지 않는다', () {
    final item = HistoryPracticeH1244.forTopic(
      'HST1-244-01',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('다케시마'), isTrue);
    expect(item.question.contains('본방과 관계없음을 명심할 것'), isTrue);
    expect(item.choices[item.correctIndex], contains('울릉도'));
    expect(item.choices[item.correctIndex], contains('독도'));
    expect(item.choices.any((c) => c.contains('시마네현')), isTrue);
    expect(item.choices.any((c) => c.contains('칙령 제41호')), isTrue);
    expect(item.choices.any((c) => c.contains('정계비')), isTrue);
    expect(item.choices[item.correctIndex].contains('시마네현'), isFalse);
  });

  test('DualPane 태정관은 다케시마=울릉·외 일도=독도와 본방 무관을 적는다', () {
    final page = HistoryPagesH1244.forTopic('HST1-244-01').firstWhere(
      (p) => p.title.contains('태정관'),
    );
    expect(page.story.contains('다케시마는 울릉도'), isTrue);
    expect(page.story.contains('외 일도는 독도'), isTrue);
    expect(page.story.contains('본방과 관계없음을 명심할 것'), isTrue);
  });

  test('임시 헌장 연습은 기존 6문항에 조문 해석 2문항을 더 둔다', () {
    expect(HistoryPracticeH1323.forTopic('HST1-323-01').length, 8);
    expect(HistoryPractice.forTopic('HST1-323-01').length, 8);
  });

  test('임시 헌장 제1·2조는 민주 공화제와 의정원 통치를 읽고 전제·입헌 군주·복벽과 섞지 않는다', () {
    final item = HistoryPracticeH1323.forTopic(
      'HST1-323-01',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.choices[item.correctIndex], contains('민주 공화제'));
    expect(item.choices[item.correctIndex], contains('임시 의정원'));
    expect(item.choices.any((c) => c.contains('대한국 국제')), isTrue);
    expect(item.choices.any((c) => c.contains('입헌 군주')), isTrue);
    expect(item.choices.any((c) => c.contains('복벽')), isTrue);
    expect(item.choices[item.correctIndex].contains('전제'), isFalse);
    expect(item.choices[item.correctIndex].contains('복벽'), isFalse);
  });

  test('임시 헌장 제3조는 인민 평등을 읽고 황제 주권·구황실 우대·복벽과 섞지 않는다', () {
    final item = HistoryPracticeH1323.forTopic(
      'HST1-323-01',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제3조'), isTrue);
    expect(item.choices[item.correctIndex], contains('평등'));
    expect(item.choices.any((c) => c.contains('황제')), isTrue);
    expect(item.choices.any((c) => c.contains('구황실')), isTrue);
    expect(item.choices.any((c) => c.contains('복벽')), isTrue);
    expect(item.choices[item.correctIndex].contains('황제'), isFalse);
    expect(item.choices[item.correctIndex].contains('구황실'), isFalse);
  });

  test('DualPane 민주 공화제는 제1조 민주공화제를 적고 9월 임시 헌법 주권 문장과 가른다', () {
    final page = HistoryPagesH1323.forTopic('HST1-323-01').firstWhere(
      (p) => p.title.contains('민주 공화제'),
    );
    expect(page.points.contains('제1조'), isTrue);
    expect(page.story.contains('민주공화제'), isTrue);
    expect(page.story.contains('주권이 대한 인민 전체에 있다'), isTrue);
    expect(page.points.contains('주권이 대한 인민 전체에 있다고 하다'), isFalse);
  });

  test('건국 강령 문항은 삼균과 토지 국유를 읽고 전제·즉시 독립·완전 사유와 섞지 않는다', () {
    final item = HistoryPracticeH1362.forTopic(
      'HST1-362-03',
    ).firstWhere((e) => e.id.endsWith('-P-9'));
    expectSourceSurface(item);
    expect(item.question.contains('총강 二'), isTrue);
    expect(item.question.contains('총강 三'), isTrue);
    expect(item.choices[item.correctIndex], contains('삼균'));
    expect(item.choices[item.correctIndex], contains('국유'));
    expect(item.choices.any((c) => c.contains('대한국 국제')), isTrue);
    expect(item.choices.any((c) => c.contains('즉시 독립')), isTrue);
    expect(item.choices.any((c) => c.contains('완전 사유')), isTrue);
    expect(item.choices[item.correctIndex].contains('전제'), isFalse);
    expect(item.choices[item.correctIndex].contains('즉시'), isFalse);
  });

  test('DualPane 건국 강령은 총강 二 삼균과 총강 三 토지 국유를 적는다', () {
    final page = HistoryPagesH1362.forTopic('HST1-362-03').firstWhere(
      (p) => p.title.contains('삼균'),
    );
    expect(page.story.contains('총강 二'), isTrue);
    expect(page.story.contains('지력'), isTrue);
    expect(page.story.contains('총강 三'), isTrue);
    expect(page.story.contains('국유'), isTrue);
  });

  test('모스크바 연습은 기존 6문항에 결정서 해석 2문항을 더 둔다', () {
    expect(HistoryPracticeH1412.forTopic('HST1-412-01').length, 8);
    expect(HistoryPractice.forTopic('HST1-412-01').length, 8);
  });

  test('모스크바 1항은 민주주의 임시 정부를 읽고 신탁만·단독·임정 승인과 섞지 않는다', () {
    final item = HistoryPracticeH1412.forTopic(
      'HST1-412-01',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('민주주의 임시정부'), isTrue);
    expect(item.choices[item.correctIndex], contains('임시 정부'));
    expect(item.choices.any((c) => c.contains('신탁만')), isTrue);
    expect(item.choices.any((c) => c.contains('단독')), isTrue);
    expect(item.choices.any((c) => c.contains('임정')), isTrue);
    expect(item.choices[item.correctIndex].contains('신탁만'), isFalse);
    expect(item.choices[item.correctIndex].contains('단독'), isFalse);
  });

  test('모스크바 신탁 조항은 5년 4개국을 읽고 중국 참석·위임 청원·즉시 독립과 섞지 않는다', () {
    final item = HistoryPracticeH1412.forTopic(
      'HST1-412-01',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('5년'), isTrue);
    expect(item.question.contains('미·소·영·중'), isTrue);
    expect(item.choices[item.correctIndex], contains('5년'));
    expect(item.choices[item.correctIndex], contains('4개국'));
    expect(item.choices.any((c) => c.contains('중국이 앉아')), isTrue);
    expect(item.choices.any((c) => c.contains('위임 통치')), isTrue);
    expect(item.choices.any((c) => c.contains('즉시 독립')), isTrue);
    expect(item.choices[item.correctIndex].contains('중국이 앉아'), isFalse);
    expect(item.choices[item.correctIndex].contains('위임'), isFalse);
  });

  test('DualPane 모스크바는 임시 정부와 신탁을 한 묶음으로 적는다', () {
    final page = HistoryPagesH1412.forTopic('HST1-412-01').firstWhere(
      (p) => p.title.contains('세 가지 결정'),
    );
    expect(page.story.contains('임시 정부'), isTrue);
    expect(page.story.contains('신탁만'), isTrue);
  });

  test('정전 연습은 기존 6문항에 조문 해석 2문항을 더 둔다', () {
    expect(HistoryPracticeH1431.forTopic('HST1-431-02').length, 8);
    expect(HistoryPractice.forTopic('HST1-431-02').length, 8);
  });

  test('정전 전문은 최후 평화 해결까지의 정전을 읽고 평화 조약·통일·한미 방위와 섞지 않는다', () {
    final item = HistoryPracticeH1431.forTopic(
      'HST1-431-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('최후적인 평화적 해결'), isTrue);
    expect(item.question.contains('지도'), isFalse);
    expect(item.choices[item.correctIndex], contains('정전'));
    expect(item.choices.any((c) => c.contains('평화 조약')), isTrue);
    expect(item.choices.any((c) => c.contains('통일')), isTrue);
    expect(item.choices.any((c) => c.contains('한미 상호 방위')), isTrue);
    expect(item.choices[item.correctIndex].contains('평화 조약'), isFalse);
    expect(item.choices[item.correctIndex].contains('통일'), isFalse);
  });

  test('정전 제1조 제1항은 군사분계선·2km 후퇴를 읽고 38선 원상·평화 조약·한미 방위와 섞지 않는다', () {
    final item = HistoryPracticeH1431.forTopic(
      'HST1-431-02',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('2km'), isTrue);
    expect(item.question.contains('지도'), isFalse);
    expect(item.choices[item.correctIndex], contains('군사분계선'));
    expect(item.choices[item.correctIndex], contains('2km'));
    expect(item.choices.any((c) => c.contains('38선')), isTrue);
    expect(item.choices.any((c) => c.contains('평화 조약')), isTrue);
    expect(item.choices.any((c) => c.contains('한미 상호 방위')), isTrue);
    expect(item.choices[item.correctIndex].contains('38선'), isFalse);
  });

  test('DualPane 정전은 군사분계선 2km와 평화 조약이 아님을 적는다', () {
    final page = HistoryPagesH1431.forTopic('HST1-431-02').firstWhere(
      (p) => p.title.contains('정전'),
    );
    expect(page.story.contains('2km'), isTrue);
    expect(page.story.contains('비무장지대'), isTrue);
    expect(page.story.contains('평화 조약이 아니다'), isTrue);
  });

  test('제헌 헌법 연습은 기존 6문항에 조문 해석 2문항을 더 둔다', () {
    expect(HistoryPracticeH1421.forTopic('HST1-421-02').length, 8);
    expect(HistoryPractice.forTopic('HST1-421-02').length, 8);
  });

  test('제헌 전문·제1·2조는 기미 법통과 민주 공화·국민주권을 읽고 전제·구황실·최고 인민과 섞지 않는다', () {
    final item = HistoryPracticeH1421.forTopic(
      'HST1-421-02',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('기미'), isTrue);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제2조'), isTrue);
    expect(item.choices[item.correctIndex], contains('민주 공화'));
    expect(item.choices[item.correctIndex], contains('국민주권'));
    expect(item.choices.any((c) => c.contains('대한국 국제')), isTrue);
    expect(item.choices.any((c) => c.contains('구황실')), isTrue);
    expect(item.choices.any((c) => c.contains('최고 인민')), isTrue);
    expect(item.choices[item.correctIndex].contains('전제'), isFalse);
    expect(item.choices[item.correctIndex].contains('구황실'), isFalse);
  });

  test('제헌 제53조는 국회 간선을 읽고 5·10 직선·황제 임명·유엔 지명과 섞지 않는다', () {
    final item = HistoryPracticeH1421.forTopic(
      'HST1-421-02',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제53조'), isTrue);
    expect(item.question.contains('무기명투표'), isTrue);
    expect(item.choices[item.correctIndex], contains('간선'));
    expect(item.choices.any((c) => c.contains('5·10')), isTrue);
    expect(item.choices.any((c) => c.contains('황제')), isTrue);
    expect(item.choices.any((c) => c.contains('유엔')), isTrue);
    expect(item.choices[item.correctIndex].contains('5·10'), isFalse);
    expect(item.choices[item.correctIndex].contains('황제'), isFalse);
  });

  test('DualPane 제헌은 전문·제1·2조와 제53조 간선을 적고 전제·직선과 가른다', () {
    final body = HistoryPagesH1421.forTopic('HST1-421-02').firstWhere(
      (p) => p.title.contains('7월 17일'),
    );
    expect(body.story.contains('제1조'), isTrue);
    expect(body.story.contains('제2조'), isTrue);
    expect(body.story.contains('대한국 국제'), isTrue);
    expect(body.story.contains('구황실'), isTrue);
    final vote = HistoryPagesH1421.forTopic('HST1-421-02').firstWhere(
      (p) => p.title.contains('국회가 뽑는'),
    );
    expect(vote.points.contains('제53조'), isTrue);
    expect(vote.story.contains('간선'), isTrue);
    expect(vote.story.contains('5·10'), isTrue);
  });

  test('농지 개혁 연습은 기존 6문항에 조문 해석 2문항을 더 둔다', () {
    expect(HistoryPracticeH1422.forTopic('HST1-422-03').length, 8);
    expect(HistoryPractice.forTopic('HST1-422-03').length, 8);
  });

  test('농지 제1·5조는 유상 매수를 읽고 무상 몰수·과전법·반민 특위와 섞지 않는다', () {
    final item = HistoryPracticeH1422.forTopic(
      'HST1-422-03',
    ).firstWhere((e) => e.id.endsWith('-P-7'));
    expectSourceSurface(item);
    expect(item.question.contains('제1조'), isTrue);
    expect(item.question.contains('제5조'), isTrue);
    expect(item.choices[item.correctIndex], contains('유상 매수'));
    expect(item.choices.any((c) => c.contains('무상 몰수')), isTrue);
    expect(item.choices.any((c) => c.contains('과전법')), isTrue);
    expect(item.choices.any((c) => c.contains('반민 특위')), isTrue);
    expect(item.choices[item.correctIndex].contains('무상'), isFalse);
    expect(item.choices[item.correctIndex].contains('반민'), isFalse);
  });

  test('농지 제8·12조는 3정보와 지가 증권을 읽고 무제한·상환 영수증·이북 방식과 섞지 않는다', () {
    final item = HistoryPracticeH1422.forTopic(
      'HST1-422-03',
    ).firstWhere((e) => e.id.endsWith('-P-8'));
    expectSourceSurface(item);
    expect(item.question.contains('제8조'), isTrue);
    expect(item.question.contains('제12조'), isTrue);
    expect(item.choices[item.correctIndex], contains('3정보'));
    expect(item.choices[item.correctIndex], contains('지가 증권'));
    expect(item.choices.any((c) => c.contains('무제한')), isTrue);
    expect(item.choices.any((c) => c.contains('상환 영수증')), isTrue);
    expect(item.choices.any((c) => c.contains('이북')), isTrue);
    expect(item.choices[item.correctIndex].contains('상환 영수증'), isFalse);
    expect(item.choices[item.correctIndex].contains('이북'), isFalse);
  });

  test('DualPane 농지는 제1·5조 유상과 제12조 3정보·제8조 지가 증권을 적는다', () {
    final buy = HistoryPagesH1422.forTopic('HST1-422-03').firstWhere(
      (p) => p.title.contains('유상'),
    );
    expect(buy.story.contains('제1조'), isTrue);
    expect(buy.story.contains('제5조'), isTrue);
    expect(buy.story.contains('무상 몰수'), isTrue);
    final cap = HistoryPagesH1422.forTopic('HST1-422-03').firstWhere(
      (p) => p.title.contains('3정보'),
    );
    expect(cap.points.contains('제12조'), isTrue);
    expect(cap.points.contains('제8조'), isTrue);
    expect(cap.story.contains('상환 영수증'), isTrue);
  });
}
