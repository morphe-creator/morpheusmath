import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_confusion.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_examples.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_sense_lessons.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_sense_block.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all school bands have vocabulary entries', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();

    expect(entries, isNotEmpty);
    for (final band in KoreanVocabularyTrainingBand.values) {
      expect(
        entries.where((entry) => entry.band == band),
        isNotEmpty,
        reason: '${band.title}에 학습 항목이 없습니다.',
      );
    }
  });

  test(
    'vocabulary entries have unique ids and visible learning fields',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();

      expect(
        entries.map((entry) => entry.id).toSet(),
        hasLength(entries.length),
      );
      expect(
        entries.every(
          (entry) =>
              entry.id.trim().isNotEmpty &&
              entry.word.trim().isNotEmpty &&
              entry.meaning.trim().isNotEmpty &&
              entry.partOfSpeech.trim().isNotEmpty,
        ),
        isTrue,
      );
    },
  );

  test(
    'official vocabulary is mapped through elementary and middle bands',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();

      expect(
        entries.where(
          (entry) =>
              entry.source.startsWith('국립국어원') &&
              entry.band == KoreanVocabularyTrainingBand.elementary5to6,
        ),
        isNotEmpty,
      );
      expect(
        entries.where(
          (entry) =>
              entry.source.startsWith('국립국어원') &&
              entry.band == KoreanVocabularyTrainingBand.middle1,
        ),
        isNotEmpty,
      );
    },
  );

  test('quiz candidates do not repeat the same written word', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();

    for (final band in KoreanVocabularyTrainingBand.values) {
      final candidates = KoreanVocabularyTrainingRepository.uniqueWords(
        entries.where((entry) => entry.band == band),
      );
      expect(
        candidates.map((entry) => entry.word).toSet(),
        hasLength(candidates.length),
      );
      expect(
        candidates.map((entry) => entry.shortMeaning).toSet().length,
        greaterThanOrEqualTo(4),
      );
    }
  });

  test('homonym learning groups preserve multiple meanings per word', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final groups = KoreanVocabularyTrainingRepository.homonymGroups(entries);

    expect(groups, isNotEmpty);
    expect(
      groups.every(
        (group) =>
            group.length > 1 &&
            group.every((entry) => entry.word == group.first.word),
      ),
      isTrue,
    );
    expect(groups.any((group) => group.length >= 3), isTrue);
  });

  test('homonym groups are split into ten-group learning units', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final groups = KoreanVocabularyTrainingRepository.homonymGroups(entries);
    final units = KoreanVocabularyTrainingRepository.chunkHomonymGroups(groups);

    expect(units, isNotEmpty);
    expect(units.every((unit) => unit.length <= 10), isTrue);
    expect(units.expand((unit) => unit).length, groups.length);
    expect(units.first, hasLength(10));
  });

  test('hard words move up and are not copied into two grades', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final kiln = entries.firstWhere((entry) => entry.id == 'official-4-00036');
    final shed = entries.firstWhere((entry) => entry.id == 'official-4-00001');
    expect(kiln.word, '가마');
    expect(kiln.band, KoreanVocabularyTrainingBand.elementary5to6);
    expect(shed.word, '가건물');
    expect(shed.band, KoreanVocabularyTrainingBand.middle3);

    final highSchool = entries.where(
      (entry) => entry.band.index >= KoreanVocabularyTrainingBand.high1.index,
    );
    expect(
      highSchool.where((entry) => entry.source == '교육과정 기반 제작'),
      hasLength(60),
    );
    expect(
      entries.any((entry) => entry.id.startsWith('high-extension-')),
      isFalse,
    );
    final counts = [
      for (final band in [
        KoreanVocabularyTrainingBand.high1,
        KoreanVocabularyTrainingBand.high2,
        KoreanVocabularyTrainingBand.high3,
      ])
        entries.where((entry) => entry.band == band).length,
    ];
    expect(counts.every((count) => count > 1000), isTrue);
    expect((counts[0] - counts[1]).abs(), lessThan(30));
    expect((counts[1] - counts[2]).abs(), lessThan(30));

    final seen = <String>{};
    for (final entry in entries) {
      expect(
        seen.add('${entry.word}|${entry.homonymNumber}|${entry.meaning}'),
        isTrue,
        reason: entry.word,
      );
    }
  });

  test('every vocabulary entry has a checked example sentence', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();

    expect(
      entries.every(
        (entry) =>
            entry.exampleSentence.isNotEmpty &&
            _containsHeadword(entry.exampleSentence, entry.word),
      ),
      isTrue,
    );
    expect(
      entries
          .where(
            (entry) =>
                entry.band.index >= KoreanVocabularyTrainingBand.high1.index,
          )
          .every((entry) => entry.example != null),
      isTrue,
    );
  });

  test('elementary vocabulary includes practical example sentences', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    const expected = <String, String>{
      '가보': '할머니는 집안의 가보인 자개장을 소중히 보관하신다.',
      '가하다': '‘가하다’는 소스가 싱거울 때 간장을 조금 가하여 맛을 더하는 것처럼, 무엇을 보태는 일을 말해.',
      '감속': '횡단보도 앞에서는 자동차가 미리 감속해야 한다.',
      '갑질': '가게 주인이 직원에게 무리한 일을 시키는 것은 갑질이다.',
      '결산': '동아리 회계 담당자는 학기 말에 회비 사용 내역을 결산해 공개했다.',
      '결식': '아침 결식을 줄이기 위해 학교에서 간편한 아침 식사를 제공했다.',
      '공복': '공복에 운동할 때는 몸 상태를 살피고 물을 충분히 마시자.',
      '공지': '학교 앱에 운동회 준비물과 모이는 시간이 공지되었다.',
      '교외': '교외 체험학습을 떠나기 전에 선생님이 안전 수칙을 안내했다.',
      '구비': '도서관은 새 학기 수업에 필요한 참고 도서를 구비했다.',
    };

    for (final item in expected.entries) {
      final matches = entries.where(
        (entry) =>
            entry.word == item.key &&
            entry.band == KoreanVocabularyTrainingBand.elementary5to6,
      );
      expect(matches, isNotEmpty, reason: item.key);
      expect(matches.first.exampleSentence, item.value);
    }
  });

  test('dictionary sentences follow the official first sense', () async {
    expect(
      KoreanVocabularyExamples.build(
        word: '가건물',
        meaning: '임시로 지은 건물.',
        partOfSpeech: '명사',
      ),
      '가건물은 임시로 지은 건물이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '가다',
        meaning: '한 곳에서 다른 곳으로 위치를 옮기다.',
        partOfSpeech: '동사',
      ),
      '‘가다’는 ‘한 곳에서 다른 곳으로 위치를 옮기다’는 뜻이다.',
    );

    final entries = await KoreanVocabularyTrainingRepository.load();
    final building = entries.firstWhere(
      (entry) => entry.id == 'official-4-00001',
    );
    expect(building.word, '가건물');
    expect(building.band, KoreanVocabularyTrainingBand.middle3);
    expect(building.exampleSentence, '운동회의 가건물은 잠시 쓰려고 지은 건물이었다.');
    final gate = entries.firstWhere((entry) => entry.id == 'official-4-00255');
    expect(gate.word, '개찰구');
    expect(gate.senseLessons, isNotEmpty);
    expect(gate.exampleSentence, '사전을 보니 개찰구는 예전에 개표구를 이르던 말이었다.');
    expect(
      KoreanVocabularyExamples.build(
        word: '가마',
        meaning: '숯이나 도자기ㆍ기와ㆍ벽돌 따위를 구워 내는 시설. 예전에는 주로 장작으로 불을 땠다.',
        partOfSpeech: '명사',
      ),
      '가마는 숯이나 도자기ㆍ기와ㆍ벽돌 따위를 구워 내는 시설이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '가물거리다',
        meaning: '[1]「1」작고 약한 불빛 따위가 사라질 듯 말 듯 움직이다.',
        partOfSpeech: '동사',
      ),
      '‘가물거리다’는 ‘작고 약한 불빛 따위가 사라질 듯 말 듯 움직이다’는 뜻이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '거듭',
        meaning: '어떤 일을 되풀이하여.',
        partOfSpeech: '부사',
      ),
      '‘거듭’은 ‘어떤 일을 되풀이하여’라는 뜻이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '가계',
        meaning: '한집안 살림의 수입과 지출의 상태.',
        partOfSpeech: '명사',
        homonymNumber: 8,
      ),
      '가계의 수입과 지출을 기록해 보니 불필요한 지출이 보였다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '가곡',
        meaning: '우리나라 전통 성악곡의 하나.',
        partOfSpeech: '명사',
        homonymNumber: 999,
      ),
      contains('‘가곡’'),
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '가동',
        meaning: '사람이나 기계 따위가 움직여 일함.',
        partOfSpeech: '명사',
      ),
      '가동은 사람이나 기계 따위가 움직여 일함을 뜻한다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '도달',
        meaning: '목적한 곳이나 수준에 다다름.',
        partOfSpeech: '명사',
      ),
      '도달은 목적한 곳이나 수준에 다다름을 뜻한다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '가장무도회',
        meaning: '사람들이 갖가지로 외모를 가장하고 춤을 추는 모임.',
        partOfSpeech: '명사',
      ),
      '가장무도회는 사람들이 갖가지로 외모를 가장하고 춤을 추는 모임이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '십자',
        meaning: '十 자와 같은 모양.',
        partOfSpeech: '명사',
      ),
      '십자는 열 십 자와 같은 모양이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '병환',
        meaning: '‘병04「1」’의 높임말.',
        partOfSpeech: '명사',
      ),
      '병환은 병의 높임말이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '송골매',
        meaning: '맷과의 새. 편 날개의 길이는 30cm, 부리의 길이는 2.7cm 정도이다.',
        partOfSpeech: '명사',
      ),
      '송골매는 맷과의 새이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '엑스선',
        meaning: '파장 0.01~100옹스트롬(Å)으로 감마선과 자외선의 중간 파장에 해당하는 전자기파. 눈에 보이지 않는다.',
        partOfSpeech: '명사',
      ),
      '엑스선은 파장 0.01~100옹스트롬으로 감마선과 자외선의 중간 파장에 해당하는 전자기파이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '들기름',
        meaning: '들깨로 짠 기름.',
        partOfSpeech: '명사',
      ),
      '들기름은 들깨로 짠 기름이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '교양',
        meaning: '가르치어 기름.',
        partOfSpeech: '명사',
      ),
      '교양은 가르치어 기름을 뜻한다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '끝소리',
        meaning: '음절의 구성에서 마지막 소리인 자음.',
        partOfSpeech: '명사',
      ),
      '끝소리는 음절의 구성에서 마지막 소리인 자음이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '청해',
        meaning: '푸른 바다.',
        partOfSpeech: '명사',
      ),
      '청해는 푸른 바다이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '금자탑',
        meaning: '‘金’ 자 모양의 탑이라는 뜻으로, 피라미드를 이르던 말.',
        partOfSpeech: '명사',
      ),
      '금자탑은 쇠 금 자 모양의 탑이라는 뜻으로, 피라미드를 이르던 말이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '만수산',
        meaning: '「1」→ 완서우산.',
        partOfSpeech: '명사',
      ),
      '만수산은 완서우산이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '모바일',
        meaning: '*외래어 표기 심의 위원회 심의 후, 등재 예정',
        partOfSpeech: '명사',
      ),
      '‘모바일’은 글에서 뜻을 확인하는 낱말이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '훈육',
        meaning: '품성이나 도덕 따위를 가르쳐 기름.',
        partOfSpeech: '명사',
      ),
      '훈육은 품성이나 도덕 따위를 가르쳐 기름을 뜻한다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '덕택',
        meaning: '베풀어 준 은혜나 도움.',
        partOfSpeech: '명사',
      ),
      '덕택은 베풀어 준 은혜나 도움이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '서식',
        meaning: '생물 따위가 일정한 곳에 자리를 잡고 삶.',
        partOfSpeech: '명사',
      ),
      '서식은 생물 따위가 일정한 곳에 자리를 잡고 삶을 뜻한다.',
    );
  });

  test('confusable elementary words use a scene and a note', () async {
    expect(
      KoreanVocabularyExamples.build(
        word: '고기',
        meaning: '듣는 이에게 가까운 곳을 가리키는 지시 대명사.',
        partOfSpeech: '대명사',
        practical: true,
      ),
      '선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '계발',
        meaning: '슬기나 재능, 사상 따위를 일깨워 줌.',
        partOfSpeech: '명사',
        practical: true,
      ),
      '독서 모임은 학생의 생각과 재능을 계발하는 시간이다.',
    );
    expect(
      KoreanVocabularyExamples.build(
        word: '시방',
        meaning: '말하는 바로 이때.',
        partOfSpeech: '부사',
        practical: true,
      ),
      '선생님은 시방이 떠날 때라고 말씀하셨다.',
    );
    expect(KoreanVocabularyConfusion.noteFor('고기', 2), contains('가까운 곳'));
    expect(KoreanVocabularyConfusion.noteFor('결식', 0), contains('결석'));
    expect(KoreanVocabularyConfusion.noteFor('말씨', 0), contains('방언'));
    expect(KoreanVocabularyConfusion.noteFor('계발', 0), contains('개발'));
    expect(KoreanVocabularyConfusion.noteFor('시방', 2), contains('지금'));

    final entries = await KoreanVocabularyTrainingRepository.load();
    final place = entries.firstWhere(
      (entry) => entry.word == '고기' && entry.homonymNumber == 2,
    );
    expect(place.band, KoreanVocabularyTrainingBand.elementary5to6);
    expect(place.exampleSentence, '선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.');
    expect(place.confusionNote, contains('식탁의 고기'));

    final speech = entries.firstWhere((entry) => entry.word == '말씨');
    expect(speech.confusionNote, contains('방언'));
    expect(speech.exampleSentence, endsWith('편했다.'));
  });

  test('elementary sense batches show one example per sense', () async {
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    final entries = await KoreanVocabularyTrainingRepository.load();
    final elementary =
        entries
            .where(
              (entry) =>
                  entry.band == KoreanVocabularyTrainingBand.elementary5to6,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final expectedKeys = KoreanVocabularySenseLessons.batchKeys
        .take(1112)
        .where((key) => key != '가이|0')
        .toList();
    expect(elementary.length, 1111);
    expect(
      elementary
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList(),
      expectedKeys,
    );
    expect(elementary[1099].word, '화제');
    expect(elementary[1099].homonymNumber, 7);
    expect(elementary[1099].senseLessons, isNotEmpty);
    expect(elementary.last.word, '희귀');
    expect(elementary.last.homonymNumber, 0);
    final batch = elementary;
    expect(KoreanVocabularySenseLessons.batchKeys.first, '가동|7');
    expect(KoreanVocabularySenseLessons.batchKeys[99], '구호|4');
    expect(KoreanVocabularySenseLessons.batchKeys[100], '궤|3');
    expect(KoreanVocabularySenseLessons.batchKeys[199], '담력|0');
    expect(KoreanVocabularySenseLessons.batchKeys[200], '답례|0');
    expect(KoreanVocabularySenseLessons.batchKeys[299], '모태|2');
    expect(KoreanVocabularySenseLessons.batchKeys[300], '모토|3');
    expect(KoreanVocabularySenseLessons.batchKeys[399], '봉사|1');
    expect(KoreanVocabularySenseLessons.batchKeys[400], '부귀|2');
    expect(KoreanVocabularySenseLessons.batchKeys[499], '소모|2');
    expect(KoreanVocabularySenseLessons.batchKeys[500], '소신|4');
    expect(KoreanVocabularySenseLessons.batchKeys[599], '압핀|0');
    expect(KoreanVocabularySenseLessons.batchKeys[600], '앗다|1');
    expect(KoreanVocabularySenseLessons.batchKeys[699], '이야아|0');
    expect(KoreanVocabularySenseLessons.batchKeys[700], '이에|0');
    expect(KoreanVocabularySenseLessons.batchKeys[799], '제휴|0');
    expect(KoreanVocabularySenseLessons.batchKeys[800], '젠장|0');
    expect(KoreanVocabularySenseLessons.batchKeys[899], '채|6');
    expect(KoreanVocabularySenseLessons.batchKeys[900], '채비|0');
    expect(KoreanVocabularySenseLessons.batchKeys[999], '파워|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1000], '파편|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1099], '화교|2');
    expect(KoreanVocabularySenseLessons.batchKeys[1100], '화제|7');
    expect(KoreanVocabularySenseLessons.batchKeys[1111], '희귀|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1112], '가계|6');
    expect(KoreanVocabularySenseLessons.batchKeys[1211], '결투|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1212], '겹겹이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1311], '국무|2');
    expect(KoreanVocabularySenseLessons.batchKeys[1312], '국번|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1411], '기운|3');
    expect(KoreanVocabularySenseLessons.batchKeys[1412], '기웃|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1511], '노리개|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1512], '노사|7');
    expect(KoreanVocabularySenseLessons.batchKeys[1611], '도모하다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1612], '도미|4');
    expect(KoreanVocabularySenseLessons.batchKeys[1712], '만국|0');
    expect(KoreanVocabularySenseLessons.batchKeys[1812], '문과|1');
    expect(KoreanVocabularySenseLessons.batchKeys[1912], '버러지|0');
    expect(KoreanVocabularySenseLessons.batchKeys[2012], '비고|5');
    expect(KoreanVocabularySenseLessons.batchKeys[2112], '상투|1');
    expect(KoreanVocabularySenseLessons.batchKeys[2212], '소속감|0');
    expect(KoreanVocabularySenseLessons.batchKeys[2312], '시샘|0');
    expect(KoreanVocabularySenseLessons.batchKeys[2412], '약화|1');
    expect(KoreanVocabularySenseLessons.batchKeys[2512], '영적|1');
    expect(KoreanVocabularySenseLessons.batchKeys[2662], '으흠|0');
    expect(KoreanVocabularySenseLessons.batchKeys[2812], '전보|4');
    expect(KoreanVocabularySenseLessons.batchKeys[2962], '지모|4');
    expect(KoreanVocabularySenseLessons.batchKeys[3112], '치사|3');
    expect(KoreanVocabularySenseLessons.batchKeys[3262], '품목|1');
    expect(KoreanVocabularySenseLessons.batchKeys[3412], '휴관|0');
    expect(KoreanVocabularySenseLessons.batchKeys[3434], '가|5');
    expect(KoreanVocabularySenseLessons.batchKeys[3584], '결핵|0');
    expect(KoreanVocabularySenseLessons.batchKeys[3734], '과실|1');
    expect(KoreanVocabularySenseLessons.batchKeys[3884], '꼭꼭|2');
    expect(KoreanVocabularySenseLessons.batchKeys[4034], '니나노|0');
    expect(KoreanVocabularySenseLessons.batchKeys[4184], '도태|1');
    expect(KoreanVocabularySenseLessons.batchKeys[4334], '말초|0');
    expect(KoreanVocabularySenseLessons.batchKeys[4484], '밀밭|0');
    expect(KoreanVocabularySenseLessons.batchKeys[4634], '변한|0');
    expect(KoreanVocabularySenseLessons.batchKeys[4784], '빗장|0');
    expect(KoreanVocabularySenseLessons.batchKeys[4934], '생식|3');
    expect(KoreanVocabularySenseLessons.batchKeys[5083], '수난|2');
    expect(KoreanVocabularySenseLessons.batchKeys[5084], '가건물|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5233], '개정하다|2');
    expect(KoreanVocabularySenseLessons.batchKeys[5234], '개찰구|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5383], '고구마튀김|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5384], '고급품|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5533], '광고비|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5534], '광고주|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5683], '근접하다|1');
    expect(KoreanVocabularySenseLessons.batchKeys[5684], '글공부|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5833], '꿇어앉다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5834], '꿈자리|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5983], '녹아내리다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[5984], '녹아들다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6133], '대놓고|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6134], '대담하다|1');
    expect(KoreanVocabularySenseLessons.batchKeys[6283], '동성동본|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6284], '동심|2');
    expect(KoreanVocabularySenseLessons.batchKeys[6433], '떳떳이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6434], '떼죽음|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6583], '머위|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6584], '먹잇감|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6733], '무의식중|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6734], '무자비하다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6883], '반짇고리|0');
    expect(KoreanVocabularySenseLessons.batchKeys[6884], '반질반질하다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[7084], '복자|5');
    expect(KoreanVocabularySenseLessons.batchKeys[7284], '빚어지다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[7484], '생채기|0');
    expect(KoreanVocabularySenseLessons.batchKeys[7684], '수리공|0');
    expect(KoreanVocabularySenseLessons.batchKeys[7884], '심상|4');
    expect(KoreanVocabularySenseLessons.batchKeys[8084], '어슴푸레하다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[8284], '오색실|0');
    expect(KoreanVocabularySenseLessons.batchKeys[8484], '으스대다|0');
    expect(KoreanVocabularySenseLessons.batchKeys[8684], '자유업|0');
    expect(KoreanVocabularySenseLessons.batchKeys[8884], '정체성|1');
    expect(KoreanVocabularySenseLessons.batchKeys[9084], '지출액|0');
    expect(KoreanVocabularySenseLessons.batchKeys[9284], '초래하다|1');
    expect(KoreanVocabularySenseLessons.batchKeys[9484], '타락|2');
    expect(KoreanVocabularySenseLessons.batchKeys[9684], '평안|2');
    expect(KoreanVocabularySenseLessons.batchKeys[9884], '헛되이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10084], '흰둥이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10089], '수능|0');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in batch) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 383);

    expect(
      batch.firstWhere((entry) => entry.word == '가락').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '가하다').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '겹다').senseLessons,
      hasLength(3),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '각기').senseLessons,
      hasLength(2),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '고랑').senseLessons,
      hasLength(2),
    );

    final place = batch.firstWhere(
      (entry) => entry.word == '고기' && entry.homonymNumber == 2,
    );
    expect(place.senseLessons, hasLength(3));
    expect(place.senseLessons.map((lesson) => lesson.synonym).toList(), [
      '거기',
      '그곳',
      '그것',
    ]);
    expect(place.exampleSentence, '선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.');
    expect(
      batch
          .firstWhere((entry) => entry.word == '결식')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '계발')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '공복')
          .senseLessons
          .single
          .synonym,
      '빈속',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '교외')
          .senseLessons
          .single
          .synonym,
      '학교 밖',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '가마' && entry.homonymNumber == 2)
          .senseLessons
          .single
          .synonym,
      '도자기 가마',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '구애' && entry.homonymNumber == 2)
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '구애' && entry.homonymNumber == 3)
          .senseLessons
          .single
          .synonym,
      '거리낌',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '골')
          .senseLessons
          .single
          .synonym,
      '화',
    );
    final suppose = batch.firstWhere((entry) => entry.word == '가령');
    expect(suppose.senseLessons, hasLength(2));
    expect(suppose.exampleSentence, contains('‘가령’은'));
    expect(
      batch
          .firstWhere((entry) => entry.word == '고이다')
          .senseLessons
          .first
          .synonym,
      '받치다',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '괴다')
          .senseLessons
          .first
          .synonym,
      '받치다',
    );

    expect(
      batch.firstWhere((entry) => entry.word == '궤').senseLessons,
      hasLength(2),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '꼴딱').senseLessons,
      hasLength(4),
    );
    const quoted = ['긴긴', '까옥', '깍깍', '꼴딱', '꼼작', '끼익', '낄낄', '낑낑', '단연', '달달'];
    for (final word in quoted) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch
          .firstWhere((entry) => entry.word == '기타')
          .senseLessons
          .single
          .synonym,
      '그 밖의 것',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '김')
          .senseLessons
          .single
          .synonym,
      '잡풀',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '기도')
          .senseLessons
          .single
          .synonym,
      '꾀함',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '길' && entry.homonymNumber == 5)
          .senseLessons
          .first
          .synonym,
      '길이 단위',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '뉘다' && entry.homonymNumber == 1)
          .senseLessons
          .first
          .synonym,
      '눕히다',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '내외' && entry.homonymNumber == 2)
          .senseLessons[2]
          .synonym,
      '부부',
    );
    expect(
      batch
          .skip(100)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      34,
    );
    expect(
      batch
          .skip(200)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      42,
    );
    expect(
      batch
          .skip(300)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      28,
    );
    expect(
      batch
          .skip(400)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      32,
    );
    expect(
      batch
          .skip(500)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      30,
    );
    expect(
      batch
          .skip(600)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      35,
    );
    expect(
      batch
          .skip(700)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      31,
    );
    expect(
      batch
          .skip(800)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      41,
    );
    expect(
      batch
          .skip(900)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      29,
    );
    expect(
      batch
          .skip(1000)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      37,
    );
    expect(
      batch
          .skip(1100)
          .take(100)
          .where((entry) => entry.senseLessons.length > 1)
          .length,
      6,
    );
    final speech = batch.firstWhere((entry) => entry.word == '말씨');
    expect(speech.senseLessons, hasLength(3));
    expect(speech.exampleSentence, endsWith('편했다.'));
    expect(speech.senseLessons.last.synonym, '방언');
    expect(
      batch.firstWhere((entry) => entry.word == '되').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '띵띵').senseLessons,
      hasLength(5),
    );
    for (final word in ['똑딱', '띵띵', '만날']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch
          .firstWhere((entry) => entry.word == '도서')
          .senseLessons
          .single
          .synonym,
      '섬',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '동지')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '명년')
          .senseLessons
          .single
          .synonym,
      '내년',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '명사')
          .senseLessons
          .first
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '마력')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '마실')
          .senseLessons
          .single
          .synonym,
      '이웃 나들이',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '매다')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '당면')
          .senseLessons
          .first
          .synonym,
      '눈앞의 일',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '미역')
          .senseLessons
          .single
          .synonym,
      '물놀이',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '보도')
          .senseLessons
          .single
          .synonym,
      '소식 알림',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '미치다')
          .senseLessons
          .first
          .synonym,
      '닿다',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '봉사')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '무사')
          .senseLessons
          .first
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '발병' && entry.homonymNumber == 1)
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '발병' && entry.homonymNumber == 3)
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch.firstWhere((entry) => entry.word == '방침').senseLessons[1].synonym,
      '나침반 바늘',
    );
    expect(
      batch.firstWhere((entry) => entry.word == '별종').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '발딱').exampleSentence,
      contains('‘발딱’은'),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '부처')
          .senseLessons
          .single
          .synonym,
      '정부 부처',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '사상')
          .senseLessons
          .single
          .synonym,
      '역사상의 일',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '사인')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '소매')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '세기')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '사서')
          .senseLessons
          .first
          .synonym,
      '역사책',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '소경')
          .senseLessons
          .first
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '새다')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '삼다')
          .senseLessons
          .first
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '사주')
          .senseLessons
          .single
          .synonym,
      '부추김',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '사찰')
          .senseLessons
          .single
          .synonym,
      '절',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '서리')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch.firstWhere((entry) => entry.word == '삭다').senseLessons,
      hasLength(8),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '빡빡').senseLessons,
      hasLength(6),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '사리다').senseLessons,
      hasLength(6),
    );
    for (final word in ['빡빡', '삑삑', '삥', '삭삭', '살랑']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch
          .firstWhere((entry) => entry.word == '소화')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '소재')
          .senseLessons
          .first
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '소장')
          .senseLessons
          .single
          .synonym,
      '소의 우두머리',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '시공')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '시위')
          .senseLessons
          .single
          .synonym,
      '활시위',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '신장')
          .senseLessons
          .single
          .synonym,
      '늘어남',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '암기')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '실례')
          .senseLessons
          .single
          .synonym,
      '실제 보기',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '수')
          .senseLessons
          .single
          .synonym,
      '수놓기',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '시방')
          .senseLessons
          .first
          .synonym,
      '지금',
    );
    expect(
      batch.firstWhere((entry) => entry.word == '시방').exampleSentence,
      '선생님은 시방이 떠날 때라고 말씀하셨다.',
    );
    expect(
      batch.firstWhere((entry) => entry.word == '암만').exampleSentence,
      contains('‘암만’은'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '앗다').senseLessons,
      hasLength(3),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '양식' && entry.homonymNumber == 4)
          .senseLessons,
      hasLength(3),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '이목').senseLessons,
      hasLength(3),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '연고').senseLessons,
      hasLength(3),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '오라비').senseLessons,
      hasLength(3),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '얌체')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '오만')
          .senseLessons
          .single
          .synonym,
      '매우 여러 가지',
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '양산')
          .senseLessons
          .single
          .synonym,
      isNull,
    );
    for (final word in ['앙앙', '오만', '오목', '옴폭']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch.firstWhere((entry) => entry.word == '약자').senseLessons.first.aside,
      contains('줄임'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '양산').senseLessons.first.aside,
      contains('우산'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '의사').senseLessons.first.aside,
      contains('병'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '영상').senseLessons.first.aside,
      contains('화면'),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '이해')
          .senseLessons
          .single
          .synonym,
      '이익과 손해',
    );
    expect(
      batch.firstWhere((entry) => entry.word == '재미').senseLessons.first.aside,
      contains('즐거'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '제비').senseLessons.first.aside,
      contains('새'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '장사').senseLessons.first.aside,
      contains('물건'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '작자').senseLessons,
      hasLength(5),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '인사' && entry.homonymNumber == 3)
          .senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '제어').senseLessons,
      hasLength(3),
    );
    for (final word in ['잉잉', '잘록']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch.firstWhere((entry) => entry.word == '안팎').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '손상').senseLessons,
      hasLength(4),
    );
    final placeAside = batch.firstWhere(
      (entry) => entry.word == '고기' && entry.homonymNumber == 2,
    );
    expect(placeAside.senseLessons.first.aside, contains('표준어'));
    expect(placeAside.senseLessons.first.aside, contains('살코기'));
    expect(placeAside.senseLessons[1].aside, isNull);
    expect(
      batch.firstWhere((entry) => entry.word == '가동').senseLessons.first.aside,
      isNull,
    );
    expect(
      batch.firstWhere((entry) => entry.word == '소화').senseLessons.first.aside,
      contains('불'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '봉사').senseLessons.first.aside,
      contains('시각 장애인'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '짜이다').senseLessons,
      hasLength(6),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '죄다' && entry.homonymNumber == 1)
          .senseLessons,
      hasLength(5),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '창조').senseLessons,
      hasLength(3),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '쫄쫄').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '지속').exampleSentence,
      contains('오래'),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '조기' && entry.homonymNumber == 3)
          .senseLessons
          .first
          .aside,
      contains('물고기'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '차도').senseLessons.first.aside,
      contains('길'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '지치다').senseLessons.first.aside,
      contains('피곤'),
    );
    for (final word in ['젠장', '진탕', '짐짓', '쫄쫄', '찰싹', '찰찰']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    for (final number in [1, 2, 3]) {
      expect(
        batch
            .firstWhere(
              (entry) => entry.word == '찍찍' && entry.homonymNumber == number,
            )
            .exampleSentence,
        contains('‘찍찍’은'),
        reason: '찍찍|$number',
      );
    }
    expect(
      batch.firstWhere((entry) => entry.word == '탈탈').senseLessons,
      hasLength(6),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '켜다').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '토양').senseLessons,
      hasLength(3),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '총기').senseLessons.first.aside,
      contains('총'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '통장').senseLessons.first.aside,
      contains('은행'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '칼집').senseLessons.first.aside,
      contains('꽂'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '파워').senseLessons.first.aside,
      contains('힘'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '켜다').senseLessons.first.aside,
      contains('불'),
    );
    for (final word in ['쳇', '칠팔', '콜록', '콜콜', '킥킥', '킬킬', '탈탈']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch.firstWhere((entry) => entry.word == '폭').senseLessons,
      hasLength(11),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '픽').senseLessons,
      hasLength(6),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '패').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '폐지').senseLessons.first.aside,
      contains('종이'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '푸드').senseLessons.first.aside,
      contains('음식'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '해치').senseLessons.first.aside,
      contains('해태'),
    );
    expect(
      batch
          .firstWhere((entry) => entry.word == '학력' && entry.homonymNumber == 1)
          .senseLessons
          .first
          .aside,
      contains('경력'),
    );
    for (final word in ['폭', '폴짝', '퐁퐁', '픽', '핑핑', '하긴', '한갓', '한낱', '함빡']) {
      expect(
        batch.firstWhere((entry) => entry.word == word).exampleSentence,
        contains('‘$word’은'),
        reason: word,
      );
    }
    expect(
      batch.firstWhere((entry) => entry.word == '휘').senseLessons,
      hasLength(4),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '휘휘').senseLessons,
      hasLength(2),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '화제').senseLessons.first.aside,
      contains('화재'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '회수').senseLessons.first.aside,
      contains('횟수'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '회화').senseLessons.first.aside,
      contains('그림'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '휴교').senseLessons.first.aside,
      contains('휴강'),
    );
    expect(
      batch.firstWhere((entry) => entry.word == '희귀').senseLessons.first.aside,
      contains('회귀'),
    );
    expect(KoreanVocabularySenseLessons.asideKeys, hasLength(2256));
    for (final key in KoreanVocabularySenseLessons.asideKeys) {
      expect(
        KoreanVocabularySenseLessons.batchKeys,
        contains(key),
        reason: key,
      );
      final bar = key.lastIndexOf('|');
      final word = key.substring(0, bar);
      final number = int.parse(key.substring(bar + 1));
      if (word == '가이' && number == 0) {
        expect(
          KoreanVocabularyTrainingRepository.isExcludedFromStudy(
            'official-4-00079',
          ),
          isTrue,
        );
        continue;
      }
      final entry = entries.firstWhere(
        (item) =>
            item.word == word &&
            item.homonymNumber == number &&
            item.senseLessons.isNotEmpty,
        orElse: () => throw StateError(key),
      );
      expect(entry.senseLessons.first.aside, isNotEmpty, reason: key);
    }
  });

  test('middle1 first hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(2322));
    final window = middle.take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '가계|6');
    expect(keys.last, '결투|0');
    expect(middle[100].word, '겹겹이');
    expect(middle[100].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1112).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 35);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('걸쇠', 1).senseLessons, hasLength(5));
    expect(pick('개털', 0).senseLessons, hasLength(4));
    expect(pick('가도', 7).senseLessons, hasLength(3));
    expect(pick('가리개', 0).senseLessons, hasLength(3));
    expect(pick('가업', 1).senseLessons, hasLength(3));
    expect(pick('건달', 0).senseLessons, hasLength(3));
    expect(pick('건조', 4).senseLessons, hasLength(3));
    expect(pick('거듭', 0).exampleSentence, contains('‘거듭’은'));
    expect(pick('거참', 0).exampleSentence, contains('‘거참’은'));
    expect(pick('가계', 6).senseLessons.first.aside, contains('가계부'));
    expect(pick('가세', 2).senseLessons.first.aside, contains('힘을 보태'));
    expect(pick('가세', 7).senseLessons.first.aside, contains('살림'));
    expect(pick('결재', 1).senseLessons.first.aside, contains('결제'));
    expect(pick('개천', 1).senseLessons.first.aside, contains('개천절'));
    expect(pick('격투', 2).senseLessons.first.aside, contains('격투기'));
    expect(pick('격투', 1).senseLessons.first.aside, isNull);
    expect(pick('개별', 0).senseLessons, hasLength(1));
    expect(pick('개별', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 second hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(100).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '겹겹이|0');
    expect(keys.last, '국무|2');
    expect(middle[200].word, '국번');
    expect(middle[200].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1212).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 25);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('관문', 6).senseLessons, hasLength(5));
    expect(pick('고하', 3).senseLessons, hasLength(4));
    expect(pick('경과', 4).senseLessons, hasLength(3));
    expect(pick('고다', 0).senseLessons, hasLength(3));
    expect(pick('고려장', 0).senseLessons, hasLength(3));
    expect(pick('곤하다', 0).senseLessons, hasLength(3));
    expect(pick('공용', 1).senseLessons, hasLength(3));
    expect(pick('광채', 2).senseLessons, hasLength(3));
    expect(pick('고사', 15).senseLessons, hasLength(3));
    expect(pick('고사', 16).senseLessons, hasLength(1));
    expect(pick('계기', 5).senseLessons.first.aside, contains('기구'));
    expect(pick('고름', 2).senseLessons.first.aside, contains('옷깃'));
    expect(pick('공원', 1).senseLessons.first.aside, contains('공장'));
    expect(pick('국가', 2).senseLessons.first.aside, contains('노래'));
    expect(pick('교정', 5).senseLessons.first.aside, contains('마당'));
    expect(pick('교환', 2).senseLessons.first.aside, contains('즐거움'));
    expect(pick('관계', 2).senseLessons.first.aside, contains('기관'));
    expect(pick('겹겹이', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 third hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(200).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '국번|0');
    expect(keys.last, '기운|3');
    expect(middle[300].word, '기웃');
    expect(middle[300].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1312).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 28);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('굽', 0).senseLessons, hasLength(4));
    expect(pick('그득', 0).senseLessons, hasLength(4));
    expect(pick('근본', 0).senseLessons, hasLength(4));
    expect(pick('굴레', 1).senseLessons, hasLength(3));
    expect(pick('규율', 0).senseLessons, hasLength(3));
    expect(pick('균열', 2).senseLessons, hasLength(3));
    expect(pick('그르다', 0).senseLessons, hasLength(3));
    expect(pick('기계화', 0).senseLessons, hasLength(3));
    expect(pick('기습', 2).senseLessons, hasLength(3));
    expect(pick('그득', 0).exampleSentence, contains('‘그득’은'));
    expect(pick('기사', 3).senseLessons.first.aside, contains('신문'));
    expect(pick('기사', 15).senseLessons.first.aside, contains('바둑'));
    expect(pick('군수', 3).senseLessons.first.aside, contains('맡는 사람'));
    expect(pick('기도하다', 1).senseLessons.first.aside, contains('비는'));
    expect(pick('기능', 1).senseLessons.first.aside, contains('기계'));
    expect(pick('금주', 1).senseLessons.first.aside, contains('술'));
    expect(pick('기운', 3).senseLessons.first.aside, contains('몸의 힘'));
    expect(pick('국번', 0).senseLessons.first.aside, isNull);
    expect(pick('그러게', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 fourth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(300).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '기웃|0');
    expect(keys.last, '노리개|0');
    expect(middle[400].word, '노사');
    expect(middle[400].homonymNumber, 7);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1412).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 37);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('날름', 2).senseLessons, hasLength(4));
    expect(pick('내적', 1).senseLessons, hasLength(4));
    expect(pick('냉기', 0).senseLessons, hasLength(4));
    expect(pick('기치', 4).senseLessons, hasLength(3));
    expect(pick('낚이다', 0).senseLessons, hasLength(3));
    expect(pick('노리개', 0).senseLessons, hasLength(3));
    expect(pick('기웃', 0).exampleSentence, contains('‘기웃’은'));
    expect(pick('넉', 0).exampleSentence, contains('‘넉’은'));
    expect(pick('기원', 2).senseLessons.first.aside, contains('근원'));
    expect(pick('기원', 5).senseLessons.first.aside, contains('소원'));
    expect(pick('기적', 2).senseLessons.first.aside, contains('놀라운 일'));
    expect(pick('기지', 12).senseLessons.first.aside, contains('군사'));
    expect(pick('기체', 5).senseLessons.first.aside, contains('가스'));
    expect(pick('까투리', 0).senseLessons.first.aside, contains('성미'));
    expect(pick('나비', 2).senseLessons.first.aside, contains('곤충'));
    expect(pick('납골당', 0).senseLessons.first.aside, contains('봉안당'));
    expect(pick('납작코', 0).senseLessons.first.aside, contains('부르지'));
    expect(pick('깜깜히', 0).senseLessons.first.aside, isNull);
    expect(pick('냅다', 2).senseLessons.first.aside, isNull);
  });

  test('middle1 fifth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(400).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '노사|7');
    expect(keys.last, '도모하다|0');
    expect(middle[500].word, '도미');
    expect(middle[500].homonymNumber, 4);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1512).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 24);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('다그다', 0).senseLessons, hasLength(4));
    expect(pick('다잡다', 0).senseLessons, hasLength(4));
    expect(pick('달하다', 0).senseLessons, hasLength(4));
    expect(pick('다락방', 0).senseLessons, hasLength(3));
    expect(pick('대롱', 1).senseLessons, hasLength(3));
    expect(pick('대목', 1).senseLessons, hasLength(3));
    expect(pick('대뜸', 0).exampleSentence, contains('‘대뜸’은'));
    expect(pick('달가닥', 0).exampleSentence, contains('‘달가닥’은'));
    expect(pick('노자', 4).senseLessons.first.aside, contains('사상가'));
    expect(pick('누르다', 2).senseLessons.first.aside, contains('내리누르'));
    expect(pick('단체장', 0).senseLessons.first.aside, contains('모임'));
    expect(pick('달리다', 2).senseLessons.first.aside, contains('데리고'));
    expect(pick('달리다', 3).senseLessons.first.aside, contains('모자'));
    expect(pick('덜컹', 1).senseLessons.first.aside, contains('소리'));
    expect(pick('덤벙', 1).senseLessons.first.aside, contains('되는대로'));
    expect(pick('데스크', 0).senseLessons.first.aside, contains('책상'));
    expect(pick('도가', 6).senseLessons.first.aside, contains('지나친'));
    expect(pick('능히', 0).senseLessons.first.aside, isNull);
    expect(pick('도리어', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 sixth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(500).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '도미|4');
    expect(keys.last, '막바지|0');
    expect(middle[600].word, '만국');
    expect(middle[600].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1612).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 32);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('떨다', 2).senseLessons, hasLength(6));
    expect(pick('따르르', 1).senseLessons, hasLength(5));
    expect(pick('디밀다', 0).senseLessons, hasLength(4));
    expect(pick('마디마디', 0).senseLessons, hasLength(4));
    expect(pick('딸꾹', 0).exampleSentence, contains('‘딸꾹’은'));
    expect(pick('뜨끔', 0).exampleSentence, contains('‘뜨끔’은'));
    expect(pick('도미', 4).senseLessons.first.aside, contains('물고기'));
    expect(pick('독주', 2).senseLessons.first.aside, contains('연주'));
    expect(pick('동서', 2).senseLessons.first.aside, contains('동쪽'));
    expect(pick('동문', 3).senseLessons.first.aside, contains('학교'));
    expect(pick('듣다', 2).senseLessons.first.aside, contains('귀로'));
    expect(pick('들다', 2).senseLessons.first.aside, contains('안으로'));
    expect(pick('떨다', 2).senseLessons.first.aside, contains('떠는'));
    expect(pick('랩', 3).senseLessons.first.aside, contains('노래'));
    expect(pick('마치', 1).senseLessons.first.aside, contains('같다는'));
    expect(pick('두서너', 0).senseLessons.first.aside, isNull);
    expect(pick('따르르', 1).senseLessons.first.aside, isNull);
  });

  test('middle1 seventh hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(600).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '만국|0');
    expect(keys.last, '문갑|0');
    expect(middle[700].word, '문과');
    expect(middle[700].homonymNumber, 1);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1712).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 28);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('무르다', 3).senseLessons, hasLength(4));
    expect(pick('맹탕', 0).senseLessons, hasLength(3));
    expect(pick('명물', 0).senseLessons, hasLength(3));
    expect(pick('명색', 1).senseLessons, hasLength(3));
    expect(pick('명화', 3).senseLessons, hasLength(3));
    expect(pick('맘껏', 0).exampleSentence, contains('‘맘껏’은'));
    expect(pick('멈칫', 0).exampleSentence, contains('‘멈칫’은'));
    expect(pick('모쪼록', 0).exampleSentence, contains('‘모쪼록’은'));
    expect(pick('만물', 2).senseLessons.first.aside, contains('만물상'));
    expect(pick('메', 1).senseLessons.first.aside, contains('산'));
    expect(pick('무력', 2).senseLessons.first.aside, contains('힘이 없는'));
    expect(pick('무명', 1).senseLessons.first.aside, contains('이름이'));
    expect(pick('무인', 4).senseLessons.first.aside, contains('무예'));
    expect(pick('문갑', 0).senseLessons.first.aside, contains('문짝'));
    expect(pick('면밀히', 0).senseLessons.first.aside, isNull);
    expect(pick('맘껏', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 eighth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(700).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '문과|1');
    expect(keys.last, '뱃전|0');
    expect(middle[800].word, '버러지');
    expect(middle[800].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1812).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 29);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('바르르', 0).senseLessons, hasLength(4));
    expect(pick('문인', 1).senseLessons, hasLength(3));
    expect(pick('묽다', 0).senseLessons, hasLength(3));
    expect(pick('바깥일', 0).senseLessons, hasLength(3));
    expect(pick('바리', 1).senseLessons, hasLength(3));
    expect(pick('박차다', 0).senseLessons, hasLength(3));
    expect(pick('문뜩', 0).exampleSentence, contains('‘문뜩’은'));
    expect(pick('뭉텅', 1).exampleSentence, contains('‘뭉텅’은'));
    expect(pick('배틀', 0).exampleSentence, contains('‘배틀’은'));
    expect(pick('미제', 3).senseLessons.first.aside, contains('사건'));
    expect(pick('반주', 8).senseLessons.first.aside, contains('연주'));
    expect(pick('발효', 1).senseLessons.first.aside, contains('김치'));
    expect(pick('발전', 2).senseLessons.first.aside, contains('나아'));
    expect(pick('바이킹', 0).senseLessons.first.aside, contains('놀이'));
    expect(pick('백미', 2).senseLessons.first.aside, contains('흰쌀'));
    expect(pick('바로바로', 0).senseLessons.first.aside, isNull);
    expect(pick('반가이', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 ninth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(800).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '버러지|0');
    expect(keys.last, '비|17');
    expect(middle[900].word, '비고');
    expect(middle[900].homonymNumber, 5);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(1912).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 32);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('부스스', 0).senseLessons, hasLength(5));
    expect(pick('본국', 2).senseLessons, hasLength(4));
    expect(pick('보얗다', 0).senseLessons, hasLength(3));
    expect(pick('보탬', 0).senseLessons, hasLength(3));
    expect(pick('부실', 1).senseLessons, hasLength(3));
    expect(pick('분간', 0).senseLessons, hasLength(3));
    expect(pick('분수', 5).senseLessons, hasLength(3));
    expect(pick('비', 17).senseLessons, hasLength(3));
    expect(pick('벙긋', 2).exampleSentence, contains('‘벙긋’은'));
    expect(pick('부릉', 0).exampleSentence, contains('‘부릉’은'));
    expect(pick('부엉', 0).exampleSentence, contains('‘부엉’은'));
    expect(pick('북북', 0).exampleSentence, contains('‘북북’은'));
    expect(pick('부산', 1).senseLessons.first.aside, contains('광역시'));
    expect(pick('부인', 2).senseLessons.first.aside, contains('아내'));
    expect(pick('분수', 5).senseLessons.first.aside, contains('수학'));
    expect(pick('비', 17).senseLessons.first.aside, contains('내리는'));
    expect(pick('보고', 5).senseLessons.first.aside, contains('알리는'));
    expect(pick('본관', 2).senseLessons.first.aside, contains('건물'));
    expect(pick('버선', 0).senseLessons.first.aside, isNull);
    expect(pick('불과', 1).senseLessons.first.aside, isNull);
  });

  test('middle1 tenth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(900).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '비고|5');
    expect(keys.last, '상전|2');
    expect(middle[1000].word, '상투');
    expect(middle[1000].homonymNumber, 1);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(2012).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 32);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('살갑다', 0).senseLessons, hasLength(4));
    expect(pick('비집다', 0).senseLessons, hasLength(3));
    expect(pick('빳빳이', 0).senseLessons, hasLength(3));
    expect(pick('사모님', 0).senseLessons, hasLength(3));
    expect(pick('사시', 5).senseLessons, hasLength(3));
    expect(pick('삭이다', 2).senseLessons, hasLength(3));
    expect(pick('비쩍', 0).exampleSentence, contains('‘비쩍’은'));
    expect(pick('빙긋', 0).exampleSentence, contains('‘빙긋’은'));
    expect(pick('빽', 1).exampleSentence, contains('‘빽’은'));
    expect(pick('뺑뺑', 0).exampleSentence, contains('‘뺑뺑’은'));
    expect(pick('삐걱', 0).exampleSentence, contains('‘삐걱’은'));
    expect(pick('삐죽', 2).exampleSentence, contains('‘삐죽’은'));
    expect(pick('비행', 2).senseLessons.first.aside, contains('비행기'));
    expect(pick('사기', 11).senseLessons.first.aside, contains('속이는'));
    expect(pick('사원', 2).senseLessons.first.aside, contains('회사'));
    expect(pick('산성', 1).senseLessons.first.aside, contains('신'));
    expect(pick('상의', 1).senseLessons.first.aside, contains('의논'));
    expect(pick('사지', 10).senseLessons.first.aside, contains('팔'));
    expect(pick('비고', 5).senseLessons.first.aside, isNull);
    expect(pick('상급', 1).senseLessons.first.aside, isNull);
  });

  test('middle1 eleventh hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(1000).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '상투|1');
    expect(keys.last, '소생|6');
    expect(middle[1100].word, '소속감');
    expect(middle[1100].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(2112).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 28);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('성숙', 0).senseLessons, hasLength(4));
    expect(pick('서방', 2).senseLessons, hasLength(3));
    expect(pick('세계인', 0).senseLessons, hasLength(3));
    expect(pick('셈하다', 0).senseLessons, hasLength(3));
    expect(pick('소복이', 0).senseLessons, hasLength(3));
    expect(pick('새삼', 1).exampleSentence, contains('‘새삼’은'));
    expect(pick('생긋', 0).exampleSentence, contains('‘생긋’은'));
    expect(pick('설령', 1).exampleSentence, contains('‘설령’은'));
    expect(pick('상투', 1).senseLessons.first.aside, contains('상투적'));
    expect(pick('서문', 1).senseLessons.first.aside, contains('책'));
    expect(pick('서식', 2).senseLessons.first.aside, contains('서류'));
    expect(pick('석상', 3).senseLessons.first.aside, contains('잔치'));
    expect(pick('설사', 2).senseLessons.first.aside, contains('배'));
    expect(pick('성명', 3).senseLessons.first.aside, contains('성명서'));
    expect(pick('성원', 1).senseLessons.first.aside, contains('응원'));
    expect(pick('소생', 6).senseLessons.first.aside, contains('자녀'));
    expect(pick('새순', 0).senseLessons.first.aside, isNull);
    expect(pick('소낙비', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 twelfth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(1100).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '소속감|0');
    expect(keys.last, '시사|8');
    expect(middle[1200].word, '시샘');
    expect(middle[1200].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(2212).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 25);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('손장난', 0).senseLessons, hasLength(4));
    expect(pick('수석', 1).senseLessons, hasLength(4));
    expect(pick('스미다', 0).senseLessons, hasLength(4));
    expect(pick('손때', 1).senseLessons, hasLength(3));
    expect(pick('수습', 1).senseLessons, hasLength(3));
    expect(pick('수작', 5).senseLessons, hasLength(3));
    expect(pick('숙녀', 0).senseLessons, hasLength(3));
    expect(pick('속하다', 1).exampleSentence, contains('속하다'));
    expect(pick('스미다', 0).senseLessons.last.example, contains('스미다'));
    expect(pick('슬다', 2).senseLessons.last.example, contains('슬다'));
    expect(pick('속하다', 1).senseLessons.first.aside, contains('빠른'));
    expect(pick('수상', 3).senseLessons.first.aside, contains('총리'));
    expect(pick('시계', 3).senseLessons.first.aside, contains('시간'));
    expect(pick('시비', 7).senseLessons.first.aside, contains('다투'));
    expect(pick('수석', 1).senseLessons.first.aside, contains('일등'));
    expect(pick('시사', 2).senseLessons.first.aside, contains('시사 문제'));
    expect(pick('소속감', 0).senseLessons.first.aside, isNull);
    expect(pick('습지', 2).senseLessons.first.aside, isNull);
  });

  test('middle1 thirteenth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(1200).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '시샘|0');
    expect(keys.last, '약풀|0');
    expect(middle[1300].word, '약화');
    expect(middle[1300].homonymNumber, 1);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(2312).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 22);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('아범', 0).senseLessons, hasLength(8));
    expect(pick('싸다', 4).senseLessons, hasLength(5));
    expect(pick('시조', 2).senseLessons, hasLength(3));
    expect(pick('싱글', 1).exampleSentence, contains('‘싱글’은'));
    expect(pick('싱긋', 0).exampleSentence, contains('‘싱긋’은'));
    expect(pick('실리다', 2).exampleSentence, contains('실리다'));
    expect(pick('안치다', 2).exampleSentence, contains('안치다'));
    expect(pick('야기하다', 0).exampleSentence, contains('야기하다'));
    expect(pick('싸다', 4).senseLessons.first.aside, contains('값'));
    expect(pick('실업', 2).senseLessons.first.aside, contains('직업'));
    expect(pick('실리다', 2).senseLessons.first.aside, contains('신문'));
    expect(pick('시조', 2).senseLessons.first.aside, contains('짧은 시'));
    expect(pick('악화', 1).senseLessons.first.aside, contains('돈'));
    expect(pick('심해', 1).senseLessons.first.aside, contains('정도'));
    expect(pick('시샘', 0).senseLessons.first.aside, isNull);
    expect(pick('약풀', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 fourteenth hundred has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(1300).take(100).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '약화|1');
    expect(keys.last, '영양식|0');
    expect(middle[1400].word, '영적');
    expect(middle[1400].homonymNumber, 1);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(2412).take(100).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 26);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('어멈', 0).senseLessons, hasLength(8));
    expect(pick('에', 2).senseLessons, hasLength(7));
    expect(pick('어르다', 1).senseLessons, hasLength(4));
    expect(pick('어름', 1).senseLessons, hasLength(4));
    expect(pick('엮이다', 0).senseLessons, hasLength(4));
    expect(pick('양성', 9).senseLessons, hasLength(3));
    expect(pick('여운', 3).senseLessons, hasLength(3));
    expect(pick('여의다', 0).senseLessons, hasLength(3));
    expect(pick('역풍', 1).senseLessons, hasLength(3));
    expect(pick('양껏', 0).exampleSentence, contains('‘양껏’은'));
    expect(pick('어인', 2).exampleSentence, contains('‘어인’은'));
    expect(pick('억만', 0).exampleSentence, contains('‘억만’은'));
    expect(pick('얼씬', 0).senseLessons[0].example, contains('‘얼씬’은'));
    expect(pick('얼씬', 0).senseLessons[1].example, contains('‘얼씬’은'));
    expect(pick('얕잡다', 0).exampleSentence, contains('얕잡다'));
    expect(pick('얽다', 1).senseLessons.last.example, contains('얽다'));
    expect(pick('여닫다', 0).exampleSentence, contains('여닫다'));
    expect(pick('여의다', 0).senseLessons.last.example, contains('여의다'));
    expect(pick('엮이다', 0).senseLessons.last.example, contains('엮이다'));
    expect(pick('열띠다', 0).exampleSentence, contains('열띠다'));
    expect(pick('연패', 2).senseLessons.first.aside, contains('지'));
    expect(pick('염증', 4).senseLessons.first.aside, contains('병'));
    expect(pick('어항', 2).senseLessons.first.aside, contains('물고기'));
    expect(pick('어름', 1).senseLessons.first.aside, contains('얼음'));
    expect(pick('연대', 1).senseLessons.first.aside, contains('부대'));
    expect(pick('영양식', 0).senseLessons.first.aside, isNull);
    expect(pick('연필통', 0).senseLessons.first.aside, isNull);
  });

  test('middle1 next hundred and a half has one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    final window = middle.skip(1400).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(keys.first, '영적|1');
    expect(keys.last, '으흐흐|0');
    expect(middle[1550].word, '으흠');
    expect(middle[1550].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(2512).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 49);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('예리하다', 0).senseLessons, hasLength(5));
    expect(pick('유입', 1).senseLessons, hasLength(5));
    expect(pick('영적', 1).senseLessons, hasLength(4));
    expect(pick('예물', 1).senseLessons, hasLength(4));
    expect(pick('윙윙', 0).senseLessons, hasLength(4));
    expect(pick('외인', 1).senseLessons, hasLength(4));
    expect(pick('원정', 13).senseLessons, hasLength(3));
    expect(pick('원체', 1).senseLessons, hasLength(3));
    expect(pick('왁스', 0).senseLessons, hasLength(3));
    expect(pick('외딴', 2).exampleSentence, contains('‘외딴’은'));
    expect(pick('울컥', 0).senseLessons[0].example, contains('‘울컥’은'));
    expect(pick('울컥', 0).senseLessons[1].example, contains('‘울컥’은'));
    expect(pick('움찔', 1).exampleSentence, contains('‘움찔’은'));
    expect(pick('웬걸', 0).senseLessons[0].example, contains('‘웬걸’은'));
    expect(pick('웬걸', 0).senseLessons[1].example, contains('‘웬걸’은'));
    expect(pick('윙윙', 0).senseLessons.last.example, contains('‘윙윙’은'));
    expect(pick('으악', 0).senseLessons[0].example, contains('‘으악’은'));
    expect(pick('으악', 0).senseLessons[1].example, contains('‘으악’은'));
    expect(pick('예리하다', 0).senseLessons.last.example, contains('예리하다'));
    expect(pick('외지다', 0).exampleSentence, contains('외지다'));
    expect(pick('요하다', 0).exampleSentence, contains('요하다'));
    expect(pick('우리다', 2).senseLessons.last.example, contains('우리다'));
    expect(pick('원유', 3).senseLessons.first.aside, contains('기름'));
    expect(pick('월남', 2).senseLessons.first.aside, contains('베트남'));
    expect(pick('유독', 1).senseLessons.first.aside, contains('너'));
    expect(pick('예시', 4).senseLessons.first.aside, contains('보기'));
    expect(pick('외침', 2).senseLessons.first.aside, contains('소리'));
    expect(pick('오지', 1).senseLessons.first.aside, contains('땅'));
    expect(pick('온돌방', 0).senseLessons.first.aside, isNull);
    expect(pick('으허허', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle1 next hundred and a half after 으흠 has one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      final window = middle.skip(1550).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(keys.first, '으흠|0');
      expect(keys.last, '전반|2');
      expect(middle[1700].word, '전보');
      expect(middle[1700].homonymNumber, 4);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(2662).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 27);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('이기', 5).senseLessons, hasLength(4));
      expect(pick('인문', 1).senseLessons, hasLength(3));
      expect(pick('입성', 2).senseLessons, hasLength(3));
      expect(pick('으흠', 0).senseLessons[0].example, contains('‘으흠’은'));
      expect(pick('으흠', 0).senseLessons[1].example, contains('‘으흠’은'));
      expect(pick('이까짓', 0).exampleSentence, contains('‘이까짓’은'));
      expect(pick('일절', 2).exampleSentence, contains('‘일절’은'));
      expect(pick('일층', 0).exampleSentence, contains('‘일층’은'));
      expect(pick('읊다', 0).senseLessons.last.example, contains('읊다'));
      expect(pick('이다', 2).exampleSentence, contains('이다'));
      expect(pick('임하다', 1).senseLessons.last.example, contains('임하다'));
      expect(pick('자자하다', 5).exampleSentence, contains('자자하다'));
      expect(pick('은어', 2).senseLessons.first.aside, contains('물고기'));
      expect(pick('의원', 3).senseLessons.first.aside, contains('국회'));
      expect(pick('이성', 10).senseLessons.first.aside, contains('생각'));
      expect(pick('인문', 1).senseLessons.first.aside, contains('인문계'));
      expect(pick('인적', 2).senseLessons.first.aside, contains('나이'));
      expect(pick('인화', 3).senseLessons.first.aside, contains('사진'));
      expect(pick('일층', 0).senseLessons.first.aside, contains('층'));
      expect(pick('입추', 1).senseLessons.first.aside, contains('송곳'));
      expect(pick('자기', 8).senseLessons.first.aside, contains('자신'));
      expect(pick('자원', 2).senseLessons.first.aside, contains('땅'));
      expect(pick('저속', 2).senseLessons.first.aside, contains('품위'));
      expect(pick('적선', 3).senseLessons.first.aside, contains('착한'));
      expect(pick('전갈', 2).senseLessons.first.aside, contains('꼬리'));
      expect(pick('전반', 2).senseLessons.first.aside, contains('경기'));
      expect(pick('은퇴', 0).senseLessons.first.aside, isNull);
      expect(pick('잔칫집', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle1 next hundred and a half after 전보 has one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      final window = middle.skip(1700).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(keys.first, '전보|4');
      expect(keys.last, '지레|2');
      expect(middle[1850].word, '지모');
      expect(middle[1850].homonymNumber, 4);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(2812).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 37);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('죽죽', 1).senseLessons, hasLength(11));
      expect(pick('정기', 11).senseLessons, hasLength(4));
      expect(pick('절기', 5).senseLessons, hasLength(3));
      expect(pick('전연', 1).exampleSentence, contains('‘전연’은'));
      expect(pick('좍좍', 0).senseLessons[0].example, contains('‘좍좍’은'));
      expect(pick('좍좍', 0).senseLessons[1].example, contains('‘좍좍’은'));
      expect(pick('좍좍', 0).senseLessons[2].example, contains('‘좍좍’은'));
      expect(pick('좔좔', 0).senseLessons[0].example, contains('‘좔좔’은'));
      expect(pick('좔좔', 0).senseLessons[1].example, contains('‘좔좔’은'));
      expect(pick('주춤', 0).exampleSentence, contains('‘주춤’은'));
      expect(pick('죽죽', 1).senseLessons.last.example, contains('‘죽죽’은'));
      expect(pick('줄곧', 0).exampleSentence, contains('‘줄곧’은'));
      expect(pick('제기하다', 3).senseLessons.last.example, contains('제기하다'));
      expect(pick('제지하다', 1).exampleSentence, contains('제지하다'));
      expect(pick('조리하다', 2).senseLessons.last.example, contains('조리하다'));
      expect(pick('족치다', 0).senseLessons.last.example, contains('족치다'));
      expect(pick('족하다', 0).senseLessons.last.example, contains('족하다'));
      expect(pick('전세', 8).senseLessons.first.aside, contains('집'));
      expect(pick('전시', 10).senseLessons.first.aside, contains('작품'));
      expect(pick('전원', 2).senseLessons.first.aside, contains('전기'));
      expect(pick('전자', 3).senseLessons.first.aside, contains('제품'));
      expect(pick('정원', 3).senseLessons.first.aside, contains('꽃'));
      expect(pick('정찰', 1).senseLessons.first.aside, contains('살피'));
      expect(pick('조선', 3).senseLessons.first.aside, contains('나라'));
      expect(pick('주식', 1).senseLessons.first.aside, contains('회사'));
      expect(pick('지기', 7).senseLessons.first.aside, contains('지다'));
      expect(pick('지레', 2).senseLessons.first.aside, contains('막대'));
      expect(pick('종전', 3).senseLessons.first.aside, contains('전쟁'));
      expect(pick('중형', 2).senseLessons.first.aside, contains('벌'));
      expect(pick('전역', 1).senseLessons.first.aside, contains('군대'));
      expect(pick('조부모', 0).senseLessons.first.aside, isNull);
      expect(pick('지구의', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle1 next hundred and a half after 지모 has one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      final window = middle.skip(1850).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(keys.first, '지모|4');
      expect(keys.last, '치밀다|0');
      expect(middle[2000].word, '치사');
      expect(middle[2000].homonymNumber, 3);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(2962).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 46);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('직행', 0).senseLessons, hasLength(6));
      expect(pick('천만', 1).senseLessons, hasLength(5));
      expect(pick('치밀다', 0).senseLessons, hasLength(4));
      expect(pick('쭈뼛', 0).senseLessons[0].example, contains('‘쭈뼛’은'));
      expect(pick('쭈뼛', 0).senseLessons[3].example, contains('‘쭈뼛’은'));
      expect(pick('쯧', 0).senseLessons[0].example, contains('‘쯧’은'));
      expect(pick('쯧', 0).senseLessons[1].example, contains('‘쯧’은'));
      expect(pick('찡긋', 0).exampleSentence, contains('‘찡긋’은'));
      expect(pick('철철', 0).senseLessons[0].example, contains('‘철철’은'));
      expect(pick('철철', 0).senseLessons[1].example, contains('‘철철’은'));
      expect(pick('출렁', 0).senseLessons[0].example, contains('‘출렁’은'));
      expect(pick('출렁', 0).senseLessons[1].example, contains('‘출렁’은'));
      expect(pick('직하다', 3).exampleSentence, contains('직하다'));
      expect(pick('집히다', 0).senseLessons.last.example, contains('집히다'));
      expect(pick('추하다', 1).senseLessons.last.example, contains('추하다'));
      expect(pick('치밀다', 0).senseLessons.last.example, contains('치밀다'));
      expect(pick('지모', 4).senseLessons.first.aside, contains('약초'));
      expect(pick('지원', 6).senseLessons.first.aside, contains('도와'));
      expect(pick('쪽수', 0).senseLessons.first.aside, contains('편'));
      expect(pick('찌끼', 0).senseLessons.first.aside, contains('찌개'));
      expect(pick('차선', 3).senseLessons.first.aside, contains('방법'));
      expect(pick('천만', 1).senseLessons.first.aside, contains('천만에요'));
      expect(pick('철', 2).senseLessons.first.aside, contains('계절'));
      expect(pick('철퇴', 1).senseLessons.first.aside, contains('방망이'));
      expect(pick('청주', 2).senseLessons.first.aside, contains('충청'));
      expect(pick('쳐내다', 1).senseLessons.first.aside, contains('밀어'));
      expect(pick('총대', 1).senseLessons.first.aside, contains('책임'));
      expect(pick('추시계', 0).senseLessons.first.aside, contains('가을'));
      expect(pick('치', 4).senseLessons.first.aside, contains('이'));
      expect(pick('진입로', 0).senseLessons.first.aside, isNull);
      expect(pick('찰떡', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle1 next hundred and a half after 치사 has one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      final window = middle.skip(2000).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(keys.first, '치사|3');
      expect(keys.last, '품격|0');
      expect(middle[2150].word, '품목');
      expect(middle[2150].homonymNumber, 1);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(3112).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 48);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('털털', 1).senseLessons, hasLength(6));
      expect(pick('톡톡히', 0).senseLessons, hasLength(6));
      expect(pick('포르르', 0).senseLessons, hasLength(5));
      expect(pick('켕기다', 0).senseLessons, hasLength(4));
      expect(pick('캥캥', 0).senseLessons[0].example, contains('‘캥캥’은'));
      expect(pick('캥캥', 0).senseLessons[1].example, contains('‘캥캥’은'));
      expect(pick('털썩', 0).senseLessons[0].example, contains('‘털썩’은'));
      expect(pick('털썩', 0).senseLessons.last.example, contains('‘털썩’은'));
      expect(pick('풀썩', 0).senseLessons[0].example, contains('‘풀썩’은'));
      expect(pick('풀썩', 0).senseLessons[1].example, contains('‘풀썩’은'));
      expect(pick('퍼뜩', 0).senseLessons.last.example, contains('‘퍼뜩’은'));
      expect(pick('펄떡', 0).senseLessons[0].example, contains('‘펄떡’은'));
      expect(pick('펄떡', 0).senseLessons[1].example, contains('‘펄떡’은'));
      expect(pick('칭하다', 0).exampleSentence, contains('칭하다'));
      expect(pick('켜다', 3).senseLessons.last.example, contains('켜다'));
      expect(pick('타다', 5).senseLessons.last.example, contains('타다'));
      expect(pick('파리하다', 0).exampleSentence, contains('파리하다'));
      expect(pick('포개다', 0).senseLessons.last.example, contains('포개다'));
      expect(pick('표하다', 1).exampleSentence, contains('표하다'));
      expect(pick('치사', 3).senseLessons.first.aside, contains('창피'));
      expect(pick('침구', 2).senseLessons.first.aside, contains('침'));
      expect(pick('코', 2).senseLessons.first.aside, contains('얼굴'));
      expect(pick('키', 2).senseLessons.first.aside, contains('사람'));
      expect(pick('탄성', 2).senseLessons.first.aside, contains('스프링'));
      expect(pick('특사', 1).senseLessons.first.aside, contains('죄'));
      expect(pick('폐사', 7).senseLessons.first.aside, contains('집'));
      expect(pick('폐지', 5).senseLessons.first.aside, contains('제도'));
      expect(pick('판서', 3).senseLessons.first.aside, contains('벼슬'));
      expect(pick('토성', 5).senseLessons.first.aside, contains('별'));
      expect(pick('품', 2).senseLessons.first.aside, contains('품안'));
      expect(pick('친부', 0).senseLessons.first.aside, isNull);
      expect(pick('투표소', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle1 next hundred and a half after 품목 has one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      final window = middle.skip(2150).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(keys.first, '품목|1');
      expect(keys.last, '훑다|0');
      expect(middle[2300].word, '휴관');
      expect(middle[2300].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(3262).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 46);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('후리다', 0).senseLessons, hasLength(7));
      expect(pick('획', 1).senseLessons, hasLength(4));
      expect(pick('훌떡', 1).senseLessons, hasLength(4));
      expect(pick('훌렁', 0).senseLessons, hasLength(4));
      expect(pick('홀라당', 0).senseLessons[0].example, contains('‘홀라당’은'));
      expect(pick('홀라당', 0).senseLessons.last.example, contains('‘홀라당’은'));
      expect(pick('획', 1).senseLessons[0].example, contains('‘획’은'));
      expect(pick('획', 1).senseLessons.last.example, contains('‘획’은'));
      expect(pick('후끈', 0).senseLessons[0].example, contains('‘후끈’은'));
      expect(pick('후끈', 0).senseLessons[1].example, contains('‘후끈’은'));
      expect(pick('훌떡', 1).senseLessons.last.example, contains('‘훌떡’은'));
      expect(pick('훌렁', 0).senseLessons[0].example, contains('‘훌렁’은'));
      expect(pick('피로하다', 1).senseLessons.last.example, contains('피로하다'));
      expect(pick('해지다', 0).exampleSentence, contains('해지다'));
      expect(pick('후하다', 0).senseLessons.last.example, contains('후하다'));
      expect(pick('훑다', 0).senseLessons.last.example, contains('훑다'));
      expect(pick('풍속', 1).senseLessons.first.aside, contains('바람'));
      expect(pick('하사', 4).senseLessons.first.aside, contains('계급'));
      expect(pick('해독', 2).senseLessons.first.aside, contains('암호'));
      expect(pick('화병', 5).senseLessons.first.aside, contains('마음'));
      expect(pick('훈장', 2).senseLessons.first.aside, contains('표'));
      expect(pick('환기', 1).senseLessons.first.aside, contains('공기'));
      expect(pick('하지', 6).senseLessons.first.aside, contains('절기'));
      expect(pick('후원', 2).senseLessons.first.aside, contains('뒤뜰'));
      expect(pick('품행', 0).senseLessons.first.aside, isNull);
      expect(pick('효성', 1).senseLessons.first.aside, isNull);
    },
  );

  test('middle1 last words after 휴관 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle1,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(2322));
    final window = middle.skip(2300).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(22));
    expect(keys.first, '휴관|0');
    expect(keys.last, '힘자랑|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(3412).take(22).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 8);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('흠씬', 0).senseLessons, hasLength(3));
    expect(pick('흥정', 0).senseLessons, hasLength(3));
    expect(pick('흥흥', 0).senseLessons, hasLength(3));
    expect(pick('흠씬', 0).senseLessons[0].example, contains('‘흠씬’은'));
    expect(pick('흠씬', 0).senseLessons.last.example, contains('‘흠씬’은'));
    expect(pick('흠칫', 0).exampleSentence, contains('‘흠칫’은'));
    expect(pick('흥흥', 0).senseLessons[0].example, contains('‘흥흥’은'));
    expect(pick('흥흥', 0).senseLessons.last.example, contains('‘흥흥’은'));
    expect(pick('흩다', 0).exampleSentence, contains('흩다'));
    expect(pick('힘닿다', 0).exampleSentence, contains('힘닿다'));
    expect(pick('휴관', 0).senseLessons.first.aside, contains('휴가'));
    expect(pick('흑자', 2).senseLessons.first.aside, contains('수입'));
    expect(pick('흩다', 0).senseLessons.first.aside, contains('훑다'));
    expect(pick('흠칫', 0).senseLessons.first.aside, contains('흠집'));
    expect(pick('흉작', 0).senseLessons.first.aside, isNull);
    expect(pick('흰옷', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 first words through 결항 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '가|5');
    expect(keys.last, '결항|1');
    expect(middle[150].word, '결핵');
    expect(middle[150].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(3434).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 63);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('가', 5).senseLessons, hasLength(4));
    expect(pick('가벼이', 0).senseLessons, hasLength(12));
    expect(pick('가로대', 0).senseLessons, hasLength(7));
    expect(pick('개개', 0).senseLessons, hasLength(2));
    expect(pick('결속', 0).senseLessons, hasLength(5));
    expect(pick('걀걀', 0).exampleSentence, contains('‘걀걀’은'));
    expect(pick('걀걀', 0).senseLessons.last.example, contains('‘걀걀’은'));
    expect(pick('개다', 2).exampleSentence, contains('개다'));
    expect(pick('겯다', 1).exampleSentence, contains('겯다'));
    expect(pick('거푸', 0).exampleSentence, isNot(contains('‘거푸’은')));
    expect(pick('가', 5).senseLessons.first.aside, contains('조사'));
    expect(pick('간장', 3).senseLessons.first.aside, contains('양념'));
    expect(pick('결정', 2).senseLessons.first.aside, contains('마음'));
    expect(pick('검사', 2).senseLessons.first.aside, contains('살펴'));
    expect(pick('갈밭', 0).senseLessons.first.aside, isNull);
    expect(pick('결빙', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 결핵 through 과소 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(150).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '결핵|0');
    expect(keys.last, '과소|3');
    expect(middle[300].word, '과실');
    expect(middle[300].homonymNumber, 1);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(3584).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 57);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('결핵', 0).senseLessons, hasLength(2));
    expect(pick('경', 4).senseLessons, hasLength(3));
    expect(pick('계통', 1).senseLessons, hasLength(5));
    expect(pick('고놈', 0).senseLessons, hasLength(4));
    expect(pick('고별', 0).senseLessons, hasLength(2));
    expect(pick('골수', 0).senseLessons, hasLength(4));
    expect(pick('곱다', 3).senseLessons, hasLength(2));
    expect(pick('경', 4).exampleSentence, contains('‘경’은'));
    expect(pick('경', 4).senseLessons.last.example, contains('‘경’은'));
    expect(pick('고만', 1).exampleSentence, contains('‘고만’은'));
    expect(pick('곧이', 0).exampleSentence, isNot(contains('‘곧이’은')));
    expect(pick('공히', 0).exampleSentence, isNot(contains('‘공히’은')));
    expect(pick('곱다', 3).exampleSentence, contains('곱다'));
    expect(pick('경관', 4).senseLessons.first.aside, contains('경찰'));
    expect(pick('고막', 2).senseLessons.first.aside, contains('조개'));
    expect(pick('공포', 1).senseLessons.first.aside, contains('두려움'));
    expect(pick('과거', 1).senseLessons.first.aside, contains('지나'));
    expect(pick('겸상', 0).senseLessons.first.aside, isNull);
    expect(pick('곡명', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 과실 through 꼬이다 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(300).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '과실|1');
    expect(keys.last, '꼬이다|1');
    expect(middle[450].word, '꼭꼭');
    expect(middle[450].homonymNumber, 2);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(3734).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 52);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('과실', 1).senseLessons, hasLength(3));
    expect(pick('과열', 1).senseLessons, hasLength(5));
    expect(pick('극', 3).senseLessons, hasLength(9));
    expect(pick('구속', 2).senseLessons, hasLength(4));
    expect(pick('깜작', 0).exampleSentence, contains('‘깜작’은'));
    expect(pick('꺅꺅', 0).exampleSentence, contains('‘꺅꺅’은'));
    expect(pick('과히', 0).exampleSentence, isNot(contains('‘과히’은')));
    expect(pick('구구', 1).exampleSentence, isNot(contains('‘구구’은')));
    expect(pick('괴다', 1).exampleSentence, contains('괴다'));
    expect(pick('꼬이다', 1).exampleSentence, contains('꼬이다'));
    expect(pick('기차다', 0).exampleSentence, contains('기차다'));
    expect(pick('기하다', 1).exampleSentence, contains('기하다'));
    expect(pick('기하다', 5).exampleSentence, contains('기하다'));
    expect(pick('교사', 5).senseLessons.first.aside, contains('선생'));
    expect(pick('구두', 4).senseLessons.first.aside, contains('신'));
    expect(pick('기도', 5).senseLessons.first.aside, contains('빌'));
    expect(pick('구형', 2).senseLessons.first.aside, contains('둥근'));
    expect(pick('근대', 2).senseLessons.first.aside, contains('채소'));
    expect(pick('과열', 1).senseLessons.first.aside, isNull);
    expect(pick('꼬막', 0).senseLessons.first.aside, isNull);
    expect(pick('교주', 6).senseLessons.first.aside, isNull);
    expect(pick('기사도', 0).senseLessons.first.aside, isNull);
    expect(pick('꺅꺅', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 꼭꼭 through 능률 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(450).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '꼭꼭|2');
    expect(keys.last, '능률|0');
    expect(middle[600].word, '니나노');
    expect(middle[600].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(3884).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 48);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('나발', 1).senseLessons, hasLength(3));
    expect(pick('낙차', 3).senseLessons, hasLength(4));
    expect(pick('내각', 1).senseLessons, hasLength(3));
    expect(pick('농', 5).senseLessons, hasLength(4));
    expect(pick('꼭꼭', 2).exampleSentence, contains('‘꼭꼭’은'));
    expect(pick('꼭꼭', 2).senseLessons.last.example, contains('‘꼭꼭’은'));
    expect(pick('노상', 1).exampleSentence, contains('‘노상’은'));
    expect(pick('내처', 1).exampleSentence, isNot(contains('‘내처’은')));
    expect(pick('너', 2).exampleSentence, isNot(contains('‘너’은')));
    expect(pick('꾀다', 1).exampleSentence, contains('꾀다'));
    expect(pick('내다', 1).exampleSentence, contains('내다'));
    expect(pick('뇌다', 3).exampleSentence, contains('뇌다'));
    expect(pick('꼴', 2).senseLessons.first.aside, contains('모양'));
    expect(pick('내각', 1).senseLessons.first.aside, contains('직선'));
    expect(pick('농담', 3).senseLessons.first.aside, contains('장난'));
    expect(pick('노후', 1).senseLessons.first.aside, contains('삶'));
    expect(pick('꼭꼭', 2).senseLessons.first.aside, isNull);
    expect(pick('능률', 0).senseLessons.first.aside, isNull);
    expect(pick('나일론', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 니나노 through 도탄 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(600).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '니나노|0');
    expect(keys.last, '도탄|0');
    expect(middle[750].word, '도태');
    expect(middle[750].homonymNumber, 1);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4034).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 52);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('니나노', 0).senseLessons, hasLength(3));
    expect(pick('단식', 2).senseLessons, hasLength(4));
    expect(pick('대', 12).senseLessons, hasLength(4));
    expect(pick('대리', 4).senseLessons, hasLength(4));
    expect(pick('대사', 10).senseLessons, hasLength(4));
    expect(pick('대칭', 2).senseLessons, hasLength(4));
    expect(pick('도량', 1).senseLessons, hasLength(4));
    expect(pick('달랑', 1).exampleSentence, contains('‘달랑’은'));
    expect(pick('달랑', 1).senseLessons.last.example, contains('‘달랑’은'));
    expect(pick('뎅', 0).exampleSentence, contains('‘뎅’은'));
    expect(pick('더디', 0).exampleSentence, isNot(contains('‘더디’은')));
    expect(pick('대저', 2).exampleSentence, isNot(contains('‘대저’은')));
    expect(pick('대', 3).exampleSentence, isNot(contains('‘대’은')));
    expect(pick('도리다', 0).exampleSentence, contains('도리다'));
    expect(pick('단식', 2).senseLessons.first.aside, contains('음식'));
    expect(pick('대구', 1).senseLessons.first.aside, contains('도시'));
    expect(pick('대장', 6).senseLessons.first.aside, contains('우두머리'));
    expect(pick('당면', 2).senseLessons.first.aside, contains('문제'));
    expect(pick('다각형', 0).senseLessons.first.aside, isNull);
    expect(pick('댓글', 0).senseLessons.first.aside, isNull);
    expect(pick('도탄', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 도태 through 말엽 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(750).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '도태|1');
    expect(keys.last, '말엽|0');
    expect(middle[900].word, '말초');
    expect(middle[900].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4184).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 67);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('뒷전', 1).senseLessons, hasLength(5));
    expect(pick('뜨다', 13).senseLessons, hasLength(8));
    expect(pick('마크', 0).senseLessons, hasLength(5));
    expect(pick('마', 9).senseLessons, hasLength(5));
    expect(pick('되다', 4).senseLessons, hasLength(4));
    expect(pick('디스크', 0).senseLessons, hasLength(4));
    expect(pick('돌연', 2).exampleSentence, contains('‘돌연’은'));
    expect(pick('딱딱', 2).exampleSentence, contains('‘딱딱’은'));
    expect(pick('딱딱', 2).senseLessons.last.example, contains('‘딱딱’은'));
    expect(pick('땅', 2).exampleSentence, contains('‘땅’은'));
    expect(pick('뗑', 0).exampleSentence, contains('‘뗑’은'));
    expect(pick('똑', 2).senseLessons.last.example, contains('‘똑’은'));
    expect(pick('되레', 0).exampleSentence, isNot(contains('‘되레’은')));
    expect(pick('막', 5).exampleSentence, isNot(contains('‘막’은')));
    expect(pick('되다', 4).exampleSentence, contains('되다'));
    expect(pick('뛰다', 3).exampleSentence, contains('뛰다'));
    expect(pick('뜨다', 13).exampleSentence, contains('뜨다'));
    expect(pick('독자', 2).senseLessons.first.aside, contains('글'));
    expect(pick('동창', 3).senseLessons.first.aside, contains('학교'));
    expect(pick('땀', 2).senseLessons.first.aside, contains('몸'));
    expect(pick('마루', 1).senseLessons.first.aside, contains('신발'));
    expect(pick('도합', 0).senseLessons.first.aside, isNull);
    expect(pick('라켓', 0).senseLessons.first.aside, isNull);
    expect(pick('말엽', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 말초 through 밀렵 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(900).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '말초|0');
    expect(keys.last, '밀렵|0');
    expect(middle[1050].word, '밀밭');
    expect(middle[1050].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4334).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 53);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('명당', 0).senseLessons, hasLength(5));
    expect(pick('무어', 1).senseLessons, hasLength(7));
    expect(pick('밀도', 1).senseLessons, hasLength(4));
    expect(pick('면목', 0).senseLessons, hasLength(3));
    expect(pick('못다', 0).exampleSentence, isNot(contains('‘못다’은')));
    expect(pick('무어', 1).exampleSentence, isNot(contains('‘무어’은')));
    expect(pick('무어', 1).senseLessons.last.example, contains('무어'));
    expect(pick('목하', 0).exampleSentence, isNot(contains('‘목하’은')));
    expect(pick('메가', 0).exampleSentence, isNot(contains('‘메가’은')));
    expect(pick('물적', 0).exampleSentence, isNot(contains('‘물적’은')));
    expect(pick('매점', 1).senseLessons.first.aside, contains('가게'));
    expect(pick('명동', 0).senseLessons.first.aside, contains('거리'));
    expect(pick('무기', 6).senseLessons.first.aside, contains('도구'));
    expect(pick('문신', 4).senseLessons.first.aside, contains('피부'));
    expect(pick('미원', 2).senseLessons.first.aside, contains('조미료'));
    expect(pick('망각', 2).senseLessons.first.aside, isNull);
    expect(pick('명당', 0).senseLessons.first.aside, isNull);
    expect(pick('무어', 1).senseLessons.first.aside, isNull);
    expect(pick('밀렵', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 밀밭 through 변태 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(1050).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '밀밭|0');
    expect(keys.last, '변태|0');
    expect(middle[1200].word, '변한');
    expect(middle[1200].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4484).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 48);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('변태', 0).senseLessons, hasLength(5));
    expect(pick('발동', 0).senseLessons, hasLength(4));
    expect(pick('범람', 0).senseLessons, hasLength(4));
    expect(pick('바락', 0).exampleSentence, contains('‘바락’은'));
    expect(pick('발발', 1).exampleSentence, contains('‘발발’은'));
    expect(pick('발발', 1).senseLessons.last.example, contains('‘발발’은'));
    expect(pick('발발', 2).exampleSentence, contains('‘발발’은'));
    expect(pick('발발', 2).senseLessons.last.example, contains('‘발발’은'));
    expect(pick('방실', 1).exampleSentence, contains('‘방실’은'));
    expect(pick('바투', 1).exampleSentence, isNot(contains('‘바투’은')));
    expect(pick('배배', 0).exampleSentence, isNot(contains('‘배배’은')));
    expect(pick('배', 4).exampleSentence, isNot(contains('‘배’은')));
    expect(pick('받다', 2).exampleSentence, contains('받다'));
    expect(pick('받다', 2).exampleSentence, isNot(contains('‘받다’은')));
    expect(pick('배다', 3).exampleSentence, contains('배다'));
    expect(pick('배다', 3).exampleSentence, isNot(contains('‘배다’은')));
    expect(pick('바퀴', 2).senseLessons.first.aside, contains('곤충'));
    expect(pick('박', 13).senseLessons.first.aside, contains('금속'));
    expect(pick('반점', 3).senseLessons.first.aside, contains('쉼표'));
    expect(pick('받다', 2).senseLessons.first.aside, contains('부딪치'));
    expect(pick('발', 3).senseLessons.first.aside, contains('엮어'));
    expect(pick('발차', 1).senseLessons.first.aside, contains('기차'));
    expect(pick('벽지', 1).senseLessons.first.aside, contains('종이'));
    expect(pick('변경', 2).senseLessons.first.aside, contains('경계'));
    expect(pick('변태', 0).senseLessons.first.aside, contains('놀리는'));
    expect(pick('배포', 1).senseLessons.first.aside, contains('나누어'));
    expect(pick('밀밭', 0).senseLessons.first.aside, isNull);
    expect(pick('박제', 0).senseLessons.first.aside, isNull);
    expect(pick('반도체', 0).senseLessons.first.aside, isNull);
    expect(pick('변칙', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 변한 through 빗발 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(1200).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '변한|0');
    expect(keys.last, '빗발|0');
    expect(middle[1350].word, '빗장');
    expect(middle[1350].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4634).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 57);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('볼륨', 0).senseLessons, hasLength(5));
    expect(pick('변환', 3).senseLessons, hasLength(4));
    expect(pick('본집', 0).senseLessons, hasLength(4));
    expect(pick('비례', 1).senseLessons, hasLength(4));
    expect(pick('본', 3).exampleSentence, contains('‘본’은'));
    expect(pick('비단', 1).exampleSentence, contains('‘비단’은'));
    expect(pick('부러', 0).exampleSentence, isNot(contains('‘부러’은')));
    expect(pick('비시시', 0).exampleSentence, isNot(contains('‘비시시’은')));
    expect(pick('보하다', 2).exampleSentence, contains('보하다'));
    expect(pick('보하다', 2).exampleSentence, isNot(contains('‘보하다’은')));
    expect(pick('비끼다', 0).exampleSentence, contains('비끼다'));
    expect(pick('비끼다', 0).exampleSentence, isNot(contains('‘비끼다’은')));
    expect(pick('복수', 8).senseLessons.first.aside, contains('원수'));
    expect(pick('비단', 1).senseLessons.first.aside, contains('천'));
    expect(pick('볼트', 1).senseLessons.first.aside, contains('전압'));
    expect(pick('부처', 2).senseLessons.first.aside, contains('불교'));
    expect(pick('부대', 3).senseLessons.first.aside, contains('군대'));
    expect(pick('분자', 2).senseLessons.first.aside, contains('화학'));
    expect(pick('비', 4).senseLessons.first.aside, contains('내리는'));
    expect(pick('봉', 10).senseLessons.first.aside, contains('놀리는'));
    expect(pick('변혁', 0).senseLessons.first.aside, isNull);
    expect(pick('별똥', 0).senseLessons.first.aside, isNull);
    expect(pick('복학', 2).senseLessons.first.aside, isNull);
    expect(pick('빗발', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 빗장 through 생리 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(1350).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '빗장|0');
    expect(keys.last, '생리|3');
    expect(middle[1500].word, '생식');
    expect(middle[1500].homonymNumber, 3);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4784).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 50);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('빠짝', 0).senseLessons, hasLength(7));
    expect(pick('사계', 3).senseLessons, hasLength(5));
    expect(pick('사자', 6).senseLessons, hasLength(5));
    expect(pick('산림', 0).senseLessons, hasLength(4));
    expect(pick('삼색', 0).senseLessons, hasLength(4));
    expect(pick('상향', 1).senseLessons, hasLength(4));
    expect(pick('빠짝', 0).exampleSentence, contains('‘빠짝’은'));
    expect(pick('삑', 1).exampleSentence, contains('‘삑’은'));
    expect(pick('살살', 3).exampleSentence, contains('‘살살’은'));
    expect(pick('빼다', 2).exampleSentence, contains('빼다'));
    expect(pick('빼다', 2).exampleSentence, isNot(contains('‘빼다’은')));
    expect(pick('빼다', 3).exampleSentence, contains('빼다'));
    expect(pick('빼다', 3).exampleSentence, isNot(contains('‘빼다’은')));
    expect(pick('사', 25).senseLessons.first.aside, contains('악기'));
    expect(pick('사고', 2).senseLessons.first.aside, contains('서고'));
    expect(pick('사랑', 2).senseLessons.first.aside, contains('손님'));
    expect(pick('사료', 1).senseLessons.first.aside, contains('먹이'));
    expect(pick('사자', 6).senseLessons.first.aside, contains('짐승'));
    expect(pick('산', 6).senseLessons.first.aside, contains('세는'));
    expect(pick('산성', 4).senseLessons.first.aside, contains('성'));
    expect(pick('상', 18).senseLessons.first.aside, contains('밥상'));
    expect(pick('상가', 8).senseLessons.first.aside, contains('가게'));
    expect(pick('생리', 3).senseLessons.first.aside, contains('출혈'));
    expect(pick('빗장', 0).senseLessons.first.aside, isNull);
    expect(pick('사경', 6).senseLessons.first.aside, isNull);
    expect(pick('사골', 1).senseLessons.first.aside, isNull);
    expect(pick('사족', 3).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 생식 through 수난 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(1500).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '생식|3');
    expect(keys.last, '수난|2');
    expect(middle[1650].word, '수능');
    expect(middle[1650].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(4934).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
      }
    }
    expect(multi, 59);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('세팅', 0).senseLessons, hasLength(5));
    expect(pick('소', 9).senseLessons, hasLength(5));
    expect(pick('서방', 1).senseLessons, hasLength(4));
    expect(pick('서원', 3).senseLessons, hasLength(4));
    expect(pick('손', 2).senseLessons, hasLength(4));
    expect(pick('손맛', 0).senseLessons, hasLength(4));
    expect(pick('수공', 1).senseLessons, hasLength(4));
    expect(pick('생장', 1).senseLessons, hasLength(3));
    expect(pick('석회', 2).senseLessons, hasLength(3));
    expect(pick('속속', 2).exampleSentence, contains('‘속속’은'));
    expect(pick('서', 3).exampleSentence, isNot(contains('‘서’은')));
    expect(pick('소위', 5).exampleSentence, isNot(contains('‘소위’은')));
    expect(pick('소폭', 1).exampleSentence, isNot(contains('‘소폭’은')));
    expect(pick('생식', 3).senseLessons.first.aside, contains('음식'));
    expect(pick('서방', 1).senseLessons.first.aside, contains('남편'));
    expect(pick('서버', 2).senseLessons.first.aside, contains('사람'));
    expect(pick('서원', 3).senseLessons.first.aside, contains('소원'));
    expect(pick('석사', 1).senseLessons.first.aside, contains('학위'));
    expect(pick('선고', 4).senseLessons.first.aside, contains('판결'));
    expect(pick('설화', 5).senseLessons.first.aside, contains('옛이야기'));
    expect(pick('성화', 6).senseLessons.first.aside, contains('보채'));
    expect(pick('세', 6).senseLessons.first.aside, contains('나이'));
    expect(pick('세대', 2).senseLessons.first.aside, contains('시대'));
    expect(pick('셀프', 0).senseLessons.first.aside, contains('스스로'));
    expect(pick('소', 7).senseLessons.first.aside, contains('짐승'));
    expect(pick('손', 2).senseLessons.first.aside, contains('잡는'));
    expect(pick('손맛', 0).senseLessons.first.aside, contains('솜씨'));
    expect(pick('수공', 1).senseLessons.first.aside, contains('수긍'));
    expect(pick('수국', 2).senseLessons.first.aside, contains('나라'));
    expect(pick('생장', 1).senseLessons.first.aside, isNull);
    expect(pick('서가', 3).senseLessons.first.aside, isNull);
    expect(pick('서곡', 2).senseLessons.first.aside, isNull);
    expect(pick('세팅', 0).senseLessons.first.aside, isNull);
    expect(pick('소위', 5).senseLessons.first.aside, isNull);
    expect(pick('수난', 2).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 수능 through 양실 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(1650).take(300).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(300));
    expect(keys.first, '수능|0');
    expect(keys.last, '양실|3');
    expect(middle[1950].word, '양약');
    expect(middle[1950].homonymNumber, 2);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(10089).take(300).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 107);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('수렴', 3).senseLessons, hasLength(9));
    expect(pick('알파', 2).senseLessons, hasLength(6));
    expect(pick('앵커', 1).senseLessons, hasLength(6));
    expect(pick('쌔다', 1).senseLessons, hasLength(6));
    expect(pick('씌다', 5).senseLessons, hasLength(5));
    expect(pick('아기씨', 0).senseLessons, hasLength(4));
    expect(pick('수능', 0).senseLessons, hasLength(1));
    expect(pick('양실', 3).senseLessons, hasLength(1));
    expect(pick('식', 1).exampleSentence, contains('‘식’은'));
    expect(pick('실실', 0).exampleSentence, contains('‘실실’은'));
    expect(pick('씽', 0).exampleSentence, contains('‘씽’은'));
    expect(pick('아삭', 0).exampleSentence, contains('‘아삭’은'));
    expect(pick('아작', 0).exampleSentence, contains('‘아작’은'));
    expect(pick('앙', 1).exampleSentence, contains('‘앙’은'));
    expect(pick('시종', 2).senseLessons[1].example, contains('‘시종’은'));
    expect(pick('쉬이', 0).exampleSentence, isNot(contains('‘쉬이’은')));
    expect(pick('쏴', 1).exampleSentence, isNot(contains('‘쏴’은')));
    expect(pick('쉬다', 1).senseLessons.first.example, contains('쉬다 보니'));
    expect(pick('시치다', 0).senseLessons.first.example, contains('시치다 보니'));
    expect(pick('쌔다', 1).senseLessons.first.example, contains('쌔다 보니'));
    expect(pick('씌다', 5).senseLessons.first.example, contains('씌다 보니'));
    expect(pick('수능', 0).senseLessons.first.synonym, '대학 수학 능력 시험');
    expect(pick('순사', 2).senseLessons.first.synonym, '순경');
    expect(pick('양실', 3).senseLessons.first.synonym, isNull);
    expect(pick('수술', 1).senseLessons.first.aside, contains('꽃'));
    expect(pick('스킬', 0).senseLessons.first.aside, contains('자수'));
    expect(pick('시장', 1).senseLessons.first.aside, contains('배'));
    expect(pick('양수', 9).senseLessons.first.aside, contains('영'));
    expect(pick('수능', 0).senseLessons.first.aside, isNull);
    expect(pick('양실', 3).senseLessons.first.aside, isNull);
    expect(pick('시침', 6).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 양약 through 음경 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(1950).take(300).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(300));
    expect(keys.first, '양약|2');
    expect(keys.last, '음경|2');
    expect(middle[2250].word, '음계');
    expect(middle[2250].homonymNumber, 1);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[10084], '흰둥이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10089], '수능|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10389], '양약|2');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(10389).take(300).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 104);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('에구', 0).senseLessons, hasLength(3));
    expect(pick('와와', 0).senseLessons, hasLength(5));
    expect(pick('영문', 3).senseLessons, hasLength(2));
    expect(pick('옭다', 0).senseLessons, hasLength(5));
    expect(pick('오지다', 0).senseLessons, hasLength(2));
    expect(pick('연발', 2).senseLessons, hasLength(5));
    expect(pick('윤회', 2).senseLessons, hasLength(5));
    expect(pick('원색', 2).senseLessons, hasLength(5));
    expect(pick('위상', 1).senseLessons, hasLength(5));
    expect(pick('양약', 2).senseLessons, hasLength(2));
    expect(pick('음경', 2).senseLessons, hasLength(1));
    expect(pick('연방', 1).exampleSentence, contains('‘연방’은'));
    expect(pick('연신', 1).exampleSentence, contains('‘연신’은'));
    expect(pick('영', 11).exampleSentence, contains('‘영’은'));
    expect(pick('오싹', 0).exampleSentence, contains('‘오싹’은'));
    expect(pick('옳다', 2).exampleSentence, isNot(contains('‘옳다’')));
    expect(pick('와와', 0).exampleSentence, isNot(contains('‘와와’')));
    expect(pick('열다', 1).exampleSentence, contains('열다 보니'));
    expect(pick('옭다', 0).exampleSentence, contains('옭다 보니'));
    expect(pick('오지다', 0).exampleSentence, contains('오지다 보니'));
    expect(pick('에구', 0).senseLessons.first.synonym, '어이구');
    expect(pick('여고', 1).senseLessons.first.synonym, '여자 고등학교');
    expect(pick('여중', 1).senseLessons.first.synonym, '여자 중학교');
    expect(pick('양친', 1).senseLessons.first.synonym, '부모님');
    expect(pick('외씨', 0).senseLessons.first.synonym, '오이씨');
    expect(pick('외화', 3).senseLessons.first.synonym, '외국 영화');
    expect(pick('유엔', 0).senseLessons.first.synonym, '국제 연합');
    expect(pick('원통', 3).senseLessons.first.synonym, '원기둥');
    expect(pick('양약', 2).senseLessons.first.synonym, isNull);
    expect(pick('와트', 2).senseLessons.first.synonym, isNull);
    expect(pick('음경', 2).senseLessons.first.synonym, isNull);
    expect(pick('어두', 0).senseLessons.first.aside, contains('어두운'));
    expect(pick('어린', 0).senseLessons.first.aside, contains('비늘'));
    expect(pick('열다', 1).senseLessons.first.aside, contains('문'));
    expect(pick('옳다', 2).senseLessons.first.aside, contains('맞다'));
    expect(pick('유도', 7).senseLessons.first.aside, contains('체육'));
    expect(pick('영', 11).senseLessons.first.aside, contains('숫자'));
    expect(pick('양약', 2).senseLessons.first.aside, isNull);
    expect(pick('음경', 2).senseLessons.first.aside, isNull);
    expect(pick('오차', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 음계 through 제압 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(2250).take(300).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(300));
    expect(keys.first, '음계|1');
    expect(keys.last, '제압|0');
    expect(middle[2550].word, '제약');
    expect(middle[2550].homonymNumber, 1);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[4934], '생식|3');
    expect(KoreanVocabularySenseLessons.batchKeys[5083], '수난|2');
    expect(KoreanVocabularySenseLessons.batchKeys[9884], '헛되이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10084], '흰둥이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10089], '수능|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10389], '양약|2');
    expect(KoreanVocabularySenseLessons.batchKeys[10689], '음계|1');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(10689).take(300).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 142);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('이랑', 1).senseLessons, hasLength(4));
    expect(pick('이기다', 2).senseLessons, hasLength(3));
    expect(pick('일간', 4).senseLessons, hasLength(3));
    expect(pick('일장', 2).senseLessons, hasLength(4));
    expect(pick('일체', 1).senseLessons, hasLength(3));
    expect(pick('자라다', 2).senseLessons, hasLength(3));
    expect(pick('재다', 1).senseLessons, hasLength(1));
    expect(pick('재다', 4).senseLessons, hasLength(2));
    expect(pick('재다', 5).senseLessons, hasLength(3));
    expect(pick('재생', 1).senseLessons, hasLength(10));
    expect(pick('접합', 0).senseLessons, hasLength(8));
    expect(pick('잉', 1).exampleSentence, contains('‘잉’은'));
    expect(pick('자못', 0).exampleSentence, contains('‘자못’은'));
    expect(pick('작작', 1).exampleSentence, contains('‘작작’은'));
    expect(pick('잘잘', 5).exampleSentence, contains('‘잘잘’은'));
    expect(pick('일간', 4).senseLessons[2].example, contains('‘일간’은'));
    expect(pick('일장', 2).senseLessons[3].example, contains('‘일장’은'));
    expect(pick('이다지', 0).exampleSentence, isNot(contains('‘이다지’')));
    expect(pick('이히히', 0).exampleSentence, isNot(contains('‘이히히’')));
    expect(pick('장히', 0).exampleSentence, isNot(contains('‘장히’')));
    expect(pick('재차', 0).senseLessons[1].example, isNot(contains('‘재차’')));
    expect(pick('일체', 1).senseLessons[2].example, isNot(contains('‘일체’')));
    expect(pick('이보다', 0).exampleSentence, contains('이보다 보니'));
    expect(pick('이기다', 2).exampleSentence, contains('이기다 보니'));
    expect(pick('일다', 2).exampleSentence, contains('일다 보니'));
    expect(pick('재다', 1).exampleSentence, contains('재다 보니'));
    expect(pick('재다', 5).exampleSentence, contains('재다 보니'));
    expect(pick('자라다', 2).exampleSentence, contains('자라다 보니'));
    expect(pick('이보게', 0).senseLessons.first.gloss, contains('내는 소리입니다'));
    expect(pick('이봐', 0).exampleSentence, isNot(contains('‘이봐’')));
    expect(pick('이리', 2).senseLessons.first.synonym, '늑대');
    expect(pick('이밥', 0).senseLessons.first.synonym, '쌀밥');
    expect(pick('장닭', 0).senseLessons.first.synonym, '수탉');
    expect(pick('저자', 1).senseLessons.first.synonym, '시장');
    expect(pick('정점', 2).senseLessons[2].synonym, '꼭짓점');
    expect(pick('음계', 1).senseLessons.first.synonym, isNull);
    expect(pick('제압', 0).senseLessons.first.synonym, isNull);
    expect(pick('이기다', 2).senseLessons.first.aside, contains('싸움'));
    expect(pick('이내', 2).senseLessons.first.aside, contains('곧'));
    expect(pick('인산', 1).senseLessons.first.aside, contains('산'));
    expect(pick('자라다', 2).senseLessons.first.aside, contains('몸'));
    expect(pick('자기', 10).senseLessons.first.aside, contains('자신'));
    expect(pick('재다', 1).senseLessons.first.aside, contains('길이'));
    expect(pick('음계', 1).senseLessons.first.aside, isNull);
    expect(pick('제압', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 제약 through 진술 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(2550).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '제약|1');
    expect(keys.last, '진술|2');
    expect(middle[2750].word, '진열');
    expect(middle[2750].homonymNumber, 2);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[4934], '생식|3');
    expect(KoreanVocabularySenseLessons.batchKeys[5083], '수난|2');
    expect(KoreanVocabularySenseLessons.batchKeys[9884], '헛되이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10084], '흰둥이|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10089], '수능|0');
    expect(KoreanVocabularySenseLessons.batchKeys[10389], '양약|2');
    expect(KoreanVocabularySenseLessons.batchKeys[10689], '음계|1');
    expect(KoreanVocabularySenseLessons.batchKeys[10989], '제약|1');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(10989).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 92);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('제약', 1).senseLessons, hasLength(3));
    expect(pick('조교', 2).senseLessons, hasLength(6));
    expect(pick('족', 2).senseLessons, hasLength(3));
    expect(pick('종자', 5).senseLessons, hasLength(5));
    expect(pick('좋이', 0).senseLessons, hasLength(3));
    expect(pick('주체', 2).senseLessons, hasLength(6));
    expect(pick('주축', 1).senseLessons, hasLength(6));
    expect(pick('중성', 1).senseLessons, hasLength(6));
    expect(pick('지리', 2).senseLessons, hasLength(4));
    expect(pick('직', 2).senseLessons, hasLength(2));
    expect(pick('직', 6).senseLessons, hasLength(4));
    expect(pick('직통', 0).senseLessons, hasLength(4));
    expect(pick('진술', 2).senseLessons, hasLength(3));
    expect(pick('좀체', 0).exampleSentence, contains('‘좀체’은'));
    expect(pick('죄', 1).exampleSentence, contains('‘죄’은'));
    expect(pick('직', 2).exampleSentence, contains('‘직’은'));
    expect(pick('좋이', 0).exampleSentence, isNot(contains('‘좋이’')));
    expect(pick('지지리', 0).exampleSentence, isNot(contains('‘지지리’')));
    expect(pick('졸다', 2).exampleSentence, contains('졸다'));
    expect(pick('지리다', 1).exampleSentence, contains('지리다'));
    expect(pick('지리다', 2).exampleSentence, contains('지리다'));
    expect(pick('준말', 0).senseLessons.first.gloss, isNot(contains('준말')));
    expect(pick('준말', 0).exampleSentence, contains('준말'));
    expect(pick('조간', 4).senseLessons.first.synonym, '아침 신문');
    expect(pick('조부', 2).senseLessons.first.synonym, '할아버지');
    expect(pick('주기', 9).senseLessons.first.synonym, '취한 기운');
    expect(pick('주류', 3).senseLessons.first.synonym, '술');
    expect(pick('진담', 2).senseLessons.first.synonym, '참말');
    expect(pick('제약', 1).senseLessons.first.aside, contains('약'));
    expect(pick('조', 1).senseLessons.first.aside, contains('곡식'));
    expect(pick('조사', 7).senseLessons.first.aside, contains('품사'));
    expect(pick('지각', 2).senseLessons.first.aside, contains('지구'));
    expect(pick('주기', 9).senseLessons.first.aside, contains('술'));
    expect(pick('진술', 2).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 진열 through 치유 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(2750).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '진열|2');
    expect(keys.last, '치유|1');
    expect(middle[2950].word, '치자');
    expect(middle[2950].homonymNumber, 2);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[10989], '제약|1');
    expect(KoreanVocabularySenseLessons.batchKeys[11189], '진열|2');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(11189).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 81);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('집행', 0).senseLessons, hasLength(3));
    expect(pick('짝', 3).senseLessons, hasLength(4));
    expect(pick('짤칵', 0).senseLessons, hasLength(4));
    expect(pick('찌다', 6).senseLessons, hasLength(3));
    expect(pick('차려', 0).senseLessons, hasLength(2));
    expect(pick('차렷', 0).senseLessons, hasLength(2));
    expect(pick('찰나', 0).senseLessons, hasLength(5));
    expect(pick('참말', 0).senseLessons, hasLength(6));
    expect(pick('처분', 0).senseLessons, hasLength(4));
    expect(pick('천왕', 0).senseLessons, hasLength(5));
    expect(pick('체제', 2).senseLessons, hasLength(5));
    expect(pick('출력', 0).senseLessons, hasLength(4));
    expect(pick('치유', 1).senseLessons, hasLength(1));
    expect(pick('징징', 1).exampleSentence, contains('‘징징’은'));
    expect(pick('짝', 4).exampleSentence, contains('‘짝’은'));
    expect(pick('짝짝', 3).exampleSentence, contains('‘짝짝’은'));
    expect(pick('짤칵', 0).senseLessons.last.example, contains('‘짤칵’은'));
    expect(pick('착착', 1).senseLessons.last.example, contains('‘착착’은'));
    expect(pick('찰깍', 0).senseLessons.last.example, contains('‘찰깍’은'));
    expect(pick('찰랑', 1).senseLessons.last.example, contains('‘찰랑’은'));
    expect(pick('초조히', 0).exampleSentence, isNot(contains('‘초조히’')));
    expect(pick('참말', 0).exampleSentence, isNot(contains('‘참말’')));
    expect(pick('차렷', 0).exampleSentence, isNot(contains('‘차렷’')));
    expect(pick('찌다', 6).exampleSentence, contains('찌다'));
    expect(pick('채다', 2).exampleSentence, contains('채다'));
    expect(pick('차지다', 0).exampleSentence, contains('차지다'));
    expect(pick('짐차', 0).senseLessons.first.synonym, '화물 자동차');
    expect(pick('참꽃', 0).senseLessons.first.synonym, '진달래');
    expect(pick('짱아', 0).senseLessons.first.synonym, '잠자리');
    expect(pick('체모', 1).senseLessons.first.synonym, '몸털');
    expect(pick('축협', 0).senseLessons.first.synonym, '축산업 협동조합');
    expect(pick('차장', 4).senseLessons.first.aside, contains('부장'));
    expect(pick('총기', 1).senseLessons.first.aside, contains('총명'));
    expect(pick('체증', 1).senseLessons.first.aside, contains('막히'));
    expect(pick('초당', 2).senseLessons.first.aside, contains('초'));
    expect(pick('출력', 0).senseLessons.first.aside, contains('컴퓨터'));
    expect(pick('진열', 2).senseLessons.first.aside, isNull);
    expect(pick('치유', 1).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 치자 through 팬지 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(2950).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '치자|2');
    expect(keys.last, '팬지|0');
    expect(middle[3150].word, '펀치');
    expect(middle[3150].homonymNumber, 2);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[10989], '제약|1');
    expect(KoreanVocabularySenseLessons.batchKeys[11189], '진열|2');
    expect(KoreanVocabularySenseLessons.batchKeys[11389], '치자|2');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(11389).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 83);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('통상', 2).senseLessons, hasLength(2));
    expect(pick('통', 8).senseLessons, hasLength(4));
    expect(pick('팅팅', 0).senseLessons, hasLength(3));
    expect(pick('파동', 1).senseLessons, hasLength(5));
    expect(pick('팔각', 0).senseLessons, hasLength(4));
    expect(pick('특명', 0).senseLessons, hasLength(4));
    expect(pick('쾌히', 0).senseLessons, hasLength(3));
    expect(pick('친친', 1).exampleSentence, contains('‘친친’은'));
    expect(pick('칵', 0).exampleSentence, contains('‘칵’은'));
    expect(pick('통', 8).senseLessons.last.example, contains('‘통’은'));
    expect(pick('통통', 1).senseLessons.last.example, contains('‘통통’은'));
    expect(pick('팅팅', 0).senseLessons.last.example, contains('‘팅팅’은'));
    expect(pick('팔랑', 1).senseLessons.last.example, contains('‘팔랑’은'));
    expect(pick('쾌히', 0).exampleSentence, isNot(contains('‘쾌히’')));
    expect(pick('통상', 2).exampleSentence, isNot(contains('‘통상’')));
    expect(pick('톳', 2).exampleSentence, isNot(contains('‘톳’')));
    expect(pick('파하다', 1).exampleSentence, contains('파하다'));
    expect(pick('파하다', 3).exampleSentence, contains('파하다'));
    expect(pick('패다', 1).exampleSentence, contains('패다'));
    expect(pick('패다', 4).exampleSentence, contains('패다'));
    expect(pick('탄일', 0).senseLessons.first.synonym, '생일');
    expect(pick('토씨', 0).senseLessons.first.synonym, '조사');
    expect(pick('태산', 2).senseLessons.first.synonym, '타이산산');
    expect(pick('특명', 0).senseLessons[2].synonym, '특별 명령');
    expect(pick('튀기', 0).senseLessons[2].synonym, '혼혈인');
    expect(pick('팔일오', 0).senseLessons.first.synonym, '광복');
    expect(pick('침식', 3).senseLessons.first.aside, contains('잠'));
    expect(pick('통상', 2).senseLessons.first.aside, contains('무역'));
    expect(pick('투기', 6).senseLessons.first.aside, contains('시기'));
    expect(pick('투구', 2).senseLessons.first.aside, contains('쇠모자'));
    expect(pick('파장', 3).senseLessons.first.aside, contains('판'));
    expect(pick('파하다', 3).senseLessons.first.aside, contains('그만두'));
    expect(pick('패다', 4).senseLessons.first.aside, contains('장작'));
    expect(pick('치자', 2).senseLessons.first.aside, isNull);
    expect(pick('팬지', 0).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 펀치 through 해이 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(3150).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '펀치|2');
    expect(keys.last, '해이|1');
    expect(middle[3350].word, '해전');
    expect(middle[3350].homonymNumber, 2);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[11389], '치자|2');
    expect(KoreanVocabularySenseLessons.batchKeys[11589], '펀치|2');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(11589).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 74);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('항', 5).senseLessons, hasLength(7));
    expect(pick('필연', 1).senseLessons, hasLength(2));
    expect(pick('항시', 1).senseLessons, hasLength(2));
    expect(pick('폐하다', 0).senseLessons, hasLength(4));
    expect(pick('포화', 4).senseLessons, hasLength(3));
    expect(pick('포화', 6).senseLessons, hasLength(2));
    expect(pick('필드', 1).senseLessons, hasLength(4));
    expect(pick('학당', 0).senseLessons, hasLength(4));
    expect(pick('표류', 0).senseLessons, hasLength(5));
    expect(pick('풍물', 0).senseLessons, hasLength(5));
    expect(pick('한성', 2).senseLessons, hasLength(4));
    expect(pick('해산', 4).senseLessons, hasLength(4));
    for (final lesson in pick('폐하다', 0).senseLessons) {
      expect(lesson.example, contains('폐하다'));
    }
    for (final lesson in pick('폴싹', 0).senseLessons) {
      expect(lesson.example, contains('‘폴싹’은'));
    }
    for (final lesson in pick('폴폴', 0).senseLessons) {
      expect(lesson.example, contains('‘폴폴’은'));
    }
    expect(pick('퐁퐁', 3).exampleSentence, contains('‘퐁퐁’은'));
    expect(pick('필경', 1).exampleSentence, contains('‘필경’은'));
    expect(pick('필시', 0).exampleSentence, isNot(contains('‘필시’')));
    expect(pick('필히', 0).exampleSentence, isNot(contains('‘필히’')));
    expect(pick('편물', 0).senseLessons.first.synonym, '뜨개질');
    expect(pick('피복', 1).senseLessons.first.synonym, '옷');
    expect(pick('피엠', 1).senseLessons.first.synonym, '오후');
    expect(pick('하자', 2).senseLessons.first.synonym, '흠');
    expect(pick('한삼', 3).senseLessons[1].synonym, '속적삼');
    expect(pick('한성', 2).senseLessons[3].synonym, '서울');
    expect(pick('풍물', 0).senseLessons[4].synonym, '풍물놀이');
    expect(pick('포', 10).senseLessons.first.aside, contains('말린 고기'));
    expect(pick('포화', 4).senseLessons.first.aside, contains('가득'));
    expect(pick('퐁퐁', 3).senseLessons.first.aside, contains('가볍게'));
    expect(pick('하드', 0).senseLessons.first.aside, contains('저장'));
    expect(pick('한데', 2).senseLessons.first.aside, contains('그런데'));
    expect(pick('한량', 1).senseLessons.first.aside, contains('놀며'));
    expect(pick('한시', 2).senseLessons.first.aside, contains('시각'));
    expect(pick('항시', 1).senseLessons.first.aside, contains('언제나'));
    expect(pick('펀치', 2).senseLessons.first.aside, isNull);
    expect(pick('해이', 1).senseLessons.first.aside, isNull);
  });

  test('middle2 words from 해전 through 힘줄 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle2,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(3495));
    final window = middle.skip(3350).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(145));
    expect(keys.first, '해전|2');
    expect(keys.last, '힘줄|0');
    expect(middle.last.word, '힘줄');
    expect(middle.last.homonymNumber, 0);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[11589], '펀치|2');
    expect(KoreanVocabularySenseLessons.batchKeys[11789], '해전|2');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(11789).take(145).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 56);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('해체', 3).senseLessons, hasLength(6));
    expect(pick('홀홀', 1).senseLessons, hasLength(9));
    expect(pick('화관', 0).senseLessons, hasLength(4));
    expect(pick('화기', 2).senseLessons, hasLength(4));
    expect(pick('화차', 2).senseLessons, hasLength(4));
    expect(pick('회계', 3).senseLessons, hasLength(4));
    expect(pick('회피', 1).senseLessons, hasLength(4));
    expect(pick('해제', 3).senseLessons, hasLength(4));
    expect(pick('후유', 1).senseLessons, hasLength(2));
    expect(pick('홉', 1).senseLessons, hasLength(2));
    for (final lesson in pick('홀연', 0).senseLessons) {
      expect(lesson.example, contains('‘홀연’은'));
    }
    for (final lesson in pick('홀홀', 1).senseLessons) {
      expect(lesson.example, contains('‘홀홀’은'));
    }
    expect(pick('후유', 1).exampleSentence, isNot(contains('‘후유’')));
    expect(pick('홉', 1).exampleSentence, isNot(contains('‘홉’')));
    expect(pick('호모', 4).senseLessons.first.synonym, '동성애자');
    expect(pick('호표', 0).senseLessons.first.synonym, '호랑이와 표범');
    expect(pick('홀소리', 1).senseLessons.first.synonym, '모음');
    expect(pick('흑색', 0).senseLessons.first.synonym, '검은색');
    expect(pick('혹성', 0).senseLessons.first.synonym, '행성');
    expect(pick('환인', 0).senseLessons[1].synonym, '제석신');
    expect(pick('현상', 9).senseLessons.first.aside, contains('상태'));
    expect(pick('호', 5).senseLessons.first.aside, contains('이름'));
    expect(pick('화랑', 2).senseLessons.first.aside, contains('그림'));
    expect(pick('화병', 2).senseLessons.first.aside, contains('꽃'));
    expect(pick('화전', 3).senseLessons.first.aside, contains('떡'));
    expect(pick('회화', 5).senseLessons.first.aside, contains('이야기'));
    expect(pick('해전', 2).senseLessons.first.aside, isNull);
    expect(pick('힘줄', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 가건물 through 개정하다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(0).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '가건물|0');
      expect(keys.last, '개정하다|2');
      expect(middle[150].word, '개찰구');
      expect(middle[150].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(5084).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 45);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('갑', 1).senseLessons, hasLength(7));
      expect(pick('간들간들', 0).senseLessons, hasLength(5));
      expect(pick('간질간질하다', 0).senseLessons, hasLength(5));
      expect(pick('가드', 0).senseLessons, hasLength(4));
      expect(pick('가득히', 0).senseLessons, hasLength(4));
      expect(pick('가뜩하다', 0).senseLessons, hasLength(4));
      expect(pick('감각적', 0).senseLessons, hasLength(4));
      expect(pick('가물가물', 0).senseLessons, hasLength(3));
      expect(pick('가물거리다', 0).senseLessons, hasLength(3));
      expect(pick('각형', 0).senseLessons, hasLength(3));
      expect(pick('간당간당', 0).senseLessons, hasLength(3));
      expect(pick('감찰', 1).senseLessons, hasLength(3));
      expect(pick('강박', 4).senseLessons, hasLength(3));
      expect(pick('강타', 0).senseLessons, hasLength(3));
      expect(pick('강행하다', 0).senseLessons, hasLength(3));
      expect(pick('가락가락', 0).exampleSentence, contains('‘가락가락’은'));
      expect(pick('가물가물', 0).exampleSentence, contains('‘가물가물’은'));
      expect(pick('간당간당', 0).exampleSentence, contains('‘간당간당’은'));
      expect(pick('간들간들', 0).exampleSentence, contains('‘간들간들’은'));
      expect(pick('가득히', 0).exampleSentence, isNot(contains('‘가득히’은')));
      expect(pick('간곳없이', 0).exampleSentence, isNot(contains('‘간곳없이’은')));
      expect(pick('갈래갈래', 0).exampleSentence, isNot(contains('‘갈래갈래’은')));
      expect(pick('갑작스레', 0).exampleSentence, isNot(contains('‘갑작스레’은')));
      expect(pick('간질간질하다', 0).exampleSentence, isNot(contains('‘간질간질하다’은')));
      expect(pick('가래', 3).senseLessons.first.aside, contains('목에서'));
      expect(pick('가시밭길', 0).senseLessons.first.aside, contains('고생'));
      expect(pick('가신', 3).senseLessons.first.aside, contains('집안의 신'));
      expect(pick('가정하다', 1).senseLessons.first.aside, contains('그렇다고'));
      expect(pick('각질', 1).senseLessons.first.aside, contains('허물'));
      expect(pick('간만', 1).senseLessons.first.aside, contains('오랜만'));
      expect(pick('간질', 4).senseLessons.first.aside, contains('뇌전증'));
      expect(pick('감', 7).senseLessons.first.aside, contains('과일'));
      expect(pick('감수하다', 1).senseLessons.first.aside, contains('원고'));
      expect(pick('감영', 2).senseLessons.first.aside, contains('감염'));
      expect(pick('감사', 9).senseLessons.first.aside, contains('고맙'));
      expect(pick('갑자', 0).senseLessons.first.aside, contains('갑자기'));
      expect(pick('갓', 3).senseLessons.first.aside, contains('모자'));
      expect(pick('강점기', 0).senseLessons.first.aside, contains('일제'));
      expect(pick('개봉되다', 0).senseLessons.first.aside, contains('영화'));
      expect(pick('개인전', 1).senseLessons.first.aside, contains('전시'));
      expect(pick('가건물', 0).senseLessons.first.aside, isNull);
      expect(pick('가드', 0).senseLessons.first.aside, isNull);
      expect(pick('갑', 1).senseLessons.first.aside, isNull);
      expect(pick('개선하다', 1).senseLessons.first.aside, isNull);
      expect(pick('개시하다', 5).senseLessons.first.aside, isNull);
      expect(pick('개교하다', 2).senseLessons.first.aside, isNull);
      expect(pick('강경하다', 3).senseLessons.first.aside, isNull);
      expect(pick('가죽신', 0).senseLessons.first.aside, isNull);
      expect(pick('갈잎', 1).senseLessons.first.aside, isNull);
      expect(pick('간도', 4).senseLessons.first.aside, isNull);
      expect(pick('간조', 1).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 개찰구 through 고구마튀김 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(150).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '개찰구|0');
      expect(keys.last, '고구마튀김|0');
      expect(middle[300].word, '고급품');
      expect(middle[300].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(5234).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
        }
      }
      expect(multi, 36);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('격', 1).senseLessons, hasLength(6));
      expect(pick('격자', 1).senseLessons, hasLength(5));
      expect(pick('건들건들', 0).senseLessons, hasLength(4));
      expect(pick('경', 10).senseLessons, hasLength(4));
      expect(pick('경합', 0).senseLessons, hasLength(4));
      expect(pick('거꾸러지다', 0).senseLessons, hasLength(3));
      expect(pick('거래하다', 0).senseLessons, hasLength(3));
      expect(pick('검둥이', 0).senseLessons, hasLength(3));
      expect(pick('결연', 4).senseLessons, hasLength(3));
      expect(pick('경', 13).senseLessons, hasLength(3));
      expect(pick('경도', 4).senseLessons, hasLength(3));
      expect(pick('고갈되다', 0).senseLessons, hasLength(3));
      expect(pick('거뭇거뭇', 0).exampleSentence, contains('‘거뭇거뭇’은'));
      expect(pick('건들건들', 0).exampleSentence, contains('‘건들건들’은'));
      expect(pick('겅중겅중', 0).exampleSentence, contains('‘겅중겅중’은'));
      expect(pick('갸륵히', 1).exampleSentence, isNot(contains('‘갸륵히’은')));
      expect(pick('거룩히', 0).exampleSentence, isNot(contains('‘거룩히’은')));
      expect(pick('거침없이', 0).exampleSentence, isNot(contains('‘거침없이’은')));
      expect(pick('걱정스레', 0).exampleSentence, isNot(contains('‘걱정스레’은')));
      expect(pick('게을리', 0).exampleSentence, isNot(contains('‘게을리’은')));
      expect(pick('거짓되다', 0).exampleSentence, isNot(contains('‘거짓되다’은')));
      expect(pick('걸맞다', 0).exampleSentence, isNot(contains('‘걸맞다’은')));
      expect(pick('갸웃하다', 0).exampleSentence, isNot(contains('‘갸웃하다’은')));
      expect(pick('개찰구', 0).senseLessons.first.aside, contains('역'));
      expect(pick('거세지다', 0).senseLessons.first.aside, contains('거세어지다'));
      expect(pick('걸리다', 3).senseLessons.first.aside, contains('걷'));
      expect(pick('검둥이', 0).senseLessons.first.aside, contains('놀리'));
      expect(pick('건축사', 1).senseLessons.first.aside, contains('역사'));
      expect(pick('검색하다', 0).senseLessons.first.aside, contains('인터넷'));
      expect(pick('경기', 5).senseLessons.first.aside, contains('운동'));
      expect(pick('경기', 14).senseLessons.first.aside, contains('운동'));
      expect(pick('경', 10).senseLessons.first.aside, contains('서울'));
      expect(pick('경', 13).senseLessons.first.aside, contains('서울'));
      expect(pick('경도', 4).senseLessons.first.aside, contains('지도'));
      expect(pick('경보', 9).senseLessons.first.aside, contains('소리'));
      expect(pick('격자', 1).senseLessons.first.aside, contains('바둑'));
      expect(pick('결사', 4).senseLessons.first.aside, contains('죽기'));
      expect(pick('결연', 4).senseLessons.first.aside, contains('표정'));
      expect(pick('계집애', 0).senseLessons.first.aside, contains('놀리'));
      expect(pick('고갈되다', 0).senseLessons.first.aside, contains('물자'));
      expect(pick('개척되다', 0).senseLessons.first.aside, isNull);
      expect(pick('개혁하다', 0).senseLessons.first.aside, isNull);
      expect(pick('검은깨', 1).senseLessons.first.aside, isNull);
      expect(pick('겨드랑', 0).senseLessons.first.aside, isNull);
      expect(pick('경도', 7).senseLessons.first.aside, isNull);
      expect(pick('경호원', 0).senseLessons.first.aside, isNull);
      expect(pick('고구마튀김', 0).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 고급품 through 광고비 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(300).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '고급품|0');
    expect(keys.last, '광고비|0');
    expect(middle[450].word, '광고주');
    expect(middle[450].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(5384).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
      }
    }
    expect(multi, 48);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('골', 4).senseLessons, hasLength(7));
    expect(pick('고압', 0).senseLessons, hasLength(5));
    expect(pick('고취', 2).senseLessons, hasLength(5));
    expect(pick('곤', 4).senseLessons, hasLength(5));
    expect(pick('공식적', 0).senseLessons, hasLength(4));
    expect(pick('관리되다', 0).senseLessons, hasLength(4));
    expect(pick('고딕', 0).senseLessons, hasLength(3));
    expect(pick('공갈', 2).senseLessons, hasLength(3));
    expect(pick('공명', 5).senseLessons, hasLength(3));
    expect(pick('공양', 0).senseLessons, hasLength(3));
    expect(pick('괄괄하다', 0).senseLessons, hasLength(3));
    expect(pick('고스란히', 0).exampleSentence, isNot(contains('‘고스란히’은')));
    expect(pick('곧이어', 0).exampleSentence, isNot(contains('‘곧이어’은')));
    expect(pick('공공연히', 0).exampleSentence, isNot(contains('‘공공연히’은')));
    expect(pick('과감히', 1).exampleSentence, isNot(contains('‘과감히’은')));
    expect(pick('공간적', 0).senseLessons[1].example, contains('공간적 배치'));
    expect(pick('공식적', 0).senseLessons[2].example, contains('공식적 발표'));
    expect(pick('관습적', 0).senseLessons[1].example, contains('관습적 예절'));
    expect(pick('고급품', 0).exampleSentence, '진열장의 고급품은 품질이 좋고 값이 비싼 물품이었다.');
    expect(pick('고목나무', 1).senseLessons.first.aside, contains('살아 있는'));
    expect(pick('고정하다', 1).senseLessons.first.aside, contains('노여움'));
    expect(pick('고쳐먹다', 0).senseLessons.first.aside, contains('마음'));
    expect(pick('고취', 2).senseLessons.first.aside, contains('북'));
    expect(pick('고조되다', 2).senseLessons.first.aside, contains('가락'));
    expect(pick('곤', 4).senseLessons.first.aside, contains('괘'));
    expect(pick('골', 5).senseLessons.first.aside, contains('고을'));
    expect(pick('골', 6).senseLessons.first.aside, contains('뼈'));
    expect(pick('공', 15).senseLessons.first.aside, contains('종'));
    expect(pick('공갈', 2).senseLessons.first.aside, contains('공갈빵'));
    expect(pick('공단', 2).senseLessons.first.aside, contains('법인'));
    expect(pick('공고', 3).senseLessons.first.aside, contains('공업고등학교'));
    expect(pick('공사', 6).senseLessons.first.aside, contains('외교관'));
    expect(pick('공사', 11).senseLessons.first.aside, contains('공군사관학교'));
    expect(pick('공산', 5).senseLessons.first.aside, contains('재산'));
    expect(pick('공산', 6).senseLessons.first.aside, contains('산중'));
    expect(pick('공작', 3).senseLessons.first.aside, contains('작위'));
    expect(pick('곶', 1).senseLessons.first.aside, contains('육지'));
    expect(pick('고급품', 0).senseLessons.first.aside, isNull);
    expect(pick('고스란히', 0).senseLessons.first.aside, isNull);
    expect(pick('골', 4).senseLessons.first.aside, isNull);
    expect(pick('공주병', 0).senseLessons.first.aside, isNull);
    expect(pick('공간적', 0).senseLessons.first.aside, isNull);
    expect(pick('공식적', 0).senseLessons.first.aside, isNull);
    expect(pick('과오', 2).senseLessons.first.aside, isNull);
    expect(pick('광고비', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 광고주 through 근접하다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(450).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '광고주|0');
      expect(keys.last, '근접하다|1');
      expect(middle[600].word, '글공부');
      expect(middle[600].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(5534).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 51);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('구상하다', 2).senseLessons, hasLength(2));
      expect(pick('굵다랗다', 0).senseLessons, hasLength(6));
      expect(pick('그득하다', 0).senseLessons, hasLength(5));
      expect(pick('국가적', 0).senseLessons, hasLength(4));
      expect(pick('궤도', 2).senseLessons, hasLength(4));
      expect(pick('그렁그렁', 1).senseLessons, hasLength(4));
      expect(pick('교도', 5).senseLessons, hasLength(3));
      expect(pick('교서', 2).senseLessons, hasLength(3));
      expect(pick('구김살', 0).senseLessons, hasLength(3));
      expect(pick('군소리', 0).senseLessons, hasLength(3));
      expect(pick('귀의', 2).senseLessons, hasLength(3));
      expect(pick('귀퉁이', 0).senseLessons, hasLength(3));
      expect(pick('귀화', 4).senseLessons, hasLength(3));
      expect(pick('그루터기', 0).senseLessons, hasLength(3));
      expect(pick('그릇되다', 0).senseLessons, hasLength(3));
      expect(pick('그윽하다', 0).senseLessons, hasLength(3));
      expect(pick('국가적', 0).senseLessons[2].example, contains('국가적 문제'));
      expect(pick('군사적', 0).senseLessons[1].example, contains('군사적 대비'));
      expect(pick('굴욕적', 0).senseLessons[1].example, contains('굴욕적 요구'));
      expect(pick('궁극적', 0).senseLessons[1].example, contains('궁극적 물음'));
      expect(pick('균형적', 0).senseLessons[1].example, contains('균형적 배치'));
      expect(pick('근대적', 0).senseLessons[1].example, contains('근대적 제도'));
      for (final lesson in pick('굼실굼실', 0).senseLessons) {
        expect(lesson.example, contains('‘굼실굼실’은'));
      }
      for (final lesson in pick('굽실굽실', 0).senseLessons) {
        expect(lesson.example, contains('‘굽실굽실’은'));
      }
      for (final lesson in pick('그냥저냥', 0).senseLessons) {
        expect(lesson.example, contains('‘그냥저냥’은'));
      }
      for (final lesson in pick('그렁그렁', 1).senseLessons) {
        expect(lesson.example, contains('‘그렁그렁’은'));
      }
      for (final word in ['그길로', '극진히', '그지없이', '굽이굽이', '그끄저께']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('광고주', 0).exampleSentence, '신문의 광고주는 광고를 내는 사람이었다.');
      expect(pick('교', 3).senseLessons.first.aside, contains('학교'));
      expect(pick('교구', 6).senseLessons.first.aside, contains('교실'));
      expect(pick('교도', 5).senseLessons.first.aside, contains('교도소'));
      expect(pick('교부', 2).senseLessons.first.aside, contains('교육부'));
      expect(pick('교의', 4).senseLessons.first.aside, contains('종교'));
      expect(pick('구기', 10).senseLessons.first.aside, contains('종이'));
      expect(pick('구어', 1).senseLessons.first.aside, contains('고기'));
      expect(pick('구주', 6).senseLessons.first.aside, contains('유럽'));
      expect(pick('구좌', 1).senseLessons.first.aside, contains('계좌'));
      expect(pick('구포', 1).senseLessons.first.aside, contains('부산'));
      expect(pick('궤도', 2).senseLessons.first.aside, contains('바큇자국'));
      expect(pick('귀리', 1).senseLessons.first.aside, contains('볏과'));
      expect(pick('그림판', 1).senseLessons.first.aside, contains('프로그램'));
      expect(pick('그만하다', 2).senseLessons.first.aside, contains('멈추'));
      expect(pick('광고주', 0).senseLessons.first.aside, isNull);
      expect(pick('교무', 2).senseLessons.first.aside, isNull);
      expect(pick('구교', 6).senseLessons.first.aside, isNull);
      expect(pick('국가적', 0).senseLessons.first.aside, isNull);
      expect(pick('귀로', 2).senseLessons.first.aside, isNull);
      expect(pick('그래픽', 0).senseLessons.first.aside, isNull);
      expect(pick('그믐달', 0).senseLessons.first.aside, isNull);
      expect(pick('근접하다', 1).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 글공부 through 꿇어앉다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(600).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '글공부|0');
      expect(keys.last, '꿇어앉다|0');
      expect(middle[750].word, '꿈자리');
      expect(middle[750].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(5684).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 49);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('글공부', 0).senseLessons, hasLength(2));
      expect(pick('기습하다', 0).senseLessons, hasLength(2));
      expect(pick('금하다', 2).senseLessons, hasLength(2));
      expect(pick('기계적', 0).senseLessons, hasLength(8));
      expect(pick('까마득히', 0).senseLessons, hasLength(4));
      expect(pick('기술적', 1).senseLessons, hasLength(4));
      expect(pick('긁적거리다', 0).senseLessons, hasLength(3));
      expect(pick('기계화되다', 0).senseLessons, hasLength(3));
      expect(pick('기계화하다', 0).senseLessons, hasLength(3));
      expect(pick('기관실', 2).senseLessons, hasLength(3));
      expect(pick('기질', 2).senseLessons, hasLength(3));
      expect(pick('깔깔하다', 2).senseLessons, hasLength(3));
      expect(pick('깔끄럽다', 0).senseLessons, hasLength(3));
      expect(pick('깜박거리다', 0).senseLessons, hasLength(3));
      expect(pick('깜박깜박', 0).senseLessons, hasLength(3));
      expect(pick('깜박이다', 0).senseLessons, hasLength(3));
      expect(pick('깜빡이다', 0).senseLessons, hasLength(3));
      expect(pick('꼬물거리다', 0).senseLessons, hasLength(3));
      expect(pick('꼬물꼬물', 0).senseLessons, hasLength(3));
      expect(pick('꼿꼿하다', 0).senseLessons, hasLength(3));
      expect(pick('꾸물거리다', 0).senseLessons, hasLength(3));
      expect(pick('꿀꺽꿀꺽', 0).senseLessons, hasLength(3));
      expect(pick('기계적', 0).senseLessons[4].example, contains('기계적 작업'));
      expect(pick('기술적', 1).senseLessons[2].example, contains('기술적 방법'));
      for (final word in [
        '글썽글썽',
        '기우뚱',
        '까옥까옥',
        '꼬깃꼬깃',
        '꼼지락꼼지락',
        '꾸깃꾸깃',
        '꾸불꾸불',
      ]) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final lesson in pick('까딱까딱', 1).senseLessons) {
        expect(lesson.example, contains('‘까딱까딱’은'));
      }
      for (final lesson in pick('깜박깜박', 0).senseLessons) {
        expect(lesson.example, contains('‘깜박깜박’은'));
      }
      for (final lesson in pick('꼬물꼬물', 0).senseLessons) {
        expect(lesson.example, contains('‘꼬물꼬물’은'));
      }
      for (final lesson in pick('꿀꺽꿀꺽', 0).senseLessons) {
        expect(lesson.example, contains('‘꿀꺽꿀꺽’은'));
      }
      for (final word in ['급기야', '기왕에', '길이길이', '까마득히', '꺼이꺼이']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('글공부', 0).exampleSentence, '책상의 글공부는 글을 배우거나 익히는 공부였다.');
      expect(pick('급부상하다', 0).senseLessons.first.aside, contains('알려'));
      expect(pick('기각', 4).senseLessons.first.aside, contains('소송'));
      expect(pick('기고만장하다', 0).senseLessons.first.aside, contains('뽐'));
      expect(pick('기단', 5).senseLessons.first.aside, contains('공기'));
      expect(pick('기름종이', 0).senseLessons.first.aside, contains('얼굴'));
      expect(pick('기상하다', 2).senseLessons.first.aside, contains('날씨'));
      expect(pick('기수', 25).senseLessons.first.aside, contains('깃발'));
      expect(pick('기질', 2).senseLessons.first.aside, contains('성격'));
      expect(pick('기탁', 0).senseLessons.first.aside, contains('물건'));
      expect(pick('기장', 2).senseLessons.first.aside, contains('비행기'));
      expect(pick('기어', 7).senseLessons.first.aside, contains('자동차'));
      expect(pick('기일', 2).senseLessons.first.aside, contains('제삿날'));
      expect(pick('까까중머리', 0).senseLessons.first.aside, contains('놀리'));
      expect(pick('꺼벙이', 0).senseLessons.first.aside, contains('낮잡'));
      expect(pick('꼼짝하다', 0).senseLessons.first.aside, contains('못'));
      expect(pick('글공부', 0).senseLessons.first.aside, isNull);
      expect(pick('기단', 2).senseLessons.first.aside, isNull);
      expect(pick('기계적', 0).senseLessons.first.aside, isNull);
      expect(pick('기관장', 0).senseLessons.first.aside, isNull);
      expect(pick('꽃구경', 0).senseLessons.first.aside, isNull);
      expect(pick('꿇어앉다', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 꿈자리 through 녹아내리다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(750).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '꿈자리|0');
      expect(keys.last, '녹아내리다|0');
      expect(middle[900].word, '녹아들다');
      expect(middle[900].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(5834).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 65);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('내면적', 0).senseLessons, hasLength(4));
      expect(pick('날름날름', 0).senseLessons, hasLength(4));
      expect(pick('낙제', 2).senseLessons, hasLength(4));
      expect(pick('내다보이다', 0).senseLessons, hasLength(4));
      expect(pick('내몰다', 0).senseLessons, hasLength(4));
      expect(pick('내젓다', 0).senseLessons, hasLength(4));
      expect(pick('낼모레', 0).senseLessons, hasLength(4));
      expect(pick('넘겨다보다', 0).senseLessons, hasLength(4));
      expect(pick('내어놓다', 0).senseLessons, hasLength(6));
      expect(pick('내지르다', 0).senseLessons, hasLength(6));
      expect(pick('날름거리다', 0).senseLessons, hasLength(3));
      expect(pick('내몰리다', 0).senseLessons, hasLength(3));
      expect(pick('내무', 1).senseLessons, hasLength(3));
      expect(pick('내뻗다', 0).senseLessons, hasLength(3));
      expect(pick('너덜너덜하다', 0).senseLessons, hasLength(3));
      expect(pick('넘나들다', 0).senseLessons, hasLength(3));
      expect(pick('노골적', 0).senseLessons, hasLength(2));
      expect(pick('내면적', 0).senseLessons[2].example, contains('내면적 구조'));
      expect(pick('노골적', 0).senseLessons[1].example, contains('노골적 표현'));
      for (final word in ['끄덕끄덕', '끄떡끄떡', '나풀나풀', '날름날름', '너울너울']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final lesson in pick('납작납작', 2).senseLessons) {
        expect(lesson.example, contains('‘납작납작’은'));
      }
      for (final word in ['나지막이', '남몰래', '너그러이', '너나없이', '넌지시']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('꿈자리', 0).exampleSentence, '아침의 꿈자리는 꿈에 나타난 일의 내용이었다.');
      expect(pick('나무집', 0).senseLessons.first.aside, contains('집'));
      expect(pick('나락', 2).senseLessons.first.aside, contains('절망'));
      expect(pick('낙방', 1).senseLessons.first.aside, contains('시험'));
      expect(pick('난타', 1).senseLessons.first.aside, contains('북'));
      expect(pick('내후년', 0).senseLessons.first.aside, contains('올해'));
      expect(pick('네온', 0).senseLessons.first.aside, contains('간판'));
      expect(pick('노다지', 1).senseLessons.first.aside, contains('이익'));
      expect(pick('녹', 1).senseLessons.first.aside, contains('쇠'));
      expect(pick('꿈자리', 0).senseLessons.first.aside, isNull);
      expect(pick('나주', 2).senseLessons.first.aside, isNull);
      expect(pick('남산', 2).senseLessons.first.aside, isNull);
      expect(pick('노송', 0).senseLessons.first.aside, isNull);
      expect(pick('내세', 1).senseLessons.first.aside, isNull);
      expect(pick('끈끈이', 0).senseLessons.first.aside, isNull);
      expect(pick('녹아내리다', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 녹아들다 through 대놓고 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(900).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '녹아들다|0');
      expect(keys.last, '대놓고|0');
      expect(middle[1050].word, '대담하다');
      expect(middle[1050].homonymNumber, 1);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(5984).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 41);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('논리적', 1).senseLessons, hasLength(6));
      expect(pick('대', 7).senseLessons, hasLength(7));
      expect(pick('단련되다', 0).senseLessons, hasLength(4));
      expect(pick('논제', 0).senseLessons, hasLength(3));
      expect(pick('다독거리다', 0).senseLessons, hasLength(3));
      expect(pick('다독이다', 0).senseLessons, hasLength(3));
      expect(pick('다소곳이', 0).senseLessons, hasLength(3));
      expect(pick('다이얼', 0).senseLessons, hasLength(3));
      expect(pick('단', 17).senseLessons, hasLength(3));
      expect(pick('단엽', 0).senseLessons, hasLength(3));
      expect(pick('답사', 3).senseLessons, hasLength(3));
      expect(pick('당', 4).senseLessons, hasLength(3));
      expect(pick('녹아들다', 0).senseLessons, hasLength(2));
      expect(pick('능률적', 0).senseLessons, hasLength(2));
      expect(pick('단기적', 0).senseLessons, hasLength(2));
      expect(pick('논리적', 1).senseLessons[3].example, contains('논리적 설명'));
      expect(pick('능률적', 0).senseLessons[1].example, contains('능률적 방법'));
      expect(pick('단기적', 0).senseLessons[1].example, contains('단기적 계획'));
      for (final word in ['뉘엿뉘엿', '달그락달그락', '대굴대굴']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final word in ['느닷없이', '다급히', '다소곳이', '단정히', '대견스레', '대놓고']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('녹아들다', 0).exampleSentence, '설탕이 녹아들다 보니 물에 스며들어 녹아 들어갔다.');
      expect(pick('녹조', 2).senseLessons.first.aside, contains('초록'));
      expect(pick('단', 17).senseLessons.first.aside, contains('모임'));
      expect(pick('단락', 1).senseLessons.first.aside, contains('문단'));
      expect(pick('단자', 5).senseLessons.first.aside, contains('선물'));
      expect(pick('단조', 4).senseLessons.first.aside, contains('단조롭'));
      expect(pick('달달하다', 0).senseLessons.first.aside, contains('달콤'));
      expect(pick('담', 7).senseLessons.first.aside, contains('담장'));
      expect(pick('답사', 3).senseLessons.first.aside, contains('현장'));
      expect(pick('당', 4).senseLessons.first.aside, contains('정당'));
      expect(pick('당산', 2).senseLessons.first.aside, contains('서울'));
      expect(pick('대', 7).senseLessons.first.aside, contains('대나무'));
      expect(pick('농고', 0).senseLessons.first.aside, isNull);
      expect(pick('니스', 2).senseLessons.first.aside, isNull);
      expect(pick('담', 9).senseLessons.first.aside, isNull);
      expect(pick('대', 2).senseLessons.first.aside, isNull);
      expect(pick('당', 11).senseLessons.first.aside, isNull);
      expect(pick('대놓고', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 대담하다 through 동성동본 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(1050).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '대담하다|1');
      expect(keys.last, '동성동본|0');
      expect(middle[1200].word, '동심');
      expect(middle[1200].homonymNumber, 2);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(6134).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 36);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('돋우다', 0).senseLessons, hasLength(6));
      expect(pick('더듬거리다', 0).senseLessons, hasLength(5));
      expect(pick('더듬더듬하다', 0).senseLessons, hasLength(5));
      expect(pick('도수', 2).senseLessons, hasLength(4));
      expect(pick('대타', 0).senseLessons, hasLength(3));
      expect(pick('덜렁덜렁', 0).senseLessons, hasLength(3));
      expect(pick('덧나다', 1).senseLessons, hasLength(3));
      expect(pick('덧없다', 0).senseLessons, hasLength(3));
      expect(pick('도학', 2).senseLessons, hasLength(3));
      expect(pick('돌아내리다', 0).senseLessons, hasLength(3));
      expect(pick('대대적', 0).senseLessons, hasLength(2));
      expect(pick('대대적', 0).senseLessons[1].example, contains('대대적 준비'));
      for (final word in ['댕그랑', '덜렁덜렁', '덜커덩', '덩더꿍']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final lesson in pick('덜컹덜컹', 2).senseLessons) {
        expect(lesson.example, contains('‘덜컹덜컹’은'));
      }
      for (final word in ['대번에', '덕지덕지']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('대담하다', 1).exampleSentence, '그 사람이 대담하다 보니 담력이 크고 용감했다.');
      expect(pick('대담하다', 1).senseLessons.first.aside, contains('이야기'));
      expect(pick('대령하다', 0).senseLessons.first.aside, contains('계급'));
      expect(pick('대비', 5).senseLessons.first.aside, contains('준비'));
      expect(pick('대비하다', 3).senseLessons.first.aside, contains('준비'));
      expect(pick('대차', 8).senseLessons.first.aside, contains('탈것'));
      expect(pick('대치되다', 1).senseLessons.first.aside, contains('맞서서'));
      expect(pick('대치하다', 3).senseLessons.first.aside, contains('맞서서'));
      expect(pick('도약하다', 1).senseLessons.first.aside, contains('단계'));
      expect(pick('도수', 2).senseLessons.first.aside, contains('안경'));
      expect(pick('도장', 12).senseLessons.first.aside, contains('찍'));
      expect(pick('동', 17).senseLessons.first.aside, contains('동네'));
      expect(pick('동경', 4).senseLessons.first.aside, contains('그리워'));
      expect(pick('동산', 4).senseLessons.first.aside, contains('작은 산'));
      expect(pick('대타', 0).senseLessons.first.aside, isNull);
      expect(pick('대학가', 0).senseLessons.first.aside, isNull);
      expect(pick('독방', 0).senseLessons.first.aside, isNull);
      expect(pick('덧없다', 0).senseLessons.first.aside, isNull);
      expect(pick('대치하다', 4).senseLessons.first.aside, isNull);
      expect(pick('도스', 2).senseLessons.first.aside, isNull);
      expect(pick('대조하다', 3).senseLessons.first.aside, isNull);
      expect(pick('동독', 1).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 동심 through 떳떳이 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(1200).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '동심|2');
    expect(keys.last, '떳떳이|0');
    expect(middle[1350].word, '떼죽음');
    expect(middle[1350].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(6284).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 51);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('들오다', 0).senseLessons, hasLength(6));
    expect(pick('들오다', 0).senseLessons.first.gloss, contains('밖에서 안으로'));
    expect(pick('든든히', 0).senseLessons, hasLength(5));
    expect(pick('들러붙다', 0).senseLessons, hasLength(5));
    expect(pick('동조', 3).senseLessons, hasLength(4));
    expect(pick('두드러지다', 0).senseLessons, hasLength(4));
    expect(pick('두루두루', 0).senseLessons, hasLength(4));
    expect(pick('들썩들썩하다', 0).senseLessons, hasLength(4));
    expect(pick('들어앉다', 0).senseLessons, hasLength(4));
    expect(pick('동요하다', 0).senseLessons, hasLength(3));
    expect(pick('되받다', 0).senseLessons, hasLength(3));
    expect(pick('디데이', 0).senseLessons, hasLength(3));
    expect(pick('동심', 2).senseLessons, hasLength(2));
    expect(pick('등받이', 0).senseLessons, hasLength(2));
    expect(pick('등받이', 0).senseLessons[1].gloss, contains('홑옷'));
    for (final word in [
      '두리둥실',
      '둥글둥글',
      '뒹굴뒹굴',
      '드르렁드르렁',
      '드문드문',
      '따끈따끈',
      '따끔따끔',
      '때굴때굴',
      '땡그랑',
      '떨렁떨렁',
    ]) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final lesson in pick('드르륵', 1).senseLessons) {
      expect(lesson.example, contains('‘드르륵’은'));
    }
    for (final word in ['두둑이', '두루두루', '드높이', '따끈히', '떡하니', '떳떳이']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
      }
    }
    expect(pick('듯싶다', 0).exampleSentence, contains('듯싶다'));
    expect(pick('듯싶다', 0).exampleSentence, isNot(contains('‘듯싶다’은')));
    expect(pick('동심', 2).exampleSentence, '두 친구의 동심은 마음을 같이하는 일이었다.');
    expect(pick('떳떳이', 0).exampleSentence, '그 사람이 떳떳이 말하다 보니 굽힐 것이 없이 당당했다.');
    expect(pick('동조', 3).senseLessons.first.aside, contains('가락'));
    expect(pick('동종', 3).senseLessons.first.aside, contains('종'));
    expect(pick('동체', 2).senseLessons.first.aside, contains('중심'));
    expect(pick('동티', 0).senseLessons.first.aside, contains('땅'));
    expect(pick('되새기다', 2).senseLessons.first.aside, contains('새기'));
    expect(pick('두레', 3).senseLessons.first.aside, contains('농'));
    expect(pick('두피', 2).senseLessons.first.aside, contains('살갗'));
    expect(pick('뒤쳐지다', 0).senseLessons.first.aside, contains('뒤집'));
    expect(pick('들리다', 1).senseLessons.first.aside, contains('병'));
    expect(pick('들이치다', 2).senseLessons.first.aside, contains('햇빛'));
    expect(pick('디데이', 0).senseLessons.first.aside, contains('공격'));
    expect(pick('동심', 2).senseLessons.first.aside, isNull);
    expect(pick('들오다', 0).senseLessons.first.aside, isNull);
    expect(pick('등받이', 0).senseLessons.first.aside, isNull);
    expect(pick('땅볼', 2).senseLessons.first.aside, isNull);
    expect(pick('동업자', 0).senseLessons.first.aside, isNull);
  });

  test('middle3 words from 떼죽음 through 머위 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(1350).take(150).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(150));
    expect(keys.first, '떼죽음|0');
    expect(keys.last, '머위|0');
    expect(middle[1500].word, '먹잇감');
    expect(middle[1500].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(6434).take(150).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 59);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('뜨끔뜨끔하다', 0).senseLessons, hasLength(6));
    expect(pick('뜨끔뜨끔하다', 0).senseLessons.first.gloss, contains('뜨거운 느낌'));
    expect(pick('루프', 0).senseLessons, hasLength(5));
    expect(pick('말짱하다', 1).senseLessons, hasLength(5));
    expect(pick('만만찮다', 0).senseLessons, hasLength(4));
    expect(pick('맞물리다', 0).senseLessons, hasLength(4));
    expect(pick('머루', 0).senseLessons, hasLength(4));
    expect(pick('똥그라미', 0).senseLessons, hasLength(3));
    expect(pick('뜯기다', 2).senseLessons, hasLength(3));
    expect(pick('막막하다', 1).senseLessons, hasLength(3));
    expect(pick('말세', 3).senseLessons, hasLength(3));
    expect(pick('매개', 3).senseLessons, hasLength(3));
    expect(pick('머릿수건', 0).senseLessons, hasLength(3));
    for (final word in ['똥글똥글', '뜨끈뜨끈', '띄엄띄엄', '만지작만지작', '말똥말똥']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final word in ['뜨듯이', '뜬금없이', '띵까띵까', '맹세코']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
      }
    }
    for (final lesson in pick('맥없이', 1).senseLessons) {
      expect(lesson.example, isNot(contains('‘맥없이’은')));
    }
    for (final word in ['뛰뛰빵빵', '매시간']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
      }
    }
    expect(pick('떼죽음', 0).exampleSentence, '그 마을의 떼죽음은 한꺼번에 모조리 죽는 일이었다.');
    expect(pick('머위', 0).exampleSentence, '밭의 머위는 잎이 심장 모양인 여러해살이풀이었다.');
    expect(pick('머리칼', 0).senseLessons.first.gloss, contains('머리에 난 털'));
    expect(pick('뜨개질', 2).senseLessons.first.aside, contains('마음'));
    expect(pick('루프', 0).senseLessons.first.aside, contains('피임'));
    expect(pick('막막하다', 1).senseLessons.first.aside, contains('고요'));
    expect(pick('만', 9).senseLessons.first.aside, contains('바다'));
    expect(pick('만물상', 2).senseLessons.first.aside, contains('장사'));
    expect(pick('말', 6).senseLessons.first.aside, contains('윷'));
    expect(pick('말머리', 0).senseLessons.first.aside, contains('첫마디'));
    expect(pick('말주머니', 0).senseLessons.first.aside, contains('말'));
    expect(pick('맛', 2).senseLessons.first.aside, contains('조개'));
    expect(pick('매장되다', 1).senseLessons.first.aside, contains('묻'));
    expect(pick('매진하다', 3).senseLessons.first.aside, contains('힘'));
    expect(pick('떼죽음', 0).senseLessons.first.aside, isNull);
    expect(pick('머위', 0).senseLessons.first.aside, isNull);
    expect(pick('머리칼', 0).senseLessons.first.aside, isNull);
    expect(pick('막사', 2).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 먹잇감 through 무의식중 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(1500).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '먹잇감|0');
      expect(keys.last, '무의식중|0');
      expect(middle[1650].word, '무자비하다');
      expect(middle[1650].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(6584).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 49);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('멀쩡히', 0).senseLessons, hasLength(5));
      expect(pick('멀쩡히', 0).senseLessons.first.gloss, contains('온전한 상태'));
      expect(pick('모락모락', 0).senseLessons, hasLength(4));
      expect(pick('목각', 1).senseLessons, hasLength(4));
      expect(pick('멀겋다', 1).senseLessons, hasLength(3));
      expect(pick('멜빵', 0).senseLessons, hasLength(3));
      expect(pick('명암', 1).senseLessons, hasLength(3));
      expect(pick('모란', 1).senseLessons, hasLength(3));
      expect(pick('모어', 1).senseLessons, hasLength(3));
      expect(pick('목', 9).senseLessons, hasLength(3));
      expect(pick('목단', 3).senseLessons, hasLength(3));
      expect(pick('몰아세우다', 0).senseLessons, hasLength(3));
      expect(pick('몽롱하다', 0).senseLessons, hasLength(3));
      expect(pick('묘수', 1).senseLessons, hasLength(3));
      expect(pick('무난히', 0).senseLessons, hasLength(3));
      expect(pick('무도', 3).senseLessons, hasLength(3));
      for (final word in ['모락모락', '목청껏', '몰랑몰랑']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final word in [
        '멀거니',
        '멀쩡히',
        '멋없이',
        '멍청히',
        '모름지기',
        '몰래몰래',
        '무난히',
        '무심히',
      ]) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('먹잇감', 0).exampleSentence, '들판의 먹잇감은 짐승의 먹이가 되는 것이었다.');
      expect(pick('무의식중', 0).exampleSentence, '그 실수의 무의식중은 자기도 모르는 사이였다.');
      expect(pick('모락모락', 0).senseLessons.first.aside, contains('연기'));
      expect(pick('메시아', 1).senseLessons.first.aside, contains('예수'));
      expect(pick('면', 4).senseLessons.first.aside, contains('국수'));
      expect(pick('모의', 5).senseLessons.first.aside, contains('모의고사'));
      expect(pick('모함', 1).senseLessons.first.aside, contains('군함'));
      expect(pick('목', 9).senseLessons.first.aside, contains('예산'));
      expect(pick('몽골', 0).senseLessons.first.aside, contains('지역'));
      expect(pick('몽롱하다', 0).senseLessons.first.aside, contains('달빛'));
      expect(pick('무고하다', 3).senseLessons.first.aside, contains('까닭'));
      expect(pick('무료하다', 0).senseLessons.first.aside, contains('심심'));
      expect(pick('무용하다', 2).senseLessons.first.aside, contains('춤'));
      expect(pick('먹잇감', 0).senseLessons.first.aside, isNull);
      expect(pick('무의식중', 0).senseLessons.first.aside, isNull);
      expect(pick('메스', 1).senseLessons.first.aside, isNull);
      expect(pick('무도', 3).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 무자비하다 through 반짇고리 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(1650).take(150).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(150));
      expect(keys.first, '무자비하다|0');
      expect(keys.last, '반짇고리|0');
      expect(middle[1800].word, '반질반질하다');
      expect(middle[1800].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(6734).take(150).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 50);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('바짝바짝', 0).senseLessons, hasLength(7));
      expect(pick('반반하다', 1).senseLessons, hasLength(6));
      expect(pick('무조건적', 0).senseLessons, hasLength(4));
      expect(pick('문화적', 0).senseLessons, hasLength(4));
      expect(pick('미끈하다', 0).senseLessons, hasLength(4));
      expect(pick('미개하다', 0).senseLessons, hasLength(3));
      expect(pick('미결', 0).senseLessons, hasLength(3));
      expect(pick('미어지다', 0).senseLessons, hasLength(3));
      expect(pick('바깥세상', 0).senseLessons, hasLength(3));
      expect(pick('바지저고리', 0).senseLessons, hasLength(3));
      expect(pick('밋밋하다', 0).senseLessons, hasLength(3));
      for (final word in ['물렁물렁', '미끈미끈', '미주알고주알', '바짝바짝']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final lesson in pick('반들반들', 1).senseLessons) {
        expect(lesson.example, contains('‘반들반들’은'));
      }
      for (final word in ['무턱대고', '무한히']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(
        pick('무자비하다', 0).exampleSentence,
        '그 처벌이 무자비하다 보니 인정이 없이 차갑고 모질었다.',
      );
      expect(pick('반짇고리', 0).exampleSentence, '바느질상의 반짇고리는 바느질 도구를 담는 그릇이었다.');
      expect(pick('물오르다', 0).senseLessons.first.aside, contains('나무'));
      expect(pick('미개하다', 0).senseLessons.first.aside, contains('꽃'));
      expect(pick('미숙하다', 0).senseLessons.first.aside, contains('열매'));
      expect(pick('미어지다', 0).senseLessons.first.aside, contains('가죽'));
      expect(pick('밋밋하다', 0).senseLessons.first.aside, contains('곧'));
      expect(pick('박', 9).senseLessons.first.aside, contains('국악기'));
      expect(pick('반발하다', 0).senseLessons.first.aside, contains('탄력'));
      expect(pick('반반하다', 1).senseLessons.first.aside, contains('반듯'));
      expect(pick('반영되다', 0).senseLessons.first.aside, contains('빛'));
      expect(pick('무자비하다', 0).senseLessons.first.aside, isNull);
      expect(pick('반짇고리', 0).senseLessons.first.aside, isNull);
      expect(pick('미대', 3).senseLessons.first.aside, isNull);
      expect(pick('바랑', 0).senseLessons.first.aside, isNull);
    },
  );

  test(
    'middle3 words from 반질반질하다 through 복용하다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(1800).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '반질반질하다|0');
      expect(keys.last, '복용하다|1');
      expect(middle[2000].word, '복자');
      expect(middle[2000].homonymNumber, 5);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(6884).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 56);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('보살', 1).senseLessons, hasLength(6));
      expect(pick('벌떡벌떡', 0).senseLessons, hasLength(5));
      expect(pick('범하다', 0).senseLessons, hasLength(5));
      expect(pick('벗어지다', 0).senseLessons, hasLength(5));
      expect(pick('받아넘기다', 0).senseLessons, hasLength(4));
      expect(pick('번번히', 0).senseLessons, hasLength(4));
      expect(pick('병', 2).senseLessons, hasLength(4));
      expect(pick('반질반질하다', 0).senseLessons, hasLength(3));
      expect(pick('반향', 1).senseLessons, hasLength(3));
      expect(pick('번거롭다', 0).senseLessons, hasLength(3));
      expect(pick('번성하다', 0).senseLessons, hasLength(3));
      expect(pick('범람하다', 0).senseLessons, hasLength(3));
      expect(pick('변변찮다', 0).senseLessons, hasLength(3));
      expect(pick('변상하다', 0).senseLessons, hasLength(3));
      expect(pick('변지', 3).senseLessons, hasLength(3));
      expect(pick('보드득', 0).senseLessons, hasLength(3));
      expect(pick('보좌', 3).senseLessons, hasLength(3));
      expect(pick('복식', 4).senseLessons, hasLength(3));
      expect(pick('보편적', 0).senseLessons, hasLength(2));
      for (final word in [
        '발긋발긋',
        '밤새껏',
        '버럭버럭',
        '벌떡벌떡',
        '벌러덩',
        '벙글벙글',
        '보드득',
      ]) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final lesson in pick('밤낮없이', 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘밤낮없이’은')));
      }
      for (final lesson in pick('방긋이', 1).senseLessons) {
        expect(lesson.example, isNot(contains('‘방긋이’은')));
      }
      for (final lesson in pick('번번히', 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘번번히’은')));
      }
      for (final lesson in pick('방울방울', 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘방울방울’은')));
      }
      expect(
        pick('반질반질하다', 0).exampleSentence,
        '그 사람이 반질반질하다 보니 맡은 일을 미루며 게을렀다.',
      );
      expect(pick('복용하다', 1).exampleSentence, '그 사람이 복용하다 보니 약을 먹었다.');
      expect(pick('반질반질하다', 0).senseLessons.first.aside, contains('매끄러'));
      expect(pick('반향', 1).senseLessons.first.aside, contains('소리'));
      expect(pick('발로', 1).senseLessons.first.aside, contains('결과'));
      expect(pick('발전상', 0).senseLessons.first.aside, contains('기리는 상'));
      expect(pick('발열', 0).senseLessons.first.aside, contains('체온'));
      expect(pick('발진', 3).senseLessons.first.aside, contains('출발'));
      expect(pick('방', 15).senseLessons.first.aside, contains('칸'));
      expect(pick('배출하다', 1).senseLessons.first.aside, contains('길러'));
      expect(pick('배포되다', 0).senseLessons.first.aside, contains('마음'));
      expect(pick('번번히', 0).senseLessons.first.aside, contains('매번'));
      expect(pick('번복하다', 0).senseLessons.first.aside, contains('되돌리'));
      expect(pick('병', 2).senseLessons.first.aside, contains('그릇'));
      expect(pick('보좌', 3).senseLessons.first.aside, contains('돕는'));
      expect(pick('복', 1).senseLessons.first.aside, contains('운'));
      expect(pick('복', 6).senseLessons.first.aside, contains('운'));
      expect(pick('복리', 2).senseLessons.first.aside, contains('혜택'));
      expect(pick('복병', 1).senseLessons.first.aside, contains('경쟁'));
      expect(pick('복사', 11).senseLessons.first.aside, contains('문서'));
      expect(pick('복식', 4).senseLessons.first.aside, contains('시합'));
      expect(pick('반칙하다', 0).senseLessons.first.aside, isNull);
      expect(pick('방긋이', 1).senseLessons.first.aside, isNull);
      expect(pick('방목', 1).senseLessons.first.aside, isNull);
      expect(pick('방콕', 0).senseLessons.first.aside, isNull);
      expect(pick('배치되다', 2).senseLessons.first.aside, isNull);
      expect(pick('백지장', 0).senseLessons.first.aside, isNull);
      expect(pick('번들거리다', 1).senseLessons.first.aside, isNull);
      expect(pick('번영하다', 0).senseLessons.first.aside, isNull);
      expect(pick('변역', 3).senseLessons.first.aside, isNull);
      expect(pick('보어', 1).senseLessons.first.aside, isNull);
      expect(pick('복용하다', 1).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 복자 through 빚어내다 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(2000).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '복자|5');
    expect(keys.last, '빚어내다|0');
    expect(middle[2200].word, '빚어지다');
    expect(middle[2200].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(7084).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 58);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('부드러이', 0).senseLessons, hasLength(5));
    expect(pick('본질', 2).senseLessons, hasLength(4));
    expect(pick('부', 13).senseLessons, hasLength(4));
    expect(pick('부글거리다', 0).senseLessons, hasLength(4));
    expect(pick('부정적', 0).senseLessons, hasLength(4));
    expect(pick('불가사의', 0).senseLessons, hasLength(4));
    expect(pick('불쑥불쑥', 0).senseLessons, hasLength(4));
    expect(pick('비트', 2).senseLessons, hasLength(4));
    expect(pick('비틀어지다', 0).senseLessons, hasLength(4));
    expect(pick('빚어내다', 0).senseLessons, hasLength(4));
    expect(pick('분간하다', 0).senseLessons, hasLength(3));
    expect(pick('분분하다', 3).senseLessons, hasLength(3));
    expect(pick('불끈불끈', 0).senseLessons, hasLength(3));
    expect(pick('불타오르다', 0).senseLessons, hasLength(3));
    expect(pick('비틀리다', 0).senseLessons, hasLength(3));
    expect(pick('빗변', 0).senseLessons, hasLength(3));
    expect(pick('본질적', 0).senseLessons, hasLength(2));
    expect(pick('분주하다', 5).senseLessons, hasLength(2));
    for (final word in ['부릉부릉', '불끈불끈', '불쑥불쑥', '불현듯', '비슬비슬']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final word in [
      '볼품없이',
      '부끄러이',
      '부단히',
      '부드러이',
      '부득이',
      '부리나케',
      '부질없이',
      '분주히',
      '불안스레',
      '빈번히',
      '빙그르르',
      '빙긋이',
    ]) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
      }
    }
    expect(pick('복자', 5).exampleSentence, '마을의 복자는 살림이 넉넉한 사람이었다.');
    expect(pick('빚어내다', 0).exampleSentence, '그 사람이 흙을 빚어내다 보니 어떤 형태를 만들어 냈다.');
    expect(pick('부도', 2).senseLessons.first.aside, contains('지도'));
    expect(pick('부사', 3).senseLessons.first.aside, contains('품사'));
    expect(pick('부유하다', 1).senseLessons.first.aside, contains('넉넉'));
    expect(pick('부조', 4).senseLessons.first.aside, contains('돈'));
    expect(pick('부화하다', 1).senseLessons.first.aside, contains('알'));
    expect(pick('분하다', 1).senseLessons.first.aside, contains('화난'));
    expect(pick('불가사리', 1).senseLessons.first.aside, contains('바다'));
    expect(pick('불변하다', 1).senseLessons.first.aside, contains('바뀌지'));
    expect(pick('불우하다', 1).senseLessons.first.aside, contains('형편'));
    expect(pick('부여', 3).senseLessons.first.aside, contains('옛 나라'));
    expect(pick('비방', 3).senseLessons.first.aside, contains('헐뜯'));
    expect(pick('비상', 3).senseLessons.first.aside, contains('급한'));
    expect(pick('비장', 6).senseLessons.first.aside, contains('씩씩'));
    expect(pick('비트', 2).senseLessons.first.aside, contains('채소'));
    expect(pick('빈', 6).senseLessons.first.aside, contains('비어'));
    expect(pick('부사', 7).senseLessons.first.aside, isNull);
    expect(pick('북돋다', 0).senseLessons.first.aside, isNull);
    expect(pick('불변하다', 2).senseLessons.first.aside, isNull);
    expect(pick('부여', 1).senseLessons.first.aside, isNull);
    expect(pick('비장하다', 3).senseLessons.first.aside, isNull);
    expect(pick('빚어내다', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 빚어지다 through 생지옥 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(2200).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '빚어지다|0');
      expect(keys.last, '생지옥|0');
      expect(middle[2400].word, '생채기');
      expect(middle[2400].homonymNumber, 0);
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(7284).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 58);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('빡빡하다', 0).senseLessons, hasLength(6));
      expect(pick('뻗치다', 0).senseLessons, hasLength(5));
      expect(pick('사각거리다', 0).senseLessons, hasLength(5));
      expect(pick('빚어지다', 0).senseLessons, hasLength(4));
      expect(pick('사무적', 0).senseLessons, hasLength(4));
      expect(pick('사역', 6).senseLessons, hasLength(4));
      expect(pick('삼경', 7).senseLessons, hasLength(4));
      expect(pick('상', 8).senseLessons, hasLength(4));
      expect(pick('상', 22).senseLessons, hasLength(4));
      expect(pick('상큼하다', 1).senseLessons, hasLength(4));
      expect(pick('생리적', 0).senseLessons, hasLength(4));
      expect(pick('생산적', 0).senseLessons, hasLength(4));
      expect(pick('생생히', 0).senseLessons, hasLength(4));
      expect(pick('빠끔히', 0).senseLessons, hasLength(3));
      expect(pick('빵빵거리다', 0).senseLessons, hasLength(3));
      expect(pick('사면', 4).senseLessons, hasLength(3));
      expect(pick('사직', 2).senseLessons, hasLength(3));
      expect(pick('살랑거리다', 1).senseLessons, hasLength(3));
      expect(pick('상기', 1).senseLessons, hasLength(3));
      expect(pick('상기', 17).senseLessons, hasLength(3));
      expect(pick('샅', 0).senseLessons, hasLength(3));
      expect(pick('삭막하다', 0).senseLessons, hasLength(2));
      expect(pick('사교적', 0).senseLessons, hasLength(2));
      for (final word in ['빨랑빨랑', '빵긋빵긋', '살짝궁', '새콤새콤']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final lesson in pick('새근새근', 1).senseLessons) {
        expect(lesson.example, contains('‘새근새근’은'));
      }
      for (final word in [
        '빠끔히',
        '빠듯이',
        '뾰족이',
        '살그머니',
        '살래살래',
        '새삼스레',
        '색색이',
        '생생히',
      ]) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      for (final lesson in pick('사뿐히', 2).senseLessons) {
        expect(lesson.example, isNot(contains('‘사뿐히’은')));
      }
      for (final lesson in pick('빽빽이', 1).senseLessons) {
        expect(lesson.example, isNot(contains('‘빽빽이’은')));
      }
      expect(pick('빚어지다', 0).exampleSentence, '흙이 빚어지다 보니 어떤 형태가 만들어졌다.');
      expect(
        pick('생지옥', 0).exampleSentence,
        '그 곳의 생지옥은 살아서 겪는 아주 괴롭고 힘든 상태였다.',
      );
      expect(pick('빵빵거리다', 0).senseLessons.first.aside, contains('경적'));
      expect(pick('뺑소니', 0).senseLessons.first.aside, contains('사고'));
      expect(pick('뿌리내리다', 0).senseLessons.first.aside, contains('뿌리'));
      expect(pick('사과하다', 1).senseLessons.first.aside, contains('용서'));
      expect(pick('사면', 4).senseLessons.first.aside, contains('기울어진'));
      expect(pick('사방', 4).senseLessons.first.aside, contains('떠내려가'));
      expect(pick('사역', 6).senseLessons.first.aside, contains('부려'));
      expect(pick('사직', 2).senseLessons.first.aside, contains('조정'));
      expect(pick('사학', 1).senseLessons.first.aside, contains('사립'));
      expect(pick('산', 7).senseLessons.first.aside, contains('신맛'));
      expect(pick('산통', 2).senseLessons.first.aside, contains('해산'));
      expect(pick('삼', 9).senseLessons.first.aside, contains('인삼'));
      expect(pick('상', 8).senseLessons.first.aside, contains('됨됨이'));
      expect(pick('상', 22).senseLessons.first.aside, contains('형체'));
      expect(pick('상고', 1).senseLessons.first.aside, contains('옛날'));
      expect(pick('상고', 3).senseLessons.first.aside, contains('윗사람'));
      expect(pick('상기', 1).senseLessons.first.aside, contains('붉어'));
      expect(pick('상기', 17).senseLessons.first.aside, contains('지난 일'));
      expect(pick('상제', 1).senseLessons.first.aside, contains('절대자'));
      expect(pick('상큼하다', 1).senseLessons.first.aside, contains('시원'));
      expect(pick('새', 4).senseLessons.first.aside, contains('볏과'));
      expect(pick('사면', 5).senseLessons.first.aside, isNull);
      expect(pick('사악하다', 1).senseLessons.first.aside, isNull);
      expect(pick('사약', 6).senseLessons.first.aside, isNull);
      expect(pick('사화', 1).senseLessons.first.aside, isNull);
      expect(pick('상고', 8).senseLessons.first.aside, isNull);
      expect(pick('색안경', 0).senseLessons.first.aside, isNull);
      expect(pick('사감', 4).senseLessons.first.aside, isNull);
      expect(pick('생지옥', 0).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 생채기 through 수리 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(2400).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '생채기|0');
    expect(keys.last, '수리|2');
    expect(middle[2600].word, '수리공');
    expect(middle[2600].homonymNumber, 0);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(7484).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 40);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('서기', 4).senseLessons, hasLength(4));
    expect(pick('성숙되다', 0).senseLessons, hasLength(4));
    expect(pick('손상되다', 0).senseLessons, hasLength(4));
    expect(pick('성글다', 0).senseLessons, hasLength(3));
    expect(pick('성나다', 0).senseLessons, hasLength(3));
    expect(pick('소복소복', 0).senseLessons, hasLength(3));
    expect(pick('소복하다', 1).senseLessons, hasLength(3));
    expect(pick('소용돌이치다', 0).senseLessons, hasLength(3));
    expect(pick('소학', 1).senseLessons, hasLength(3));
    expect(pick('손아귀', 0).senseLessons, hasLength(3));
    expect(pick('성내다', 0).senseLessons, hasLength(2));
    expect(pick('소극적', 0).senseLessons, hasLength(2));
    for (final word in ['설렁설렁', '성심껏', '소신껏', '속닥속닥', '송골송골']) {
      for (final lesson in pick(word, word == '설렁설렁' ? 2 : 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final word in ['소록소록', '소복소복', '송알송알']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final word in ['서슴없이', '선명히', '섣불리', '성대히']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    expect(pick('생채기', 0).exampleSentence, '팔의 생채기는 손톱에 긁혀 생긴 작은 상처였다.');
    expect(pick('수리', 2).exampleSentence, '하늘의 수리는 독수리와 참수리를 통틀어 이르는 말이었다.');
    expect(pick('샤프', 3).senseLessons.first.aside, contains('기호'));
    expect(pick('서기', 4).senseLessons.first.aside, contains('기록'));
    expect(pick('선하다', 4).senseLessons.first.aside, contains('도덕'));
    expect(pick('설계하다', 2).senseLessons.first.aside, contains('계획'));
    expect(pick('성취하다', 1).senseLessons.first.aside, contains('아내'));
    expect(pick('성하다', 1).senseLessons.first.aside, contains('멀쩡'));
    expect(pick('소수', 4).senseLessons.first.aside, contains('자리'));
    expect(pick('소수', 15).senseLessons.first.aside, contains('자연수'));
    expect(pick('소장', 3).senseLessons.first.aside, contains('창자'));
    expect(pick('속', 5).senseLessons.first.aside, contains('관원'));
    expect(pick('속보', 1).senseLessons.first.aside, contains('걸음'));
    expect(pick('송도', 3).senseLessons.first.aside, contains('고려'));
    expect(pick('송악', 2).senseLessons.first.aside, contains('산 이름'));
    expect(pick('송학', 1).senseLessons.first.aside, contains('유교'));
    expect(pick('수', 6).senseLessons.first.aside, contains('오행'));
    expect(pick('수', 11).senseLessons.first.aside, contains('다섯'));
    expect(pick('수구', 5).senseLessons.first.aside, contains('수영'));
    expect(pick('수도', 10).senseLessons.first.aside, contains('도를 닦'));
    expect(pick('수리', 2).senseLessons.first.aside, contains('독수리'));
    expect(pick('셀', 1).senseLessons.first.aside, contains('기억'));
    expect(pick('서구', 2).senseLessons.first.aside, isNull);
    expect(pick('선하다', 1).senseLessons.first.aside, isNull);
    expect(pick('소련', 2).senseLessons.first.aside, isNull);
    expect(pick('소학', 1).senseLessons.first.aside, isNull);
    expect(pick('속초', 1).senseLessons.first.aside, isNull);
    expect(pick('수두', 1).senseLessons.first.aside, isNull);
  });

  test('middle3 words from 수리공 through 심방 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(2600).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '수리공|0');
    expect(keys.last, '심방|1');
    expect(middle[2800].word, '심상');
    expect(middle[2800].homonymNumber, 4);
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(7684).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 46);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('시원히', 0).senseLessons, hasLength(7));
    expect(pick('슬쩍슬쩍', 0).senseLessons, hasLength(5));
    expect(pick('수북하다', 0).senseLessons, hasLength(3));
    expect(pick('수습되다', 0).senseLessons, hasLength(3));
    expect(pick('수습하다', 1).senseLessons, hasLength(3));
    expect(pick('수차', 1).senseLessons, hasLength(3));
    expect(pick('순결하다', 0).senseLessons, hasLength(3));
    expect(pick('순탄하다', 1).senseLessons, hasLength(3));
    expect(pick('스산하다', 0).senseLessons, hasLength(3));
    expect(pick('시종', 1).senseLessons, hasLength(3));
    expect(pick('실존', 0).senseLessons, hasLength(3));
    expect(pick('순차적', 0).senseLessons, hasLength(2));
    expect(pick('수용하다', 5).senseLessons, hasLength(2));
    for (final word in ['슬쩍슬쩍', '시끌벅적', '시들시들']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final word in ['수상히', '숨김없이', '쉽사리', '시급히', '시나브로', '시원히', '실없이']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    expect(pick('수리공', 0).exampleSentence, '그 수리공은 고장 난 것을 고치는 기능공이었다.');
    expect(pick('심방', 1).exampleSentence, '그 심방은 심장의 위쪽에 있는 방이었다.');
    expect(pick('수리하다', 1).senseLessons.first.aside, contains('서류'));
    expect(pick('수비하다', 1).senseLessons.first.aside, contains('잡물'));
    expect(pick('수소', 3).senseLessons.first.aside, contains('기체'));
    expect(pick('수지', 10).senseLessons.first.aside, contains('끈끈'));
    expect(pick('수차', 1).senseLessons.first.aside, contains('곡식'));
    expect(pick('수포', 2).senseLessons.first.aside, contains('물집'));
    expect(pick('숙성되다', 0).senseLessons.first.aside, contains('충분히'));
    expect(pick('수용하다', 3).senseLessons.first.aside, contains('모아'));
    expect(pick('수입하다', 1).senseLessons.first.aside, contains('거두어'));
    expect(pick('승인하다', 1).senseLessons.first.aside, contains('끌어올'));
    expect(pick('스카우트', 0).senseLessons.first.aside, contains('인재'));
    expect(pick('시공', 2).senseLessons.first.aside, contains('시간과 공간'));
    expect(pick('시종', 1).senseLessons.first.aside, contains('옥당'));
    expect(pick('시위하다', 2).senseLessons.first.aside, contains('기세'));
    expect(pick('신시', 4).senseLessons.first.aside, contains('환웅'));
    expect(pick('신약', 7).senseLessons.first.aside, contains('약속'));
    expect(pick('신장되다', 2).senseLessons.first.aside, contains('권리'));
    expect(pick('신장하다', 2).senseLessons.first.aside, contains('권리'));
    expect(pick('심방', 1).senseLessons.first.aside, contains('위쪽'));
    expect(pick('수비하다', 2).senseLessons.first.aside, isNull);
    expect(pick('수용하다', 5).senseLessons.first.aside, isNull);
    expect(pick('신기하다', 4).senseLessons.first.aside, isNull);
    expect(pick('실직하다', 2).senseLessons.first.aside, isNull);
  });

  test('middle3 words from 심상 through 어슴푸레 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(2800).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '심상|4');
    expect(keys.last, '어슴푸레|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(7884).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 60);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('얘기되다', 0).senseLessons, hasLength(6));
    expect(pick('어렴풋하다', 0).senseLessons, hasLength(5));
    expect(pick('아득하다', 0).senseLessons, hasLength(4));
    expect(pick('아득히', 0).senseLessons, hasLength(4));
    expect(pick('알토', 0).senseLessons, hasLength(4));
    expect(pick('앞서가다', 0).senseLessons, hasLength(4));
    expect(pick('야인', 0).senseLessons, hasLength(4));
    expect(pick('양인', 1).senseLessons, hasLength(4));
    expect(pick('어그러지다', 0).senseLessons, hasLength(4));
    expect(pick('아른거리다', 0).senseLessons, hasLength(3));
    expect(pick('아른아른', 0).senseLessons, hasLength(3));
    expect(pick('아삭아삭', 0).senseLessons, hasLength(3));
    expect(pick('안치', 1).senseLessons, hasLength(3));
    expect(pick('암시', 1).senseLessons, hasLength(3));
    expect(pick('야물다', 0).senseLessons, hasLength(3));
    expect(pick('양성하다', 1).senseLessons, hasLength(3));
    expect(pick('어른거리다', 0).senseLessons, hasLength(3));
    expect(pick('어린것', 0).senseLessons, hasLength(3));
    expect(pick('어슴푸레', 0).senseLessons, hasLength(3));
    expect(pick('심상', 4).senseLessons, hasLength(2));
    for (final word in [
      '싱글싱글',
      '싱긋싱긋',
      '쓱싹쓱싹',
      '아른아른',
      '아삭아삭',
      '아작아작',
      '알뜰살뜰',
      '알콩달콩',
    ]) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final lesson in pick('어기적어기적', 1).senseLessons) {
      expect(lesson.example, contains('‘어기적어기적’은'));
      expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
    }
    for (final lesson in pick('아멘', 2).senseLessons) {
      expect(lesson.example, contains('‘아멘’은'));
    }
    for (final word in ['싱긋이', '아득히', '애지중지', '어슴푸레']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    expect(pick('심상', 4).exampleSentence, '그 심상은 마음속에 다시 떠오른 형상이었다.');
    expect(pick('어슴푸레', 0).exampleSentence, '새벽이 어슴푸레 밝아 희미했다.');
    expect(pick('심상', 4).senseLessons.first.aside, contains('심상치'));
    expect(pick('썩이다', 0).senseLessons.first.aside, contains('음식'));
    expect(pick('아담', 3).senseLessons.first.aside, contains('단정'));
    expect(pick('아크', 0).senseLessons.first.aside, contains('아치'));
    expect(pick('악장', 4).senseLessons.first.aside, contains('궁중'));
    expect(pick('안타', 1).senseLessons.first.aside, contains('안타까'));
    expect(pick('양', 4).senseLessons.first.aside, contains('짐승'));
    expect(pick('양란', 2).senseLessons.first.aside, contains('임진'));
    expect(pick('양식하다', 0).senseLessons.first.aside, contains('서양'));
    expect(pick('얘기되다', 0).senseLessons.first.aside, contains('일리'));
    expect(pick('어미', 6).senseLessons.first.aside, contains('엄마'));
    expect(pick('쌀가루', 0).senseLessons.first.aside, isNull);
    expect(pick('안약', 0).senseLessons.first.aside, isNull);
    expect(pick('애호박', 0).senseLessons.first.aside, isNull);
    expect(pick('어물전', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 어슴푸레하다 through 오색구름 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(3000).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '어슴푸레하다|0');
      expect(keys.last, '오색구름|0');
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(8084).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 64);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('어지러이', 0).senseLessons, hasLength(4));
      expect(pick('엉기다', 1).senseLessons, hasLength(4));
      expect(pick('엿보이다', 0).senseLessons, hasLength(4));
      expect(pick('오물오물', 2).senseLessons, hasLength(4));
      expect(pick('연', 12).senseLessons, hasLength(4));
      expect(pick('어슴푸레하다', 0).senseLessons, hasLength(3));
      expect(pick('에러', 2).senseLessons, hasLength(3));
      expect(pick('역', 6).senseLessons, hasLength(3));
      expect(pick('염기', 6).senseLessons, hasLength(3));
      expect(pick('염초', 2).senseLessons, hasLength(3));
      expect(pick('오그라들다', 0).senseLessons, hasLength(3));
      expect(pick('오그리다', 0).senseLessons, hasLength(3));
      for (final word in [
        '어영부영',
        '얼룩얼룩',
        '엉거주춤',
        '엎치락뒤치락',
        '오도독오도독',
        '오목오목',
        '오물오물',
        '오밀조밀',
      ]) {
        for (final lesson in pick(word, word == '오물오물' ? 2 : 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
          expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
        }
      }
      for (final word in ['어이없이', '어지러이', '여름내', '연거푸', '영락없이', '예컨대']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
          expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
        }
      }
      for (final lesson in pick('엄연히', 1).senseLessons) {
        expect(lesson.example, isNot(contains('‘엄연히’은')));
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
      }
      for (final lesson in pick('에구머니', 0).senseLessons) {
        expect(lesson.example, contains('‘에구머니’은'));
        expect(lesson.gloss.endsWith('모양입니다.'), isFalse);
      }
      expect(pick('어슴푸레하다', 0).exampleSentence, '새벽빛이 어슴푸레하다 보니 어둑하고 희미했다.');
      expect(pick('오색구름', 0).exampleSentence, '그 오색구름은 여러 가지 빛깔로 빛나는 구름이었다.');
      expect(pick('여주', 3).senseLessons.first.aside, contains('열매'));
      expect(pick('여진', 4).senseLessons.first.aside, contains('여진족'));
      expect(pick('역', 6).senseLessons.first.aside, contains('기차'));
      expect(pick('연소하다', 1).senseLessons.first.aside, contains('불'));
      expect(pick('염소', 2).senseLessons.first.aside, contains('짐승'));
      expect(pick('영', 21).senseLessons.first.aside, contains('영국'));
      expect(pick('영지', 4).senseLessons.first.aside, contains('버섯'));
      expect(pick('연습하다', 1).senseLessons.first.aside, contains('되풀이'));
      expect(pick('언덕배기', 0).senseLessons.first.aside, isNull);
      expect(pick('여객선', 0).senseLessons.first.aside, isNull);
      expect(pick('연구자', 0).senseLessons.first.aside, isNull);
      expect(pick('오색구름', 0).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 오색실 through 윷가락 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(3200).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '오색실|0');
    expect(keys.last, '윷가락|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(8284).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 55);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('유입되다', 1).senseLessons, hasLength(5));
    expect(pick('옥당', 0).senseLessons, hasLength(4));
    expect(pick('외향적', 0).senseLessons, hasLength(4));
    expect(pick('우물거리다', 2).senseLessons, hasLength(4));
    expect(pick('우지직', 0).senseLessons, hasLength(4));
    expect(pick('위의', 2).senseLessons, hasLength(4));
    expect(pick('윙윙거리다', 0).senseLessons, hasLength(4));
    expect(pick('와글거리다', 0).senseLessons, hasLength(3));
    expect(pick('왁자하다', 0).senseLessons, hasLength(3));
    expect(pick('외야', 0).senseLessons, hasLength(3));
    expect(pick('우려내다', 0).senseLessons, hasLength(3));
    expect(pick('원만하다', 0).senseLessons, hasLength(3));
    expect(pick('유예', 1).senseLessons, hasLength(3));
    expect(pick('올실', 0).senseLessons, hasLength(1));
    for (final word in [
      '오싹오싹',
      '올록볼록',
      '올망졸망',
      '우당탕',
      '우두커니',
      '우르릉',
      '우지끈',
      '우지직',
    ]) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final word in ['온전히', '완강히', '완벽히', '요리조리', '용감히', '유달리']) {
      for (final lesson in pick(word, word == '요리조리' ? 1 : 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final lesson in pick('옥신각신', 0).senseLessons) {
      expect(lesson.example, isNot(contains('‘옥신각신’은')));
    }
    expect(pick('옥신각신', 0).senseLessons[1].gloss.endsWith('모양입니다.'), isTrue);
    expect(pick('오색실', 0).exampleSentence, '그 오색실은 다섯 빛깔을 갖춘 실이었다.');
    expect(pick('윷가락', 0).exampleSentence, '그 윷가락은 윷의 낱개였다.');
    expect(pick('요소', 2).senseLessons.first.aside, contains('부분'));
    expect(pick('우수하다', 1).senseLessons.first.aside, contains('뛰어'));
    expect(pick('유사하다', 1).senseLessons.first.aside, contains('닮'));
    expect(pick('유채', 2).senseLessons.first.aside, contains('그림'));
    expect(pick('옴', 3).senseLessons.first.aside, contains('저항'));
    expect(pick('월남하다', 0).senseLessons.first.aside, contains('베트남'));
    expect(pick('윷가락', 0).senseLessons.first.aside, isNull);
    expect(pick('오이김치', 0).senseLessons.first.aside, isNull);
    expect(pick('옹호하다', 0).senseLessons.first.aside, isNull);
    expect(pick('원시림', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 으스대다 through 자유로이 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(3400).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '으스대다|0');
      expect(keys.last, '자유로이|0');
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(8484).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 60);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('의', 5).senseLessons, hasLength(6));
      expect(pick('입실', 0).senseLessons, hasLength(6));
      expect(pick('이단', 0).senseLessons, hasLength(4));
      expect(pick('일차적', 0).senseLessons, hasLength(4));
      expect(pick('자각', 3).senseLessons, hasLength(4));
      expect(pick('은은히', 2).senseLessons, hasLength(3));
      expect(pick('의궤', 1).senseLessons, hasLength(3));
      expect(pick('이방', 3).senseLessons, hasLength(3));
      expect(pick('이슬람', 0).senseLessons, hasLength(3));
      expect(pick('일렁이다', 0).senseLessons, hasLength(3));
      expect(pick('자아내다', 0).senseLessons, hasLength(3));
      expect(pick('으스대다', 0).senseLessons, hasLength(1));
      expect(pick('자유로이', 0).senseLessons, hasLength(1));
      for (final lesson in pick('으쓱으쓱', 1).senseLessons) {
        expect(lesson.example, contains('‘으쓱으쓱’은'));
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
      }
      for (final lesson in pick('으흐흑', 0).senseLessons) {
        expect(lesson.example, contains('‘으흐흑’은'));
        expect(lesson.gloss.endsWith('소리입니다.'), isTrue);
        expect(lesson.gloss.endsWith('모양입니다.'), isFalse);
      }
      for (final word in ['은은히', '일찌감치', '자욱이', '자유로이']) {
        final number = word == '은은히' ? 2 : 0;
        for (final lesson in pick(word, number).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
          expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
        }
      }
      expect(
        pick('이만저만', 0).senseLessons.first.example,
        isNot(contains('‘이만저만’은')),
      );
      expect(
        pick('이만저만', 0).senseLessons.first.gloss.endsWith('모양입니다.'),
        isFalse,
      );
      expect(pick('이만저만', 0).senseLessons[1].gloss.endsWith('모양입니다.'), isTrue);
      expect(pick('으스대다', 0).exampleSentence, '그 사람이 으스대다 보니 어울리지 않게 뽐냈다.');
      expect(pick('자유로이', 0).exampleSentence, '새가 자유로이 하늘을 날았다.');
      expect(pick('은박지', 0).senseLessons.first.aside, contains('알루미늄'));
      expect(pick('은행가', 1).senseLessons.first.aside, contains('나무'));
      expect(pick('의', 5).senseLessons.first.aside, contains('옷'));
      expect(pick('이방', 3).senseLessons.first.aside, contains('방'));
      expect(pick('이란', 3).senseLessons.first.aside, contains('서아시아'));
      expect(pick('인', 4).senseLessons.first.aside, contains('도장'));
      expect(pick('인', 15).senseLessons.first.aside, contains('원소'));
      expect(pick('인산', 3).senseLessons.first.aside, contains('산더미'));
      expect(pick('인당', 2).senseLessons.first.aside, contains('사람당'));
      expect(pick('일제', 2).senseLessons.first.aside, contains('한꺼번에'));
      expect(pick('인정머리', 0).senseLessons.first.aside, contains('받아들이'));
      expect(pick('자력', 4).senseLessons.first.aside, contains('혼자'));
      expect(pick('은구슬', 0).senseLessons.first.aside, isNull);
      expect(pick('은행장', 0).senseLessons.first.aside, isNull);
      expect(pick('자격증', 0).senseLessons.first.aside, isNull);
      expect(pick('자유로이', 0).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 자유업 through 정책적 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(3600).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '자유업|0');
    expect(keys.last, '정책적|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(8684).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 49);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('자지러지다', 1).senseLessons, hasLength(6));
    expect(pick('자칭', 1).senseLessons, hasLength(4));
    expect(pick('저버리다', 0).senseLessons, hasLength(4));
    expect(pick('절망적', 0).senseLessons, hasLength(4));
    expect(pick('정복되다', 0).senseLessons, hasLength(4));
    expect(pick('자존', 2).senseLessons, hasLength(3));
    expect(pick('자주', 7).senseLessons, hasLength(3));
    expect(pick('작약', 1).senseLessons, hasLength(3));
    expect(pick('잦아들다', 0).senseLessons, hasLength(3));
    expect(pick('정비하다', 0).senseLessons, hasLength(3));
    expect(pick('정착되다', 0).senseLessons, hasLength(3));
    expect(pick('자유업', 0).senseLessons, hasLength(1));
    expect(pick('정책적', 0).senseLessons, hasLength(2));
    for (final word in ['잘근잘근', '저벅저벅', '저토록']) {
      final number = word == '잘근잘근' ? 1 : 0;
      for (final lesson in pick(word, number).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final word in ['자주자주', '절레절레', '정성스레', '정정당당히', '정중히']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    expect(pick('자유업', 0).exampleSentence, '그 자유업은 고용되지 않고 스스로 돈을 버는 직업이었다.');
    expect(pick('정책적', 0).exampleSentence, '그 결정이 정책적이라 정책에 관계되는 것이었다.');
    expect(pick('정책적', 0).senseLessons[1].example, '정책적 결정은 정책에 관계되는 결정이었다.');
    expect(pick('자주', 7).senseLessons.first.aside, contains('잦다'));
    expect(pick('자화', 5).senseLessons.first.aside, contains('얼굴'));
    expect(pick('잠그다', 2).senseLessons.first.aside, contains('서랍'));
    expect(pick('장고', 1).senseLessons.first.aside, contains('생각'));
    expect(pick('장려하다', 1).senseLessons.first.aside, contains('북돋'));
    expect(pick('장려하다', 2).senseLessons.first.aside, isNull);
    expect(pick('장시', 5).senseLessons.first.aside, contains('시간'));
    expect(pick('장조', 5).senseLessons.first.aside, contains('장음계'));
    expect(pick('재배하다', 1).senseLessons.first.aside, contains('식물'));
    expect(pick('전기적', 0).senseLessons.first.aside, contains('전기와'));
    expect(pick('전기적', 0).senseLessons[1].aside, isNull);
    expect(pick('적정하다', 3).senseLessons.first.aside, contains('가격'));
    expect(pick('정밀하다', 1).senseLessons.first.aside, contains('정확'));
    expect(pick('정정하다', 9).senseLessons.first.aside, contains('튼튼'));
    expect(pick('자율적', 0).senseLessons.first.aside, isNull);
    expect(pick('정책적', 0).senseLessons.first.aside, isNull);
    expect(pick('저녁놀', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 정체성 through 지지배배 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(3800).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '정체성|1');
      expect(keys.last, '지지배배|0');
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(8884).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 62);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('주', 22).senseLessons, hasLength(6));
      expect(pick('좀', 1).senseLessons, hasLength(5));
      expect(pick('조직적', 0).senseLessons, hasLength(4));
      expect(pick('지리적', 0).senseLessons, hasLength(4));
      expect(pick('조역', 2).senseLessons, hasLength(4));
      expect(pick('지반', 1).senseLessons, hasLength(4));
      expect(pick('제창', 4).senseLessons, hasLength(3));
      expect(pick('조수', 8).senseLessons, hasLength(3));
      expect(pick('조작되다', 1).senseLessons, hasLength(3));
      expect(pick('존립', 0).senseLessons, hasLength(3));
      expect(pick('종사하다', 3).senseLessons, hasLength(3));
      expect(pick('주둥이', 0).senseLessons, hasLength(3));
      expect(pick('정체성', 1).senseLessons, hasLength(1));
      expect(pick('지지배배', 0).senseLessons, hasLength(1));
      for (final word in ['조롱조롱', '조르륵', '조물조물', '졸랑졸랑', '종알종알']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, contains('‘$word’은'), reason: word);
        }
      }
      for (final word in ['졸래졸래', '주책없이', '즐거이']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
          expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
        }
      }
      expect(pick('제아무리', 0).exampleSentence, isNot(contains('‘제아무리’은')));
      expect(pick('제아무리', 0).senseLessons.first.gloss, contains('모양입니다.'));
      expect(pick('제아무리', 0).senseLessons.first.gloss, contains('교실에서는'));
      expect(pick('조목조목', 0).senseLessons[1].example, '그 사람이 조목조목 설명했다.');
      expect(pick('조목조목', 0).senseLessons[1].gloss.endsWith('모양입니다.'), isTrue);
      expect(
        pick('정체성', 1).exampleSentence,
        '그 정체성은 변하지 않는 존재의 본질을 깨닫는 성질이었다.',
      );
      expect(pick('지지배배', 0).exampleSentence, '새의 지지배배는 지저귀는 소리였다.');
      expect(
        pick('지지배배', 0).senseLessons.first.gloss.endsWith('소리입니다.'),
        isTrue,
      );
      expect(pick('제트', 1).senseLessons.first.aside, contains('비행기'));
      expect(pick('제나라', 0).senseLessons.first.aside, contains('자기 나라'));
      expect(pick('조류', 3).senseLessons.first.aside, contains('새의 무리'));
      expect(pick('존속', 2).senseLessons.first.aside, contains('이어지는'));
      expect(pick('주지', 6).senseLessons.first.aside, contains('중심'));
      expect(pick('주지', 6).senseLessons[1].aside, isNull);
      expect(pick('지방', 6).senseLessons.first.aside, contains('기름'));
      expect(pick('주', 3).senseLessons.first.aside, contains('일주일'));
      expect(pick('주', 22).senseLessons.first.aside, contains('일주일'));
      expect(pick('주', 22).senseLessons[1].aside, isNull);
      expect(pick('지원하다', 3).senseLessons.first.aside, contains('돈'));
      expect(pick('정체성', 1).senseLessons.first.aside, isNull);
      expect(pick('제도적', 0).senseLessons.first.aside, isNull);
      expect(pick('조직적', 0).senseLessons.first.aside, isNull);
      expect(pick('지지배배', 0).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 지출액 through 초단 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(4000).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '지출액|0');
    expect(keys.last, '초단|1');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(9084).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 69);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('채', 5).senseLessons, hasLength(4));
    expect(pick('철커덕', 0).senseLessons, hasLength(4));
    expect(pick('철컥철컥', 0).senseLessons, hasLength(4));
    expect(pick('쭈뼛거리다', 0).senseLessons, hasLength(4));
    expect(pick('찬송', 2).senseLessons, hasLength(4));
    expect(pick('직사', 3).senseLessons, hasLength(3));
    expect(pick('청명하다', 1).senseLessons, hasLength(3));
    expect(pick('첩첩이', 0).senseLessons, hasLength(3));
    expect(pick('첫걸음', 0).senseLessons, hasLength(3));
    expect(pick('지출액', 0).senseLessons, hasLength(1));
    expect(pick('초단', 1).senseLessons, hasLength(2));
    for (final word in ['철벅철벅', '철썩철썩', '철커덕', '철컥철컥', '철퍼덕', '첨벙첨벙']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
      }
    }
    for (final lesson in pick('첩첩이', 0).senseLessons) {
      expect(lesson.example, isNot(contains('‘첩첩이’은')));
      expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
    }
    expect(pick('천부적', 0).senseLessons.first.example, contains('적이라'));
    expect(pick('체계적', 0).senseLessons[1].gloss, contains('나타내는 말입니다.'));
    expect(pick('지출액', 0).exampleSentence, '그 지출액은 목적을 위하여 내준 돈의 액수였다.');
    expect(pick('초단', 1).exampleSentence, '그 초단은 계단의 맨 아래 단이었다.');
    expect(pick('초단', 1).senseLessons[1].example, '그 초단은 바둑에서 맨 아래 단이었다.');
    expect(pick('초단', 1).exampleSentence, isNot(contains('‘초단’은')));
    expect(pick('진', 7).senseLessons.first.aside, contains('진지'));
    expect(pick('진도', 8).senseLessons.first.aside, contains('공부'));
    expect(pick('진한', 1).senseLessons.first.aside, contains('색이 짙'));
    expect(pick('차돌', 0).senseLessons.first.aside, contains('소고기'));
    expect(pick('차장', 3).senseLessons.first.aside, contains('버스'));
    expect(pick('찬양하다', 1).senseLessons.first.aside, contains('기리는'));
    expect(pick('창', 6).senseLessons.first.aside, contains('벽에 난 문'));
    expect(pick('채', 5).senseLessons.first.aside, contains('채소'));
    expect(pick('청동기', 0).senseLessons.first.aside, contains('시대'));
    expect(pick('초단', 1).senseLessons.first.aside, contains('태권도'));
    expect(pick('초단', 1).senseLessons[1].aside, isNull);
    expect(pick('지표', 3).senseLessons.first.aside, isNull);
    expect(pick('직설적', 0).senseLessons.first.aside, isNull);
    expect(pick('지출액', 0).senseLessons.first.aside, isNull);
  });

  test(
    'middle3 words from 초래하다 through 타당하다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final middle =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(middle, hasLength(5005));
      final window = middle.skip(4200).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '초래하다|1');
      expect(keys.last, '타당하다|0');
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(9284).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
            isTrue,
            reason: lesson.synonym,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
      }
      expect(multi, 43);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('추상적', 0).senseLessons, hasLength(4));
      expect(pick('충동적', 0).senseLessons, hasLength(4));
      expect(pick('치명적', 0).senseLessons, hasLength(4));
      expect(pick('칠칠하다', 0).senseLessons, hasLength(4));
      expect(pick('쿵쿵거리다', 0).senseLessons, hasLength(4));
      expect(pick('출마하다', 0).senseLessons, hasLength(3));
      expect(pick('초장', 3).senseLessons, hasLength(3));
      expect(pick('취타', 0).senseLessons, hasLength(3));
      expect(pick('측량하다', 0).senseLessons, hasLength(3));
      expect(pick('칠보', 0).senseLessons, hasLength(3));
      expect(pick('카메오', 0).senseLessons, hasLength(3));
      expect(pick('쿵쾅거리다', 0).senseLessons, hasLength(3));
      expect(pick('총통', 2).senseLessons, hasLength(3));
      expect(pick('치렁치렁', 0).senseLessons, hasLength(2));
      expect(pick('초래하다', 1).senseLessons, hasLength(2));
      expect(pick('타당하다', 0).senseLessons, hasLength(1));
      for (final lesson in pick('치렁치렁', 0).senseLessons) {
        expect(lesson.example, contains('‘치렁치렁’은'));
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
      }
      for (final lesson in pick('층층이', 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘층층이’은')));
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
      }
      for (final word in ['쿵쾅거리다', '쿵쿵거리다', '키득거리다', '킬킬거리다']) {
        for (final lesson in pick(word, 0).senseLessons) {
          expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        }
      }
      expect(pick('킬로리터', 0).exampleSentence, isNot(contains('‘킬로리터’은')));
      expect(pick('초인적', 0).senseLessons.first.example, contains('적이라'));
      expect(pick('침략적', 0).senseLessons[1].gloss, contains('나타내는 말입니다.'));
      expect(pick('키득거리다', 0).senseLessons.first.gloss, isNot(contains('준말')));
      expect(pick('초래하다', 1).exampleSentence, '그 사람이 초래하다 보니 그 일의 결과가 생겨났다.');
      expect(pick('타당하다', 0).exampleSentence, '그 일이 타당하다 보니 이치로 보아 옳았다.');
      expect(pick('초장', 3).senseLessons.first.aside, contains('식초'));
      expect(pick('추녀', 1).senseLessons.first.aside, contains('여자'));
      expect(pick('총통', 1).senseLessons.first.aside, contains('우두머리'));
      expect(pick('총통', 2).senseLessons.first.aside, contains('우두머리'));
      expect(pick('총통', 2).senseLessons[1].aside, isNull);
      expect(pick('최소화하다', 2).senseLessons.first.aside, contains('크기'));
      expect(pick('최소화하다', 1).senseLessons.first.aside, isNull);
      expect(pick('축구하다', 0).senseLessons.first.aside, contains('공'));
      expect(pick('출가하다', 2).senseLessons.first.aside, contains('중'));
      expect(pick('출마하다', 0).senseLessons.first.aside, contains('선거'));
      expect(pick('출판하다', 1).senseLessons.first.aside, contains('책'));
      expect(pick('취', 1).senseLessons.first.aside, contains('술'));
      expect(pick('치부하다', 3).senseLessons.first.aside, contains('재산'));
      expect(pick('칠보', 0).senseLessons.first.aside, contains('유약'));
      expect(pick('카메오', 0).senseLessons.first.aside, contains('유명인'));
      expect(pick('칼', 2).senseLessons.first.aside, contains('연장'));
      expect(pick('커서', 0).senseLessons.first.aside, contains('화면'));
      expect(pick('콕', 2).senseLessons.first.aside, contains('찍어'));
      expect(pick('초래하다', 1).senseLessons.first.aside, isNull);
      expect(pick('타당하다', 0).senseLessons.first.aside, isNull);
      expect(pick('촉', 7).senseLessons.first.aside, isNull);
    },
  );

  test('middle3 words from 타락 through 평생토록 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(4400).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '타락|2');
    expect(keys.last, '평생토록|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(9484).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 75);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('파괴적', 0).senseLessons, hasLength(4));
    expect(pick('털썩털썩', 0).senseLessons, hasLength(4));
    expect(pick('팔랑개비', 0).senseLessons, hasLength(4));
    expect(pick('틀어지다', 0).senseLessons, hasLength(5));
    expect(pick('판', 8).senseLessons, hasLength(5));
    expect(pick('팽팽히', 1).senseLessons, hasLength(5));
    expect(pick('타락', 2).senseLessons, hasLength(3));
    expect(pick('통', 14).senseLessons, hasLength(3));
    expect(pick('평년', 0).senseLessons, hasLength(3));
    expect(pick('특정하다', 0).senseLessons, hasLength(2));
    expect(pick('타율적', 0).senseLessons, hasLength(2));
    expect(pick('평균적', 0).senseLessons, hasLength(2));
    expect(pick('평생토록', 0).senseLessons, hasLength(1));
    for (final lesson in pick('털썩털썩', 0).senseLessons) {
      expect(lesson.example, contains('‘털썩털썩’은'));
      expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
    }
    for (final lesson in pick('평생토록', 0).senseLessons) {
      expect(lesson.example, contains('‘평생토록’은'));
      expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
    }
    for (final lesson in pick('팽그르르', 0).senseLessons) {
      expect(lesson.example, isNot(contains('‘팽그르르’은')));
      expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
    }
    for (final lesson in pick('태연히', 0).senseLessons) {
      expect(lesson.example, isNot(contains('‘태연히’은')));
      expect(lesson.gloss.endsWith('모양입니다.'), isTrue);
    }
    for (final word in ['토닥거리다', '파닥거리다', '퉁기다']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
      }
    }
    expect(pick('타율적', 0).senseLessons.first.example, contains('적이라'));
    expect(pick('파괴적', 0).senseLessons[2].gloss, contains('나타내는 말입니다.'));
    expect(pick('평균적', 0).senseLessons[1].gloss, contains('나타내는 말입니다.'));
    expect(pick('특정하다', 0).senseLessons.first.gloss, contains('상태입니다.'));
    expect(pick('특정하다', 0).senseLessons[1].gloss, contains('일입니다.'));
    expect(pick('터키', 2).senseLessons.first.gloss, isNot(contains('준말')));
    expect(pick('터키', 2).senseLessons.first.gloss, isNot(contains('영어')));
    expect(pick('타락', 2).exampleSentence, '그 타락은 올바른 길에서 벗어난 일이었다.');
    expect(pick('평생토록', 0).exampleSentence, '모양의 ‘평생토록’은 목숨이 다할 때까지의 모양이었다.');
    expect(pick('탈선하다', 2).senseLessons.first.aside, contains('바퀴'));
    expect(pick('탐방하다', 2).senseLessons.first.aside, contains('소식'));
    expect(pick('태', 6).senseLessons.first.aside, contains('깨달음'));
    expect(pick('태', 6).senseLessons[1].aside, isNull);
    expect(pick('태수', 1).senseLessons.first.aside, contains('신라'));
    expect(pick('태평하다', 0).senseLessons.first.aside, contains('나라'));
    expect(pick('토지세', 0).senseLessons.first.aside, contains('빌려'));
    expect(pick('통', 14).senseLessons.first.aside, contains('군사'));
    expect(pick('통', 14).senseLessons[2].aside, isNull);
    expect(pick('통달하다', 2).senseLessons.first.aside, contains('기별'));
    expect(pick('투명성', 0).senseLessons.first.aside, contains('비치는'));
    expect(pick('퉁기다', 0).senseLessons.first.aside, contains('물건'));
    expect(pick('퉁기다', 0).senseLessons[1].aside, isNull);
    expect(pick('튜바', 0).senseLessons.first.aside, contains('나팔'));
    expect(pick('트로이카', 0).senseLessons.first.aside, contains('썰매'));
    expect(pick('특정하다', 0).senseLessons.first.aside, contains('정하여'));
    expect(pick('파탄', 1).senseLessons.first.aside, contains('찢어'));
    expect(pick('판', 8).senseLessons.first.aside, contains('새겨'));
    expect(pick('판', 8).senseLessons[1].aside, isNull);
    expect(pick('판매장', 0).senseLessons.first.aside, contains('장부'));
    expect(pick('편승하다', 0).senseLessons.first.aside, contains('차'));
    expect(pick('팽팽하다', 3).senseLessons.first.aside, contains('분위기'));
    expect(pick('평년', 0).senseLessons.first.aside, contains('수확'));
    expect(pick('평년', 0).senseLessons[1].aside, isNull);
    expect(pick('타락', 2).senseLessons.first.aside, isNull);
    expect(pick('평생토록', 0).senseLessons.first.aside, isNull);
  });

  test('middle3 words from 평안 through 헛기침 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(4600).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '평안|2');
    expect(keys.last, '헛기침|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(9684).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
    }
    expect(multi, 61);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('학사', 2).senseLessons, hasLength(7));
    expect(pick('허', 5).senseLessons, hasLength(6));
    expect(pick('하직', 1).senseLessons, hasLength(5));
    expect(pick('풀어놓다', 0).senseLessons, hasLength(4));
    expect(pick('하늘하늘', 0).senseLessons, hasLength(4));
    expect(pick('한량', 3).senseLessons, hasLength(4));
    expect(pick('평탄하다', 0).senseLessons, hasLength(3));
    expect(pick('함지', 1).senseLessons, hasLength(3));
    expect(pick('한', 11).senseLessons, hasLength(3));
    expect(pick('필수적', 0).senseLessons, hasLength(2));
    expect(pick('헌신적', 0).senseLessons, hasLength(2));
    expect(pick('헛기침', 0).senseLessons, hasLength(1));
    for (final word in ['풍덩풍덩', '하기는', '하늘하늘', '하여금', '한들한들']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final word in ['포근히', '하루바삐', '하루속히', '하염없이', '행여나']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final word in ['푸드덕거리다', '할딱거리다', '헐떡이다', '헉헉거리다']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
      }
    }
    expect(
      pick('피투성이', 0).senseLessons.first.example,
      isNot(contains('‘피투성이’은')),
    );
    expect(
      pick('피투성이', 0).senseLessons.first.gloss.endsWith('모양입니다.'),
      isFalse,
    );
    expect(pick('필수적', 0).senseLessons.first.example, contains('적이라'));
    expect(pick('헌신적', 0).senseLessons[1].gloss, contains('나타내는 말입니다.'));
    expect(pick('헐리다', 0).senseLessons.first.gloss, isNot(contains('피동사')));
    expect(pick('한', 11).senseLessons.first.gloss, isNot(contains('줄여')));
    expect(pick('한', 11).senseLessons.first.gloss, isNot(contains('준말')));
    expect(pick('평안', 2).exampleSentence, '그 평안은 조선 시대의 지역 이름이었다.');
    expect(pick('헛기침', 0).exampleSentence, '그 헛기침은 목청을 가다듬으려고 일부러 한 기침이었다.');
    expect(pick('평안', 2).senseLessons.first.aside, contains('평안남도'));
    expect(pick('평안', 2).senseLessons[1].aside, isNull);
    expect(pick('포대', 6).senseLessons.first.aside, contains('자루'));
    expect(pick('폴', 3).senseLessons.first.aside, contains('장대'));
    expect(pick('폴', 3).senseLessons[1].aside, isNull);
    expect(pick('표리', 0).senseLessons.first.aside, contains('마음'));
    expect(pick('표리', 0).senseLessons[1].aside, isNull);
    expect(pick('프로그래머', 0).senseLessons.first.aside, contains('컴퓨터'));
    expect(pick('프로그래머', 0).senseLessons[1].aside, isNull);
    expect(pick('피동', 0).senseLessons.first.aside, contains('문법'));
    expect(pick('피동', 0).senseLessons[1].aside, isNull);
    expect(pick('핏줄기', 0).senseLessons.first.aside, contains('계통'));
    expect(pick('핏줄기', 0).senseLessons[1].aside, isNull);
    expect(pick('학사', 2).senseLessons.first.aside, contains('학위'));
    expect(pick('학사', 2).senseLessons[1].aside, isNull);
    expect(pick('한', 11).senseLessons.first.aside, contains('대한민국'));
    expect(pick('한', 11).senseLessons[1].aside, isNull);
    expect(pick('한량', 3).senseLessons.first.aside, contains('노는'));
    expect(pick('한량', 3).senseLessons[1].aside, isNull);
    expect(pick('할아범', 0).senseLessons.first.aside, contains('할아버지'));
    expect(pick('할아범', 0).senseLessons[1].aside, isNull);
    expect(pick('해당하다', 1).senseLessons.first.aside, contains('들어맞'));
    expect(pick('행사하다', 1).senseLessons.first.aside, contains('모임'));
    expect(pick('향악', 2).senseLessons.first.aside, contains('궁중'));
    expect(pick('향악', 2).senseLessons[1].aside, isNull);
    expect(pick('허수', 4).senseLessons.first.aside, contains('채운'));
    expect(pick('하모니', 0).senseLessons.first.aside, isNull);
    expect(pick('헛기침', 0).senseLessons.first.aside, isNull);
  });

  test('middle3 words from 헛되이 through 희생적 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(4800).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '헛되이|0');
    expect(keys.last, '희생적|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(9884).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.synonym == null || !RegExp(r'\d').hasMatch(lesson.synonym!),
          isTrue,
          reason: lesson.synonym,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('준말'), isFalse, reason: lesson.example);
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 67);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('휘감다', 0).senseLessons, hasLength(6));
    expect(pick('휘돌다', 0).senseLessons, hasLength(6));
    expect(pick('휘감기다', 0).senseLessons, hasLength(5));
    expect(pick('현', 2).senseLessons, hasLength(5));
    expect(pick('후드득후드득', 0).senseLessons, hasLength(5));
    expect(pick('후닥닥', 0).senseLessons, hasLength(4));
    expect(pick('후드득', 0).senseLessons, hasLength(4));
    expect(pick('휑하다', 0).senseLessons, hasLength(4));
    expect(pick('황홀하다', 0).senseLessons, hasLength(4));
    expect(pick('훌쭉하다', 0).senseLessons, hasLength(4));
    expect(pick('흐트러뜨리다', 0).senseLessons, hasLength(4));
    expect(pick('휩싸다', 0).senseLessons, hasLength(4));
    expect(pick('형세', 0).senseLessons, hasLength(4));
    expect(pick('호구', 4).senseLessons, hasLength(3));
    expect(pick('현세', 1).senseLessons, hasLength(3));
    expect(pick('홍콩', 0).senseLessons, hasLength(3));
    expect(pick('화구', 1).senseLessons, hasLength(3));
    expect(pick('화조', 4).senseLessons, hasLength(3));
    expect(pick('횡단하다', 0).senseLessons, hasLength(3));
    expect(pick('회의', 4).senseLessons, hasLength(3));
    expect(pick('희생적', 0).senseLessons, hasLength(2));
    expect(pick('헛되이', 0).senseLessons, hasLength(1));
    for (final word in [
      '후닥닥',
      '후드득',
      '후드득후드득',
      '후루룩',
      '후룩후룩',
      '흥얼흥얼',
      '흥청망청',
    ]) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, contains('‘$word’은'), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final word in ['헛되이', '형편없이']) {
      for (final lesson in pick(word, 0).senseLessons) {
        expect(lesson.example, isNot(contains('‘$word’은')), reason: word);
        expect(lesson.gloss.endsWith('모양입니다.'), isTrue, reason: word);
      }
    }
    for (final lesson in pick('희끗희끗하다', 1).senseLessons) {
      expect(lesson.example, isNot(contains('‘희끗희끗하다’은')));
    }
    for (final lesson in pick('화끈화끈하다', 0).senseLessons) {
      expect(lesson.example, isNot(contains('‘화끈화끈하다’은')));
    }
    expect(pick('혁명적', 0).senseLessons.first.example, contains('적이라'));
    expect(pick('희생적', 0).senseLessons[1].gloss, contains('나타내는 말입니다.'));
    expect(pick('화학자', 0).exampleSentence, '그 화학자는 화학을 전문으로 연구하는 사람이었다.');
    expect(pick('후원자', 0).exampleSentence, '그 후원자는 뒤에서 도와주는 사람이었다.');
    expect(pick('헛되이', 0).exampleSentence, '그 일은 헛되이 보람 없이 지나갔다.');
    expect(pick('헤드', 0).senseLessons.first.aside, contains('축구'));
    expect(pick('헤드', 0).senseLessons[1].aside, isNull);
    expect(pick('현', 2).senseLessons.first.aside, contains('활'));
    expect(pick('현', 2).senseLessons[1].aside, isNull);
    expect(pick('현', 5).senseLessons.first.aside, isNull);
    expect(pick('현상', 6).senseLessons.first.aside, contains('필름'));
    expect(pick('현상', 6).senseLessons[1].aside, isNull);
    expect(pick('현역', 0).senseLessons.first.aside, contains('군대'));
    expect(pick('현역', 0).senseLessons[1].aside, isNull);
    expect(pick('형', 2).senseLessons.first.aside, contains('손위'));
    expect(pick('호구', 4).senseLessons.first.aside, contains('위태'));
    expect(pick('호구', 4).senseLessons[1].aside, isNull);
    expect(pick('호남', 2).senseLessons.first.aside, contains('전라'));
    expect(pick('호박', 5).senseLessons.first.aside, contains('광물'));
    expect(pick('호수', 9).senseLessons.first.aside, contains('번호'));
    expect(pick('호수', 9).senseLessons[1].aside, isNull);
    expect(pick('홀짝', 1).senseLessons.first.aside, contains('홀수'));
    expect(pick('홀짝', 1).senseLessons[1].aside, isNull);
    expect(pick('화구', 1).senseLessons.first.aside, contains('아궁이'));
    expect(pick('화구', 1).senseLessons[1].aside, isNull);
    expect(pick('환기하다', 2).senseLessons.first.aside, contains('공기'));
    expect(pick('회의', 4).senseLessons.first.aside, contains('의심'));
    expect(pick('회의', 4).senseLessons[1].aside, isNull);
    expect(pick('회의하다', 2).senseLessons.first.aside, isNull);
    expect(pick('회전하다', 1).senseLessons.first.aside, contains('돌려'));
    expect(pick('회전하다', 1).senseLessons[1].aside, isNull);
    expect(pick('후미', 3).senseLessons.first.aside, contains('뒤쪽'));
    expect(pick('후미', 3).senseLessons[1].aside, isNull);
    expect(pick('호서', 2).senseLessons.first.aside, isNull);
    expect(pick('헛되이', 0).senseLessons.first.aside, isNull);
    expect(pick('희생적', 0).senseLessons.first.aside, isNull);
  });

  test('middle3 words from 흰둥이 through 힙합 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final middle =
        entries
            .where(
              (entry) => entry.band == KoreanVocabularyTrainingBand.middle3,
            )
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(middle, hasLength(5005));
    final window = middle.skip(5000).take(5).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(5));
    expect(keys.first, '흰둥이|0');
    expect(keys.last, '힙합|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(10084).take(5).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.synonym, isNull, reason: entry.word);
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 3);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('흰둥이', 0).senseLessons, hasLength(3));
    expect(pick('흰자위', 0).senseLessons, hasLength(2));
    expect(pick('히히거리다', 0).senseLessons, hasLength(2));
    expect(pick('힘자랑하다', 0).senseLessons, hasLength(1));
    expect(pick('힙합', 0).senseLessons, hasLength(1));
    expect(pick('힙합', 0).senseLessons.first.gloss, '새로운 감각의 음악이나 춤입니다.');
    expect(pick('힙합', 0).exampleSentence, '그 힙합은 새로운 감각의 음악이나 춤이었다.');
    expect(pick('히히거리다', 0).senseLessons.first.example, contains('히히거리다 보니'));
    expect(
      pick('히히거리다', 0).senseLessons.first.example,
      isNot(contains('‘히히거리다’은')),
    );
    expect(
      pick('힘자랑하다', 0).senseLessons.first.example,
      isNot(contains('‘힘자랑하다’은')),
    );
    expect(pick('흰둥이', 0).senseLessons[1].gloss, contains('교실에서는'));
    expect(pick('흰둥이', 0).senseLessons.first.aside, contains('동물'));
    expect(pick('흰둥이', 0).senseLessons[1].aside, isNull);
    expect(pick('흰자위', 0).senseLessons.first.aside, contains('눈'));
    expect(pick('흰자위', 0).senseLessons[1].aside, isNull);
    expect(pick('히히거리다', 0).senseLessons.first.aside, isNull);
    expect(pick('힘자랑하다', 0).senseLessons.first.aside, isNull);
    expect(pick('힙합', 0).senseLessons.first.aside, isNull);
  });

  test('등록되지 않은 뜻별 예문도 null 대신 빈 목록을 반환한다', () {
    expect(KoreanVocabularySenseLessons.of('등록되지 않은 낱말', 999), isEmpty);
  });

  testWidgets('sense block lists each meaning with its synonym', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KoreanVocabularySenseBlock(
            lessons: [
              KoreanVocabularySenseLesson(
                gloss: '듣는 사람에게 가까운 곳을 가리키는 말입니다.',
                example: '선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.',
                synonym: '거기',
                aside: '이 고기는 식탁의 살코기와 글자가 같습니다.',
              ),
              KoreanVocabularySenseLesson(
                gloss: '앞에서 이미 말한 곳을 가리키는 말입니다.',
                example: '운동장을 가리킨 뒤 선생님은 고기에서 모이라고 하셨다.',
                synonym: '그곳',
              ),
            ],
            titleColor: Color(0xFF119B87),
            bodyColor: Color(0xFF12345B),
          ),
        ),
      ),
    );

    expect(find.text('뜻 1'), findsOneWidget);
    expect(find.text('뜻 2'), findsOneWidget);
    expect(find.text('유의어'), findsNWidgets(2));
    expect(find.text('거기'), findsOneWidget);
    expect(find.text('그곳'), findsOneWidget);
    expect(find.text('선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.'), findsOneWidget);
    expect(find.text('보충설명'), findsOneWidget);
    expect(find.text('이 고기는 식탁의 살코기와 글자가 같습니다.'), findsOneWidget);
    expect(find.text('헷갈리기 쉬운 점'), findsNothing);
  });

  test('loaded examples keep a whole first sentence', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|다다’|씩다’|하여다’|준말다|모양다|\.이다\.|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final bad = entries
        .where((entry) {
          final sentence = entry.exampleSentence;
          if (sentence.isEmpty || !sentence.endsWith('.')) return true;
          if (broken.hasMatch(sentence)) return true;
          if (sentence.endsWith('함.') ||
              sentence.endsWith('음.') ||
              sentence.endsWith('임.')) {
            return true;
          }
          final nounLike =
              entry.partOfSpeech.contains('명사') ||
              entry.partOfSpeech.trim().isEmpty;
          if (!nounLike &&
              entry.source.startsWith('국립국어원') &&
              _batchim(entry.word) &&
              !sentence.contains('‘${entry.word}’은')) {
            return true;
          }
          if (entry.shortMeaning.startsWith('[') ||
              entry.shortMeaning == '[1]') {
            return true;
          }
          return false;
        })
        .take(8);
    expect(
      bad,
      isEmpty,
      reason: bad.map((entry) => entry.exampleSentence).join('\n'),
    );
  });

  test(
    'grade trees cover every entry in ten-word initial units (tiny tail merged)',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();

      for (final band in KoreanVocabularyTrainingBand.values) {
        final bandEntries = entries
            .where((entry) => entry.band == band)
            .toList();
        final units = KoreanVocabularyTrainingRepository.treeUnits(bandEntries);
        expect(units, isNotEmpty, reason: band.title);
        // 마지막 칸이 5개 미만이면 앞 칸에 합쳐지므로 한 칸은 최대 10 + 4개다.
        expect(units.every((unit) => unit.entries.length <= 14), isTrue);
        final initials = units.map((unit) => unit.initial).toSet();
        for (final initial in initials) {
          final ofInitial = units
              .where((unit) => unit.initial == initial)
              .toList();
          if (ofInitial.length > 1) {
            expect(ofInitial.last.entries.length, greaterThanOrEqualTo(5));
          }
        }
        expect(
          units.every(
            (unit) => unit.entries.every(
              (entry) =>
                  KoreanVocabularyTrainingRepository.initialOf(entry.word) ==
                  unit.initial,
            ),
          ),
          isTrue,
        );
        expect(
          units.expand((unit) => unit.entries).map((entry) => entry.id).toSet(),
          bandEntries.map((entry) => entry.id).toSet(),
        );
      }
    },
  );

  test('vocabulary units become homework stages', () async {
    expect(HomeworkSubject.koreanVocab.labelKo, '국어 어휘');
    expect(
      HomeworkSubjectX.fromWire('koreanVocab'),
      HomeworkSubject.koreanVocab,
    );

    final entries = [
      for (var i = 1; i <= 12; i++)
        _homeworkWord('가${i.toString().padLeft(2, '0')}'),
      _homeworkWord('나라'),
    ];
    final roots = KoreanVocabularyHomework.nodesFrom(entries);
    expect(roots, hasLength(1));
    expect(roots.single.title, '초등 고학년');
    expect(roots.single.children.map((node) => node.title), ['ㄱ', 'ㄴ']);

    final first = roots.single.children.first.children.first;
    expect(first.id, 'kv:elementary5to6:ㄱ:1');
    // 가 단어 12개: 10 + 2 이므로 마지막 2개는 앞 칸에 합쳐져 한 칸(12개)이 된다.
    expect(first.title, '초등 고학년 · 가01 · 가12');
    final found = KoreanVocabularyHomework.findUnit(entries, first.id);
    expect(found!.band, KoreanVocabularyTrainingBand.elementary5to6);
    expect(found.unit.entries, hasLength(12));
    expect(found.unit.entries.first.word, '가01');
    expect(found.unit.entries.last.word, '가12');
    expect(KoreanVocabularyHomework.findUnit(entries, 'kv:missing'), isNull);

    final loaded = await KoreanVocabularyTrainingRepository.load();
    final official = KoreanVocabularyHomework.nodesFrom(loaded);
    final elementary = official.firstWhere((node) => node.title == '초등 고학년');
    final giyeok = elementary.children.firstWhere((node) => node.title == 'ㄱ');
    final leaf = giyeok.children.first;
    final officialUnit = KoreanVocabularyHomework.findUnit(loaded, leaf.id);
    expect(officialUnit, isNotNull);
    expect(
      leaf.title,
      KoreanVocabularyHomework.leafTitle(officialUnit!.band, officialUnit.unit),
    );
    expect(officialUnit.unit.entries.length, inInclusiveRange(1, 14));
  });

  test('high1 words from 가감하다 through 개선 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final high =
        entries
            .where((entry) => entry.band == KoreanVocabularyTrainingBand.high1)
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(high, hasLength(5030));
    final window = high.take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '가감하다|1');
    expect(keys.last, '개선|4');
    expect(high[200].word, '개선하다');
    expect(high[200].homonymNumber, 3);
    expect(KoreanVocabularySenseLessons.batchKeys, hasLength(13134));
    expect(KoreanVocabularySenseLessons.batchKeys[11789], '해전|2');
    expect(KoreanVocabularySenseLessons.batchKeys[11934], '가감하다|1');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(11934).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 36);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('갈기다', 0).senseLessons, hasLength(7));
    expect(pick('가뜩', 1).senseLessons, hasLength(4));
    expect(pick('각박하다', 0).senseLessons, hasLength(3));
    expect(pick('각성', 6).senseLessons, hasLength(3));
    expect(pick('갈라서다', 0).senseLessons, hasLength(3));
    expect(pick('감감하다', 0).senseLessons, hasLength(3));
    expect(pick('값없다', 0).senseLessons, hasLength(3));
    expect(pick('강행', 0).senseLessons, hasLength(3));
    expect(pick('강행되다', 0).senseLessons, hasLength(3));
    expect(pick('개벽', 1).senseLessons, hasLength(3));
    expect(pick('개벽하다', 0).senseLessons, hasLength(3));
    for (final lesson in pick('가뜩', 1).senseLessons) {
      expect(lesson.example, contains('‘가뜩’은'));
    }
    expect(pick('가뭇가뭇', 0).exampleSentence, contains('‘가뭇가뭇’은'));
    expect(pick('갖은', 0).exampleSentence, contains('‘갖은’은'));
    expect(pick('가꾸로', 0).exampleSentence, isNot(contains('‘가꾸로’')));
    expect(pick('가끔가다가', 0).exampleSentence, isNot(contains('‘가끔가다가’')));
    expect(pick('가련히', 0).exampleSentence, isNot(contains('‘가련히’')));
    expect(pick('가만가만히', 0).exampleSentence, isNot(contains('‘가만가만히’')));
    expect(pick('가상히', 0).exampleSentence, isNot(contains('‘가상히’')));
    expect(pick('가없이', 0).exampleSentence, isNot(contains('‘가없이’')));
    expect(pick('간명히', 0).exampleSentence, isNot(contains('‘간명히’')));
    expect(pick('간소히', 0).exampleSentence, isNot(contains('‘간소히’')));
    expect(pick('강렬히', 0).exampleSentence, isNot(contains('‘강렬히’')));
    expect(pick('가설랑', 0).exampleSentence, contains('‘가설랑’은'));
    expect(pick('개년', 3).exampleSentence, isNot(contains('‘개년’')));
    expect(pick('가르치심', 0).senseLessons.first.synonym, '가르침');
    expect(pick('갈바람', 0).senseLessons.first.synonym, '가을바람');
    expect(pick('갈바람', 0).senseLessons[1].synonym, '서풍');
    expect(pick('갓난것', 0).senseLessons.first.synonym, '갓난아이');
    expect(pick('개구리헤엄', 0).senseLessons.first.synonym, '평영');
    expect(pick('가공하다', 3).senseLessons.first.aside, contains('물건'));
    expect(pick('가뜩', 1).senseLessons.first.aside, contains('가득'));
    expect(pick('감사하다', 6).senseLessons.first.aside, contains('고맙'));
    expect(pick('강의하다', 1).senseLessons.first.aside, contains('수업'));
    expect(pick('개각하다', 1).senseLessons.first.aside, contains('내각'));
    expect(pick('개선', 4).senseLessons.first.aside, contains('더 좋게'));
    expect(pick('가감하다', 1).senseLessons.first.aside, isNull);
    for (final lesson in pick('가감하다', 1).senseLessons) {
      expect(lesson.example, contains('가감하다'));
    }
  });

  test(
    'high1 words from 개선하다 through 경망스럽다 have one example per sense',
    () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final high =
          entries
              .where(
                (entry) => entry.band == KoreanVocabularyTrainingBand.high1,
              )
              .toList()
            ..sort((a, b) {
              final word = a.word.compareTo(b.word);
              if (word != 0) return word;
              final number = a.homonymNumber.compareTo(b.homonymNumber);
              return number != 0 ? number : a.id.compareTo(b.id);
            });
      expect(high, hasLength(5030));
      final window = high.skip(200).take(200).toList();
      final keys = window
          .map((entry) => '${entry.word}|${entry.homonymNumber}')
          .toList();
      expect(window, hasLength(200));
      expect(keys.first, '개선하다|3');
      expect(keys.last, '경망스럽다|0');
      expect(high[400].word, '경멸하다');
      expect(high[400].homonymNumber, 0);
      expect(KoreanVocabularySenseLessons.batchKeys[12134], '개선하다|3');
      expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
      expect(
        KoreanVocabularySenseLessons.batchKeys.skip(12134).take(200).toList(),
        keys,
      );

      final broken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      final glossBroken = RegExp(
        r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
      );
      var multi = 0;
      for (final entry in window) {
        expect(entry.senseLessons, isNotEmpty, reason: entry.word);
        if (entry.senseLessons.length > 1) multi += 1;
        expect(entry.exampleSentence, entry.senseLessons.first.example);
        for (final lesson in entry.senseLessons) {
          expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
          expect(
            lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
            isTrue,
            reason: lesson.gloss,
          );
          expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
          expect(
            _containsHeadword(lesson.example, entry.word),
            isTrue,
            reason: '${entry.word} ${lesson.example}',
          );
          expect(
            broken.hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(
            glossBroken.hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            lesson.example.endsWith('함.') ||
                lesson.example.endsWith('음.') ||
                lesson.example.endsWith('임.'),
            isFalse,
            reason: lesson.example,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.gloss),
            isFalse,
            reason: lesson.gloss,
          );
          expect(
            RegExp(r'\d').hasMatch(lesson.example),
            isFalse,
            reason: lesson.example,
          );
          expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
          expect(
            lesson.example.contains('아니라'),
            isFalse,
            reason: lesson.example,
          );
          expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
          expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
          expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
          if (lesson.synonym != null) {
            expect(
              RegExp(r'\d').hasMatch(lesson.synonym!),
              isFalse,
              reason: lesson.synonym,
            );
            expect(
              lesson.synonym!.contains('아니라'),
              isFalse,
              reason: lesson.synonym,
            );
            expect(
              broken.hasMatch(lesson.synonym!),
              isFalse,
              reason: lesson.synonym,
            );
          }
          expect(
            lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
            isTrue,
            reason: lesson.aside,
          );
          expect(
            lesson.aside == null || !lesson.aside!.contains('아니라'),
            isTrue,
            reason: lesson.aside,
          );
        }
        if (entry.senseLessons.length > 1) {
          for (final lesson in entry.senseLessons.skip(1)) {
            expect(lesson.aside, isNull, reason: entry.word);
          }
        }
      }
      expect(multi, 68);

      KoreanVocabularyTrainingEntry pick(String word, int number) {
        return window.firstWhere(
          (entry) => entry.word == word && entry.homonymNumber == number,
        );
      }

      expect(pick('걸다', 1).senseLessons, hasLength(5));
      expect(pick('결속하다', 0).senseLessons, hasLength(5));
      expect(pick('건들거리다', 0).senseLessons, hasLength(4));
      expect(pick('겉돌다', 0).senseLessons, hasLength(4));
      expect(pick('걸쭉하다', 0).senseLessons, hasLength(4));
      expect(pick('개시하다', 3).senseLessons, hasLength(3));
      expect(pick('개죽', 0).senseLessons, hasLength(3));
      expect(pick('거침', 0).senseLessons, hasLength(3));
      expect(pick('건사', 1).senseLessons, hasLength(3));
      expect(pick('건실하다', 0).senseLessons, hasLength(3));
      expect(pick('겉봉', 0).senseLessons, hasLength(3));
      expect(pick('겉봉투', 0).senseLessons, hasLength(3));
      expect(pick('격문', 2).senseLessons, hasLength(3));
      for (final lesson in pick('겅둥겅둥', 0).senseLessons) {
        expect(lesson.example, contains('‘겅둥겅둥’은'));
      }
      expect(pick('겅중', 0).exampleSentence, contains('‘겅중’은'));
      expect(pick('건건이', 2).exampleSentence, isNot(contains('‘건건이’')));
      expect(pick('건전히', 0).exampleSentence, isNot(contains('‘건전히’')));
      expect(pick('게걸스레', 0).exampleSentence, isNot(contains('‘게걸스레’')));
      expect(pick('결단코', 0).exampleSentence, isNot(contains('‘결단코’')));
      expect(pick('겸손히', 0).exampleSentence, isNot(contains('‘겸손히’')));
      expect(pick('거짓부렁', 0).senseLessons.first.synonym, '거짓말');
      expect(pick('걸레짝', 0).senseLessons.first.synonym, '걸레');
      expect(pick('검은자', 0).senseLessons.first.synonym, '검은자위');
      expect(pick('경관', 6).senseLessons.first.synonym, '경찰 공무원');
      expect(pick('개선하다', 3).senseLessons.first.aside, contains('더 좋게'));
      expect(pick('개시하다', 3).senseLessons.first.aside, contains('시작'));
      expect(pick('거식', 2).senseLessons.first.aside, contains('거식증'));
      expect(pick('건강하다', 1).senseLessons.first.aside, contains('몸'));
      expect(pick('건조', 1).senseLessons.first.aside, contains('물기'));
      expect(pick('걷다', 1).senseLessons.first.aside, contains('발'));
      expect(pick('검정', 3).senseLessons.first.aside, contains('검은'));
      expect(pick('경관', 6).senseLessons.first.aside, contains('풍경'));
      expect(pick('경륜', 2).senseLessons.first.aside, contains('자전거'));
      expect(pick('객관성', 0).senseLessons.first.aside, isNull);
      expect(
        pick('객관성', 0).exampleSentence,
        '보고서에는 감정보다 사실을 중심으로 객관성을 유지해야 한다.',
      );
      for (final lesson in pick('개선하다', 3).senseLessons) {
        expect(lesson.example, contains('개선하는 군대'));
      }
    },
  );

  test('high1 words from 경멸하다 through 과찬 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final high =
        entries
            .where((entry) => entry.band == KoreanVocabularyTrainingBand.high1)
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(high, hasLength(5030));
    final window = high.skip(400).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '경멸하다|0');
    expect(keys.last, '과찬|0');
    expect(high[600].word, '과하다');
    expect(high[600].homonymNumber, 1);
    expect(KoreanVocabularySenseLessons.batchKeys[12334], '경멸하다|0');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(12334).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 46);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('경주하다', 1).senseLessons, hasLength(4));
    expect(pick('고것', 0).senseLessons, hasLength(4));
    expect(pick('곰삭다', 0).senseLessons, hasLength(4));
    expect(pick('공백', 0).senseLessons, hasLength(4));
    expect(pick('경배', 2).senseLessons, hasLength(3));
    expect(pick('경전', 6).senseLessons, hasLength(3));
    expect(pick('고취하다', 0).senseLessons, hasLength(3));
    expect(pick('곡절', 2).senseLessons, hasLength(3));
    expect(pick('곤죽', 0).senseLessons, hasLength(3));
    expect(pick('고물고물', 0).senseLessons, hasLength(3));
    for (final lesson in pick('고분고분', 0).senseLessons) {
      expect(lesson.example, contains('‘고분고분’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    for (final lesson in pick('고물고물', 0).senseLessons) {
      expect(lesson.example, contains('‘고물고물’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    expect(pick('고것', 0).exampleSentence, contains('‘고것’은'));
    expect(pick('고까짓', 0).exampleSentence, contains('‘고까짓’은'));
    expect(pick('과인', 4).exampleSentence, contains('‘과인’은'));
    expect(pick('경쾌히', 0).exampleSentence, isNot(contains('‘경쾌히’')));
    expect(pick('고대로', 0).exampleSentence, isNot(contains('‘고대로’')));
    expect(pick('고독히', 0).exampleSentence, isNot(contains('‘고독히’')));
    expect(pick('고생스레', 0).exampleSentence, isNot(contains('‘고생스레’')));
    expect(pick('고집스레', 0).exampleSentence, isNot(contains('‘고집스레’')));
    expect(pick('골목골목이', 0).exampleSentence, isNot(contains('‘골목골목이’')));
    expect(pick('공연히', 2).exampleSentence, isNot(contains('‘공연히’')));
    expect(pick('과다히', 1).exampleSentence, isNot(contains('‘과다히’')));
    expect(pick('과중히', 0).exampleSentence, isNot(contains('‘과중히’')));
    expect(pick('고만큼', 0).exampleSentence, isNot(contains('‘고만큼’')));
    expect(pick('곤지곤지', 0).exampleSentence, isNot(contains('‘곤지곤지’')));
    expect(pick('공적', 1).exampleSentence, isNot(contains('‘공적’')));
    expect(pick('계면쩍다', 0).senseLessons.first.synonym, '겸연쩍다');
    expect(pick('고두밥', 0).senseLessons[1].synonym, '지에밥');
    expect(pick('곰팡이류', 0).senseLessons.first.synonym, '사상균류');
    expect(pick('공짜배기', 0).senseLessons.first.synonym, '공짜');
    expect(pick('과수나무', 0).senseLessons.first.synonym, '과일나무');
    expect(pick('과일나무', 0).senseLessons.first.synonym, '과수나무');
    expect(pick('경유', 2).senseLessons.first.aside, contains('기름'));
    expect(pick('고전', 10).senseLessons.first.aside, contains('명작'));
    expect(pick('계속하다', 1).senseLessons.first.aside, contains('이어'));
    expect(pick('계발하다', 0).senseLessons.first.aside, contains('개발'));
    expect(pick('공대', 5).senseLessons.first.aside, contains('대학'));
    expect(pick('과장', 1).senseLessons.first.aside, contains('부풀'));
    expect(pick('경멸하다', 0).senseLessons.first.aside, isNull);
    for (final lesson in pick('경멸하다', 0).senseLessons) {
      expect(lesson.example, contains('경멸하다'));
    }
  });

  test('high1 words from 과하다 through 굴다리 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final high =
        entries
            .where((entry) => entry.band == KoreanVocabularyTrainingBand.high1)
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(high, hasLength(5030));
    final window = high.skip(600).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '과하다|1');
    expect(keys.last, '굴다리|0');
    expect(high[800].word, '굴뚝같다');
    expect(high[800].homonymNumber, 0);
    expect(KoreanVocabularySenseLessons.batchKeys[12534], '과하다|1');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(12534).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 43);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('관계하다', 0).senseLessons, hasLength(3));
    expect(pick('관헌', 0).senseLessons, hasLength(3));
    expect(pick('교군', 2).senseLessons, hasLength(3));
    expect(pick('구김', 0).senseLessons, hasLength(3));
    expect(pick('구김새', 0).senseLessons, hasLength(3));
    expect(pick('구물구물', 0).senseLessons, hasLength(3));
    expect(pick('군소리하다', 0).senseLessons, hasLength(3));
    for (final lesson in pick('구깃구깃', 0).senseLessons) {
      expect(lesson.example, contains('‘구깃구깃’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    for (final lesson in pick('구물구물', 0).senseLessons) {
      expect(lesson.example, contains('‘구물구물’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    for (final lesson in pick('구질구질', 0).senseLessons) {
      expect(lesson.example, contains('‘구질구질’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    expect(pick('관대히', 0).exampleSentence, isNot(contains('‘관대히’')));
    expect(pick('광범히', 0).exampleSentence, isNot(contains('‘광범히’')));
    expect(pick('괜스레', 0).exampleSentence, isNot(contains('‘괜스레’')));
    expect(pick('괴이히', 0).exampleSentence, isNot(contains('‘괴이히’')));
    expect(pick('구부정히', 0).exampleSentence, isNot(contains('‘구부정히’')));
    expect(pick('구슬피', 0).exampleSentence, isNot(contains('‘구슬피’')));
    expect(pick('구차히', 0).exampleSentence, isNot(contains('‘구차히’')));
    expect(pick('구태여', 0).exampleSentence, isNot(contains('‘구태여’')));
    expect(pick('괴춤', 0).senseLessons.first.synonym, '고의춤');
    expect(pick('과하다', 1).senseLessons.first.aside, contains('지나친'));
    expect(pick('관리', 1).senseLessons.first.aside, contains('보살'));
    expect(pick('교목', 1).senseLessons.first.aside, contains('나무'));
    expect(pick('국기', 2).senseLessons.first.aside, contains('깃발'));
    expect(pick('국사', 5).senseLessons.first.aside, contains('한국사'));
    expect(pick('관점', 0).senseLessons.first.aside, isNull);
    expect(pick('관점', 0).exampleSentence, '같은 사건도 관점에 따라 다르게 해석될 수 있다.');
    for (final lesson in pick('과하다', 1).senseLessons) {
      expect(lesson.example, contains('과하다'));
    }
  });

  test('high1 words from 굴뚝같다 through 긴밀히 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final high =
        entries
            .where((entry) => entry.band == KoreanVocabularyTrainingBand.high1)
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(high, hasLength(5030));
    final window = high.skip(800).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '굴뚝같다|0');
    expect(keys.last, '긴밀히|0');
    expect(high[1000].word, '긴요하다');
    expect(high[1000].homonymNumber, 0);
    expect(KoreanVocabularySenseLessons.batchKeys[12734], '굴뚝같다|0');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(12734).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 51);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('궁도', 1).senseLessons, hasLength(3));
    expect(pick('궁하다', 0).senseLessons, hasLength(3));
    expect(pick('귀먹다', 0).senseLessons, hasLength(3));
    expect(pick('그러안다', 0).senseLessons, hasLength(3));
    expect(pick('그러쥐다', 0).senseLessons, hasLength(3));
    expect(pick('그릇', 2).senseLessons, hasLength(3));
    expect(pick('그윽이', 0).senseLessons, hasLength(3));
    expect(pick('극단', 1).senseLessons, hasLength(3));
    expect(pick('글월', 0).senseLessons, hasLength(3));
    expect(pick('기거하다', 2).senseLessons, hasLength(3));
    expect(pick('기원', 4).senseLessons, hasLength(3));
    expect(pick('극명하다', 0).senseLessons, hasLength(2));
    expect(pick('기웃하다', 0).senseLessons, hasLength(2));
    expect(pick('기왕', 0).senseLessons, hasLength(2));
    for (final lesson in pick('그릇', 2).senseLessons) {
      expect(lesson.example, contains('‘그릇’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    for (final lesson in pick('근질근질', 0).senseLessons) {
      expect(lesson.example, contains('‘근질근질’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    expect(pick('그만저만', 0).exampleSentence, contains('‘그만저만’은'));
    expect(pick('그만저만', 0).senseLessons.first.gloss, endsWith('모양입니다.'));
    expect(pick('글썽', 0).exampleSentence, contains('‘글썽’은'));
    expect(pick('글썽', 0).senseLessons.first.gloss, endsWith('모양입니다.'));
    expect(pick('그런', 2).exampleSentence, contains('‘그런’은'));
    expect(pick('그런저런', 0).exampleSentence, contains('‘그런저런’은'));
    expect(pick('그런저런', 0).senseLessons.first.gloss, endsWith('말입니다.'));
    expect(pick('굴뚝같이', 0).exampleSentence, isNot(contains('‘굴뚝같이’')));
    expect(pick('궁금히', 0).exampleSentence, isNot(contains('‘궁금히’')));
    expect(pick('귀중히', 0).exampleSentence, isNot(contains('‘귀중히’')));
    expect(pick('그윽이', 0).exampleSentence, isNot(contains('‘그윽이’')));
    expect(pick('극성스레', 0).exampleSentence, isNot(contains('‘극성스레’')));
    expect(pick('근근이', 0).exampleSentence, isNot(contains('‘근근이’')));
    expect(pick('근심스레', 0).exampleSentence, isNot(contains('‘근심스레’')));
    expect(pick('긴급히', 0).exampleSentence, isNot(contains('‘긴급히’')));
    expect(pick('긴밀히', 0).exampleSentence, isNot(contains('‘긴밀히’')));
    expect(pick('기왕', 0).exampleSentence, isNot(contains('‘기왕’')));
    expect(pick('극형', 2).senseLessons.first.synonym, '사형');
    expect(pick('그렁거리다', 0).senseLessons.first.synonym, '그르렁거리다');
    expect(pick('글월', 0).senseLessons[1].synonym, '편지');
    expect(pick('글월', 0).senseLessons[2].synonym, '글자');
    expect(pick('굴뚝같다', 0).senseLessons.first.aside, contains('굴뚝'));
    expect(pick('귀경', 3).senseLessons.first.aside, contains('구경'));
    expect(pick('긋다', 2).senseLessons.first.aside, contains('줄'));
    expect(pick('기억하다', 1).senseLessons.first.aside, contains('지난'));
    expect(pick('기술', 3).senseLessons.first.aside, contains('재주'));
    expect(pick('권', 2).senseLessons.first.aside, contains('책'));
    expect(pick('금주', 6).senseLessons.first.aside, contains('이번 주'));
    expect(pick('급수', 3).senseLessons.first.aside, contains('단계'));
    expect(pick('근거', 0).senseLessons.first.aside, isNull);
    expect(pick('근거', 0).exampleSentence, '그 주장을 뒷받침하는 근거로 통계 자료를 제시했다.');
    for (final lesson in pick('굴뚝같다', 0).senseLessons) {
      expect(lesson.example, contains('굴뚝같다'));
    }
  });

  test('high1 words from 긴요하다 through 날품 have one example per sense', () async {
    final entries = await KoreanVocabularyTrainingRepository.load();
    final high =
        entries
            .where((entry) => entry.band == KoreanVocabularyTrainingBand.high1)
            .toList()
          ..sort((a, b) {
            final word = a.word.compareTo(b.word);
            if (word != 0) return word;
            final number = a.homonymNumber.compareTo(b.homonymNumber);
            return number != 0 ? number : a.id.compareTo(b.id);
          });
    expect(high, hasLength(5030));
    final window = high.skip(1000).take(200).toList();
    final keys = window
        .map((entry) => '${entry.word}|${entry.homonymNumber}')
        .toList();
    expect(window, hasLength(200));
    expect(keys.first, '긴요하다|0');
    expect(keys.last, '날품|0');
    expect(high[1200].word, '날품팔이');
    expect(high[1200].homonymNumber, 0);
    expect(KoreanVocabularySenseLessons.batchKeys[12934], '긴요하다|0');
    expect(KoreanVocabularySenseLessons.batchKeys.last, '날품|0');
    expect(
      KoreanVocabularySenseLessons.batchKeys.skip(12934).take(200).toList(),
      keys,
    );

    final broken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|\. |[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    final glossBroken = RegExp(
      r'[\[\]「」<>→*Å]|등재 예정|(?:[가-힣]\d{2})|[一-龥\u3400-\u4DBF\uF900-\uFAFF]',
    );
    var multi = 0;
    for (final entry in window) {
      expect(entry.senseLessons, isNotEmpty, reason: entry.word);
      if (entry.senseLessons.length > 1) multi += 1;
      expect(entry.exampleSentence, entry.senseLessons.first.example);
      for (final lesson in entry.senseLessons) {
        expect(lesson.gloss.trim(), isNotEmpty, reason: entry.word);
        expect(
          lesson.gloss.endsWith('니다.') || lesson.gloss.endsWith('합니다.'),
          isTrue,
          reason: lesson.gloss,
        );
        expect(lesson.example.endsWith('.'), isTrue, reason: lesson.example);
        expect(
          _containsHeadword(lesson.example, entry.word),
          isTrue,
          reason: '${entry.word} ${lesson.example}',
        );
        expect(
          broken.hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(
          glossBroken.hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          lesson.example.endsWith('함.') ||
              lesson.example.endsWith('음.') ||
              lesson.example.endsWith('임.'),
          isFalse,
          reason: lesson.example,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.gloss),
          isFalse,
          reason: lesson.gloss,
        );
        expect(
          RegExp(r'\d').hasMatch(lesson.example),
          isFalse,
          reason: lesson.example,
        );
        expect(lesson.gloss.contains('아니라'), isFalse, reason: lesson.gloss);
        expect(lesson.example.contains('아니라'), isFalse, reason: lesson.example);
        expect(lesson.gloss.contains('피동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('사동사'), isFalse, reason: lesson.gloss);
        expect(lesson.gloss.contains('준말'), isFalse, reason: lesson.gloss);
        if (lesson.synonym != null) {
          expect(
            RegExp(r'\d').hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            lesson.synonym!.contains('아니라'),
            isFalse,
            reason: lesson.synonym,
          );
          expect(
            broken.hasMatch(lesson.synonym!),
            isFalse,
            reason: lesson.synonym,
          );
        }
        expect(
          lesson.aside == null || !RegExp(r'\d').hasMatch(lesson.aside!),
          isTrue,
          reason: lesson.aside,
        );
        expect(
          lesson.aside == null || !lesson.aside!.contains('아니라'),
          isTrue,
          reason: lesson.aside,
        );
      }
      if (entry.senseLessons.length > 1) {
        for (final lesson in entry.senseLessons.skip(1)) {
          expect(lesson.aside, isNull, reason: entry.word);
        }
      }
    }
    expect(multi, 68);

    KoreanVocabularyTrainingEntry pick(String word, int number) {
      return window.firstWhere(
        (entry) => entry.word == word && entry.homonymNumber == number,
      );
    }

    expect(pick('까막눈', 0).senseLessons, hasLength(3));
    expect(pick('까물거리다', 0).senseLessons, hasLength(3));
    expect(pick('깔아뭉개다', 0).senseLessons, hasLength(3));
    expect(pick('꺾어지다', 0).senseLessons, hasLength(6));
    expect(pick('껄끄럽다', 0).senseLessons, hasLength(3));
    expect(pick('꼬장꼬장', 0).senseLessons, hasLength(3));
    expect(pick('꿀떡', 2).senseLessons, hasLength(3));
    expect(pick('꿀리다', 1).senseLessons, hasLength(4));
    expect(pick('꿈같다', 0).senseLessons, hasLength(3));
    expect(pick('꿈같이', 0).senseLessons, hasLength(3));
    expect(pick('꾸기다', 0).senseLessons, hasLength(3));
    expect(pick('꾸물꾸물', 0).senseLessons, hasLength(3));
    expect(pick('끌어가다', 0).senseLessons, hasLength(3));
    expect(pick('날치기', 0).senseLessons, hasLength(3));
    expect(pick('나들다', 0).senseLessons, hasLength(3));
    expect(pick('나앉다', 0).senseLessons, hasLength(3));
    expect(pick('끔찍스럽다', 0).senseLessons, hasLength(3));
    expect(pick('꽝꽝', 0).senseLessons, hasLength(4));
    for (final lesson in pick('꽝꽝', 0).senseLessons) {
      expect(lesson.example, contains('‘꽝꽝’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    for (final lesson in pick('꿀떡', 2).senseLessons) {
      expect(lesson.example, contains('‘꿀떡’은'));
      expect(lesson.gloss, endsWith('모양입니다.'));
    }
    expect(pick('까딱하면', 0).exampleSentence, contains('‘까딱하면’은'));
    expect(pick('난생', 1).exampleSentence, contains('‘난생’은'));
    expect(pick('끼룩끼룩', 1).exampleSentence, contains('‘끼룩끼룩’은'));
    expect(pick('길길이', 0).exampleSentence, isNot(contains('‘길길이’')));
    expect(pick('깐깐히', 0).exampleSentence, isNot(contains('‘깐깐히’')));
    expect(pick('꿈같이', 0).exampleSentence, isNot(contains('‘꿈같이’')));
    expect(pick('끄떡없이', 0).exampleSentence, isNot(contains('‘끄떡없이’')));
    expect(pick('끝끝내', 0).exampleSentence, isNot(contains('‘끝끝내’')));
    expect(pick('까짓것', 0).exampleSentence, isNot(contains('‘까짓것’')));
    expect(pick('나절', 1).exampleSentence, isNot(contains('‘나절’')));
    expect(pick('깜빡이', 0).senseLessons.first.synonym, '방향 지시등');
    expect(pick('끼룩끼룩', 1).senseLessons.first.synonym, '끼루룩끼루룩');
    expect(pick('꼬락서니', 0).senseLessons.first.synonym, '꼴');
    expect(pick('끝끝내', 0).senseLessons.first.synonym, '끝내');
    expect(pick('꽁지깃', 0).senseLessons[1].synonym, '꽁지');
    expect(pick('긴하다', 0).senseLessons.first.aside, contains('긴요'));
    expect(pick('낙관', 1).senseLessons.first.aside, contains('밝게'));
    expect(pick('난색', 2).senseLessons.first.aside, contains('빛깔'));
    expect(pick('난생', 1).senseLessons.first.aside, contains('알'));
    expect(pick('꼽추', 0).senseLessons.first.aside, contains('척추'));
    for (final lesson in pick('긴요하다', 0).senseLessons) {
      expect(lesson.example, contains('긴요하다'));
    }
  });
}

bool _batchim(String word) {
  for (final code in word.runes.toList().reversed) {
    if (code < 0xAC00 || code > 0xD7A3) continue;
    return (code - 0xAC00) % 28 != 0;
  }
  return false;
}

KoreanVocabularyTrainingEntry _homeworkWord(String word) {
  return KoreanVocabularyTrainingEntry(
    id: 'hw-$word',
    band: KoreanVocabularyTrainingBand.elementary5to6,
    word: word,
    meaning: '$word의 뜻.',
    partOfSpeech: '명사',
    source: '시험',
  );
}

// Edited usage sentences conjugate -하다 rather than repeating the citation form.
bool _containsHeadword(String sentence, String word) {
  if (sentence.contains(word)) return true;
  if (!word.endsWith('하다') || word.length <= 2) return false;
  final stem = RegExp.escape(word.substring(0, word.length - 2));
  return RegExp('${stem}(?:하|했|한|할|해|되|됐|된|될|돼)').hasMatch(sentence);
}
