import 'dart:math' show Random;

import '../presentation/cell_metabolism/photosynthesis_walkthrough.dart';
import '../presentation/cell_metabolism/tca_walkthrough.dart';
import '../presentation/science_classroom_palette.dart';
import '../presentation/science_math_unit_map.dart';
import '../presentation/widgets/induction_energy_dialog.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart'
    show registerSocialConceptFigures;
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/revised_classroom_result.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/live_practice_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics1_motion_screen.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

const physics22Assets = 'assets/science/physics_2022/';
const eq22PreviewAssets = 'assets/science/eq22_preview/';
const earthSystemScience22Assets = 'assets/science/earth_system_science_2022/';
const _earthSystemScience22Titles = [
  '첫 바다의 단서: 뜨거운 지구에 물이 모이기까지',
  '사라진 웅덩이와 녹슨 바다: 물·탄소·산소의 긴 여행',
  '바다에 새겨진 줄무늬와 섬의 행렬: 판과 플룸',
  '화산이 남긴 암석 장부: 흐름과 구멍과 쌓인 층',
  '지구를 훑은 흔들림: 지진파가 그린 내부 지도',
  '바람과 비스듬히 가는 바다: 에크만 수송과 지형류',
  '파도가 얕은 곳에 오면: 심해파와 천해파',
  '바닷물이 해안을 넘을 때: 지진해일과 폭풍해일',
  '항구마다 다른 물때: 조석 자료 읽기',
  '대기의 보이지 않는 필터: 선택적 흡수와 생명',
  '지구 가계부의 100칸: 복사와 평균 열수지',
  '공기를 들어 올려 보면: 단열변화와 구름',
  '공기가 무거워도 떠 있는 이유: 정역학적 균형',
  '등압선 옆을 달리거나 가로지르는 바람',
  '하늘의 굽은 길이 지상 저기압을 바꾼다',
];

String _earthSystemScience22Id(int i) => 'ESYS22-' + (i + 1).toString().padLeft(2, '0');

const biologicalInheritance22Assets =
    'assets/science/biological_inheritance_2022/';
const _biologicalInheritance22Titles = [
  '형질은 같은데 길은 다를까: 상염색체와 X 염색체',
  '작은 가계도에서 어디까지 알 수 있을까',
  '키를 한 글자로 설명할 수 있을까: 다유전자유전',
  '유전 정보의 차이, 어느 수준에서 생겼을까?',
  '사진 한 장으로 유전물질을 설명할 수 있을까?',
  '같은 유전 정보, 다른 보관 방식: 두 세포의 유전체',
  '복사본마다 원본 한 줄: 반보존적 복제',
  '복사가 아니라 활용: 전사와 번역',
  '세 칸씩 읽으면 뜻이 보여요: 유전 부호',
  '유전 정보가 같아도 쓰는 때가 달라요',
  '한 출발점에서 다른 역할로: 세포 분화',
  '연구가 생활에 닿기까지: 발생 연구의 근거 지도',
  '생명공학의 연대표, 무엇이 달라졌을까?',
  '한 가지 승인이 모두의 답일까?',
  '생명공학이 쓰이는 곳, 어떤 근거를 볼까?',
  '같은 이름보다 확인할 것: LMO와 영향 평가',
  '가능하다고 다 해도 될까? 생명윤리 회의',
];
String _biologicalInheritance22Id(int index) =>
    'BG22-${(index + 1).toString().padLeft(2, '0')}';

const cellMetabolism22Assets = 'assets/science/cell_metabolism_2022/';
const _cellMetabolism22Titles = [
  '탄수화물과 지질: 식물은 무엇을 어떻게 저장할까?',
  '핵산과 단백질: 모양과 역할을 어떻게 구별할까?',
  '세포 소기관: 단백질은 어디를 지나 세포 밖으로 갈까?',
  '핵막의 유무로 보는 두 세포',
  '세포막과 물질 이동: 어느 쪽으로, 무엇을 써서 갈까?',
  '물질대사: 세포는 에너지를 어떻게 주고받을까?',
  '광합성과 세포호흡: 탄소와 에너지를 따로 따라가요',
  '효소: 역할과 활성은 무엇으로 판단할까?',
  '효소의 작용: 기질을 고르고 반응 장벽을 낮춰요',
  '우유는 왜 더 달게 느껴질까: 생활 속 효소',
  '내막은 왜 주름질까: 미토콘드리아의 구조와 일',
  '밤의 잎에서 ATP까지: 세포호흡의 단계 지도',
  '같은 ATP, 두 가지 합성 길',
  '산소호흡과 발효: 해당과정이 계속되는 까닭',
  '엽록체의 안쪽 지도: 빛과 탄소가 만나는 자리',
  '낮에 받은 빛, 밤을 위한 당: 명반응과 캘빈 회로',
  '두 막 위의 공통 원리: 광합성과 세포호흡의 전자전달계',
  '광합성의 증거 지도: 관찰에서 설명으로',
];
String _cellMetabolism22Id(int index) =>
    'CM22-${(index + 1).toString().padLeft(2, '0')}';

const reactionWorld22Assets = 'assets/science/reaction_world_2022/';
const _reactionWorld22Titles = [
  '산과 염기: 이 반응에서 양성자를 주는 쪽은?',
  '이온화 상수: 약산과 약염기의 pH 읽기',
  '중화 적정: pH 곡선에서 당량점 찾기',
  '염의 가수 분해: 소금을 녹였는데 왜 pH가 달라질까?',
  '생체 완충: pH는 왜 크게 흔들리지 않을까?',
  '산화수와 반쪽 반응: 전자는 어디로 갔을까?',
  '화학 전지의 발전: 모양은 달라도 길은 두 개',
  '화학 전지: 어느 쪽에서 전자가 나올까?',
  '전기 분해: 외부 전원으로 어떤 반응을 일으킬까?',
  '생활 속 산화·환원: 전자를 받은 뒤 어디로 넘길까?',
  '작용기: 성분표의 세 물질을 구조로 분류하기',
  '작용기의 변화: 알코올에서 카복실산까지',
  '단위체와 고분자: 짧은 조각이 어떻게 긴 사슬이 될까?',
  '새 물질의 선택: 편리함과 부담을 어떻게 비교할까?',
];
String _reactionWorld22Id(int index) =>
    'RW22-${(index + 1).toString().padLeft(2, '0')}';

const matterEnergy22Assets = 'assets/science/matter_energy_2022/';
const _matterEnergy22Titles = [
  '이상 기체: 겨울 타이어의 압력은 왜 낮아질까?',
  '부분 압력: 같은 공기 속에서 기체마다 얼마만큼 밀까?',
  '분자 사이 힘: 닮은 분자도 끓는점은 왜 다를까?',
  '결정과 비결정: 단단한데 왜 다 같은 결정이 아닐까?',
  '물과 수소 결합: 얼음은 왜 물에 뜰까?',
  '용액 농도: 증기압·끓는점·어는점은 어떻게 달라질까?',
  '삼투: 물을 통과시키는 막이 바꾸는 수위',
  '엔탈피: 반응의 열을 화학식에 적는 법',
  '헤스 법칙: 직접 재기 어려운 열을 다른 길로 구하는 법',
  '엔트로피와 자발성: 변화의 방향과 속도는 달라요',
  '반응 속도: 농도 자료에서 속도식을 찾아요',
  '1차 반응: 농도가 절반이 되는 시간을 읽어요',
  '유효 충돌과 활성화 에너지: 모든 충돌이 반응할까?',
  '반응 속도에 영향을 주는 농도·온도·촉매',
];
String _matterEnergy22Id(int index) =>
    'ME22-${(index + 1).toString().padLeft(2, '0')}';

const _eq22PreviewTitles = [
  '전기장: 손대지 않아도 힘을 예측하는 지도',
  '정전기 유도와 유전분극: 손대지 않은 종이는 왜 끌릴까?',
  '전류의 자기장: 전선 곁의 나침반은 어디를 가리킬까?',
  '움직이는 전하에 작용하는 자기력',
  '전자기 유도와 변압기·인덕터',
  '저항·축전기·인덕터의 에너지',
  '다이오드와 트랜지스터 회로',
  '빛의 간섭과 회절',
  '광학 기기와 수차',
  '편광과 정보 기술',
  '광전효과와 광센서',
  '레이저와 광통신',
  '단일 양자의 이중 슬릿 실험',
  '양자 중첩과 측정',
  '터널 효과와 관련 기술',
  '보어와 현대 원자 모형',
  '별의 핵융합과 스펙트럼',
];

String _eq22Id(int index) => 'EQ22-${(index + 1).toString().padLeft(2, '0')}';
bool _hasEq22Unit(Set<String> assets, int index) {
  final stem = '$eq22PreviewAssets${_eq22Id(index)}';
  return assets.contains('$stem.txt') && assets.contains('$stem.practice.txt');
}

const physics22Titles = [
  '평형과 돌림힘',
  '뉴턴 운동 법칙과 등가속도',
  '작용·반작용과 운동량',
  '일과 역학적 에너지',
  '마찰과 열',
  '열기관과 효율',
  '전기장과 전위차',
  '전기 회로와 소비 전력',
  '축전기',
  '자성체',
  '전류의 자기 작용',
  '전자기 유도',
  '빛의 간섭',
  '굴절과 볼록렌즈',
  '빛과 물질의 이중성',
  '수소 선스펙트럼',
  '에너지띠와 다이오드',
  '특수 상대성 이론',
];

String physics22Id(int index) =>
    'PHY22-${(index + 1).toString().padLeft(2, '0')}';

/// Astra R01: distribute the repeated 1/3/4/5 answer sequence only in the
/// three independently reviewed units. Keep authored bank/worksheet order.
const _r01ScienceShuffleIds = <String>{
  'ME22-13-D03', 'ME22-13-D04', 'ME22-13-P1-03', 'ME22-13-P2-03',
  'RW22-03-D04', 'RW22-03-D05', 'RW22-03-P1-04', 'RW22-03-P2-05',
  'RW22-09-D03', 'RW22-09-D04', 'RW22-09-P1-03', 'RW22-09-P2-03',
};

final _r01OrdinalRef = RegExp(r'[①②③④⑤]|(?:^|[^0-9])[1-5]\s*번(?!째)');

AssessmentItem shuffledR01ScienceOptions(AssessmentItem item, {int round = 0}) {
  final original = item.canonicalSource ?? item;
  final answer = original.correctOption;
  if (!_r01ScienceShuffleIds.contains(original.id) ||
      original.wholeStatementOx ||
      answer == null || answer < 0 || answer >= original.options.length ||
      original.options.length != 5 ||
      (original.optionFeedback.isNotEmpty &&
          original.optionFeedback.length != original.options.length) ||
      [original.prompt, original.explanation, original.hint ?? '',
       ...original.options, ...original.optionFeedback].any(_r01OrdinalRef.hasMatch)) {
    return original;
  }
  var seed = 0;
  for (final c in ('r01-science/'+original.id+'/'+round.toString()).codeUnits) {
    seed = (seed * 131 + c) & 0x7fffffff;
  }
  final order = List<int>.generate(original.options.length, (i) => i)
    ..shuffle(Random(seed));
  return AssessmentItem(
    id: original.id,
    prompt: original.prompt,
    explanation: original.explanation,
    clauses: original.clauses,
    falseClause: original.falseClause,
    correction: original.correction,
    options: List.unmodifiable(order.map((i) => original.options[i])),
    correctOption: order.indexOf(answer),
    material: original.material,
    wholeStatementOx: original.wholeStatementOx,
    optionFeedback: original.optionFeedback.isEmpty
        ? const []
        : List.unmodifiable(order.map((i) => original.optionFeedback[i])),
    hint: original.hint,
    wideMaterial: original.wideMaterial,
    statementContext: original.statementContext,
    phraseChoices: original.phraseChoices,
    falsePhrase: original.falsePhrase,
    canonicalSource: original,
  );
}

const planetSpace22Assets = 'assets/science/planet_space_2022/';
const _planetSpace22Titles = [
  '화성 사진 한 장을 받기까지: 태양계 탐사선과 인공위성',
  '태양이 재채기하면 지구는? 우주 위험을 미리 살피는 기술',
  '줄에 묶인 공처럼: 태양의 중력과 케플러의 세 법칙',
  '명왕성은 왜 행성에서 빠졌을까: 행성과 소천체',
  '보이지 않는 행성을 찾는 법: 외계 행성계 탐사와 생명 가능 지대',
  '햇빛 사진 속 검은 점: 태양의 광구와 대기',
  '손가락이 움직여 보이는 까닭: 별의 거리 재기',
  '밤하늘의 별은 정말 붙어 있을까: 별의 공간 운동',
  '서로 도는 두 별의 저울: 쌍성으로 별의 질량 구하기',
  '밝아졌다 어두워지는 별: 변광성과 초신성',
  '한꺼번에 태어난 별들의 모임: 성단과 우리은하',
  '멀리 있는 가로등이 붉게 보이는 까닭: 성간 티끌과 소광',
  '바깥쪽 별도 느려지지 않는다면: 은하의 회전 속도와 암흑 물질',
  '은하들의 빛에 찍힌 거리의 표시: 외부 은하의 적색 편이 탐사',
  '우주에는 은하가 고르게 흩어져 있을까: 은하의 집단과 거대 구조',
];

String _planetSpace22Id(int i) => 'PAS22-' + (i + 1).toString().padLeft(2, '0');

const climateEcology22Assets = 'assets/science/climate_ecology_2022/';
const _climateEcology22Titles = [
  '오늘 비가 오면 이 동네는 원래 비가 많은 곳일까: 날씨와 기후',
  '방이 더워지면 창문을 여는 것처럼: 기후시스템의 되먹임',
  '벚꽃이 예전보다 일찍 핀다면: 기후변화가 생태계와 생활에 미친 사례',
  '겨울 이불이 두꺼워지면: 기후위기의 원인',
  '컵 속 얼음이 녹으면 물이 넘칠까: 해수면 상승',
  '한 해 비가 하루에 쏟아진다면: 극한 기상',
  '일기 예보와 다른 미래 기후 이야기: 기후변화 시나리오',
  '올해 벚꽃 소식은 언제 왔을까: 꽃의 개화 시기 변화',
  '봄 과수원에서 꿀벌이 줄었다면: 곤충 개체 수 감소',
  '여름 호수 물이 초록빛으로 변했다면: 물꽃과 수생태계',
  '가을인데도 모기가 보인다면: 곤충 매개 감염병',
  '알록달록하던 산호가 하얗게 변했다면: 산호 백화와 바다 사막화',
  '봄 산불이 커지고 논밭이 마른다면: 사막화와 지역의 물 문제',
  '전기 플러그를 뽑는 습관에서 시작하는 탄소중립: 탄소 저감 기술',
  '학교에서 하는 작은 약속: 국제사회의 노력과 시민 참여',
];

String _climateEcology22Id(int i) => 'CEE22-' + (i + 1).toString().padLeft(2, '0');

const scienceHistoryCulture22Assets = 'assets/science/science_history_culture_2022/';
const _scienceHistoryCulture22Titles = [
  '달력과 농사일에서 시작된 과학: 인류 문명과 과학의 탄생',
  '신화 대신 까닭을 묻기 시작하다: 고대 그리스의 과학적 사고',
  '별자리 이름에 아랍어가 남은 까닭: 중세 유럽·중동의 과학',
  '원근법과 해부도가 만난 작업실: 르네상스와 과학혁명',
  '같은 하늘을 보고 다른 그림을 그리다: 과학자의 신념과 세계관',
  '시간과 공간의 기준이 흔들리다: 현대 과학과 사회문화의 변화',
  '생각이 부딪힐 때 과학이 자란다: 과학자들의 논쟁과 의사소통 규범',
  '미술관과 다리 속에 숨은 물리·수학: 현대 예술·건축과 과학 원리',
  '눈에 보이지 않는 적과 맞서다: 감염병과 과학의 문제 해결',
  '증기 기관차에서 자율주행까지: 교통수단의 발달과 미래 사회',
  '불빛이 밝아진 만큼 길어진 그림자: 산업혁명 이후 과학기술의 양면성',
  '영화와 전시가 과학을 말할 때: 과학기술과 새로운 문화 콘텐츠',
  '뉴스 속 \'에너지\'와 \'DNA\'는 같은 뜻일까: 일상·미디어의 과학 용어',
  '현의 진동에서 인공지능 작곡까지: 과학기술과 음악의 심미적 가치',
  '집 안 가전이 서로 말을 건넨다면: 초연결 기술과 미래 사회',
  '교실에 앉아 화성 표면을 걷는다면: 가상 현실·증강 현실과 미래',
  '기술의 갈림길에서 함께 결정하기: 집단적 의사결정과 시민의 판단',
];

String _scienceHistoryCulture22Id(int i) => 'SHC22-' + (i + 1).toString().padLeft(2, '0');

const fusionScienceInquiry22Assets = 'assets/science/fusion_science_inquiry_2022/';
const _fusionScienceInquiry22Titles = [
  'X선과 생물학이 만나 DNA를 밝히다: 융합적 탐구의 유용성',
  '과학자·예술가·사회학자는 세상을 어떻게 물을까: 탐구 과정 비교',
  '숫자·사진·설문이 지식이 되기까지: 데이터의 종류와 가치',
  '스마트폰 센서와 인공지능이 실험실로 들어오다: 디지털 탐구 도구와 기술',
  '데이터 속에서 질문을 찾다: 융합적 탐구 문제 발견',
  '가설과 모형으로 길을 그리다: 탐구 절차 설계',
  '센서로 세상을 재다: 데이터 수집과 타당성·신뢰성',
  '숫자에 눈을 달아 주다: 목적에 맞는 데이터 시각화',
  '평균만 보면 놓치는 진실: 대푯값·표준편차와 모형 평가',
  '상관과 인과를 가르다: 데이터 기반 결론 도출과 평가',
  '근거로 소통하는 힘: 탐구 결과의 발표와 토론',
  '과학기술의 흐름으로 읽는 미래: 새로운 융합과학기술 예측',
  '인류의 난제에 맞서는 융합 해법: 식량·물·자원·기후·도시 안전',
  '지켜야 할 선을 묻다: 융합과학 탐구 윤리와 과학기술 쟁점',
  '시민과 함께 푸는 사회 문제: 시민과학과 참여적 융합 탐구',
];

String _fusionScienceInquiry22Id(int i) => 'FSI22-' + (i + 1).toString().padLeft(2, '0');

class Physics22Unit {
  const Physics22Unit(this.plan, this.bank, this.images);
  final ElemLessonPlan plan;
  final PracticeBank bank;
  final Map<String, String> images;

  List<AssessmentItem> items(PracticeStage stage, {int? round}) {
    if (stage == PracticeStage.ox) {
      return [
        for (final s in bank.draw(
          stage,
          10,
          round: round ?? DateTime.now().millisecondsSinceEpoch % 997,
        ))
          AssessmentItem(
            id: '${bank.unitId}-${s.id}',
            prompt: s.text,
            explanation: s.explanation,
            wholeStatementOx: true,
            falseClause: s.truth ? null : 0,
            correction: s.truth
                ? null
                : s.text.replaceFirst(s.errorPhrase!, s.correction!),
          ),
      ];
    }
    return [
      for (final q in bank.pool(stage))
        AssessmentItem(
          id: '${bank.unitId}-${q.id}',
          prompt: q.prompt,
          explanation: q.explanation,
          options: q.options,
          correctOption: q.answerIndex,
          material: bank.sources[q.sourceId] == null
              ? null
              : (_) {
                  final source = bank.sources[q.sourceId]!;
                  return _Physics22Material(
                    source: source,
                    image: images[source.id] ?? source.image,
                  );
                },
        ),
    ];
  }
}

Future<Physics22Unit> loadPhysics22Unit(
  AssetBundle bundle,
  String id,
  Set<String> assets,
) async {
  final isEq = RegExp(r'^EQ22-(0[1-9]|1[0-7])$').hasMatch(id);
  final isMatterEnergy = RegExp(r'^ME22-(0[1-9]|1[0-4])$').hasMatch(id);
  final isReactionWorld = RegExp(r'^RW22-(0[1-9]|1[0-4])$').hasMatch(id);
  final isCellMetabolism = RegExp(r'^CM22-\d{2}$').hasMatch(id);
  final isBiologicalInheritance = RegExp(r'^BG22-\d{2}$').hasMatch(id);
  final isEarthSystemScience = RegExp(r'^ESYS22-\d{2}$').hasMatch(id);
  final isPlanetSpace = RegExp(r'^PAS22-\d{2}$').hasMatch(id);
  final isClimateEcology = RegExp(r'^CEE22-\d{2}$').hasMatch(id);
  final isScienceHistoryCulture = RegExp(r'^SHC22-\d{2}$').hasMatch(id);
  final isFusionScienceInquiry = RegExp(r'^FSI22-\d{2}$').hasMatch(id);
  final folder = isPlanetSpace
      ? planetSpace22Assets
      : isClimateEcology
      ? climateEcology22Assets
      : isScienceHistoryCulture
      ? scienceHistoryCulture22Assets
      : isFusionScienceInquiry
      ? fusionScienceInquiry22Assets
      : isEarthSystemScience
      ? earthSystemScience22Assets
      : isBiologicalInheritance
      ? biologicalInheritance22Assets
      : isCellMetabolism
      ? cellMetabolism22Assets
      : isReactionWorld
      ? reactionWorld22Assets
      : isMatterEnergy
      ? matterEnergy22Assets
      : isEq
      ? eq22PreviewAssets
      : physics22Assets;
  final subjectLabel = isPlanetSpace
      ? '행성우주과학'
      : isClimateEcology
      ? '기후변화와 환경생태'
      : isScienceHistoryCulture
      ? '과학의 역사와 문화'
      : isFusionScienceInquiry
      ? '융합과학 탐구'
      : isEarthSystemScience
      ? '지구시스템과학'
      : isBiologicalInheritance
      ? '생물의 유전'
      : isCellMetabolism
      ? '세포와 물질대사'
      : isReactionWorld
      ? '화학 반응의 세계'
      : isMatterEnergy
      ? '물질과 에너지'
      : isEq
      ? '전자기와 양자'
      : '물리학';
  final rows = await Future.wait([
    bundle.loadString('$folder$id.txt'),
    bundle.loadString('$folder$id.practice.txt'),
  ]);
  final lines = rows[0].split(RegExp(r'\r?\n'));
  final intro = lines.indexWhere(
    (l) => RegExp(r'^## 인트로(?:\s|$)').hasMatch(l.trim()),
  );
  final first = lines.indexWhere((l) => l.trimLeft().startsWith('## Step 1 '));
  final spoken = RegExp(r'^\s*(호롱이?|학생|선생님?)\s*[:：]');
  // The shared intro accepts a question; preserve spoken lines as the first
  // beats of Step 1 instead of silently losing the original opening.
  final raw = intro >= 0 && first > intro
      ? [
          ...lines.take(intro + 1),
          ...lines.sublist(intro + 1, first).where((l) => !spoken.hasMatch(l)),
          if (!lines
              .sublist(intro + 1, first)
              .any((l) => RegExp(r'^\s*질문\s*[:：]').hasMatch(l)))
            '질문: 오늘의 장면에서 어떤 물리 원리를 발견할 수 있을까요?',
          lines[first],
          ...lines.sublist(intro + 1, first).where(spoken.hasMatch),
          ...lines.skip(first + 1),
        ].join('\n')
      : rows[0];
  final concept = convertSocialConceptTxt(
    raw,
    subject: ConceptSubject.science,
    knownUnitIds: {id},
    assetExists: assets.contains,
  );
  if (!concept.ok || concept.route.label != subjectLabel) {
    throw FormatException(
      '$subjectLabel 대화 원고 오류: ${concept.issues.join(' / ')}',
    );
  }
  final parsed = ElemConceptMarkdown.parseDocument(concept.converted);
  final plan = parsed.length == 1 ? parsed.single.plan : null;
  if (plan == null || plan.unitId != id)
    throw FormatException('단원 ID 불일치: $id');
  final bank = parsePracticeTxt(
    rows[1],
    expectedUnit: id,
    unitPattern: RegExp(
      isPlanetSpace
          ? r'^PAS22-\d{2}$'
          : isClimateEcology
          ? r'^CEE22-\d{2}$'
          : isScienceHistoryCulture
          ? r'^SHC22-\d{2}$'
          : isFusionScienceInquiry
          ? r'^FSI22-\d{2}$'
          : isEarthSystemScience
          ? r'^ESYS22-\d{2}$'
          : isBiologicalInheritance
          ? r'^BG22-\d{2}$'
          : isCellMetabolism
          ? r'^CM22-\d{2}$'
          : isReactionWorld
          ? r'^RW22-(0[1-9]|1[0-4])$'
          : isMatterEnergy
          ? r'^ME22-(0[1-9]|1[0-4])$'
          : isEq
          ? r'^EQ22-(0[1-9]|1[0-7])$'
          : r'^PHY22-(0[1-9]|1[0-8])$',
    ),
    imageExists: assets.contains,
  );
  final pattern = RegExp(
    '^${RegExp.escape(folder + id)}_(R[0-9]+|개념)_[^/]+[.]webp\$',
  );
  final images = <String, String>{};
  for (final a in assets) {
    if (pattern.firstMatch(a) case final m?) {
      final key = m[1]!;
      if (images.containsKey(key)) throw FormatException('자료 그림 중복: $id $key');
      if (key != '개념' && !bank.sources.containsKey(key))
        throw FormatException('그림의 자료가 없어요: $id $key');
      images[key] = a;
    }
  }
  return Physics22Unit(plan, bank, Map.unmodifiable(images));
}

class Physics22Classroom extends StatefulWidget {
  const Physics22Classroom({
    super.key,
    this.electromagnetismPreview = false,
    this.reactionWorldPreview = false,
  }) : matterEnergyPreview = false,
       cellMetabolismPreview = false,
       biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
       extraCourse = '';
  const Physics22Classroom.matterEnergy({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = true,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
       extraCourse = '';
  const Physics22Classroom.cellMetabolism({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = true,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
       extraCourse = '';
  const Physics22Classroom.biologicalInheritance({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = true,
      earthSystemSciencePreview = false,
       extraCourse = '';
  const Physics22Classroom.earthSystemScience({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = true,
       extraCourse = '';
  const Physics22Classroom.planetSpace({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
      extraCourse = 'pas22';
  const Physics22Classroom.climateEcology({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
      extraCourse = 'cee22';
  const Physics22Classroom.scienceHistoryCulture({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
      extraCourse = 'shc22';
  const Physics22Classroom.fusionScienceInquiry({super.key})
    : electromagnetismPreview = false,
      matterEnergyPreview = false,
      reactionWorldPreview = false,
      cellMetabolismPreview = false,
      biologicalInheritancePreview = false,
      earthSystemSciencePreview = false,
      extraCourse = 'fsi22';
  final bool earthSystemSciencePreview;

  /// 2026-12-25: 과학탐구 남은 4과목(pas22·cee22·shc22·fsi22). 빈 문자열이면 기존 과목.
  final String extraCourse;
  final bool biologicalInheritancePreview;
  final bool cellMetabolismPreview;
  final bool reactionWorldPreview;
  final bool electromagnetismPreview;
  final bool matterEnergyPreview;
  @override
  State<Physics22Classroom> createState() => _Physics22ClassroomState();
}

class _Physics22ClassroomState extends State<Physics22Classroom> {
  bool get _career =>
      widget.extraCourse.isNotEmpty ||
      widget.electromagnetismPreview ||
      widget.matterEnergyPreview ||
      widget.reactionWorldPreview ||
      widget.cellMetabolismPreview ||
      widget.biologicalInheritancePreview ||
      widget.earthSystemSciencePreview;
  String get _mapKey => widget.extraCourse == 'pas22'
      ? 'pas22'
      : widget.extraCourse == 'cee22'
      ? 'cee22'
      : widget.extraCourse == 'shc22'
      ? 'shc22'
      : widget.extraCourse == 'fsi22'
      ? 'fsi22'
      : widget.earthSystemSciencePreview
      ? 'esys22'
      : widget.biologicalInheritancePreview
      ? 'bg22'
      : widget.cellMetabolismPreview
      ? 'cm22'
      : widget.reactionWorldPreview
      ? 'rw22'
      : widget.matterEnergyPreview
      ? 'me22'
      : widget.electromagnetismPreview
      ? 'eq22'
      : 'physics22';
  String get _courseTitle => widget.extraCourse == 'pas22'
      ? '행성우주과학 · 2022 개정'
      : widget.extraCourse == 'cee22'
      ? '기후변화와 환경생태 · 2022 개정'
      : widget.extraCourse == 'shc22'
      ? '과학의 역사와 문화 · 2022 개정'
      : widget.extraCourse == 'fsi22'
      ? '융합과학 탐구 · 2022 개정'
      : widget.earthSystemSciencePreview
      ? '지구시스템과학 · 2022 개정'
      : widget.biologicalInheritancePreview
      ? '생물의 유전 · 2022 개정'
      : widget.cellMetabolismPreview
      ? '세포와 물질대사 · 2022 개정'
      : widget.reactionWorldPreview
      ? '화학 반응의 세계 · 2022 개정'
      : widget.matterEnergyPreview
      ? '물질과 에너지 · 1~14차시'
      : widget.electromagnetismPreview
      ? '전자기와 양자 · 2022 개정'
      : '물리학 · 2022 개정';
  List<String> get _titles => widget.extraCourse == 'pas22'
      ? _planetSpace22Titles
      : widget.extraCourse == 'cee22'
      ? _climateEcology22Titles
      : widget.extraCourse == 'shc22'
      ? _scienceHistoryCulture22Titles
      : widget.extraCourse == 'fsi22'
      ? _fusionScienceInquiry22Titles
      : widget.earthSystemSciencePreview
      ? _earthSystemScience22Titles
      : widget.biologicalInheritancePreview
      ? _biologicalInheritance22Titles
      : widget.cellMetabolismPreview
      ? _cellMetabolism22Titles
      : widget.reactionWorldPreview
      ? _reactionWorld22Titles
      : widget.matterEnergyPreview
      ? _matterEnergy22Titles
      : widget.electromagnetismPreview
      ? _eq22PreviewTitles
      : physics22Titles;

  String _unitId(int index) => widget.extraCourse == 'pas22'
      ? _planetSpace22Id(index)
      : widget.extraCourse == 'cee22'
      ? _climateEcology22Id(index)
      : widget.extraCourse == 'shc22'
      ? _scienceHistoryCulture22Id(index)
      : widget.extraCourse == 'fsi22'
      ? _fusionScienceInquiry22Id(index)
      : widget.earthSystemSciencePreview
      ? _earthSystemScience22Id(index)
      : widget.biologicalInheritancePreview
      ? _biologicalInheritance22Id(index)
      : widget.cellMetabolismPreview
      ? _cellMetabolism22Id(index)
      : widget.reactionWorldPreview
      ? _reactionWorld22Id(index)
      : widget.matterEnergyPreview
      ? _matterEnergy22Id(index)
      : widget.electromagnetismPreview
      ? _eq22Id(index)
      : physics22Id(index);

  String get _unitFolder => widget.extraCourse == 'pas22'
      ? planetSpace22Assets
      : widget.extraCourse == 'cee22'
      ? climateEcology22Assets
      : widget.extraCourse == 'shc22'
      ? scienceHistoryCulture22Assets
      : widget.extraCourse == 'fsi22'
      ? fusionScienceInquiry22Assets
      : widget.earthSystemSciencePreview
      ? earthSystemScience22Assets
      : widget.biologicalInheritancePreview
      ? biologicalInheritance22Assets
      : widget.cellMetabolismPreview
      ? cellMetabolism22Assets
      : widget.reactionWorldPreview
      ? reactionWorld22Assets
      : widget.matterEnergyPreview
      ? matterEnergy22Assets
      : widget.electromagnetismPreview
      ? eq22PreviewAssets
      : physics22Assets;

  bool _hasUnit(Set<String> assets, int index) {
    final stem = '$_unitFolder${_unitId(index)}';
    return assets.contains('$stem.txt') &&
        assets.contains('$stem.practice.txt');
  }

  LearningPassSubject _worksheetSubject(Set<String> assets) {
    final titles = {
      for (final (i, title) in _titles.indexed)
        if (_hasUnit(assets, i)) _unitId(i): title,
    };
    return LearningPassSubject(
      id: 'science_live.$_mapKey',
      title: _courseTitle,
      tier: LearningPassTier.high,
      unitIds: titles.keys.toList(growable: false),
      unitTitles: titles,
      supportsWorksheet: true,
      ledgerCategory: StarLedgerCategory.scienceLesson,
    );
  }

  Future<WorksheetUnitSpec> _worksheetUnit(
    AssetBundle bundle,
    WorksheetCourse course,
    Set<String> assets,
    String id,
    String title,
  ) async {
    final unit = await loadPhysics22Unit(bundle, id, assets);
    final bank = unit.bank;
    final exportBank = PracticeBank(
      bank.unitId,
      bank.conceptSourceIds,
      {
        for (final entry in bank.sources.entries)
          entry.key: PracticeSource(
            id: entry.value.id,
            title: entry.value.title,
            speaker: entry.value.speaker,
            body: entry.value.body,
            dialogue: entry.value.dialogue,
            rows: entry.value.rows,
            image: unit.images[entry.key] ?? entry.value.image,
            graph: entry.value.graph,
            venn: entry.value.venn,
          ),
      },
      bank.statements,
      bank.questions,
    );
    List<ConceptBlock> blocks(Iterable<ElemConceptStep> steps) => [
      for (final step in steps) ...[
        ConceptHeading(step.title, level: 2),
        for (final beat in step.beats)
          if (!beat.student && beat.speech.trim().isNotEmpty)
            ConceptParagraph(beat.speech),
      ],
    ];
    final (summary, explanation) = (
      unit.plan.steps.where((step) => step.title.contains('마지막 정리')),
      unit.plan.steps.where((step) => !step.title.contains('마지막 정리')),
    );
    return worksheetUnitFromPracticeBank(
      bundle: bundle,
      course: course,
      id: id,
      title: title,
      bank: exportBank,
      summary: blocks(summary),
      explanation: blocks(explanation),
    );
  }

  Future<Set<String>>? _listing;
  AssetBundle? _bundle;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_career) registerSocialConceptFigures();
    final b = DefaultAssetBundle.of(context);
    if (!identical(b, _bundle)) {
      _bundle = b;
      _listing = AssetManifest.loadFromAssetBundle(
        b,
      ).then((m) => m.listAssets().toSet());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ScienceClassroomPalette.background,
    appBar: ScienceClassroomPalette.appBar(Text(_courseTitle)),
    body: FutureBuilder<Set<String>>(
      future: _listing,
      builder: (context, snap) {
        if (snap.hasError)
          return const Center(child: Text('과학 자료 목록을 읽지 못했어요.'));
        final assets = snap.data;
        if (assets == null)
          return const Center(child: CircularProgressIndicator());
        final subject = _worksheetSubject(assets);
        final bundle = _bundle!;
        final course = WorksheetCourse(
          id: subject.id,
          label: _courseTitle,
          gradeLabel: '고등',
          themeColor: 0xFF4675A8,
        );
        return Column(
          children: [
            if (subject.unitIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                child: LearningTreeActions(
                  subject: subject,
                  accent: const Color(0xFF4675A8),
                  loadUnits: (_) => Future.wait([
                    for (final (i, title) in _titles.indexed)
                      if (subject.containsUnit(_unitId(i)))
                        _worksheetUnit(
                          bundle,
                          course,
                          assets,
                          _unitId(i),
                          title,
                        ),
                  ]),
                ),
              ),
            Expanded(
              child: ScienceMathUnitMap(
                id: '$_mapKey-unit-list',
                unitKeyPrefix: '$_mapKey-unit',
                units: [
                  for (final (index, title) in _titles.indexed)
                    if (!widget.electromagnetismPreview || _hasEq22Unit(assets, index))
                      _tile(context, assets, index, title),
                ],
                after: _career
                    ? null
                    : ListTile(
                        title: const Text('평형과 돌림힘 · 기존 미리보기'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => const PhysicsBalanceScreen(),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    ),
  );

  ScienceMathMapUnit _tile(
    BuildContext context,
    Set<String> assets,
    int index,
    String title,
  ) {
    final id = _unitId(index);
    final folder = _unitFolder;
    final keyPrefix = _mapKey;
    final ready =
        assets.contains('$folder$id.txt') &&
        assets.contains('$folder$id.practice.txt');
    Future<void> open({PracticeStage? stage, bool concept = false}) async {
      if (!ready) return;
      final allowed = await ensureLearningPassUnit(
        context,
        subject: _worksheetSubject(assets),
        unitId: id,
      );
      if (!allowed || !context.mounted) return;
      final future = loadPhysics22Unit(_bundle!, id, assets);
      final round = DateTime.now().millisecondsSinceEpoch % 997;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => _Physics22UnitScreen(
            wrongNoteSubject: 'science_live.$_mapKey',
            title: title,
            future: future,
            initialStage: stage,
            initialRound: round,
            directConcept: concept,
          ),
        ),
      );
      if (mounted) setState(() {});
    }

    return ScienceMathMapUnit(
      id: id,
      title: title,
      number: index + 1,
      section: _courseTitle,
      onTap: open,
      stages: [
        ScienceMathMapStage(
          '$keyPrefix-map-$id-concept',
          '개념 대화',
          ready ? classroomStatus(context, 'science', id, 'concept', '호롱이와 학습') : '준비 중',
          () => open(concept: true),
          available: ready,
        ),
        for (final stage in PracticeStage.values)
          ScienceMathMapStage(
            '$keyPrefix-map-$id-${stage.name}',
            stage.label,
            ready ? classroomStatus(context, 'science', id, stage.name, '문제 풀기') : '준비 중',
            () => open(stage: stage),
            available: ready,
          ),
      ],
    );
  }
}

class _Physics22UnitScreen extends StatelessWidget {
  const _Physics22UnitScreen({
    required this.wrongNoteSubject,
    required this.title,
    required this.future,
    this.initialStage,
    required this.initialRound,
    this.directConcept = false,
  });
  final String wrongNoteSubject;
  final String title;
  final Future<Physics22Unit> future;
  final PracticeStage? initialStage;
  final int initialRound;
  final bool directConcept;

  Widget _concept(BuildContext routeContext, Physics22Unit unit) =>
      ElemStepConceptView(
        title: title,
        plan: unit.plan,
        accumulateDialogue: true,
        stepPicker: true,
        wrapChoices: true,
        showRightScale: false,
        headerAction: switch (unit.plan.unitId) {
          'EQ22-05' => IconButton(
            key: const ValueKey('eq22-induction-energy-lab'),
            tooltip: '유도 에너지 실험',
            icon: const Icon(Icons.science_outlined),
            onPressed: () => showInductionEnergyLab(routeContext),
          ),
          'CM22-12' => IconButton(
            key: const ValueKey('cm22-tca-open'),
            tooltip: 'TCA 회로 따라가기',
            icon: const Icon(Icons.loop_rounded),
            onPressed: () => showTcaWalkthrough(routeContext),
          ),
          'CM22-16' => IconButton(
            key: const ValueKey('cm22-photosynthesis-open'),
            tooltip: '광합성 흐름 보기',
            icon: const Icon(Icons.light_mode_outlined),
            onPressed: () => showPhotosynthesisWalkthrough(routeContext),
          ),
          _ => null,
        },
        finishLabel: '학습 지도 돌아가기',
        onFinish: () {
          classroomResult(routeContext, 'science', unit.plan.unitId, 'concept')(1, 1);
          Navigator.of(routeContext).pop();
        },
      );

  Widget _practice(BuildContext context, Physics22Unit unit, PracticeStage stage, {int? round}) {
    final items = unit.items(stage, round: round).map((item) => shuffledR01ScienceOptions(item, round: round ?? 0)).toList();
    if (items.isEmpty) return const Center(child: Text('준비 중'));
    return AssessmentScreen(
      wrongNoteSubject: wrongNoteSubject,
      unit: title,
      heading: stage.label,
      mode: switch (stage) {
        PracticeStage.ox => AssessmentMode.ox,
        PracticeStage.practicalTwo => AssessmentMode.practice2,
        _ => AssessmentMode.practice1,
      },
      items: items,
      onCompleted: classroomResult(context, 'science', unit.plan.unitId, stage.name),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Physics22Unit>(
    future: future,
    builder: (context, snap) {
      final unit = snap.data;
      if (unit != null && directConcept) return _concept(context, unit);
      if (unit != null && initialStage != null)
        return _practice(context, unit, initialStage!, round: initialRound);
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: snap.hasError
            ? const Center(child: Text('이 단원의 자료를 여는 데 문제가 생겼어요.'))
            : unit == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  ListTile(
                    key: const ValueKey('physics22-concept'),
                    leading: const Icon(Icons.chat_bubble_outline),
                    title: const Text('개념 대화'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (routeContext) => _concept(routeContext, unit),
                      ),
                    ),
                  ),
                  if (unit.images['개념'] case final path?)
                    ExpansionTile(
                      title: const Text('개념 그림'),
                      children: [
                        Image.asset(path, height: 260, fit: BoxFit.contain),
                      ],
                    ),
                  if (switch (unit.plan.unitId) {
                        'PHY22-08' => (
                          '전기 회로 실험',
                          '${AppRoutes.scienceElectricLab}?mode=circuit',
                        ),
                        'PHY22-12' => (
                          '전자기 유도 실험',
                          '${AppRoutes.scienceElectricLab}?mode=magnet',
                        ),
                        'PHY22-14' => ('볼록렌즈 실험', AppRoutes.scienceLensLab),
                        _ => null,
                      }
                      case final lab?)
                    ListTile(
                      key: const ValueKey('physics22-reused-lab'),
                      leading: const Icon(Icons.science_outlined),
                      title: Text(lab.$1),
                      subtitle: const Text('선택 탐구 · 학습 진도와 별도예요'),
                      onTap: () => context.push<void>(lab.$2),
                    ),
                  for (final stage in PracticeStage.values)
                    ListTile(
                      key: ValueKey('physics22-stage-${stage.name}'),
                      leading: const Icon(Icons.fact_check_outlined),
                      title: Text(
                        stage == PracticeStage.practicalOne
                            ? '실전문제 1'
                            : stage == PracticeStage.practicalTwo
                            ? '실전문제 2'
                            : stage.label,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => _practice(context, unit, stage),
                        ),
                      ),
                    ),
                ],
              ),
      );
    },
  );
}

class _Physics22Material extends StatelessWidget {
  const _Physics22Material({required this.source, required this.image});
  final PracticeSource source;
  final String? image;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(source.title, style: Theme.of(context).textTheme.titleMedium),
      if (image case final path?)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Image.asset(
              path,
              height: 210,
              fit: BoxFit.contain,
              semanticLabel: source.title,
            ),
          ),
        ),
      for (final text in source.body) Text(text),
      for (final row in source.rows) Text(row.join('  |  ')),
    ],
  );
}
