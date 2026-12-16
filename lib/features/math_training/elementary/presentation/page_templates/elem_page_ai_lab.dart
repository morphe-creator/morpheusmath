/// aiLab (AI 실험): 고3 「인공지능 수학」 개념 원고 한가운데 끼우는 체험 페이지.
///
/// 왼쪽 실험판 | 오른쪽 호롱 대화(다른 템플릿과 같은 채팅 · 물음 버튼).
///
/// 원고:
///   ## Step 3 픽셀로 숫자 그리기
///   형식: AI 실험
///   AI실험: pixel          ← pixel(픽셀 행렬 숫자 그리기) · spam(조건부확률 스팸 필터) · descent(경사하강법 학습률 실험)
///   호롱: 왼쪽 칸을 눌러 칠해 봐요. …
///
/// 실험판은 고정 설계 크기(480 × 300)로 그린 뒤 패널 크기에 맞춰 줄인다(FittedBox) → 어떤 화면 · 글자 배율에서도 넘침이 없다.
/// 계산 규칙은 [H3PixelLogic] · [H3SpamModel] · [H3DescentModel]에 순수 Dart로 두어 테스트로 검증한다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 실험 종류(원고 `AI실험:` 값).
abstract final class H3AiLabKinds {
  static const String pixel = 'pixel';
  static const String spam = 'spam';
  static const String descent = 'descent';
  static const List<String> all = [pixel, spam, descent];
}

Widget buildElemPageAiLab(ElemPageContext c) {
  final kind = c.field('lab', H3AiLabKinds.pixel).trim();
  return Row(
    key: const ValueKey('elem-page-ai-lab'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: 13, child: ElemTextScalePane.left(child: H3AiLabPanel(kind: kind, title: c.step.title))),
      const SizedBox(width: 10),
      Expanded(flex: 9, child: ElemTextScalePane.right(child: c.chat())),
    ],
  );
}

/// 실험판 틀(종이 카드 + 고정 설계 크기 + 줄여 맞추기).
class H3AiLabPanel extends StatelessWidget {
  const H3AiLabPanel({super.key, required this.kind, this.title = ''});

  final String kind;
  final String title;

  static const Size design = Size(480, 300);

  @override
  Widget build(BuildContext context) {
    final lab = switch (kind) {
      H3AiLabKinds.spam => const H3SpamLab(),
      H3AiLabKinds.descent => const H3DescentLab(),
      _ => const H3PixelLab(),
    };
    final mq = MediaQuery.of(context);
    final scale = mq.textScaler.scale(1).clamp(1.0, 1.3);
    return Container(
      key: ValueKey('h3-ai-lab-$kind'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: EyChrome.paperCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EyChrome.line, width: 1.2),
      ),
      child: FittedBox(
        fit: BoxFit.contain,
        child: MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(scale)),
          child: SizedBox(width: design.width, height: design.height, child: lab),
        ),
      ),
    );
  }
}

TextStyle _t(double size, {Color color = EyChrome.ink, FontWeight w = FontWeight.w700}) => TextStyle(fontSize: size, color: color, fontWeight: w, height: 1.2);

/// 한 줄 글(넘치면 줄여 맞춤).
Widget _line(String s, TextStyle st, {Alignment align = Alignment.centerLeft}) =>
    FittedBox(fit: BoxFit.scaleDown, alignment: align, child: elemMathText(s, style: st, maxLines: 1, softWrap: false));

class _LabButton extends StatelessWidget {
  const _LabButton(this.label, this.onTap, {this.k, this.primary = false});
  final String label;
  final VoidCallback? onTap;
  final Key? k;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Material(
        color: onTap == null ? EyChrome.disabledFill : (primary ? EyChrome.seal : Colors.white),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: k,
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: EyChrome.line)),
            alignment: Alignment.center,
            child: _line(label, _t(14, color: onTap == null ? EyChrome.disabledInk : (primary ? Colors.white : EyChrome.ink)), align: Alignment.center),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 1) 픽셀 행렬 숫자 그리기 ─────────────────────────

/// 7 × 5 숫자 글꼴과 비교 규칙.
abstract final class H3PixelLogic {
  static const int rows = 7;
  static const int cols = 5;

  /// 숫자 0 ~ 9 (행마다 5칸, 1 = 칠함).
  static const Map<int, List<String>> digits = {
    0: ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
    1: ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    2: ['01110', '10001', '00001', '00010', '00100', '01000', '11111'],
    3: ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    4: ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    5: ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    6: ['00110', '01000', '10000', '11110', '10001', '10001', '01110'],
    7: ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    8: ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    9: ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
  };

  /// 숫자 [d]의 0 · 1 행렬.
  static List<List<int>> matrix(int d) => [for (final row in digits[d]!) [for (final ch in row.split('')) ch == '1' ? 1 : 0]];

  /// 칠한 칸 수(= 행렬 성분의 합).
  static int ones(List<List<int>> m) => m.fold(0, (a, r) => a + r.fold(0, (b, v) => b + v));

  /// 두 행렬에서 서로 다른 칸의 개수.
  static int diff(List<List<int>> a, List<List<int>> b) {
    var n = 0;
    for (var i = 0; i < rows; i++) {
      for (var j = 0; j < cols; j++) {
        if (a[i][j] != b[i][j]) n++;
      }
    }
    return n;
  }

  static List<List<int>> empty() => [for (var i = 0; i < rows; i++) List<int>.filled(cols, 0)];
}

class H3PixelLab extends StatefulWidget {
  const H3PixelLab({super.key});

  @override
  State<H3PixelLab> createState() => _H3PixelLabState();
}

class _H3PixelLabState extends State<H3PixelLab> {
  static const _order = [1, 7, 4, 0, 2, 5, 3, 8, 6, 9];
  int _round = 0;
  List<List<int>> _grid = H3PixelLogic.empty();
  int? _checked; // 확인했을 때 다른 칸 수
  bool _classify = false;
  int? _guess;
  static const _candidateA = 8;
  static const _candidateB = 9;

  static List<List<int>> _sample() {
    final grid = H3PixelLogic.matrix(_candidateA);
    grid[3][4] = 1; // Restore the clean reference by turning off this extra pixel.
    return grid;
  }

  int get _digit => _order[_round % _order.length];

  void _toggle(int i, int j) => setState(() {
        _grid[i][j] = 1 - _grid[i][j];
        _checked = null;
        _guess = null;
      });

  Widget _classifier() {
    final distanceA = H3PixelLogic.diff(_grid, H3PixelLogic.matrix(_candidateA));
    final distanceB = H3PixelLogic.diff(_grid, H3PixelLogic.matrix(_candidateB));
    final result = distanceA == distanceB ? -1 : (distanceA < distanceB ? _candidateA : _candidateB);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 24, child: _line('해밍 거리로 숫자 분류하기', _t(16))),
        SizedBox(height: 20, child: _line('왼쪽 그림과 다른 칸이 더 적은 후보를 골라요.', _t(13))),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final n in [_candidateA, _candidateB])
              Expanded(
                child: Column(
                  children: [
                    _line('후보 $n', _t(15), align: Alignment.center),
                    for (final row in H3PixelLogic.matrix(n))
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final v in row)
                            Container(
                              width: 13,
                              height: 13,
                              margin: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: v == 1 ? EyChrome.ink : Colors.white,
                                border: Border.all(color: EyChrome.line),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 22,
          child: _line(
            _guess == null ? '예측하면 두 거리와 분류 결과가 나와요.' : '거리 $_candidateA: $distanceA칸   $_candidateB: $distanceB칸',
            _t(13),
          ),
        ),
        SizedBox(
          height: 23,
          child: _line(
            _guess == null
                ? '왼쪽을 한두 칸 바꿔 다시 비교할 수도 있어요.'
                : result == -1
                    ? '동률이에요. 거리만으로는 고를 수 없어요.'
                    : _guess == result
                        ? '맞아요. $result 쪽이 다른 칸이 더 적어요.'
                        : '거리로 비교하면 $result 쪽이 더 가까워요.',
            _t(13),
          ),
        ),
        Row(
          children: [
            for (final (n, label) in [(_candidateA, '8에 가까움'), (_candidateB, '9에 가까움'), (-1, '동률')])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _LabButton(label, () => setState(() => _guess = n), k: ValueKey('h3-pixel-guess-$n')),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(child: _LabButton('예시 다시', () => setState(() {
              _grid = _sample();
              _guess = null;
            }), k: const ValueKey('h3-pixel-sample'))),
            const SizedBox(width: 6),
            Expanded(child: _LabButton('따라 그리기', () => setState(() {
              _classify = false;
              _grid = H3PixelLogic.empty();
              _checked = null;
              _guess = null;
            }), k: const ValueKey('h3-pixel-trace'))),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = H3PixelLogic.matrix(_digit);
    final ok = _checked == 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 칠하기 판
        SizedBox(
          width: 190,
          height: 300,
          child: Column(
            children: [
              SizedBox(height: 22, child: _line('칸을 눌러 칠하기 (칠함 = 1)', _t(13, color: EyChrome.inkSoft))),
              const SizedBox(height: 4),
              for (var i = 0; i < H3PixelLogic.rows; i++)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var j = 0; j < H3PixelLogic.cols; j++)
                      GestureDetector(
                        key: ValueKey('h3-pixel-$i-$j'),
                        onTap: () => _toggle(i, j),
                        child: Container(
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: _grid[i][j] == 1 ? EyChrome.ink : Colors.white,
                            border: Border.all(color: EyChrome.line),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // 목표 행렬 · 확인 또는 분류 도전
        Expanded(
          child: _classify ? _classifier() : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 26, child: _line('목표: 숫자 $_digit의 픽셀 행렬', _t(16))),
              const SizedBox(height: 4),
              Container(
                height: 132,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: EyChrome.line)),
                child: Column(
                  children: [
                    for (final row in target)
                      Expanded(child: _line(row.join('  '), _t(14, w: FontWeight.w800).copyWith(fontFeatures: const [FontFeature.tabularFigures()]), align: Alignment.center)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 24,
                child: _line(
                    _checked == null ? '칠한 칸 ${H3PixelLogic.ones(_grid)}개 · 목표 ${H3PixelLogic.ones(target)}개' : (ok ? '성공! 다른 칸 0개 → 같은 그림' : '다른 칸 $_checked개 — 행렬을 다시 비교해요'),
                    _t(14, color: _checked == null ? EyChrome.inkSoft : (ok ? EyChrome.correctInk : EyChrome.wrongInk)),
                    align: Alignment.center),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: _LabButton('확인', () => setState(() => _checked = H3PixelLogic.diff(_grid, target)), k: const ValueKey('h3-pixel-check'), primary: true)),
                  const SizedBox(width: 6),
                  Expanded(child: _LabButton('지우기', () => setState(() {
                        _grid = H3PixelLogic.empty();
                        _checked = null;
                      }), k: const ValueKey('h3-pixel-clear'))),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: _LabButton('다음 숫자', () => setState(() {
                    _round++;
                    _grid = H3PixelLogic.empty();
                    _checked = null;
                  }), k: const ValueKey('h3-pixel-next'))),
                  const SizedBox(width: 6),
                  Expanded(child: _LabButton('분류 도전', () => setState(() {
                    _classify = true;
                    _grid = _sample();
                    _guess = null;
                  }), k: const ValueKey('h3-pixel-classify'), primary: true)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── 2) 조건부확률 스팸 필터 ─────────────────────────

/// 단어 하나의 조건부확률(P(단어 | 스팸), P(단어 | 정상)).
class H3SpamWord {
  const H3SpamWord(this.word, this.pSpam, this.pHam);
  final String word;
  final double pSpam;
  final double pHam;
}

/// 나이브 베이즈 스팸 필터(사전확률 [prior] = P(스팸)).
abstract final class H3SpamModel {
  static const double prior = 0.4;
  static const List<H3SpamWord> words = [
    H3SpamWord('무료', 0.6, 0.1),
    H3SpamWord('당첨', 0.4, 0.05),
    H3SpamWord('할인', 0.5, 0.2),
    H3SpamWord('회의', 0.05, 0.4),
    H3SpamWord('과제', 0.1, 0.5),
    H3SpamWord('친구', 0.2, 0.4),
  ];

  /// 메일(단어 묶음)과 실제 정답(true = 스팸).
  static const List<(List<String>, bool)> mails = [
    (['무료', '당첨'], true),
    (['회의', '과제'], false),
    (['할인', '친구'], false),
    (['무료', '할인', '회의'], true),
    (['당첨', '친구'], true),
    (['과제', '친구', '할인'], false),
  ];

  static H3SpamWord of(String w) => words.firstWhere((x) => x.word == w);

  /// (스팸 점수, 정상 점수) = (P(S)∏P(w | S), P(N)∏P(w | N)).
  static (double, double) scores(Iterable<String> on) {
    var s = prior, n = 1 - prior;
    for (final w in on) {
      final x = of(w);
      s *= x.pSpam;
      n *= x.pHam;
    }
    return (s, n);
  }

  /// P(스팸 | 켠 단어들).
  static double posterior(Iterable<String> on) {
    final (s, n) = scores(on);
    return s / (s + n);
  }

  static bool isSpam(Iterable<String> on) => posterior(on) >= 0.5;
}

class H3SpamLab extends StatefulWidget {
  const H3SpamLab({super.key});

  @override
  State<H3SpamLab> createState() => _H3SpamLabState();
}

class _H3SpamLabState extends State<H3SpamLab> {
  int _mail = 0;
  late Set<String> _on = {...H3SpamModel.mails.first.$1};
  bool? _guess;
  int _right = 0, _done = 0;

  void _next() => setState(() {
        _mail = (_mail + 1) % H3SpamModel.mails.length;
        _on = {...H3SpamModel.mails[_mail].$1};
        _guess = null;
      });

  String _p(double v) => v >= 0.001 ? v.toStringAsFixed(3) : v.toStringAsExponential(1);

  @override
  Widget build(BuildContext context) {
    final words = H3SpamModel.mails[_mail].$1;
    final (s, n) = H3SpamModel.scores(_on);
    final post = s / (s + n);
    final filterSpam = post >= 0.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 24, child: _line('메일 ${_mail + 1} · 단어 칩을 눌러 켜고 끄기 (P(스팸) = 0.4)', _t(14))),
        const SizedBox(height: 6),
        SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final w in words)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Material(
                      color: _on.contains(w) ? EyChrome.choiceSelected : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        key: ValueKey('h3-spam-word-$w'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(() => _on.contains(w) ? _on.remove(w) : _on.add(w)),
                        child: Container(
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: _on.contains(w) ? EyChrome.seal : EyChrome.line, width: 1.4)),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          child: Column(
                            children: [
                              Expanded(child: _line('「$w」 ${_on.contains(w) ? '켬' : '끔'}', _t(15), align: Alignment.center)),
                              Expanded(
                                  child: _line('스팸 ${H3SpamModel.of(w).pSpam} · 정상 ${H3SpamModel.of(w).pHam}', _t(12, color: EyChrome.inkSoft, w: FontWeight.w600),
                                      align: Alignment.center)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(height: 22, child: _line('스팸 점수 ${_p(s)}   정상 점수 ${_p(n)}', _t(14))),
        const SizedBox(height: 4),
        // 사후확률 막대
        SizedBox(
          height: 30,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                Expanded(
                  flex: math.max(1, (post * 1000).round()),
                  child: Container(color: const Color(0xFFE57373), alignment: Alignment.center, child: post > 0.15 ? _line('스팸', _t(13, color: Colors.white), align: Alignment.center) : null),
                ),
                Expanded(
                  flex: math.max(1, ((1 - post) * 1000).round()),
                  child: Container(color: const Color(0xFF64B5F6), alignment: Alignment.center, child: post < 0.85 ? _line('정상', _t(13, color: Colors.white), align: Alignment.center) : null),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(height: 22, child: _line('P(스팸 | 켠 단어) = ${post.toStringAsFixed(3)} → 필터: ${filterSpam ? '스팸' : '정상'}', _t(14, color: filterSpam ? EyChrome.wrongInk : EyChrome.seal))),
        const SizedBox(height: 6),
        SizedBox(
          height: 24,
          child: _line(
              _guess == null
                  ? '먼저 내 생각을 골라요. 맞힌 메일 $_right / $_done'
                  : '내 답 ${_guess! ? '스팸' : '정상'} · 실제 ${H3SpamModel.mails[_mail].$2 ? '스팸' : '정상'} · 맞힌 메일 $_right / $_done',
              _t(13, color: EyChrome.inkSoft)),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(child: _LabButton('스팸 같아요', _guess != null ? null : () => _answer(true), k: const ValueKey('h3-spam-guess-spam'))),
            const SizedBox(width: 6),
            Expanded(child: _LabButton('정상 같아요', _guess != null ? null : () => _answer(false), k: const ValueKey('h3-spam-guess-ham'))),
            const SizedBox(width: 6),
            Expanded(child: _LabButton('다음 메일', _next, k: const ValueKey('h3-spam-next'), primary: true)),
          ],
        ),
      ],
    );
  }

  void _answer(bool spam) => setState(() {
        _guess = spam;
        _done++;
        if (spam == H3SpamModel.mails[_mail].$2) _right++;
      });
}

// ───────────────────────── 3) 경사하강법 학습률 실험 ─────────────────────────

/// L(w) = (w − 3)² + 1, w ← w − η × 2(w − 3).
abstract final class H3DescentModel {
  static const double p = 3;
  static const double q = 1;
  static const double start = 0;

  static double loss(double w) => (w - p) * (w - p) + q;
  static double grad(double w) => 2 * (w - p);
  static double step(double w, double eta) => w - eta * grad(w);

  /// 오차 w − 3이 한 번마다 곱해지는 수 1 − 2η.
  static double factor(double eta) => 1 - 2 * eta;

  /// 'converge'(한쪽에서 수렴) · 'oscillate'(진동하며 수렴) · 'cycle'(두 점 왕복) · 'diverge'(발산) · 'one'(한 번에 도착).
  static String kind(double eta) {
    final f = factor(eta);
    if (f.abs() < 1e-9) return 'one';
    if ((f.abs() - 1).abs() < 1e-9) return 'cycle';
    if (f.abs() > 1) return 'diverge';
    return f > 0 ? 'converge' : 'oscillate';
  }

  static String label(double eta) => switch (kind(eta)) {
        'one' => '한 번에 도착',
        'cycle' => '두 점을 왕복(수렴 안 함)',
        'diverge' => '발산 — 점점 멀어짐',
        'oscillate' => '진동하며 수렴',
        _ => '한쪽에서 천천히 수렴',
      };

  /// 출발점에서 [n]번 갱신한 경로.
  static List<double> path(double eta, int n) {
    final out = [start];
    for (var k = 0; k < n; k++) {
      out.add(step(out.last, eta));
    }
    return out;
  }
}

class H3DescentLab extends StatefulWidget {
  const H3DescentLab({super.key});

  @override
  State<H3DescentLab> createState() => _H3DescentLabState();
}

class _H3DescentLabState extends State<H3DescentLab> {
  double _eta = 0.1;
  List<double> _path = [H3DescentModel.start];

  void _reset() => setState(() => _path = [H3DescentModel.start]);

  void _steps(int n) => setState(() {
        for (var k = 0; k < n && _path.length < 40; k++) {
          _path.add(H3DescentModel.step(_path.last, _eta));
        }
      });

  @override
  Widget build(BuildContext context) {
    final w = _path.last;
    final kind = H3DescentModel.kind(_eta);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 22, child: _line('L(w) = (w − 3)² + 1 · 출발 w₀ = 0', _t(14))),
        const SizedBox(height: 4),
        SizedBox(
          height: 150,
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: EyChrome.line)),
            child: CustomPaint(key: const ValueKey('h3-descent-plot'), painter: _DescentPainter(_path), size: Size.infinite),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 34,
          child: Row(
            children: [
              SizedBox(width: 92, child: _line('η = ${_eta.toStringAsFixed(2)}', _t(15))),
              Expanded(
                child: Slider(
                  key: const ValueKey('h3-descent-eta'),
                  value: _eta,
                  min: 0.05,
                  max: 1.2,
                  divisions: 23,
                  onChanged: (v) => setState(() {
                    _eta = double.parse(v.toStringAsFixed(2));
                    _path = [H3DescentModel.start];
                  }),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 22,
          child: _line(
              '${_path.length - 1}번 · w = ${w.abs() < 1e5 ? w.toStringAsFixed(3) : '매우 큼'} · 오차 × ${H3DescentModel.factor(_eta).toStringAsFixed(2)} → ${H3DescentModel.label(_eta)}',
              _t(13, color: kind == 'diverge' || kind == 'cycle' ? EyChrome.wrongInk : EyChrome.correctInk)),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(child: _LabButton('한 걸음', () => _steps(1), k: const ValueKey('h3-descent-step'), primary: true)),
            const SizedBox(width: 6),
            Expanded(child: _LabButton('자동 5걸음', () => _steps(5), k: const ValueKey('h3-descent-auto'))),
            const SizedBox(width: 6),
            Expanded(child: _LabButton('처음으로', _reset, k: const ValueKey('h3-descent-reset'))),
          ],
        ),
      ],
    );
  }
}

class _DescentPainter extends CustomPainter {
  _DescentPainter(this.path);
  final List<double> path;

  static const double wMin = -2, wMax = 8, lMax = 27;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 12.0;
    double sx(double w) => pad + (w - wMin) / (wMax - wMin) * (size.width - 2 * pad);
    double sy(double l) => size.height - pad - (l.clamp(0, lMax) / lMax) * (size.height - 2 * pad);
    final axis = Paint()
      ..color = const Color(0xFFB0A894)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(pad, sy(0)), Offset(size.width - pad, sy(0)), axis);
    final curve = Path();
    for (var k = 0; k <= 100; k++) {
      final w = wMin + (wMax - wMin) * k / 100;
      final pt = Offset(sx(w), sy(H3DescentModel.loss(w)));
      k == 0 ? curve.moveTo(pt.dx, pt.dy) : curve.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(
        curve,
        Paint()
          ..color = EyChrome.seal
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke);
    // 최솟값 위치
    canvas.drawCircle(Offset(sx(3), sy(1)), 3.5, Paint()..color = const Color(0xFF2E7D32));
    // 경로
    final dot = Paint()..color = const Color(0xFFE65100);
    final link = Paint()
      ..color = const Color(0xAAE65100)
      ..strokeWidth = 1.6;
    Offset? prev;
    for (final w in path) {
      final cw = w.clamp(wMin, wMax);
      final pt = Offset(sx(cw), sy(H3DescentModel.loss(w)));
      if (prev != null) canvas.drawLine(prev, pt, link);
      canvas.drawCircle(pt, 4, dot);
      prev = pt;
    }
  }

  @override
  bool shouldRepaint(covariant _DescentPainter old) => old.path.length != path.length || old.path.last != path.last;
}
