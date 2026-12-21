import 'dart:convert';
import 'dart:io';
import 'package:morpheusmath/features/iq_lab/data/iq_item_bank.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_supplemental_items.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_appear.dart';

const labels = ['①', '②', '③', '④'];
const palette = [
  '#C45C3A',
  '#2F6F8A',
  '#C49646',
  '#4A7A4A',
  '#6A4A8A',
  '#8A5A2A',
  '#3A3A3A',
  '#8A3A5A',
];
const ko = ['적갈색', '청색', '황토색', '녹색', '보라색', '갈색', '회색', '자주색'];
const shapes = {
  'circle': '원',
  'square': '정사각형',
  'triangle': '삼각형',
  'diamond': '마름모',
  'lblock': 'L자',
  'arrow': '화살표',
};
String glyph(IqGlyph? g) {
  if (g == null) return '□';
  final key = iqGlyphAppearKey(g).split(':');
  final direction = int.parse(key[2]);
  final suffix = switch (g.shape) {
    'triangle' || 'arrow' => ['·위', '·오른쪽', '·아래', '·왼쪽'][direction],
    'lblock' => ['·└', '·┌', '·┐', '·┘'][direction],
    _ => '',
  };
  return '${ko[g.fill]} ${shapes[g.shape] ?? g.shape}$suffix${g.mark != 0 ? '·점' : ''}';
}

String describe(IqVisualSpec s) {
  final out = <String>[];
  for (var p = 0; p < s.cells.length; p += s.columns) {
    final row = s.cells.skip(p).take(s.columns);
    out.add(row.map(glyph).join(' | '));
  }
  return '${s.kind}${s.foldAxis == null ? '' : ' / 접는 선: ${s.foldAxis == "h" ? "가로" : "세로"}'}\n${out.join('\n')}';
}

String textItem(IqItem item) {
  final b = StringBuffer()
    ..writeln('[${item.id}] ${item.difficulty}단계 · ${item.type.labelKo}')
    ..writeln(item.stem);
  if (item.visual != null && item.typeId != 'odd_one')
    b.writeln(describe(item.visual!));
  for (var i = 0; i < 4; i++) {
    final visual = item.choiceVisuals?[i];
    final display = item.typeId == 'odd_one' && item.visual != null
        ? glyph(item.visual!.cells[i])
        : visual == null
        ? item.choices[i]
        : describe(visual).replaceAll('\n', ' / ');
    b.writeln('${labels[i]} $display');
  }
  b.writeln('정답 ${labels[item.answerIndex]} | ${item.explanationKo}');
  return b.toString();
}

String svg(IqGlyph? g) {
  if (g == null) return '<span class=blank aria-label="빈칸">?</span>';
  final shape = switch (g.shape) {
    'circle' => '<circle cx="24" cy="24" r="16"/>',
    'square' => '<rect x="8" y="8" width="32" height="32" rx="3"/>',
    'triangle' => '<path d="M24 6L42 41H6Z"/>',
    'diamond' => '<path d="M24 5L43 24 24 43 5 24Z"/>',
    'lblock' => '<path d="M8 8H19V29H40V40H8Z"/>',
    _ => '<path d="M24 5L41 24H31V42H17V24H7Z"/>',
  };
  final mirror = g.mirrored ? 'translate(48 0) scale(-1 1)' : '';
  return '<svg width="48" height="48" viewBox="0 0 48 48" role="img" aria-label="${glyph(g)}">'
      '<g transform="$mirror rotate(${90 * g.turns} 24 24)" fill="${palette[g.fill]}" stroke="#322a23" stroke-width="1">$shape</g>'
      '${g.mark == 0 ? '' : '<circle cx="24" cy="24" r="3.6" fill="#1a120c"/>'}</svg>';
}

String board(IqVisualSpec s) =>
    '<div class="board" style="--cols:${s.columns}">${s.cells.map(svg).join()}</div>';
String card(IqItem item) {
  final e = const HtmlEscape();
  final out = StringBuffer(
    '<section><small>${item.type.labelKo} · ${item.difficulty}단계 · ${item.id}</small><p>${e.convert(item.stem)}</p>',
  );
  if (item.visual != null) out.write(board(item.visual!));
  out.write('<div class="choices">');
  for (var i = 0; i < 4; i++) {
    out.write(
      '<div><b>${labels[i]}</b> ${item.choiceVisuals == null ? e.convert(item.choices[i]) : board(item.choiceVisuals![i]!)}</div>',
    );
  }
  out.write(
    '</div><details><summary>정답과 해설</summary><p>${labels[item.answerIndex]} · ${e.convert(item.explanationKo)}</p></details></section>',
  );
  return out.toString();
}

void main(List<String> args) {
  final root = Directory(args.single)..createSync(recursive: true);
  void save(String name, String value) =>
      File('${root.path}/$name').writeAsStringSync(value);
  final all = IqItemBank.load().values.expand((x) => x).toList();
  final added = IqSupplementalItems.all
      .where((x) => all.any((y) => x.id == y.id))
      .length;
  final byType = IqItemBank.sourceCounts();
  save(
    '00_읽는법과_문항수.txt',
    [
      '모페스쿨 · 4층 IQ측정실 · 개정 문항목록',
      '실행용 문제은행에서 직접 추출 | ${all.length}문항, 이번 신규 $added문항',
      '실제 시험은 공통 30문항, 상급 16문항과 도전 8문항을 조건에 맞게 추가합니다.',
      '정답 번호는 은행의 기준 순서이며 앱에서 다시 섞입니다. 표준화 IQ 검사가 아닙니다.',
      '도형을 실제로 보고 풀려면 상급 신규 문항 HTML을 브라우저로 여세요.',
      'TXT 도형 표기는 화면 방향 기준이며 □는 빈칸입니다. 접기 보기는 펼친 격자입니다.',
      '',
      for (final t in IqItemTypes.all)
        '${t.labelKo}: ${byType[t.id]!['total']}문항 · 고정 ${byType[t.id]!['curated']} · 생성 ${byType[t.id]!['generated']}',
    ].join('\n'),
  );
  for (final t in IqItemTypes.all) {
    final rows = all.where((i) => i.typeId == t.id).map(textItem).join('\n');
    save('전체_${t.labelKo.replaceAll(' ', '_')}.txt', rows);
  }
  final html =
      '''<!doctype html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>모페스쿨 4층 IQ측정실 | 신규 문항</title><style>
  *{box-sizing:border-box}body{background:#f4efe5;color:#26221e;font:17px/1.55 system-ui,sans-serif;max-width:850px;margin:auto;padding:20px}h1{line-height:1.2}p{white-space:pre-line}small{color:#704727}section{background:#fffcf5;border:1px solid #d7c8b2;border-radius:13px;padding:16px;margin:14px 0}.board{display:grid;grid-template-columns:repeat(var(--cols),minmax(0,48px));gap:3px;max-width:100%}.board svg{width:100%;height:auto}.blank{display:grid;place-items:center;aspect-ratio:1;border:1px dashed #9b6d3f;border-radius:3px}.choices{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin:12px 0}.choices>div{display:flex;align-items:center;gap:7px;padding:5px 10px;background:#f1e9da;border-radius:6px}summary{cursor:pointer;color:#69411d}</style></head><body><h1>4층 IQ측정실 · 신규 48문항</h1><p>모페스쿨 상급 6~8단계 · 화면에 나온 규칙을 적용하는 추론 연습입니다. 정답과 해설은 각 문항에서 펼쳐 볼 수 있어요.</p>${IqSupplementalItems.all.map(card).join()}</body></html>''';
  save('신규_48문항_그림과해설.html', html);
  stdout.writeln(
    'TOTAL=${all.length} NEW=$added FILES=${root.listSync().length} COUNTS=${jsonEncode(byType)}',
  );
}
