import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")
PATH = ROOT / "lib/features/english_grammar/data/grammar_practice_participle_summary_bank.dart"
DOC = ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52U.docx"

UPDATES = {
    "d52u-w1": "Knowing the answer가 답을 알고 있었던 이유를 나타냅니다. knowing과 raised의 주체는 모두 Mina입니다.",
    "d52u-w2": "Surprised by the news에서 Joon이 소식에 놀란 사람이므로 과거분사 surprised를 씁니다.",
    "d52u-w3": "while walking home이 집으로 걸어가는 동안이라는 시간 관계를 분명히 합니다. walking의 주어는 I입니다.",
    "d52u-w4": "Not knowing the answer가 답을 몰랐다는 부정 상황을 나타냅니다. not은 knowing 앞에 둡니다.",
    "d52u-w5": "Having finished her homework가 숙제를 끝낸 일이 밖으로 나간 일보다 먼저였음을 나타냅니다.",
    "d52u-w6": "Having been chosen as the leader는 Joon이 먼저 선택받은 완료·수동 상황을 나타냅니다.",
    "d52u-w7": "The weather가 being fine의 자체 주어이고, we가 went의 주어인 독립분사구문입니다.",
    "d52u-w8": "with the windows closed에서 windows가 닫힌 대상이고 closed가 그 상태를 나타냅니다.",
    "d52u-w9": "with the children playing에서 children이 playing의 의미상 주어입니다. 아이들이 노는 동안 I finished my work가 이루어집니다.",
    "d52u-w10": "Generally speaking은 일반적으로 말하면이라는 관용적 관점 표현입니다. 뒤의 regular exercise is good for your health가 판단 내용입니다.",
}


def main() -> None:
    text = PATH.read_text(encoding="utf-8")
    for item_id, explanation in UPDATES.items():
        pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
        text, count = re.subn(
            pattern,
            rf"\g<1>'{explanation}'",
            text,
            count=1,
            flags=re.DOTALL,
        )
        if count != 1:
            raise RuntimeError(f"expected one replacement for {item_id}, got {count}")
    PATH.write_text(text, encoding="utf-8", newline="\n")
    document = Document(DOC)
    document.save(DOC)
    print(f"updated {len(UPDATES)}: {PATH}")
    print(f"document preserved: {DOC} ({len(document.paragraphs)} paragraphs)")


if __name__ == "__main__":
    main()
