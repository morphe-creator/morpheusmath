# Math Problem Authoring Guidelines

## Answer Input Compatibility

When adding or editing problems, the answer string must match an input method that the quiz UI can actually provide.

- Numeric answers should contain only the needed numeric characters.
- Negative answers may use `-`.
- Decimal answers may use `.`.
- Fraction answers must use slash input, such as `3/4`; do not require a stacked fraction as typed input.
- Radical answers may use `√`, such as `2√3`.
- Exponent answers may use `^` internally, but the UI presents exponent notation visually.
- Variable answers should only require supported variable keys: `a`, `b`, `x`, `y`, `i`.
- Units such as `cm`, `원`, `개`, `조각`, `L`, or `명` must be written in the question or explanation, not in the answer string, unless the level explicitly provides those unit keys.
- Multiple-choice answers must be the selected option number only, such as `1`, `2`, `3`, or `4`.
- O/X problems should use the dedicated O/X mode instead of asking students to type letters.
- **Korean must never be a short-answer.** Handwriting/keypad does not accept Hangul. If the student would have typed 수직, 평행, 같다, 더하기, 확실하다, 필요충분조건 등, put four numbered options in the question and store the answer as `1`–`4`. Same/different judgments use OX (`O`/`X`, `isOxQuiz: true`).
- For visual geometry/graph problems:
  - **Short-answer (주관식)**: diagram/graph **always under the question** (left pane). Do not rely on the right graph tab alone.
  - **Multiple-choice (객관식)**: diagram/graph in the answer/input area (right graph tab), unless a special left-only layout is required.
  - Implementation: `quiz_screen.dart` → `_showGeometryDiagramOnLeft` (subjective ⇒ left).
  - **MC / OX right pane**: handwriting + keypad tabs are **hidden**. Only **참고 그래프/도형** (if any) + **연습장** remain. Detection: `hidesAnswerInputTabs()` in `quiz_answer_mode.dart`.

## Keypad Visibility Rule

The button keypad now shows only keys needed for the current answer type. Future problems should therefore keep answer strings minimal and predictable:

- Use `7`, not `7개`.
- Use `3/5`, not `3/5조각`.
- Use `x=2` only through `answerPrefix: 'x='` plus answer `2`, not by making the answer string `x=2`.
- Use option-number answers for choice problems, and make every option distinct.

## Skill Tree Level ID Lists

When defining skill-tree sections in `lib/features/math_training/domain/*_skill_tree.dart`:

- Use `final levelIds = <String>[ for (var i = 1; i <= n; i++) _levelId('PREFIX', i), ];` for generated ranges.
- Do **not** mark those lists `const`. Dart does not allow `for` loops, `padLeft`, or method calls in constant expressions.
- Literal-only sections may use `const SkillTreeSection(...)`.
- If a section references a `final` generated list, the parent sections array must also be `final` (not `const`).
- Follow the existing pattern in `equation_skill_tree.dart` (`_middleExpressionCalcIds`, `_elementaryExpressionCalcIds`).

Deprecated geometry IDs: do not add new `E-DOH-*` levels. Use `E-QUAD`, `E-TRM`, `E-CIR`, and `E-SOL` in `elementary_geometry_problem_generator.dart`. Triangle concept levels (`E-TRI-*`) belong in `elementary_foundation_problem_generator.dart`.

## Reverse Construction (정답 선결정 → 역산) — Required for Integer Stories

When a word problem expects an **exact integer** from division (몫 only, no remainder), **do not** pick the total first and then hope a random divisor works.

Bug pattern (avoid):

```dart
// BAD: 총량이 소수이면 _pickProperDivisor가 실패해 잘못된 약수를 쓸 수 있음
// → 43÷2 버림으로 21이 정답처럼 보이지만, 실제 칸 수는 22(올림) 또는 문제 자체가 부적합
final books = 24 + r.nextInt(24);
final perShelf = _pickProperDivisor(books, r);
final shelves = books ~/ perShelf; // floor truncation
```

Correct pattern:

```dart
// GOOD: 정답(칸 수)·인자(칸당 권수)를 먼저 정하고 총량을 곱으로 만듦
final shelves = 3 + r.nextInt(12);   // 정답
final perShelf = 2 + r.nextInt(8);   // 조건
final books = shelves * perShelf;  // 반드시 나누어떨어짐
// question uses books, perShelf; answer is shelves
```

Rules:

1. **Decide the answer first** (and any other free integer parameters).
2. **Build story quantities by multiplication/LCM/GCD from those integers** so `total % part == 0` always holds when the story says “빈틈없이 / 남김없이 / 딱 맞게”.
3. **Never use integer division `~/` as the sole definition of the answer** for stories that imply packing with remainder (올림 문맥). Either:
   - rephrase so exact division is correct (나머지 0 보장), or
   - use ceiling explicitly and generate so the ceiling answer is intentional and checked.
4. **Helpers that pick divisors must not invent non-divisors** (e.g. returning `2` when `n` is prime). Prefer `null`/retry/composite sample.
5. **Assert in tests** for application levels: parse numbers from the question and check `total % part == 0` and `total ~/ part == answer`.

Applies to: 약수·배수 응용, 나눗셈 문장제, 타일·묶음·칸 채우기, “몇 묶음/몇 칸 필요한가” 유형, and any future generator with exact-division wording.

## Review Checklist

Before adding a level or problem bank:

- Can the visible keypad enter the exact answer?
- Is the expected answer a single unambiguous value?
- **If the story implies exact division, were quantities reverse-built from the answer (no floor truncation)?**
- Does the generator create meaningfully different problem types or parameter patterns across a session, rather than repeating the same template with only tiny number changes?
- Does every generated multiple-choice problem have distinct choices?
- Does the answer avoid explanatory text such as `AB block 3!×2! = 12`?
- If a problem bank is used, does it contain at least 50 validated problems unless the level intentionally falls back to a code generator?
