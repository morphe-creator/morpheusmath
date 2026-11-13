class ScienceStatement {
  const ScienceStatement({
    required this.id,
    required this.topicId,
    required this.text,
    required this.isTrue,
    required this.correction,
    required this.reason,
    required this.difficulty,
    this.figureId,
    this.problemTypeId,
  });

  final String id;
  final String topicId;
  final String? figureId;
  final String? problemTypeId;
  final String text;
  final bool isTrue;
  final String correction;
  final String reason;
  final String difficulty;
}
