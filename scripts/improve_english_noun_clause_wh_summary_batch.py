import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52h-w1": "where he lives 전체가 know의 목적어인 간접의문문입니다. 안쪽은 he + lives의 평서문 어순입니다.",
        "d52h-w2": "why she left가 wonder의 내용인 명사절입니다. 의문문처럼 did를 앞에 두지 않습니다.",
        "d52h-w3": "what은 want의 목적어 역할을 하며, what you want 전체가 tell me의 내용입니다.",
        "d52h-w4": "where Tom is가 know의 목적어인 간접의문문입니다. Tom이 주어이므로 be동사 is가 뒤에 옵니다.",
        "d52h-w5": "what he bought가 know의 목적어입니다. 직접의문문의 did는 사라지고 bought에 과거가 남습니다.",
        "d52h-w6": "who가 안쪽 절의 주어이므로 who came here의 어순이 그대로입니다. 불필요한 did를 쓰지 않습니다.",
        "d52h-w7": "whether he will come이 know의 목적어인 여부 명사절입니다.",
        "d52h-w8": "where I lived가 asked의 목적어인 간접의문문입니다. 직접 질문 어순이 아니라 I + lived 순서입니다.",
        "d52h-w9": "전체 문장은 질문이지만 where she lives는 평서문 어순의 명사절입니다.",
        "d52h-w10": "how he did it 전체가 know의 목적어입니다. how 뒤에는 he가 주어로 먼저 옵니다.",
        "d52h-w11": "when he arrived 전체가 know의 목적어인 시간 관련 명사절입니다.",
        "d52h-w12": "where she lives에서 does를 쓰지 않습니다. 간접의문문은 she + lives의 평서문 어순입니다.",
        "d52h-w13": "why she was angry가 know의 목적어입니다. be동사 was는 주어 she 뒤에 옵니다.",
        "d52h-w14": "who she is가 know의 목적어입니다. 간접의문문에서는 she + is 순서를 씁니다.",
        "d52h-w15": "when he arrived가 tell me의 내용인 명사절입니다. 의문문 어순인 did he arrive를 쓰지 않습니다.",
        "d52h-w16": "what she wants 전체가 know의 목적어이고, what은 wants의 목적어 역할을 합니다.",
        "d52h-w17": "if he will come이 know의 목적어인 명사절입니다. 여기서 if는 조건이 아니라 ‘~인지’를 뜻합니다.",
        "d52h-w18": "who가 called의 주어이므로 who called me 순서를 그대로 씁니다. do/does/did를 덧붙이지 않습니다.",
        "d52h-w19": "what he wants가 know의 목적어인 명사절입니다. 전체 문장은 질문이어도 안쪽은 평서문 어순입니다.",
        "d52h-w20": "where she lives 전체가 know의 목적어인 간접의문문입니다.",
        "d52h-w21": "how he did it이 wonder의 목적어인 명사절입니다. 안쪽 절의 어순은 he + did입니다.",
        "d52h-w22": "what I wanted가 asked의 목적어이고, 간접 전달에 맞춰 want가 wanted로 바뀝니다.",
        "d52h-w23": "why they left가 know의 목적어인 명사절입니다. why 뒤에 they가 주어로 옵니다.",
        "d52h-w24": "where he lives가 tell me의 내용인 간접의문문입니다. does를 쓰지 않고 he + lives로 씁니다.",
        "d52h-w25": "when they left 전체가 know의 목적어입니다. 의문문 어순인 did they leave를 쓰지 않습니다.",
        "d52h-w26": "how she did it 전체가 know의 목적어인 명사절입니다.",
        "d52h-w27": "where I lived가 asked의 목적어입니다. 간접 전달에서는 질문 어순이 아닌 I + lived 순서를 씁니다.",
        "d52h-w28": "what they bought가 know의 목적어입니다. did는 사라지고 bought가 과거를 나타냅니다.",
        "d52h-w29": "who she is가 know의 목적어입니다. 간접의문문에서는 who is she가 아니라 who she is입니다.",
        "d52h-w30": "why he left 전체가 know의 목적어인 명사절입니다.",
    },
    **{
        "d52i-w1": "but이 피곤했다는 절과 숙제를 끝냈다는 절을 대등하게 대비합니다.",
        "d52i-w2": "if it rains tomorrow가 미래 조건이지만 조건절에서는 현재형 rains를 쓰고, will stay가 결과를 나타냅니다.",
        "d52i-w3": "because I was sick가 집에 있었던 이유를 설명하는 이유절입니다.",
        "d52i-w4": "Although I was tired가 양보 배경이고 I studied가 예상 밖의 중심 내용입니다.",
        "d52i-w5": "so that everyone could understand가 천천히 말한 목적을 나타냅니다.",
        "d52i-w6": "that he is honest 전체가 know의 목적어인 명사절입니다.",
        "d52i-w7": "whether he will come 전체가 know의 목적어인 여부 명사절입니다.",
        "d52i-w8": "if it will rain tomorrow가 내일 비가 올지 여부를 나타내는 목적어 명사절입니다. 조건절이면 rains를 씁니다.",
        "d52i-w9": "where she lives가 know의 목적어인 간접의문문입니다. 안쪽은 평서문 어순입니다.",
        "d52i-w10": "because of 뒤에 the rain이라는 명사구가 와서 집에 있었던 이유를 나타냅니다.",
        "d52i-w11": "kind와 patient가 She의 상태를 설명하는 같은 주격보어 자리에서 and로 연결됩니다.",
        "d52i-w12": "so가 비가 왔다는 상황과 집에 있었다는 결과를 연결합니다.",
        "d52i-w13": "can이 stay와 come에 공통으로 적용되고 or가 두 동사구의 선택을 나타냅니다.",
        "d52i-w14": "when I arrive home이 미래의 시간절이므로 현재형 arrive를 쓰고, will call이 미래를 나타냅니다.",
        "d52i-w15": "so + 형용사 + that 구조로 피곤한 정도가 잠든 결과로 이어집니다.",
        "d52i-w16": "because it rained가 집에 있었던 이유를 설명하는 절입니다.",
        "d52i-w17": "Despite 뒤에 the rain이라는 명사구가 와서 비에도 불구하고라는 양보를 나타냅니다.",
        "d52i-w18": "during 뒤에 the class라는 명사구가 와서 수업이 진행된 시간을 나타냅니다.",
        "d52i-w19": "while he was studying이 기다린 시간과 공부한 시간이 겹쳤음을 나타냅니다.",
        "d52i-w20": "who가 came here의 주어이므로 who came here의 어순이 그대로입니다. who 뒤에 did를 쓰지 않습니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_noun_clause3_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52h-")
    },
    "lib/features/english_grammar/data/grammar_practice_conj_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52i-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52H.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52I.docx",
]


def replace_explanation(text: str, item_id: str, explanation: str) -> tuple[str, int]:
    pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)(?:'(?:[^'\\]|\\.)*'\s*)+(?=,\s*distractors:)"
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
