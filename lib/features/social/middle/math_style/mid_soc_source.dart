/// 중등 사회 공통: 「자료」(헌법 조문 · 사례 · 표 · 통계) 카드를 왼쪽 그림 칸에 두는 규칙.
///
/// 규칙(2026-12-05 t3231u)
/// - 실제 자료는 오른쪽 호롱 말풍선이 아니라 왼쪽 그림 칸에 보인다. 오른쪽은 호롱 대사만.
/// - 원고 줄: 호롱 줄 바로 아래 `자료: 갈래 | 제목 | 본문` (갈래 = 조문 · 사례 · 표 · 자료).
///   표 본문은 `머리1; 머리2 // 값; 값 // …`.
/// - 같은 대사 묶음(비트)에 그림이 있으면
///   · 그림 줄 끝에 `| 장식` 표시(내용을 보여 주지 못하는 장식용 도형) → 자료 카드가 그 자리를 차지해요.
///   · 의미 있는 그림(지도 · 그래프 · 도해) → 그림은 그대로 위, 자료 카드는 그림 아래에 함께 그려요.
/// - 앞손질 [midSocPrepare] 가 `자료:` 줄을 `그림: ext:msoc_source:<id>` 로 바꾼다(공용 개념 틀은 그대로).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';

/// 자료 하나.
class MidSocSource {
  const MidSocSource({required this.kind, required this.title, required this.body, this.figure});

  /// 조문 · 사례 · 표 · 자료.
  final String kind;
  final String title;
  final String body;

  /// 함께 그릴 의미 있는 그림(`이름:값` 꼴 ext 그림), 없으면 null.
  final String? figure;

  bool get isTable => kind == '표';

  List<List<String>> get rows => [
    for (final r in body.split('//'))
      if (r.trim().isNotEmpty) [for (final c in r.split(';')) c.trim()],
  ];
}

abstract final class MidSocSources {
  static final Map<String, MidSocSource> _all = {};

  static MidSocSource? of(String id) => _all[id];

  /// 같은 자료는 같은 id(내용으로 만든 안정한 이름).
  static String put(MidSocSource s) {
    final key = '${s.kind}|${s.title}|${s.body}|${s.figure ?? ''}';
    var h = 0x811c9dc5;
    for (final u in key.codeUnits) {
      h = ((h ^ u) * 0x01000193) & 0xFFFFFFFF;
    }
    final id = 'src${h.toRadixString(16)}';
    _all[id] = s;
    return id;
  }
}

bool _registered = false;

void registerMidSocSourceFigure() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('msoc_source', (c, f) {
    final s = MidSocSources.of(f.args.isEmpty ? '' : f.args.first);
    return s == null ? const SizedBox.shrink() : MidSocSourceCard(source: s);
  });
}

final _figureLine = RegExp(r'^그림\s*[:：]\s*(.*)$');
final _sourceLine = RegExp(r'^자료\s*[:：]\s*(.*)$');
final _decor = RegExp(r'\s*\|\s*장식\s*$');

/// 원고 앞손질: `자료:` 줄 → 자료 그림, `| 장식` 그림 → 자료가 차지. 모든 사회 단원 계획 읽기 앞에 부른다.
String midSocPrepare(String raw) {
  registerMidSocSourceFigure();
  raw = _sceneCards(raw);
  final out = <String>[];
  int? figAt; // 지금 비트(마지막 호롱 줄 뒤) 그림 줄 자리
  var figDecor = false;
  for (final line in raw.split('\n')) {
    final t = line.trim();
    if (t.startsWith('호롱:') || t.startsWith('##') || t.startsWith('물음:')) {
      figAt = null;
      figDecor = false;
      out.add(line);
      continue;
    }
    final fm = _figureLine.firstMatch(t);
    if (fm != null) {
      figDecor = _decor.hasMatch(t);
      figAt = out.length;
      out.add(figDecor ? line.replaceFirst(_decor, '') : line);
      continue;
    }
    final sm = _sourceLine.firstMatch(t);
    if (sm != null) {
      final parts = sm.group(1)!.split('|').map((e) => e.trim()).toList();
      final kind = parts.isNotEmpty ? parts[0] : '자료';
      final title = parts.length > 1 ? parts[1] : '';
      final body = parts.length > 2 ? parts.sublist(2).join(' | ') : '';
      String? withFig;
      if (figAt != null && !figDecor) {
        final ref = _figureLine.firstMatch(out[figAt].trim())!.group(1)!.split('|').first.trim();
        if (ref.startsWith('ext:')) withFig = ref.substring(4);
      }
      final id = MidSocSources.put(MidSocSource(kind: kind, title: title, body: body, figure: withFig));
      // 사례 카드는 제목이 카드 안에 크게 있으니 아래 설명 줄은 할 일만(제목을 두 번 쓰지 않음).
      final caption = kind == '사례' ? '사례를 읽고 예상해 봐요' : (title.isEmpty ? kind : title);
      final fig = '그림: ext:msoc_source:$id | $caption';
      if (figAt != null) {
        out[figAt] = fig;
      } else {
        figAt = out.length;
        out.add(fig);
      }
      figDecor = false;
      continue;
    }
    out.add(line);
  }
  return out.join('\n');
}

final _scene = RegExp(r'^호롱:\s*(첫 번째는|두 번째는|세 번째는|이번엔|이번에는|이제|먼저|마지막으로|마지막은) (.+?)(이에요|예요)\. (.+)$');
const _visual = ['그림:', '칠판:', '자료:', '예제식:'];

/// 사례 카드(공통 자동 규칙): Step 2 이후 단계가 「상황 소개 → 예상 물음」으로 시작해 왼쪽이 비면,
/// 첫 호롱 줄의 상황 설명을 `자료: 사례 | 상황 이름 | 설명` 으로 옮기고 호롱은 짧은 안내만 말해요.
String _sceneCards(String raw) {
  final lines = raw.split('\n');
  final out = <String>[];
  var i = 0;
  while (i < lines.length) {
    final l = lines[i];
    out.add(l);
    i++;
    final t = l.trim();
    if (!t.startsWith('## Step') || RegExp(r'^## Step 1\b').hasMatch(t)) continue;
    var end = i;
    while (end < lines.length && !lines[end].trim().startsWith('##')) {
      end++;
    }
    var talk = 0;
    int? first;
    for (var k = i; k < end; k++) {
      final x = lines[k].trim();
      if (_visual.any(x.startsWith)) break;
      if (x.startsWith('호롱:') || x.startsWith('물음:')) {
        talk++;
        first ??= x.startsWith('호롱:') ? k : -1;
      }
    }
    if (talk < 2 || first == null || first < 0) continue;
    final m = _scene.firstMatch(lines[first].trim());
    if (m == null) continue;
    // 카드 제목은 「~ 앞」 같은 자리 말을 떼고 대상만(「세계 지도 앞」 → 「세계 지도」).
    final title = m.group(2)!.replaceFirst(RegExp(r' 앞$'), '').replaceFirst(RegExp(r'^다시 '), '');
    if (title.length > 24 || title.contains('순서') || title.contains('볼게요') || title.contains('「')) continue;
    // 11:19 점검: 질문 · 「여러분」 같은 말은 사례가 아니고, 설명 안에 호롱의 말(「제가 … 볼게요」)이 섞이면 카드로 옮기지 않음.
    if (title.contains('질문') || title.contains('여러분') || RegExp(r'볼게요|제가|봐요|라고 해요|이것을|\?').hasMatch(m.group(4)!)) continue; // 뜻풀이 · 물음은 사례가 아님
    // 같은 쪽(다음 호롱 줄 전, 물음 · 반응 포함) 뒤에 그림이 오면 그 그림이 카드를 덮으니 카드를 만들지 않음(11:25, 1-06 비닐하우스 마을).
    var later = false;
    for (var k = first + 1; k < end && !lines[k].trim().startsWith('호롱:'); k++) {
      if (lines[k].trim().startsWith('그림:')) later = true;
    }
    if (later) continue;
    for (var k = i; k < first; k++) {
      out.add(lines[k]);
    }
    out.add('호롱: ${m.group(1)} ${m.group(2)}${m.group(3)}. 왼쪽 사례를 먼저 읽어 봐요.');
    out.add('자료: 사례 | $title | ${m.group(4)}');
    i = first + 1;
  }
  return out.join('\n');
}

const _kindColor = <String, Color>{'조문': Color(0xFF2E5A88), '사례': Color(0xFFB5562B), '표': Color(0xFF2E7D4F), '자료': Color(0xFF6B5B45)};

/// 왼쪽 그림 칸의 자료 카드(의미 있는 그림이 함께면 그림 아래에).
class MidSocSourceCard extends StatelessWidget {
  const MidSocSourceCard({super.key, required this.source, this.compact = false, this.big = false});
  final MidSocSource source;

  /// 문제 화면(단원 마무리 · 개념별 연습)용: 높이를 내용만큼만 쓰고(위아래 빈 여백 없음, 안쪽 스크롤 없음) 글씨를 조금 줄인다.
  /// 많은 칸 표(1~12월)도 한 줄에 들어가게 칸 여백 · 글씨를 칸 수에 맞춘다.
  final bool compact;

  /// compact 에서 넓은 화면(탭 1280x800): 글씨를 키운다.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    final f = source.figure;
    if (f == null) return card;
    final i = f.indexOf(':');
    final fig = ElemExternalFigure(i < 0 ? f : f.substring(0, i), args: i < 0 ? const [] : f.substring(i + 1).split(',').map((e) => e.trim()).toList());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 3, child: Builder(builder: (c) => ElemExternalFigures.buildLoose(c, fig))),
        const SizedBox(height: 8),
        Flexible(flex: 2, child: card),
      ],
    );
  }

  Widget _card(BuildContext context) {
    final col = _kindColor[source.kind] ?? _kindColor['자료']!;
    final ts = TextStyle(fontFamilyFallback: AppTypography.fontFallback, color: const Color(0xFF2B2620), height: 1.45);
    if (compact) return _compactCard(ts, col);
    return Container(
      key: const ValueKey('msoc-source-card'),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: col.withValues(alpha: .55), width: 1.6),
      ),
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight.isFinite ? c.maxHeight : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        source.kind,
                        style: ts.copyWith(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        source.title,
                        style: ts.copyWith(color: col, fontSize: _short ? 24 : 21, fontWeight: FontWeight.w900),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (source.isTable) _table(ts, col) else _body(ts, col, size: _bodySize),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 짧은 사례 · 조문은 큰 글씨로(왼쪽 칸이 휑하지 않게). 칸 높이를 넘으면 카드 안에서 스크롤된다.
  int get _len => source.body.replaceAll(RegExp(r'\s*//\s*'), ' ').length;
  bool get _short => !source.isTable && _len < 110;
  double get _bodySize => source.isTable ? 19 : (_len < 60 ? 25 : (_len < 110 ? 22 : 19));

  Widget _compactCard(TextStyle ts, Color col) => Container(
        key: const ValueKey('msoc-source-card'),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: col.withValues(alpha: .55), width: 1.4),
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(20)),
                child: Text(source.kind, style: ts.copyWith(color: Colors.white, fontSize: big ? 15 : 13, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(source.title, style: ts.copyWith(color: col, fontSize: big ? 20 : 17, fontWeight: FontWeight.w900), maxLines: 2, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 8),
            if (source.isTable) _table(ts, col, compact: true) else _body(ts, col, size: big ? 18 : 16),
          ],
        ),
      );

  Widget _body(TextStyle ts, Color col, {double size = 19}) => Container(
    decoration: BoxDecoration(
      border: Border(left: BorderSide(color: col.withValues(alpha: .5), width: 3)),
    ),
    padding: const EdgeInsets.only(left: 12),
    child: Text(source.body.replaceAll(RegExp(r'\s*//\s*'), '\n'), style: ts.copyWith(fontSize: size, fontWeight: FontWeight.w700, height: 1.6)),
  );

  Widget _table(TextStyle ts, Color col, {bool compact = false}) {
    final rows = source.rows;
    if (rows.isEmpty) return const SizedBox.shrink();
    final cols = rows.first.length;
    // 칸이 많으면(1~12월 = 13칸) 첫 칸(구분)만 넓게, 나머지는 고르게 · 글씨와 여백을 줄인다.
    final many = cols > 7;
    final fs = compact ? (big ? (many ? 16.0 : 18.0) : (many ? 14.0 : 16.0)) : (many ? 15.0 : 17.0);
    final pad = compact ? EdgeInsets.symmetric(horizontal: many ? 1 : 6, vertical: big ? 9 : 6) : EdgeInsets.symmetric(horizontal: many ? 2 : 8, vertical: 9);
    Widget build(double fsz) => Table(
      columnWidths: many ? {0: const FlexColumnWidth(2.6), for (var i = 1; i < cols; i++) i: const FlexColumnWidth(1)} : null,
      border: TableBorder.all(color: col.withValues(alpha: .35)),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (var r = 0; r < rows.length; r++)
          TableRow(
            decoration: BoxDecoration(color: r == 0 ? col.withValues(alpha: .12) : null),
            children: [
              for (final cell in rows[r])
                Padding(
                  padding: pad,
                  child: Text(
                    cell,
                    textAlign: TextAlign.center,
                    maxLines: many && cell != rows[r].first ? 1 : null,
                    softWrap: !(many && cell != rows[r].first),
                    style: ts.copyWith(fontSize: fsz, height: 1.25, fontWeight: r == 0 ? FontWeight.w900 : FontWeight.w700),
                  ),
                ),
            ],
          ),
      ],
    );
    if (!many) return build(fs);
    // 칸이 많은 표: 머리글(1월~12월) · 숫자 모두 같은 크기. 칸이 좁으면 표 전체 글자를 같은 비율로 줄인다(칸마다 따로 줄이지 않음).
    return LayoutBuilder(builder: (context, c) {
      var widest = 0.0;
      for (var r = 0; r < rows.length; r++) {
        for (var i = 1; i < rows[r].length; i++) {
          final tp = TextPainter(
            text: TextSpan(text: rows[r][i], style: ts.copyWith(fontSize: fs, height: 1.25, fontWeight: FontWeight.w900)),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout();
          if (tp.width > widest) widest = tp.width;
        }
      }
      final colW = c.maxWidth.isFinite ? c.maxWidth / (2.6 + (cols - 1)) : double.infinity;
      final need = widest + pad.horizontal + 2;
      final k = need <= colW ? 1.0 : (colW / need).clamp(0.5, 1.0);
      return build(fs * k);
    });
  }
}

/// 사례(상황) 자료 카드인가 — 예상 물음 앞에 와도 답을 미리 보여 주지 않는 그림.
bool midSocIsCaseCard(Object? f) => f is ElemExternalFigure && f.name == 'msoc_source' && MidSocSources.of(f.args.isEmpty ? '' : f.args.first)?.kind == '사례';
