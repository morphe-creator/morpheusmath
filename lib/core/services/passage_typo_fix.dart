/// 지문 추출 때 AI가 고친 「명백한 오타」 기록과 검증.
///
/// 규칙(사용자 결정): 철자·수일치처럼 명백한 오타만 고친다. 문체·의미는 바꾸지 않는다.
/// 애매하면 그대로 둔다. 고친 내용은 원래→수정 형태로 기록해 사용자가 볼 수 있게 한다.
class PassageTypoFix {
  const PassageTypoFix({
    required this.original,
    required this.fixed,
    this.reason = '',
  });

  final String original;
  final String fixed;
  final String reason;

  Map<String, String> toJson() => {
        'original': original,
        'fixed': fixed,
        'reason': reason,
      };

  static PassageTypoFix? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final o = (raw['original'] ?? '').toString().trim();
    final f = (raw['fixed'] ?? '').toString().trim();
    if (o.isEmpty || f.isEmpty) return null;
    return PassageTypoFix(
      original: o,
      fixed: f,
      reason: (raw['reason'] ?? '').toString().trim(),
    );
  }

  @override
  String toString() => '$original → $fixed';
}

class PassageTypoFixUtils {
  PassageTypoFixUtils._();

  /// 한 번에 적용할 최대 교정 수 (많으면 오교정 가능성이 커서 의심).
  static const maxFixes = 6;

  static int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0);
      cur[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final v = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost].reduce((x, y) => x < y ? x : y);
        cur[j] = v;
      }
      prev = cur;
    }
    return prev[b.length];
  }

  static int _words(String s) =>
      s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  /// 「명백한 오타」로 볼 수 있는 작은 수정인가?
  /// 글자 수정 거리가 작고(단어 8자 이하 2, 그 이상 3, 구는 최대 3), 단어 수가 같으며, 숫자·대소문자 구조가 같다.
  static bool isSmallEdit(String original, String fixed) {
    final o = original.trim();
    final f = fixed.trim();
    if (o.isEmpty || f.isEmpty || o == f) return false;
    if (RegExp(r'\d').hasMatch(o) || RegExp(r'\d').hasMatch(f)) return false;
    if (_words(o) != _words(f) || _words(o) > 4) return false;
    final d = levenshtein(o.toLowerCase(), f.toLowerCase());
    final limit = o.length <= 8 ? 2 : 3;
    if (d == 0 || d > limit) return false;
    // 단어 하나가 통째로 다른 단어로 바뀌는 수정(의미 변경 위험)은 제외:
    // 같은 위치의 단어끼리 앞 3글자 이상을 공유해야 한다.
    final ow = o.toLowerCase().split(RegExp(r'\s+'));
    final fw = f.toLowerCase().split(RegExp(r'\s+'));
    var changed = 0;
    for (var i = 0; i < ow.length; i++) {
      if (ow[i] == fw[i]) continue;
      changed++;
      final a = ow[i].replaceAll(RegExp(r'[^a-z]'), '');
      final b = fw[i].replaceAll(RegExp(r'[^a-z]'), '');
      var common = 0;
      while (common < a.length && common < b.length && a[common] == b[common]) {
        common++;
      }
      if (common < 3 && a.length > 3 && b.length > 3) return false;
    }
    return changed >= 1 && changed <= 2;
  }

  /// AI가 돌려준 typo_fixes를 검증하고, 본문에 아직 안 고쳐졌으면 앱이 직접 고친다.
  /// 반환: (최종 본문, 실제 기록할 교정 목록). 애매한 항목(확신 낮음, 큰 수정, 여러 곳 일치)은 버린다.
  static (String, List<PassageTypoFix>) apply(String passage, dynamic rawFixes) {
    if (rawFixes is! List) return (passage, const []);
    var text = passage;
    final applied = <PassageTypoFix>[];
    for (final raw in rawFixes) {
      if (applied.length >= maxFixes) break;
      final fix = PassageTypoFix.fromJson(raw);
      if (fix == null) continue;
      if (raw is Map) {
        final conf = (raw['confidence'] ?? 'high').toString().toLowerCase();
        if (conf != 'high') continue;
      }
      if (!isSmallEdit(fix.original, fix.fixed)) continue;
      final hasFixed = _countWhole(text, fix.fixed) > 0;
      final origCount = _countWhole(text, fix.original);
      if (origCount == 0 && hasFixed) {
        applied.add(fix); // AI가 본문을 이미 고쳐서 보냈다.
        continue;
      }
      if (origCount == 1) {
        text = text.replaceFirst(
          RegExp(r'(?<![A-Za-z])' + RegExp.escape(fix.original) + r'(?![A-Za-z])'),
          fix.fixed,
        );
        applied.add(fix);
      }
      // origCount > 1 이거나 둘 다 없으면 그대로 둔다 (애매함).
    }
    return (text, applied);
  }

  static int _countWhole(String text, String needle) {
    if (needle.trim().isEmpty) return 0;
    return RegExp(r'(?<![A-Za-z])' + RegExp.escape(needle) + r'(?![A-Za-z])')
        .allMatches(text)
        .length;
  }

  /// 화면·로그에 보여줄 한 줄 요약.
  static String summary(List<PassageTypoFix> fixes) {
    if (fixes.isEmpty) return '';
    return fixes.map((f) => '"${f.original}" → "${f.fixed}"').join(', ');
  }
}