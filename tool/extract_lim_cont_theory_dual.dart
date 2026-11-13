// Extract H-LIM / H-CONT monologue theory from quiz_screen → dual theory pages.
// Run: dart run tool/extract_lim_cont_theory_dual.dart
import 'dart:io';

final root = Directory.current;
final quiz = File(
  '${root.path}/lib/features/math_training/presentation/quiz/quiz_screen.dart',
);
final data = Directory('${root.path}/lib/features/math_training/data');

String monoToDual(String mono) {
  mono = mono.trim();
  if (mono.startsWith('__DIAGRAM:')) return mono;
  final m = RegExp(r'【([^】]+)】\s*\n*(.*)', dotAll: true).firstMatch(mono);
  if (m == null) {
    final lines = mono.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final left = lines.isEmpty ? mono : lines.first;
    return '<<<LEFT>>>\n$left\n<<<RIGHT>>>\n$mono';
  }
  final title = m.group(1)!;
  final body = (m.group(2) ?? '').trim();
  final bodyLines = body.split('\n');
  final key = <String>[];
  for (final line in bodyLines) {
    if (key.length >= 10) break;
    if (line.trim().isEmpty && key.length >= 4) break;
    key.add(line);
  }
  final left = '【$title】\n${key.join('\n')}'.trim();
  final rest = bodyLines.skip(key.length).join('\n').trim();
  var right = rest.length > 20 ? rest : body;
  if (right.isEmpty) right = body.isEmpty ? left : body;
  return '<<<LEFT>>>\n$left\n<<<RIGHT>>>\n$right';
}

String dartEscape(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll('\r\n', '\n')
    .replaceAll('\n', r'\n')
    .replaceAll(r'$', r'\$');

List<String> parseListItems(String body) {
  final items = <String>[];
  var i = 0;
  final n = body.length;
  while (i < n) {
    while (i < n && ' \t\n\r,'.contains(body[i])) {
      i++;
    }
    if (i >= n) break;
    final parts = <String>[];
    while (i < n) {
      while (i < n && ' \t\n\r+'.contains(body[i])) {
        i++;
      }
      if (i >= n || body[i] == ',') break;
      if (body[i] != "'") break;
      i++;
      final s = StringBuffer();
      while (i < n) {
        if (body[i] == r'\' && i + 1 < n) {
          final nxt = body[i + 1];
          if (nxt == 'n') {
            s.write('\n');
            i += 2;
            continue;
          }
          if (nxt == "'") {
            s.write("'");
            i += 2;
            continue;
          }
          if (nxt == r'\') {
            s.write(r'\');
            i += 2;
            continue;
          }
          if (nxt == r'$') {
            s.write(r'$');
            i += 2;
            continue;
          }
          s.write(body[i]);
          i++;
          continue;
        }
        if (body[i] == "'") {
          i++;
          break;
        }
        s.write(body[i]);
        i++;
      }
      parts.add(s.toString());
    }
    if (parts.isNotEmpty) items.add(parts.join());
  }
  return items;
}

/// Extract method body for `List<String> name() { return [ ... ]; }` or `=> [ ... ];`
List<String>? extractMethodPages(String src, String methodName) {
  final startRe = RegExp(
    r'List<String>\s+' + RegExp.escape(methodName) + r'\(\)\s*\{',
  );
  final m = startRe.firstMatch(src);
  if (m == null) return null;

  // Find `return [` after method start, then bracket-match the list (skip strings).
  final from = m.end;
  final retIdx = src.indexOf('return', from);
  if (retIdx < 0) return null;
  final bracketIdx = src.indexOf('[', retIdx);
  if (bracketIdx < 0) return null;

  var depth = 0;
  var i = bracketIdx;
  var inStr = false;
  while (i < src.length) {
    final c = src[i];
    if (inStr) {
      if (c == r'\' && i + 1 < src.length) {
        i += 2;
        continue;
      }
      if (c == "'") inStr = false;
      i++;
      continue;
    }
    if (c == "'") {
      inStr = true;
      i++;
      continue;
    }
    if (c == '[') depth++;
    if (c == ']') {
      depth--;
      if (depth == 0) {
        final body = src.substring(bracketIdx + 1, i);
        return parseListItems(body);
      }
    }
    i++;
  }
  return null;
}

void writeLimitFile(Map<String, List<String>> byId) {
  const titles = {
    'H-LIM-01': '극한1 — 유리함수의 극한',
    'H-LIM-02': '극한2 — (ax+b)/(cx+d)',
    'H-LIM-03': '극한3 — 무리함수의 극한',
    'H-LIM-04': '극한4 — 연속함수의 극한',
    'H-LIM-05': '극한5 — 구간함수 · 그래프',
    'H-LIM-06': '극한6 — 합성함수의 극한',
    'H-LIM-07': '극한7 — 합성·유리·이차·무리',
    'H-LIM-08': '극한8 — 절댓값과 극한',
    'H-LIM-09': '극한9 — 다항함수의 극한',
    'H-LIM-10': '극한10 — 0/0 · 다항 약분',
    'H-LIM-11': '극한11 — ∞−∞ · 유리화',
    'H-LIM-12': '극한12 — 0·∞',
    'H-LIM-13': '극한13 — 샌드위치 정리',
    'H-LIM-14': '극한14 — 극한의 사칙연산',
    'H-LIM-15': '극한15 — sin x/x · 삼각',
  };

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 극한 H-LIM-01~15 개념 정리 — dual.')
    ..writeln('class HighCalculusLimitTheoryPages {')
    ..writeln('  HighCalculusLimitTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-LIM-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(6));')
    ..writeln('    return n != null && n >= 1 && n <= 15;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) => switch (levelId) {');
  for (final e in titles.entries) {
    b.writeln("        '${e.key}' => '${e.value}',");
  }
  b
    ..writeln("        _ => '극한 — 개념 정리',")
    ..writeln('      };')
    ..writeln()
    ..writeln(
        '  static List<String> pagesFor(String levelId) => switch (levelId) {');
  for (final id in titles.keys) {
    final short = id.substring(6); // 01..15
    b.writeln("        '$id' => lim$short,");
  }
  b
    ..writeln('        _ => const <String>[],')
    ..writeln('      };')
    ..writeln();

  for (final id in titles.keys) {
    final short = id.substring(6);
    final pages = byId[id] ?? const <String>[];
    b
      ..writeln('  // ── $id ──')
      ..writeln('  static final lim$short = <String>[');
    for (final p in pages) {
      b.writeln("    '${dartEscape(monoToDual(p))}',");
    }
    b
      ..writeln('  ];')
      ..writeln();
  }
  b.writeln('}');
  final out = File('${data.path}/high_calculus_limit_theory_pages.dart');
  out.writeAsStringSync(b.toString());
  stdout.writeln('wrote ${out.path} levels=${byId.length}');
}

void writeContFile(Map<String, List<String>> byId) {
  const titles = {
    1: '연속1 — 연속의 뜻',
    2: '연속2 — 연속 여부 판정',
    3: '연속3 — 구간함수의 연속',
    4: '연속4 — 불연속의 종류',
    5: '연속5 — 연속 확장',
    6: '연속6 — 사이값 정리',
    7: '연속7 — 최대·최소',
    8: '연속8 — 사칙·합성 연속',
    9: '연속9 — 연속 종합',
    10: '연속10 — 극한·연속 응용',
  };

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 연속 H-CONT-01~10 개념 정리 — dual.')
    ..writeln('class HighCalculusContinuityTheoryPages {')
    ..writeln('  HighCalculusContinuityTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-CONT-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(7));')
    ..writeln('    return n != null && n >= 1 && n <= 10;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) {')
    ..writeln('    final n = int.tryParse(levelId.substring(7)) ?? 0;')
    ..writeln('    return switch (n) {');
  for (final e in titles.entries) {
    b.writeln("      ${e.key} => '${e.value}',");
  }
  b
    ..writeln("      _ => '연속 — 개념 정리',")
    ..writeln('    };')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static List<String> pagesFor(String levelId) {')
    ..writeln('    final n = int.tryParse(levelId.substring(7)) ?? 0;')
    ..writeln('    return switch (n) {');
  for (var i = 1; i <= 10; i++) {
    b.writeln('      $i => cont${i.toString().padLeft(2, '0')},');
  }
  b
    ..writeln('      _ => const <String>[],')
    ..writeln('    };')
    ..writeln('  }')
    ..writeln();

  for (var i = 1; i <= 10; i++) {
    final id = 'H-CONT-${i.toString().padLeft(2, '0')}';
    final pages = byId[id] ?? const <String>[];
    final key = i.toString().padLeft(2, '0');
    b
      ..writeln('  // ── $id ──')
      ..writeln('  static final cont$key = <String>[');
    for (final p in pages) {
      b.writeln("    '${dartEscape(monoToDual(p))}',");
    }
    b
      ..writeln('  ];')
      ..writeln();
  }
  b.writeln('}');
  final out = File('${data.path}/high_calculus_continuity_theory_pages.dart');
  out.writeAsStringSync(b.toString());
  stdout.writeln('wrote ${out.path} levels=${byId.length}');
}

void main() {
  final src = quiz.readAsStringSync();

  const limMethods = {
    'H-LIM-01': '_rationalLimitTheoryPages',
    'H-LIM-02': '_oneSidedLimitTheoryPages',
    'H-LIM-03': '_radicalLimitTheoryPages',
    'H-LIM-04': '_continuousLimitTheoryPages',
    'H-LIM-05': '_piecewiseLimitTheoryPages',
    'H-LIM-06': '_compositeLimitTheoryPages',
    'H-LIM-07': '_compositeAlgLimitTheoryPages',
    'H-LIM-08': '_absLimitTheoryPages',
    'H-LIM-09': '_polyRatioLimitTheoryPages',
    'H-LIM-10': '_zeroZeroPolyTheoryPages',
    'H-LIM-11': '_infInfRadicalTheoryPages',
    'H-LIM-12': '_zeroInfTheoryPages',
    'H-LIM-13': '_squeezeLimitTheoryPages',
    'H-LIM-14': '_limitLawsTheoryPages',
    'H-LIM-15': '_sinxOverXTheoryPages',
  };

  final lim = <String, List<String>>{};
  for (final e in limMethods.entries) {
    final pages = extractMethodPages(src, e.value);
    if (pages == null || pages.isEmpty) {
      stderr.writeln('MISSING ${e.key} ${e.value}');
      exit(1);
    }
    stdout.writeln('${e.key}: ${pages.length} pages');
    lim[e.key] = pages;
  }
  writeLimitFile(lim);

  final cont = <String, List<String>>{};
  for (var i = 1; i <= 10; i++) {
    final id = 'H-CONT-${i.toString().padLeft(2, '0')}';
    final name = '_cont${i.toString().padLeft(2, '0')}TheoryPages';
    final pages = extractMethodPages(src, name);
    if (pages == null || pages.isEmpty) {
      stderr.writeln('MISSING $id $name');
      exit(1);
    }
    stdout.writeln('$id: ${pages.length} pages');
    cont[id] = pages;
  }
  writeContFile(cont);
}
