import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

/// 대결 답하기 방식. 방을 만들 때 방장이 고르고 방 문서(`answerMode`)로
/// 모든 참가자에게 같이 적용된다. 값이 없는 예전 방은 객관식이다.
enum DuelAnswerMode {
  /// 보기 네 개 중에서 고른다(기본).
  choice,

  /// 정답 낱말을 직접 쓴다. 국어 어휘·영어 단어 대결에서만 고를 수 있다.
  handwriting;

  String get wire => name;

  String get labelKo => switch (this) {
    DuelAnswerMode.choice => '객관식',
    DuelAnswerMode.handwriting => '필기 입력',
  };

  bool get isHandwriting => this == DuelAnswerMode.handwriting;

  /// 모르는 값이나 빈 값은 객관식으로 읽는다(예전 방과 호환).
  static DuelAnswerMode fromWire(String? raw) =>
      raw == DuelAnswerMode.handwriting.name
      ? DuelAnswerMode.handwriting
      : DuelAnswerMode.choice;

  /// 필기 입력을 고를 수 있는 과목.
  static bool supports(HomeworkSubject subject) =>
      subject == HomeworkSubject.koreanVocab || subject == HomeworkSubject.word;

  /// 과목이 필기 입력을 지원하지 않으면 객관식으로 되돌린다.
  static DuelAnswerMode effective(HomeworkSubject subject, DuelAnswerMode mode) =>
      supports(subject) ? mode : DuelAnswerMode.choice;
}

/// 필기 대결 채점·문항 거르기.
abstract final class DuelWrittenAnswer {
  static final _hangulOnly = RegExp(r'^[가-힣\s]+$');
  static final _englishOnly = RegExp(r"^[A-Za-z][A-Za-z'\- ]*$");

  /// 한 낱말로 쓰기 어려운 표기(여러 답·괄호·기호·숫자).
  static final _ambiguousMarks = RegExp(r'[/,;()\[\]{}·~…|0-9]');

  /// 비교용 정규화: 앞뒤 공백, 대소문자, 띄어쓰기·문장부호 차이를 무시한다.
  static String normalize(String raw) {
    final lower = raw.trim().toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final isLatin = rune >= 0x61 && rune <= 0x7A;
      final isDigit = rune >= 0x30 && rune <= 0x39;
      final isSyllable = rune >= 0xAC00 && rune <= 0xD7A3;
      final isJamo =
          (rune >= 0x1100 && rune <= 0x11FF) ||
          (rune >= 0x3130 && rune <= 0x318F);
      if (isLatin || isDigit || isSyllable || isJamo) {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// [input]이 [answers] 중 하나와 같으면 true.
  static bool accepts(String input, Iterable<String> answers) {
    final got = normalize(input);
    if (got.isEmpty) return false;
    for (final answer in answers) {
      if (normalize(answer) == got) return true;
    }
    return false;
  }

  /// 이 문항을 쓰기로 낼 때 맞다고 볼 답들. 첫 항목은 대표 정답이다.
  static List<String> answersOf(DuelQuestion q) {
    final out = <String>[];
    final seen = <String>{};
    void add(String raw) {
      final t = raw.trim();
      if (t.isEmpty) return;
      if (seen.add(normalize(t))) out.add(t);
    }

    add(q.answerLabel);
    if (!q.isBuild) {
      for (final alt in q.accepted) {
        add(alt);
      }
    }
    return out;
  }

  /// 필기로 낼 수 있는 문항인지: 객관식이고 대표 정답이 한 낱말(한글만
  /// 또는 영문자만)이며, 여러 답을 나열하거나 괄호·기호가 섞이지 않았다.
  static bool usable(DuelQuestion q, HomeworkSubject subject) {
    if (q.isBuild) return false;
    final answer = q.answerLabel.trim();
    if (answer.isEmpty || _ambiguousMarks.hasMatch(answer)) return false;
    final letters = normalize(answer);
    if (letters.isEmpty) return false;
    return switch (subject) {
      HomeworkSubject.koreanVocab =>
        _hangulOnly.hasMatch(answer) && letters.length <= 10,
      HomeworkSubject.word =>
        _englishOnly.hasMatch(answer) && letters.length <= 24,
      _ => false,
    };
  }

  /// 같은 발문(뜻)에 서로 다른 정답이 둘 이상 붙은 문항 id. 쓰기로는
  /// 어느 답을 원하는지 알 수 없으므로 필기 대결에서 뺀다.
  static Set<String> ambiguousIds(Iterable<DuelQuestion> pool) {
    final answersByPrompt = <String, Set<String>>{};
    final idsByPrompt = <String, List<String>>{};
    for (final q in pool) {
      final key = normalize('${q.prompt}|${q.sentence}');
      (answersByPrompt[key] ??= <String>{}).add(normalize(q.answerLabel));
      (idsByPrompt[key] ??= <String>[]).add(q.id);
    }
    final out = <String>{};
    answersByPrompt.forEach((key, answers) {
      if (answers.length > 1) out.addAll(idsByPrompt[key]!);
    });
    return out;
  }

  /// 쓰기 도움말: 한글은 초성, 영어는 첫 글자와 글자 수.
  static String hintOf(String answer, HomeworkSubject subject) {
    final t = answer.trim();
    if (t.isEmpty) return '';
    if (subject == HomeworkSubject.word) {
      final letters = normalize(t);
      if (letters.isEmpty) return '';
      return '${letters[0]}${' _' * (letters.length - 1)}  (${letters.length}글자)';
    }
    const initials = [
      'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ', //
      'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
    ];
    final buffer = StringBuffer();
    for (final rune in t.runes) {
      if (rune >= 0xAC00 && rune <= 0xD7A3) {
        if (buffer.isNotEmpty) buffer.write(' ');
        buffer.write(initials[(rune - 0xAC00) ~/ 588]);
      }
    }
    return buffer.toString();
  }
}
