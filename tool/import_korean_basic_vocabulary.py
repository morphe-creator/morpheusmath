"""Normalize the official Korean basic-vocabulary workbook for the Hangul learning area.

The workbook remains the source of truth. This script only creates an app-friendly
JSON snapshot and derives orthographic difficulty metadata used by later lesson
selection code.
"""

from __future__ import annotations

import json
import re
import unicodedata
from pathlib import Path

import pandas as pd


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "words" / "korean_basic_vocabulary_official_2024.xlsx"
OUTPUT = ROOT / "assets" / "words" / "korean_basic_vocabulary_grade1_3.json"
UPPER_MIDDLE_OUTPUT = ROOT / "assets" / "words" / "korean_basic_vocabulary_grade4_5.json"


def as_text(value: object) -> str:
    if pd.isna(value):
        return ""
    return str(value).strip()


def syllable_count(word: str) -> int:
    return sum("가" <= ch <= "힣" for ch in word)


def has_final_consonant(word: str) -> bool:
    for ch in word:
        if "가" <= ch <= "힣":
            code = ord(ch) - ord("가")
            if code % 28 != 0:
                return True
    return False


def has_complex_vowel(word: str) -> bool:
    # Jungseong indices for ㅐ, ㅔ and compound vowels such as ㅘ, ㅝ, ㅢ.
    complex_vowels = {1, 4, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19}
    for ch in word:
        if "가" <= ch <= "힣":
            code = ord(ch) - ord("가")
            jungseong = (code % 588) // 28
            if jungseong in complex_vowels:
                return True
    return False


def initial_sound_class(word: str) -> str:
    initials = "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
    for ch in word:
        if "가" <= ch <= "힣":
            code = ord(ch) - ord("가")
            return initials[code // 588]
    return ""


def difficulty_band(official_grade: int, word: str) -> str:
    """Return a lesson band, not a school-grade claim.

    The official grade is a starting signal. Orthographic features then move a
    word up one or two bands so very short but difficult words do not appear too
    early in dictation.
    """
    score = official_grade
    count = syllable_count(word)
    if count >= 3:
        score += 1
    if count >= 4:
        score += 1
    if has_final_consonant(word):
        score += 1
    if has_complex_vowel(word):
        score += 1
    return f"L{min(max(score, official_grade, 1), 7)}"


def normalize_sheet(sheet_name: str, grade: int) -> list[dict[str, object]]:
    frame = pd.read_excel(SOURCE, sheet_name=sheet_name)
    frame.columns = [str(column).strip() for column in frame.columns]
    result: list[dict[str, object]] = []
    for index, row in frame.iterrows():
        word = as_text(row.get("어휘"))
        if not word or not re.search(r"[가-힣]", word):
            continue
        result.append(
            {
                "id": f"official-{grade}-{index + 1:05d}",
                "officialGrade": grade,
                "word": word,
                "homonymNumber": as_text(
                    row.get("표준동형어번호수정", row.get("표준동형어번호"))
                ),
                "partOfSpeech": as_text(row.get("품사")),
                "origin": as_text(row.get("어종")),
                "sourceLanguage": as_text(row.get("원어")),
                "meaning": as_text(row.get("의미")),
                "field": as_text(row.get("분야")),
                "syllableCount": syllable_count(word),
                "hasFinalConsonant": has_final_consonant(word),
                "hasComplexVowel": has_complex_vowel(word),
                "initialSound": initial_sound_class(word),
                "difficultyBand": difficulty_band(grade, word),
            }
        )
    return result


def main() -> None:
    sheets = pd.ExcelFile(SOURCE).sheet_names[:3]
    entries: list[dict[str, object]] = []
    for grade, sheet in enumerate(sheets, start=1):
        entries.extend(normalize_sheet(sheet, grade))
    payload = {
        "source": "국립국어원 국어 기초 어휘 선정 및 어휘 등급화 목록",
        "sourceWorkbook": "korean_basic_vocabulary_official_2024.xlsx",
        "scope": "공식 1~3등급 원자료 정규화본; 받아쓰기용 난이도는 파생 필드로 별도 계산",
        "grades": {"1": 5000, "2": 2500, "3": 5500},
        "entryCount": len(entries),
        "entries": entries,
    }
    OUTPUT.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")

    all_sheets = pd.ExcelFile(SOURCE).sheet_names
    upper_middle_entries: list[dict[str, object]] = []
    for grade, sheet in enumerate(all_sheets[3:5], start=4):
        upper_middle_entries.extend(normalize_sheet(sheet, grade))
    upper_middle_payload = {
        "source": "국립국어원 국어 기초 어휘 선정 및 어휘 등급화 목록",
        "sourceWorkbook": "korean_basic_vocabulary_official_2024.xlsx",
        "scope": "공식 4~5등급 원자료 정규화본; 학교급별 훈련용 분류는 앱에서 별도 적용",
        "grades": {"4": 10000, "5": 17000},
        "entryCount": len(upper_middle_entries),
        "entries": upper_middle_entries,
    }
    UPPER_MIDDLE_OUTPUT.write_text(
        json.dumps(upper_middle_payload, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(
        json.dumps(
            {
                "outputs": [str(OUTPUT), str(UPPER_MIDDLE_OUTPUT)],
                "grade1To3Count": len(entries),
                "grade4To5Count": len(upper_middle_entries),
            },
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    main()
