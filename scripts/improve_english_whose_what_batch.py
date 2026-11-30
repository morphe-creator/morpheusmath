import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52m-w1": "whose father가 girl과 아버지의 소유 관계를 나타냅니다. father가 관계절의 주어이고, The girl is my friend가 중심 문장입니다.",
        "d52m-w2": "whose name은 student의 이름을 뜻하며, I forgot ___에서 목적어 역할을 합니다.",
        "d52m-w3": "whose bicycle이 boy의 자전거를 나타내고 관계절의 주어가 됩니다. was stolen은 자전거가 도난당한 수동태입니다.",
        "d52m-w4": "whose parents가 student의 부모님을 나타냅니다. parents가 복수이므로 관계절 동사는 live이고, studies는 중심 문장의 동사입니다.",
        "d52m-w5": "사물 선행사 house에도 whose를 쓸 수 있습니다. whose roof가 집의 지붕이라는 소유·부분 관계를 나타냅니다.",
        "d52m-w6": "whose products가 company의 제품을 나타냅니다. products가 복수이므로 are를 쓰고, company가 단수 주어인 중심 문장에는 is를 씁니다.",
        "d52m-w7": "whose book은 writer의 책을 뜻하며, I read ___에서 read의 목적어 역할을 합니다.",
        "d52m-w8": "whose windows가 room의 창문을 나타냅니다. windows가 복수이므로 are이고, room은 중심 문장의 단수 주어입니다.",
        "d52m-w9": "whose brother가 student의 남동생을 나타냅니다. brother가 관계절의 주어이고 me는 helped의 목적어입니다.",
        "d52m-w10": "whose name은 company의 이름을 뜻하며, I cannot remember ___에서 목적어 역할을 합니다.",
        "d52m-w11": "whose father가 boy의 아버지를 나타냅니다. father가 단수이므로 is를 쓰고, The boy is my friend가 중심 문장입니다.",
        "d52m-w12": "whose parents가 girl의 부모님을 나타냅니다. parents가 복수이므로 관계절에는 are doctors를 씁니다.",
        "d52m-w13": "whose roof 자체에 집의 지붕이라는 소유 관계가 포함되어 있으므로 뒤에 the를 다시 쓰지 않습니다.",
        "d52m-w14": "whose name은 writer의 이름을 뜻하고, I forgot ___에서 forgot의 목적어가 됩니다.",
        "d52m-w15": "사물·단체 선행사 company에도 whose를 사용할 수 있습니다. whose products가 회사와 제품의 관계를 나타냅니다.",
        "d52m-w16": "whose bicycle이 girl의 자전거를 나타내는 관계절의 주어입니다. was stolen은 자전거를 주어로 한 수동태입니다.",
        "d52m-w17": "whose windows가 house의 창문을 나타냅니다. windows가 복수이므로 are large를 쓰고, is bright는 house에 맞춘 중심 동사입니다.",
        "d52m-w18": "whose brother가 girl의 남동생을 뜻합니다. brother가 단수 주어로 helped를 이끌고, girl은 중심 문장의 주어입니다.",
        "d52m-w19": "whose book은 student의 책을 뜻하며, I read ___에서 book이 read의 목적어가 됩니다.",
        "d52m-w20": "whose parents가 girl의 부모님을 나타냅니다. parents가 복수이므로 live를 쓰고, girl에 맞춰 studies를 씁니다.",
        "d52m-w21": "whose name은 student의 이름을 뜻하고, I cannot remember ___에서 remember의 목적어가 됩니다.",
        "d52m-w22": "whose father에 이미 student의 아버지라는 소유 관계가 들어 있으므로 뒤에 her를 겹쳐 쓰지 않습니다.",
        "d52m-w23": "whose roof가 room의 지붕을 나타내는 전체·부분 관계입니다. roof가 단수이므로 is red를 씁니다.",
        "d52m-w24": "whose books가 writer의 책들을 나타냅니다. books가 복수 주어이므로 are popular를 씁니다.",
        "d52m-w25": "whose books가 writer의 책들을 뜻하고, many students read ___에서 books가 read의 목적어입니다.",
        "d52m-w26": "whose bicycle이 student의 자전거를 나타내고 관계절의 주어가 됩니다. was stolen은 수동태입니다.",
        "d52m-w27": "whose name이 company의 이름을 나타냅니다. 단체를 가리키는 company에도 소유를 나타내는 whose를 쓸 수 있습니다.",
        "d52m-w28": "whose father가 girl의 아버지를 뜻합니다. father가 단수 주어이므로 is a doctor를 씁니다.",
        "d52m-w29": "whose windows가 house의 창문들을 나타냅니다. windows가 복수이므로 are large이고, is bright는 house에 맞춥니다.",
        "d52m-w30": "whose brother가 boy의 남동생을 나타냅니다. 선행사 boy 자체가 아니라 boy와 소유 관계인 brother가 관계절의 주어입니다.",
    },
    **{
        "d52n-w1": "what I want 전체가 문장의 주어이며 ‘내가 원하는 것’을 뜻합니다. what 안에 선행사와 관계대명사의 의미가 함께 들어 있습니다.",
        "d52n-w2": "what I bought는 ‘내가 산 것’을 뜻하고, what이 bought의 목적어 역할을 합니다.",
        "d52n-w3": "what you made 전체가 liked의 목적어입니다. what은 별도의 선행사 없이 ‘네가 만든 것’을 나타냅니다.",
        "d52n-w4": "what I wanted가 be동사 뒤의 보어입니다. what절은 ‘내가 원했던 것’을 뜻합니다.",
        "d52n-w5": "앞에 선행사 the book이 있으므로 what이 아니라 관계대명사 that을 씁니다. that I want가 book을 설명합니다.",
        "d52n-w6": "that he wants the book은 내부 문장이 완성된 명사절입니다. that은 he wants the book 전체를 know의 목적어로 연결합니다.",
        "d52n-w7": "what he wants 전체가 문장의 주어이며 ‘그가 원하는 것’을 뜻합니다. 별도의 선행사는 필요하지 않습니다.",
        "d52n-w8": "what I need가 주어로 ‘내가 필요한 것’을 뜻합니다. what은 the thing that과 비슷한 의미를 한 단어로 포함합니다.",
        "d52n-w9": "what she cooked 전체가 ate의 목적어입니다. she가 주어이고 what은 cooked의 목적어인 ‘그녀가 요리한 것’을 나타냅니다.",
        "d52n-w10": "what happened 전체가 문장의 주어입니다. what이 안쪽 절에서 happened의 주어이면서 ‘일어난 일’을 나타냅니다.",
        "d52n-w11": "what she said 전체가 주어이고, what은 she said에서 said의 목적어 역할을 합니다.",
        "d52n-w12": "what you said 전체가 remember의 목적어입니다. what은 ‘네가 말한 것’을 뜻합니다.",
        "d52n-w13": "what we need가 be동사 뒤의 보어입니다. what절은 ‘우리가 필요한 것’을 나타냅니다.",
        "d52n-w14": "what you did 전체가 문장의 주어입니다. what이 did의 목적어가 되어 ‘네가 한 일’을 나타냅니다.",
        "d52n-w15": "선행사 the movie가 이미 있으므로 what이 아니라 관계대명사 that을 씁니다. that I watched가 movie를 설명합니다.",
        "d52n-w16": "that she is honest는 she is honest라는 완성된 절을 think의 목적어로 연결하는 명사절입니다.",
        "d52n-w17": "what they need 전체가 문장의 주어이고 ‘그들이 필요한 것’을 뜻합니다.",
        "d52n-w18": "what Tom cooked 전체가 ate의 목적어입니다. what이 cooked의 목적어가 되어 ‘톰이 요리한 것’을 나타냅니다.",
        "d52n-w19": "what you choose가 문장의 주어이고, what은 choose의 목적어입니다. 전체 의미는 ‘네가 고르는 것’입니다.",
        "d52n-w20": "what I wrote 전체가 liked의 목적어입니다. what이 ‘내가 쓴 것’을 나타내며 별도 선행사는 필요하지 않습니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_relative4_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52m-")
    },
    "lib/features/english_grammar/data/grammar_practice_relative5_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52n-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52M.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52N.docx",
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
