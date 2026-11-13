import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/passage_analysis_complete_entry.dart';
import 'package:morpheusmath/features/english/domain/analysis_data_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';

Map<String, dynamic> _sentenceAnalysis() => {
      'vocab': [
        {'word': 'changed', 'meaning': '바꾸다'},
      ],
      'grammar': [
        {'pattern': '현재완료', 'analysis': '결과 상태를 나타낸다'},
      ],
      'directReading': [
        {'chunk': 'Social media', 'translation': '소셜 미디어는'},
        {'chunk': 'has changed our brains', 'translation': '우리 뇌를 바꿨다'},
      ],
    };

Map<String, dynamic> _summary() => {
      'overallSummary': '소셜 미디어가 뇌에 미치는 영향을 설명한다.',
      'keyGrammar': [
        {'pattern': '현재완료', 'description': '변화의 결과를 말한다'},
      ],
    };

EnglishPassage _passage({
  Map<String, dynamic>? sentence,
  Map<String, dynamic>? summary,
  bool includeSecond = true,
}) {
  const first = 'Social media has changed our brains.';
  const second = 'People spend more time online.';
  final sentences = <String, dynamic>{
    '0': sentence ?? _sentenceAnalysis(),
  };
  if (includeSecond) {
    sentences['1'] = {
      'vocab': [
        {'word': 'spend', 'meaning': '보내다'},
      ],
      'grammar': [
        {'pattern': '비교급', 'analysis': 'more'},
      ],
      'directReading': [
        {'chunk': 'People', 'translation': '사람들은'},
        {'chunk': 'spend more time online', 'translation': '온라인에서 더 많은 시간을 보낸다'},
      ],
    };
  }
  return EnglishPassage(
    id: 'p1',
    title: 'Sample',
    text: '$first $second',
    koreanTranslations: ['소셜 미디어는 우리 뇌를 바꿨다.', '사람들은 온라인에서 더 많은 시간을 보낸다.'],
    aiProblemBanks: {
      'analysis': {
        'passageSummary': summary ?? _summary(),
        'sentenceAnalyses': sentences,
      },
    },
  );
}

void main() {
  const sentences = [
    'Social media has changed our brains.',
    'People spend more time online.',
  ];
  const korean = [
    '소셜 미디어는 우리 뇌를 바꿨다.',
    '사람들은 온라인에서 더 많은 시간을 보낸다.',
  ];

  test('문장 분석과 요약이 모두 있으면 완성으로 본다', () {
    final passage = _passage();
    expect(
      AnalysisDataUtils.isPassageAnalysisComplete(
        passage,
        sentences: sentences,
        koreanTranslations: korean,
      ),
      isTrue,
    );
  });

  test('문장 하나가 비면 미완성이다', () {
    final passage = _passage(includeSecond: false);
    expect(
      AnalysisDataUtils.isPassageAnalysisComplete(
        passage,
        sentences: sentences,
        koreanTranslations: korean,
      ),
      isFalse,
    );
  });

  test('정리요약이 비면 미완성이다', () {
    final passage = _passage(summary: {'overallSummary': '  '});
    expect(
      AnalysisDataUtils.isPassageAnalysisComplete(
        passage,
        sentences: sentences,
        koreanTranslations: korean,
      ),
      isFalse,
    );
  });

  test('어휘와 문법이 모두 없으면 미완성이다', () {
    final incomplete = _sentenceAnalysis()
      ..['vocab'] = []
      ..['grammar'] = [];
    expect(
      AnalysisDataUtils.isAnalysisComplete(
        sentences: [sentences.first],
        koreanTranslations: [korean.first],
        analyses: {0: incomplete},
        analysisBank: {'passageSummary': _summary()},
      ),
      isFalse,
    );
  });

  test('바로 진입은 캐시만, 재분석은 유료 AI 흐름이다', () {
    expect(
      completedAnalysisOpensCachedOnly(CompletedAnalysisChoice.enter),
      isTrue,
    );
    expect(
      completedAnalysisStartsPaidFlow(CompletedAnalysisChoice.enter),
      isFalse,
    );
    expect(
      completedAnalysisStartsPaidFlow(CompletedAnalysisChoice.reanalyze),
      isTrue,
    );
    expect(
      completedAnalysisOpensCachedOnly(CompletedAnalysisChoice.reanalyze),
      isFalse,
    );
  });

  testWidgets('완성 지문 선택창에서 바로 진입을 고를 수 있다', (tester) async {
    CompletedAnalysisChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open-choice'),
              onPressed: () async {
                choice = await showCompletedAnalysisChoiceDialog(context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('open-choice')));
    await tester.pumpAndSettle();
    expect(find.text('분석이 되어 있어요'), findsOneWidget);
    expect(find.text('바로 진입'), findsOneWidget);
    expect(find.text('재분석'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('completed-analysis-enter')));
    await tester.pumpAndSettle();
    expect(choice, CompletedAnalysisChoice.enter);
    expect(completedAnalysisOpensCachedOnly(choice!), isTrue);
  });

  testWidgets('재분석을 고르면 기존 유료 분석 흐름을 탄다', (tester) async {
    CompletedAnalysisChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                choice = await showCompletedAnalysisChoiceDialog(context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('completed-analysis-reanalyze')));
    await tester.pumpAndSettle();
    expect(choice, CompletedAnalysisChoice.reanalyze);
    expect(completedAnalysisStartsPaidFlow(choice!), isTrue);
  });
}
