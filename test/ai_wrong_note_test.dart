import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/math_training/data/ai_wrong_note_repository.dart';
import 'package:morpheusmath/features/math_training/data/wrong_note_ai_service.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('필터 · 메타', () {
    final now = DateTime(2026, 8, 20, 12);

    test('난이도·원인 파싱', () {
      expect(WrongNoteDifficulty.tryParse('하'), WrongNoteDifficulty.low);
      expect(WrongNoteDifficulty.tryParse('중'), WrongNoteDifficulty.mid);
      expect(WrongNoteDifficulty.tryParse('상'), WrongNoteDifficulty.high);
      expect(WrongNoteCause.tryParse('연산실수'), WrongNoteCause.calculation);
      expect(WrongNoteCause.tryParse('계산실수'), WrongNoteCause.calculation);
      expect(WrongNoteCause.tryParse('공식미흡'), WrongNoteCause.formula);
      expect(WrongNoteCause.tryParse('개념부족'), WrongNoteCause.concept);
    });

    test('난이도 필터는 태그가 없는 항목을 제외한다', () {
      const f = WrongNoteListFilter(
        difficulties: {WrongNoteDifficulty.high},
      );
      expect(
        f.matches(
          difficulty: WrongNoteDifficulty.high,
          cause: WrongNoteCause.formula,
          createdAt: now,
          now: now,
        ),
        isTrue,
      );
      expect(
        f.matches(
          difficulty: null,
          cause: WrongNoteCause.formula,
          createdAt: now,
          now: now,
        ),
        isFalse,
      );
    });

    test('오답원인 필터', () {
      const f = WrongNoteListFilter(
        causes: {WrongNoteCause.calculation, WrongNoteCause.sign},
      );
      expect(
        f.matches(
          difficulty: WrongNoteDifficulty.mid,
          cause: WrongNoteCause.sign,
          createdAt: now,
          now: now,
        ),
        isTrue,
      );
      expect(
        f.matches(
          difficulty: WrongNoteDifficulty.mid,
          cause: WrongNoteCause.formula,
          createdAt: now,
          now: now,
        ),
        isFalse,
      );
    });
  });

  group('AI JSON 파싱', () {
    test('접근 방식 + 단계 풀이', () {
      const raw = '''
{"title":"닮음으로 이차식","summary":"도형의 닮음을 이용해서\\n0. 문제의 요지\\n1. x에 대한 식을 생성\\n2. 이차식을 만듦","detail":"0. 닮은 삼각형에서 대응변 비\\n1. x/4 = 3/6\\n2. 2x=4","suggestedDifficulty":"상","suggestedCause":"개념부족","finalAnswer":"x=2"}
''';
      final r = WrongNoteAiService.parseResponse(raw);
      expect(r.title, '닮음으로 이차식');
      expect(r.summary, contains('문제의 요지'));
      expect(r.detail, contains('대응변'));
      expect(r.suggestedDifficulty, WrongNoteDifficulty.high);
      expect(r.suggestedCause, WrongNoteCause.concept);
      expect(r.finalAnswer, 'x=2');
    });

    test('AI 오답 분석 비용은 노랑별 1개', () {
      expect(StarEconomy.aiWrongNoteAnalysis, 1);
    });
  });

  group('사진 오답노트 저장소', () {
    late AiWrongNoteRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repo = AiWrongNoteRepository(prefs);
    });

    test('저장·조회·삭제', () async {
      final n = AiPhotoWrongNote(
        id: 'awn_1',
        createdAt: DateTime(2026, 8, 20),
        title: '닮음',
        difficulty: WrongNoteDifficulty.high,
        cause: WrongNoteCause.concept,
        summary: '0. 요지',
        detail: '1. 식',
      );
      await repo.upsert(n);
      expect(repo.findById('awn_1')?.title, '닮음');
      expect(repo.findById('awn_1')?.isAnalyzed, isTrue);

      await repo.deleteById('awn_1');
      expect(repo.loadAll(), isEmpty);
    });

    test('필터된 목록', () async {
      await repo.upsert(
        AiPhotoWrongNote(
          id: 'a',
          createdAt: DateTime(2026, 8, 20),
          title: 'A',
          difficulty: WrongNoteDifficulty.high,
          cause: WrongNoteCause.formula,
          summary: 's',
        ),
      );
      await repo.upsert(
        AiPhotoWrongNote(
          id: 'b',
          createdAt: DateTime(2026, 8, 20),
          title: 'B',
          difficulty: WrongNoteDifficulty.low,
          cause: WrongNoteCause.calculation,
          summary: 's',
        ),
      );
      final onlyHigh = repo.filtered(
        filter: const WrongNoteListFilter(
          difficulties: {WrongNoteDifficulty.high},
        ),
        now: DateTime(2026, 8, 20),
      );
      expect(onlyHigh.map((e) => e.title), ['A']);
    });

    test('여러 개 삭제', () async {
      await repo.upsert(
        AiPhotoWrongNote(id: '1', createdAt: DateTime(2026, 8, 20), title: '1'),
      );
      await repo.upsert(
        AiPhotoWrongNote(id: '2', createdAt: DateTime(2026, 8, 20), title: '2'),
      );
      await repo.deleteMany(['1', '2']);
      expect(repo.loadAll(), isEmpty);
    });
  });
}
