import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';

/// 어휘평가 중급(3·4학년) 풀 연결점.
///
/// 진단 화면, 로비, 학습 계획은 이 파일을 통해 3·4학년 은행만 읽으면 된다.
/// 이 저장소는 그 화면을 알지 않으며, 여기서 그 파일들을 수정하지 않는다.
abstract final class Grade34DiagnosticHook {
  /// 본관 3·4학년 출제 대상(뜻이 있는 낱말). 민감 어휘는 빠진다.
  static List<Grade34VocabEntry> intermediatePool() =>
      Grade34Vocab.diagnosticIntermediatePool();
}
