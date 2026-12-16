/// Independent course metadata for the shared Informatics lesson and quiz UI.
enum InformaticsCourse {
  information('정보', '고1', 'INF', 'informatics', 'docs/informatics_pilot/'),
  aiBasics(
    '인공지능 기초',
    '고등',
    'AIB22',
    'ai-basics-2022',
    'docs/ai_basics_2022_pilot/',
  );

  const InformaticsCourse(
    this.label,
    this.gradeLabel,
    this.unitPrefix,
    this.worksheetId,
    this.assetRoot,
  );

  final String label;
  final String gradeLabel;
  final String unitPrefix;
  final String worksheetId;
  final String assetRoot;

  String get heading => this == information ? '$gradeLabel $label' : label;

  RegExp get unitPattern => RegExp('^${RegExp.escape(unitPrefix)}-\\d{2}\$');

  int unitNumber(String unitId) {
    if (!unitPattern.hasMatch(unitId)) {
      throw ArgumentError.value(
        unitId,
        'unitId',
        'Invalid identifier for $label',
      );
    }
    return int.parse(unitId.substring(unitPrefix.length + 1));
  }
}
