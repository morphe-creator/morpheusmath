/// 개념 DualPane 오른쪽(설명) 정리.
/// 기본([tidyRight])은 말투를 바꾸지 않고 표지·빈 줄만 걷어 낸다(비격식 대화체 유지).
/// [polishRight]는 명시적으로 켰을 때만 쓰는 습니다체 변환이다.
/// 왼쪽 요점은 건드리지 않는다.
class KindExplanationStyle {
  KindExplanationStyle._();

  /// 말투는 그대로 두고 대화 표지·군더더기 줄만 정리한다.
  /// 변환기에 기대던 메모체 조각은 반말로 마무리한다.
  static String tidyRight(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return s;

    s = s.replaceAll('쉬운 말 한 줄:', '');
    s = s.replaceAll('쉬운 말:', '');
    s = s.replaceAll('정의 재확인.', '');
    s = s.replaceAll('정의.', '');
    s = s.replaceAll('유도.', '');
    s = s.replaceAll('대화. ', '');
    s = s.replaceAll(RegExp(r'^같이\.\s*', multiLine: true), '');
    s = s.replaceAll(RegExp(r'^같이\s*$', multiLine: true), '');

    s = s.replaceAll('쓰지 않기.', '쓰지 않아.');
    s = s.replaceAll('아님.', '아니야.');
    s = s.replaceAll('안 됨.', '안 돼.');
    s = s.replaceAll('「문제 시작」으로 연습.', '「문제 시작」으로 연습하자.');

    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }

  /// (옵트인) 해라체·청유형 종결을 습니다체로. 이미 습니다/입니다면 그대로 둔다.
  static String polishRight(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return s;

    s = s.replaceAll('쉬운 말 한 줄:', '');
    s = s.replaceAll('쉬운 말:', '');
    s = s.replaceAll('정의 재확인.', '');
    s = s.replaceAll('정의.', '');
    s = s.replaceAll('유도.', '');
    s = s.replaceAll('대화. ', '');
    s = s.replaceAll('같이 풀어 보자.', '같이 풀어 봅시다.');
    s = s.replaceAll('같이 풀어 보자', '같이 풀어 봅시다');
    s = s.replaceAll('기억해 두자.', '기억해 둡시다.');
    s = s.replaceAll('기억해 두자', '기억해 둡시다');
    s = s.replaceAll(RegExp(r'^같이\.\s*', multiLine: true), '');
    s = s.replaceAll(RegExp(r'^같이\s*$', multiLine: true), '');

    const pairs = <(String, String)>[
      ('아니다', '아닙니다'),
      ('빠뜨리지 않는다', '빠뜨리지 않습니다'),
      ('나누어 없앤다', '나누어 없앱니다'),
      ('않는다', '않습니다'),
      ('안 된다', '안 됩니다'),
      ('하면 된다', '하면 됩니다'),
      ('해야 한다', '해야 합니다'),
      ('라 한다', '라 합니다'),
      ('라고 한다', '라고 합니다'),
      ('판단한다', '판단합니다'),
      ('계산한다', '계산합니다'),
      ('결정한다', '결정합니다'),
      ('시작한다', '시작합니다'),
      ('통한다', '통합니다'),
      ('붙인다', '붙입니다'),
      ('자른다', '자릅니다'),
      ('합친다', '합칩니다'),
      ('넣는다', '넣습니다'),
      ('묻는다', '묻습니다'),
      ('읽는다', '읽습니다'),
      ('남는다', '남습니다'),
      ('끝난다', '끝납니다'),
      ('틀린다', '틀립니다'),
      ('나온다', '나옵니다'),
      ('보인다', '보입니다'),
      ('바뀐다', '바뀝니다'),
      ('달라진다', '달라집니다'),
      ('커진다', '커집니다'),
      ('잡힌다', '잡힙니다'),
      ('빠지지 않는다', '빠지지 않습니다'),
      ('된다', '됩니다'),
      ('한다', '합니다'),
      ('본다', '봅니다'),
      ('쓴다', '씁니다'),
      ('둔다', '둡니다'),
      ('같다', '같습니다'),
      ('다르다', '다릅니다'),
      ('필요하다', '필요합니다'),
      ('가능하다', '가능합니다'),
      ('중요하다', '중요합니다'),
      ('맞다', '맞습니다'),
      ('있다', '있습니다'),
      ('없다', '없습니다'),
      ('이다', '입니다'),
    ];

    for (final (from, to) in pairs) {
      if (from == to) continue;
      s = s.replaceAllMapped(
        RegExp('${RegExp.escape(from)}(?=\\s*[.\\n]|\$)'),
        (m) => to,
      );
    }

    s = s.replaceAll('풀어 보자.', '풀어 봅시다.');
    s = s.replaceAll('보자.', '봅시다.');
    s = s.replaceAll('하자.', '합시다.');
    s = s.replaceAll('쓰지 않기.', '쓰지 않습니다.');
    s = s.replaceAll('아님.', '아닙니다.');
    s = s.replaceAll('안 됨.', '안 됩니다.');
    s = s.replaceAll('「문제 시작」으로 연습!', '「문제 시작」으로 연습합시다.');
    s = s.replaceAll('「문제 시작」으로 연습.', '「문제 시작」으로 연습합시다.');

    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }
}
