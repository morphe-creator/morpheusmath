import 'dart:math';

import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';

/// 3단변화 혼동형 오답 생성기 + 고빈도 오형태 DB.
///
/// 예: cut → cutted, go → goed / wented, buy → buyed
class VerbConjugationConfusable {
  VerbConjugationConfusable._();

  /// 수동 큐레이션: base → 흔한 오형태들 (과거·분사 혼동)
  static const Map<String, List<String>> knownMistakes = {
    'cut': ['cutted', 'cuten', 'cuttinged'],
    'put': ['putted', 'puten', 'puttinged'],
    'hit': ['hitted', 'hitten', 'hiting'],
    'set': ['setted', 'seten'],
    'let': ['letted', 'leten'],
    'shut': ['shutted', 'shutten'],
    'hurt': ['hurted', 'hurten'],
    'cost': ['costed', 'costen'],
    'quit': ['quitted', 'quiten'],
    'spread': ['spreaded', 'spred'],
    'go': ['goed', 'wented', 'goned', 'wentten'],
    'do': ['doed', 'doen', 'dided'],
    'see': ['seed', 'sawed', 'seened', 'sawen'],
    'come': ['comed', 'cameed', 'comen'],
    'become': ['becomed', 'becameed'],
    'run': ['runned', 'raned', 'runen'],
    'begin': ['beginned', 'begined', 'beguned'],
    'drink': ['drinked', 'drinkt', 'dranken'],
    'sing': ['singed', 'sanged', 'sungen'],
    'swim': ['swimmed', 'swimed', 'swamen'],
    'ring': ['ringed', 'ranged'],
    'write': ['writed', 'wroteen', 'writen'],
    'ride': ['rided', 'rodeen', 'riden'],
    'drive': ['drived', 'droven'],
    'rise': ['rised', 'risened'],
    'give': ['gived', 'gaven', 'givened'],
    'take': ['taked', 'tooken', 'takened'],
    'make': ['maked', 'maken'],
    'break': ['breaked', 'brokened', 'brokeen'],
    'speak': ['speaked', 'spokened'],
    'choose': ['choosed', 'chosed', 'chosened'],
    'freeze': ['freezed', 'frozeen'],
    'steal': ['stealed', 'stolened'],
    'wear': ['weared', 'worned', 'woren'],
    'tear': ['teared', 'torned'],
    'swear': ['sweared', 'sworned'],
    'bear': ['beared', 'borned'],
    'buy': ['buyed', 'boughten', 'boughted'],
    'bring': ['bringed', 'broughten'],
    'think': ['thinked', 'thoughten'],
    'catch': ['catched', 'caughten'],
    'teach': ['teached', 'taughten'],
    'fight': ['fighted', 'foughten'],
    'seek': ['seeked', 'soughten'],
    'sell': ['selled', 'solden'],
    'tell': ['telled', 'tolden'],
    'stand': ['standed', 'stooden'],
    'understand': ['understanded', 'understooden'],
    'find': ['finded', 'founden'],
    'bind': ['binded', 'bounden'],
    'wind': ['winded', 'wounden'],
    'have': ['haved', 'haded'],
    'hear': ['heared', 'hearen'],
    'say': ['sayed', 'saided'],
    'pay': ['payed', 'paided'],
    'lay': ['layed', 'lained'],
    'lie': ['lieded', 'layed', 'lained'],
    'get': ['getted', 'gottened', 'gat'],
    'forget': ['forgetted', 'forgotted'],
    'sit': ['sitted', 'saten'],
    'win': ['winned', 'wan', 'wonen'],
    'dig': ['digged', 'dugen'],
    'stick': ['sticked', 'stucked'],
    'strike': ['striked', 'stroken'],
    'hide': ['hided', 'hodden'],
    'bite': ['bited', 'boten'],
    'eat': ['eated', 'aten'],
    'fall': ['falled', 'fellen'],
    'feel': ['feeled', 'felten'],
    'keep': ['keeped', 'kepten'],
    'sleep': ['sleeped', 'slepen'],
    'leave': ['leaved', 'leften'],
    'lose': ['losed', 'losten'],
    'meet': ['meeted', 'metten'],
    'send': ['sended', 'senten'],
    'spend': ['spended', 'spenten'],
    'build': ['builded', 'buildt'],
    'lend': ['lended', 'lenten'],
    'bend': ['bended', 'benten'],
    'read': ['readed', 'red'],
    'lead': ['leaded', 'ledden'],
    'feed': ['feeded', 'fedden'],
    'hold': ['holded', 'helden'],
    'know': ['knowed', 'knewen', 'knowned'],
    'grow': ['growed', 'grewen', 'growned'],
    'throw': ['throwed', 'threwen', 'throwned'],
    'blow': ['blowed', 'blewen', 'blowned'],
    'draw': ['drawed', 'drewen', 'drawned'],
    'fly': ['flyed', 'flewen', 'flowned'],
    'show': ['showeded', 'showned'],
    'be': ['beed', 'wased', 'beened', 'wered'],
  };

  /// 규칙 -ed 오적용 등 알고리즘 오형태
  static Set<String> algorithmicWrongs(String base) {
    final b = base.toLowerCase().trim();
    if (b.isEmpty) return {};
    final out = <String>{
      '${b}ed',
      '${b}d',
      '${b}t',
      '${b}en',
      '${b}n',
    };
    // e 제거 후 ed
    if (b.endsWith('e')) {
      out.add('${b.substring(0, b.length - 1)}ed');
      out.add('${b}n');
    }
    // y → ied 오용
    if (b.endsWith('y') && b.length > 1) {
      out.add('${b.substring(0, b.length - 1)}ied');
      out.add('${b}ed');
    }
    // 자음 중복 + ed (stop → stopped 패턴 오용)
    final last = b[b.length - 1];
    if (b.length >= 2 &&
        'bcdfghjklmnpqrstvwxyz'.contains(last) &&
        !'aeiou'.contains(last)) {
      out.add('$b$last' 'ed');
      out.add('$b$last' 'en');
    }
    // ing 오용
    out.add('${b}ing');
    if (b.endsWith('e')) {
      out.add('${b.substring(0, b.length - 1)}ing');
    }
    return out;
  }

  /// 한 엔트리에 대한 영어 오답 후보 (정답 제외)
  static List<String> englishDistractors(
    VerbConjugationEntry e, {
    required Random random,
    int max = 8,
    List<VerbConjugationEntry> peerPool = const [],
  }) {
    final correct = {e.base, e.past, e.pastParticiple, e.presentParticiple}
        .map((s) => s.toLowerCase())
        .toSet();
    final pool = <String>{};

    void add(String? s) {
      final t = (s ?? '').trim();
      if (t.isEmpty) return;
      if (correct.contains(t.toLowerCase())) return;
      // 공백 있는 깨진 키 정리
      final clean = t.replaceAll(' ', '');
      if (clean.isEmpty || correct.contains(clean.toLowerCase())) return;
      pool.add(clean);
    }

    for (final m in knownMistakes[e.base.toLowerCase()] ?? const []) {
      add(m);
    }
    for (final w in algorithmicWrongs(e.base)) {
      add(w);
    }
    // 과거/분사를 서로 바꿔 쓴 형태가 다를 때
    if (e.past.toLowerCase() != e.pastParticiple.toLowerCase()) {
      add('${e.past}en');
      add('${e.past}ed');
      add('${e.pastParticiple}ed');
    }
    // 동료 동사 형태 혼입
    final peers = List<VerbConjugationEntry>.from(peerPool)..shuffle(random);
    for (final p in peers.take(6)) {
      if (p.base == e.base) continue;
      add(p.past);
      add(p.pastParticiple);
      add(p.base);
    }

    final list = pool.toList()..shuffle(random);
    return list.take(max).toList();
  }

  /// 뜻(한글) 프롬프트 + 영어 3단 정답 + 혼동 오답으로 8지 구성
  static ({
    List<String> promptMeanings,
    List<String> correctForms,
    List<String> options,
  }) buildMeaningToFormsMc(
    VerbConjugationEntry e, {
    required Random random,
    List<VerbConjugationEntry> peerPool = const [],
  }) {
    final prompt = [e.baseKo, e.pastKo, e.ppKo];
    final correct = [e.base, e.past, e.pastParticiple];
    final opts = <String>{...correct};
    final distractors = englishDistractors(
      e,
      random: random,
      max: 12,
      peerPool: peerPool,
    );
    for (final d in distractors) {
      if (opts.length >= 8) break;
      opts.add(d);
    }
    // 부족하면 알고리즘 추가
    var guard = 0;
    while (opts.length < 8 && guard < 20) {
      guard++;
      final extra = algorithmicWrongs(e.base).toList()..shuffle(random);
      for (final x in extra) {
        if (opts.length >= 8) break;
        if (!correct.map((c) => c.toLowerCase()).contains(x.toLowerCase())) {
          opts.add(x);
        }
      }
      if (opts.length < 8) opts.add('form${opts.length}');
    }
    final options = opts.toList()..shuffle(random);
    return (
      promptMeanings: prompt,
      correctForms: correct,
      options: options.take(8).toList(),
    );
  }
}
