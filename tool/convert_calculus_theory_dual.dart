// Convert monologue calculus theory pages to DualPaneText encoding.
// Run: dart run tool/convert_calculus_theory_dual.dart
import 'dart:io';

final root = Directory.current;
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

List<(String, List<String>)> extractMethods(String src, RegExp pattern) {
  final out = <(String, List<String>)>[];
  for (final m in pattern.allMatches(src)) {
    out.add((m.group(1)!, parseListItems(m.group(2)!)));
  }
  return out;
}

void convertDer() {
  final path = File('${data.path}/high_calculus_derivative_theory_pages.dart');
  final src = path.readAsStringSync();
  final methods = extractMethods(
    src,
    RegExp(r'static List<String> (_der\d+)\(\) => \[(.*?)\];', dotAll: true),
  );
  if (methods.length != 12) {
    stderr.writeln('DER methods: ${methods.map((e) => e.$1).toList()}');
    exit(1);
  }

  const titles = {
    1: '미분1 — 미분계수의 뜻',
    2: '미분2 — 도함수',
    3: '미분3 — 미분가능과 연속',
    4: '미분4 — 다항함수의 미분법',
    5: '미분5 — 곱의 미분법',
    6: '미분6 — 몫의 미분법',
    7: '미분7 — 합성함수의 미분법',
    8: '미분8 — 접선의 방정식',
    9: '미분9 — 평균값 정리',
    10: '미분10 — 증가·감소와 극대·극소',
    11: '미분11 — 그래프·방정식·부등식 활용',
    12: '미분12 — 속도·가속도 · 종합',
  };

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 미분 H-DER-01~12 개념 정리 — dual (고2 수학Ⅱ).')
    ..writeln('class HighCalculusDerivativeTheoryPages {')
    ..writeln('  HighCalculusDerivativeTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-DER-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(6));')
    ..writeln('    return n != null && n >= 1 && n <= 12;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static List<String> pagesFor(String levelId) {')
    ..writeln(
        "    final n = int.tryParse(levelId.substring('H-DER-'.length)) ?? 0;")
    ..writeln('    return switch (n) {');
  for (var i = 1; i <= 12; i++) {
    b.writeln('      $i => _der${i.toString().padLeft(2, '0')}(),');
  }
  b
    ..writeln('      _ => const <String>[],')
    ..writeln('    };')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String? titleFor(String levelId) {')
    ..writeln(
        "    final n = int.tryParse(levelId.substring('H-DER-'.length)) ?? 0;")
    ..writeln('    const titles = {');
  for (final e in titles.entries) {
    b.writeln("      ${e.key}: '${e.value} (개념 정리)',");
  }
  b
    ..writeln('    };')
    ..writeln('    return titles[n];')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) =>')
    ..writeln("      titleFor(levelId) ?? '미분 — 개념 정리';")
    ..writeln();

  for (final (name, pages) in methods) {
    final num = int.parse(RegExp(r'\d+').firstMatch(name)!.group(0)!);
    final id = num.toString().padLeft(2, '0');
    b
      ..writeln('  // ── H-DER-$id ──')
      ..writeln('  static List<String> _der$id() => [');
    for (final p in pages) {
      final dual = monoToDual(p);
      b.writeln("        '${dartEscape(dual)}',");
    }
    b
      ..writeln('      ];')
      ..writeln();
  }
  b.writeln('}');
  path.writeAsStringSync(b.toString());
  stdout.writeln('wrote DER ${methods.length}');
}

void convertInt() {
  final path = File('${data.path}/high_calculus_integral_theory_pages.dart');
  final src = path.readAsStringSync();
  final methods = extractMethods(
    src,
    RegExp(r'static List<String> (_int\d+)\(\) => \[(.*?)\];', dotAll: true),
  );
  if (methods.length != 12) {
    stderr.writeln('INT methods: ${methods.map((e) => e.$1).toList()}');
    exit(1);
  }

  const titles = {
    1: '적분1 — 부정적분의 뜻',
    2: '적분2 — 다항함수의 부정적분',
    3: '적분3 — 부정적분의 성질',
    4: '적분4 — 정적분의 뜻',
    5: '적분5 — 다항함수의 정적분',
    6: '적분6 — 미적분학의 기본정리',
    7: '적분7 — 정적분의 성질',
    8: '적분8 — 정적분으로 정의된 함수',
    9: '적분9 — 곡선과 x축 사이 넓이',
    10: '적분10 — 두 곡선 사이 넓이',
    11: '적분11 — 속도와 거리',
    12: '적분12 — 적분 종합',
  };

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 적분 H-INT-01~12 개념 정리 — dual (고2 수학Ⅱ).')
    ..writeln('class HighCalculusIntegralTheoryPages {')
    ..writeln('  HighCalculusIntegralTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-INT-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(6));')
    ..writeln('    return n != null && n >= 1 && n <= 12;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static List<String> pagesFor(String levelId) {')
    ..writeln(
        "    final n = int.tryParse(levelId.substring('H-INT-'.length)) ?? 0;")
    ..writeln('    return switch (n) {');
  for (var i = 1; i <= 12; i++) {
    b.writeln('      $i => _int${i.toString().padLeft(2, '0')}(),');
  }
  b
    ..writeln('      _ => const <String>[],')
    ..writeln('    };')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String? titleFor(String levelId) {')
    ..writeln(
        "    final n = int.tryParse(levelId.substring('H-INT-'.length)) ?? 0;")
    ..writeln('    const titles = {');
  for (final e in titles.entries) {
    b.writeln("      ${e.key}: '${e.value} (개념 정리)',");
  }
  b
    ..writeln('    };')
    ..writeln('    return titles[n];')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) =>')
    ..writeln("      titleFor(levelId) ?? '적분 — 개념 정리';")
    ..writeln();

  for (final (name, pages) in methods) {
    final num = int.parse(RegExp(r'\d+').firstMatch(name)!.group(0)!);
    final id = num.toString().padLeft(2, '0');
    b
      ..writeln('  // ── H-INT-$id ──')
      ..writeln('  static List<String> _int$id() => [');
    for (final p in pages) {
      b.writeln("        '${dartEscape(monoToDual(p))}',");
    }
    b
      ..writeln('      ];')
      ..writeln();
  }
  b.writeln('}');
  path.writeAsStringSync(b.toString());
  stdout.writeln('wrote INT ${methods.length}');
}

void main() {
  convertDer();
  convertInt();
}
