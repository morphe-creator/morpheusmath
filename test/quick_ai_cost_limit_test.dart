import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/services/quick_ai_daily_limit.dart';
import 'package:morpheusmath/features/english/services/quick_ai_photo_reader.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('빠른 분석소 비용 (기능별 설정)', () {
    test('영어 20 · 비문학 30 노랑 별', () {
      expect(StarEconomy.quickEnglishAnalysis, 20);
      expect(StarEconomy.quickNonfictionAnalysis, 30);
      expect(QuickEnglishAiConfig.yellowCost, 20);
      expect(QuickNonfictionAiConfig.yellowCost, 30);
    });

    test('다른 영어 유료 기능의 값(지문 풀세트 분석)은 그대로', () {
      expect(StarEconomy.passageFullAnalysis, 10);
    });

    test('비문학 안내 경로는 비문학 분석실 아래', () {
      expect(QuickNonfictionAiConfig.appPath, contains('국어학습실'));
      expect(QuickNonfictionAiConfig.appPath, contains('비문학 분석실'));
      expect(QuickNonfictionAiConfig.appPath, endsWith('빠른 비문학 분석'));
    });
  });

  group('하루 실패 7번 제한 (한국 시간 기준, 영어·비문학 합산)', () {
    // 2026-12-06 12:00 KST = 03:00 UTC
    var now = DateTime.utc(2026, 12, 6, 3);

    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<QuickAiDailyLimit> make({String? uid}) async => QuickAiDailyLimit(
          await SharedPreferences.getInstance(),
          uid: uid,
          clock: () => now,
        );

    test('6번까지는 열려 있고 7번째 실패에서 막힌다', () async {
      now = DateTime.utc(2026, 12, 6, 3);
      final l = await make(uid: 'u1');
      for (var i = 1; i <= 6; i++) {
        expect(await l.recordFailure(), i);
        expect(l.isBlocked, isFalse);
      }
      await l.recordFailure();
      expect(l.failuresToday(), 7);
      expect(l.isBlocked, isTrue);
    });

    test('영어와 비문학이 같은 계정이면 실패를 합쳐 센다', () async {
      now = DateTime.utc(2026, 12, 6, 3);
      final english = await make(uid: 'u2');
      final nonfiction = await make(uid: 'u2');
      for (var i = 0; i < 4; i++) {
        await english.recordFailure();
      }
      for (var i = 0; i < 3; i++) {
        await nonfiction.recordFailure();
      }
      expect(english.isBlocked, isTrue);
      expect(nonfiction.isBlocked, isTrue);
    });

    test('계정마다 따로 센다', () async {
      now = DateTime.utc(2026, 12, 6, 3);
      final a = await make(uid: 'a');
      for (var i = 0; i < 7; i++) {
        await a.recordFailure();
      }
      expect((await make(uid: 'b')).isBlocked, isFalse);
    });

    test('KST 자정(UTC 15:00)에 0으로 돌아온다', () async {
      now = DateTime.utc(2026, 12, 6, 14, 59, 59); // 23:59:59 KST
      final l = await make(uid: 'u3');
      for (var i = 0; i < 7; i++) {
        await l.recordFailure();
      }
      expect(l.isBlocked, isTrue);
      expect(QuickAiDailyLimit.kstDayKey(now), '2026-12-06');
      now = DateTime.utc(2026, 12, 6, 15); // 00:00:00 KST 12-07
      expect(QuickAiDailyLimit.kstDayKey(now), '2026-12-07');
      expect(l.failuresToday(), 0);
      expect(l.isBlocked, isFalse);
      expect(await l.recordFailure(), 1);
    });

    test('안내 문구', () {
      expect(QuickAiDailyLimit.blockedMessage, '오늘은 사용이 제한돼요. 죄송합니다!');
      expect(QuickAiDailyLimit.maxFailuresPerDay, 7);
    });
  });

  group('사진 입력', () {
    test('못 읽는 사진은 따로 구분된다(status unreadable)', () {
      expect(
        () => QuickAiPhotoReader.parse('{"status":"unreadable","reason":"흐림","title":"","passage":""}'),
        throwsA(isA<QuickAiUnreadableImageException>()),
      );
      // status 가 ok 여도 본문이 사실상 없으면 못 읽은 것으로 본다.
      expect(
        () => QuickAiPhotoReader.parse('{"status":"ok","passage":"ab"}'),
        throwsA(isA<QuickAiUnreadableImageException>()),
      );
    });

    test('화질 안내 문구', () {
      expect(
        QuickAiPhotoReader.unreadableMessage,
        '사진 화질이 낮아 글자를 읽을 수 없어요. 밝은 곳에서 글자가 또렷하게 보이도록 다시 찍어 주세요.',
      );
    });

    test('읽은 지문과 제목을 돌려준다(코드블록·앞뒤 설명 허용)', () {
      final p = QuickAiPhotoReader.parse(
        '```json\n{"status":"ok","reason":"","title":"Festivals","passage":"Festivals bring people together. They are fun."}\n```',
      );
      expect(p.title, 'Festivals');
      expect(p.passage, startsWith('Festivals bring'));
    });

    test('JSON 이 아닌 응답은 화질 문제가 아니라 일반 오류', () {
      expect(() => QuickAiPhotoReader.parse('죄송합니다'), throwsA(isA<StateError>()));
    });

    test('프롬프트에 unreadable 상태 규칙이 있고 과목별로 다르다', () {
      final en = QuickAiPhotoReader.prompt(QuickAiSubject.english);
      final ko = QuickAiPhotoReader.prompt(QuickAiSubject.nonfiction);
      expect(en, contains('unreadable'));
      expect(ko, contains('unreadable'));
      expect(en, contains('영어 지문'));
      expect(ko, contains('비문학'));
    });

    test('올리기 전에 줄이는 크기 기준', () {
      expect(QuickAiPhotoReader.maxSide, lessThanOrEqualTo(2000));
      expect(QuickAiPhotoReader.jpegQuality, inInclusiveRange(60, 90));
    });
  });
}
