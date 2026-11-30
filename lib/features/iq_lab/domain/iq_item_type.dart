/// IQ측정실 유형. 이름은 장소 이름일 뿐, 지능 검사가 아니다.
class IqItemType {
  const IqItemType({
    required this.id,
    required this.labelKo,
    required this.blurbKo,
  });

  final String id;
  final String labelKo;
  final String blurbKo;
}

abstract final class IqItemTypes {
  static const matrix = IqItemType(
    id: 'matrix',
    labelKo: '행렬',
    blurbKo: '빈칸에 들어갈 도형을 고른다.',
  );
  static const series = IqItemType(
    id: 'series',
    labelKo: '수열',
    blurbKo: '이어질 다음 항을 고른다.',
  );
  static const analogy = IqItemType(
    id: 'analogy',
    labelKo: '유추',
    blurbKo: '같은 관계로 짝을 고른다.',
  );
  static const oddOne = IqItemType(
    id: 'odd_one',
    labelKo: '다른 것 찾기',
    blurbKo: '규칙에서 벗어난 것을 고른다.',
  );
  static const rotation = IqItemType(
    id: 'rotation',
    labelKo: '회전',
    blurbKo: '도형을 돌린 모습을 고른다.',
  );
  static const folding = IqItemType(
    id: 'folding',
    labelKo: '접기',
    blurbKo: '접었다 펼친 무늬를 고른다.',
  );
  static const numberRule = IqItemType(
    id: 'number_rule',
    labelKo: '규칙',
    blurbKo: '수나 기호의 규칙을 찾아 빈칸을 채운다.',
  );
  static const symmetry = IqItemType(
    id: 'symmetry',
    labelKo: '대칭',
    blurbKo: '거울에 비친 모습을 고른다.',
  );

  static const all = <IqItemType>[
    matrix,
    series,
    analogy,
    oddOne,
    rotation,
    folding,
    numberRule,
    symmetry,
  ];

  static IqItemType byId(String id) {
    for (final type in all) {
      if (type.id == id) return type;
    }
    throw ArgumentError.value(id, 'id', '알 수 없는 IQ 유형');
  }
}
