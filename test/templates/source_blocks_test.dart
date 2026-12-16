// 공용 문제 자료 블록(`lib/templates/source_blocks/`) 테스트.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/source_blocks/source_blocks.dart';

void main() {
  test('벤 그림: 영역 표지 자리가 그 영역 안에 있다', () {
    for (final code in practiceVennCodes) {
      expect(venn3RegionAt(venn3LabelPositions[code]!), code, reason: code);
    }
    for (final p in venn3NamePositions.values) {
      expect(venn3RegionAt(p), '');
    }
  });

  testWidgets('자료 하나를 사상가 글 · 대화 · 표 · 벤 그림으로 그린다', (tester) async {
    const source = PracticeSource(
      id: 'X1',
      title: '자료 제목',
      speaker: '갑',
      body: ['사람을 아끼는 마음이 먼저다.'],
      dialogue: [('갑', '덕으로 이끈다.'), ('을', '법으로 다스린다.')],
      rows: [
        ['구분', '갑'],
        ['중심', '덕'],
      ],
      venn: PracticeVenn(['공자', '묵자', '한비자'], {'ㄱ': 'A', 'ㄴ': 'AB', 'ㄷ': 'ABC'}),
    );
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: PracticeSourceView(source: source)))));
    expect(find.text('자료 제목'), findsOneWidget);
    expect(find.text('사람을 아끼는 마음이 먼저다.'), findsOneWidget);
    expect(find.text('법으로 다스린다.'), findsOneWidget);
    expect(find.text('중심'), findsOneWidget);
    expect(find.text('한비자'), findsOneWidget);
    expect(find.byKey(const ValueKey('venn-region-AB')), findsOneWidget);
    expect(find.byType(Venn3Diagram), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
