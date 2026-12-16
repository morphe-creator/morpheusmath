/// 공용 답변 대응 모듈 — 판정 · 다음 할 일 · 약점 기록 · 연속 정답 · 보상 자리.
///
/// 템플릿은 학생이 답하면 `engine.respond(itemId, spec, answer)` 만 부르고,
/// 돌려받은 [ResponseOutcome] 대로 표시(도장 · 소리 · 흔들림)와 다음 화면을 고른다.
library;

import 'numeric_answer.dart';
import 'response_spec.dart';
import 'weakness_sink.dart';

enum ResponseVerdict {
  /// 첫 시도 정답.
  correct,

  /// 재시도 후 정답.
  correctAfterRetry,
  wrong,

  /// 몰라요(오답과 따로, 벌점 없음).
  dontKnow,

  /// 읽을 수 없는 입력(시도 횟수에 넣지 않는다).
  unreadable,
}

/// 채점 표시: 정답 빨간 동그라미 · 재시도 후 정답 작은 세모 · 오답 빗금 · 몰라요 물음표.
enum ResponseMark { circle, triangle, slash, question }

enum ResponseNext {
  /// 다음 문항으로.
  proceed,

  /// 힌트를 보여 주고 다시 풀기.
  retryWithHint,

  /// 다시 풀기(힌트 없음 · 읽을 수 없는 입력).
  retry,

  /// 해설 보기.
  explain,

  /// 보충 설명(같은 오개념 반복).
  remedial,

  /// 연속 정답 → 다음 유형 제안.
  suggestNextType,
}

class ResponseOutcome {
  const ResponseOutcome({
    required this.verdict,
    required this.mark,
    required this.feedback,
    required this.next,
    required this.tries,
    required this.streak,
    this.hint,
    this.tag,
    this.wrongStep,
  });

  final ResponseVerdict verdict;
  final ResponseMark? mark;

  /// 호롱이 말(보기별 · 오답값별 · 단계별).
  final String feedback;
  final ResponseNext next;
  final String? hint;

  /// 오개념 태그.
  final String? tag;

  /// 단계별 풀이에서 틀린 첫 단계(0부터).
  final int? wrongStep;

  /// 이 문항에서 지금까지 틀린 횟수.
  final int tries;

  /// 지금 연속 정답 수.
  final int streak;

  bool get isCorrect => verdict == ResponseVerdict.correct || verdict == ResponseVerdict.correctAfterRetry;

  /// 콤보 효과 단계: 5연속 이상 5, 3연속 이상 3, 아니면 0.
  int get combo => !isCorrect ? 0 : (streak >= 5 ? 5 : (streak >= 3 ? 3 : 0));

  bool get suggestNextType => next == ResponseNext.suggestNextType;
}

/// 보상 · 기록을 꽂는 자리(T-229 보상 연결은 여기에 붙인다).
class ResponseEvent {
  const ResponseEvent(this.itemId, this.spec, this.outcome);
  final String itemId;
  final ResponseSpec spec;
  final ResponseOutcome outcome;
}

typedef ResponseHook = void Function(ResponseEvent event);

/// 한 번의 학습(화면) 동안의 대응 상태.
class ResponseEngine {
  ResponseEngine({WeaknessSink? weakness, this.onResult, this.streakForNextType = 5})
      : weakness = weakness ?? MemoryWeaknessSink();

  final WeaknessSink weakness;

  /// 판정마다 불린다(보상 · 통계). 예외는 삼킨다(수업 화면이 멈추면 안 된다).
  final ResponseHook? onResult;
  final int streakForNextType;

  final Map<String, int> _wrongTries = {};
  final Map<String, int> _tagCounts = {};
  int _streak = 0;
  int get streak => _streak;

  int wrongTriesOf(String itemId) => _wrongTries[itemId] ?? 0;

  /// 문항을 처음부터 다시 낼 때(새 변형) 시도 횟수만 지운다.
  void resetItem(String itemId) => _wrongTries.remove(itemId);

  ResponseOutcome respond(String itemId, ResponseSpec spec, StudentAnswer answer) {
    final out = _judge(itemId, spec, answer);
    final h = onResult;
    if (h != null) {
      try {
        h(ResponseEvent(itemId, spec, out));
      } catch (_) {}
    }
    return out;
  }

  /// 학생 질문 버튼 → 미리 써 둔 호롱이 답변. 없으면 해설 · 힌트 · 보충에서 고른다.
  String answerAsk(ResponseSpec spec, AskKind kind) {
    final own = spec.ask[kind];
    if (own != null && own.isNotEmpty) return own;
    final fallback = switch (kind) {
      AskKind.why => spec.explanation,
      AskKind.again => spec.remedial ?? (spec.hints.isNotEmpty ? spec.hints.first : spec.explanation),
      AskKind.example => '',
    };
    return fallback.isNotEmpty ? fallback : '호롱: 이 부분은 해설을 같이 천천히 읽어 볼까요?';
  }

  // ───────────────────────── 판정 ─────────────────────────

  ResponseOutcome _judge(String itemId, ResponseSpec spec, StudentAnswer answer) {
    if (answer is DontKnow) return _dontKnow(itemId, spec);
    final r = switch (spec) {
      BasicResponse s => _basic(s, answer),
      OxResponse s => _ox(s, answer),
      ChoiceResponse s => _choice(s, answer),
      NumericResponse s => _numeric(s, answer),
      StepsResponse s => _steps(s, answer),
    };
    if (r == null) {
      return ResponseOutcome(
        verdict: ResponseVerdict.unreadable,
        mark: null,
        feedback: '호롱: 답을 읽지 못했어요. 숫자나 보기로 다시 적어 볼까요?',
        next: ResponseNext.retry,
        tries: wrongTriesOf(itemId),
        streak: _streak,
      );
    }
    return r.ok ? _correct(itemId, spec, r) : _wrong(itemId, spec, r);
  }

  ResponseOutcome _dontKnow(String itemId, ResponseSpec spec) {
    weakness.record(WeaknessRecord(itemId: itemId, typeId: spec.typeId, kind: WeaknessKind.dontKnow));
    _streak = 0;
    final hint = spec.hints.isNotEmpty ? spec.hints.first : null;
    return ResponseOutcome(
      verdict: ResponseVerdict.dontKnow,
      mark: ResponseMark.question,
      feedback: '호롱: 괜찮아요, 모르는 건 지금 알면 돼요.',
      next: hint != null ? ResponseNext.retryWithHint : ResponseNext.explain,
      hint: hint,
      tries: wrongTriesOf(itemId),
      streak: _streak,
    );
  }

  ResponseOutcome _correct(String itemId, ResponseSpec spec, _Judged r) {
    final retried = wrongTriesOf(itemId) > 0;
    _streak++;
    final suggest = _streak % streakForNextType == 0;
    return ResponseOutcome(
      verdict: retried ? ResponseVerdict.correctAfterRetry : ResponseVerdict.correct,
      mark: retried ? ResponseMark.triangle : ResponseMark.circle,
      feedback: r.feedback.isNotEmpty ? r.feedback : (retried ? '호롱: 다시 풀어서 맞혔어요!' : '호롱: 정답이에요!'),
      next: suggest ? ResponseNext.suggestNextType : ResponseNext.proceed,
      tries: wrongTriesOf(itemId),
      streak: _streak,
    );
  }

  ResponseOutcome _wrong(String itemId, ResponseSpec spec, _Judged r) {
    final tries = (_wrongTries[itemId] ?? 0) + 1;
    _wrongTries[itemId] = tries;
    _streak = 0;
    weakness.record(WeaknessRecord(itemId: itemId, typeId: spec.typeId, tag: r.tag, kind: WeaknessKind.wrong));
    var repeated = false;
    if (r.tag != null) {
      final n = (_tagCounts[r.tag!] ?? 0) + 1;
      _tagCounts[r.tag!] = n;
      repeated = n >= 2;
    }
    ResponseNext next;
    String? hint;
    if (tries < spec.maxTries) {
      hint = r.stepHint ?? (spec.hints.length >= tries ? spec.hints[tries - 1] : null);
      next = hint != null ? ResponseNext.retryWithHint : ResponseNext.retry;
    } else {
      next = repeated && spec.remedial != null ? ResponseNext.remedial : ResponseNext.explain;
    }
    final fallback = spec is OxResponse ? (spec.wrongWhy ?? '') : '';
    return ResponseOutcome(
      verdict: ResponseVerdict.wrong,
      mark: ResponseMark.slash,
      feedback: r.feedback.isNotEmpty ? r.feedback : (fallback.isNotEmpty ? fallback : '호롱: 아쉬워요. 한 번 더 생각해 볼까요?'),
      next: next,
      hint: hint,
      tag: r.tag,
      wrongStep: r.wrongStep,
      tries: tries,
      streak: _streak,
    );
  }

  _Judged? _basic(BasicResponse s, StudentAnswer a) {
    if (a is! TextInput) return null;
    return _Judged(_sameText(a.text, s.answer));
  }

  _Judged? _ox(OxResponse s, StudentAnswer a) {
    if (a is! OxPick) return null;
    return _Judged(a.o == s.truth);
  }

  _Judged? _choice(ChoiceResponse s, StudentAnswer a) {
    if (a is! ChoicePick || a.index < 0 || a.index >= s.options.length) return null;
    final o = s.options[a.index];
    var why = o.why;
    if (why.isEmpty && !o.ok && o.combo != null && s.bogi.isNotEmpty) {
      why = [
        for (final b in s.bogi)
          if (o.combo!.contains(b.label) != b.truth)
            b.truth ? '${b.label}도 옳아요. ${b.why}'.trim() : '${b.label}은(는) 옳지 않아요. ${b.why}'.trim(),
      ].join('\n');
    }
    return _Judged(o.ok, feedback: why, tag: o.ok ? null : o.tag);
  }

  _Judged? _numeric(NumericResponse s, StudentAnswer a) {
    if (a is! TextInput) return null;
    final v = NumericValue.parse(a.text);
    final want = NumericValue.parse(s.answer);
    if (v == null || want == null) return null;
    final unit = normalizeUnit(s.unit);
    final okUnits = {unit, for (final u in s.unitAliases) normalizeUnit(u)};
    if (v.sameValue(want.value, tolerance: s.tolerance)) {
      if (unit.isNotEmpty && !v.hasUnit) {
        return s.requireUnit
            ? _Judged(false, feedback: '호롱: 수는 맞았어요. 단위 ${s.unit}까지 붙여 볼까요?', tag: 'unit-missing')
            : _Judged(true, feedback: '호롱: 정답이에요! 단위 ${s.unit}까지 쓰면 완벽해요.');
      }
      if (unit.isNotEmpty && !okUnits.contains(normalizeUnit(v.unit))) {
        return _Judged(false, feedback: '호롱: 수는 맞았는데 단위가 달라요. 무엇을 재는 값인지 다시 볼까요?', tag: 'unit-wrong');
      }
      final same = v.raw.replaceAll(' ', '') == s.answer.replaceAll(' ', '');
      return _Judged(true, feedback: same ? '' : '호롱: ${v.raw}와 ${s.answer}는 같은 값이라 정답이에요!');
    }
    for (final e in s.wrongValues.entries) {
      final w = NumericValue.parse(e.key);
      if (w != null && v.sameValue(w.value, tolerance: s.tolerance)) {
        return _Judged(false, feedback: e.value.feedback, tag: e.value.tag);
      }
    }
    if (want.value != 0 && v.sameValue(-want.value, tolerance: s.tolerance)) {
      return _Judged(false, feedback: '호롱: 크기는 맞았어요. 부호(+, -)를 다시 확인해 볼까요?', tag: 'sign');
    }
    return _Judged(false);
  }

  _Judged? _steps(StepsResponse s, StudentAnswer a) {
    if (a is! StepInputs) return null;
    for (var i = 0; i < s.steps.length; i++) {
      final st = s.steps[i];
      final got = i < a.inputs.length ? a.inputs[i] : '';
      if (!_sameText(got, st.answer)) {
        return _Judged(false,
            feedback: '호롱: ${st.label} 단계를 다시 볼까요?',
            tag: st.tag,
            wrongStep: i,
            stepHint: st.hint.isNotEmpty ? st.hint : null);
      }
    }
    return const _Judged(true);
  }

  /// 수로 읽히면 값으로, 아니면 띄어쓰기 · 대소문자를 빼고 비교한다.
  static bool _sameText(String a, String b) {
    final x = NumericValue.parse(a), y = NumericValue.parse(b);
    if (x != null && y != null && !x.hasUnit && !y.hasUnit) return x.sameValue(y.value);
    String n(String s) => s.replaceAll(RegExp(r'\s+'), '').replaceAll('−', '-').toLowerCase();
    return n(a) == n(b);
  }
}

class _Judged {
  const _Judged(this.ok, {this.feedback = '', this.tag, this.wrongStep, this.stepHint});
  final bool ok;
  final String feedback;
  final String? tag;
  final int? wrongStep;
  final String? stepHint;
}
