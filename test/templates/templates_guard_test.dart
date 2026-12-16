// 템플릿 규칙 가드(T-224). 새 단원이 규칙을 어기면 실패한다. 기존 파일은 guard_allowlist.txt 로 동결.
//
//  1. 단원별 Random 생성기 신설 금지: lib/ 안에서 `Random(` · `Random.secure` 를 새로 쓰는 파일.
//     → 문제은행 + 변형 규칙(VariantRule)으로 쓴다. 옛 생성기는 동결(목록에 있는 것만 허용).
//  2. 단원 파일(…/units/, …_units/)이 lib/templates/ 밖의 화면(presentation/ · template/)을 import.
//  3. lib/templates/README.md 의 「템플릿 목록」에 없는 템플릿 폴더 · import, 목록의 테스트 파일이 없음.
//
// 목록에서 파일이 사라지면(규칙을 지키게 고쳤으면) 목록 줄도 지워 주세요 — 남은 줄은 실패하지 않습니다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/response/response_spec.dart';

final _random = RegExp(r'\bRandom\s*(\(|\.secure)');
final _import = RegExp(r"^import\s+'([^']+)'", multiLine: true);
final _screen = RegExp(r'(^|/)(presentation|template)/');
final _unitSeg = RegExp(r'^(units|\w+_units)$');
final _registryRow = RegExp(r'^\|\s*`([a-z0-9_]+)/`.*$', multiLine: true);
final _templatesImport = RegExp(r"package:morpheusmath/templates/([a-z0-9_]+)/");

String _rel(FileSystemEntity f) => f.path.replaceAll(r'\', '/').replaceFirst(RegExp(r'^\./'), '');

List<File> _dart(String root) => Directory(root)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .toList();

Set<String> _allow(String kind) => File('test/templates/guard_allowlist.txt')
    .readAsLinesSync()
    .where((l) => l.startsWith('$kind '))
    .map((l) => l.substring(kind.length + 1).trim())
    .toSet();

bool _isUnitFile(String rel) => rel.startsWith('lib/features/') && rel.split('/').any(_unitSeg.hasMatch);

void main() {
  final libFiles = _dart('lib');

  test('1. Random 생성기 새로 만들지 않기(문제은행 + VariantRule)', () {
    final allow = _allow('random');
    final bad = [
      for (final f in libFiles)
        if (_random.hasMatch(f.readAsStringSync()) && !allow.contains(_rel(f))) _rel(f),
    ];
    expect(bad, isEmpty,
        reason: '새 파일에서 Random 을 쓰지 마세요. lib/templates/README.md 「문제 만들기」(문제은행 + 변형 규칙)를 보세요:\n${bad.join('\n')}');
  });

  test('2. 새 단원은 lib/templates/ 의 템플릿만 쓴다', () {
    final allow = _allow('unit-import');
    final bad = <String>[];
    for (final f in libFiles) {
      final rel = _rel(f);
      if (!_isUnitFile(rel) || allow.contains(rel)) continue;
      for (final m in _import.allMatches(f.readAsStringSync())) {
        final uri = m.group(1)!;
        if (uri.startsWith('package:morpheusmath/templates/')) continue;
        if (_screen.hasMatch(uri)) bad.add('$rel → $uri');
      }
    }
    expect(bad, isEmpty, reason: '단원 파일은 lib/templates/ 템플릿에 데이터만 채웁니다. 맞는 템플릿이 없으면 README 절차대로 먼저 제안하세요:\n${bad.join('\n')}');
  });

  test('3. README 템플릿 목록: 폴더 · import · 테스트가 모두 등록돼 있다', () {
    final readme = File('lib/templates/README.md').readAsStringSync();
    final rows = {for (final m in _registryRow.allMatches(readme)) m.group(1)!: m.group(0)!};
    expect(rows, isNotEmpty);
    final dirs = Directory('lib/templates').listSync().whereType<Directory>().map((d) => _rel(d).split('/').last);
    for (final d in dirs) {
      expect(rows.containsKey(d), isTrue, reason: 'lib/templates/$d/ 가 README 「템플릿 목록」에 없어요');
    }
    for (final e in rows.entries) {
      expect(Directory('lib/templates/${e.key}').existsSync(), isTrue, reason: 'README 에만 있는 템플릿: ${e.key}');
      final tests = RegExp(r'`(test/[^`]+\.dart)`').allMatches(e.value).map((m) => m.group(1)!).toList();
      expect(tests, isNotEmpty, reason: '${e.key}: README 줄에 테스트 파일을 적어 주세요');
      for (final t in tests) {
        expect(File(t).existsSync(), isTrue, reason: '${e.key}: 테스트 파일 없음 $t');
      }
    }
    for (final f in [...libFiles, ..._dart('test')]) {
      for (final m in _templatesImport.allMatches(f.readAsStringSync())) {
        expect(rows.containsKey(m.group(1)), isTrue, reason: '${_rel(f)}: README 에 없는 템플릿 ${m.group(1)}');
      }
    }
  });

  test('4. README 「대응 방식」 표가 모듈의 대응 방식 이름과 같다', () {
    final readme = File('lib/templates/README.md').readAsStringSync();
    for (final mode in ResponseSpec.modes) {
      expect(readme.contains('| `$mode` |'), isTrue, reason: 'README 대응 방식 표에 $mode 가 없어요');
    }
  });
}
