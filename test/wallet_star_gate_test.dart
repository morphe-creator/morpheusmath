import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

void main() {
  test('하늘 별 환급은 정답률 90% 이상', () {
    expect(
      WalletStarGate.isHighGradeAccuracy(correct: 9, total: 10),
      isTrue,
    );
    expect(
      WalletStarGate.isHighGradeAccuracy(correct: 8, total: 10),
      isFalse,
    );
    expect(
      WalletStarGate.isHighGradeAccuracy(correct: 0, total: 0),
      isFalse,
    );
  });
}
