import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_unlock.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_learning_pass.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final lessonMasteryStoreProvider = Provider<LessonMasteryStore>(
  (ref) => LessonMasteryStore(ref.watch(sharedPreferencesProvider)),
);

/// 단계별 최고 성취 별과 통합사회·역사·비문학 트리자유이용권.
class LessonMasteryStore {
  LessonMasteryStore(this._prefs);

  final SharedPreferences _prefs;

  /// 최고 별을 갱신했을 때. 인자는 저장 키(과목|단원|단계).
  static void Function(String key)? onBestStarsChanged;

  /// 선생님 구독 또는 관리자 ([TeacherEntitlement.canUseTeacherTools]).
  bool get teacherToolsActive => TeacherEntitlement.canUseTeacherTools(
    AdminConfig.emailFromPrefs(_prefs),
    _prefs,
  );

  bool get socialInt1Owned =>
      _prefs.getBool(StorageKeys.socialInt1TreeOwned) ?? false;

  bool get socialInt2Owned =>
      _prefs.getBool(StorageKeys.socialInt2TreeOwned) ?? false;

  /// 새 사회교실(대화형 통합사회)의 학습 자유이용권으로 열렸는지.
  ///
  /// 전단원(`learningPass:social_integrated_reviewed_<책>:all`)이면 책 전체,
  /// 단원별 구매면 [levelId] 단원만 본다. 예전 bool 키는 [socialInt1Owned]·
  /// [socialInt2Owned]가 따로 본다. 새 이용권을 산 학생이 개념 정리에서
  /// 하늘별 9개를 다시 내지 않게 한다.
  bool ownsReviewedSocialIntegratedPass(int term, String? levelId) {
    final pass = LearningPassStore(_prefs);
    final subject = LearningPassSubject(
      id: 'social_integrated_reviewed_$term',
      title: '통합사회$term',
      tier: LearningPassTier.high,
      unitIds: [?levelId],
      legacyFullPassStorageKey: term == 1
          ? StorageKeys.socialInt1TreeOwned
          : StorageKeys.socialInt2TreeOwned,
    );
    if (pass.hasFullPass(subject)) return true;
    if (levelId == null) return false;
    return pass.boughtUnit(subject, levelId);
  }

  /// 중등 세계사(HST3-) 트리자유이용권.
  bool get historyWorldOwned =>
      _prefs.getBool(StorageKeys.historyWorldTreeOwned) ?? false;

  /// 중등한국사(HST2-) 트리자유이용권.
  bool get historyFoundationOwned =>
      _prefs.getBool(StorageKeys.historyFoundationTreeOwned) ?? false;

  /// 고등한국사(HST1-) 트리자유이용권.
  bool get historyStandardOwned =>
      _prefs.getBool(StorageKeys.historyStandardTreeOwned) ?? false;

  /// 비문학 훈련소(서양철학 계보) 트리자유이용권.
  bool get nonfictionOwned =>
      _prefs.getBool(StorageKeys.nonfictionTreeOwned) ?? false;

  /// 중등 국어문법 학습 자유이용권(전단원). bool 키 또는 공용 학습 자유이용권 id.
  bool get koreanGrammarMiddleOwned =>
      LearningPassStore(_prefs).hasFullPass(koreanGrammarMiddlePassSubject());

  /// 국어 문법 [levelId]의 단원이 학습 자유이용권(전단원 또는 그 단원)으로 열렸는지.
  bool ownsKoreanGrammarUnit(String? levelId) {
    final subject = koreanGrammarMiddlePassSubject();
    final pass = LearningPassStore(_prefs);
    if (pass.hasFullPass(subject)) return true;
    if (levelId == null) return false;
    final unit = KoreanGrammarForest.byId(levelId)?.unitIndex ?? 0;
    if (unit < 1) return false;
    return pass.boughtUnit(subject, koreanGrammarPassUnitId(unit));
  }

  /// 중등 국어문법 학습 자유이용권을 켠다(별은 화면에서 이미 냈다). 서버 필드도 함께 켠다.
  Future<void> markKoreanGrammarMiddleOwned() async {
    await _prefs.setBool(StorageKeys.koreanGrammarMiddleTreeOwned, true);
    await LearningPassStore(_prefs).grantFull(koreanGrammarMiddlePassSubject());
  }

  bool ownsHistoryTree(HistoryTree tree) => switch (tree) {
    HistoryTree.foundation => historyFoundationOwned,
    HistoryTree.standard => historyStandardOwned,
  };

  bool ownsHistoryTreeForLevel(String? levelId) {
    if (levelId == null) return false;
    if (levelId.startsWith('HST2-')) return historyFoundationOwned;
    if (levelId.startsWith('HST1-')) return historyStandardOwned;
    return false;
  }

  int historyTreeRedCost(HistoryTree tree) => switch (tree) {
    HistoryTree.foundation => StarEconomy.historyFoundationTreeRedCost,
    HistoryTree.standard => StarEconomy.historyStandardTreeRedCost,
  };

  bool ownsSocialTree(LessonTrack track, {String? levelId}) => switch (track) {
    LessonTrack.socialInt1 =>
      socialInt1Owned || ownsReviewedSocialIntegratedPass(1, levelId),
    LessonTrack.socialInt2 =>
      socialInt2Owned || ownsReviewedSocialIntegratedPass(2, levelId),
    LessonTrack.historyWorld => historyWorldOwned,
    LessonTrack.history => ownsHistoryTreeForLevel(levelId),
    LessonTrack.nonfiction => nonfictionOwned,
    LessonTrack.stagedReading => nonfictionOwned,
    LessonTrack.koreanGrammar => ownsKoreanGrammarUnit(levelId),
    _ => false,
  };

  bool ownsEnglishTree(GrammarMapTab tab) => switch (tab) {
        GrammarMapTab.sentenceCore =>
          _prefs.getBool(StorageKeys.englishGrammarCoreTreeOwned) ?? false,
        GrammarMapTab.modifiers =>
          _prefs.getBool(StorageKeys.englishGrammarModifiersTreeOwned) ?? false,
        GrammarMapTab.applications => _prefs
                .getBool(StorageKeys.englishGrammarApplicationsTreeOwned) ??
            false,
      };

  Future<bool> purchaseEnglishTree(
    GrammarMapTab tab,
    GamificationRepository wallet,
  ) async {
    if (ownsEnglishTree(tab)) return true;
    final ok = await wallet.spendStars(
      StarKind.red,
      tab.treePassRedCost,
      category: StarLedgerCategory.enGrammar,
      labelKo: '${tab.labelKo} 영문법 학습 자유이용권',
      contentId: 'EN-GRAMMAR-${tab.treePassStorageSuffix.toUpperCase()}-TREE',
    );
    if (!ok) return false;
    final key = switch (tab) {
      GrammarMapTab.sentenceCore => StorageKeys.englishGrammarCoreTreeOwned,
      GrammarMapTab.modifiers => StorageKeys.englishGrammarModifiersTreeOwned,
      GrammarMapTab.applications =>
        StorageKeys.englishGrammarApplicationsTreeOwned,
    };
    await _prefs.setBool(key, true);
    return true;
  }

  /// 국어 어휘학습소 학년별 트리 이용권을 가졌는지.
  bool ownsKoreanVocabularyTree(KoreanVocabularyTrainingBand band) =>
      _prefs.getBool(band.treePassStorageKey) ?? false;

  /// 국어 어휘 학년 트리 이용권을 만능별로 산다. 이미 있으면 별을 쓰지 않는다.
  Future<bool> purchaseKoreanVocabularyTree(
    KoreanVocabularyTrainingBand band,
    GamificationRepository wallet,
  ) async {
    if (ownsKoreanVocabularyTree(band)) return true;
    final ok = await wallet.spendStars(
      StarKind.red,
      band.treePassRedCost,
      category: StarLedgerCategory.other,
      labelKo: '국어 어휘 ${band.title} 학습 자유이용권',
      contentId: 'KOREAN-VOCAB-${band.name.toUpperCase()}-TREE',
    );
    if (!ok) return false;
    await _prefs.setBool(band.treePassStorageKey, true);
    return true;
  }

  Map<String, int> _read() {
    final raw = _prefs.getString(StorageKeys.lessonBestStarsV1);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, int>{};
      for (final entry in decoded.entries) {
        final stars = (entry.value as num?)?.toInt();
        if (stars == null) continue;
        out[entry.key.toString()] = stars.clamp(0, 3);
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _write(Map<String, int> scores) {
    return _prefs.setString(StorageKeys.lessonBestStarsV1, jsonEncode(scores));
  }

  static String key(LessonTrack track, String chapterKey, LessonStage stage) =>
      '${track.name}|$chapterKey|${stage.name}';

  /// 저장 내용의 복사본. 이전 작업이 기존 키를 읽을 때 쓴다.
  Map<String, int> snapshot() => Map<String, int>.from(_read());

  /// 기록이 없으면 null. 0은 풀어 보고 별을 못 딴 상태다.
  int? bestStars(LessonTrack track, String chapterKey, LessonStage stage) {
    return _read()[key(track, chapterKey, stage)];
  }

  /// 더 높은 별만 남긴다. 나중에 덜 맞아도 3별 재입장 면제는 유지된다.
  Future<void> recordBest({
    required LessonTrack track,
    required String chapterKey,
    required LessonStage stage,
    required int stars,
  }) async {
    final next = stars.clamp(0, 3);
    final all = _read();
    final id = key(track, chapterKey, stage);
    final previous = all[id];
    if (previous != null && previous >= next) return;
    all[id] = next;
    await _write(all);
    onBestStarsChanged?.call(id);
  }

  Future<bool> purchaseSocialTree(
    LessonTrack track,
    GamificationRepository wallet,
  ) async {
    if (track == LessonTrack.historyWorld) {
      if (historyWorldOwned) return true;
      final ok = await wallet.spendStars(
        StarKind.red,
        StarEconomy.curriculumTreePassRedCost,
        category: StarLedgerCategory.historyLesson,
        labelKo: '중등 세계사 학습 자유이용권',
        contentId: 'HST3-TREE',
      );
      if (!ok) return false;
      await _prefs.setBool(StorageKeys.historyWorldTreeOwned, true);
      return true;
    }
    if (track != LessonTrack.socialInt1 && track != LessonTrack.socialInt2) {
      return false;
    }
    if (ownsSocialTree(track)) return true;
    final int1 = track == LessonTrack.socialInt1;
    final ok = await wallet.spendStars(
      StarKind.red,
      StarEconomy.socialTreePassRedCost,
      category: StarLedgerCategory.socialLesson,
      labelKo: int1 ? '통합사회1 학습 자유이용권' : '통합사회2 학습 자유이용권',
      contentId: int1 ? 'INT1-TREE' : 'INT2-TREE',
    );
    if (!ok) return false;
    await _prefs.setBool(
      int1 ? StorageKeys.socialInt1TreeOwned : StorageKeys.socialInt2TreeOwned,
      true,
    );
    return true;
  }

  /// 비문학 훈련소 트리자유이용권을 만능별로 산다. 이미 있으면 별을 쓰지 않는다.
  Future<bool> purchaseNonfictionTree(GamificationRepository wallet) async {
    if (nonfictionOwned) return true;
    final ok = await wallet.spendStars(
      StarKind.red,
      StarEconomy.nonfictionTreePassRedCost,
      category: StarLedgerCategory.nonfictionLesson,
      labelKo: NonfictionLabels.treePass,
      contentId: 'PH-TREE',
    );
    if (!ok) return false;
    await _prefs.setBool(StorageKeys.nonfictionTreeOwned, true);
    return true;
  }

  /// 중등한국사 또는 고등한국사 트리자유이용권을 만능별로 산다. 이미 있으면 별을 쓰지 않는다.
  Future<bool> purchaseHistoryTree(
    HistoryTree tree,
    GamificationRepository wallet,
  ) async {
    if (ownsHistoryTree(tree)) return true;
    final ok = await wallet.spendStars(
      StarKind.red,
      historyTreeRedCost(tree),
      category: StarLedgerCategory.historyLesson,
      labelKo: '${tree.titleKo} 학습 자유이용권',
      contentId: switch (tree) {
        HistoryTree.foundation => 'HST2-TREE',
        HistoryTree.standard => 'HST1-TREE',
      },
    );
    if (!ok) return false;
    await _prefs.setBool(
      switch (tree) {
        HistoryTree.foundation => StorageKeys.historyFoundationTreeOwned,
        HistoryTree.standard => StorageKeys.historyStandardTreeOwned,
      },
      true,
    );
    return true;
  }

  List<String> _elemLabOwned() => List<String>.from(
    _prefs.getStringList(StorageKeys.elemLabTreeOwnedIds) ?? const <String>[],
  );

  /// 수학학습소 소단원 트리 이용권을 가졌는지.
  bool ownsElemLabTree(String treeId) {
    final id = treeId.trim();
    if (id.isEmpty) return false;
    return _elemLabOwned().contains(id);
  }

  /// [treeIds]를 모두 가졌는지. 목록이 비면 false.
  bool ownsAllElemLabTrees(Iterable<String> treeIds) {
    final ids = [for (final raw in treeIds) raw.trim()].where((e) => e.isNotEmpty).toList();
    if (ids.isEmpty) return false;
    final owned = _elemLabOwned().toSet();
    return ids.every(owned.contains);
  }

  List<String> elemLabOwnedTreeIds() => _elemLabOwned();

  /// 서버 복원 등에서 이용권 id를 합친다. 별을 쓰지 않는다.
  Future<void> addElemLabOwnedTreeIds(Iterable<String> ids) async {
    final next = _elemLabOwned();
    var changed = false;
    for (final raw in ids) {
      final id = raw.trim();
      if (id.isEmpty || next.contains(id)) continue;
      next.add(id);
      changed = true;
    }
    if (changed) {
      await _prefs.setStringList(StorageKeys.elemLabTreeOwnedIds, next);
    }
  }

  /// 수학학습소 소단원 트리 이용권을 만능별로 산다. 이미 있으면 별을 쓰지 않는다.
  Future<bool> purchaseElemLabTree({
    required String treeId,
    required String title,
    required int grade,
    required GamificationRepository wallet,
  }) async {
    final id = treeId.trim();
    if (id.isEmpty) return false;
    if (ownsElemLabTree(id)) return true;
    final cost = StarEconomy.elemLabTreePassRedCost(grade);
    final ok = await wallet.spendStars(
      StarKind.red,
      cost,
      category: StarLedgerCategory.mathLesson,
      labelKo: '수학학습소 「$title」 학습 자유이용권',
      contentId: 'ELEM-LAB-TREE-$id',
    );
    if (!ok) return false;
    final next = _elemLabOwned();
    if (!next.contains(id)) next.add(id);
    await _prefs.setStringList(StorageKeys.elemLabTreeOwnedIds, next);
    return true;
  }

  bool conceptCharged(String treeId) =>
      (_prefs.getStringList(StorageKeys.elemLabConceptChargedIds) ??
              const <String>[])
          .contains(treeId);

  Future<void> markConceptCharged(String treeId) async {
    final id = treeId.trim();
    if (id.isEmpty) return;
    final cur = List<String>.from(
      _prefs.getStringList(StorageKeys.elemLabConceptChargedIds) ??
          const <String>[],
    );
    if (cur.contains(id)) return;
    cur.add(id);
    await _prefs.setStringList(StorageKeys.elemLabConceptChargedIds, cur);
  }
}

/// 앱 루트에 [ProviderScope]가 없으면 null. 위젯 테스트가 범위를 안 감싸도 빌드는 된다.
ProviderContainer? lessonContainerOf(BuildContext context) {
  try {
    return ProviderScope.containerOf(context, listen: false);
  } on StateError {
    return null;
  }
}
