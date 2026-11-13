// 초등 문제 글의 조사·활용 오류를 찾는 검사기 (테스트 전용).
// 예: '조각를'(받침 뒤 를), '피자을'(받침 없는 말 뒤 을), '쓰으면', '공이(가)'
import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';

/// 조사처럼 보이지만 낱말의 일부인 경우 (오검출 방지)
const josaWordAllowlist = <String>{
  '사과', '효과', '교과', '결과', '마을', '가을', '나이', '사이', '차이', '아이', '오이',
  '놀이', '평가', '추가', '증가', '참가', '정가', '원가', '단가', '물가', '대가',
  '할인가', '초과', '미만', '이상', '이하', '가로', '세로', '도로', '경로', '진로', '미로', '통로', '선로',
  '모은', '나은', '지은', '이은', '같은', '다른', '작은', '많은', '높은', '넓은', '좋은',
  '남은', '적은', '짧은', '낮은', '깊은', '얇은', '긴', '있는', '없는', '않는', '먹는',
  '읽는', '남는', '같는', '맞는', '찾는', '받는', '넣는', '놓는', '쌓는', '담는', '걷는',
  '잇는', '묻는', '듣는', '앉는', '씻는', '찍는', '닦는', '잡는', '접는', '곱하는', '더하는',
  '빼는', '나누는', '구하는', '재는', '되는', '하는', '가는', '오는', '보는', '사는',
  '타는', '자는', '내는', '서는', '주는', '쓰는', '마시는', '자르는', '따르는', '만드는',
  '그리는', '이는', '어느', '마는', '는', '은', '이', '가', '과', '와', '로', '을', '를',
  '밖은', '깊이', '길이', '높이', '넓이', '부피', '둘레', '누구', '무엇', '얼마',
  '방향으로', '모두', '각각', '먼저', '다음으로', '처음으로', '오른쪽으로', '왼쪽으로',
  '위로', '아래로', '앞으로', '뒤로', '새로', '따로', '서로', '실제로', '차례로',
  '기준으로', '분수로', '소수로', '자연수로', '대분수로', '가분수로', '기약분수로',
  '백분율로', '비율로', '식으로', '곱셈으로', '덧셈으로', '뺄셈으로', '나눗셈으로',
};

class JosaIssue {
  JosaIssue(this.kind, this.snippet);
  final String kind;
  final String snippet;
  @override
  String toString() => '$kind «$snippet»';
}

final _literalAlt = RegExp(r'\((?:가|를|을|이|은|는|와|과|으)\)');
final _euMyeon = RegExp(r'([가-힣])으면');
final _particle = RegExp(
  r'(\d+ \d+/\d+|\d+/\d+|\d+(?:\.\d+)?(?:\s?(?:kg|mg|km|cm|mm|mL|g|m|L|%|°))?|[가-힣]+)'
  r'(을|를|은|는|와|과|으로|로)(?=$|[\s,.?!)\]·:])',
);
// 수 뒤에 한 칸 띄고 붙은 조사: '0.8 를', '5 로'
final _spacedParticle = RegExp(
  r'(?<![\d/.])(\d+ \d+/\d+|\d+/\d+|\d+(?:\.\d+)?) (을|를|은|는|와|과|으로|로)(?=$|[\s,.?!)\]·:])',
);

int _jong(String s) => (s.codeUnitAt(0) - 0xAC00) % 28;

List<JosaIssue> findJosaIssues(String text) {
  final out = <JosaIssue>[];
  for (final m in _literalAlt.allMatches(text)) {
    out.add(JosaIssue('조사 괄호 표기', _around(text, m.start, m.end)));
  }
  for (final m in _euMyeon.allMatches(text)) {
    final c = m.group(1)!;
    final j = _jong(c);
    if (j == 0 || j == 8) out.add(JosaIssue('-(으)면 활용', _around(text, m.start, m.end)));
  }
  for (final m in _spacedParticle.allMatches(text)) {
    final token = m.group(1)!;
    final p = m.group(2)!;
    final b = koreanHasBatchim(token);
    if (b == null) continue;
    final rieul = koreanEndsWithRieul(token);
    final bad = switch (p) {
      '을' || '은' || '과' => !b,
      '를' || '는' || '와' => b,
      '으로' => !b || rieul,
      '로' => b && !rieul,
      _ => false,
    };
    if (bad) out.add(JosaIssue('조사 $p (띄어 씀)', _around(text, m.start, m.end)));
  }
  for (final m in _particle.allMatches(text)) {
    final token = m.group(1)!;
    final p = m.group(2)!;
    // 앞 글자가 한글이면(낱말 중간) 건너뜀
    if (m.start > 0 && RegExp(r'[가-힣]').hasMatch(text[m.start - 1]) &&
        RegExp(r'^\d').hasMatch(token)) {
      continue;
    }
    if (josaWordAllowlist.contains('$token$p') || josaWordAllowlist.contains(token + p)) continue;
    if (RegExp(r'^[가-힣]+$').hasMatch(token)) {
      // 한글 낱말: 동사 활용(-는/-은)과 겹치는 은/는 은 한 글자 앞말만 봄
      if ((p == '은' || p == '는') && token.length > 1) {
        final whole = '$token$p';
        if (josaWordAllowlist.any((w) => whole.endsWith(w) && w.length > 1)) continue;
      }
      if (josaWordAllowlist.any((w) => w.length > 1 && '$token$p'.endsWith(w))) continue;
    }
    final b = koreanHasBatchim(token);
    if (b == null) continue;
    final rieul = koreanEndsWithRieul(token);
    final bad = switch (p) {
      '을' || '은' || '과' => !b,
      '를' || '는' || '와' => b,
      '으로' => !b || rieul,
      '로' => b && !rieul,
      _ => false,
    };
    if (bad) out.add(JosaIssue('조사 $p', _around(text, m.start, m.end)));
  }
  return out;
}

String _around(String t, int s, int e) {
  final a = (s - 8).clamp(0, t.length);
  final b = (e + 4).clamp(0, t.length);
  return t.substring(a, b).replaceAll('\n', ' ');
}
