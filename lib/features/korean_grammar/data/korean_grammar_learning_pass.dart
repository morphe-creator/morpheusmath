/// 중등 국어문법 학습 자유이용권 (2026-12-04).
///
/// 국어 문법학습소(KG-)는 단원(장) 번호로 입장 요금을 매긴다. 1 · 2단원은 원래 무료라
/// 맛보기도 2단원이다. 이용권이 있으면 개념 · 연습의 하늘별 입장 요금이 면제된다.
///
/// 저장: 새 bool 키 [StorageKeys.koreanGrammarMiddleTreeOwned] (서버 `treePasses.koreanGrammarMiddle`)
/// 와 공용 학습 자유이용권 id(`learningPass:korean_grammar_mid:all`) 중 하나만 있어도 이용권으로 본다.
library;

import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';

/// 국어 문법 단원(장) 수. 레벨의 unitIndex 최댓값.
int koreanGrammarChapterCount() {
  var maxUnit = 1;
  for (final level in KoreanGrammarForest.allLevels) {
    if (level.unitIndex > maxUnit) maxUnit = level.unitIndex;
  }
  return maxUnit;
}

String koreanGrammarPassUnitId(int chapter) => 'u$chapter';

LearningPassSubject? _cached;

LearningPassSubject koreanGrammarMiddlePassSubject() {
  final hit = _cached;
  if (hit != null) return hit;
  final n = koreanGrammarChapterCount();
  final s = LearningPassSubject(
    id: 'korean_grammar_mid',
    title: '중등 국어문법',
    tier: LearningPassTier.middle,
    unitIds: [for (var i = 1; i <= n; i++) koreanGrammarPassUnitId(i)],
    unitTitles: {for (var i = 1; i <= n; i++) koreanGrammarPassUnitId(i): '$i단원'},
    freeUnitCount: 2,
    ledgerCategory: StarLedgerCategory.koreanGrammar,
    legacyFullPassStorageKey: StorageKeys.koreanGrammarMiddleTreeOwned,
  );
  _cached = s;
  return s;
}
