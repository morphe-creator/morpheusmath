"""Build additional child-friendly word-choice items from the official word list."""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "words" / "korean_basic_vocabulary_grade1_3.json"
EXISTING = ROOT / "lib" / "features" / "korean_grammar" / "data" / "korean_grammar_elementary.dart"
OUTPUT = ROOT / "lib" / "features" / "korean_grammar" / "data" / "korean_word_choice_extended_data.dart"

THEMES = {
    "나와 가족": "엄마 아빠 언니 오빠 동생 할머니 할아버지 아기 가족 친구 이웃 아저씨 아주머니 아이",
    "학교와 공부": "학교 교실 선생님 학생 책 공책 연필 지우개 가위 풀 칠판 의자 책상 숙제 문제 그림",
    "집과 생활": "집 방 문 창문 침대 이불 베개 소파 시계 거울 수건 비누 빗 서랍 냉장고 부엌",
    "음식과 간식": "밥 국 김치 라면 빵 우유 물 주스 과자 사탕 떡 치즈 고기 달걀 소금 설탕",
    "과일과 채소": "사과 배 포도 딸기 바나나 수박 참외 복숭아 귤 감자 고구마 당근 오이 토마토 옥수수",
    "동물": "개 고양이 강아지 토끼 물고기 새 오리 닭 소 돼지 말 원숭이 곰 사자 호랑이 코끼리 기린 여우",
    "자연과 날씨": "해 달 별 하늘 구름 비 눈 바람 무지개 강 바다 산 나무 꽃 풀 돌 흙 숲 하늘빛",
    "교통과 장소": "버스 자동차 기차 비행기 배 자전거 오토바이 택시 병원 가게 시장 공원 놀이터 도서관 우체국 거리",
    "몸과 옷": "모자 신발 옷 바지 치마 양말 장갑 목도리 얼굴 눈 코 입 귀 손 발 머리 배 등 허리",
    "놀이와 운동": "공 인형 장난감 블록 그림 노래 춤 수영 축구 야구 농구 줄넘기 그네 미끄럼틀 숨바꼭질 운동",
    "행동과 하루": "가다 오다 먹다 마시다 보다 읽다 쓰다 자다 일어나다 웃다 울다 좋아하다 싫어하다 만나다 기다리다",
    "색과 느낌": "빨강 파랑 노랑 초록 하얗다 검다 예쁘다 귀엽다 빠르다 느리다 뜨겁다 차갑다 깨끗하다 더럽다 밝다 어둡다",
    "더 넓은 생활": "사진 전화 편지 선물 생일 이름 소리 냄새 빛 그림자 길 시간 오늘 내일 아침 저녁 웃음 마음 생각",
}

INITIALS = "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
MEDIALS = "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
FINALS = "ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ"


def compose_syllable(ch: str, initial_offset: int) -> str:
    if not ("가" <= ch <= "힣"):
        return ch
    code = ord(ch) - ord("가")
    initial = code // 588
    medial = (code % 588) // 28
    final = code % 28
    new_initial = (initial + initial_offset) % len(INITIALS)
    return chr(ord("가") + (new_initial * 21 + medial) * 28 + final)


def similar_spelling(word: str) -> str:
    for index, ch in enumerate(word):
        if "가" <= ch <= "힣":
            replacement = compose_syllable(ch, 1)
            candidate = word[:index] + replacement + word[index + 1 :]
            if candidate != word:
                return candidate
    return f"{word}이"


def dart(value: str) -> str:
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'").replace("\n", " ") + "'"


def simple_clue(theme: str) -> str:
    return {
        "나와 가족": "가족이나 주변에서 자주 만나는 사람이에요.",
        "학교와 공부": "학교에서 배우거나 공부할 때 만나는 낱말이에요.",
        "집과 생활": "집에서 자주 보고 사용하는 낱말이에요.",
        "음식과 간식": "먹거나 마실 때 만나는 낱말이에요.",
        "과일과 채소": "먹을 수 있는 열매나 채소를 나타내는 낱말이에요.",
        "동물": "움직이고 소리를 내는 동물을 나타내는 낱말이에요.",
        "자연과 날씨": "하늘이나 자연에서 볼 수 있는 낱말이에요.",
        "교통과 장소": "이동하거나 생활할 때 만나는 곳과 탈것이에요.",
        "몸과 옷": "몸의 부분이나 입는 것을 나타내는 낱말이에요.",
        "놀이와 운동": "놀이나 운동을 할 때 만나는 낱말이에요.",
        "행동과 하루": "하루 동안 우리가 하는 일을 나타내는 낱말이에요.",
        "색과 느낌": "색깔이나 느낌을 나타내는 낱말이에요.",
    }.get(theme, "생활 속에서 자주 만나는 낱말이에요.")


def main() -> None:
    official = json.loads(SOURCE.read_text(encoding="utf-8"))["entries"]
    meanings = {row["word"]: (row.get("meaning") or "") for row in official}
    source_text = EXISTING.read_text(encoding="utf-8")
    word_bank_marker = "wordChoiceBank = <KoreanWordChoiceQuestion>["
    word_bank_text = source_text.split(word_bank_marker, 1)[1].split(
        "static List<KoreanWordChoiceQuestion> randomWordChoices", 1
    )[0]
    existing = set(re.findall(r"answer: '([^']+)'", word_bank_text))
    rows: list[tuple[str, str, str]] = []
    for theme, raw_words in THEMES.items():
        for word in raw_words.split():
            if word in existing or word not in meanings:
                continue
            rows.append((theme, word, meanings[word]))

    # Keep the extension deterministic and exactly large enough to make 200 total.
    rows = rows[: 200 - len(existing)]
    entries: list[str] = []
    for index, (theme, word, meaning) in enumerate(rows, start=37):
        theme_words = [candidate for candidate in THEMES[theme].split() if candidate != word]
        neighbor = theme_words[index % len(theme_words)]
        typo = similar_spelling(word)
        if typo == neighbor:
            neighbor = theme_words[(index + 1) % len(theme_words)]
        clue = re.sub(r"\s+", " ", meaning.split("\n")[0]).strip()
        if not clue:
            clue = f"{theme}에서 만나는 낱말이에요."
        if len(clue) > 100:
            clue = clue[:97] + "…"
        entries.append(
            "  {"
            f"'id': 'WORD-{index:03d}', "
            f"'objectLabel': {dart('뜻: ' + clue)}, "
            f"'prompt': {dart('이 설명에 맞는 낱말을 찾아 봐요.')}, "
            f"'choices': {dart('|'.join([word, typo, neighbor]))}, "
            f"'answer': {dart(word)}, "
            f"'explanation': {dart(f'{theme}에서 배우는 낱말은 {word}야.')}, "
            f"'simpleLabel': {dart(simple_clue(theme))}, "
            f"'theme': {dart(theme)}"
            "},"
        )
    OUTPUT.write_text(
        "// Generated from the official Korean basic-vocabulary JSON.\n"
        "const koreanExtendedWordChoiceData = <Map<String, String>>[\n"
        + "\n".join(entries)
        + "\n];\n",
        encoding="utf-8",
    )
    print(json.dumps({"existing": len(existing), "added": len(entries), "total": len(existing) + len(entries)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
