import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52w-w1": "much larger than은 비교급 larger의 차이가 매우 크다는 뜻입니다. much는 비교급을 강조합니다.",
        "d52w-w2": "a little heavier than은 이 가방이 조금 더 무겁다는 뜻입니다. a little은 비교 차이가 작음을 나타냅니다.",
        "d52w-w3": "three years older than은 나이 차이가 3년이라는 뜻입니다. 수량 표현이 비교급 older를 구체적으로 보충합니다.",
        "d52w-w4": "twenty centimeters longer than은 두 탁자의 길이 차이가 20센티미터라는 뜻입니다.",
        "d52w-w5": "twice as large as는 저 탁자와 비교해 크기가 두 배라는 뜻입니다. 배수 표현 뒤에는 형용사 원급 large가 옵니다.",
        "d52w-w6": "three times as heavy as는 무게가 세 배라는 뜻입니다. times as 뒤에는 원급 heavy를 씁니다.",
        "d52w-w7": "studies harder than Mina does에서 does는 Mina studies의 반복을 대신합니다. harder가 공부하는 정도의 차이를 나타냅니다.",
        "d52w-w8": "Jisu's는 Jisu's score를 반복하지 않기 위한 소유격 대용 표현입니다. higher than이 점수의 차이를 나타냅니다.",
        "d52w-w9": "that은 앞의 단수명사 population을 대신하고, that of Busan은 the population of Busan을 뜻합니다.",
        "d52w-w10": "one of the tallest students는 가장 키가 큰 학생들 가운데 한 명이라는 뜻이므로 students를 복수형으로 씁니다.",
        "d52w-w11": "that I bought yesterday가 laptop을 설명하고, much faster than the old one이 이전 노트북보다 큰 속도 차이를 나타냅니다.",
        "d52w-w12": "where I study가 room을 설명하고, a little quieter than the living room이 작은 조용함의 차이를 나타냅니다.",
        "d52w-w13": "which is twice as large as that one이 library를 설명하고, to study는 좋은 장소를 사용하는 목적을 나타냅니다.",
        "d52w-w14": "speaking English가 feels의 목적어 역할을 하는 동명사구이고, a little more comfortable than Joon does가 작은 정도 차이를 나타냅니다.",
        "d52w-w15": "make us practice가 사역 구조이고, ten minutes longer than usual이 평소보다 긴 연습 시간의 차이를 나타냅니다.",
        "d52w-w16": "running이 children의 동작을 나타내는 목적격보어이고, much faster than before가 이전보다 큰 속도 차이를 나타냅니다.",
        "d52w-w17": "that my father bought가 desk를 설명하고, twice as large as the old one이 예전 책상과의 배수 비교를 나타냅니다.",
        "d52w-w18": "those는 앞의 복수명사 parks를 대신하고, where I lived가 the city를 설명합니다.",
        "d52w-w19": "one of the most useful books에서 books가 비교 집단이므로 복수형을 쓰고, that I have read this year가 books를 설명합니다.",
        "d52w-w20": "the second fastest runner는 반에서 두 번째로 빠른 사람이라는 순위를 나타내고, in our class가 범위입니다.",
        "d52w-w21": "far longer than은 옛길보다 길이 차이가 훨씬 크다는 뜻입니다. far는 비교급 longer를 강조합니다.",
        "d52w-w22": "even more difficult than은 이미 큰 어려움의 정도를 even으로 한층 더 강조합니다.",
        "d52w-w23": "slightly cheaper than은 첫 번째 계획보다 가격이 조금 낮다는 뜻입니다. slightly는 작은 차이를 나타냅니다.",
        "d52w-w24": "five centimeters taller than은 두 사람의 키 차이가 5센티미터라는 뜻입니다.",
        "d52w-w25": "twice as expensive as는 가격이 두 배라는 뜻입니다. as와 as 사이에는 expensive의 원급이 옵니다.",
        "d52w-w26": "taller than Jisu is에서 than 뒤의 is는 Jisu is tall의 일부를 반복해 비교 기준을 분명히 합니다.",
        "d52w-w27": "those는 앞의 복수명사 houses를 대신하고, those in the new town은 새 마을의 집들을 뜻합니다.",
        "d52w-w28": "one of the most useful books는 유용한 책들 가운데 하나라는 뜻이므로 books를 복수형으로 씁니다.",
        "d52w-w29": "the second tallest student는 반에서 키 순위가 두 번째라는 뜻이고, in his class가 비교 범위입니다.",
        "d52w-w30": "the second largest room은 건물 안에서 크기 순위가 두 번째인 방을 뜻합니다.",
    },
    **{
        "d52x-w1": "colder and colder는 날씨가 시간이 지날수록 점점 추워지는 변화를 나타냅니다.",
        "d52x-w2": "more and more interesting은 이야기의 흥미로운 정도가 점점 커지는 변화를 나타냅니다.",
        "d52x-w3": "the more you practice, the better you become은 연습량이 늘수록 실력이 함께 좋아지는 연동 구조입니다.",
        "d52x-w4": "as soon as I arrived home은 집에 도착하자마자라는 시간 관계를 나타냅니다.",
        "d52x-w5": "as long as you keep quiet는 조용히 한다는 조건을 나타냅니다. 여기서 as long as는 시간의 길이가 아니라 조건입니다.",
        "d52x-w6": "as soon as possible은 가능한 한 빨리라는 의미의 관용 표현입니다.",
        "d52x-w7": "more than 20은 20보다 많은 수를 뜻하므로 20 자체는 포함하지 않습니다.",
        "d52x-w8": "at most ten은 최대 10이라는 상한을 나타내며 10은 포함할 수 있습니다.",
        "d52x-w9": "not less than ten은 10보다 적지 않다는 뜻으로, 10 이상을 중립적으로 나타냅니다.",
        "d52x-w10": "more careful than clever는 한 사람이 영리하다기보다 조심스러운 성격에 가깝다는 대조를 나타냅니다.",
        "d52x-w11": "where I live가 neighborhood를 설명하고, quieter and quieter가 동네가 점점 조용해지는 변화를 나타냅니다.",
        "d52x-w12": "the more we read, the more words we find가 읽는 양과 발견하는 단어 수의 연동을 나타내고, that we do not know가 words를 설명합니다.",
        "d52x-w13": "as soon as I opened the door가 시간 관계를 나타내고, running outside는 children의 동작을 나타내는 지각동사의 목적격보어입니다.",
        "d52x-w14": "that I bought yesterday가 laptop을 설명하고, as long as you are careful이 사용할 수 있는 조건을 나타냅니다.",
        "d52x-w15": "make the students read가 사역 구조이고, as carefully as possible이 문제를 읽는 정도를 가능한 한 높게 나타냅니다.",
        "d52x-w16": "more than twenty가 수량을 나타내고, that I read가 books를 설명합니다. more than twenty는 20을 포함하지 않습니다.",
        "d52x-w17": "the sooner we leave, the faster we can reach our destination은 출발이 빠를수록 도착도 빨라진다는 연동 관계입니다.",
        "d52x-w18": "that I watched가 movie를 설명하고, more moving than funny가 영화의 두 성질을 대조합니다.",
        "d52x-w19": "speaking English가 practiced의 목적어인 동명사구이고, as long as possible은 가능한 한 오래라는 뜻입니다.",
        "d52x-w20": "the more the teacher made us practice, the more confident we became은 연습량과 자신감의 연동을 나타냅니다. made 뒤에는 목적어 us와 원형 practice가 옵니다.",
        "d52x-w21": "longer and longer는 낮의 길이가 점점 길어지는 변화를 나타냅니다.",
        "d52x-w22": "the faster you walk, the sooner you will arrive는 걷는 속도가 빠를수록 도착 시점도 빨라진다는 뜻입니다.",
        "d52x-w23": "as soon as the meeting ended가 회의가 끝나자마자라는 시간 관계를 나타냅니다.",
        "d52x-w24": "as long as you want는 네가 원하는 만큼 오래라는 정도를 나타냅니다. 여기서는 조건이 아니라 시간의 길이입니다.",
        "d52x-w25": "as carefully as possible은 가능한 한 주의 깊게라는 정도를 나타냅니다.",
        "d52x-w26": "less than 20은 20보다 적은 수를 뜻하므로 20 자체는 포함하지 않습니다.",
        "d52x-w27": "at least 20은 20 이상이라는 하한을 나타내며 20을 포함합니다.",
        "d52x-w28": "no more than ten은 많아야 10이라는 상한을 나타냅니다. 문맥에 따라 적다는 뉘앙스도 더해질 수 있습니다.",
        "d52x-w29": "no less than fifty는 적어도 50이라는 하한을 나타냅니다. 문맥에 따라 많다는 강조도 느껴질 수 있습니다.",
        "d52x-w30": "more moving than funny는 영화가 웃기다기보다 감동적인 성격에 가깝다는 대조를 나타냅니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_comparison2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52w-")
    },
    "lib/features/english_grammar/data/grammar_practice_comparison3_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52x-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52W.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52X.docx",
]


def update_bank(relative_path: str, updates: dict[str, str]) -> int:
    path = ROOT / relative_path
    text = path.read_text(encoding="utf-8")
    total = 0
    for item_id, explanation in updates.items():
        pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
        text, count = re.subn(
            pattern,
            rf"\g<1>'{explanation}'",
            text,
            count=1,
            flags=re.DOTALL,
        )
        if count != 1:
            raise RuntimeError(f"expected one explanation replacement for {item_id}, got {count}")
        total += count
    path.write_text(text, encoding="utf-8", newline="\n")
    return total


def preserve_docx(path: Path) -> None:
    document = Document(path)
    document.save(path)
    print(f"document preserved: {path} ({len(document.paragraphs)} paragraphs)")


def main() -> None:
    total = 0
    for relative_path, updates in TARGETS.items():
        count = update_bank(relative_path, updates)
        total += count
        print(f"updated {count}: {relative_path}")
    for path in DOCS:
        preserve_docx(path)
    print(f"total updated: {total}")


if __name__ == "__main__":
    main()
