import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const unit = 'INT1-02';
  final asset = SocialReviewedExamBank.assetByUnit[unit]!;
  final source = File(asset).readAsStringSync();

  test('내신과 새 자료가 각각 10문항이며 자료와 피드백이 실존한다', () async {
    final allIds = <String>{};
    var graphCount = 0;
    for (final tier in NewSocialAssessmentKind.values) {
      final items = await SocialReviewedExamBank.load(unit, tier);
      expect(items, hasLength(10));
      final keys = List.filled(5, 0);
      for (final q in items) {
        expect(allIds.add(q.id), isTrue);
        keys[q.correctIndex]++;
        expect(
          q.wrongReasons!.where((v) => v?.isNotEmpty ?? false),
          hasLength(4),
        );
        if (q.imageAsset != null) {
          graphCount++;
          expect(File(q.imageAsset!).existsSync(), isTrue);
          expect(q.question, contains('왼쪽'));
          expect(q.question, isNot(contains('7.2')));
        }
      }
      expect(keys, [2, 2, 2, 2, 2]);
    }
    expect(graphCount, 3);
  });

  test('중복 또는 오답 피드백 누락은 앱에 공개하지 않는다', () {
    final rows = jsonDecode(source);
    rows['schoolExam'][0]['wrongReasons'] = List.filled(5, '');
    expect(
      () => SocialReviewedExamBank.parse(
        jsonEncode(rows),
        unit,
        NewSocialAssessmentKind.schoolExam,
      ),
      throwsFormatException,
    );
  });

  test('통합사회2 인권 검수 시험에서 지문과 표를 분리해 보존한다', () async {
    final r1 = await SocialReviewedExamBank.load(
      'INT2-01',
      NewSocialAssessmentKind.schoolExam,
    );
    final r2 = await SocialReviewedExamBank.load(
      'INT2-01',
      NewSocialAssessmentKind.csatStyle,
    );
    expect(r1, hasLength(10));
    expect(r2, hasLength(10));
    final q = r2.firstWhere((q) => q.id == 'INT2-01-R2-02');
    expect(q.question, contains('참여 집단과 날짜'));
    expect(q.question, isNot(contains('웹 전용')));
    expect(q.tables.single.headers, ['회차', '예약 방식', '시도자', '완료자']);
    expect(q.tables.single.rows.first, ['A', '웹 전용', '20명', '8명']);
    expect(q.wrongReasons!.where((r) => r?.isNotEmpty ?? false), hasLength(4));
  });

  test('행복 자료해석 3문항은 실전 10문항과 섞이지 않는다', () async {
    final d = await SocialReviewedExamBank.load(
      unit,
      NewSocialAssessmentKind.csatStyle,
      dataPractice: true,
    );
    expect(d.map((q) => q.id), [
      'INT1-02-D-01',
      'INT1-02-D-02',
      'INT1-02-D-03',
    ]);
    expect(d.first.imageAsset, 'assets/social/int1/INT1-02_D01.webp');
    expect(
      await SocialReviewedExamBank.load(
        unit,
        NewSocialAssessmentKind.csatStyle,
      ),
      hasLength(10),
    );
  });
  test('인권사·헌법은 독립 자료형 10개와 개별 문항 해설을 제공한다', () async {
    for (final unitId in ['INT2-02', 'INT2-03']) {
      final r1 = await SocialReviewedExamBank.load(
        unitId,
        NewSocialAssessmentKind.schoolExam,
      );
      final r2 = await SocialReviewedExamBank.load(
        unitId,
        NewSocialAssessmentKind.csatStyle,
      );
      expect(r1, hasLength(10));
      expect(r2, hasLength(10));
      expect(
        r2.every(
          (q) =>
              q.question.contains('\n\n') &&
              q.why.isNotEmpty &&
              q.choices.length == 5,
        ),
        isTrue,
      );
      expect(r2.every((q) => q.wrongReasons?.length == 5), isTrue);
    }
  });
  test(
    'INT1 03/04 keep distinct applied items and INT1-04 structured tables',
    () async {
      for (final id in ['INT1-03', 'INT1-04']) {
        final a = await SocialReviewedExamBank.load(
          id,
          NewSocialAssessmentKind.schoolExam,
        );
        final b = await SocialReviewedExamBank.load(
          id,
          NewSocialAssessmentKind.csatStyle,
        );
        expect({...a.map((q) => q.id), ...b.map((q) => q.id)}, hasLength(20));
        expect(
          b.every(
            (q) => q.question.contains('[가]') && q.question.contains('[나]'),
          ),
          isTrue,
        );
        expect(
          b.every(
            (q) =>
                q.wrongReasons!.where((v) => v?.isNotEmpty ?? false).length ==
                4,
          ),
          isTrue,
        );
        if (id == 'INT1-04') {
          final items = b.where((q) => q.tables.isNotEmpty).toList();
          expect(items, hasLength(4));
          expect(items.first.tables.first.rows.first, [
            'A',
            '4℃',
            '23℃',
            '690mm',
          ]);
        }
      }
    },
  );
  test('후속 세 단원 실전과 F04 공통 지문을 각 문항에서 보존한다', () async {
    for (final id in ['INT2-04', 'INT2-05', 'INT2-07B']) {
      final a = await SocialReviewedExamBank.load(
        id,
        NewSocialAssessmentKind.schoolExam,
      );
      final b = await SocialReviewedExamBank.load(
        id,
        NewSocialAssessmentKind.csatStyle,
      );
      expect({...a.map((q) => q.id), ...b.map((q) => q.id)}, hasLength(20));
      expect(b.every((q) => q.question.contains('\n\n')), isTrue);
      if (id == 'INT2-04') {
        expect(b.take(3).every((q) => q.question.contains('기기 구매비')), isTrue);
        expect(b[2].question, contains('B반에는 가능한 교육 일정'));
        expect(b[1].question, isNot(contains('앞의 구립')));
      }
    }
  });
  test('후속 다섯 단원은 내신 10개와 새 자료 10개를 독립 제공한다', () async {
    for (final id in ['INT1-01', 'INT1-05', 'INT1-06', 'INT2-06', 'INT2-07']) {
      final a = await SocialReviewedExamBank.load(
        id,
        NewSocialAssessmentKind.schoolExam,
      );
      final b = await SocialReviewedExamBank.load(
        id,
        NewSocialAssessmentKind.csatStyle,
      );
      expect({...a.map((q) => q.id), ...b.map((q) => q.id)}, hasLength(20));
      expect(
        b.every((q) => q.question.contains('\n\n') && q.why.isNotEmpty),
        isTrue,
      );
      if (id == 'INT2-06') expect(a[8].question, contains('접수 확인'));
      if (id.startsWith('INT1-'))
        expect(b.every((q) => q.wrongReasons!.length == 5), isTrue);
    }
  });
  test('등록된 모든 실전 세트의 ID, 보기, 키, 독립 자료를 검사한다', () async {
    for (final id in SocialReviewedExamBank.assetByUnit.keys) {
      final all = <String>{};
      for (final stage in NewSocialAssessmentKind.values) {
        final keys = List.filled(5, 0);
        final qs = await SocialReviewedExamBank.load(id, stage);
        expect(qs, hasLength(10), reason: '$id/${stage.name}');
        for (final q in qs) {
          expect(all.add(q.id), isTrue, reason: q.id);
          keys[q.correctIndex]++;
          expect(q.choices.map((v) => v.trim()).toSet(), hasLength(5));
          if (stage == NewSocialAssessmentKind.csatStyle) {
            expect(
              q.question.contains('\n\n') ||
                  q.tables.isNotEmpty ||
                  q.imageAsset != null,
              isTrue,
              reason: q.id,
            );
          }
        }
        expect(keys, [2, 2, 2, 2, 2], reason: '$id/${stage.name}');
      }
    }
  });
  test('미공개 단원에 레거시 시험을 대체로 노출하지 않는다', () async {
    expect(
      await SocialReviewedExamBank.load(
        'INT1-99',
        NewSocialAssessmentKind.schoolExam,
      ),
      isEmpty,
    );
  });
}
