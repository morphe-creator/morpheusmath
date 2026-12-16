/// docs/elementary_concepts/*.md 를 자산과 생성 소스에 반영한다.
///
/// 사용: 프로젝트 루트에서
///   dart run tool/sync_elem_concepts.dart
library;

import 'dart:io';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass_txt.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';

/// 원고를 앱과 같은 파서로 읽어 검사한다. 형식 이름·필수 줄·그림 아이디 오류를 알려 준다.
/// 오류가 하나라도 있으면 아무 파일도 쓰지 않고 끝낸다.
bool _validate(List<File> files) {
  var ok = true;
  for (final file in files) {
    final name = file.uri.pathSegments.last;
    try {
      final lessons = ElemConceptMarkdown.parseDocument(file.readAsStringSync());
      final counts = <String, int>{};
      var steps = 0;
      for (final lesson in lessons) {
        for (final step in lesson.plan?.steps ?? const []) {
          steps += 1;
          counts[step.type] = (counts[step.type] ?? 0) + 1;
        }
      }
      final kinds = counts.entries.map((e) => '${e.key} ${e.value}').join(', ');
      final supp = lessons.fold<int>(0, (n, l) => n + (l.plan?.supplements.length ?? 0));
      // 트리 끝 `## 마지막 정리`(공용 concept_recap) 검사.
      for (final lesson in lessons) {
        final recap = lesson.recapLines;
        if (recap == null) continue;
        final parsed = parseConceptRecap(recap, firstLineNo: lesson.recapStartLine);
        for (final issue in parsed.issues) {
          ok = false;
          stderr.writeln('오류: $name (${lesson.treeId} 마지막 정리) → $issue');
        }
      }
        stdout.writeln('검증 OK: $name (트리 ${lessons.length}개${steps > 0 ? ', 페이지 $steps장: $kinds' : ', 예전 두 단 형식'}${supp > 0 ? ', 보충 $supp장' : ''})');
    } on FormatException catch (e) {
      ok = false;
      stderr.writeln('오류: $name → ${e.message}');
    }
  }
  if (!ok) {
    stderr.writeln('쓸 수 있는 페이지 형식: ${ElemPageTypes.help}');
    stderr.writeln('형식 사용법: lib/features/math_training/elementary/presentation/page_templates/README.md');
  }
  return ok;
}

/// `*.guide.txt`(유형별 풀이 학습)를 앱과 같은 로더로 검사한다.
bool _validateGuides(List<File> files) {
  var ok = true;
  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final parsed = parseElemTwoPassTxt(file.readAsStringSync());
    if (parsed.ok) {
      stdout.writeln('검증 OK: $name (풀이 학습 유형 ${parsed.guides.length}개)');
    } else {
      ok = false;
      for (final issue in parsed.issues) {
        stderr.writeln('오류: $name → $issue');
      }
    }
  }
  return ok;
}

void main() {
  final root = Directory.current;
  final docs = Directory('${root.path}/docs/elementary_concepts');
  if (!docs.existsSync()) {
    stderr.writeln('폴더가 없습니다: ${docs.path}');
    exit(1);
  }

  final files = docs
      .listSync()
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.md') && !f.path.toLowerCase().endsWith('readme.md'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  if (files.isEmpty) {
    stderr.writeln('반영할 원고가 없습니다. drafts/ 는 앱에 넣지 않습니다.');
    exit(1);
  }

  final guideFiles = docs
      .listSync()
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.guide.txt'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  if (!_validate(files) || !_validateGuides(guideFiles)) {
    stderr.writeln('원고에 오류가 있어 반영하지 않았습니다. 위 오류를 고친 뒤 다시 실행하세요.');
    exit(1);
  }

  final assets = Directory('${root.path}/assets/elementary_concepts');
  assets.createSync(recursive: true);

  final map = StringBuffer()
    ..writeln('/// 초등 개념 원고 원문. `dart run tool/sync_elem_concepts.dart` 로 다시 만든다.')
    ..writeln('/// 손으로 고치지 말고 docs/elementary_concepts/ 를 고친 뒤 스크립트를 실행하세요.')
    ..writeln('library;')
    ..writeln()
    ..writeln('const Map<String, String> elemConceptSources = <String, String>{');

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final id = name.replaceAll(RegExp(r'\.md$', caseSensitive: false), '');
    var body = file.readAsStringSync();
    if (body.contains("'''")) {
      stderr.writeln('$name: 원고에 따옴표 세 개(\'\'\')가 있으면 생성할 수 없습니다.');
      exit(1);
    }
    if (!body.endsWith('\n')) body = '$body\n';
    File('${assets.path}/$name').writeAsStringSync(body);
    map.writeln("  '$id': r'''$body''',");
    stdout.writeln('반영: $name');
  }

  map.writeln('};');

  final generated = File('${root.path}/lib/features/math_training/elementary/data/elem_concept_sources.g.dart');
  generated.parent.createSync(recursive: true);
  generated.writeAsStringSync(map.toString());
  stdout.writeln('생성: ${generated.path}');

  // 유형별 풀이 학습 원문(`*.guide.txt`) → 생성 소스. 키는 파일 이름에서 `.guide.txt` 를 뗀 것.
  final guides = StringBuffer()
    ..writeln('/// 유형별 풀이 학습 원문(docs/elementary_concepts/*.guide.txt). `dart run tool/sync_elem_concepts.dart` 로 다시 만든다.')
    ..writeln('/// 손으로 고치지 말고 원고를 고친 뒤 스크립트를 실행하세요.')
    ..writeln('library;')
    ..writeln()
    ..writeln('const Map<String, String> elemTwoPassGuideSources = <String, String>{');
  for (final file in guideFiles) {
    final name = file.uri.pathSegments.last;
    final id = name.substring(0, name.length - '.guide.txt'.length);
    var body = file.readAsStringSync();
    if (body.contains("'''")) {
      stderr.writeln('$name: 원고에 따옴표 세 개가 있으면 생성할 수 없습니다.');
      exit(1);
    }
    if (!body.endsWith('\n')) body = '$body\n';
    guides.writeln("  '$id': r'''$body''',");
    stdout.writeln('반영: $name');
  }
  guides.writeln('};');
  final guideOut = File('${root.path}/lib/features/math_training/elementary/data/elem_two_pass_guides.g.dart');
  guideOut.writeAsStringSync(guides.toString());
  stdout.writeln('생성: ${guideOut.path}');
  stdout.writeln('끝. 원고만 바꾼 경우에는 analyze·테스트 없이 앱에서 바로 확인하면 됩니다.');
}
