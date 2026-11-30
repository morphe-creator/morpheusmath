import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 프로필에 저장하는 학년 선택. 계정 역할 enum은 만들지 않는다.
///
/// [none]은 「학년 없음(보호자·일반 학습자)」이며 진단 권유를 건너뛴다.
/// 나중에 계정 역할 필드가 생기면 [shouldSkipDiagnosticOffer]만 연결하면 된다.
///
/// 저장값은 [id](enum 이름)이므로 값 순서를 바꿔도 기존 저장값(m1..h3, none)은
/// 그대로 읽힌다. 초1~6(e1..e6)은 입학시험용으로 추가했다.
enum LearnerGradeChoice {
  e1,
  e2,
  e3,
  e4,
  e5,
  e6,
  m1,
  m2,
  m3,
  h1,
  h2,
  h3,
  none;

  String get id => name;

  String get labelKo => switch (this) {
        LearnerGradeChoice.e1 => '초1',
        LearnerGradeChoice.e2 => '초2',
        LearnerGradeChoice.e3 => '초3',
        LearnerGradeChoice.e4 => '초4',
        LearnerGradeChoice.e5 => '초5',
        LearnerGradeChoice.e6 => '초6',
        LearnerGradeChoice.m1 => '중1',
        LearnerGradeChoice.m2 => '중2',
        LearnerGradeChoice.m3 => '중3',
        LearnerGradeChoice.h1 => '고1',
        LearnerGradeChoice.h2 => '고2',
        LearnerGradeChoice.h3 => '고3',
        LearnerGradeChoice.none => '학년 없음(보호자·일반 학습자)',
      };

  bool get skipsDiagnostic => this == LearnerGradeChoice.none;

  bool get isElementary => switch (this) {
        LearnerGradeChoice.e1 ||
        LearnerGradeChoice.e2 ||
        LearnerGradeChoice.e3 ||
        LearnerGradeChoice.e4 ||
        LearnerGradeChoice.e5 ||
        LearnerGradeChoice.e6 =>
          true,
        _ => false,
      };

  /// 초1·초2(초저). 입학시험 문항 수·영문법 생략 판단에 쓴다.
  bool get isEarlyElementary =>
      this == LearnerGradeChoice.e1 || this == LearnerGradeChoice.e2;

  /// 기존 수학 진단평가(중1~고3)의 대상. 초등은 아직 null이며
  /// 입학시험 초등 수학 풀(2단계 이후)로 연결한다.
  MathDiagnosticTarget? get diagnosticTarget => switch (this) {
        LearnerGradeChoice.m1 => MathDiagnosticTarget.m1,
        LearnerGradeChoice.m2 => MathDiagnosticTarget.m2,
        LearnerGradeChoice.m3 => MathDiagnosticTarget.m3,
        LearnerGradeChoice.h1 => MathDiagnosticTarget.h1,
        LearnerGradeChoice.h2 => MathDiagnosticTarget.h2,
        LearnerGradeChoice.h3 => MathDiagnosticTarget.h3,
        LearnerGradeChoice.e1 ||
        LearnerGradeChoice.e2 ||
        LearnerGradeChoice.e3 ||
        LearnerGradeChoice.e4 ||
        LearnerGradeChoice.e5 ||
        LearnerGradeChoice.e6 ||
        LearnerGradeChoice.none =>
          null,
      };

  /// 기존 수학 진단평가를 바로 쓸 수 있는 학년인지.
  bool get supportsMathDiagnostic => diagnosticTarget != null;

  GradeBand? get gradeBand => switch (this) {
        LearnerGradeChoice.e1 ||
        LearnerGradeChoice.e2 ||
        LearnerGradeChoice.e3 ||
        LearnerGradeChoice.e4 ||
        LearnerGradeChoice.e5 ||
        LearnerGradeChoice.e6 =>
          GradeBand.elementary,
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

  /// 한 학년 위. 고3·학년 없음은 null.
  LearnerGradeChoice? get nextGrade => switch (this) {
        LearnerGradeChoice.h3 || LearnerGradeChoice.none => null,
        _ => LearnerGradeChoice.values[index + 1],
      };

  /// 한 학년 아래. 초1·학년 없음은 null.
  LearnerGradeChoice? get previousGrade => switch (this) {
        LearnerGradeChoice.e1 || LearnerGradeChoice.none => null,
        _ => LearnerGradeChoice.values[index - 1],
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
