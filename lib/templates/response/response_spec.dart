/// 공용 답변 대응 모듈 — 데이터 쪽.
///
/// 단원 데이터는 문항마다 대응 방식 하나를 **데이터로만** 고른다(단원별 대응 코드 금지).
///   basic   : 기본 대응(정답/오답 표시 + 해설). 아무것도 적지 않으면 이것.
///   ox      : O/X + 몰라요
///   choice  : 객관식 · ㄱㄴㄷ 조합형(보기별 오개념 피드백)
///   numeric : 수치 입력(6/4 = 1.5 동치, 단위 누락, 부호 실수, 흔한 오답값별 피드백)
///   steps   : 단계별 풀이(틀린 단계의 힌트만)
/// 모든 방식 공통: 힌트 → 재시도 → 해설/보충 분기, 학생 질문 버튼 답변([AskKind]).
library;

/// 학생 질문 버튼.
enum AskKind {
  why('왜 그래요?'),
  again('다시 설명해 줘요'),
  example('예시 보여 줘요');

  const AskKind(this.label);
  final String label;
}

/// 대응 방식 공통 칸.
sealed class ResponseSpec {
  const ResponseSpec({
    this.hints = const [],
    this.explanation = '',
    this.remedial,
    this.typeId,
    this.maxTries = 2,
    this.ask = const {},
  });

  /// 오답 뒤 차례로 보여 줄 힌트(재시도 전).
  final List<String> hints;

  /// 해설(정답 뒤 · 재시도 소진 뒤).
  final String explanation;

  /// 보충 설명(같은 오개념으로 두 번 틀리면 해설 대신). 없으면 해설.
  final String? remedial;

  /// 문제 유형 id(약점 기록 · 연속 정답 뒤 다음 유형 제안 단위).
  final String? typeId;

  /// 몇 번까지 풀 수 있는지(처음 + 재시도). 기본 2.
  final int maxTries;

  /// 질문 버튼에 미리 써 둔 호롱이 답변. 비어 있으면 해설 · 힌트에서 고른다.
  final Map<AskKind, String> ask;

  /// 대응 방식 이름(데이터 · README 와 같은 이름).
  String get mode;

  /// 대응 방식 이름 목록(README 「대응 방식」 표와 같아야 한다).
  static const List<String> modes = ['basic', 'ox', 'choice', 'numeric', 'steps'];

  /// 원고 · JSON 데이터에서 읽기: {'mode': 'numeric', 'answer': '3/2', ...}. mode 가 없으면 basic.
  static ResponseSpec fromMap(Map<String, Object?> m) {
    List<String> strs(Object? v) => [for (final x in (v as List?) ?? const []) '$x'];
    final hints = strs(m['hints']);
    final explanation = (m['explanation'] as String?) ?? '';
    final remedial = m['remedial'] as String?;
    final typeId = m['typeId'] as String?;
    final maxTries = (m['maxTries'] as num?)?.toInt() ?? 2;
    final ask = <AskKind, String>{
      for (final k in AskKind.values)
        if ((m['ask'] as Map?)?[k.name] is String) k: (m['ask'] as Map)[k.name] as String,
    };
    switch (m['mode'] ?? 'basic') {
      case 'basic':
        return BasicResponse(
          answer: '${m['answer']}',
          hints: hints, explanation: explanation, remedial: remedial, typeId: typeId, maxTries: maxTries, ask: ask);
      case 'ox':
        return OxResponse(
          truth: m['truth'] == true,
          wrongWhy: m['wrongWhy'] as String?,
          hints: hints, explanation: explanation, remedial: remedial, typeId: typeId, maxTries: maxTries, ask: ask);
      case 'choice':
        return ChoiceResponse(
          options: [
            for (final o in (m['options'] as List? ?? const []).cast<Map>())
              ChoiceOption('${o['text']}',
                  why: (o['why'] as String?) ?? '',
                  ok: o['ok'] == true,
                  tag: o['tag'] as String?,
                  combo: o['combo'] == null ? null : strs(o['combo']).toSet()),
          ],
          bogi: [
            for (final b in (m['bogi'] as List? ?? const []).cast<Map>())
              BogiStatement('${b['label']}', '${b['text']}', truth: b['truth'] == true, why: (b['why'] as String?) ?? ''),
          ],
          hints: hints, explanation: explanation, remedial: remedial, typeId: typeId, maxTries: maxTries, ask: ask);
      case 'numeric':
        return NumericResponse(
          answer: '${m['answer']}',
          unit: (m['unit'] as String?) ?? '',
          requireUnit: m['requireUnit'] == true,
          wrongValues: {
            for (final e in ((m['wrongValues'] as Map?) ?? const {}).entries)
              '${e.key}': WrongNote('${(e.value as Map)['feedback']}', tag: (e.value as Map)['tag'] as String?),
          },
          hints: hints, explanation: explanation, remedial: remedial, typeId: typeId, maxTries: maxTries, ask: ask);
      case 'steps':
        return StepsResponse(
          steps: [
            for (final s in (m['steps'] as List? ?? const []).cast<Map>())
              SolutionStep('${s['label']}', '${s['answer']}', hint: (s['hint'] as String?) ?? '', tag: s['tag'] as String?),
          ],
          hints: hints, explanation: explanation, remedial: remedial, typeId: typeId, maxTries: maxTries, ask: ask);
      default:
        throw ArgumentError('알 수 없는 대응 방식: ${m['mode']} (README 「대응 방식」 표에 있는 이름만 씁니다)');
    }
  }
}

/// 기본 대응: 글 · 수가 같으면 정답, 아니면 오답 + 해설.
class BasicResponse extends ResponseSpec {
  const BasicResponse({required this.answer, super.hints, super.explanation, super.remedial, super.typeId, super.maxTries, super.ask});
  final String answer;
  @override
  String get mode => 'basic';
}

/// O/X + 몰라요.
class OxResponse extends ResponseSpec {
  const OxResponse({required this.truth, this.wrongWhy, super.hints, super.explanation, super.remedial, super.typeId, super.maxTries, super.ask});

  /// 지문이 옳으면 true(정답 O).
  final bool truth;

  /// 틀렸을 때 호롱이 말(없으면 해설).
  final String? wrongWhy;
  @override
  String get mode => 'ox';
}

/// 객관식 보기 하나.
class ChoiceOption {
  const ChoiceOption(this.text, {this.why = '', this.ok = false, this.tag, this.combo});
  final String text;

  /// 이 보기를 골랐을 때 호롱이 피드백(정답이면 원리, 오답이면 왜 틀렸는지).
  final String why;
  final bool ok;

  /// 오개념 태그(약점 기록).
  final String? tag;

  /// ㄱㄴㄷ 조합형이면 이 보기가 고른 진술 이름들(예: {'ㄱ', 'ㄷ'}).
  final Set<String>? combo;
}

/// ㄱㄴㄷ 진술 하나({statement, truth, why} 진술 은행 형식과 같다).
class BogiStatement {
  const BogiStatement(this.label, this.text, {required this.truth, this.why = ''});
  final String label, text;
  final bool truth;
  final String why;
}

/// 객관식 · ㄱㄴㄷ.
class ChoiceResponse extends ResponseSpec {
  const ChoiceResponse({required this.options, this.bogi = const [], super.hints, super.explanation, super.remedial, super.typeId, super.maxTries, super.ask});
  final List<ChoiceOption> options;

  /// ㄱㄴㄷ 진술(조합형일 때만). 보기에 [ChoiceOption.why] 가 비어 있으면 진술별 ○/× 이유로 피드백을 만든다.
  final List<BogiStatement> bogi;
  int get answerIndex => options.indexWhere((o) => o.ok);
  @override
  String get mode => 'choice';
}

/// 흔한 오답값 하나에 붙일 피드백.
class WrongNote {
  const WrongNote(this.feedback, {this.tag});
  final String feedback;
  final String? tag;
}

/// 수치 입력.
class NumericResponse extends ResponseSpec {
  const NumericResponse({
    required this.answer,
    this.unit = '',
    this.unitAliases = const [],
    this.requireUnit = false,
    this.wrongValues = const {},
    this.tolerance = 1e-9,
    super.hints,
    super.explanation,
    super.remedial,
    super.typeId,
    super.maxTries,
    super.ask,
  });

  /// 정답(분수 · 소수 · 정수 글). 같은 값이면 모양이 달라도 정답(6/4 = 1.5).
  final String answer;

  /// 단위(없으면 빈 글).
  final String unit;
  final List<String> unitAliases;

  /// 단위를 꼭 써야 정답인지. false 면 단위가 빠져도 정답 + 「단위까지 쓰면 완벽해요」.
  final bool requireUnit;

  /// 흔한 오답값(글로 적은 수) → 피드백.
  final Map<String, WrongNote> wrongValues;
  final double tolerance;
  @override
  String get mode => 'numeric';
}

/// 풀이 단계 하나.
class SolutionStep {
  const SolutionStep(this.label, this.answer, {this.hint = '', this.tag});
  final String label, answer, hint;
  final String? tag;
}

/// 단계별 풀이: 틀린 첫 단계의 힌트만 보여 준다.
class StepsResponse extends ResponseSpec {
  const StepsResponse({required this.steps, super.hints, super.explanation, super.remedial, super.typeId, super.maxTries, super.ask});
  final List<SolutionStep> steps;
  @override
  String get mode => 'steps';
}

/// 학생 답(템플릿이 모듈에 넘기는 것).
sealed class StudentAnswer {
  const StudentAnswer();
}

/// 「몰라요」 · 「잘 모르겠다」: 오답과 따로 기록, 벌점 없이 힌트로.
class DontKnow extends StudentAnswer {
  const DontKnow();
}

class OxPick extends StudentAnswer {
  const OxPick(this.o);
  final bool o;
}

class ChoicePick extends StudentAnswer {
  const ChoicePick(this.index);
  final int index;
}

class TextInput extends StudentAnswer {
  const TextInput(this.text);
  final String text;
}

class StepInputs extends StudentAnswer {
  const StepInputs(this.inputs);
  final List<String> inputs;
}
