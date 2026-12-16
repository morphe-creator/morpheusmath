/// 「대항해 모페 거상」 공용 열거형·상수.
///
/// 이 폴더(domain/)는 Flutter를 import하지 않는 순수 Dart 계층이에요.
/// UI·애니메이션은 여기 값과 이벤트만 구독해서 움직여요.
library;

/// 현실 시간 ↔ 게임 시간 배속. 현실 10분 = 게임 1일(×144).
const int kSailMsPerGameDay = 10 * 60 * 1000;

/// 한 시즌 = 현실 7일.
const int kSailSeasonRealMs = 7 * 24 * 60 * 60 * 1000;

/// 게임 1년 = 360일(계절당 90일). 현실로는 60시간(2.5일)이라
/// 한 시즌(현실 1주일) 동안 계절이 약 11번 바뀌어요.
const int kSailDaysPerYear = 360;
const int kSailDaysPerSeasonOfYear = 90;

/// 시작 자금(두캇).
const int kSailStartGold = 1500;

/// 선단 최대 척수.
const int kSailMaxShips = 5;

/// 진도·저장 키 접두사(다른 학습 진도와 완전히 분리).
const String kSailKeyPrefix = 'social_sim_sail_v1:';

enum SailSeason { spring, summer, autumn, winter }

extension SailSeasonText on SailSeason {
  String get label => switch (this) {
        SailSeason.spring => '봄',
        SailSeason.summer => '여름',
        SailSeason.autumn => '가을',
        SailSeason.winter => '겨울',
      };
}

/// 날씨. 해상 4종 + 폭풍, 육상 3종.
enum SailWeather {
  clear,
  tailwind,
  headwind,
  fog,
  storm,
  sandstorm,
  heavyRain,
  snowstorm,
}

extension SailWeatherText on SailWeather {
  String get label => switch (this) {
        SailWeather.clear => '쾌청',
        SailWeather.tailwind => '순풍',
        SailWeather.headwind => '역풍',
        SailWeather.fog => '안개',
        SailWeather.storm => '폭풍',
        SailWeather.sandstorm => '모래폭풍',
        SailWeather.heavyRain => '폭우',
        SailWeather.snowstorm => '눈보라',
      };

  /// 그날 나아가는 비율(1.0 = 평소).
  double get speedFactor => switch (this) {
        SailWeather.clear => 1.0,
        SailWeather.tailwind => 1.3,
        SailWeather.headwind => 0.7,
        SailWeather.fog => 0.8,
        SailWeather.storm => 0.45,
        SailWeather.sandstorm => 0.5,
        SailWeather.heavyRain => 0.75,
        SailWeather.snowstorm => 0.5,
      };

  bool get isBad => speedFactor < 1.0;
}

/// 날씨가 적용되는 지역.
enum SailRegion { atlantic, mediterranean, indian, eastAsia, desert, alps }

extension SailRegionText on SailRegion {
  String get label => switch (this) {
        SailRegion.atlantic => '대서양',
        SailRegion.mediterranean => '지중해',
        SailRegion.indian => '인도양',
        SailRegion.eastAsia => '동아시아 바다',
        SailRegion.desert => '사막·홍해',
        SailRegion.alps => '알프스 고개',
      };

  bool get isLand => this == SailRegion.desert || this == SailRegion.alps;
}

/// 경로 종류: 해로(배) / 육로(대상·카라반).
enum SailRouteKind { sea, land }

/// 경로 성격: 안전 경로 / 빠르지만 위험한 지름길 / 보통.
enum SailRouteStyle { normal, safe, shortcut }

/// 항구에서의 품목 역할.
enum SailGoodRole { producer, consumer, neutral }

/// 항해 중 벌어지는 일(연출 트리거용 타입).
enum SailVoyageEventType {
  depart,
  tailwind,
  headwindDelay,
  fogDelay,
  storm,
  sandstorm,
  snowstorm,
  pirateAttack,
  banditAttack,
  guardsRepelled,
  customsCheck,
  emergencySupplies,
  arrive,
}

/// 흥정 상태(연출 트리거용).
enum SailHaggleStatus { none, success, refused, locked }

/// 뉴스 종류.
enum SailNewsType { bumper, fad, war, pirates, stormWarning, drought, festival, shipmentLoss }

/// 알림 종류.
enum SailNoticeKind { arrival, dailyReport, seasonEnd }
