abstract final class StorageKeys {
  static const localeCode = 'locale_code';
  static const vibrationEnabled = 'vibration_enabled';
  static const backgroundMusicEnabled = 'background_music_enabled';
  static const backgroundMusicVolume = 'background_music_volume';
  static const hollongTtsVolume = 'hollong_tts_volume';
  static const studentTtsVolume = 'student_tts_volume';
  static const narratorTtsVolume = 'narrator_tts_volume';

  /// 초등 학습소 읽어주기. 기존 `ElemProgressStore` 키 이름을 그대로 쓴다.
  static const elemReadAloudEnabled = 'elem_course_v1:read_aloud';

  /// 발음 연습에서 보기를 처음 누를 때 그 소리를 들을지.
  static const hangulChoicePreview = 'hangul_choice_preview';
  static const hangulSpeechRate = 'hangul_speech_rate';
  static const soundEffectsEnabled = 'sound_effects_enabled';
  static const soundEffectsVolume = 'sound_effects_volume';
  static const contentFontScale = 'content_font_scale';
  static const passagePanelFontScale = 'passage_panel_font_scale';
  static const optionPanelFontScale = 'option_panel_font_scale';
  static const vocabReinforcementFontScale = 'vocab_reinforcement_font_scale';

  /// 吏臾몃텇???ㅻⅨ履??댁꽕) ?⑤꼸 湲??諛곗쑉 80%~150%
  static const analysisPanelFontScale = 'analysis_panel_font_scale';
  static const wordStudyFontScale = 'word_study_font_scale';

  /// ?곗궛 ???移좏뙋(?댁쫰) 湲??諛곗쑉 50%~150%
  static const mathQuizFontScale = 'math_quiz_font_scale';

  /// ?곗궛 ?ㅽ궗?몃━ ?몃뱶 湲??諛곗쑉 80%~150%
  static const mathSkillTreeFontScale = 'math_skill_tree_font_scale';

  /// 별관 수학·한글 놀이 보기 글자 배율 70%~200%.
  static const annexChoiceFontScale = 'annex_choice_font_scale';
  static const languageSelected = 'language_selected';
  static const mathBestScores = 'math_best_scores';

  /// 함수1처럼 유형마다 통과를 적는 연습. 레벨 점수와 따로 둔다.
  static const mathTypeRounds = 'math_type_rounds';
  static const wordBestScores = 'word_best_scores';
  static const wordWrongPool = 'word_wrong_pool';
  static const mathWrongPool = 'math_wrong_pool';
  static const hangulWrongPool = 'hangul_wrong_pool';

  /// 역사학습소 오답노트. 교실(중등·고등 한국사, 세계사)별로 문항 id를 가른다.
  static const historyWrongPool = 'history_wrong_pool_v1';
  static const nonfictionWrongPool = 'nonfiction_wrong_pool_v1';

  /// 비문학 오답노트 마지막 변경 시각. 기기 간 병합에 쓴다.
  static const nonfictionWrongUpdatedAt = 'nonfiction_wrong_updated_at_v1';

  /// 국어 어휘훈련소에서 개념학습·연습으로 본 낱말 id.
  static const koreanVocabLearned = 'korean_vocab_learned_v1';

  /// 국어 어휘 오답노트. 한글·수학·영단어 오답과 키를 나눈다.
  static const koreanVocabWrong = 'korean_vocab_wrong_v1';

  /// 국어 어휘 묶음별 최고 성취 별. 입장 요금용 기록과 키를 나눈다.
  static const koreanVocabStars = 'korean_vocab_stars_v1';

  /// 국어 어휘훈련소에서 사용자가 즐겨찾기한 낱말 id.
  static const koreanVocabFavorites = 'korean_vocab_favorites_v1';

  /// 국어 어휘 오답·즐겨찾기의 기기 간 삭제까지 병합하기 위한 마지막 변경 시각.
  static const koreanVocabWrongUpdatedAt = 'korean_vocab_wrong_updated_at_v1';
  static const koreanVocabFavoritesUpdatedAt =
      'korean_vocab_favorites_updated_at_v1';

  /// 한글학습소 활동별로 통과한 가장 높은 단계(JSON 맵).
  static const hangulLevelProgress = 'hangul_level_progress_v1';

  /// 노랑별로 연 한글학습소 단계 중 가장 높은 단계(JSON 맵).
  static const hangulPaidLevelUnlock = 'hangul_paid_level_unlock_v1';

  /// 별관 「1·2학년 어휘」낱말 도감에 모은 항목 id 목록.
  static const annexVocabAlbum = 'annex_vocab_album_v1';

  /// 본관 「3·4학년 어휘」낱말 도감에 모은 항목 id 목록.
  static const grade34VocabAlbum = 'grade34_vocab_album_v1';
  static const aiWrongNotePool = 'ai_wrong_note_pool';
  static const englishSavedPassages = 'english_saved_passages';
  static const koreanSavedPassages = 'korean_saved_passages';
  static const koreanSituationSpeechOverrides =
      'korean_situation_speech_overrides';
  static const koreanSituationSpeechVoicePaths =
      'korean_situation_speech_voice_paths';
  static const englishWrongPool = 'english_wrong_pool';
  static const englishExamWrongPool = 'english_exam_wrong_pool';
  static const koreanExamWrongPool = 'korean_exam_wrong_pool';
  static const userWordThemes =
      'user_word_themes'; // ?섏쓽 ?⑥뼱??(?댄쐶??媛뺥솕?먯꽌 ?앹꽦)
  static const geminiApiKey = 'gemini_api_key'; // for ?곸뼱臾몄젣 ?쒖옉??Gemini ?먮룞踰덉뿭
  static const openaiApiKey =
      'openai_api_key'; // for ?곸뼱臾몄젣 ?쒖옉??OpenAI (GPT) ?먮룞踰덉뿭 / AI 臾몄젣 ?앹꽦
  static const grokApiKey =
      'grok_api_key'; // for ?곸뼱臾몄젣 ?쒖옉??xAI Grok ?먮룞踰덉뿭 / AI 臾몄젣 ?앹꽦
  static const preferredCloudAiProvider =
      'preferred_cloud_ai_provider'; // gemini | openai | grok

  // Duolingo-style gamification
  static const totalXP = 'total_xp';
  static const currentStreak = 'current_streak';
  static const maxStreak = 'max_streak';
  static const lastCompletionDate = 'last_completion_date'; // yyyy-MM-dd
  static const gems = 'gems';
  static const lessonStars = 'lesson_stars'; // legacy
  static const walletStars = 'wallet_stars'; // legacy unified ??migrated to red
  static const starsUnifiedMigrated = 'stars_unified_migrated';

  /// 3??蹂?(留뚮뒫 怨듭슜 異⑹쟾 / ?섎뒛 鍮껦PI / ?몃옉 API)
  static const redStars = 'star_red';
  static const blueStars = 'star_blue';
  static const yellowStars = 'star_yellow';

  /// 학습대전 입장권. 준비완료 시 1장 차감. 광고로 대체 가능.
  static const duelTickets = 'duel_tickets';
  static const starsTriColorMigrated = 'stars_tricolor_migrated';

  /// 하늘 5 · 노랑 10 시작 팩 (기존 0/0 계정 한 번만).
  static const starsStarterPackV2 = 'stars_starter_pack_v2';

  /// 단원별 최고 성취 별 JSON. 키는 트랙|챕터|단계.
  static const lessonBestStarsV1 = 'lesson_best_stars_v1';

  /// 한국사 별 기록을 대단원 u키에서 주제 id 키로 한 번만 이전했는지.
  static const historyUnlockTopicKeyMigrated =
      'history_unlock_topic_key_migrated_v1';

  /// 통합사회1 트리자유이용권을 연 뒤인지.
  static const socialInt1TreeOwned = 'social_int1_tree_owned';

  /// 통합사회2 트리자유이용권을 연 뒤인지.
  static const socialInt2TreeOwned = 'social_int2_tree_owned';

  /// 중등 세계사(HST3-) 트리자유이용권을 연 뒤인지.
  static const historyWorldTreeOwned = 'history_world_tree_owned';

  /// 중등한국사(HST2-) 트리자유이용권을 연 뒤인지.
  static const historyFoundationTreeOwned = 'history_foundation_tree_owned';

  /// 고등한국사(HST1-) 트리자유이용권을 연 뒤인지.
  static const historyStandardTreeOwned = 'history_standard_tree_owned';

  static const nonfictionTreeOwned = 'nonfiction_tree_owned';

  /// 영문법 3개 트리 이용권을 연 뒤인지.
  static const englishGrammarCoreTreeOwned = 'english_grammar_core_tree_owned';
  static const englishGrammarModifiersTreeOwned =
      'english_grammar_modifiers_tree_owned';
  static const englishGrammarApplicationsTreeOwned =
      'english_grammar_applications_tree_owned';

  /// 국어 어휘학습소 학년별 트리 이용권을 연 뒤인지.
  static const koreanVocabTreeElementaryOwned =
      'korean_vocab_tree_elementary5to6_owned';
  static const koreanVocabTreeMiddle1Owned = 'korean_vocab_tree_middle1_owned';
  static const koreanVocabTreeMiddle2Owned = 'korean_vocab_tree_middle2_owned';
  static const koreanVocabTreeMiddle3Owned = 'korean_vocab_tree_middle3_owned';
  static const koreanVocabTreeHigh1Owned = 'korean_vocab_tree_high1_owned';
  static const koreanVocabTreeHigh2Owned = 'korean_vocab_tree_high2_owned';
  static const koreanVocabTreeHigh3Owned = 'korean_vocab_tree_high3_owned';

  /// 중등 국어문법(KG-) 학습 자유이용권을 연 뒤인지 (2026-12-04 추가).
  static const koreanGrammarMiddleTreeOwned = 'korean_grammar_middle_tree_owned';

  /// 수학학습소(초등·중등) 소단원 트리 이용권 id 목록.
  static const elemLabTreeOwnedIds = 'elem_lab_tree_owned_ids_v1';

  /// 개념 보기에 하늘 별을 이미 낸 소단원 id 목록. 진도 키(elem_course_v1)와 별개.
  static const elemLabConceptChargedIds = 'elem_lab_concept_charged_ids_v1';

  /// 국어 어휘 순차 해금을 넣기 전에 이미 공부한 묶음을 열어 두는 작업을 마쳤는지.
  static const koreanVocabSequentialMigratedV1 =
      'korean_vocab_sequential_migrated_v1';

  /// 순서와 관계없이 별로 직접 연 학습 단계 id 목록.
  static const directContentUnlocksV1 = 'direct_content_unlocks_v1';

  /// 계정별 이용권 집합(한글 유료 단계·직접 해금)을 서버에 올린 상태 JSON.
  static const cloudEntitlementSetsSyncedV1 =
      'cloud_entitlement_sets_synced_v1';

  /// 설치마다 한 번 생성하는 무작위 기기 세션 ID와 미완료 선점 계정.
  static const deviceInstallId = 'device_install_id_v1';
  static const deviceClaimPendingUid = 'device_claim_pending_uid_v1';

  /// 蹂??ъ슜쨌異⑹쟾 ?먯옣 JSON (理쒓렐 ~200嫄? 濡쒖뺄 ?꾩슜)
  static const starLedgerV1 = 'star_ledger_v1';

  /// 移댄뀒怨좊━蹂??꾩쟻 ?뚮え ?⑷퀎 JSON map (濡쒖뺄)
  static const starSpendTotalsV1 = 'star_spend_totals_v1';

  /// ?꾩쭅 ?대씪?곕뱶???щ━吏 ?딆? ?뚮え ?⑷퀎 (二쇨컙 ?뚮윭???湲?
  static const starSpendPendingV1 = 'star_spend_pending_v1';

  /// 오프라인 별 사용 이벤트 대기열. 재접속 후 서버에서 중복 없이 처리한다.
  static const starSpendEventsV1 = 'star_spend_events_v1';

  /// 留덉?留?蹂??ъ슜 ?붿빟 ?낅줈???쒓컖 (ISO)
  static const lastStarSpendUploadAt = 'last_star_spend_upload_at';

  /// 愿由ъ옄???대씪?곕뱶 ?ㅻ깄??罹먯떆
  static const starSpendCloudCacheV1 = 'star_spend_cloud_cache_v1';
  static const starSpendCloudCacheAt = 'star_spend_cloud_cache_at';
  static const adRewardDate = 'ad_reward_date'; // yyyy-MM-dd
  static const adRewardCount = 'ad_reward_count'; // daily ad watches

  // Google 怨꾩젙 ?곕룞 (濡쒖뺄 ?앸퀎쨌?쒖떆)
  static const googleUserId = 'google_user_id';
  static const googleUserEmail = 'google_user_email';
  static const googleUserDisplayName = 'google_user_display_name';
  static const googleUserPhotoUrl = 'google_user_photo_url';
  static const lastUpdateNoticeVersion = 'last_update_notice_version';
  static const lastAvailableUpdateNoticeKey =
      'last_available_update_notice_key';

  /// ?깆뿉??吏곸젒 ?뺥븳 ?쒖떆 ?대쫫 (Google ?쒖떆紐낃낵 蹂꾨룄, 2~16??
  static const customDisplayName = 'custom_display_name';

  /// 선생님이 생활기록부에서 학생을 구분하기 위해 저장하는 선생님 전용 별칭.
  static const teacherStudentAliases = 'teacher_student_aliases_v1';

  /// 선생님이 학생마다 붙이는 학년·반 표시(일괄 숙제 거르기용, 선생님 기기 전용).
  static const teacherStudentRosterTags = 'teacher_student_roster_tags_v1';

  /// 프로필 온보딩 완료 여부
  static const profileSetupComplete = 'profile_setup_complete';
  static const profileCharacterId = 'profile_character_id';
  static const profileBackgroundId = 'profile_background_id';
  static const profileFrameId = 'profile_frame_id';
  static const profileComposedPath = 'profile_composed_path';

  /// ?곷Ц踰??곗뒿 理쒓퀬 湲곕줉 JSON map levelId -> {score, correct, total}
  static const grammarBestScores = 'grammar_best_scores';

  /// 臾몃쾿?숈뒿?뚯뿉??留덉?留됱쑝濡????덈꺼 id (留??ъ쭊????洹??꾩튂遺??
  static const grammarLastLevelId = 'grammar_last_level_id';

  /// 怨쇳븰?ㅽ뿕??理쒓퀬 湲곕줉 JSON map levelId -> {correct, total, percent}
  static const scienceBestScores = 'science_best_scores';

  /// 과학 O/X·실전·짧은 점검이 공유하는 다시 보기 id 목록.
  static const scienceFavorites = 'science_favorites_v1';

  /// ?ㅼ젙????ν븳 吏꾨룄 ?ㅻ깄??(濡쒖뺄 諛깆뾽)
  static const progressLocalSnapshot = 'progress_local_snapshot';
  static const progressLocalSnapshotAt = 'progress_local_snapshot_at';

  /// 기기 로컬 진도를 소유한 계정(uid). 비어 있으면 아직 지정 전인 기존 기기.
  static const progressOwnerUid = 'progress_owner_uid_v1';

  /// 기존(키 없는) 진도의 소유 uid 마이그레이션 완료 표시.
  static const progressOwnerMigrated = 'progress_owner_migrated_v1';

  /// ?대씪?곕뱶?먯꽌 諛쏆? ?꾩슜 ?꾩씠?붿퐫??罹먯떆 (?쒖떆??
  static const userInviteCodeCache = 'user_invite_code_cache';

  /// ?대? ?섎졊???좊Ъ ?고렪 id 紐⑸줉 (以묐났 吏湲?諛⑹?)
  static const claimedGiftMailIds = 'claimed_gift_mail_ids';

  /// ?곷떞????罹먮┃?곕퀎 湲곗뼲 遺덈┸ / 理쒓렐 ???(?묐??ъ뿉 characterId)
  static const counselMemoriesPrefix = 'counsel_memories_';
  static const counselChatPrefix = 'counsel_chat_';
  static const counselPsychResult = 'counsel_psych_result';
  static const counselForms = 'counsel_application_forms';
  static const counselFormsGranted = 'counsel_application_forms_granted';

  /// 기숙사 룸메이트 선택 (eunseol / heukseol).

  static const dormRoommate = 'dorm_roommate';
  static const dormLevel = 'dorm_level';
  static const dormOutfitEunseol = 'dorm_outfit_eunseol';
  static const dormOutfitHeukseol = 'dorm_outfit_heukseol';
  static const dormOwnerName = 'dorm_owner_name';
  static const dormDiaryJson = 'dorm_diary_json';
  static const dormDiaryPassword = 'dorm_diary_password';
  static const dormPlannerJson = 'dorm_planner_json';

  /// ?좎깮???붽컙 援щ룆 濡쒖뺄 沅뚰븳 (Play restore / 援щℓ 寃곌낵)
  static const teacherSubActive = 'teacher_sub_active';
  static const teacherSubProductId = 'teacher_sub_product_id';
  static const teacherSubUpdatedAt = 'teacher_sub_updated_at';

  /// ?ㅽ넗???놁씠 ?붾쾭洹??뚯뒪?몄슜 ?좎깮 ?깅줉 ?좉? (IapConfig.showTestStarCharge ???뚮쭔 ?좏슚)
  static const teacherSubTestActive = 'teacher_sub_test_active';

  /// 異붽? 醫뚯꽍 ??媛쒖닔 (teacher_seats_10 援щℓ ?꾩쟻, ?⑸떦 +10紐?
  static const teacherSeatPacks = 'teacher_seat_packs';

  /// ?뚯뒪?몄슜 醫뚯꽍 ????(showTestStarCharge ???뚮쭔; ?ㅺ? ?덉쑝硫??ㅽ넗???꾩쟻 ????ъ슜)
  static const teacherSeatPacksTest = 'teacher_seat_packs_test';

  /// 무료 숙제 보내기 사용 횟수 로컬 캐시 (서버 users/{uid}.freeHomeworkSendsUsed 와 큰 값 병합).
  /// 실제 키는 계정 이메일을 붙여 사용: `free_homework_sends_used:<email>`.
  static const freeHomeworkSendsUsed = 'free_homework_sends_used';

  /// 학습 계획 JSON (계정 진도와 함께 격리). 수학·레거시 단일 문서.
  static const studyPlan = 'study_plan_v1';

  /// 과목별 학습 계획 맵. 역사·사회 계획이 수학 문서를 덮어쓰지 않게 한다.
  static const studyPlansBySubject = 'study_plans_by_subject_v1';

  /// 수학 진단평가·자동학습추천 JSON (최근 5회 + 계획, 계정 진도와 함께 격리).
  static const mathDiagnostic = 'math_diagnostic_v1';

  /// 학습계획 마법사 단원 진단 무료 사용 여부(과목별 JSON 맵, 계정 진도와 함께 격리).
  static const studyPlanUnitDiagnosticFreeUsed =
      'study_plan_unit_diagnostic_free_used_v1';

  /// 학습자 학년(e1..e6, m1..h3) 또는 none(보호자·일반 학습자). 역할 enum이 아님.
  static const learnerSchoolGrade = 'learner_school_grade_v1';

  /// 입학 원서를 최초 실행에서 이미 보여 주었는지. 교실 진입 때 반복 표시하지 않는다.
  static const entranceApplicationPromptedV1 =
      'entrance_application_prompted_v1';

  /// 입학시험 과목별 진단 상태 JSON(진행·결과·시작 단계·편지·이야기 1화 해금). 1차는 로컬만.
  static const entranceExam = 'entrance_exam_v1';

  /// 입학시험 과목별 진단평가 다시 보기 사용 기록(과목 id 목록 JSON). 입학시험과 같이 1차는 로컬만.
  static const entranceExamRetakeUsedV1 = 'entrance_exam_retake_used_v1';

  /// 로그아웃 상태에서 산 만능별 구매 기록(토큰·개수). 계정 진도와 분리한다.
  static const guestIapStarRecords = 'guest_iap_star_records_v1';

  /// 기기 구매 별을 계정으로 옮길지 한 번 물었는지.
  static const guestStarTransferAsked = 'guest_star_transfer_asked_v1';

  /// 이미 지급(기기 또는 서버)을 끝낸 구매 토큰. 재전달 시 중복 지급 방지.
  static const processedIapTokens = 'processed_iap_tokens_v1';

  /// 호롱 매일 미션함(오늘 봉투·완료)과 기억의 구슬 개수.
  static const horongDailyMissions = 'horong_daily_missions_v1';

  /// 호롱의 구슬 지갑(받은·쓴 구슬, 중복 보상 방지 키). 4층 이야기·휴게실과 같이 쓴다.
  static const horongOrbWallet = 'horong_orb_wallet_v1';

  /// 별빛 결정 지갑(초등 심화 Lv 3·4 최초 클리어 보상, 4층 타일·스킬 Lv 4~5 고레벨 강화에 사용).
  static const starlightCrystalWalletV1 = 'starlight_crystal_wallet_v1';

  /// 별빛 파편 지갑(공용 강화 재료). 기본 문제 풀이 때 랜덤 획득(등급이 좋을수록 잘 나옴),
  /// 블록게임 능력치 강화·시뮬레이션 강화에 쓴다. 호롱의 구슬은 플레이 입장 전용.
  static const starlightShardWalletV1 = 'starlight_shard_wallet_v1';

  /// 중등 오늘의 미션함: 오늘 매일학습 횟수·오답복습 완료.
  static const midMissionDaily = 'mid_mission_v1:daily';

  /// 중등 오늘의 미션함: 과목별 시작 위치(뒤에 과목 ID를 붙인다).
  static const midMissionPlacementPrefix = 'mid_mission_v1:start:';

  /// 새 학습소(초·중등 개념 과정) 연습 단계 오답 묶음.
  static const midMissionWrongs = 'mid_mission_v1:wrongs';

  /// 호롱 이야기 1화 읽기 스크롤 위치.
  static const horongStoryEpisode1Offset = 'horong_story_episode1_offset_v1';

  /// 호롱 이야기 1화 읽기 묶음 위치.
  static const horongStoryEpisode1Beat = 'horong_story_episode1_beat_v1';

  /// 호롱 이야기 2화 읽기 묶음 위치.
  static const horongStoryEpisode2Beat = 'horong_story_episode2_beat_v1';

  /// 호롱 이야기: 호롱의 구슬로 연 배경 장면 목록(JSON, `이야기ID::장면번호`). 다시보기는 무료.
  static const horongStorySceneUnlocks = 'horong_story_scene_unlocks_v1';

  /// 4층 휴게실 블록깨기 강화 단계 JSON({id: level}).
  static const loungeBlockUpgradesV1 = 'lounge_block_upgrades_v1';

  /// 4층 휴게실 블록깨기 스킬 해금·레벨·장착 JSON({levels:{id:lv}, equipped:[id]}).
  static const loungeBlockSkillsV1 = 'lounge_block_skills_v1';

  /// 4층 휴게실 블록깨기 무한 모드 내 최고 기록·마지막 랭킹보드 JSON.
  static const loungeBlockRankingV1 = 'lounge_block_ranking_v1';

  /// 4층 휴게실 블록깨기 초기 무료 입장 사용 횟수(0~3). 키가 없으면 0으로 보고 3회가 남는다.
  static const loungeBlockFreePlaysUsed = 'lounge_block_free_plays_used_v1';

  /// 입학시험 초등·중등 국어 비문학에 사용한 단계별 훈련 문항 ID 목록.
  static const stagedReadingDiagnosticUsedV1 =
      'staged_reading_diagnostic_used_v1';

  /// 국어 진단으로 정한 단계별 훈련 출발점(분야·단계·속도).
  static const stagedReadingPlacementV1 = 'staged_reading_placement_v1';

  /// 1~3단계에서 제목을 열어 본 단원 ID 목록.
  static const stagedReadingRevealedUnitsV1 =
      'staged_reading_revealed_units_v1';

  /// 최근 단계별 훈련 퀴즈 별(적응 제시에 사용).
  static const stagedReadingRecentStarsV1 = 'staged_reading_recent_stars_v1';

  /// 적응 학습이 다음에 안내하는 단원 ID. 아래 단계 복습 해금에 쓴다.
  static const stagedReadingPendingCueUnitV1 =
      'staged_reading_pending_cue_unit_v1';

  /// 오늘 제안한 단계별 훈련 단원 ID(날짜와 함께 저장).
  static const stagedReadingDailyPicksV1 = 'staged_reading_daily_picks_v1';

  /// 출발점을 저장한 뒤 이어서 학습한 횟수. 같은 단계 복습 후 재진단에 쓴다.
  static const stagedReadingReviewsSincePlacementV1 =
      'staged_reading_reviews_since_placement_v1';

  /// 기억보관소 화별 읽기 진행(열람·완독) JSON.
  static const memoryArchiveProgressV1 = 'memory_archive_progress_v1';

  /// 학년을 저장한 대한민국 기준 학년도(3월 1일 시작, 예: 2026).
  static const learnerSchoolGradeYear = 'learner_school_grade_year_v1';

  /// 3월 1일 자동 진급 1회 안내 배너 상태 JSON.
  static const learnerGradePromotionNotice =
      'learner_grade_promotion_notice_v1';

  /// 매년 진급 시 보관되는 전년도 통지표 스냅샷 목록 JSON.
  static const learnerReportCardArchive = 'learner_report_card_archive_v1';

  /// 문항 풀이시간(유휴시간 컷)·일별 집중 학습시간 텔레메트리 JSON.
  static const studyTelemetryV1 = 'study_telemetry_v1';

  /// 보호자 리포트 4자리 PIN 잠금 해시(salt:sha256).
  static const guardianPinHashV1 = 'guardian_pin_hash_v1';

  /// 보호자 등록 자녀 프로필 목록 JSON(최대 3명).
  static const guardianChildrenV1 = 'guardian_children_v1';

  /// 프로필 역할(student / guardian / teacher).
  static const userProfileRoleV1 = 'user_profile_role_v1';

  /// 프로필 역할·학년 마지막 변경 시각(ISO-8601, 7일 쿨다운 적용).
  static const userProfileRoleChangedAtV1 = 'user_profile_role_changed_at_v1';

  /// 보호자 리포트 영구 해금 자녀 슬롯 수(기본 1, 최대 3).
  static const guardianUnlockedSlotsV1 = 'guardian_unlocked_slots_v1';

  /// 보호자가 자녀에게 보낸 숙제 기록 JSON.
  static const guardianHomeworkV1 = 'guardian_homework_v1';
}
