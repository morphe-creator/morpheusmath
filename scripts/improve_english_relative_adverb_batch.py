import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52n-w21": "what I meant가 be동사 뒤의 보어로 쓰여 ‘내가 뜻한 것’을 나타냅니다.",
        "d52n-w22": "what I saw 전체가 문장의 주어이고, what은 saw의 목적어인 ‘내가 본 것’을 나타냅니다.",
        "d52n-w23": "선행사 the song이 있으므로 what이 아니라 관계대명사 that을 씁니다. that she sang가 song을 설명합니다.",
        "d52n-w24": "that he is honest는 내부 문장이 완성된 명사절입니다. that은 ‘그가 정직하다는 것’을 know의 목적어로 연결합니다.",
        "d52n-w25": "what we found 전체가 문장의 주어입니다. what은 ‘우리가 찾은 것’을 나타내며 별도 선행사는 필요하지 않습니다.",
        "d52n-w26": "what I said 전체가 forgot의 목적어입니다. what은 ‘내가 말한 것’을 뜻합니다.",
        "d52n-w27": "what you need가 주어로 ‘네가 필요한 것’을 나타냅니다. what은 선행사와 관계대명사의 의미를 함께 포함합니다.",
        "d52n-w28": "what she bought가 know의 목적어인 간접의문문입니다. what은 bought의 목적어이면서 ‘무엇을’이라는 의미를 나타냅니다.",
        "d52n-w29": "what she bought 전체가 주어이고 ‘그녀가 산 것’을 뜻합니다.",
        "d52n-w30": "선행사 the thing이 있으므로 관계대명사 that을 씁니다. what I need와 달리 what을 함께 쓰지 않습니다.",
    },
    **{
        "d52o-w1": "where I live가 house를 설명합니다. where는 ‘그 집에서’라는 장소 의미를 포함하며 I live는 완전한 절입니다.",
        "d52o-w2": "that I bought가 house를 설명합니다. I bought ___에서 house가 목적어이므로 관계대명사 that을 씁니다.",
        "d52o-w3": "which I visited가 place를 설명합니다. I visited ___에서 place가 목적어이므로 which를 씁니다.",
        "d52o-w4": "where I stayed가 place를 설명합니다. where는 ‘그 장소에서’라는 의미를 포함하고 I stayed는 완전한 절입니다.",
        "d52o-w5": "when I met her가 the day를 설명합니다. when은 ‘그날에’라는 시간 의미를 포함합니다.",
        "d52o-w6": "that changed my life가 the day를 설명합니다. the day가 changed의 주어이므로 관계대명사 that을 씁니다.",
        "d52o-w7": "why he left가 the reason을 설명합니다. why는 ‘그 이유로’라는 이유 의미를 포함합니다.",
        "d52o-w8": "in which I live는 ‘그 집에서 내가 산다’라는 뜻입니다. 전치사 in과 관계대명사 which를 함께 쓴 격식 있는 표현입니다.",
        "d52o-w9": "who I talked to가 person을 설명합니다. I talked to the person에서 전치사 to를 뒤에 남긴 구조입니다.",
        "d52o-w10": "with which he opened the box가 tool을 설명합니다. with는 도구를 나타내며, 장소·시간·이유에 해당하는 일반 관계부사 하나로 바꾸지 않습니다.",
        "d52o-w11": "where I work가 city를 설명합니다. where는 ‘그 도시에서’라는 장소 의미를 포함합니다.",
        "d52o-w12": "that I read가 book을 설명합니다. I read ___에서 book이 목적어이므로 관계대명사 that을 씁니다.",
        "d52o-w13": "where we stayed가 hotel을 설명합니다. where는 호텔에서 머물렀다는 장소 관계를 나타냅니다.",
        "d52o-w14": "which we booked가 hotel을 설명합니다. we booked ___에서 hotel이 목적어이므로 which를 씁니다.",
        "d52o-w15": "when we moved가 year를 설명합니다. when은 이사한 시점이라는 시간 관계를 나타냅니다.",
        "d52o-w16": "that followed가 year를 설명합니다. the year가 followed의 주어이므로 관계대명사 that을 씁니다.",
        "d52o-w17": "why she cried가 the reason을 설명합니다. why가 울었던 이유라는 의미를 연결합니다.",
        "d52o-w18": "in which we sat은 ‘그 방 안에서 우리가 앉았다’는 뜻입니다. 전치사 in과 which를 함께 씁니다.",
        "d52o-w19": "who I spoke to가 teacher를 설명합니다. speak to의 전치사 to를 관계절 끝에 남긴 형태입니다.",
        "d52o-w20": "with which he opened the door가 key를 설명합니다. with which는 그 열쇠를 수단으로 사용했다는 의미를 나타냅니다.",
        "d52o-w21": "where children play가 park를 설명합니다. where는 공원에서 아이들이 논다는 장소 관계를 나타냅니다.",
        "d52o-w22": "that we watched가 movie를 설명합니다. we watched ___에서 movie가 목적어이므로 that을 씁니다.",
        "d52o-w23": "when it rained가 the morning을 설명합니다. when은 비가 온 아침이라는 시간 관계를 연결합니다.",
        "d52o-w24": "that changed everything가 the morning을 설명합니다. the morning이 changed의 주어이므로 관계대명사 that을 씁니다.",
        "d52o-w25": "where she was born이 village를 설명합니다. where는 그 마을에서 태어났다는 장소 의미를 포함합니다.",
        "d52o-w26": "which I sat on이 chair를 설명합니다. I sat on the chair에서 전치사 on을 뒤에 남긴 구조입니다.",
        "d52o-w27": "on which I sat은 ‘그 의자에 내가 앉았다’는 뜻입니다. 전치사 on을 관계대명사 which 앞에 둔 격식 있는 표현입니다.",
        "d52o-w28": "when we met가 the time을 설명합니다. when은 우리가 만난 시점이라는 시간 관계를 나타냅니다.",
        "d52o-w29": "why I called가 the reason을 설명합니다. why가 전화한 이유를 연결합니다.",
        "d52o-w30": "that he opened가 box를 설명합니다. he opened ___에서 box가 목적어이므로 관계대명사 that을 씁니다.",
    },
    **{
        "d52p-w1": "when we first met가 the day를 설명합니다. when은 처음 만난 날이라는 시간 관계를 직접 연결합니다.",
        "d52p-w2": "the place와 we first met 사이의 장소 관계가 분명하므로 where를 생략할 수 있습니다. we first met는 문맥상 그 장소에서 만났다는 뜻입니다.",
        "d52p-w3": "why he left가 the reason을 설명합니다. why가 떠난 이유라는 관계를 연결합니다.",
        "d52p-w4": "the reason과 I was late의 이유 관계가 분명하므로 why를 생략할 수 있습니다.",
        "d52p-w5": "how I solved the problem 전체가 문제를 해결한 방법을 나타냅니다. the way와 how를 함께 쓰지 않습니다.",
        "d52p-w6": "the way가 방법을 나타내므로 뒤에는 we do this라는 절만 둡니다. the way how처럼 겹쳐 쓰지 않습니다.",
        "d52p-w7": "whenever you want가 네가 원할 때마다라는 반복적인 시간 범위를 나타냅니다.",
        "d52p-w8": "wherever you like가 네가 좋아하는 어느 장소에서든이라는 장소 범위를 나타냅니다.",
        "d52p-w9": "No matter what happens가 어떤 일이 일어나더라도라는 양보 의미를 만들고, 주절의 stay calm과 연결됩니다.",
        "d52p-w10": "however carefully you plan이 ‘아무리 신중하게 계획해도’라는 양보 의미를 나타냅니다. however 뒤에 부사 carefully가 옵니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_relative5_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52n-")
    },
    "lib/features/english_grammar/data/grammar_practice_rel_adv1_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52o-")
    },
    "lib/features/english_grammar/data/grammar_practice_rel_adv2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52p-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52N.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52O.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52P.docx",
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
