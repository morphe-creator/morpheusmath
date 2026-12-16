import 'package:morpheusmath/features/science/data/mech_energy/ey_mock_i.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_mock_ii.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_mock_iii.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_plain_text.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_01a.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_01b.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_02a.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_02b.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_03a.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_03b.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_04a.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_04b.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_05.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_06.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_07.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_08a.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_08b.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_09.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_10.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_11.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_12_reviewed.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_13.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_14.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_15.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_16.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 연습을 마친 뒤 숙제 등에 연결할 자리(지금은 비워 둔다).
typedef EyPracticeCompleted =
    void Function(String levelId, int correct, int total);

/// 노드 종류. 개념(-T) · 기본 연습(-B) · 유형 연습(-P) · 통합 모의(P-EY-I/II/III-M1·M2).
enum EyNodeKind { concept, basic, type, mock }

/// 『역학과 에너지』 존. 과학학습소에서 「물리」 옆 별도 갈래로 보인다.
/// ID는 `P-EY-`만 쓴다. 기존 힘역학(`P-ME-*`) 존·진도와 섞지 않는다.
///
/// 연습 노드 ID 규칙: 기본 10문항은 `P-EY-xx-B`, 유형 문항은 `P-EY-xx-P`.
/// `-T`는 개념 노드가 쓰므로 유형은 기존 연습 ID(`-P`)를 그대로 이어 쓴다.
/// 기본·유형을 한 번에 풀던 예전 `-P` 기록은 [migrateSplitPractice]가 `-B`로도 옮긴다.
/// 대단원 하나 = 지도 존 하나. 존 제목은 모두 「역학과 에너지」이고 부제가 대단원 이름이다.
class EyGroup {
  const EyGroup({
    required this.zoneId,
    required this.roman,
    required this.subtitle,
    required this.unitIndex,
    required this.units,
    required this.mocks,
  });

  final String zoneId;

  /// Ⅰ·Ⅱ·Ⅲ
  final String roman;

  /// 대단원 이름(시공간과 운동 등).
  final String subtitle;

  /// 레벨 공통 버킷. 존 안 순서는 배열 순서다.
  final int unitIndex;
  final List<EyUnit> units;

  /// 대단원 통합 모의(단원을 모두 마친 뒤).
  final List<EyMock> mocks;
}

class MechEnergyCatalog {
  MechEnergyCatalog._();

  /// 대단원 Ⅰ 존(처음 만든 존이라 ID를 그대로 둔다).
  static const zoneId = 'mech-energy';
  static const zoneTitle = '역학과 에너지';
  static const zoneSubtitle = '시공간과 운동';
  static const zoneAccent = 0xFF7986CB;

  /// 대단원 Ⅰ 레벨 공통 버킷(지침서 §1-3-16).
  static const unitIndex = 21;

  /// 통합 모의 한 회의 문항 수(칸 수).
  static const mockQuestionCount = 20;

  /// 숙제 연결 훅. 지금은 null.
  static EyPracticeCompleted? onPracticeCompleted;

  /// 대단원(지도 순서).
  static final List<EyGroup> groups = List.unmodifiable([
    const EyGroup(
      zoneId: zoneId,
      roman: 'Ⅰ',
      subtitle: zoneSubtitle,
      unitIndex: unitIndex,
      units: [
        eyUnit01A,
        eyUnit01B,
        eyUnit02A,
        eyUnit02B,
        eyUnit03A,
        eyUnit03B,
        eyUnit04A,
        eyUnit04B,
        eyUnit05,
        eyUnit06,
      ],
      mocks: [eyMockI1, eyMockI2],
    ),
    const EyGroup(
      zoneId: 'mech-energy-heat',
      roman: 'Ⅱ',
      subtitle: '열과 에너지',
      unitIndex: 22,
      units: [eyUnit07, eyUnit08A, eyUnit08B, eyUnit09, eyUnit10, eyUnit11],
      mocks: [eyMockII1, eyMockII2],
    ),
    EyGroup(
      zoneId: 'mech-energy-wave',
      roman: 'Ⅲ',
      subtitle: '탄성파와 소리',
      unitIndex: 23,
      units: [reviewedEyUnit12, eyUnit13, eyUnit14, eyUnit15, eyUnit16],
      mocks: [eyMockIII1, eyMockIII2],
    ),
  ]);

  static List<String> get zoneIds => [for (final g in groups) g.zoneId];

  static bool isEyZone(String id) => zoneIds.contains(id);

  /// 앱에 입력된 학습 단위(지도 순서, 대단원 Ⅰ→Ⅲ).
  static List<EyUnit> get units => [for (final g in groups) ...g.units];

  /// 통합 모의 전체.
  static List<EyMock> get mocks => [for (final g in groups) ...g.mocks];

  static bool isEyLevel(String levelId) => levelId.startsWith('P-EY-');

  static String topicOf(String levelId) {
    if (levelId.endsWith('-T') ||
        levelId.endsWith('-B') ||
        levelId.endsWith('-P')) {
      return levelId.substring(0, levelId.length - 2);
    }
    return levelId;
  }

  static EyNodeKind? kindOf(String levelId) {
    if (mockFor(levelId) != null) return EyNodeKind.mock;
    if (unitFor(levelId) == null) return null;
    if (levelId.endsWith('-T')) return EyNodeKind.concept;
    if (levelId.endsWith('-B')) return EyNodeKind.basic;
    if (levelId.endsWith('-P')) return EyNodeKind.type;
    return null;
  }

  static EyUnit? unitFor(String levelId) {
    final topic = topicOf(levelId);
    for (final u in units) {
      if (u.topicId == topic) return u;
    }
    return null;
  }

  static EyMock? mockFor(String levelId) {
    for (final m in mocks) {
      if (m.id == levelId) return m;
    }
    return null;
  }

  /// 레벨이 속한 대단원.
  static EyGroup? groupOf(String levelId) {
    for (final g in groups) {
      if (g.mocks.any((m) => m.id == levelId)) return g;
      final topic = topicOf(levelId);
      if (g.units.any((u) => u.topicId == topic)) return g;
    }
    return null;
  }

  static List<ScienceLevel> levelsOf(EyGroup g) => [
    for (final u in g.units) ...[
      ScienceLevel(
        id: '${u.topicId}-T',
        unitIndex: g.unitIndex,
        kind: ScienceNodeKind.theory,
        titleKo: u.title,
        subtitleKo:
            '요점과 문답 ${u.sections.length}쪽 · 개념 문제 ${u.conceptItems.length}',
        goalKo: '요점을 보고 문답을 읽은 뒤 개념 문제로 확인한다.',
        playable: true,
        schoolStage: ScienceSchoolStage.high,
        domainKo: zoneTitle,
        unitTitleKo: u.title,
      ),
      ScienceLevel(
        id: '${u.topicId}-B',
        unitIndex: g.unitIndex,
        kind: ScienceNodeKind.practice,
        titleKo: u.title,
        subtitleKo: '기본 문제 ${u.basicItems.length}',
        goalKo: '기본 문제를 풀고 해설로 확인한다.',
        playable: true,
        schoolStage: ScienceSchoolStage.high,
        domainKo: zoneTitle,
        unitTitleKo: u.title,
      ),
      ScienceLevel(
        id: '${u.topicId}-P',
        unitIndex: g.unitIndex,
        kind: ScienceNodeKind.practice,
        titleKo: u.title,
        subtitleKo: '유형 문제 ${u.typeItems.length}',
        goalKo: '유형 문제를 풀고 해설로 확인한다.',
        playable: true,
        schoolStage: ScienceSchoolStage.high,
        domainKo: zoneTitle,
        unitTitleKo: u.title,
      ),
    ],
    for (final m in g.mocks)
      ScienceLevel(
        id: m.id,
        unitIndex: g.unitIndex,
        kind: ScienceNodeKind.exam,
        titleKo: m.title,
        subtitleKo: '통합 모의 $mockQuestionCount문항',
        goalKo: '${g.subtitle} 전체를 섞어 풀고 해설로 확인한다.',
        playable: true,
        schoolStage: ScienceSchoolStage.high,
        domainKo: zoneTitle,
        unitTitleKo: m.title,
      ),
  ];

  /// 같은 대단원 안의 레벨 ID(지도 순서). 다음 노드 안내에 쓴다.
  static List<String> levelIdsWith(String levelId) {
    final g = groupOf(levelId);
    if (g == null) return const [];
    return [for (final l in levelsOf(g)) l.id];
  }

  /// 대단원 Ⅰ 레벨(예전 이름 유지).
  static List<ScienceLevel> get levels => levelsOf(groups.first);

  static ScienceMapZone zoneOf(EyGroup g) => ScienceMapZone(
    id: g.zoneId,
    titleKo: zoneTitle,
    subtitleKo: g.subtitle,
    accentValue: zoneAccent,
    levels: levelsOf(g),
  );

  /// 대단원 Ⅰ 존(예전 이름 유지).
  static ScienceMapZone get zone => zoneOf(groups.first);

  /// 대단원 Ⅰ·Ⅱ·Ⅲ 존.
  static List<ScienceMapZone> get zones => [for (final g in groups) zoneOf(g)];

  /// 과학 모의시험(범위 「역학과 에너지 · 대단원 이름」) 문항 풀.
  /// [zoneId]를 주면 그 대단원의 통합 모의만, 없으면 전체.
  ///
  /// 통합 모의 은행의 변형 문항을 모두 쓴다. 그림 문항은 [도형 보기] 팝업 칸에
  /// 그림을 두고(본문 인라인 없음), 수식은 글자 표기(√, ², 분수 /)로 바꾼다.
  static List<SciencePredictItem> examPool([String? zoneId]) => [
    for (final g in groups)
      if (zoneId == null || g.zoneId == zoneId)
        for (final m in g.mocks)
          for (final i in m.allItems) _examItem(m, i),
  ];

  /// 그림 문항은 본문에 그리지 않고 [도형 보기] 팝업 칸에 그림과 설명(글자 표기)을 둔다.
  static SciencePredictItem _examItem(EyMock m, EyItem i) {
    final fig = i.figureId == null ? null : m.figures[i.figureId];
    return SciencePredictItem(
      id: '${m.id}-${i.id}',
      question: EyPlainText.of(i.stem),
      choices: [for (final c in i.choices) EyPlainText.of(c)],
      correctIndex: i.correctIndex,
      why: EyPlainText.of(i.solution),
      wrongReasons: [
        for (final r in i.wrongReasons) r == null ? null : EyPlainText.of(r),
      ],
      popupFigureAsset: fig?.asset,
      popupFigureCaption: fig == null ? '' : EyPlainText.of(fig.caption),
      choiceImageAssets: i.hasChoiceFigures
          ? [for (final c in i.choiceFigureIds) m.figures[c]?.asset ?? '']
          : null,
    );
  }

  /// 기본·유형을 한 노드에서 풀던 예전 `-P` 기록을 `-B`에도 남긴다(한 번만).
  ///
  /// 예전 기록은 문항 수가 유형 문항 수보다 많다(기본 10 + 유형). 그런 기록이 있고
  /// `-B` 기록이 없으면 같은 성적을 `-B`에 쓴다. 바뀐 것이 있으면 true.
  static Future<bool> migrateSplitPractice(
    ScienceScoreRepository scores,
  ) async {
    var changed = false;
    for (final u in units) {
      final legacy = scores.bestFor('${u.topicId}-P');
      if (legacy == null || legacy.total <= u.typeItems.length) continue;
      if (scores.bestFor('${u.topicId}-B') != null) continue;
      await scores.savePracticeBest(
        levelId: '${u.topicId}-B',
        correct: legacy.correct,
        total: legacy.total,
      );
      changed = true;
    }
    return changed;
  }
}
