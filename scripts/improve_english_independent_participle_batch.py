import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52s-w21": "Seeing the bus에서 Mina가 버스를 본 주체이므로 현재분사 seeing을 씁니다.",
        "d52s-w22": "Exhausted after practice가 선수들이 연습 뒤 지친 상태임을 나타냅니다. 사람이 느끼는 상태이므로 exhausted를 씁니다.",
        "d52s-w23": "Feeling nervous에서 she가 긴장한 상태를 느끼는 주체입니다. feeling과 spoke의 주어가 같으므로 현재분사 형태를 씁니다.",
        "d52s-w24": "Having finished the book이 책을 다 읽은 일이 반납보다 먼저였음을 나타냅니다. it은 the book을 가리킵니다.",
        "d52s-w25": "Having cleaned his room이 방을 치운 일이 나간 일보다 먼저였음을 나타내며, 두 동작의 주체는 Joon입니다.",
        "d52s-w26": "Having been praised by her teacher가 Mina가 먼저 칭찬받은 완료·수동 상황임을 나타냅니다.",
        "d52s-w27": "Not knowing the address가 주소를 몰랐다는 이유를 나타냅니다. not은 knowing 앞에 둡니다.",
        "d52s-w28": "Not feeling well이 Joon의 좋지 않은 몸 상태를 부정 형태로 나타냅니다. not이 feeling 앞에 옵니다.",
        "d52s-w29": "Not having seen the message가 메시지를 보지 못한 일이 답장하지 않은 일보다 먼저였음을 나타냅니다.",
        "d52s-w30": "Having completed the test가 시험을 끝낸 일이 답을 확인한 일보다 먼저였음을 나타냅니다. 주체는 the students입니다.",
    },
    **{
        "d52t-w1": "The weather가 being fine의 자체 주어인 독립분사구문입니다. 날씨가 좋다는 배경과 we went for a walk를 연결합니다.",
        "d52t-w2": "The meeting이 being over의 주어인 독립분사구문입니다. 회의가 끝난 상황을 배경으로 everyone left the room이 이어집니다.",
        "d52t-w3": "There being no bus에서 there가 존재 상황의 주어 역할을 하고, 버스가 없다는 이유가 we walked to the station으로 이어집니다.",
        "d52t-w4": "with the baby sleeping에서 the baby가 sleeping의 주체입니다. 아기가 자는 상태를 배경으로 we spoke quietly가 이어집니다.",
        "d52t-w5": "with the door locked에서 the door가 잠긴 대상이고 locked가 그 상태를 나타냅니다.",
        "d52t-w6": "Generally speaking은 일반적인 관점에서 말하면이라는 관용 표현입니다. speaking의 주체를 exercise로 해석하지 않습니다.",
        "d52t-w7": "Judging from the dark clouds는 먹구름을 근거로 판단하면이라는 관용 표현입니다. 뒤의 it may rain soon이 판단의 내용입니다.",
        "d52t-w8": "Considering his age는 그의 나이를 고려하면이라는 관점 표현입니다. considering 뒤에 판단의 기준인 his age가 옵니다.",
        "d52t-w9": "Speaking of movies는 영화 이야기가 나와서 말인데라는 화제 전환 표현입니다. 뒤의 have you seen this movie가 주절입니다.",
        "d52t-w10": "Weather permitting에서 weather가 permitting의 주어입니다. 날씨가 허락하면이라는 조건을 we will have a picnic과 연결합니다.",
        "d52t-w11": "The weather가 being fine의 주어인 독립분사구문이고, to eat lunch in the park는 공원에서 점심을 먹기로 한 목적·내용을 나타냅니다.",
        "d52t-w12": "There being no bus가 버스가 없다는 이유를 나타냅니다. there는 존재를 나타내는 독립분사구문의 주어 역할을 합니다.",
        "d52t-w13": "with the children playing에서 children이 playing의 주체입니다. that you gave me가 book을 설명하는 관계절입니다.",
        "d52t-w14": "with the door locked에서 door가 잠긴 상태이고, where the meeting was held가 room을 설명합니다.",
        "d52t-w15": "Judging from the way he speaks는 그가 말하는 방식을 근거로 판단하면이라는 표현입니다. he speaks가 the way를 설명합니다.",
        "d52t-w16": "Considering that she had little time은 시간이 거의 없었다는 점을 고려하면이라는 관점절입니다. that절이 고려할 내용을 나타냅니다.",
        "d52t-w17": "Generally speaking은 일반적으로 말하면이라는 관용 표현이고, who review regularly가 students를 설명합니다.",
        "d52t-w18": "with her eyes closed에서 her eyes가 감긴 상태입니다. heard the teacher explain은 지각동사 뒤 목적어와 동사원형 구조입니다.",
        "d52t-w19": "There being no one to help us가 도와줄 사람이 없다는 이유를 나타냅니다. to help us가 no one을 설명하고 to solve는 결정한 행동입니다.",
        "d52t-w20": "All things considered는 모든 것을 고려하면이라는 관용적 독립분사 표현입니다. where we stayed가 the place를 설명합니다.",
        "d52t-w21": "The weather가 being cold의 자체 주어인 독립분사구문입니다. 추운 날씨를 배경으로 we stayed inside가 이어집니다.",
        "d52t-w22": "The work가 completed의 의미상 주어이고, 일이 끝난 상태를 배경으로 we went home이 이어집니다.",
        "d52t-w23": "It이 being Sunday의 주어인 독립분사구문입니다. 일요일이라는 배경 때문에 most stores were closed가 이어집니다.",
        "d52t-w24": "with the windows closed에서 windows가 닫힌 대상이고 closed가 그 상태를 나타냅니다. the room became warm이 주절입니다.",
        "d52t-w25": "with the children playing에서 children이 playing의 주체입니다. 아이들이 노는 동안 I finished my work가 이루어집니다.",
        "d52t-w26": "Strictly speaking은 엄밀히 말하면이라는 관용적인 관점 표현입니다. 뒤의 this answer is not correct가 판단 내용입니다.",
        "d52t-w27": "with the sun shining brightly에서 the sun이 shining의 주체입니다. 햇빛이 비치는 동반 상황과 we ate lunch outside를 연결합니다.",
        "d52t-w28": "Weather permitting에서 weather가 permitting의 주어입니다. 날씨가 허락한다는 조건을 we will eat lunch outside와 연결합니다.",
        "d52t-w29": "with her eyes closed에서 her eyes가 감긴 상태를 나타냅니다. with 뒤에 명사와 과거분사를 둔 구조입니다.",
        "d52t-w30": "All things considered는 모든 사정을 고려하면이라는 관용적 독립분사 표현입니다. the plan is fine이 판단의 내용입니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_participle_clause2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52s-")
    },
    "lib/features/english_grammar/data/grammar_practice_participle_clause3_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52t-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52S.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52T.docx",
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
