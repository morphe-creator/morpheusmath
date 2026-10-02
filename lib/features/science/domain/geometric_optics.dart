/// 거울·렌즈 광학대. 1/f = 1/u + 1/v 식은 화면에 쓰지 않는다.
///
/// 부호: 모으는 소자(오목거울·볼록렌즈) f>0, 퍼뜨리는 소자(볼록거울·오목렌즈) f<0.
/// 물체 거리 u>0. 실상 v>0, 허상 v<0.
class GeometricOptics {
  GeometricOptics._();

  static const fAbs = 1.0;
  static const objectMin = 0.38;
  static const objectMax = 4.2;
  static const screenMin = 0.45;
  static const screenMax = 5.0;
  static const objectDefault = 2.2;
  static const screenDefault = 2.0;
  static const focusSlack = 0.14;

  static double focalLength({required bool converging}) =>
      converging ? fAbs : -fAbs;

  static OpticsImage image({
    required bool converging,
    required double objectDistance,
  }) {
    final f = focalLength(converging: converging);
    final u = objectDistance.clamp(objectMin, objectMax);
    final inv = 1 / f - 1 / u;
    if (inv.abs() < 1e-8) {
      return const OpticsImage(
        distance: double.infinity,
        magnification: 0,
        real: false,
        atInfinity: true,
      );
    }
    final v = 1 / inv;
    return OpticsImage(
      distance: v,
      magnification: -v / u,
      real: v > 0,
      atInfinity: false,
    );
  }

  /// 실상이 스크린에 맺히는 정도. 0이면 흐림, 1이면 또렷.
  static double screenSharpness({
    required OpticsImage image,
    required double screenDistance,
  }) {
    if (image.atInfinity || !image.real) return 0;
    final miss = (screenDistance - image.distance).abs();
    final slack = focusSlack * fAbs;
    if (miss >= slack * 3) return 0;
    return (1 - miss / (slack * 3)).clamp(0.0, 1.0);
  }

  static bool onScreen(OpticsImage image, double screenDistance) =>
      screenSharpness(image: image, screenDistance: screenDistance) >= 0.55;

  static String natureKo(OpticsImage image) {
    if (image.atInfinity) return '상이 아주 멀리 가서 스크린에 안 모인다.';
    if (!image.real) {
      if (image.magnification.abs() > 1.05) {
        return '허상 · 바로 서고 더 크다. 스크린에는 안 맺힌다.';
      }
      if (image.magnification.abs() < 0.95) {
        return '허상 · 바로 서고 더 작다. 스크린에는 안 맺힌다.';
      }
      return '허상 · 바로 선다. 스크린에는 안 맺힌다.';
    }
    final inverted = image.magnification < 0;
    final bigger = image.magnification.abs() > 1.05;
    final smaller = image.magnification.abs() < 0.95;
    final pose = inverted ? '거꾸로' : '바로 서고';
    if (bigger) return '실상 · $pose 더 크다.';
    if (smaller) return '실상 · $pose 더 작다.';
    return '실상 · $pose 크기는 비슷하다.';
  }
}

class OpticsImage {
  const OpticsImage({
    required this.distance,
    required this.magnification,
    required this.real,
    required this.atInfinity,
  });

  /// 소자에서 상까지. 실상 +, 허상 −.
  final double distance;
  final double magnification;
  final bool real;
  final bool atInfinity;
}

enum OpticsKind { mirror, lens }

extension OpticsKindX on OpticsKind {
  String get titleKo => switch (this) {
        OpticsKind.mirror => '오목·볼록 거울',
        OpticsKind.lens => '볼록·오목 렌즈',
      };

  String convergingLabel(bool converging) => switch (this) {
        OpticsKind.mirror => converging ? '오목거울' : '볼록거울',
        OpticsKind.lens => converging ? '볼록렌즈' : '오목렌즈',
      };

  String get benchHint => switch (this) {
        OpticsKind.mirror =>
          '물체와 스크린은 거울 앞(같은 쪽)에 둔다. 실상이면 스크린 거리를 상 거리에 맞춘다.',
        OpticsKind.lens =>
          '물체는 렌즈 왼쪽, 스크린은 오른쪽. 실상이면 렌즈와 스크린 거리를 상 거리에 맞춘다.',
      };
}
