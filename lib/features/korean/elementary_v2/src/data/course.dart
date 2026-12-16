/// 초1~2 국어 전체 코스: 단원 지도(docs/초12_국어_단원지도.md)와 같은 번호·순서.
library;

import 'chapter.dart';
import 'chapters_1_1.dart';
import 'chapters_1_2.dart';
import 'chapters_2_1.dart';
import 'chapters_2_2.dart';
import 'chapters_more.dart';
import 'chapters_plus.dart';

/// 한 학기 묶음 (예: 1학년 1학기 6단원).
class ElemKoTerm {
  const ElemKoTerm({required this.grade, required this.semester, required this.chapters, this.name, this.codeName});
  final int grade;
  final int semester;
  final List<ElemKoChapter> chapters;

  /// 학기가 아닌 묶음(예: 1·2학년 더하기)의 탭 이름.
  final String? name;
  final String? codeName;

  String get code => codeName ?? '$grade-$semester';
  String get label => name ?? '$grade학년 $semester학기';
  String get shortLabel => name ?? '$grade-$semester학기';
}

const List<ElemKoTerm> kElemKoTerms = [
  ElemKoTerm(grade: 1, semester: 1, chapters: [
    kSchoolHelloChapter, kJamoChapter, kSyllableChapter, kWordsChapter, kReadSentenceChapter, kMyFeelingsChapter,
  ]),
  ElemKoTerm(grade: 1, semester: 2, chapters: [
    kSignpostChapter, kEndMarksChapter, kForestPicnicChapter, kHelloChapter, kMessageChapter, kPictureClueChapter,
  ]),
  ElemKoTerm(grade: 2, semester: 1, chapters: [
    kStoryOrderChapter, kHonorificChapter, kConnectorChapter, kHeartLetterChapter, kPoemSongChapter, kAskAnswerChapter,
  ]),
  ElemKoTerm(grade: 2, semester: 2, chapters: [
    kMainIdeaChapter, kOpinionChapter, kImagineChapter, kShareFeelingChapter, kPolishChapter, kMyStoryBookChapter,
  ]),
];

/// 1·2학년 더하기 — 2022 개정 1~2학년군 성취기준 중 정규 24단원이 약하게 다룬 부분
/// (말차례·발표 자세·소리와 표기·소개하는 글·그림일기·매체)을 채운 6단원.
const ElemKoTerm kElemKoPlusTerm = ElemKoTerm(grade: 2, semester: 0, name: '1·2학년 더하기', codeName: 'P', chapters: [
  kTurnTalkChapter, kGoodPostureChapter, kSoundSpellChapter, kIntroduceChapter, kPictureDiaryChapter, kMediaFunChapter,
]);

/// 챕터 고르기에 보이는 초1~2 전체 탭(정규 4학기 + 더하기).
const List<ElemKoTerm> kElemKo12AllTerms = [...kElemKoTerms, kElemKoPlusTerm];

/// 모든 챕터(단원 지도 번호순, 24개).
final List<ElemKoChapter> kElemKoChapters = [for (final t in kElemKoTerms) ...t.chapters];

/// 단원 번호(예: `2-1-03`)로 챕터를 찾는다.
ElemKoChapter? elemKoChapterByCode(String unitCode) {
  for (final c in [...kElemKoChapters, ...kElemKoPlusTerm.chapters]) {
    if (c.unitCode == unitCode) return c;
  }
  return null;
}

/// 단원 카드 상태.
enum ElemKoUnitState { done, open, locked }

/// 학기 안에서는 앞 단원을 마치면 다음 단원이 열린다. 각 학기 첫 단원은 늘 열려 있다.
/// [completed]는 완료한 챕터 id 집합. [unlockAll]이면 잠금 없이 모두 연다(교사·복습용).
ElemKoUnitState elemKoUnitState(ElemKoTerm term, int index, Set<String> completed, {bool unlockAll = false}) {
  final ch = term.chapters[index];
  if (completed.contains(ch.id)) return ElemKoUnitState.done;
  if (unlockAll || index == 0) return ElemKoUnitState.open;
  return completed.contains(term.chapters[index - 1].id) ? ElemKoUnitState.open : ElemKoUnitState.locked;
}
