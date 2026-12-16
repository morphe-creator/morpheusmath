import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/domain/korean_passage_markup.dart';
import 'package:morpheusmath/features/korean/domain/korean_passage_structure.dart';
import 'package:morpheusmath/features/korean/domain/korean_prompts.dart';
import 'package:morpheusmath/features/korean/domain/korean_question_builder.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

const _source = '식물은 광합성을 통하여 포도당을 생산한다. '
    '기온이 높으면 식물은 기공을 닫는다.\n\n'
    'C4 식물은 고온에서도 광합성을 잘한다. '
    '그러나 C4 식물의 비율은 낮다.';

Map<String, dynamic> _banksWith(Map<String, dynamic> structure) => {
      'analysis': {
        'passageSummary': {'overallSummary': '요약'},
        'passageStructure': structure,
      },
    };

void main() {
  group('새 출력 필드 파싱', () {
    test('choiceReasons와 evidenceSentenceIndex를 읽고 근거를 지문에서 찾는다', () {
      final questions = KoreanQuestionBuilder.fromAiResponse(
        data: {
          'questions': [
            {
              'question': '윗글에서 추론할 수 있는 내용으로 가장 적절한 것은?',
              'options': ['가', '나', '다', '라', '마'],
              'correctIndex': 1,
              'explanation': '해설',
              'evidence': [
                {'segmentIndex': 1, 'quote': 'C4 식물은 고온에서도'},
              ],
              'evidenceSentenceIndex': 1,
              'choiceReasons': ['범위를 넓혔다.', '정답', '인과를 뒤집었다.', '주체를 바꿨다.', '조건을 뺐다.'],
              'difficulty': 'standard',
            },
          ],
        },
        type: KoreanExamProblemCatalog.inference,
        sourceText: _source,
      );
      final q = questions.single;
      expect(q['choiceReasons'], hasLength(5));
      expect(q['evidenceSentenceIndex'], 3);
      final numbers = KoreanEvidenceLocator.sentenceNumbers(
        question: q,
        sourceText: _source,
      );
      expect(numbers, [3]);
    });

    test('예전 생성본(근거·이유 없음)은 죽지 않고 강조도 없다', () {
      final legacy = {
        'question': '글의 주제로 가장 적절한 것은?',
        'options': ['가', '나', '다', '라', '마'],
        'correctIndex': 0,
        'explanation': '기존 해설',
      };
      expect(
        KoreanEvidenceLocator.sentenceNumbers(question: legacy, sourceText: _source),
        isEmpty,
      );
      expect(KoreanEvidenceLocator.choiceReasons(legacy), isEmpty);
    });

    test('지문에 없는 인용은 강조하지 않는다', () {
      final q = {
        'evidence': [
          {'segmentIndex': 2, 'quote': '지문에 없는 문장'},
        ],
        'evidenceSentenceIndex': 2,
      };
      expect(
        KoreanEvidenceLocator.sentenceNumbers(question: q, sourceText: _source),
        isEmpty,
      );
    });

    test('문단 번호와 문장 번호를 나눈다', () {
      final doc = KoreanPassageDocument.parse(_source);
      expect(doc.paragraphs, hasLength(2));
      expect(doc.paragraphs.first.label, '①');
      expect(doc.sentences.length, 4);
      expect(doc.sentenceByNumber(3)!.paragraphIndex, 1);
    });
  });

  group('분석 선행·구조별 유형', () {
    test('분석 없이 생성 차단', () {
      expect(KoreanTypeSelector.blockReason(null), isNotNull);
      expect(KoreanTypeSelector.blockReason({'analysis': {}}), isNotNull);
      expect(
        KoreanTypeSelector.blockReason({
          'analysis': {'passageStructure': {'structureType': 'broken'}},
        }),
        isNotNull,
      );
    });

    test('설명문은 관점 비교·비판을 추론 등으로 대체', () {
      final structure = KoreanPassageStructure.fromBanks(
        _banksWith({'structureType': 'explanation', 'structureLabel': '설명'}),
      )!;
      expect(KoreanTypeSelector.blockReason(
        _banksWith({'structureType': 'explanation', 'structureLabel': '설명'}),
      ), isNull);
      expect(KoreanTypeSelector.resolve('viewpoint_compare', structure), 'inference');
      expect(KoreanTypeSelector.resolve('critique', structure), 'inference');
      expect(KoreanTypeSelector.resolve('context_vocab', structure), 'context_vocab');
    });

    test('인과 구조는 대체 유형으로 인과·과정을 쓴다', () {
      final structure = KoreanPassageStructure.fromBanks(
        _banksWith({'structureType': 'causeProcess'}),
      )!;
      expect(KoreanTypeSelector.resolve('critique', structure), 'cause_process');
    });

    test('견해 2개 이상이면 관점 비교 허용, 논증이면 비판 허용', () {
      final conflict = KoreanPassageStructure.fromBanks(
        _banksWith({
          'structureType': 'viewpointConflict',
          'viewpoints': [
            {'holder': '갑', 'claim': '규제가 필요하다', 'segmentIndex': 1},
            {'holder': '을', 'claim': '자율이 낫다', 'segmentIndex': 2},
          ],
        }),
      )!;
      expect(KoreanTypeSelector.resolve('viewpoint_compare', conflict), 'viewpoint_compare');
      final argument = KoreanPassageStructure.fromBanks(
        _banksWith({
          'structureType': 'argument',
          'hasMainClaim': true,
          'mainClaim': '공공 데이터는 개방해야 한다',
        }),
      )!;
      expect(KoreanTypeSelector.resolve('critique', argument), 'critique');
    });

    test('검사 실패 문항은 버리고 재생성 대상이 된다', () {
      final structure = KoreanPassageStructure.fromBanks(
        _banksWith({
          'structureType': 'viewpointConflict',
          'viewpoints': [
            {'holder': '갑', 'claim': '규제가 필요하다'},
            {'holder': '을', 'claim': '자율 조정이 낫다'},
          ],
        }),
      )!;
      final good = {
        'options': ['갑은 규제가 필요하다고 본다', '나', '다', '라', '마'],
      };
      final bad = {
        'options': ['우주 탐사가 중요하다', '바다 생물', '음악 감상', '날씨', '여행'],
      };
      final kept = KoreanTypeSelector.retainValidQuestions(
        questions: [good, bad],
        structure: structure,
        typeId: 'viewpoint_compare',
      );
      expect(kept, [good]);
      final none = KoreanTypeSelector.retainValidQuestions(
        questions: [bad],
        structure: structure,
        typeId: 'viewpoint_compare',
      );
      expect(none, isEmpty);
      expect(
        KoreanTypeSelector.retainValidQuestions(
          questions: [bad],
          structure: structure,
          typeId: 'inference',
        ),
        [bad],
      );
    });
  });

  group('프롬프트', () {
    const passage = KoreanPassage(
      id: 'p',
      title: 't',
      text: _source,
      passageKind: KoreanPassageKind.nonfiction,
    );

    test('새 유형 프롬프트가 발문 3개 이상과 새 필드를 요구한다', () {
      for (final id in ['inference', 'context_vocab', 'viewpoint_compare', 'critique', 'cause_process']) {
        final prompt = KoreanPrompts.promptForType(
          typeId: id,
          passage: passage,
          difficulty: GradeBand.high,
        );
        final stems = RegExp(r'^\d\) 「', multiLine: true).allMatches(prompt).length;
        expect(stems, greaterThanOrEqualTo(3), reason: id);
        expect(prompt, contains('choiceReasons'));
        expect(prompt, contains('evidenceSentenceIndex'));
      }
      final vocab = KoreanPrompts.contextVocabPrompt(passage: passage, difficulty: GradeBand.high);
      expect(vocab, contains('targetWord'));
      expect(vocab, contains('밑줄'));
    });

    test('분석 요약에 구조 필드, 지문 작성에 견해 대립 안내', () {
      final summary = KoreanPrompts.passageSummaryPrompt(passage: passage, difficulty: GradeBand.high);
      expect(summary, contains('passageStructure'));
      expect(summary, contains('viewpoints'));
      expect(summary, contains('mainClaim'));
      final compose = KoreanPrompts.passageCompositionPrompt(topic: '철학', difficulty: GradeBand.high);
      expect(compose, contains('견해 대립'));
      expect(compose, contains('자료 해석'));
    });
  });
}
