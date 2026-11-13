import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  final g = MathProblemGenerator();
  final samples = <(String, String)>[
    ('H-GEO-03', '고등 도형 · 삼각형 넓이'),
    ('H-GEO-36', '고등 도형 · 수직 기울기'),
    ('M-FN-22', '중등 함수 · 판별식'),
    ('add_01', '초등 덧셈'),
  ];
  for (final (id, title) in samples) {
    final list = g.generate(id, 1);
    if (list.isEmpty) {
      print('=== $title ($id) === EMPTY');
      continue;
    }
    final p = list.first;
    print('========');
    print('[$title] $id');
    print('--- 문제 ---');
    print(p.question);
    print('--- 정답 ---');
    print(p.answer);
    print('--- 해설 ---');
    print(p.explanation);
    print('');
  }
}
