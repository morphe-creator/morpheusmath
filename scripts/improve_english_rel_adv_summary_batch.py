import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52p-w11": "where가 classroom과 내가 공부하는 장소의 관계를 연결합니다. reading books는 enjoy의 목적어인 동명사구입니다.",
        "d52p-w12": "why she decided to study harder가 the reason을 설명합니다. to study harder는 decided가 가리키는 행동입니다.",
        "d52p-w13": "when we stayed home이 the day를 설명하고, because it was raining이 집에 머문 이유를 나타냅니다.",
        "d52p-w14": "시간 관계가 분명하므로 the day 뒤의 when을 생략했습니다. made us stay는 사역동사 make 뒤에 목적어 us와 원형 stay를 둔 구조입니다.",
        "d52p-w15": "where I met a student가 classroom을 설명하고, carrying a large box가 student를 꾸미는 현재분사구입니다.",
        "d52p-w16": "where I saw the children playing이 park를 설명합니다. saw 뒤에서 the children이 playing의 의미상 주어인 지각동사 구조입니다.",
        "d52p-w17": "when she heard her name called가 moment를 설명합니다. her name이 called된 대상이므로 과거분사 called가 목적격보어로 쓰입니다.",
        "d52p-w18": "how I learned to solve the problem이 방법을 나타냅니다. without 뒤에는 동명사 using이 오고, to solve는 learned가 가리키는 행동입니다.",
        "d52p-w19": "wherever you study가 공부 장소의 범위를 열고, where you can focus가 a place를 설명합니다.",
        "d52p-w20": "however carefully you plan이 양보의 배경이고, that절 안의 where you study가 the place를 설명합니다. enough to help you focus는 충분한 정도와 목적을 나타냅니다.",
        "d52p-w21": "when we moved가 the year를 설명합니다. when은 이사한 시점이라는 시간 관계를 연결합니다.",
        "d52p-w22": "the school과 we first met 사이의 장소 관계가 문맥상 분명하므로 where를 생략할 수 있습니다.",
        "d52p-w23": "why she cried가 the reason을 설명합니다. why가 운 이유라는 관계를 연결합니다.",
        "d52p-w24": "the reason과 he called의 이유 관계가 분명하므로 why를 생략했습니다.",
        "d52p-w25": "how she cooked the soup 전체가 수프를 만든 방법을 나타냅니다. 방법을 나타내는 how절이므로 the way를 함께 쓰지 않습니다.",
        "d52p-w26": "the way가 방법을 나타내고 they start the class가 그 내용을 설명합니다. the way how처럼 두 표현을 겹치지 않습니다.",
        "d52p-w27": "whenever you can이 네가 올 수 있는 때마다라는 시간 범위를 나타냅니다.",
        "d52p-w28": "wherever you want가 네가 원하는 어느 장소에서든이라는 장소 범위를 나타냅니다.",
        "d52p-w29": "no matter where you go가 네가 어디로 가더라도라는 양보 의미를 만들고, I will support you와 연결됩니다.",
        "d52p-w30": "whatever you want 전체가 eat의 목적어입니다. whatever는 네가 원하는 것은 무엇이든이라는 의미를 포함합니다.",
    },
    **{
        "d52q-w1": "who sings well이 girl을 설명합니다. who가 sings의 주어인 주격 관계대명사이며 that으로도 바꿀 수 있습니다.",
        "d52q-w2": "which has a red cover가 book을 설명합니다. which가 has의 주어이고, 사물 선행사에는 that도 사용할 수 있습니다.",
        "d52q-w3": "who I met yesterday가 student를 설명합니다. I met ___에서 student가 목적어이므로 목적격 관계대명사입니다.",
        "d52q-w4": "we watched last night가 movie를 설명하고 movie는 watched의 목적어입니다. 목적격 관계대명사는 생략할 수 있습니다.",
        "d52q-w5": "whose products가 company의 제품을 나타냅니다. products가 복수이므로 are를 쓰고, company에 맞춰 중심 동사는 is입니다.",
        "d52q-w6": "where we first met가 place를 설명합니다. where는 ‘그 장소에서’라는 의미를 포함합니다.",
        "d52q-w7": "when I started school이 the day를 설명합니다. when은 학교생활을 시작한 날이라는 시간 관계를 나타냅니다.",
        "d52q-w8": "why he left early가 the reason을 설명합니다. why는 그 이유로 떠났다는 의미를 연결합니다.",
        "d52q-w9": "what I need 전체가 문장의 주어이며 ‘내가 필요한 것’을 뜻합니다. what은 선행사와 관계대명사의 의미를 함께 포함합니다.",
        "d52q-w10": "how I solved the problem 전체가 문제를 해결한 방법을 나타냅니다. how절 자체가 방법의 보어입니다.",
        "d52q-w11": "who enjoys reading English books가 student를 설명합니다. who가 enjoys의 주어이고 reading English books는 enjoy의 목적어인 동명사구입니다.",
        "d52q-w12": "where I go to study가 library를 설명합니다. to study는 도서관에 가는 목적을 나타냅니다.",
        "d52q-w13": "when I stayed home이 the day를 설명하고, because I was sick가 집에 있었던 이유를 나타냅니다.",
        "d52q-w14": "who made us stay after school이 teacher를 설명합니다. made us stay는 사역동사 make 뒤에 목적어 us와 원형 stay를 둔 구조입니다.",
        "d52q-w15": "who I saw running in the park가 boy를 설명합니다. I saw the boy running에서 boy가 목적어이고 running은 지각동사의 목적격보어입니다.",
        "d52q-w16": "when I heard my name called가 moment를 설명합니다. my name이 불린 대상이므로 called가 목적격보어로 쓰입니다.",
        "d52q-w17": "whose goal이 student의 목표를 나타냅니다. goal이 단수라 is를 쓰고, to become a doctor가 목표의 내용을 보어로 설명합니다.",
        "d52q-w18": "where I practice speaking English가 room을 설명합니다. speaking English는 practice의 목적어인 동명사구이고 to improve는 목적을 나타냅니다.",
        "d52q-w19": "wherever you go가 장소의 범위를 열고, who helped you understand English가 teacher를 설명합니다. help 뒤에는 목적어 you와 동사원형 understand가 옵니다.",
        "d52q-w20": "where I saw the children playing이 place를 설명합니다. playing은 지각동사 saw의 목적격보어이고, that my father took me to가 park를 설명합니다.",
        "d52q-w21": "who won the race가 girl을 설명합니다. who가 won의 주어인 주격 관계대명사입니다.",
        "d52q-w22": "that I bought last month가 phone을 설명합니다. I bought ___에서 phone이 목적어이므로 that 또는 which를 쓸 수 있습니다.",
        "d52q-w23": "to whom I sent the email이 person을 설명합니다. 전치사 to를 앞에 둔 격식 있는 구조에서는 사람 목적어에 whom을 씁니다.",
        "d52q-w24": "in which we held the meeting이 room을 설명합니다. 전치사 in과 관계대명사 which를 함께 쓴 장소 표현입니다.",
        "d52q-w25": "which we visited yesterday가 cafe를 설명합니다. we visited ___에서 cafe가 목적어이므로 which 또는 that을 씁니다. where는 목적어 자리를 대신하지 않습니다.",
        "d52q-w26": "that changed my life가 day를 설명합니다. the day가 changed의 주어이므로 관계대명사 that 또는 which를 쓰며, 시간이라고 해서 when을 쓰지 않습니다.",
        "d52q-w27": "whatever you want 전체가 eat의 목적어입니다. ‘원하는 것은 무엇이든’이라는 의미이므로 no matter what으로 바꾸지 않습니다.",
        "d52q-w28": "no matter where you go가 어디로 가더라도라는 양보 의미를 나타냅니다. 장소 범위를 열어 주는 표현입니다.",
        "d52q-w29": "however carefully you plan이 아무리 주의 깊게 계획해도라는 양보 의미를 만듭니다. however 뒤에 부사 carefully가 옵니다.",
        "d52q-w30": "where I saw the children playing이 park를 설명합니다. where는 장소 관계를 연결하고, playing은 saw의 목적격보어입니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_rel_adv2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52p-")
    },
    "lib/features/english_grammar/data/grammar_practice_rel_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52q-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52P.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52Q.docx",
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
