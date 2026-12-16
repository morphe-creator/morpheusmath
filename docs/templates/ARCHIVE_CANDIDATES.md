# 미사용 파일 — archive 이동 후보 목록 (T-224, 초안)

> **목록만 적었습니다. 이동 · 삭제는 하지 않았습니다.** 옮기려면 장휘님 확인을 받은 뒤 한 묶음씩 옮기고, 옮긴 뒤 `flutter analyze --no-pub` 와 관련 테스트를 돌립니다.

- 기준: 2026-12-05 17:00(한국 시간) PC lib 사본. `main.dart` 에서 import 를 따라가도 닿지 않는 파일.
- 한계: 테스트에서만 쓰거나 동적으로 부르는 파일은 못 잡습니다. 옮기기 전에 `test/` 에서 import 하는지 다시 확인합니다.
- 합계: **51파일, 10,545줄**


## 공용 · core (4파일, 559줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| core/l10n/l10n_extensions.dart | 6 | main.dart에서 import 따라가도 닿지 않음 |
| core/layout/overflow_safe.dart | 302 | main.dart에서 import 따라가도 닿지 않음 |
| core/services/free_homework_send.dart | 191 | main.dart에서 import 따라가도 닿지 않음 |
| core/widgets/coming_soon_dialog.dart | 60 | main.dart에서 import 따라가도 닿지 않음 |

## 과학 · 옛 주제형 과학학습소/실험소(presentation·domain·data) (1파일, 220줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/science/domain/science_choice_balance.dart | 220 | main.dart에서 import 따라가도 닿지 않음 |

## 과학 · 초등 (1파일, 23줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/science/elementary/presentation/elem_science_hub_screen.dart | 23 | main.dart에서 import 따라가도 닿지 않음 |

## 국어 · 문법 (2파일, 306줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/korean_grammar/data/korean_elementary_word_export.dart | 301 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean_grammar/data/korean_grammar_pages_b.dart | 5 | main.dart에서 import 따라가도 닿지 않음 |

## 국어 · 옛(어휘·한글·비문학) (11파일, 4,654줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/korean/data/annex_grade12_diagnostic_hook.dart | 12 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/data/cheonjiin_composer.dart | 388 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/data/grade34_diagnostic_hook.dart | 12 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/data/korean_dictation_generated_bank.dart | 348 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/data/korean_hangul_concept_levels.dart | 2175 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/presentation/cheonjiin_keypad.dart | 147 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/presentation/korean_dictation_start_dialog.dart | 356 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/presentation/korean_dictation_wordbook_screen.dart | 443 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/presentation/korean_elementary_band_screen.dart | 115 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/presentation/korean_hangul_practice_screen.dart | 496 | main.dart에서 import 따라가도 닿지 않음 |
| features/korean/presentation/korean_hub_screen.dart | 162 | main.dart에서 import 따라가도 닿지 않음 |

## 기타(로비·상점·설정 등) (11파일, 1,519줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/counsel/data/counsel_memory_repository.dart | 126 | main.dart에서 import 따라가도 닿지 않음 |
| features/counsel/domain/counsel_models.dart | 40 | main.dart에서 import 따라가도 닿지 않음 |
| features/counsel/services/counsel_chat_service.dart | 152 | main.dart에서 import 따라가도 닿지 않음 |
| features/dorm/presentation/dorm_room_screen.dart | 11 | main.dart에서 import 따라가도 닿지 않음 |
| features/intro/widgets/jump_rope_animation.dart | 132 | main.dart에서 import 따라가도 닿지 않음 |
| features/intro/widgets/running_animation.dart | 133 | main.dart에서 import 따라가도 닿지 않음 |
| features/intro/widgets/running_practice_animation.dart | 188 | main.dart에서 import 따라가도 닿지 않음 |
| features/main/presentation/widgets/classroom_vn_talk.dart | 389 | main.dart에서 import 따라가도 닿지 않음 |
| features/main/presentation/widgets/hub_menu_buttons.dart | 130 | main.dart에서 import 따라가도 닿지 않음 |
| features/profile/widgets/lobby_profile_badge.dart | 59 | main.dart에서 import 따라가도 닿지 않음 |
| features/shop/presentation/widgets/kiosk_clerk_banner.dart | 159 | main.dart에서 import 따라가도 닿지 않음 |

## 사회 · 초등 (1파일, 224줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/social/elementary/presentation/elem_social_concept_screen.dart | 224 | main.dart에서 import 따라가도 닿지 않음 |

## 수학 · 구 연산학습소(레벨ID) (11파일, 1,955줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/math_training/domain/graph_practice_generators/quadratic.dart | 355 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/domain/graph_practice_layout.dart | 185 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/domain/graph_practice_models.dart | 42 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/domain/math_completion_rate.dart | 27 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/graph_lab/graph_practice_screen.dart | 718 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/quiz/widgets/common_denominator_visualizer.dart | 80 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/quiz/widgets/math_practice_stack.dart | 61 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/quiz/widgets/seq03_practice_tab_panel.dart | 138 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/result/result_cast_banner.dart | 54 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/skill_tree/grade_selection_hint.dart | 82 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/presentation/skill_tree/skill_tree_layout.dart | 213 | main.dart에서 import 따라가도 닿지 않음 |

## 수학 · 새 코스(초~고, ElemCourse) (2파일, 117줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/math_training/elementary/presentation/elem_bgm_toggle.dart | 89 | main.dart에서 import 따라가도 닿지 않음 |
| features/math_training/elementary/presentation/high_lab_entry_screen.dart | 28 | main.dart에서 import 따라가도 닿지 않음 |

## 영어 · 단어 (2파일, 241줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/word_training/data/emotion_verb_conjugation.dart | 1 | main.dart에서 import 따라가도 닿지 않음 |
| features/word_training/data/word_problem_guidelines.dart | 240 | main.dart에서 import 따라가도 닿지 않음 |

## 영어 · 지문/AI (3파일, 533줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/english/presentation/english_word_test_from_passage_dialog.dart | 280 | main.dart에서 import 따라가도 닿지 않음 |
| features/english/presentation/passage_ocr_capture.dart | 66 | main.dart에서 import 따라가도 닿지 않음 |
| features/english/presentation/widgets/composite_quiz_launch_dialog.dart | 187 | main.dart에서 import 따라가도 닿지 않음 |

## 한국사/역사 (2파일, 194줄)

| 파일 (lib/ 기준) | 줄 | 메모 |
|---|---|---|
| features/history/data/history_source_audit.dart | 153 | main.dart에서 import 따라가도 닿지 않음 |
| features/history/data/history_world_stub.dart | 41 | main.dart에서 import 따라가도 닿지 않음 |
