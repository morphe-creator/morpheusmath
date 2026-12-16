import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';

/// 글꼴: 앱에서는 앱 테마 글꼴을 그대로 쓰고(null) 앱 대체 글꼴 목록을 붙인다.
/// 시험(test/high_sci_v2/high_sci_v2_test_helpers.dart)은 GothicA1('K') · NotoSerif-Italic('MI')을 넣어 넘침을 잰다.
String? gFont;
String? gMathFont;
List<String>? gFontFallback = AppTypography.fontFallback;

/// 호롱이 얼굴(앱에 이미 있는 공용 그림 — 중등 사회 · 고등 사회 v2와 같은 파일).
const kHorongAvatarAsset = 'assets/images/mid_social/common/horong_avatar.webp';

/// 화면 크기에 따른 배율 (1280×720 = 1.0, 960×540 = 0.75, 800×360 = 0.54).
double gS = 1.0;
double u(double x) => x * gS;

// ───────────────────────── 반응형 공용 틀 (비율 하드코딩 없음) ─────────────────────────
/// 기기 종류: 짧은 변 600 이상 = 태블릿, 그 밖 = 폰 가로(16:9 · 20:9 · 19.5:9 …)
enum DeviceKind { phone, tablet }

DeviceKind gDevice = DeviceKind.tablet;
bool get isTablet => gDevice == DeviceKind.tablet;

/// 화면 크기 → 기기 종류 · 배율. 기준 설계 1280×720 은 단위일 뿐, 실제 비율은 기기에 맞춰 흘러간다.
abstract final class Responsive {
  static DeviceKind kindOf(Size s) => s.shortestSide >= 600 ? DeviceKind.tablet : DeviceKind.phone;

  /// 세로·가로 중 더 빠듯한 쪽 기준 배율 (20:9 처럼 긴 폰은 세로, 4:3 태블릿은 가로가 결정)
  static double scaleOf(Size s) {
    final raw = (s.height / 720) < (s.width / 1280) ? s.height / 720 : s.width / 1280;
    return kindOf(s) == DeviceKind.tablet ? raw.clamp(0.75, 1.15).toDouble() : raw.clamp(0.54, 1.0).toDouble();
  }

  /// 좌(자료) : 우(대화) 비율 — 태블릿은 자료를 넉넉히, 폰은 대화 글자가 줄바꿈 덜 되도록 반반
  static (int, int) get colFlex => isTablet ? (11, 9) : (1, 1);
  static double get colGap => u(isTablet ? 20 : 12);
  static double get pagePad => u(isTablet ? 20 : 10);
  static double get topBar => u(isTablet ? 64 : 58);
}

/// 글자 크기 배율 (사용자 설정 100 % / 130 %). 1.0 이 기본.
double gText = 1.0;

const kBg = Color(0xFFFFFBF6);
const kRed = Color(0xFFD9262B);
const kPink = Color(0xFFFDE9E9);
const kPinkLine = Color(0xFFF0B4B4);
const kInk = Color(0xFF26252B);
const kGrey = Color(0xFF8A8791);
/// 표 헤더·첫 열·본문 — 본문과 동급 고대비 (흐린 회색 금지)
const kTableInk = Color(0xFF1A1D24);
/// 표 캡션 등 보조 글자 (기존 kGrey 보다 진함)
const kTableMuted = Color(0xFF3A3F48);
const kBlue = Color(0xFF2F6FDE);
const kOrange = Color(0xFFEF8A1D);
const kGreen = Color(0xFF229B64);
const kPurple = Color(0xFF7B4FD1);

// ───────────────────────── 수식 조판 (진짜 위/아래첨자, 분수) ─────────────────────────
// 표기: $…$ = 수식(알파벳은 기울임), **…** = 굵게, ^{..} _{..} \frac{..}{..} \text{..}
/// 색 태그: `<g>초록</g>` `<p>보라</p>` `<b>파랑</b>` `<r>빨강</r>` `<o>주황</o>`
const _tints = {'g': Color(0xFF136B43), 'p': Color(0xFF5A32A8), 'b': Color(0xFF1E4FA8), 'r': kRed, 'o': Color(0xFFC96A00)};

List<InlineSpan> parseMarkup(String s, TextStyle base) {
  final out = <InlineSpan>[];
  final buf = StringBuffer();
  var math = false, bold = false;
  Color? tint;
  void flush() {
    if (buf.isEmpty) return;
    final t = buf.toString();
    buf.clear();
    var st = bold ? base.copyWith(fontWeight: FontWeight.w800) : base;
    if (tint != null) st = st.copyWith(color: tint);
    if (math) {
      out.addAll(parseMath(t, st));
    } else {
      out.add(TextSpan(text: t, style: st));
    }
  }

  var i = 0;
  while (i < s.length) {
    final tg = RegExp(r'^<(/?)([gpbro])>').firstMatch(s.substring(i));
    if (tg != null) {
      flush();
      tint = tg.group(1) == '/' ? null : _tints[tg.group(2)];
      i += tg.group(0)!.length;
    } else if (s.startsWith('**', i)) {
      flush();
      bold = !bold;
      i += 2;
    } else if (s[i] == r'$') {
      flush();
      math = !math;
      i++;
    } else {
      buf.write(s[i]);
      i++;
    }
  }
  flush();
  return out;
}

(String, int) _group(String t, int i) {
  if (i < t.length && t[i] == '{') {
    var d = 1, j = i + 1;
    while (j < t.length && d > 0) {
      if (t[j] == '{') d++;
      if (t[j] == '}') d--;
      j++;
    }
    return (t.substring(i + 1, j - 1), j);
  }
  return (i < t.length ? t[i] : '', i + 1);
}

Widget _scriptBox(String inner, TextStyle st, bool sup) {
  final fs = st.fontSize ?? 16;
  final small = st.copyWith(fontSize: fs * 0.68);
  return Transform.translate(
    offset: Offset(0, sup ? -fs * 0.42 : fs * 0.2),
    child: Text.rich(TextSpan(children: parseMath(inner, small))),
  );
}

InlineSpan _script(String inner, TextStyle st, bool sup) {
  final fs = st.fontSize ?? 16;
  final small = st.copyWith(fontSize: fs * 0.68);
  return WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: Transform.translate(
      offset: Offset(0, sup ? -fs * 0.42 : fs * 0.2),
      child: Text.rich(TextSpan(children: parseMath(inner, small))),
    ),
  );
}

const _sym = {'times': ' × ', 'cdot': ' · ', 'div': ' ÷ ', 'Delta': 'Δ', 'approx': ' ≈ ', 'to': ' → ', 'Phi': 'Φ', 'lambda': 'λ', 'sigma': 'σ', 'pi': 'π', 'eta': 'η', 'deg': '°', 'pm': ' ± ', 'rightleftharpoons': ' ⇌ ', 'minus': '−', 'delta': 'δ', 'rightarrow': ' → ', 'leftarrow': ' ← ', 'mu': 'μ', 'circ': '°', 'gamma': 'γ', 'theta': 'θ', 'Omega': 'Ω', 'propto': ' ∝ ', 'nu': 'ν', 'rho': 'ρ', 'alpha': 'α', 'beta': 'β', 'infty': '∞', 'le': ' ≤ ', 'ge': ' ≥ ', 'ne': ' ≠ ', 'Rightarrow': ' ⇒ ', 'lt': ' < ', 'gt': ' > ', 'omega': 'ω', 'epsilon': 'ε', 'Sigma': 'Σ', 'odot': '☉', 'tau': 'τ', 'phi': 'φ', 'sum': 'Σ'};

/// 지원하는 수식 명령 (테스트에서 모르는 명령이 조용히 사라지지 않게 검사)
Set<String> get mathCommands => {..._sym.keys, 'frac', 'text', 'sqrt', ','};

bool get compact => gS < 0.7;

List<InlineSpan> parseMath(String t, TextStyle st) {
  final out = <InlineSpan>[];
  final it = st.copyWith(fontFamily: gMathFont, fontFamilyFallback: gFontFallback, fontStyle: gMathFont == null ? FontStyle.italic : null, fontWeight: FontWeight.w500);
  final fs = st.fontSize ?? 16;
  final letter = RegExp(r'[A-Za-z]');
  var i = 0;
  while (i < t.length) {
    final ch = t[i];
    if (ch == r'\') {
      var j = i + 1;
      while (j < t.length && RegExp(r'[A-Za-z]').hasMatch(t[j])) {
        j++;
      }
      final cmd = j > i + 1 ? t.substring(i + 1, j) : (j < t.length ? t[j++] : '');
      if (cmd == 'frac') {
        final (a, j1) = _group(t, j);
        final (b, j2) = _group(t, j1);
        final small = st.copyWith(fontSize: fs * 0.84);
        out.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: Text.rich(TextSpan(children: parseMath(a, small)), textAlign: TextAlign.center)),
                  Container(height: 1.4, margin: const EdgeInsets.symmetric(vertical: 1.5), color: st.color),
                  Center(child: Text.rich(TextSpan(children: parseMath(b, small)), textAlign: TextAlign.center)),
                ],
              ),
            ),
          ),
        ));
        i = j2;
      } else if (cmd == 'sqrt') {
        // 근호: √ 기호 + 윗줄 친 내용
        final (a, j1) = _group(t, j);
        out.add(TextSpan(text: '\u221A', style: st));
        out.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Container(
            padding: const EdgeInsets.only(top: 1.5),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: st.color ?? kInk, width: 1.4))),
            child: Text.rich(TextSpan(children: parseMath(a, st))),
          ),
        ));
        i = j1;
      } else if (cmd == 'text') {
        final (a, j1) = _group(t, j);
        out.add(TextSpan(text: a, style: st));
        i = j1;
      } else if (_sym.containsKey(cmd)) {
        out.add(TextSpan(text: _sym[cmd], style: st));
        i = j;
      } else if (cmd == ',') {
        out.add(TextSpan(text: '\u2009', style: st));
        i = j;
      } else {
        i = j;
      }
    } else if (ch == '^' || ch == '_') {
      final (a, j) = _group(t, i + 1);
      // 줄바꿈 때 첨자가 밑글자와 떨어지지 않도록 직전 글자 1개와 한 덩어리로 묶는다
      TextSpan? prev = out.isNotEmpty && out.last is TextSpan ? out.last as TextSpan : null;
      if (prev != null && (prev.text ?? '').isNotEmpty && prev.text!.trim().isNotEmpty && !prev.text!.endsWith(' ')) {
        final txt = prev.text!;
        final base = txt.substring(txt.length - 1);
        out.removeLast();
        if (txt.length > 1) out.add(TextSpan(text: txt.substring(0, txt.length - 1), style: prev.style));
        out.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(base, style: prev.style),
            _scriptBox(a, st, ch == '^'),
          ]),
        ));
      } else {
        out.add(_script(a, st, ch == '^'));
      }
      i = j;
    } else if (letter.hasMatch(ch)) {
      out.add(TextSpan(text: ch, style: it));
      i++;
    } else {
      out.add(TextSpan(text: ch, style: st));
      i++;
    }
  }
  return out;
}

class MT extends StatelessWidget {
  const MT(this.s, {super.key, this.size = 22, this.color = kInk, this.weight = FontWeight.w500, this.height = 1.45, this.align = TextAlign.start});
  final String s;
  final double size;
  final Color color;
  final FontWeight weight;
  final double height;
  final TextAlign align;
  @override
  Widget build(BuildContext context) {
    final st = TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: u(size) * gText, color: color, fontWeight: weight, height: height);
    return Text.rich(TextSpan(children: parseMarkup(s, st)), textAlign: align);
  }
}

// ───────────────────────── 공용 템플릿 조각 ─────────────────────────
class HorongAvatar extends StatelessWidget {
  const HorongAvatar({super.key, this.size = 58});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: u(size),
        height: u(size),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: kPinkLine, width: 2),
        ),
        child: ClipOval(child: Image.asset(kHorongAvatarAsset, fit: BoxFit.cover)),
      );
}

/// 호롱이 말풍선 (children 은 풍선 안쪽 내용)
class HoroBubble extends StatelessWidget {
  const HoroBubble({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HorongAvatar(size: 56),
          SizedBox(width: u(10)),
          Expanded(
            child: Container(
              padding: EdgeInsets.fromLTRB(u(18), u(14), u(18), u(14)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(u(20)),
                border: Border.all(color: kPinkLine, width: 2),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ],
      );
}

/// 학생이 고른 답 (오른쪽 정렬 말풍선)
class MyAnswer extends StatelessWidget {
  const MyAnswer(this.s, {super.key});
  final String s;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: u(16), vertical: u(9)),
          decoration: BoxDecoration(color: const Color(0xFFE6EEFF), borderRadius: BorderRadius.circular(u(18)), border: Border.all(color: kBlue.withValues(alpha: .5), width: 1.5)),
          child: MT(s, size: 20, color: const Color(0xFF1E4FA8), weight: FontWeight.w700),
        ),
      );
}

enum OptState { normal, selected, correct, wrong, muted }

class OptBtn extends StatelessWidget {
  const OptBtn(this.s, {super.key, this.state = OptState.normal, this.size = 21, this.icon, this.primary = false, this.height});
  final String s;
  final OptState state;
  final double size;
  final IconData? icon;
  final bool primary;
  final double? height;
  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white, line = kPinkLine, fg = kInk;
    switch (state) {
      case OptState.selected:
        bg = const Color(0xFFE6EEFF);
        line = kBlue;
        fg = const Color(0xFF1E4FA8);
      case OptState.correct:
        bg = const Color(0xFFE5F6EC);
        line = kGreen;
        fg = const Color(0xFF136B43);
      case OptState.wrong:
        bg = const Color(0xFFFFE9E9);
        line = kRed;
        fg = kRed;
      case OptState.muted:
        bg = const Color(0xFFF1EFF0);
        line = const Color(0xFFE0DDE0);
        fg = kGrey;
      case OptState.normal:
        break;
    }
    if (primary) {
      bg = accentOf(context);
      line = bg;
      fg = Colors.white;
    }
    return Container(
      height: height == null ? null : u(height!),
      padding: EdgeInsets.symmetric(horizontal: u(16), vertical: u(11)),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(u(16)), border: Border.all(color: line, width: 2)),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: u(size + 3), color: fg), SizedBox(width: u(8))],
          Flexible(child: MT(s, size: size, color: fg, weight: FontWeight.w700, height: 1.3, align: TextAlign.center)),
        ],
      ),
    );
  }
}

class Chip2 extends StatelessWidget {
  const Chip2(this.s, {super.key, this.color = kRed, this.filled = false, this.icon, this.size = 17});
  final String s;
  final Color color;
  final bool filled;
  final IconData? icon;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(5)),
        decoration: BoxDecoration(
          color: filled ? color : color.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(u(30)),
          border: Border.all(color: color.withValues(alpha: .55), width: 1.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: u(size + 2), color: filled ? Colors.white : color), SizedBox(width: u(6))],
          MT(s, size: size, color: filled ? Colors.white : color, weight: FontWeight.w800, height: 1.2),
        ]),
      );
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.pad = 14, this.color = Colors.white, this.line = const Color(0xFFEBDDD6)});
  final Widget child;
  final double pad;
  final Color color;
  final Color line;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(u(pad)),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(u(20)), border: Border.all(color: line, width: 2)),
        child: child,
      );
}


/// 영역 포인트 색 (물리=파랑, 화학=보라, 생명=초록, 지구=청록) — 노드 화면 전체에 내려준다.
class Accent extends InheritedWidget {
  const Accent({super.key, required this.color, required super.child});
  final Color color;
  @override
  bool updateShouldNotify(Accent old) => old.color != color;
}

Color accentOf(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Accent>()?.color ?? kRed;
