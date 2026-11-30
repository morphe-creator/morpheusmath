import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52k-w11": "teacher는 사람 선행사이고, who speaks French가 그 선생님을 설명합니다. who가 speaks의 주어입니다.",
        "d52k-w12": "which stopped working이 computer를 설명합니다. which가 관계절의 주어이고 working은 ‘작동하다’라는 동작을 나타냅니다.",
        "d52k-w13": "student는 사람 선행사이므로 who 또는 that을 쓸 수 있습니다. who/that helped me가 student를 설명합니다.",
        "d52k-w14": "which is parked outside가 car를 설명합니다. which가 관계절의 주어이고 is parked가 주차된 상태를 나타냅니다.",
        "d52k-w15": "which we watched가 movie를 설명합니다. we가 주어이고 movie는 watched의 목적어 자리와 연결됩니다.",
        "d52k-w16": "that I know가 boy를 설명합니다. I know ___에서 boy가 목적어이므로 that이 그 자리를 연결합니다. 여기서 that은 명사절 접속사가 아닙니다.",
        "d52k-w17": "which helped me가 medicine을 설명합니다. which가 관계절의 주어이고 me는 helped의 목적어입니다.",
        "d52k-w18": "사람 선행사 girl을 설명하는 주격 관계절이므로 who 또는 that을 쓸 수 있습니다. 관계대명사가 sings의 주어입니다.",
        "d52k-w19": "that has a large screen이 phone을 설명합니다. that이 관계절의 주어이고 a large screen은 has의 목적어입니다.",
        "d52k-w20": "that I bought가 book을 설명합니다. I bought ___에서 book이 목적어이므로 that이 그 자리를 대신합니다.",
        "d52k-w21": "that teaches science가 teacher를 설명합니다. 사람 선행사에는 who 또는 that을 쓸 수 있고, The teacher is very popular가 중심 문장입니다.",
        "d52k-w22": "who is running이 boy를 설명합니다. 사람 선행사에는 who 또는 that을 쓸 수 있으며 who가 is running의 주어입니다.",
        "d52k-w23": "doctor는 사람 선행사이므로 who 또는 that을 쓸 수 있습니다. that treated me에서 that이 treated의 주어입니다.",
        "d52k-w24": "that stopped working이 computer를 설명합니다. 사물 선행사에는 that 또는 which를 쓸 수 있습니다.",
        "d52k-w25": "who speaks French가 a teacher를 설명합니다. teacher가 사람 선행사이고 who가 speaks의 주어입니다.",
        "d52k-w26": "which has a large screen이 a phone을 설명합니다. phone이 사물 선행사이고 which가 has의 주어입니다.",
        "d52k-w27": "that is parked outside가 car를 설명합니다. car가 사물 선행사이므로 that 또는 which를 쓸 수 있습니다.",
        "d52k-w28": "that helped me가 medicine을 설명합니다. medicine은 사물 선행사이고 that이 helped의 주어입니다.",
        "d52k-w29": "who I know가 boy를 설명합니다. I know ___에서 boy가 목적어이므로 who가 그 목적어 자리를 연결합니다.",
        "d52k-w30": "who sings well이 teacher를 설명합니다. teacher가 사람 선행사이고 who가 sings의 주어입니다.",
    },
    **{
        "d52l-w1": "who helped me가 boy를 설명합니다. who가 helped의 주어이므로 목적어처럼 생략할 수 없는 주격 관계대명사입니다.",
        "d52l-w2": "who I helped가 boy를 설명합니다. I helped ___에서 boy가 목적어이므로 목적격 관계대명사 who를 썼습니다.",
        "d52l-w3": "I bought가 book을 설명하는 관계절이고, book은 bought의 목적어입니다. 목적격 관계대명사 that/which는 생략할 수 있습니다.",
        "d52l-w4": "who lives next door가 man을 설명합니다. who가 lives의 주어이므로 관계대명사를 생략하지 않습니다.",
        "d52l-w5": "who is wearing a red dress를 현재분사구 wearing a red dress로 줄인 구조입니다. wearing 앞에 관계대명사를 따로 넣지 않습니다.",
        "d52l-w6": "that was written by Orwell을 과거분사구 written by Orwell로 줄였습니다. 책이 쓰인 대상이므로 수동 의미의 과거분사를 씁니다.",
        "d52l-w7": "interested in science가 Students를 뒤에서 꾸미는 형용사구입니다. ‘과학에 관심이 있는’이라는 상태를 나타냅니다.",
        "d52l-w8": "on the desk가 books를 뒤에서 꾸미는 전치사구입니다. that are를 넣지 않고도 책의 위치를 나타낼 수 있습니다.",
        "d52l-w9": "I met가 man을 설명하는 관계절이고 man은 met의 목적어입니다. 목적격 who/whom은 생략할 수 있습니다.",
        "d52l-w10": "who study hard가 students를 설명하고, The students get good grades가 중심 문장입니다. 중심 동사는 get입니다.",
        "d52l-w11": "who sings well이 girl을 설명합니다. who가 sings의 주어이므로 주격 관계대명사이며 생략할 수 없습니다.",
        "d52l-w12": "who I met가 girl을 설명합니다. I met ___에서 girl이 목적어이므로 목적격 관계대명사이고 생략할 수 있습니다.",
        "d52l-w13": "we watched가 movie를 설명하고 movie는 watched의 목적어입니다. 목적격 that/which가 생략된 형태입니다.",
        "d52l-w14": "that runs fast가 dog를 설명합니다. that이 runs의 주어인 주격 관계대명사이므로 생략하지 않습니다.",
        "d52l-w15": "I bought yesterday가 book을 설명하고, The book was expensive가 중심 문장입니다. book은 bought의 목적어라 관계대명사를 생략할 수 있습니다.",
        "d52l-w16": "who is wearing a hat을 wearing a hat으로 줄인 현재분사구입니다. who나 that을 따로 넣는 구조가 아닙니다.",
        "d52l-w17": "on the desk가 book을 뒤에서 꾸미는 전치사구입니다. 관계절을 쓰지 않고도 책의 위치를 표현합니다.",
        "d52l-w18": "I met가 boy를 설명하고 boy는 met의 목적어입니다. 중심 문장의 동사는 lives이므로 관계절과 구분해야 합니다.",
        "d52l-w19": "interested in art가 students를 뒤에서 꾸미는 형용사구입니다. can join이 중심 문장의 동사구입니다.",
        "d52l-w20": "who called me가 boy를 설명합니다. who가 called의 주어이므로 주격 관계대명사를 생략할 수 없습니다.",
        "d52l-w21": "who I called가 boy를 설명합니다. I called ___에서 boy가 목적어이므로 목적격 관계대명사이고 생략할 수 있습니다.",
        "d52l-w22": "I saw가 dog를 설명하고 dog는 saw의 목적어입니다. 목적격 that이 생략된 형태입니다.",
        "d52l-w23": "which works well이 computer를 설명합니다. which가 works의 주어인 주격 관계대명사이므로 생략하지 않습니다.",
        "d52l-w24": "that was written by Orwell이 book을 설명하는 완전한 관계절입니다. was written은 수동태이고, 이를 written by Orwell로 줄일 수 있습니다.",
        "d52l-w25": "responsible for the project가 people을 뒤에서 꾸미는 형용사구입니다. met today가 중심 문장의 동사입니다.",
        "d52l-w26": "who lives next door가 boy를 설명합니다. who가 lives의 주어이므로 주격 관계대명사를 생략하지 않습니다.",
        "d52l-w27": "whom I met가 man을 설명합니다. whom은 사람을 가리키는 목적격 관계대명사의 격식 있는 형태입니다.",
        "d52l-w28": "she wrote가 book을 설명하고 book은 wrote의 목적어입니다. 목적격 that/which가 생략되었습니다.",
        "d52l-w29": "who is wearing a red dress가 girl을 설명합니다. who가 wearing의 의미상 주어인 주격 관계대명사입니다.",
        "d52l-w30": "who studies hard가 student를 설명하고, gets good grades가 중심 문장의 동사입니다. 단수 선행사 student에 맞춰 studies와 gets를 씁니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_relative2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52k-")
    },
    "lib/features/english_grammar/data/grammar_practice_relative3_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52l-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52K.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52L.docx",
]


def replace_explanation(text: str, item_id: str, explanation: str) -> tuple[str, int]:
    rel_omit = rf"(gRelOmit\(\s*'{re.escape(item_id)}'.*?\],\s*\[.*?\],\s*)'(?:[^'\\]|\\.)*'"
    text, count = re.subn(
        rel_omit,
        rf"\g<1>'{explanation}'",
        text,
        count=1,
        flags=re.DOTALL,
    )
    if count:
        return text, count
    regular = rf"(g(?:Compose|RelPerson|RelThing)\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
    return re.subn(
        regular,
        rf"\g<1>'{explanation}'",
        text,
        count=1,
        flags=re.DOTALL,
    )


def update_bank(relative_path: str, updates: dict[str, str]) -> int:
    path = ROOT / relative_path
    text = path.read_text(encoding="utf-8")
    total = 0
    for item_id, explanation in updates.items():
        text, count = replace_explanation(text, item_id, explanation)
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
