import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';

/// 어휘평가 초급 풀 연결점.
///
/// 진단 화면, 로비, 학습 계획은 이 파일을 통해 초급 은행만 읽으면 된다.
/// 이 저장소는 그 화면을 알지 않으며, 여기서 그 파일들을 수정하지 않는다.
abstract final class AnnexGrade12DiagnosticHook {
  /// 별관 1·2학년 출제 대상(뜻이 있는 낱말). 13단계 민감 어휘는 빠진다.
  static List<AnnexGrade12VocabEntry> beginnerPool() =>
      AnnexGrade12Vocab.diagnosticBeginnerPool();
}
