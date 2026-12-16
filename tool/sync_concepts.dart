// 개념 txt 하나의 입구. 머리말의 교과(@교과 …)로 수학 · 사회 · 과학 길을 가른다.
//
//   dart run tool/sync_concepts.dart                 docs/social_concepts/*.txt 를 검사해 앱 원고(g.dart)를 만든다.
//   dart run tool/sync_concepts.dart 받은.txt ...   받은 파일을 교과별 docs 폴더로 보낸 뒤(기존 파일은 .bak_날짜 로 남김) 위 작업을 한다.
//                                                   수학 파일이 있으면 tool/sync_elem_concepts.dart 도 이어서 돌린다.
//   --check                                         검사만 하고 아무것도 쓰지 않는다.
//
// 오류가 하나라도 있으면 아무 파일도 쓰지 않는다(종료 코드 1).
import 'dart:io';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/social/domain/ethics_concept_units.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';

const _socialDocs = 'docs/social_concepts';
const _mathDocs = 'docs/elementary_concepts';
const _outFile = 'lib/features/social/data/social_concept_sources.g.dart';

void main(List<String> args) {
  final sw = Stopwatch()..start();
  final checkOnly = args.contains('--check');
  final inputs = [for (final a in args) if (!a.startsWith('--')) a];
  var errors = 0;
  var warnings = 0;
  var unsupported = 0;
  var mathRouted = false;
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final stamp = '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}';

  String readText(File f) {
    var s = f.readAsStringSync();
    if (s.startsWith('\uFEFF')) s = s.substring(1);
    return s.replaceAll('\r\n', '\n');
  }

  void put(String path, String text) {
    final f = File(path);
    if (f.existsSync()) {
      if (f.readAsStringSync() == text) {
        stdout.writeln('  그대로: $path');
        return;
      }
      f.copySync('$path.bak_$stamp');
      stdout.writeln('  백업: $path.bak_$stamp');
    }
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(text);
    stdout.writeln('  저장: $path');
  }

  // pubspec 에 적힌 에셋 폴더(하위 폴더는 자동 포함되지 않는다).
  final assetDirs = <String>{
    for (final l in File('pubspec.yaml').readAsLinesSync())
      if (RegExp(r'^\s*-\s*(assets/\S*/)\s*$').firstMatch(l) case final m?) m.group(1)!,
  };
  bool assetExists(String p) => File(p).existsSync();

  // 앱 사회 단원 아이디(데이터 파일의 id: 'INT2-01' 글자를 찾는다).
  final knownUnits = <String>{...ethicsConceptPassUnits.keys};
  final dataDir = Directory('lib/features/social/data');
  if (dataDir.existsSync()) {
    for (final f in dataDir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"""id:\s*['"](INT2-07B|INT[12]-\d{2})['"]""").allMatches(f.readAsStringSync())) {
        knownUnits.add(m.group(1)!);
      }
    }
  }

  SocialTxtResult check(String text) => convertSocialConceptTxt(
        text,
        assetExists: assetExists,
        assetDirs: assetDirs,
        knownUnitIds: knownUnits.isEmpty ? null : knownUnits,
      );

  void report(String name, SocialTxtResult r) {
    for (final x in r.issues) {
      stdout.writeln('  $name:${x.line}: ${x.error ? '오류' : '경고'} · ${x.message}');
    }
    errors += r.errorCount;
    warnings += r.warningCount;
  }

  // ① 받은 파일을 교과별로 보낸다.
  if (inputs.isNotEmpty) stdout.writeln('[1] 받은 파일 교과 판단');
  for (final path in inputs) {
    final f = File(path);
    final name = f.uri.pathSegments.last;
    if (!f.existsSync()) {
      stdout.writeln('  $name: 오류 · 파일이 없어요');
      errors++;
      continue;
    }
    final text = readText(f);
    final route = detectConceptRoute(text);
    stdout.writeln('  $name → ${route.subject.labelKo}'
        '${route.label.isEmpty ? '' : ' (교과 「${route.label}」'}${route.inferred ? ', ${route.inferredFrom}로 추정' : ''}${route.label.isEmpty ? '' : ')'}'
        ' · 단원 ${route.unitId.isEmpty ? '?' : route.unitId}');
    switch (route.subject) {
      case ConceptSubject.social:
        final r = check(text);
        report(name, r);
        if (r.ok && !checkOnly) put('$_socialDocs/${route.unitId}.txt', text);
      case ConceptSubject.math:
        try {
          ElemConceptMarkdown.parseDocument(text);
          if (route.unitId.isEmpty) throw const FormatException('@unit 줄이 없어요');
          if (!checkOnly) put('$_mathDocs/${route.unitId}.md', text);
          mathRouted = true;
        } on FormatException catch (e) {
          stdout.writeln('  $name:0: 오류 · 수학 원고 오류: ${e.message}');
          errors++;
        }
      case ConceptSubject.science:
        stdout.writeln('  $name: 미지원 · 과학 원고 변환은 아직 없어요(건너뜀).');
        unsupported++;
      case ConceptSubject.unknown:
        stdout.writeln('  $name:${route.headerLine}: 오류 · 교과를 알 수 없어요. 머리말에 「@교과 통합사회2」 처럼 적어 주세요.');
        errors++;
    }
  }

  // ② 사회 원고 전체 → 앱 원고
  stdout.writeln('[2] 사회 원고 검사 ($_socialDocs)');
  final dir = Directory(_socialDocs);
  final files = dir.existsSync()
      ? (dir.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.txt')).toList()
        ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];
  final sources = <String, String>{};
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final r = check(readText(f));
    report(name, r);
    if (!r.ok) continue;
    if (sources.containsKey(r.unitId)) {
      stdout.writeln('  $name:0: 오류 · 단원 ${r.unitId} 원고가 두 개예요.');
      errors++;
      continue;
    }
    if (name != '${r.unitId}.txt') {
      stdout.writeln('  $name:0: 경고 · 파일 이름을 ${r.unitId}.txt 로 맞추면 찾기 쉬워요.');
      warnings++;
    }
    sources[r.unitId] = r.converted;
    stdout.writeln('  검증 OK: $name → ${r.unitId} (페이지 ${r.steps}장, 물음 ${r.prompts}개, 그림·표·그래프 ${r.figures}개)');
  }

  if (errors == 0 && !checkOnly) {
    final b = StringBuffer()
      ..writeln('// GENERATED by tool/sync_concepts.dart — 직접 고치지 말고 $_socialDocs/*.txt 를 고친 뒤 다시 돌리세요.')
      ..writeln('// 표·그래프·사진 블록은 이미 「그림:」 줄로 바뀌어 있어요.')
      ..writeln('// ignore_for_file: lines_longer_than_80_chars')
      ..writeln()
      ..writeln('/// 단원 아이디 → 사회 대화형 개념 원고(ElemConceptMarkdown 형식).')
      ..writeln('const Map<String, String> socialConceptSources = <String, String>{');
    for (final e in sources.entries) {
      b.writeln("  '${e.key}': r'''");
      b.write(e.value.endsWith('\n') ? e.value : '${e.value}\n');
      b.writeln("''',");
    }
    b.writeln('};');
    stdout.writeln('[3] 앱 원고 쓰기');
    put(_outFile, b.toString());
  } else if (errors > 0) {
    stdout.writeln('[3] 오류가 있어 아무 파일도 쓰지 않았어요.');
  }

  if (mathRouted && errors == 0 && !checkOnly) {
    stdout.writeln('[4] 수학 원고 동기화 (tool/sync_elem_concepts.dart)');
    final p = Process.runSync('dart', ['run', 'tool/sync_elem_concepts.dart'], runInShell: true);
    stdout.write(p.stdout);
    if (p.exitCode != 0) {
      stdout.write(p.stderr);
      errors++;
    }
  }

  stdout.writeln('요약: 오류 $errors · 경고 $warnings · 미지원 $unsupported · 사회 원고 ${sources.length}개 · ${sw.elapsedMilliseconds}ms');
  exit(errors > 0 ? 1 : 0);
}
