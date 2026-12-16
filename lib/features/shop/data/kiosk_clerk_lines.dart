import 'dart:math';

/// 매점 알바 하나 대사 무드.
enum KioskClerkMood {
  idle,
  afterPurchase,
  afterExchange,
  afterAd,
  afterOrbAd,
  lowStars,
}

/// 학교 매점 알바생 하나. (은설/흑설과 별개)
class KioskClerk {
  const KioskClerk._();

  static const name = '하나';
  static const sd = 'assets/image/intro/kiosk_clerk_sd.webp';
  static const bust = 'assets/image/intro/kiosk_clerk_bust.webp';

  static const _idle = <String>[
    '어서 와. 필요한 별 골라 봐.',
    '만능은 하늘·노랑으로 바꿔 쓸 수 있어.',
    '광고 보면 만능이 조금 들어와.',
    '광고 보면 호롱의 구슬도 하루 세 개까지 받을 수 있어.',
    '선생님 구독도 진열에 있어. 눌러 보면 설명해 줄게.',
    '기숙사 가기 전에 충전하고 가.',
  ];

  static const _afterPurchase = <String>['결제 완료. 만능 들어왔어.', '충전됐다. 다음에 또 들러.'];

  static const _afterExchange = <String>[
    '교환 끝. 바로 쓸 수 있어.',
    '만능 빠지고, 바꾼 별이 들어왔어.',
  ];

  static const _afterAd = <String>['광고 확인. 만능 넣어 뒀어.', '별 들어왔어.'];

  static const _afterOrbAd = <String>[
    '광고 확인. 호롱의 구슬 넣어 뒀어.',
    '구슬 들어왔어. 이야기나 휴게실에서 쓸 수 있어.',
  ];

  static const _lowStars = <String>[
    '별이 비었네. 광고나 충전부터 할까?',
    '만능부터 채워 봐. 그다음 바꿔 줄게.',
  ];

  static List<String> linesFor(KioskClerkMood m) {
    return switch (m) {
      KioskClerkMood.idle => _idle,
      KioskClerkMood.afterPurchase => _afterPurchase,
      KioskClerkMood.afterExchange => _afterExchange,
      KioskClerkMood.afterAd => _afterAd,
      KioskClerkMood.afterOrbAd => _afterOrbAd,
      KioskClerkMood.lowStars => _lowStars,
    };
  }

  /// [previous] 와 같지 않은 줄을 고른다.
  static String pick(KioskClerkMood m, {String? previous, Random? random}) {
    final lines = linesFor(m);
    if (lines.isEmpty) return '';
    if (lines.length == 1) return lines.first;
    final rng = random ?? Random();
    String next;
    do {
      next = lines[rng.nextInt(lines.length)];
    } while (next == previous);
    return next;
  }
}
