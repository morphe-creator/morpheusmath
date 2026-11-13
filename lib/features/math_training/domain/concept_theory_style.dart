import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 개념 정리 공통 원칙 (정수 연산 정리 방식).
///
/// 1. **구하는 값의 의미**를 먼저 말한다 (무엇을 세나, 어디를 가나).
/// 2. **인과**를 말한다 (왜 그 식·그 규칙이 나오나 — 공간·상황 이미지).
/// 3. 공식은 이미지 다음에 짧게.
/// 4. 예제로 한 번 따라 가고, 점검 질문으로 닫는다.
/// 5. 강조는 `**…**` 가 아니라 '작은따옴표' 또는 “인용”을 쓴다.
///
/// 권장 페이지 흐름 (4장):
///   【1. 무엇을 보나】 → 【2. 왜 그런가】 → 【3. 예제】 → 【4. 점검·다음】
class ConceptTheoryStyle {
  ConceptTheoryStyle._();

  static String d(String left, String right) => DualPaneText.encode(left, right);

  /// 4장 스토리 골격. 짧은 공식 레벨을 정수식 구조로 펼칠 때 사용.
  static List<String> fourPage({
    required String whatTitle,
    required String whatLeft,
    required String whatRight,
    required String whyLeft,
    required String whyRight,
    required String exampleLeft,
    required String exampleRight,
    String checkLeft = '【4. 점검】\n'
        '· 구하는 값이 무엇인가?\n'
        '· 그림·상황과 식이 맞는가?\n'
        '· 검산할 수 있는가?',
    String checkRight = '막히면 1페이지(의미)로 돌아가세요.\n\n'
        '「문제 시작」으로 연습!',
  }) {
    return [
      d('【1. $whatTitle】\n$whatLeft', whatRight),
      d('【2. 왜 그런가】\n$whyLeft', whyRight),
      d('【3. 예제】\n$exampleLeft', exampleRight),
      d(checkLeft, checkRight),
    ];
  }

  /// 원리·공식이 나오는 레벨: 의미 → 쉬운 증명/유도 → 예 → 점검
  static List<String> withProof({
    required String meaningLeft,
    required String meaningRight,
    required String proofLeft,
    required String proofRight,
    required String exampleLeft,
    required String exampleRight,
    String checkLeft = '【4. 점검】\n'
        '· 공식의 각 항이 그림에서 어디인가?\n'
        '· 전개·검산으로 확인했는가?',
    String checkRight = '증명 아이디어만 기억해도\n'
        '비슷한 식을 스스로 만들 수 있습니다.\n\n'
        '「문제 시작」으로 연습!',
  }) {
    return [
      d('【1. 무엇을 말하나】\n$meaningLeft', meaningRight),
      d('【2. 왜 성립하나 (쉬운 증명)】\n$proofLeft', proofRight),
      d('【3. 예제】\n$exampleLeft', exampleRight),
      d(checkLeft, checkRight),
    ];
  }
}
