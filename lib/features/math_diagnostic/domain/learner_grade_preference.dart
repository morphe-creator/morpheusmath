import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 프로필에 저장하는 학년 선택. 계정 역할 enum은 만들지 않는다.
///
/// [none]은 「학년 없음(보호자·일반 학습자)」이며 진단 권유를 건너뛴다.
/// 나중에 계정 역할 필드가 생기면 [shouldSkipDiagnosticOffer]만 연결하면 된다.
enum LearnerGradeChoice {
  m1,
  m2,
  m3,
  h1,
  h2,
  h3,
  none;

  String get id => name;

  String get labelKo => switch (this) {
        LearnerGradeChoice.m1 => '중1',
        LearnerGradeChoice.m2 => '중2',
        LearnerGradeChoice.m3 => '중3',
        LearnerGradeChoice.h1 => '고1',
        LearnerGradeChoice.h2 => '고2',
        LearnerGradeChoice.h3 => '고3',
        LearnerGradeChoice.none => '학년 없음(보호자·일반 학습자)',
      };

  bool get skipsDiagnostic => this == LearnerGradeChoice.none;

  MathDiagnosticTarget? get diagnosticTarget => switch (this) {
        LearnerGradeChoice.m1 => MathDiagnosticTarget.m1,
        LearnerGradeChoice.m2 => MathDiagnosticTarget.m2,
        LearnerGradeChoice.m3 => MathDiagnosticTarget.m3,
        LearnerGradeChoice.h1 => MathDiagnosticTarget.h1,
        LearnerGradeChoice.h2 => MathDiagnosticTarget.h2,
        LearnerGradeChoice.h3 => MathDiagnosticTarget.h3,
        LearnerGradeChoice.none => null,
      };

  GradeBand? get gradeBand => switch (this) {
        LearnerGradeChoice.m1 ||
        LearnerGradeChoice.m2 ||
        LearnerGradeChoice.m3 =>
          GradeBand.middle,
        LearnerGradeChoice.h1 ||
        LearnerGradeChoice.h2 ||
        LearnerGradeChoice.h3 =>
          GradeBand.high,
        LearnerGradeChoice.none => null,
      };

  static LearnerGradeChoice? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final v in LearnerGradeChoice.values) {
      if (v.id == raw) return v;
    }
    return null;
  }
}

/// 미래 역할 필드 연결 지점. 지금은 학년 없음만 건너뛴다. 역할 enum은 추가하지 않는다.
bool shouldSkipDiagnosticOffer(LearnerGradeChoice? grade) {
  return grade?.skipsDiagnostic ?? false;
}

bool needsLearnerGradePrompt(LearnerGradeChoice? grade) => grade == null;
