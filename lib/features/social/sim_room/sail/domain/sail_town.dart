import 'sail_world.dart';
import 'sail_core.dart';

class SailTownShop {
  const SailTownShop(this.id, this.name, this.merchant, this.goods);
  final String id, name, merchant;
  final List<String> goods;
}

const sailLisbonShops = [
  SailTownShop('lisbon_grocery', '부두 식료품점', '이네스', [
    'sugar',
    'pepper',
    'clove',
    'tea',
  ]),
  SailTownShop('lisbon_merchant', '직물과 공예품점', '토마스', [
    'wool',
    'silk',
    'porcelain',
    'timber',
    'silver',
    'ginseng',
  ]),
];

SailTownShop? sailTownShop(String port, String id) {
  if (port != 'lisbon') return null;
  for (final shop in sailLisbonShops) {
    if (shop.id == id) return shop;
  }
  return null;
}

class SailTownBook {
  const SailTownBook(
    this.id,
    this.title,
    this.price,
    this.preview,
    this.sections,
    this.source,
  );
  final String id, title, preview, source;
  final int price;
  final List<String> sections;
}

const sailTownBooks = [
  SailTownBook('madeira_sugar', '설탕 한 자루의 항해', 0, '리스본 시장에서 본 설탕은 모두 리스본에서 만든 걸까?', [
    '리스본 부두 앞에서 견습 상인이 자루에 붙은 표식을 바라봅니다. “시장에서 이렇게 많이 파니, 설탕도 이 도시에서 만들었겠지?” 옆에 있던 장부 담당은 물건을 산 곳과 물건이 만들어진 곳을 따로 써 보라고 말합니다. 이 장면은 생산지와 거래 항구의 차이를 생각해 보기 위해 만든 이야기입니다.',
    '15세기와 16세기에 마데이라는 대서양 설탕 생산과 교역에서 중요한 곳이었습니다. 설탕은 사탕수수를 수확했다고 바로 손에 들어오는 물건이 아니었습니다. 줄기에서 즙을 얻고 가공하는 시설과 노동력이 필요했고, 완성품을 다시 포장해 선박에 실었습니다. 한 자루가 항구에 놓이기까지 밭과 가공 시설, 창고와 선박이 연결된 셈입니다.',
    '리스본 일대에는 설탕을 정제한 시설의 자료도 남아 있습니다. 따라서 “여기서 설탕을 판다”는 말만으로는 사탕수수를 어디서 길렀는지 알 수 없습니다. 원료가 자란 곳, 가공한 곳, 매매가 이루어진 곳은 서로 다를 수 있고, 한 도시가 가공과 매매를 함께 맡기도 합니다. 항구가 유명하다는 것과 그 항구가 모든 물품의 생산지라는 것은 다른 이야기입니다.',
    '상인이 이 점을 왜 알아야 할까요? 산지에 가뭄이 들면 이후 들어올 물량이 줄 수 있지만, 이미 창고에 쌓인 재고는 그 순간 사라지지 않습니다. 반대로 다른 항구로 가는 배가 뜸해져도 밭의 생산량 자체가 준 것은 아닙니다. 어디에서 차질이 생겼는지를 먼저 따지면 가격이 얼마나 오래 달라질지 더 좋은 질문을 할 수 있습니다. 다음에 상품을 볼 때에는 “어디서 왔고, 어디를 거쳤지?”라고 물어보세요.',
  ], '마데이라 퀸타 다스 크루제스 박물관 상설전 자료; NOVA 리스본대 대서양 설탕 생산 유적 연구.'),
  SailTownBook(
    'pacheco_routes',
    '지도 끝에 남긴 기록',
    20,
    '한 번 항해한 사람이 남긴 글은 다음 항해에 얼마나 도움이 될까?',
    [
      '불이 낮게 흔들리는 선실에서 두 견습 항해사가 같은 메모를 펼칩니다. “이 길은 말만 들어도 충분하지 않아?” 한 사람이 묻자 다른 사람이 되묻습니다. “어느 쪽에서 바라본 해안인지 적혀 있어?” 두 사람은 창작 인물이지만, 상상해 보면 항해 기록에 방향과 위치가 왜 중요한지 알 수 있습니다.',
      '두아르트 파셰쿠 페레이라는 15세기 말과 16세기 초에 활동한 포르투갈 항해자이자 항로 기록의 저자입니다. 그가 쓴 《Esmeraldo de situ orbis》에는 해안과 항구를 따라 항해하는 데 쓸 수 있는 설명이 담겨 있습니다. 길의 이름만 나열하기보다 다음 항해자가 해안을 읽는 데 필요한 단서를 남기는 기록이었습니다.',
      '오늘날 우리가 읽는 글이 늘 저자가 손수 쓴 종이라는 뜻은 아닙니다. 이 책의 저자 자필 원고는 전해지지 않고 후대에 필사한 사본들이 남았습니다. 하나는 에보라 공공도서관, 다른 하나는 포르투갈 국립도서관에 있습니다. 글의 내용뿐 아니라 누가 언제 옮겼는지도 자료를 해석하는 데 중요한 까닭입니다.',
      '항해 장부를 읽는 사람은 “직접 본 것인가, 전해 들은 것인가?”, “지금도 같은 조건인가?”를 나눠 생각해야 합니다. 오래된 기록이라도 해안의 큰 모양을 이해하는 데 유용할 수 있고, 반대로 어제의 소문으로 오늘의 바람이나 가격을 보장할 수는 없습니다. 게임 속 지도에서도 길 자체와 날씨, 항구 시세를 따로 확인하면 같은 기록을 더 현명하게 쓸 수 있습니다.',
    ],
    '포르투갈 문화유산 기관 전시 목록; 칼루스트 굴벤키안 재단의 《Esmeraldo de Situ Orbis》 판본 안내.',
  ),
  SailTownBook(
    'melaka_strait',
    '말라카에 모인 배들',
    40,
    '해협에 자리 잡은 항구에는 왜 서로 다른 곳에서 온 배가 모였을까?',
    [
      '동쪽으로 떠날 배의 선장이 지도에 가느다란 바닷길을 그립니다. “여기는 바다가 좁아지는 곳이야. 서로 다른 곳에서 떠난 배가 가까운 길을 써.” 지도 옆에는 여러 항구의 이름과 서로 다른 화물이 적혀 있습니다. 선장의 말은 이야기지만, 항구의 위치가 교역에 주는 영향을 생각해 보는 단서입니다.',
      '말라카 해협은 말레이반도와 수마트라섬 사이에 놓여 있습니다. 말라카는 이 해협의 말레이반도 쪽에 있는 항구 도시입니다. 유네스코는 말라카를 동서 교역로가 만나며 여러 문화가 교류한 도시로 설명합니다. 15세기에는 말라카 술탄국의 항구로 발전했고, 16세기 초 이후에는 포르투갈 지배가 시작되며 또 다른 역사적 층이 쌓였습니다.',
      '항구를 오가는 배가 늘어난다는 것은 모든 상품을 그곳에서 만든다는 뜻이 아닙니다. 다른 지역에서 가져온 상품을 모으고, 나누어 싣고, 다른 곳으로 보내는 중계 기능이 중요하기 때문입니다. 배에 따라 출발지와 목적지가 달라지면 부두에는 여러 언어와 생활 방식이 만납니다. 오늘날 말라카에 남은 건물과 거리에서도 이러한 교류의 자취를 찾아볼 수 있습니다.',
      '게임에서 이 항구를 둘러볼 때는 물건의 값만 보지 말고, 누가 어디에서 가져와 어디로 보내는지도 가늠해 보세요. 배가 많이 모이는 조건은 팔 기회가 늘었다는 신호일 수 있지만, 같은 물건을 파는 상인도 늘 수 있습니다. 좋은 항구라고 무엇이든 비싸게 팔리는 게 아니라, 그곳에 어떤 물건이 얼마나 들어오는지와 사람들이 무엇을 찾는지를 따로 보는 것이 상인의 일입니다.',
    ],
    '유네스코 세계유산위원회: 말라카와 조지타운, 말라카 해협의 역사도시; 말레이시아 국가유산부.',
  ),
];

SailTownBook? sailTownBook(String id) {
  for (final book in sailTownBooks) {
    if (book.id == id) return book;
  }
  return null;
}

class SailTownQuestion {
  const SailTownQuestion(this.prompt, this.options, this.correct, this.hint);
  final String prompt;
  final List<String> options;
  final int correct;
  final String hint;
}

SailTownQuestion? sailTownQuestion(
  SailTownShop shop,
  int fulfilledOrders,
  int seed,
) {
  // Deterministic until a real checkout succeeds; closing/reopening cannot reroll.
  // First checkout demonstrates the interaction; later checkouts get a stable one-in-three draw.
  if (fulfilledOrders != 0 &&
      sailRand(seed, [sailHash(shop.id), fulfilledOrders, 9117]) >= 1 / 3) {
    return null;
  }
  final bank = shop.id == 'lisbon_grocery'
      ? const [
          SailTownQuestion('리스본 시장에 설탕이 많다는 사실만으로 알 수 없는 것은?', [
            '이 시장에서 설탕을 거래한다.',
            '설탕 원료인 사탕수수가 이 도시에서 자랐다.',
            '시장에 도착한 설탕이 있다.',
          ], 1, '바이올렛: 시장에 들어온 곳과 물건을 재배한 곳은 같을까요?'),
          SailTownQuestion('산지에 가뭄이 들었네. 당장 오늘의 창고 재고도 반드시 줄까?', [
            '이미 들어온 재고는 그대로일 수 있다.',
            '산지 재고와 항구 재고는 항상 같이 움직인다.',
            '창고에 있던 설탕부터 모두 사라진다.',
          ], 0, '이네스: 가뭄이 시작되기 전에 이미 도착한 물건부터 떠올려 봐요.'),
        ]
      : const [
          SailTownQuestion('말라카 같은 중계항의 특징에 가장 가까운 설명은?', [
            '그 지역에서 직접 생산한 상품만 판다.',
            '배가 정박해도 다른 항구로 물건은 보내지 않는다.',
            '다른 지역의 물건을 모아 새 항로로 보낸다.',
          ], 2, '바이올렛: 중계는 처음과 끝을 잇는 중간 역할이라는 뜻이에요.'),
          SailTownQuestion('오래된 항로 기록과 오늘 시세 소문 중, 노트에 적을 때 무엇을 구분하면 좋을까?', [
            '어떤 언어로 적혔는지만 본다.',
            '관찰 시점과 직접 확인했는지를 구분한다.',
            '먼 항구의 정보일수록 무조건 정확하다고 본다.',
          ], 1, '이네스: 당시 상황과 지금 상황이 같을지 먼저 생각해 봐요.'),
        ];
  return bank[(seed + fulfilledOrders ~/ 3) % bank.length];
}

typedef SailTownCartPrice = ({
  int subtotal,
  int paid,
  int boxes,
  String? error,
});

String sailTownCartCaption(Map<String, int> items) => items.entries
    .map((e) => '${sailGood(e.key).name} ${e.value}상자')
    .join(' · ');
