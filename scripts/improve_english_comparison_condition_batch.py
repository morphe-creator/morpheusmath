import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52y-w1": "as tall as가 미나와 지수의 키가 같은 정도임을 나타냅니다. as와 as 사이에는 형용사 원급 tall이 옵니다.",
        "d52y-w2": "more interesting than은 이 책이 저 책보다 흥미로운 정도가 더 크다는 비교를 나타냅니다.",
        "d52y-w3": "the tallest가 최상급이고, in her class가 미나와 비교하는 범위를 나타냅니다.",
        "d52y-w4": "much larger than은 저 방보다 크기 차이가 매우 크다는 뜻입니다. much는 비교급 larger를 강조합니다.",
        "d52y-w5": "three years older than은 두 사람의 나이 차이가 3년이라는 뜻입니다.",
        "d52y-w6": "twice as large as는 저 방과 비교해 크기가 두 배라는 뜻입니다. 배수 표현 뒤에는 원급 large가 옵니다.",
        "d52y-w7": "Jisu's는 Jisu's bag을 반복하지 않기 위한 소유격 대용 표현입니다.",
        "d52y-w8": "colder and colder는 날씨가 시간이 지날수록 점점 추워지는 변화를 나타냅니다.",
        "d52y-w9": "the more you practice, the better you become은 연습량이 늘수록 실력도 함께 좋아지는 연동 구조입니다.",
        "d52y-w10": "as long as you keep quiet는 조용히 한다는 조건을 나타냅니다. 여기서 as long as는 시간의 길이가 아니라 조건입니다.",
        "d52y-w11": "that I bought yesterday가 book을 설명하고, as useful as this one이 두 책의 유용한 정도가 같음을 나타냅니다.",
        "d52y-w12": "where I study가 room을 설명하고, much quieter than that one이 저 방보다 큰 조용함의 차이를 나타냅니다.",
        "d52y-w13": "learning English가 enjoys의 목적어인 동명사구이고, a little more than Jisu does가 좋아하는 정도의 작은 차이를 나타냅니다.",
        "d52y-w14": "the longer our teacher made us practice, the more confident we felt는 연습 시간이 길수록 자신감도 커지는 연동 구조입니다.",
        "d52y-w15": "one of the oldest buildings에서 buildings가 비교 집단이므로 복수형을 쓰고, where I live가 neighborhood를 설명합니다.",
        "d52y-w16": "twice as fast as Jisu does는 미나의 달리는 속도가 지수의 두 배라는 뜻입니다. does는 runs의 반복을 대신합니다.",
        "d52y-w17": "the more we read, the more words we find가 읽는 양과 발견하는 단어 수의 연동을 나타내고, that we do not know가 words를 설명합니다.",
        "d52y-w18": "as soon as I arrived home이 시간 관계를 나타내고, more difficult than yesterday's가 어제의 문제보다 어려운 정도를 비교합니다.",
        "d52y-w19": "longer than usual이 평소보다 오래 사용하는 차이를, as long as you are careful이 사용 조건을 나타냅니다.",
        "d52y-w20": "the more carefully the teacher makes the students read, the fewer mistakes they make는 읽는 주의 정도와 실수 수의 반대 방향 변화를 나타냅니다.",
        "d52y-w21": "as fast as Mina does가 두 사람의 달리는 속도가 같음을 나타내고, does는 runs의 반복을 대신합니다.",
        "d52y-w22": "not as heavy as는 이 가방이 저 가방과 무게가 같지 않고 더 가볍다는 뜻입니다.",
        "d52y-w23": "less expensive than은 첫 번째 계획보다 가격의 정도가 낮다는 비교를 나타냅니다.",
        "d52y-w24": "the least expensive가 목록 안에서 가격이 가장 낮은 정도를 나타내고, on the list가 비교 범위입니다.",
        "d52y-w25": "slightly heavier than은 내 가방보다 무게가 조금 더 크다는 뜻입니다. slightly는 작은 차이를 나타냅니다.",
        "d52y-w26": "that은 앞의 단수명사 population을 대신하고, that of Busan은 the population of Busan을 뜻합니다.",
        "d52y-w27": "the second largest city는 나라 안에서 크기 순위가 두 번째인 도시를 뜻하고, in the country가 범위입니다.",
        "d52y-w28": "the more you practice, the better you become은 연습이 늘수록 실력이 좋아진다는 연동 관계입니다.",
        "d52y-w29": "as soon as the meeting ended가 회의가 끝나자마자라는 시간 관계를 나타냅니다.",
        "d52y-w30": "as carefully as possible은 가능한 한 주의 깊게라는 정도를 나타냅니다.",
    },
    **{
        "d52z-w1": "if it rains tomorrow가 내일 비가 올 가능성을 조건으로 제시하고, will stay가 그 결과를 나타냅니다.",
        "d52z-w2": "if Mina studies hard가 실제로 일어날 수 있는 조건이고, will pass가 예상되는 결과입니다.",
        "d52z-w3": "knew는 현재 답을 모르는 현실과 거리를 둔 가정이고, would tell이 그 결과입니다.",
        "d52z-w4": "if I had more time은 현재 시간이 부족하다는 가정이고, would read가 가정한 결과입니다.",
        "d52z-w5": "could exercise는 시간이 더 있다면 운동할 수 있다는 가능성·능력을 나타냅니다.",
        "d52z-w6": "might travel은 시간이 더 있다면 여행할지도 모른다는 조심스러운 가능성을 나타냅니다.",
        "d52z-w7": "If I were you는 실제로 내가 너인 것은 아니지만 그 상황을 가정해 조언하는 표현입니다.",
        "d52z-w8": "If Mina were taller는 현재 키가 충분하지 않다는 가정이고, could reach가 가능한 결과입니다.",
        "d52z-w9": "did not have to work는 내일 일하지 않아도 되는 상황을 현재 현실과 거리를 두고 가정한 표현입니다.",
        "d52z-w10": "won은 미래의 복권 당첨을 현실에서 거리를 둔 가정으로 나타내고, would travel이 결과입니다.",
        "d52z-w11": "if I had more time과 would read가 가정법 과거의 조건과 결과이고, that you recommended가 book을 설명합니다.",
        "d52z-w12": "if Mina were taller가 가정의 조건이고, where I put the box가 shelf를 설명합니다.",
        "d52z-w13": "If I were you가 현실과 다른 상황을 가정하고, would study가 그 상황에서의 결과입니다. quieter는 비교급입니다.",
        "d52z-w14": "if the weather is nice는 실제 가능한 조건이므로 현재형 is를 쓰고, will go가 결과를 나타냅니다. that I mentioned yesterday가 park를 설명합니다.",
        "d52z-w15": "could buy가 돈이 더 있다면 노트북을 살 수 있다는 가능성을 나타내고, better와 to study with가 노트북의 성능과 용도를 설명합니다.",
        "d52z-w16": "if I see him은 실제로 일어날 수 있는 조건이므로 현재형 see를 쓰고, will tell이 결과입니다. that I want to talk to him은 말할 내용을 나타냅니다.",
        "d52z-w17": "knew와 could explain이 현재 답을 모른다는 가정과 가능한 결과를 나타냅니다. made us solve는 사역동사 구조입니다.",
        "d52z-w18": "If I were more confident가 현재 자신감이 부족하다는 가정이고, watched people listening은 지각동사 뒤 목적어와 현재분사 구조입니다.",
        "d52z-w19": "might enjoy가 시간이 더 있다면 영어 공부를 더 즐길지도 모른다는 가능성을 나타내고, learning English는 enjoy의 목적어입니다.",
        "d52z-w20": "If I were you가 조언을 위한 가정이고, where we first met가 the place를 설명합니다.",
        "d52z-w21": "if the bus comes soon은 실제 가능한 조건이므로 현재형 comes를 쓰고, will arrive가 결과입니다.",
        "d52z-w22": "if the train arrives on time은 실제 가능한 조건이고, will catch가 그 결과를 나타냅니다.",
        "d52z-w23": "if you finish your homework가 현실적으로 가능한 조건이고, can play가 허가·가능성을 나타냅니다.",
        "d52z-w24": "was at home yesterday는 실제 과거에 집에 있었는지 묻는 조건입니다. 시간 표현 yesterday가 있어 가정법 과거와 구별됩니다.",
        "d52z-w25": "if I had a car는 현재 차가 없다는 가정이고, would drive가 가정한 결과입니다.",
        "d52z-w26": "If I were you는 현실과 다른 상황을 가정하는 고정 표현이고, would wait가 그 상황에서의 행동입니다.",
        "d52z-w27": "knew his number는 현재 번호를 모른다는 가정이고, would call이 결과를 나타냅니다.",
        "d52z-w28": "If Mina were here가 현재 자리에 없다는 가정이고, might know가 조심스러운 가능성을 나타냅니다. what to do는 know의 내용입니다.",
        "d52z-w29": "If Joon spoke more slowly가 현재보다 천천히 말한다는 가정이고, could understand가 가능한 결과입니다.",
        "d52z-w30": "If Mina were not so busy가 현재 바쁘다는 현실과 거리를 둔 가정이고, could join이 가능한 결과입니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_comparison_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52y-")
    },
    "lib/features/english_grammar/data/grammar_practice_conditional1_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52z-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52Y.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52Z.docx",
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
