import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_survey.dart';

@immutable
class CounselLetterRequest {
  const CounselLetterRequest({
    required this.characterId,
    required this.path,
    required this.detail,
  });

  final CounselCharacterId characterId;
  final List<CounselSurveyChoice> path;
  final String detail;

  String get pathLine => path.map((c) => c.label).join(' · ');
}

@immutable
class CounselLetter {
  const CounselLetter({
    required this.body,
    required this.pathLine,
    required this.detail,
  });

  final String body;
  final String pathLine;
  final String detail;
}

abstract final class CounselLetterBounds {
  static const minChars = 200;
  static const maxChars = 500;

  static int count(String text) => text.trim().length;

  static bool inRange(String text) {
    final n = count(text);
    return n >= minChars && n <= maxChars;
  }
}
