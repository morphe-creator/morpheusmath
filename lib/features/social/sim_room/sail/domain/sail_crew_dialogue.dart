/// Dialogue represents a verified screen event. Encounter identifiers (not
/// build or frame counts) keep the same line when widgets redraw.
enum SailCrewCue {
  townFirstVisit,
  townReturn,
  cartCheck,
  rumorBought,
  routeCompare,
  cargoSpace,
  riskCompare,
  costsCompare,
}

typedef SailCrewBeat = ({String role, String text});

const _library = <SailCrewCue, (String, List<String>)>{
  SailCrewCue.townFirstVisit: (
    'secretary',
    ['어서 오세요! 서점은… 앗, 이건 상점 목록이네요. 가게마다 파는 물건이 달라요. 출항할 돈부터 남겨 두고 둘러봐요.'],
  ),
  SailCrewCue.townReturn: (
    'secretary',
    [
      '이번엔 목록을 두 장으로 나눴어요. 살 것은 상점 목록, 이미 사 둔 책은 창고의 소지품에서 보면 돼요.',
      '상인 이름이 비슷해도 장부에는 가게를 따로 적었어요. 어느 가게의 단골인지 이제 헷갈리지 않아요.',
    ],
  ),
  SailCrewCue.cartCheck: (
    'negotiator',
    [
      '한 상자 값이 좋아 보여도 결제할 건 전부 합친 금액이에요. 지갑부터 가볍게 만들진 맙시다.',
      '물건을 하나 더 담기 전에 출항비는 남는지 볼까요? 값이 좋아도 배가 부두에 묶이면 곤란하죠.',
      '지금은 아직 돈을 내기 전이에요. 수량과 합계를 맞춰 보고, 괜찮을 때 결제해요.',
    ],
  ),
  SailCrewCue.rumorBought: (
    'secretary',
    [
      '이번엔 날짜를 먼저 적었어요. 지금 들은 시세라서, 배가 닿을 때도 같을 거란 뜻은 아니에요.',
      '소문은 받아 적었어요. 나중에 다시 볼 땐 얼마였는지만큼 언제 들었는지도 중요해요.',
      '이 숫자는 오늘 들은 값이에요. 가는 동안 시장이 바뀔 수 있으니 도착해서 다시 확인해요.',
    ],
  ),
  SailCrewCue.routeCompare: (
    'navigator',
    [
      '지도에서 짧은 길이 꼭 빠른 건 아니에요. 바람과 걸리는 시간을 같이 봐요.',
      '항로부터 골라요. 얼마나 걸리는지 알아야 보급을 얼마나 챙길지도 정할 수 있죠.',
    ],
  ),
  SailCrewCue.cargoSpace: (
    'sailor',
    [
      '가득 싣기 전에 얼마나 더 들 수 있는지 봐요. 억지로 끼워 넣을 자리는 없으니까요.',
      '팔 물건도 중요하지만, 항해할 사람 몫의 보급도 먼저 확인해요.',
    ],
  ),
  SailCrewCue.riskCompare: (
    'guard',
    [
      '위험이 보이면 고용비만 보지 마세요. 돌아가는 시간과 지킬 짐의 값도 같이 놓고 봅시다.',
      '무사히 닿는 쪽이 제일 나은 거래일 때도 있습니다.',
    ],
  ),
  SailCrewCue.costsCompare: (
    'accountant',
    [
      '지금 내는 금액과 항해 전체 비용은 달라요. 팔았을 때 남는 돈은 정산서에서 따로 볼까요?',
      '금액이 두 줄이라도 중복은 아니에요. 하나는 지금 낼 돈, 하나는 계획 전체에 들어갈 비용이죠.',
    ],
  ),
};

SailCrewBeat sailCrewBeat(SailCrewCue cue, {required int encounter}) {
  final (role, lines) = _library[cue]!;
  return (role: role, text: lines[encounter % lines.length]);
}
