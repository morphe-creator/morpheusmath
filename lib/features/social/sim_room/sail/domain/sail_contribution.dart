/// 「대항해 모페 거상」 동료 기여 표시(Patch 2).
///
/// 같은 계획에서 동료 효과가 없을 때와 있을 때를 비교한 값을 금액·시간·
/// 확률로 분리해 보여 줘요. 매입(이네스)·판매(마테오)·출항(아미나·토마스·
/// 라시드·바이올렛)·정산 화면이 같은 기록을 써요.
library;

/// 직군 id → 동료 이름.
const Map<String, String> kSailCompanionNames = {
  'negotiator': '이네스',
  'accountant': '마테오',
  'navigator': '아미나',
  'sailor': '토마스',
  'guard': '라시드',
  'secretary': '바이올렛',
};

String sailCompanionName(String id) => kSailCompanionNames[id] ?? id;

/// 동료 한 명이 이번 거래·항해에서 바꾼 것.
class SailContribution {
  const SailContribution({
    required this.companionId,
    required this.label,
    this.amount = 0,
    this.timeDaysSaved = 0,
    this.probabilityDelta = 0,
    this.detail = '',
  });

  final String companionId;

  /// 무엇을 바꿨는지(예: '매입가 절약').
  final String label;

  /// 금액 기여(두캇, 양수면 이득).
  final int amount;

  /// 아낀 항해 시간(게임 일, 양수면 단축).
  final double timeDaysSaved;

  /// 확률 변화(비율, 예: -0.05 = 습격 확률 -5%p).
  final double probabilityDelta;

  final String detail;

  String get name => sailCompanionName(companionId);

  bool get isEmpty => amount == 0 && timeDaysSaved == 0 && probabilityDelta == 0;

  /// 화면 칩·한 줄 표시. 예: '이네스: 매입가에서 32두캇 절약'
  String get displayText {
    final parts = <String>[];
    if (amount != 0) {
      parts.add(amount > 0 ? '$amount두캇 이득' : '${-amount}두캇 손해');
    }
    if (timeDaysSaved != 0) {
      final d = timeDaysSaved.abs().toStringAsFixed(1);
      parts.add(timeDaysSaved > 0 ? '항해 $d일 단축' : '항해 $d일 지연');
    }
    if (probabilityDelta != 0) {
      final pp = (probabilityDelta.abs() * 100).toStringAsFixed(probabilityDelta.abs() < 0.01 ? 1 : 0);
      parts.add('확률 ${probabilityDelta > 0 ? '+' : '−'}$pp%p');
    }
    final tail = parts.isEmpty ? '' : ' (${parts.join(' · ')})';
    return '$name: $label$tail${detail.isEmpty ? '' : ' · $detail'}';
  }

  Map<String, dynamic> toJson() => {
        'id': companionId,
        'l': label,
        if (amount != 0) 'a': amount,
        if (timeDaysSaved != 0) 't': timeDaysSaved,
        if (probabilityDelta != 0) 'p': probabilityDelta,
        if (detail.isNotEmpty) 'd': detail,
      };

  factory SailContribution.fromJson(Map<String, dynamic> j) => SailContribution(
        companionId: j['id'] as String? ?? '',
        label: j['l'] as String? ?? '',
        amount: (j['a'] as num?)?.toInt() ?? 0,
        timeDaysSaved: (j['t'] as num?)?.toDouble() ?? 0,
        probabilityDelta: (j['p'] as num?)?.toDouble() ?? 0,
        detail: j['d'] as String? ?? '',
      );
}

/// 메인 화면 기회 카드(단순화): 오늘의 기회·핵심 위험·동료 기여·바로 출항을
/// 한 장에 압축한 표시 모델. 세부 장부는 출항 패널에서 봐요.
class SailOpportunityCard {
  const SailOpportunityCard({
    required this.dest,
    required this.headline,
    required this.netLow,
    required this.netHigh,
    required this.perDay,
    required this.riskLabel,
    required this.infoLabel,
    required this.cargoLabel,
    required this.companionChips,
    required this.warning,
    required this.canLaunch,
  });

  /// 추천 목적지 항구 id(없으면 빈 문자열).
  final String dest;
  final String headline;

  /// 예상 순이익 범위(두캇). 시세를 모르면 null.
  final int? netLow;
  final int? netHigh;

  /// 항해 시간당 기대이익(두캇/게임 일).
  final int? perDay;

  final String riskLabel;

  /// 정보 신선도·품질 한 줄.
  final String infoLabel;

  /// 보유 화물·적재량 한 줄.
  final String cargoLabel;

  /// 동료 기여 칩(최대 3개).
  final List<String> companionChips;

  /// 핵심 위험 한 줄(없으면 빈 문자열).
  final String warning;

  final bool canLaunch;
}
