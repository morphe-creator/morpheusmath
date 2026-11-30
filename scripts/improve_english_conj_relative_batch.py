import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    "d52i-w21": "what he bought가 know의 목적어인 명사절입니다. 간접의문문에서는 did를 남기지 않고 bought가 과거를 나타냅니다.",
    "d52i-w22": "Although it was raining이 양보의 배경이고 we went out이 그와 반대되는 중심 내용입니다.",
    "d52i-w23": "and가 같은 주어 He가 하는 두 동작, opened와 walked를 대등하게 연결합니다.",
    "d52i-w24": "if he will come 전체가 know의 목적어인 여부 명사절입니다. 여기서 if는 조건이 아니라 ‘~인지’를 뜻합니다.",
    "d52i-w25": "after 뒤에 school이라는 명사구가 와서 방과 후라는 시간을 나타냅니다.",
    "d52i-w26": "after 뒤에 school ended라는 주어와 동사가 있는 절이 와서 학교가 끝난 뒤라는 시간을 나타냅니다.",
    "d52i-w27": "why she left가 know의 목적어인 간접의문문입니다. 안쪽은 she + left의 평서문 어순입니다.",
    "d52i-w28": "전체 문장은 질문이지만 where she lives는 평서문 어순의 간접의문문입니다.",
    "d52i-w29": "where I lived가 asked의 목적어인 간접의문문입니다. 질문의 내용을 전달하므로 I + lived 순서를 씁니다.",
    "d52i-w30": "so + 부사 + that 구조로 말한 속도가 느린 정도와 그 결과를 연결합니다.",
    "d52j-w1": "The boy is my brother가 중심 문장이고, who is running이 현재 달리고 있는 소년을 설명합니다. who가 관계절의 주어입니다.",
    "d52j-w2": "who sings well이 girl을 꾸밉니다. who가 관계절의 주어이므로 뒤에 동사 sings가 바로 옵니다.",
    "d52j-w3": "that I bought가 book을 꾸밉니다. I bought ___에서 빈자리가 목적어이므로 that이 book과 연결됩니다.",
    "d52j-w4": "that I bought yesterday가 book을 설명하고, The book was expensive가 중심 문장입니다.",
    "d52j-w5": "who helps others가 boy를 꾸밉니다. 관계절의 주어 who가 helps를 이끌고, others는 helps의 목적어입니다.",
    "d52j-w6": "that runs fast가 dog를 설명합니다. that이 관계절의 주어이므로 runs가 뒤따릅니다.",
    "d52j-w7": "that I met가 boy를 꾸밉니다. I met ___에서 빈자리가 목적어이므로 that이 boy와 연결됩니다.",
    "d52j-w8": "that she wrote가 book을 설명합니다. she가 관계절의 주어이고 book은 wrote의 목적어 자리와 연결됩니다.",
    "d52j-w9": "who study regularly가 어떤 학생들을 가리키는지 범위를 정하고, Students improve faster가 중심 내용입니다.",
    "d52j-w10": "that I know가 student를 설명합니다. I know ___에서 빈자리가 목적어이므로 관계대명사가 student와 연결됩니다.",
    "d52j-w11": "The boy is my brother가 중심 문장이고, who is running in the playground가 운동장에서 뛰는 소년을 설명합니다.",
    "d52j-w12": "who I met가 girl을 꾸밉니다. I met ___에서 girl이 목적어 역할을 하므로 관계대명사 뒤에 주어 I가 옵니다.",
    "d52j-w13": "that he wrote가 book을 설명합니다. he가 관계절의 주어이고 book은 wrote의 목적어입니다.",
    "d52j-w14": "who sings well이 boy를 꾸미며, who가 관계절의 주어이므로 sings가 뒤에 옵니다.",
    "d52j-w15": "that I bought가 book을 설명합니다. I bought ___의 목적어 자리를 that이 대신합니다.",
    "d52j-w16": "who runs fast가 boy를 설명합니다. who가 달리는 동작의 주어이므로 runs가 3인칭 단수형이 됩니다.",
    "d52j-w17": "that I met yesterday가 student를 꾸미고, The student was kind가 중심 문장입니다.",
    "d52j-w18": "who helps others가 girl을 설명합니다. who가 관계절의 주어이고 others가 helps의 목적어입니다.",
    "d52j-w19": "that I know가 book을 꾸밉니다. I know ___에서 book이 목적어이므로 관계대명사가 그 자리를 연결합니다.",
    "d52j-w20": "that is running이 dog를 설명합니다. that이 관계절의 주어이고 is running이 진행 중인 동작을 나타냅니다.",
    "d52j-w21": "that she bought가 book을 설명합니다. she가 주어이고 book은 bought의 목적어 자리와 연결됩니다.",
    "d52j-w22": "who studies regularly가 어떤 학생인지 설명하고, 관계절의 주어 who에 맞춰 studies를 씁니다.",
    "d52j-w23": "that I wrote가 book을 꾸미고, The book is famous가 중심 문장입니다. book은 wrote의 목적어입니다.",
    "d52j-w24": "that sings well이 dog를 설명합니다. that이 관계절의 주어이므로 sings가 뒤에 옵니다.",
    "d52j-w25": "that I met가 student를 꾸밉니다. I met ___에서 student가 목적어이므로 관계대명사가 그 자리를 대신합니다.",
    "d52j-w26": "who help others가 어떤 학생들인지 범위를 정합니다. students가 복수이므로 관계절 동사는 help를 씁니다.",
    "d52j-w27": "that I bought yesterday가 dog를 설명합니다. I bought ___에서 dog가 목적어 역할을 합니다.",
    "d52j-w28": "who is running이 girl을 꾸밉니다. who가 관계절의 주어이고 is running이 진행 중인 동작을 나타냅니다.",
    "d52j-w29": "that she met가 boy를 설명합니다. she가 주어이고 boy는 met의 목적어 자리와 연결됩니다.",
    "d52j-w30": "that I know가 girl을 꾸밉니다. I know ___에서 girl이 목적어이므로 that이 그 자리를 연결합니다.",
    "d52k-w1": "girl은 사람 선행사이므로 주격 관계대명사 who를 쓸 수 있습니다. who sings well이 girl을 설명합니다.",
    "d52k-w2": "who helped me가 student를 설명합니다. who가 관계절의 주어이고 me는 helped의 목적어입니다.",
    "d52k-w3": "book은 사물 선행사이므로 which를 쓸 수 있습니다. which is on the desk가 책의 위치를 설명합니다.",
    "d52k-w4": "which has a large screen이 phone을 설명합니다. which가 관계절의 주어이고 a large screen은 has의 목적어입니다.",
    "d52k-w5": "사람 선행사 boy를 설명하는 주격 관계절이므로 who 또는 that을 쓸 수 있습니다. that이 is running의 주어입니다.",
    "d52k-w6": "사물 선행사 book을 설명하는 주격 관계절이므로 that 또는 which를 쓸 수 있습니다.",
    "d52k-w7": "which I bought가 book을 설명합니다. I bought ___에서 빈자리가 목적어이므로 which가 book과 연결됩니다.",
    "d52k-w8": "that we watched가 movie를 설명합니다. we가 주어이고 movie는 watched의 목적어 자리와 연결됩니다.",
    "d52k-w9": "doctor는 사람 선행사이고, who treated me가 그 의사를 설명합니다. who가 treated의 주어입니다.",
    "d52k-w10": "The teacher is very popular가 중심 문장이고, who teaches science가 teacher를 설명합니다.",
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_conj_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52i-")
    },
    "lib/features/english_grammar/data/grammar_practice_relative1_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52j-")
    },
    "lib/features/english_grammar/data/grammar_practice_relative2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52k-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52I.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52J.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52K.docx",
]


def replace_explanation(text: str, item_id: str, explanation: str) -> tuple[str, int]:
    pattern = rf"(g(?:Compose|RelPerson|RelThing)\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
    replacement = rf"\g<1>'{explanation}'"
    return re.subn(pattern, replacement, text, count=1, flags=re.DOTALL)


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
