import 'dart:math';

class SocialOxQuestion {
  const SocialOxQuestion({
    required this.id,
    required this.clauses,
    required this.falseClauseIndex,
    required this.correction,
    required this.explanation,
    required this.origin,
  });

  final String id;
  final List<String> clauses;
  final int? falseClauseIndex;
  final String? correction;
  final String explanation;
  final String origin;

  bool get isTrue => falseClauseIndex == null;
  String get sentence => clauses.join(' ');
  String get correctedSentence => [
    for (var i = 0; i < clauses.length; i++)
      i == falseClauseIndex ? correction! : clauses[i],
  ].join(' ');

  bool grade({required bool saysTrue, int? clauseIndex}) =>
      saysTrue ? isTrue : !isTrue && clauseIndex == falseClauseIndex;
}

const socialOxSessionSizes = [10, 20, 30, 40, 50];
const socialOxPilotUnit = 'INT2-01';
const socialOxPilotAsset = 'assets/social/int2/INT2-01_ox.txt';
const socialOxAssetsByUnit = {
  'INT1-01': 'assets/social/int1/INT1-01_ox.txt',
  'INT1-02': 'assets/social/int1/INT1-02_ox.txt',
  'INT1-03': 'assets/social/int1/INT1-03_ox.txt',
  'INT1-04': 'assets/social/int1/INT1-04_ox.txt',
  'INT1-05': 'assets/social/int1/INT1-05_ox.txt',
  'INT1-06': 'assets/social/int1/INT1-06_ox.txt',
  'INT1-07': 'assets/social/int1/INT1-07_ox.txt',
  'INT1-08': 'assets/social/int1/INT1-08_ox.txt',
  'INT1-09': 'assets/social/int1/INT1-09_ox.txt',
  'INT1-10': 'assets/social/int1/INT1-10_ox.txt',
  'INT1-11': 'assets/social/int1/INT1-11_ox.txt',
  'INT1-12': 'assets/social/int1/INT1-12_ox.txt',
  'INT2-01': 'assets/social/int2/INT2-01_ox.txt',
  'INT2-02': 'assets/social/int2/INT2-02_ox.txt',
  'INT2-03': 'assets/social/int2/INT2-03_ox.txt',
  'INT2-04': 'assets/social/int2/INT2-04_ox.txt',
  'INT2-05': 'assets/social/int2/INT2-05_ox.txt',
  'INT2-06': 'assets/social/int2/INT2-06_ox.txt',
  'INT2-07': 'assets/social/int2/INT2-07_ox.txt',
  'INT2-08': 'assets/social/int2/INT2-08_ox.txt',
  'INT2-09': 'assets/social/int2/INT2-09_ox.txt',
  'INT2-10': 'assets/social/int2/INT2-10_ox.txt',
  'INT2-11': 'assets/social/int2/INT2-11_ox.txt',
  'INT2-12': 'assets/social/int2/INT2-12_ox.txt',
  'INT2-13': 'assets/social/int2/INT2-13_ox.txt',
  'INT2-14': 'assets/social/int2/INT2-14_ox.txt',
  'INT2-15': 'assets/social/int2/INT2-15_ox.txt',
  'INT2-16': 'assets/social/int2/INT2-16_ox.txt',
  'INT2-07B': 'assets/social/int2/INT2-07B_ox.txt',
};

class SocialOxBank {
  SocialOxBank._(this.unit, this.questions);

  final String unit;
  final List<SocialOxQuestion> questions;

  static SocialOxBank parse(String source) {
    var unit = '';
    final items = <SocialOxQuestion>[];
    final ids = <String>{};
    final statements = <String>{};
    final lines = source.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim().replaceFirst('\uFEFF', '');
      Never fail(String text) => throw FormatException('${i + 1}행: $text');
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('@단원 ')) {
        if (unit.isNotEmpty || items.isNotEmpty) fail('단원은 맨 위에 한 번 적어 주세요.');
        unit = line.substring(4).trim();
        if (!RegExp(r'^INT(?:1-\d{2}|2-(?:\d{2}|07B))$').hasMatch(unit))
          fail('단원 ID 형식이 맞지 않아요.');
        continue;
      }
      if (unit.isEmpty) fail('@단원 머리말이 필요해요.');
      final fields = line.split('|').map((s) => s.trim()).toList();
      if (fields.length != 7 || fields.any((s) => s.isEmpty))
        fail('문항 열 7개를 모두 입력해 주세요.');
      if (!RegExp(r'^\d{2,3}$').hasMatch(fields[0]) || !ids.add(fields[0]))
        fail('문항 번호가 잘못되었거나 겹쳐요.');
      if (fields[1] != 'O' && fields[1] != 'X') fail('정답은 O 또는 X만 가능해요.');
      final clauses = fields[2].split('/').map((s) => s.trim()).toList();
      if (clauses.length < 2 ||
          clauses.length > 5 ||
          clauses.any((s) => s.isEmpty))
        fail('구절은 2~5개로 나눠 주세요.');
      if (clauses.toSet().length != clauses.length) fail('같은 구절이 반복돼요.');
      if (!statements.add(clauses.join(' ').replaceAll(RegExp(r'\s+'), '')))
        fail('같은 문장이 겹쳐요.');
      int? index;
      String? correction;
      if (fields[1] == 'O') {
        if (fields[3] != '-' || fields[4] != '-') fail('O에는 고칠 구절을 넣지 않아요.');
      } else {
        final oneBased = int.tryParse(fields[3]);
        if (oneBased == null || oneBased < 1 || oneBased > clauses.length)
          fail('X의 구절 번호가 범위를 벗어났어요.');
        index = oneBased - 1;
        correction = fields[4];
        if (correction == '-' || correction == clauses[index])
          fail('X의 고쳐 쓸 문구가 필요해요.');
      }
      items.add(
        SocialOxQuestion(
          id: fields[0],
          clauses: List.unmodifiable(clauses),
          falseClauseIndex: index,
          correction: correction,
          explanation: fields[5],
          origin: fields[6],
        ),
      );
    }
    if (unit.isEmpty || items.isEmpty)
      throw const FormatException('단원과 문항이 필요해요.');
    return SocialOxBank._(unit, List.unmodifiable(items));
  }

  bool supports(int count) =>
      socialOxSessionSizes.contains(count) &&
      questions.where((q) => q.isTrue).length >= count ~/ 2 &&
      questions.where((q) => !q.isTrue).length >= count ~/ 2;

  List<SocialOxQuestion> sample(int count, {Random? random}) {
    if (!supports(count)) throw ArgumentError.value(count, 'count');
    final rng = random ?? Random();
    final yes = questions.where((q) => q.isTrue).toList()..shuffle(rng);
    final no = questions.where((q) => !q.isTrue).toList()..shuffle(rng);
    return [...yes.take(count ~/ 2), ...no.take(count ~/ 2)]..shuffle(rng);
  }
}
