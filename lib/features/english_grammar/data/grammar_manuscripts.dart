/// 앱에 반영한 영어 문법 Word 원고.
/// 원본 폴더: docs/english_grammar/applied_manuscripts
/// 복사 스크립트: tool/copy_english_grammar_manuscripts.js
/// pubspec.yaml assets 에 이 폴더가 있어야 워드 받기가 원고 바이트를 실어 나른다.
library;

import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

const grammarManuscriptAssetDir = 'docs/english_grammar/applied_manuscripts';

const grammarManuscriptFamilies = <String>{
  'E-GR-B-00',
  'E-GR-B-01',
  'E-GR-B-01B',
  'E-GR-B-ART',
  'E-GR-B-ARTB',
  'E-GR-B-NOUN',
  'E-GR-B-FIVE',
  'E-GR-B-PREP',
  'E-GR-B-QTY',
  'E-GR-B-02',
  'E-GR-B-03',
  'E-GR-B-04',
  'E-GR-B-05',
  'E-GR-B-06',
  'E-GR-B-07',
  'E-GR-B-08',
  'E-GR-B-08B',
  'E-GR-B-09',
  'E-GR-B-10',
  'E-GR-B-10B',
  'E-GR-B-11',
  'E-GR-B-11B',
  'E-GR-B-11C',
  'E-GR-B-11D',
  'E-GR-B-11E',
  'E-GR-B-12',
  'E-GR-B-13',
  'E-GR-B-14',
  'E-GR-B-14B',
  'E-GR-B-14C',
  'E-GR-B-14D',
  'E-GR-B-14E',
  'E-GR-B-15',
  'E-GR-B-15B',
  'E-GR-B-17',
  'E-GR-B-18',
  'E-GR-B-19',
  'E-GR-B-20',
  'E-GR-B-20B',
  'E-GR-B-20C',
  'E-GR-B-21',
  'E-GR-B-21B',
  'E-GR-B-21C',
  'E-GR-B-21D',
  'E-GR-B-21E',
  'E-GR-D-46',
  'E-GR-D-47',
  'E-GR-D-48',
  'E-GR-D-48B',
  'E-GR-D-49',
  'E-GR-D-49B',
  'E-GR-D-49C',
  'E-GR-D-50',
  'E-GR-D-51',
  'E-GR-D-52',
  'E-GR-D-52B',
  'E-GR-D-52C',
  'E-GR-D-52D',
  'E-GR-D-52E',
  'E-GR-D-52F',
  'E-GR-D-52G',
  'E-GR-D-52H',
  'E-GR-D-52I',
  'E-GR-D-52J',
  'E-GR-D-52K',
  'E-GR-D-52L',
  'E-GR-D-52M',
  'E-GR-D-52N',
  'E-GR-D-52O',
  'E-GR-D-52P',
  'E-GR-D-52Q',
  'E-GR-D-52R',
  'E-GR-D-52S',
  'E-GR-D-52T',
  'E-GR-D-52U',
  'E-GR-D-52V',
  'E-GR-D-52W',
  'E-GR-D-52X',
  'E-GR-D-52Y',
  'E-GR-D-52Z',
  'E-GR-D-53',
  'E-GR-D-53B',
  'E-GR-D-53C',
  'E-GR-D-54',
  'E-GR-D-54B',
  'E-GR-D-55',
  'E-GR-D-56',
  'E-GR-D-57',
  'E-GR-D-57B',
  'E-GR-D-58',
  'E-GR-D-58B',
  'E-GR-D-59',
  'E-GR-D-59B',
};

String grammarManuscriptFamilyOf(String levelId) =>
    grammarLevelFamilyId(levelId);

bool grammarHasAppliedManuscript(String levelId) =>
    grammarManuscriptFamilies.contains(grammarManuscriptFamilyOf(levelId));

String? grammarManuscriptAssetPath(String levelId) {
  final family = grammarManuscriptFamilyOf(levelId);
  if (!grammarManuscriptFamilies.contains(family)) return null;
  return '$grammarManuscriptAssetDir/$family.docx';
}

/// 서버 파일(Storage). 경로: content/english_grammar/egr/{family}/{family}_concept.{pdf|docx}
/// 서버 Word는 저작권 바닥글을 미리 넣은 판이다.
ContentFile? grammarManuscriptContent(
  String levelId,
  String ext, {
  String? displayStem,
  String? title,
}) {
  final family = grammarManuscriptFamilyOf(levelId);
  if (!grammarManuscriptFamilies.contains(family)) return null;
  final fileId = '${family}_concept';
  return ContentFile(
    fileId: fileId,
    ext: ext,
    remotePath: 'content/english_grammar/egr/$family/$fileId.$ext',
    displayName: '${displayStem ?? family}.$ext',
    title: title ?? family,
  );
}
