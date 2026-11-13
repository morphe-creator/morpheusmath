/// 비문학 학습창에서 함께 제시할 핵심 용어 정리.
class KoreanNonfictionGlossaryItem {
  const KoreanNonfictionGlossaryItem({
    required this.term,
    required this.explanation,
  });

  final String term;
  final String explanation;
}

const koreanNonfictionLawGlossary =
    <String, List<KoreanNonfictionGlossaryItem>>{
  'law-good-faith': [
    KoreanNonfictionGlossaryItem(term: '선의', explanation: '어떤 사실을 모르는 것. 착한 마음이라는 뜻이 아니야.'),
    KoreanNonfictionGlossaryItem(term: '등기부', explanation: '집이나 땅의 주인, 저당 같은 권리를 적어 둔 나라의 공식 장부.'),
  ],
  'law-bad-faith': [
    KoreanNonfictionGlossaryItem(term: '악의', explanation: '어떤 사실을 알고 있는 것. 나쁜 마음이라는 뜻이 아니야.'),
    KoreanNonfictionGlossaryItem(term: '저당', explanation: '돈을 빌리면서 집이나 땅을 담보로 잡히는 것. 못 갚으면 그 집을 팔아 돈을 받아 가.'),
  ],
  'law-negligence': [
    KoreanNonfictionGlossaryItem(term: '과실', explanation: '조심해야 할 의무를 게을리한 것. 일부러 한 것은 고의야.'),
    KoreanNonfictionGlossaryItem(term: '위약금', explanation: '약속을 어기면 내기로 미리 정해 둔 돈.'),
  ],
  'law-customary-law': [
    KoreanNonfictionGlossaryItem(term: '관습법', explanation: '오래 지켜 온 버릇을 사람들이 법처럼 지켜야 한다고 여기게 된 것. 법률에 규정이 없을 때 쓰여(민법 1조).'),
  ],
  'law-factual-custom': [
    KoreanNonfictionGlossaryItem(term: '사실인 관습', explanation: '그 바닥에서 흔히 하는 버릇. 법은 아니지만 계약의 뜻을 풀 때 참고해.'),
  ],
  'law-juristic-act': [
    KoreanNonfictionGlossaryItem(term: '법률행위', explanation: '권리와 의무를 만들려고 뜻을 나타내는 행위. 계약이 대표적이야.'),
    KoreanNonfictionGlossaryItem(term: '청약과 승낙', explanation: '‘이렇게 계약하자’는 제안이 청약, ‘좋아’라고 받아들이는 게 승낙이야.'),
  ],
  'law-declaration': [
    KoreanNonfictionGlossaryItem(term: '의사표시', explanation: '마음속 뜻을 말, 글, 몸짓으로 밖에 드러내는 것.'),
  ],
  'law-void': [
    KoreanNonfictionGlossaryItem(term: '무효', explanation: '처음부터 법적 효과가 전혀 생기지 않는 것. 누가 주장하지 않아도 그래.'),
  ],
  'law-cancellation': [
    KoreanNonfictionGlossaryItem(term: '취소', explanation: '일단 생긴 효과를, 취소할 수 있는 사람이 처음부터 없던 것으로 되돌리는 것(민법 141조).'),
    KoreanNonfictionGlossaryItem(term: '미성년자', explanation: '만 19세가 안 된 사람. 보호자 동의 없이 한 계약은 취소할 수 있어(민법 5조).'),
  ],
  'law-agency': [
    KoreanNonfictionGlossaryItem(term: '대리인', explanation: '본인을 대신해 법률행위를 하는 사람. 효과는 본인에게 가.'),
    KoreanNonfictionGlossaryItem(term: '현명', explanation: '대리인이 ‘본인을 위해 한다’는 걸 상대에게 드러내는 것(민법 114조).'),
  ],
  'law-legal-agency': [
    KoreanNonfictionGlossaryItem(term: '법정대리인', explanation: '법이 정해 준 대리인. 미성년자의 부모(친권자)가 대표적이야(민법 920조).'),
  ],
  'law-nonperformance': [
    KoreanNonfictionGlossaryItem(term: '채무', explanation: '계약 등으로 상대에게 무언가를 해 줘야 하는 의무. 받을 권리는 채권이야.'),
  ],
  'law-damages': [
    KoreanNonfictionGlossaryItem(term: '손해배상', explanation: '남에게 입힌 손해를 돈으로 물어 주는 것. 벌금과 달리 피해자에게 가.'),
  ],
  'law-illegality': [
    KoreanNonfictionGlossaryItem(term: '정당방위', explanation: '부당한 공격을 막으려고 어쩔 수 없이 한 행동. 위법성이 없다고 봐(민법 761조).'),
  ],
  'law-contract-rescission': [
    KoreanNonfictionGlossaryItem(term: '최고', explanation: '상대에게 ‘언제까지 약속을 지켜 달라’고 재촉하는 것. 해제 전에 보통 거쳐야 해(민법 544조).'),
  ],
  'law-mistake': [
    KoreanNonfictionGlossaryItem(term: '중대한 과실', explanation: '조금만 주의했어도 알 수 있었던 아주 큰 부주의. 이러면 착오로 취소하기 어려워(민법 109조).'),
  ],
  'law-prescription': [
    KoreanNonfictionGlossaryItem(term: '시효', explanation: '일정한 시간이 지나면 권리가 생기거나 사라지게 하는 제도.'),
  ],
  'law-burden-of-proof': [
    KoreanNonfictionGlossaryItem(term: '증거', explanation: '어떤 사실이 있었음을 보여 주는 자료. 영상, 문서, 증인의 말 등.'),
  ],
  'law-apparent-agency': [
    KoreanNonfictionGlossaryItem(term: '대리권', explanation: '본인을 대신해 법률행위를 할 수 있는 자격.'),
  ],
  'law-tort': [
    KoreanNonfictionGlossaryItem(term: '고의', explanation: '결과를 알면서 일부러 한 것.'),
  ],
  'law-unauthorized-agency': [
    KoreanNonfictionGlossaryItem(term: '추인', explanation: '권한 없이 한 일을 본인이 나중에 인정하는 것. 그러면 효과가 생겨(민법 130·133조).'),
  ],
  'law-unjust-enrichment': [
    KoreanNonfictionGlossaryItem(term: '법률상 원인', explanation: '돈이나 물건을 가져도 되는 법적 이유. 계약이나 선물 같은 것.'),
  ],
  'law-acquisitive-prescription': [
    KoreanNonfictionGlossaryItem(term: '점유', explanation: '물건이나 땅을 실제로 차지해 쓰고 있는 것.'),
  ],
  'law-sincerity': [
    KoreanNonfictionGlossaryItem(term: '권리남용', explanation: '권리가 있어도 남을 괴롭히려고만 쓰면 허용되지 않는다는 원칙(민법 2조 2항).'),
  ],
};

const koreanNonfictionEconomyGlossary =
    <String, List<KoreanNonfictionGlossaryItem>>{
  'econ-opportunity': [
    KoreanNonfictionGlossaryItem(
      term: '기회비용',
      explanation: '어떤 선택을 하면서 포기한 대안 중 가장 큰 가치야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '매몰비용',
      explanation: '이미 지출해서 앞으로의 선택으로 되돌릴 수 없는 비용이야.',
    ),
  ],
  'econ-sunk': [
    KoreanNonfictionGlossaryItem(
      term: '매몰비용',
      explanation: '이미 써서 어떤 선택을 해도 돌아오지 않는 비용이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '기회비용',
      explanation: '선택 때문에 포기한 최선의 대안이 가진 가치야.',
    ),
  ],
  'econ-externality': [
    KoreanNonfictionGlossaryItem(
      term: '외부효과',
      explanation: '거래 당사자가 아닌 사람에게 이득이나 손해가 퍼지는 현상이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '외부경제·외부불경제',
      explanation: '제삼자에게 이득이 퍼지면 외부경제, 손해가 퍼지면 외부불경제야.',
    ),
  ],
  'econ-public-good': [
    KoreanNonfictionGlossaryItem(
      term: '공공재',
      explanation: '함께 써도 줄어들지 않고, 이용자를 막기 어려운 재화야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '비경합·비배제',
      explanation: '한 사람이 써도 다른 사람 몫이 줄지 않는 성질과 이용자를 막기 어려운 성질이야.',
    ),
  ],
  'econ-adverse-selection': [
    KoreanNonfictionGlossaryItem(
      term: '역선택',
      explanation: '계약 전 숨은 정보 때문에 위험한 유형이 시장에 더 많이 남는 현상이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '정보 비대칭',
      explanation: '거래에 중요한 정보를 한쪽이 다른 쪽보다 더 많이 가진 상태야.',
    ),
  ],
  'econ-moral-hazard': [
    KoreanNonfictionGlossaryItem(
      term: '도덕적 해이',
      explanation: '계약 뒤 상대가 행동을 모두 확인하기 어려운 틈을 타 주의를 덜 기울이는 현상이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '역선택',
      explanation: '계약 전에 숨은 정보 때문에 위험한 상대가 모이는 현상이야.',
    ),
  ],
  'econ-demand': [
    KoreanNonfictionGlossaryItem(
      term: '수요',
      explanation: '사려는 마음과 실제로 살 수 있는 능력을 함께 갖춘 양이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '공급',
      explanation: '판매자가 일정한 가격에 팔려고 내놓는 상품의 양이야.',
    ),
  ],
  'econ-supply': [
    KoreanNonfictionGlossaryItem(
      term: '공급',
      explanation: '판매자가 일정한 가격에 팔려고 내놓는 상품의 양이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '수요',
      explanation: '소비자가 사려고 하며 실제로 살 수 있는 상품의 양이야.',
    ),
  ],
  'econ-price-elasticity': [
    KoreanNonfictionGlossaryItem(
      term: '가격탄력성',
      explanation: '가격이 변할 때 수요량이나 공급량이 얼마나 민감하게 변하는지를 나타내는 정도야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '수요의 가격탄력성',
      explanation: '가격 변화율에 비해 수요량 변화율이 얼마나 큰지를 보는 값이야.',
    ),
  ],
  'econ-base-rate': [
    KoreanNonfictionGlossaryItem(
      term: '기준금리',
      explanation: '중앙은행이 정해서 여러 시장금리의 방향에 영향을 주는 정책금리야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '정책금리',
      explanation: '중앙은행이 물가와 경기 조절을 위해 사용하는 금리야.',
    ),
  ],
  'econ-gdp': [
    KoreanNonfictionGlossaryItem(
      term: '국내총생산',
      explanation: '일정 기간 한 나라 안에서 새로 생산된 최종 재화와 서비스의 가치 합계야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '최종재',
      explanation: '더 가공하지 않고 최종 소비나 투자에 쓰이는 재화야. 중간재를 중복해서 세지 않으려고 구분해.',
    ),
  ],
  'econ-comparative': [
    KoreanNonfictionGlossaryItem(
      term: '비교우위',
      explanation: '그 일을 선택할 때 포기하는 가치가 상대적으로 작은 상태야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '기회비용',
      explanation: '어떤 선택 때문에 포기한 최선의 대안이 가진 가치야.',
    ),
  ],
  'econ-marginal-utility': [
    KoreanNonfictionGlossaryItem(
      term: '한계효용',
      explanation: '재화나 서비스를 한 단위 더 소비할 때 새로 늘어나는 만족이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '총효용',
      explanation: '지금까지 소비한 모든 단위에서 얻은 만족을 합한 값이야.',
    ),
  ],
  'econ-inflation': [
    KoreanNonfictionGlossaryItem(
      term: '인플레이션',
      explanation: '여러 상품과 서비스의 물가 수준이 지속적으로 오르는 현상이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '디플레이션',
      explanation: '여러 상품과 서비스의 물가 수준이 지속적으로 내리는 현상이야.',
    ),
  ],
  'econ-scale': [
    KoreanNonfictionGlossaryItem(
      term: '규모의 경제',
      explanation: '생산량이 늘 때 제품 한 개당 평균비용이 줄어드는 현상이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '평균비용',
      explanation: '총비용을 생산량으로 나눈, 제품 한 개에 들어가는 평균적인 비용이야.',
    ),
  ],
  'econ-absolute': [
    KoreanNonfictionGlossaryItem(
      term: '절대우위',
      explanation: '같은 자원으로 상대보다 더 많이 생산할 수 있는 능력이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '비교우위',
      explanation: '그 일을 할 때 포기하는 가치가 상대보다 작은 상태야.',
    ),
  ],
  'econ-free-rider': [
    KoreanNonfictionGlossaryItem(
      term: '무임승차',
      explanation: '대가를 내지 않고 다른 사람이 만든 이득을 누리는 행동이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '공공재',
      explanation: '이용자를 막기 어렵고 함께 써도 줄어들지 않는 재화야.',
    ),
  ],
  'econ-asymmetry': [
    KoreanNonfictionGlossaryItem(
      term: '정보 비대칭',
      explanation: '거래에 중요한 정보를 한쪽이 다른 쪽보다 더 많이 가진 상태야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '도덕적 해이',
      explanation: '계약 뒤 행동을 감시하기 어려운 틈을 타 주의를 덜 기울이는 현상이야.',
    ),
  ],
  'econ-deflation': [
    KoreanNonfictionGlossaryItem(
      term: '디플레이션',
      explanation: '여러 상품과 서비스의 물가 수준이 지속적으로 내리는 현상이야.',
    ),
    KoreanNonfictionGlossaryItem(
      term: '인플레이션',
      explanation: '여러 상품과 서비스의 물가 수준이 지속적으로 오르는 현상이야.',
    ),
  ],
};

const koreanNonfictionGlossaryById = <String, List<KoreanNonfictionGlossaryItem>>{
  ...koreanNonfictionLawGlossary,
  ...koreanNonfictionEconomyGlossary,
};
