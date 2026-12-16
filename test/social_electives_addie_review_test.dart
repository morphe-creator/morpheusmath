import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final root = Directory('docs/social_electives_addie_review_20261212');
  final pattern = RegExp(r'^(ECO|EAH|SAC|WHI)-[0-9]{2}$');
  for (final (code, units, total, checks) in [
    ('ECO', 12, 748, 54), ('EAH', 12, 748, 48),
    ('SAC', 15, 941, 77), ('WHI', 13, 810, 52),
  ]) {
    test('$code: full revised manuscript and practice bank', () {
      var questions = 0;
      var prompts = 0;
      var uniqueLongest = 0;
      final positions = [0, 0, 0];
      final issues = <String>[];
      for (var i = 1; i <= units; i++) {
        final id = '$code-${i.toString().padLeft(2, '0')}';
        final prefix = '${root.path}/$code/$id';
        final txt = File('$prefix.txt').readAsStringSync();
        final revised = convertSocialConceptTxt(txt);
        if (!revised.ok || revised.warningCount != 0) {
          issues.add('$id: ${revised.issues}');
        }
        expect(revised.unitId, id);
        prompts += revised.prompts;
        final bank = parsePracticeTxt(File('$prefix.practice.txt').readAsStringSync(),
            expectedUnit: id, unitPattern: pattern);
        questions += bank.questions.length + bank.statements.length;
        final bits = txt.split(RegExp(r'^보기: ', multiLine: true)).skip(1);
        for (final bit in bits) {
          final lines = bit.split('\n');
          final options = lines.first.split(' | ');
          final right = lines.firstWhere((x) => x.startsWith('정답: ')).substring(4);
          final index = options.indexOf(right);
          expect(index, greaterThanOrEqualTo(0), reason: id);
          positions[index]++;
          if (options.where((x) => x.length >= right.length).length == 1) {
            uniqueLongest++;
          }
          for (final option in options) {
            expect(lines.where((x) => x.startsWith('반응 $option: ')).length, 1,
                reason: id);
          }
        }
        if (code == 'ECO' && i >= 5) {
          expect(RegExp(r'^학생: ', multiLine: true).allMatches(txt).length, 2, reason: id);
        }
        if (code == 'WHI') {
          expect(RegExp(r'^호롱: .{151,}$', multiLine: true).hasMatch(txt), false, reason: id);
        }
      }
      expect(issues, isEmpty);
      expect(prompts, checks);
      expect(questions, total);
      expect(uniqueLongest / checks, lessThanOrEqualTo(.20));
      if (code == 'ECO') expect(positions, [19, 18, 17]);
    });
  }
  test('통합사회 자유선택은 채점용 정답 없이 반응을 가진다', () {
    final txt = File('docs/social_concepts/INT2-07.txt');
    expect(txt.existsSync(), isTrue);
    final raw = txt.readAsStringSync();
    expect(raw, contains('정답: 자유선택'));
    final result = convertSocialConceptTxt(raw);
    expect(result.issues.where((x) => x.error), isEmpty);
    expect(result.converted, contains('자유선택'));
  });
}
