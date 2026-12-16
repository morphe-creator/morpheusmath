import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  group('영어 단어 S등급 구슬 · 학년별 단계 자격', () {
    test('순수 함수: 초등 → 초·중·고급 모두 가능', () {
      for (final g in [1, 3, 6]) {
        for (final t in GradeBand.values) {
          expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: t), isTrue, reason: 'grade $g $t');
        }
      }
    });

    test('순수 함수: 중등 → 초급 불가, 중·고급 가능', () {
      for (final g in [7, 8, 9]) {
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: GradeBand.elementary), isFalse);
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: GradeBand.middle), isTrue);
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: GradeBand.high), isTrue);
      }
    });

    test('순수 함수: 고등 → 초급 불가, 중급(중등 필수어휘) 가능, 고급 가능', () {
      for (final g in [10, 11, 12]) {
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: GradeBand.elementary), isFalse);
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: GradeBand.middle), isTrue);
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: g, tier: GradeBand.high), isTrue);
      }
    });

    test('학년 미설정 · prefs 없음은 모두 가능', () async {
      for (final t in GradeBand.values) {
        expect(GradeRewardPolicy.isWordTierEligible(userGrade: null, tier: t), isTrue);
        expect(GradeRewardPolicy.wordTierEligible(null, t), isTrue);
      }
      final prefs = await prefsWith({});
      for (final t in GradeBand.values) {
        expect(GradeRewardPolicy.wordTierEligible(prefs, t), isTrue);
      }
    });

    test('prefs(프로필 학년 id) 기준: e5 · m2 · h1', () async {
      final e = await prefsWith({StorageKeys.learnerSchoolGrade: 'e5'});
      expect(GradeRewardPolicy.wordTierEligible(e, GradeBand.elementary), isTrue);
      expect(GradeRewardPolicy.wordTierEligible(e, GradeBand.middle), isTrue);
      expect(GradeRewardPolicy.wordTierEligible(e, GradeBand.high), isTrue);

      final m = await prefsWith({StorageKeys.learnerSchoolGrade: 'm2'});
      expect(GradeRewardPolicy.wordTierEligible(m, GradeBand.elementary), isFalse);
      expect(GradeRewardPolicy.wordTierEligible(m, GradeBand.middle), isTrue);
      expect(GradeRewardPolicy.wordTierEligible(m, GradeBand.high), isTrue);

      final h = await prefsWith({StorageKeys.learnerSchoolGrade: 'h1'});
      expect(GradeRewardPolicy.wordTierEligible(h, GradeBand.elementary), isFalse);
      expect(GradeRewardPolicy.wordTierEligible(h, GradeBand.middle), isTrue);
      expect(GradeRewardPolicy.wordTierEligible(h, GradeBand.high), isTrue);
    });

    test('개발자(관리자) 계정은 학년과 무관하게 가능, 일반 계정은 고등 → 초급 불가', () async {
      final admin = await prefsWith({
        StorageKeys.learnerSchoolGrade: 'h3',
        StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      });
      for (final t in GradeBand.values) {
        expect(GradeRewardPolicy.wordTierEligible(admin, t), isTrue);
      }
      final normal = await prefsWith({StorageKeys.learnerSchoolGrade: 'h3'});
      expect(GradeRewardPolicy.wordTierEligible(normal, GradeBand.elementary), isFalse);
    });
  });

  group('영어 단어 S등급 구슬 · 중복 방지', () {
    test('같은 단어장 첫 S등급은 +1, 두 번째는 0 · 다른 단어장/단계는 따로', () async {
      final prefs = await prefsWith({});
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      final ctl = c.read(horongOrbControllerProvider.notifier);

      final key = GradeRewardPolicy.wordSOrbDedupeKey(GradeBand.middle, 'middle_emotion_verbs');
      expect(key, 'word_s_middle_middle_emotion_verbs');

      expect(
        await ctl.earn(HorongOrbRewards.wordSGrade, reason: HorongOrbRewards.wordSGradeReason, dedupeKey: key),
        isTrue,
      );
      expect(c.read(horongOrbControllerProvider).balance, HorongOrbRewards.wordSGrade);

      expect(
        await ctl.earn(HorongOrbRewards.wordSGrade, reason: HorongOrbRewards.wordSGradeReason, dedupeKey: key),
        isFalse,
      );
      expect(c.read(horongOrbControllerProvider).balance, HorongOrbRewards.wordSGrade);

      final other = GradeRewardPolicy.wordSOrbDedupeKey(GradeBand.high, 'high_h1_a');
      expect(
        await ctl.earn(HorongOrbRewards.wordSGrade, reason: HorongOrbRewards.wordSGradeReason, dedupeKey: other),
        isTrue,
      );
      expect(c.read(horongOrbControllerProvider).balance, 2 * HorongOrbRewards.wordSGrade);

      // 다시 열어도(저장 복원) 중복 키가 남아 있다.
      final raw = prefs.getString(StorageKeys.horongOrbWallet)!;
      final restored = HorongOrbWallet.fromMap(jsonDecode(raw));
      expect(restored.hasClaimed(key), isTrue);
      expect(restored.balance, 2);
    });
  });
}