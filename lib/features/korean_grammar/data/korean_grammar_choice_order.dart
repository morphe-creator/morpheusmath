import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 국어 문법 객관식 보기 섞기 규칙.
///
/// 연습·총괄평가·암기 퀴즈는 풀 때마다 보기 자리를 새로 섞는다(채점은 섞인 사본의
/// [SciencePredictItem.correctIndex]로 한다). 다만 보기 순서 자체가 뜻을 갖는
/// 문항은 [SciencePredictItem.keepChoiceOrder]를 켜서 원고 순서 그대로 둔다.
class KoreanGrammarChoiceOrder {
  KoreanGrammarChoiceOrder._();

  /// 규칙으로 잡히지 않지만 순서를 지켜야 하는 문항 id(수동 예외).
  static const keepOrderIds = <String>{};

  /// 〈보기〉의 항목 표지: 「ㄱ. 」 꼴 자모 또는 ㉠~㉭.
  static final _jamoLabel = RegExp(r'([ㄱ-ㅎ])\.\s');
  static final _circledLabel = RegExp(r'[㉠-㉭]');

  /// 마지막 칸에만 두는 「없음/모두 맞음/셋 모두 ~이다」류.
  static final _lastMeta = RegExp(
    r'^(정답\s*없음|해당\s*없음|없음|없다|모두\s*(맞음|옳음|틀림)|'
    r'(둘|셋|넷|다섯)\s*모두\s*[가-힣]{0,6}(이다|같다))\.?$',
  );

  /// 보기 번호를 가리키는 말(①, 3번, 보기 2 …). 섞으면 틀어진다.
  static final choiceNumberRef = RegExp(
    r'[①②③④⑤⑥⑦⑧⑨⑩]|(?<![0-9])[1-9]\s*번(?!째)|(보기|선지)\s*[1-9]',
  );

  static final _number = RegExp(r'^\s*(\d+)\s*[가-힣]{0,2}\s*$');

  /// 순서를 지켜야 하는 이유. 섞어도 되면 null.
  static String? lockReason(String id, String question, List<String> choices) {
    if (keepOrderIds.contains(id)) return '수동 예외';
    if (choices.length < 2) return '보기 하나';
    if (choices.any(choiceNumberRef.hasMatch)) return '보기 번호 참조';
    final labels = <String>{
      for (final m in _jamoLabel.allMatches(question)) m.group(1)!,
      for (final m in _circledLabel.allMatches(question)) m.group(0)!,
    };
    if (labels.length >= 2) {
      final one = '[${labels.join()}]';
      final combo = RegExp('^$one(\\s*(,|·|및|과|와)\\s*$one)*\$');
      final hits = choices.where((c) => combo.hasMatch(c.trim())).length;
      if (hits >= 3 && hits >= choices.length - 1) return '〈보기〉 조합형';
    }
    if (_lastMeta.hasMatch(choices.last.trim())) return '마지막 칸 메타 보기';
    final numbers = [
      for (final c in choices)
        int.tryParse(_number.firstMatch(c)?.group(1) ?? ''),
    ];
    if (numbers.every((n) => n != null)) {
      var up = true;
      var down = true;
      for (var i = 1; i < numbers.length; i++) {
        if (numbers[i]! <= numbers[i - 1]!) up = false;
        if (numbers[i]! >= numbers[i - 1]!) down = false;
      }
      if (up || down) return '차례대로 놓인 수';
    }
    return null;
  }

  /// 규칙을 적용해 [SciencePredictItem.keepChoiceOrder]를 채운 사본.
  static SciencePredictItem apply(SciencePredictItem item) {
    final lock =
        item.keepChoiceOrder ||
        lockReason(item.id, item.question, item.choices) != null;
    if (lock == item.keepChoiceOrder) return item;
    return SciencePredictItem(
      id: item.id,
      question: item.question,
      choices: item.choices,
      correctIndex: item.correctIndex,
      why: item.why,
      whyPoints: item.whyPoints,
      imageAsset: item.imageAsset,
      sceneAsset: item.sceneAsset,
      tables: item.tables,
      wrongReasons: item.wrongReasons,
      keepChoiceOrder: lock,
    );
  }
}
