/// 역사학습소 두 줄기. 중등한국사 / 고등한국사.
enum HistoryTree {
  /// 중등한국사
  foundation,
  /// 고등한국사
  standard,
}

/// 연표와 같은 시대 묶음. 맵 필터·배경에 사용.
enum HistoryEra {
  prehistory,
  gojoseon,
  threeKingdoms,
  northSouth,
  goryeo,
  joseonEarly,
  joseonLate,
  openPort,
  independence,
  republic,
}

extension HistoryEraX on HistoryEra {
  String get titleKo => switch (this) {
        HistoryEra.prehistory => '선사',
        HistoryEra.gojoseon => '고조선·여러 나라',
        HistoryEra.threeKingdoms => '삼국',
        HistoryEra.northSouth => '남북국',
        HistoryEra.goryeo => '고려',
        HistoryEra.joseonEarly => '조선 전기',
        HistoryEra.joseonLate => '양난·조선 후기',
        HistoryEra.openPort => '개항·대한제국',
        HistoryEra.independence => '독립 운동',
        HistoryEra.republic => '광복·대한민국',
      };

  String get backdropAsset => switch (this) {
        HistoryEra.prehistory => 'assets/image/history/paleolithic_camp.webp',
        HistoryEra.gojoseon => 'assets/image/history/wanggeom_siege.webp',
        HistoryEra.threeKingdoms => 'assets/image/history/goguryeo_sasindo.webp',
        HistoryEra.northSouth => 'assets/image/history/seokguram.webp',
        HistoryEra.goryeo => 'assets/image/history/wanggeon_court.webp',
        HistoryEra.joseonEarly => 'assets/image/history/hanyang_cheon.webp',
        HistoryEra.joseonLate => 'assets/image/history/jinpo_cannon.webp',
        HistoryEra.openPort => 'assets/image/history/sampo_muyokso.webp',
        HistoryEra.independence => 'assets/image/history/era_independence.webp',
        HistoryEra.republic => 'assets/image/history/era_republic.webp',
      };
}

extension HistoryTreeX on HistoryTree {
  String get titleKo => switch (this) {
        HistoryTree.foundation => '중등한국사',
        HistoryTree.standard => '고등한국사',
      };

  String get subtitleKo => switch (this) {
        HistoryTree.foundation => '중등 통사. 시기와 생활을 먼저 고정합니다.',
        HistoryTree.standard => '고1 한국사. 같은 시대를 제도와 사료로 깊게 봅니다.',
      };

  List<HistoryEra> get eras => switch (this) {
        HistoryTree.foundation => const [
            HistoryEra.prehistory,
            HistoryEra.gojoseon,
            HistoryEra.threeKingdoms,
            HistoryEra.northSouth,
            HistoryEra.goryeo,
            HistoryEra.joseonEarly,
            HistoryEra.joseonLate,
            HistoryEra.openPort,
            HistoryEra.independence,
            HistoryEra.republic,
          ],
        HistoryTree.standard => const [
            HistoryEra.threeKingdoms,
            HistoryEra.goryeo,
            HistoryEra.joseonEarly,
            HistoryEra.openPort,
            HistoryEra.independence,
            HistoryEra.republic,
          ],
      };

  List<String> get zoneIds => switch (this) {
        HistoryTree.foundation => const [
            'h2-111',
            'h2-112',
            'h2-121',
            'h2-122',
            'h2-131',
            'h2-211',
            'h2-212',
            'h2-221',
            'h2-222',
            'h2-231',
            'h2-311',
            'h2-312',
            'h2-313',
            'h2-321',
            'h2-322',
            'h2-331',
            'h2-332',
            'h2-341',
            'h2-411',
            'h2-421',
            'h2-431',
            'h2-441',
            'h2-442',
            'h2-511',
            'h2-512',
            'h2-521',
            'h2-522',
            'h2-531',
            'h2-611',
            'h2-614',
            'h2-615',
            'h2-616',
            'h2-612',
            'h2-621',
            'h2-613',
            'h2-622',
            'h2-631',
            'h2-632',
            'h2-633',
            'h2-641',
            'h2-642',
          ],
        HistoryTree.standard => const [
            'hs-111',
            'hs-112',
            'hs-113',
            'hs-114',
            'hs-121',
            'hs-131',
            'hs-132',
            'hs-133',
            'hs-134',
            'hs-141',
            'hs-142',
            'hs-143',
            'hs-151',
            'hs-152',
            'hs-153',
            'hs-154',
            'hs-155',
            'hs-161',
            'hs-162',
            'hs-211',
            'hs-221',
            'hs-222',
            'hs-223',
            'hs-231',
            'hs-232',
            'hs-233',
            'hs-234',
            'hs-241',
            'hs-242',
            'hs-243',
            'hs-244',
            'hs-251',
            'hs-252',
            'hs-261',
            'hs-311',
            'hs-312',
            'hs-321',
            'hs-322',
            'hs-323',
            'hs-331',
            'hs-332',
            'hs-333',
            'hs-341',
            'hs-342',
            'hs-343',
            'hs-351',
            'hs-361',
            'hs-362',
            'hs-411',
            'hs-412',
            'hs-421',
            'hs-422',
            'hs-431',
            'hs-441',
            'hs-442',
            'hs-443',
            'hs-451',
            'hs-452',
            'hs-453',
            'hs-461',
            'hs-471',
          ],
      };

  List<String> zoneIdsForEra(HistoryEra era) {
    if (this == HistoryTree.standard && era == HistoryEra.threeKingdoms) {
      return zoneIds
          .where((id) => id.startsWith('hs-11') || id.startsWith('hs-12'))
          .toList();
    }
    if (this == HistoryTree.standard && era == HistoryEra.goryeo) {
      return zoneIds
          .where((id) => id.startsWith('hs-13') || id.startsWith('hs-14'))
          .toList();
    }
    if (this == HistoryTree.standard && era == HistoryEra.joseonEarly) {
      return zoneIds
          .where((id) => id.startsWith('hs-15') || id.startsWith('hs-16'))
          .toList();
    }
    if (this == HistoryTree.standard && era == HistoryEra.openPort) {
      return zoneIds.where((id) => id.startsWith('hs-2')).toList();
    }
    if (this == HistoryTree.standard && era == HistoryEra.independence) {
      return zoneIds.where((id) => id.startsWith('hs-3')).toList();
    }
    if (this == HistoryTree.standard && era == HistoryEra.republic) {
      return zoneIds.where((id) => id.startsWith('hs-4')).toList();
    }

    // 중등: h2-XYZ → X=대단원, Y=중단원
    bool match(String id) {
      if (!id.startsWith('h2-') || id.length < 6) return false;
      final unit = int.tryParse(id[3]);
      final mid = int.tryParse(id[4]);
      if (unit == null || mid == null) return false;
      return switch (era) {
        HistoryEra.prehistory => id == 'h2-111',
        HistoryEra.gojoseon => id == 'h2-112',
        HistoryEra.threeKingdoms => unit == 1 && mid >= 2,
        HistoryEra.northSouth => unit == 2,
        HistoryEra.goryeo => unit == 3,
        HistoryEra.joseonEarly => unit == 4 && mid <= 3,
        HistoryEra.joseonLate => (unit == 4 && mid >= 4) || unit == 5,
        HistoryEra.openPort => _h2OpenPort.contains(id),
        HistoryEra.independence => _h2Colonial.contains(id),
        HistoryEra.republic =>
          unit == 6 && !_h2OpenPort.contains(id) && !_h2Colonial.contains(id),
      };
    }

    return [for (final id in zoneIds) if (match(id)) id];
  }
}

/// 중등 근대(개항기) 단원.
const _h2OpenPort = {'h2-611', 'h2-614', 'h2-615'};

/// 중등 일제 강점기 단원.
const _h2Colonial = {'h2-616', 'h2-612', 'h2-621'};
