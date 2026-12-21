/// 프로필 합성용 에셋 카탈로그 (학생 / 선생 분리).
class ProfileAssetItem {
  const ProfileAssetItem({
    required this.id,
    required this.labelKo,
    required this.assetPath,
  });

  final String id;
  final String labelKo;
  final String assetPath;
}

abstract final class ProfileCatalog {
  static const charactersRoot = 'assets/image/profile/characters/';
  static const backgroundsRoot = 'assets/image/profile/backgrounds/';
  static const framesRoot = 'assets/image/profile/frames/';
  static const teachersRoot = 'assets/image/profile/teachers/';

  /// 학생 온보딩·로비용 캐릭터 (투명 PNG).
  static const characters = <ProfileAssetItem>[
    ProfileAssetItem(
      id: 'ordinary_boy',
      labelKo: '평범한 소년',
      assetPath: '${charactersRoot}ordinary_boy.webp',
    ),
    ProfileAssetItem(
      id: 'ordinary_girl',
      labelKo: '평범한 소녀',
      assetPath: '${charactersRoot}ordinary_girl.webp',
    ),
    ProfileAssetItem(
      id: 'athletic_boy',
      labelKo: '운동소년',
      assetPath: '${charactersRoot}athletic_boy.webp',
    ),
    ProfileAssetItem(
      id: 'bookworm_boy',
      labelKo: '책벌레',
      assetPath: '${charactersRoot}bookworm_boy.webp',
    ),
    ProfileAssetItem(
      id: 'handsome_boy',
      labelKo: '잘생긴 소년',
      assetPath: '${charactersRoot}handsome_boy.webp',
    ),
    ProfileAssetItem(
      id: 'model_boy',
      labelKo: '모델 소년',
      assetPath: '${charactersRoot}model_boy.webp',
    ),
    ProfileAssetItem(
      id: 'pretty_girl',
      labelKo: '예쁜 소녀',
      assetPath: '${charactersRoot}pretty_girl.webp',
    ),
    ProfileAssetItem(
      id: 'idol_girl',
      labelKo: '아이돌',
      assetPath: '${charactersRoot}idol_girl.webp',
    ),
    ProfileAssetItem(
      id: 'leader_girl',
      labelKo: '리더 소녀',
      assetPath: '${charactersRoot}leader_girl.webp',
    ),
    ProfileAssetItem(
      id: 'model_girl',
      labelKo: '모델 소녀',
      assetPath: '${charactersRoot}model_girl.webp',
    ),
    ProfileAssetItem(
      id: 'artsy_girl',
      labelKo: '감성 소녀',
      assetPath: '${charactersRoot}artsy_girl.webp',
    ),
    ProfileAssetItem(
      id: 'hamster',
      labelKo: '햄스터',
      assetPath: '${charactersRoot}hamster.webp',
    ),
    // 2026-10 추가 (기존 id·순서 유지, 뒤에만 덧붙임).
    ProfileAssetItem(
      id: 'rabbit_student',
      labelKo: '토끼학생',
      assetPath: '${charactersRoot}rabbit_student.webp',
    ),
    ProfileAssetItem(
      id: 'fox_student',
      labelKo: '여우학생',
      assetPath: '${charactersRoot}fox_student.webp',
    ),
  ];

  static const backgrounds = <ProfileAssetItem>[
    ProfileAssetItem(
      id: 'campus_sky',
      labelKo: '캠퍼스 하늘',
      assetPath: '${backgroundsRoot}bg_campus_sky.webp',
    ),
    ProfileAssetItem(
      id: 'hallway_sun',
      labelKo: '햇살 복도',
      assetPath: '${backgroundsRoot}bg_hallway_sun.webp',
    ),
    ProfileAssetItem(
      id: 'library',
      labelKo: '도서관',
      assetPath: '${backgroundsRoot}bg_library.webp',
    ),
    ProfileAssetItem(
      id: 'rainy_classroom',
      labelKo: '비 오는 교실',
      assetPath: '${backgroundsRoot}bg_rainy_classroom.webp',
    ),
    ProfileAssetItem(
      id: 'rooftop_sunset',
      labelKo: '옥상 노을',
      assetPath: '${backgroundsRoot}bg_rooftop_sunset.webp',
    ),
    ProfileAssetItem(
      id: 'science_lab',
      labelKo: '과학실',
      assetPath: '${backgroundsRoot}bg_science_lab.webp',
    ),
    // 2026-10 추가 (기존 id·순서 유지, 뒤에만 덧붙임).
    ProfileAssetItem(
      id: 'spring_gate',
      labelKo: '벚꽃 교문',
      assetPath: '${backgroundsRoot}bg_spring_gate.webp',
    ),
    ProfileAssetItem(
      id: 'music_room',
      labelKo: '음악실',
      assetPath: '${backgroundsRoot}bg_music_room.webp',
    ),
    ProfileAssetItem(
      id: 'starry_night',
      labelKo: '별빛 운동장',
      assetPath: '${backgroundsRoot}bg_starry_night.webp',
    ),
  ];

  /// 정식 액자: frame_from_draft_23 (2:3 네이비+실버).
  static const frames = <ProfileAssetItem>[
    ProfileAssetItem(
      id: 'draft_23',
      labelKo: '네이비 실버',
      assetPath: '${framesRoot}frame_from_draft_23.webp',
    ),
    ProfileAssetItem(
      id: 'blue_mid',
      labelKo: '블루 미드',
      assetPath: '${framesRoot}frame_blue_mid_cyan.png',
    ),
    // 2026-10 추가 (기존 id·순서 유지, 뒤에만 덧붙임).
    ProfileAssetItem(
      id: 'warm_wood',
      labelKo: '원목',
      assetPath: '${framesRoot}frame_warm_wood.webp',
    ),
    ProfileAssetItem(
      id: 'pastel_star',
      labelKo: '파스텔 별',
      assetPath: '${framesRoot}frame_pastel_star.webp',
    ),
    ProfileAssetItem(
      id: 'classic_gold',
      labelKo: '클래식 골드',
      assetPath: '${framesRoot}frame_classic_gold.webp',
    ),
  ];

  /// 선생 프로필용 (학생 온보딩 선택지에 넣지 않음).
  static const teachers = <ProfileAssetItem>[
    ProfileAssetItem(
      id: 'teacher_male_suit',
      labelKo: '수트 선생님',
      assetPath: '${teachersRoot}teacher_male_suit.webp',
    ),
    ProfileAssetItem(
      id: 'teacher_male_cardigan',
      labelKo: '가디건 선생님',
      assetPath: '${teachersRoot}teacher_male_cardigan.webp',
    ),
    ProfileAssetItem(
      id: 'teacher_female_formal',
      labelKo: '포멀 선생님',
      assetPath: '${teachersRoot}teacher_female_formal.webp',
    ),
    ProfileAssetItem(
      id: 'teacher_female_soft',
      labelKo: '소프트 선생님',
      assetPath: '${teachersRoot}teacher_female_soft.webp',
    ),
  ];

  static const defaultCharacterId = 'ordinary_boy';
  static const defaultBackgroundId = 'campus_sky';
  static const defaultFrameId = 'draft_23';

  static ProfileAssetItem? characterById(String? id) {
    if (id == null) return null;
    for (final c in characters) {
      if (c.id == id) return c;
    }
    for (final t in teachers) {
      if (t.id == id) return t;
    }
    return null;
  }

  static ProfileAssetItem? backgroundById(String? id) {
    if (id == null) return null;
    for (final b in backgrounds) {
      if (b.id == id) return b;
    }
    return null;
  }

  static ProfileAssetItem? frameById(String? id) {
    if (id == null) return null;
    for (final f in frames) {
      if (f.id == id) return f;
    }
    return null;
  }
}
