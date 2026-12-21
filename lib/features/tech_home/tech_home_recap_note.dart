import 'package:flutter/material.dart';

/// The original, text-only note boards whose exact wording was checked
/// against the published figure. Illustration assets keep the default renderer.
const _noteRows = <String, List<String>>{
  'THH-01': ['습관과 생활문화를 구분하기', '누가 참여할 수 있는지 보기', '제안을 증거로 평가하기'],
  'THH-06': ['수입에서 사용할 수 있는 돈 구하기', '예상과 실제를 대조하기', '우선순위로 조정하기'],
  'THH-14': ['입력과 판단과 출력', '예외를 예상하기', '에너지 공급과 소비 구분하기'],
  'THH-17': ['적용 사례와 주장 나누기', '식량과 환경의 지표 나누기', '기술의 윤리를 설계 기준으로'],
  'THM-10': ['주거의 기능', '통행을 막는 물건', '한 문제씩 확인'],
  'THM-25': ['한 끼에 여러 식품군 넣기', '장보기 전에 남은 재료 확인하기', '계획과 실제 조리 조건 함께 보기'],
  'THM-30': ['공통 약속의 힘', '필요와 여건으로 기술 고르기', '발명과 창작물 존중하기'],
  'THM-31': ['무엇이 달랐는지 구체적으로 쓰기', '필요한 기록만 남기기', '원하는 해결을 말하고 답을 기록하기'],
};

const _processNotes = <String, String>{
  'THM-19': '보조 기기 이용',
  'THM-20': '텃밭 모형',
  'THM-21': '도서 이동',
  'THM-22': '비 오는 날 통행 안내',
};

Widget Function(BuildContext, String)? techHomeRecapFigureBuilder(
  String unitId,
  String title,
) {
  final topic = _processNotes[unitId];
  final rows =
      _noteRows[unitId] ??
      (topic == null ? null : const ['목적 확인', '첫 시험', '새 조건 재시험']);
  if (rows == null) return null;
  return (context, _) => _TechHomeRecapNote(
    title: title,
    rows: rows,
    footnote: topic == null ? null : '$topic · 가상 자료를 같은 조건 안에서 비교',
  );
}

class _TechHomeRecapNote extends StatelessWidget {
  const _TechHomeRecapNote({
    required this.title,
    required this.rows,
    required this.footnote,
  });

  final String title;
  final List<String> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1A2332);
    const muted = Color(0xFF4A5566);
    const rule = Color(0xFFD5DCE5);

    return SingleChildScrollView(
      key: const ValueKey('tech-home-recap-note'),
      primary: false,
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '기술·가정  ·  판단 순서',
            style: TextStyle(
              color: muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 19,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          for (final (i, row) in rows.indexed) ...[
            const Divider(height: 1, thickness: 1, color: rule),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}.',
                      style: const TextStyle(
                        color: muted,
                        height: 1.45,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 1, thickness: 1, color: rule),
          if (footnote case final text?) ...[
            const SizedBox(height: 12),
            Text(
              text,
              style: const TextStyle(color: muted, fontSize: 14, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
