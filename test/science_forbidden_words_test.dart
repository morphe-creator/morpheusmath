import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 학생 화면에 나가는 과학 글(맵 노드 제목·부제·목표, 개념 쪽, 연습·심화 문항,
/// 핵심 기억, 암기 퀴즈)에서 개발자 메모어를 막는 「래칫」 테스트.
///
/// - 1단계(절대 금지): 위반이 [_tier1Exceptions] 밖에 있으면 실패한다.
///   예외 목록에서 위반이 사라진 항목이 남아 있어도 실패한다(예외는 줄어들기만 한다).
/// - 2단계(본문 금지·「더 알고 싶다면」 상자 허용): 식 문구는 지금은 기록만 하고,
///   위반 출처 수가 [_tier2Baseline]을 넘으면 실패한다.
///
/// 출처 키: `level:<id>` / `page:<주제id>#<쪽 번호(0부터)>` / `memory:<주제id>` /
/// `item:<문항id>`.
void main() {
  // 1단계 금지어. 라벨은 로그용(ASCII).
  final tier1 = <String, RegExp>{
    'jokbo': RegExp('족보'),
    'y2015': RegExp('2015'),
    'y2022': RegExp('2022'),
    'bongil': RegExp('본길'),
    'yeopgil': RegExp('옆길'),
    'homework': RegExp('숙제'),
    'curriculum': RegExp('교육과정'),
    'mid1': RegExp('중1|중학교 ?1학년'),
    'node_star': RegExp('(?<![가-힣])(?:이|다음|옆|뒤|이웃) 별(?!자리|빛|똥)'),
    'speaker': RegExp('[흑은]설\\s*:'),
    'easy_follow': RegExp('쉽게 ?따라'),
    'todo': RegExp('TODO|임시|샘플'),
    'app_word': RegExp('(?<![가-힣])앱'),
    'hanja': RegExp('[\u4e00-\u9fff]'),
  };
  // 2단계: 식 문구.
  final tier2 = <String, RegExp>{
    'f_ma': RegExp('F\\s*=\\s*ma'),
    'q_cm': RegExp('Q\\s*=\\s*cm'),
    'pv': RegExp('PV\\s*='),
    'fb': RegExp('Fb\\s*=|ρVg'),
    'pascal': RegExp('\\d\\s*Pa\\b|파스칼'),
    'mol': RegExp('몰수'),
    'kelvin': RegExp('켈빈|절대\\s*0도'),
    'g10': RegExp('g\\s*=\\s*10'),
  };

  Map<String, String> collect() {
    final texts = <String, String>{};
    final topics = <String>{};
    for (final level in PhysicsForest.allLevels) {
      texts['level:${level.id}'] =
          '${level.titleKo}\n${level.subtitleKo}\n${level.goalKo}';
      if (!level.isLab) topics.add(PhysicsForest.topicIdOf(level.id));
      if (level.isQuiz) {
        for (final item in PhysicsCurriculumPractice.forLevelId(level.id)) {
          texts['item:${item.id}'] = _itemText(item);
        }
      }
    }
    for (final topic in topics) {
      final pages = PhysicsCurriculumPages.forTopic(topic);
      for (var i = 0; i < pages.length; i++) {
        final p = pages[i];
        texts['page:$topic#$i'] =
            '${p.title}\n${p.points}\n${p.story}\n${p.glossary ?? ''}\n${p.steps.join(' ')}';
      }
      final memory = ScienceMemoryPacks.forTopic(topic);
      if (memory != null) {
        texts['memory:$topic'] = [
          ...memory.formulas,
          ...memory.examples,
          ...memory.mustRemember,
        ].join('\n');
        for (final quiz in memory.quizzes) {
          texts['item:${quiz.id}'] = _itemText(quiz);
        }
      }
    }
    return texts;
  }

  test('1단계 금지어는 예외 목록 밖에 없고, 예외는 남은 위반만 가진다', () {
    final texts = collect();
    final found = <String, Set<String>>{};
    texts.forEach((key, text) {
      tier1.forEach((label, re) {
        if (re.hasMatch(text)) found.putIfAbsent(key, () => {}).add(label);
      });
    });
    final unexpected = [
      for (final e in found.entries)
        if (!_tier1Exceptions.containsKey(e.key)) '${e.key} ${e.value.toList()..sort()}',
    ]..sort();
    final stale = [
      for (final key in _tier1Exceptions.keys)
        if (!found.containsKey(key)) key,
    ]..sort();
    // ignore: avoid_print
    print('science forbidden tier1: sources=${found.length} exceptions=${_tier1Exceptions.length}');
    for (final line in unexpected) {
      // ignore: avoid_print
      print('forbidden-violation $line');
    }
    expect(unexpected, isEmpty, reason: '예외 밖 1단계 금지어 위반');
    expect(stale, isEmpty, reason: '위반이 사라졌으니 예외 목록에서 지울 항목');
    for (final entry in _tier1Exceptions.entries) {
      expect(entry.value.trim(), isNotEmpty, reason: '${entry.key} 예외에 사유 필요');
    }
  });

  test('2단계 식 문구는 현재 위반 수를 넘지 않는다(기록만)', () {
    final texts = collect();
    final byLabel = <String, int>{};
    var sources = 0;
    texts.forEach((key, text) {
      var hit = false;
      tier2.forEach((label, re) {
        if (re.hasMatch(text)) {
          byLabel[label] = (byLabel[label] ?? 0) + 1;
          hit = true;
        }
      });
      if (hit) sources++;
    });
    // ignore: avoid_print
    print('science forbidden tier2: sources=$sources byLabel=$byLabel');
    expect(sources, lessThanOrEqualTo(_tier2Baseline));
  });
}

String _itemText(SciencePredictItem item) =>
    '${item.question}\n${item.choices.join('\n')}\n${item.why}\n${item.whyPoints ?? ''}';

/// 2단계 위반 출처 수의 기준선. 줄어들면 값을 낮춘다.
const int _tier2Baseline = 74;

/// 1단계 위반 예외(출처 키 → 사유). 단원이 재작성되면 지운다. 늘리면 안 된다.
const Map<String, String> _tier1Exceptions = {
  'item:B-ANIMAL-01-P-26':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:B-PLANT-01-P-26':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:B-PLANT-01-P-32':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:E-OCEAN-01-M-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:E-OCEAN-01-P-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-EM-01-P-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-EM-03-M-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-EM-06-M-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-EM-06-P-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-ME-C2-02-A-4':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-ME-EN-01-A-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-ME-EN-03-P-1':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-ME-EN-04-P-1':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'item:P-WV-01-P-3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'level:B-ANIMAL-01-T':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'level:P-ME-P1-04-P':
      '한자 표기(고등 단원) — 해당 단원 재작성 때 확인·제거',
  'memory:B-ANIMAL-01':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:E-OCEAN-01':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:E-STAR-01':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-EM-03':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-ME-C2-01':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-ME-C2-03':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-ME-EN-01':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-ME-EN-02':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-TH-P1-01':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'memory:P-WV-03':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:B-ANIMAL-01#10':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:B-ANIMAL-01#8':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:B-GENE-01#1':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:B-GENE-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:B-NERVE-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:B-PLANT-01#8':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:C-ATOM-01#10':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:C-PROP-01#11':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:C-RXN-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:E-GEO-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:E-OCEAN-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:E-STAR-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-EM-01#4':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-EM-02#4':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-EM-04#4':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-EM-05#4':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-EM-P1-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-EM-P1-02#1':
      '한자 표기(고등 단원) — 해당 단원 재작성 때 확인·제거',
  'page:P-ME-C2-01#5':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-C2-02#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-C2-02#5':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-C2-05#0':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-C2-05#5':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-C2-05#8':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-C2-06#7':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-EN-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-EN-04#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-P1-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-ME-P1-01#4':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-TH-P1-01#2':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-WV-01#3':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
  'page:P-WV-02#5':
      '중1 범위 밖(중2·중3·고등) 단원 — 해당 단원 재작성 때 제거',
};
