/// 요약 템플릿(한 장 요약): 데이터만 채우면 같은 모양으로 그린다.
///   제목 → 핵심 정리(머리말 + 설명) → 용어 · 공식 → 자주 하는 실수 → 호롱이 한마디
library;

import 'package:flutter/material.dart';

class SummaryPoint {
  const SummaryPoint(this.head, this.body);
  final String head, body;
}

class SummarySpec {
  const SummarySpec({
    required this.title,
    required this.points,
    this.terms = const [],
    this.mistakes = const [],
    this.horong,
  });

  final String title;
  final List<SummaryPoint> points;

  /// (용어 · 공식, 뜻)
  final List<(String, String)> terms;

  /// 자주 하는 실수(오개념 태그와 같은 말로 쓰면 약점 기록과 이어진다).
  final List<String> mistakes;
  final String? horong;
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.spec});
  final SummarySpec spec;

  static const _ink = Color(0xFF1A2332);
  static const _soft = Color(0xFF4A5566);
  static const _accent = Color(0xFF2F6FDE);
  static const _warn = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    Widget section(String label, IconData icon, Color color, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
              ]),
              const SizedBox(height: 6),
              ...children,
            ],
          ),
        );
    return Container(
      key: const ValueKey('summary-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5DCE6)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(spec.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _ink)),
            section('핵심 정리', Icons.check_circle_rounded, _accent, [
              for (final (i, p) in spec.points.indexed)
                Padding(
                  key: ValueKey('summary-point-$i'),
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '${p.head}  ', style: const TextStyle(fontWeight: FontWeight.w900, color: _ink)),
                    TextSpan(text: p.body, style: const TextStyle(color: _ink)),
                  ]), style: const TextStyle(fontSize: 16, height: 1.4)),
                ),
            ]),
            if (spec.terms.isNotEmpty)
              section('용어 · 공식', Icons.menu_book_rounded, _accent, [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (t, d) in spec.terms)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5FB), borderRadius: BorderRadius.circular(10)),
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: '$t  ', style: const TextStyle(fontWeight: FontWeight.w900, color: _ink)),
                        TextSpan(text: d, style: const TextStyle(color: _soft)),
                      ]), style: const TextStyle(fontSize: 15)),
                    ),
                ]),
              ]),
            if (spec.mistakes.isNotEmpty)
              section('자주 하는 실수', Icons.error_outline_rounded, _warn, [
                for (final m in spec.mistakes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('· $m', style: const TextStyle(fontSize: 15, color: _ink, height: 1.35)),
                  ),
              ]),
            if (spec.horong != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text('호롱: ${spec.horong}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: _soft)),
              ),
          ],
        ),
      ),
    );
  }
}
