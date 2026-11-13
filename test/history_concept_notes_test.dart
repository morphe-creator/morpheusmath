import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_concept_notes.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_map_eras.dart';

void main() {
  final colonial = HistoryTree.standard.zoneIdsForMapEra(HistoryMapEra.colonial);

  test('고등한국사 일제 강점기 단원이 모두 개념정리 Word와 연결된다', () {
    expect(colonial, isNotEmpty);
    for (final zone in colonial) {
      final path = historyConceptNoteAssetPath(zone);
      expect(path, isNotNull, reason: '$zone 매핑 없음');
      expect(File(path!).existsSync(), isTrue, reason: '$path 파일 없음');
    }
  });

  test('고등한국사 광복 이후 단원이 모두 개념정리 Word와 연결된다', () {
    final hs = HistoryTree.standard
        .zoneIdsForMapEra(HistoryMapEra.contemporary)
        .where((z) => z.startsWith('hs-'))
        .toList();
    expect(hs, isNotEmpty);
    for (final zone in hs) {
      final path = historyConceptNoteAssetPath(zone);
      expect(path, isNotNull, reason: '$zone 매핑 없음');
      expect(File(path!).existsSync(), isTrue, reason: '$path 파일 없음');
    }
  });

  test('고등한국사 근대 단원이 모두 개념정리 Word와 연결된다', () {
    final hs = HistoryTree.standard
        .zoneIdsForMapEra(HistoryMapEra.modern)
        .where((z) => z.startsWith('hs-'))
        .toList();
    expect(hs, isNotEmpty);
    for (final zone in hs) {
      final path = historyConceptNoteAssetPath(zone);
      expect(path, isNotNull, reason: '$zone 매핑 없음');
      expect(File(path!).existsSync(), isTrue, reason: '$path 파일 없음');
    }
  });

  test('고등한국사 전근대(선사·삼국·고려·조선) 단원이 모두 개념정리 Word와 연결된다', () {
    final hs = [
      HistoryMapEra.prehistory,
      HistoryMapEra.threeKingdoms,
      HistoryMapEra.goryeo,
      HistoryMapEra.joseon,
    ]
        .expand(HistoryTree.standard.zoneIdsForMapEra)
        .where((z) => z.startsWith('hs-'))
        .toList();
    expect(hs, isNotEmpty);
    for (final zone in hs) {
      final path = historyConceptNoteAssetPath(zone);
      expect(path, isNotNull, reason: '$zone 매핑 없음');
      expect(File(path!).existsSync(), isTrue, reason: '$path 파일 없음');
    }
  });

  test('고등한국사 61개 단원이 모두 연결된다', () {
    final hs = HistoryMapEra.values
        .expand(HistoryTree.standard.zoneIdsForMapEra)
        .where((z) => z.startsWith('hs-'))
        .toSet();
    expect(hs.length, 61);
    expect(historyConceptNoteFiles.keys.toSet(), hs);
  });

  test('차시·레벨 id도 단원 파일로 연결된다', () {
    expect(historyConceptNoteZoneOf('HST1-311-01-T'), 'hs-311');
    expect(historyHasConceptNote('HST1-362-03-P'), isTrue);
    expect(historyHasConceptNote('HST1-471-02-M'), isTrue);
    expect(historyHasConceptNote('HST1-211-01-T'), isTrue);
    expect(historyHasConceptNote('HST1-111-01-T'), isTrue);
    expect(historyHasConceptNote('HST2-611-01-T'), isFalse);
  });

  test('개념정리 폴더가 pubspec 자산에 등록되어 있다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- $historyConceptNoteAssetDir/'), isTrue);
  });
}
