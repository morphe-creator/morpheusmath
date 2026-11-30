import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d53c-w11": "had more time이 현재 시간이 부족하다는 가정이고, would read가 그 결과입니다. that you recommended가 book을 설명합니다.",
        "d53c-w12": "had left와 would have caught가 과거의 조건과 결과이고, that we were waiting for가 train을 설명합니다.",
        "d53c-w13": "had slept가 과거의 조건이고, could concentrate better than I can now가 현재 능력과 비교한 결과입니다.",
        "d53c-w14": "If I were you는 현실과 다른 상황을 가정해 조언하는 표현이고, quieter가 비교급입니다.",
        "d53c-w15": "wish I had understood는 이미 지나간 이해에 대한 아쉬움이고, that the teacher made us solve가 problem을 설명합니다.",
        "d53c-w16": "as if she had seen him singing은 실제로 보지 않은 과거의 일을 본 것처럼 가정하는 표현입니다.",
        "d53c-w17": "without a quieter place to study는 현재의 숨은 조건이고, to study는 장소의 용도를 나타냅니다.",
        "d53c-w18": "if we had not checked the map이 otherwise에 담긴 과거 조건을 직접 나타내고, might have gotten lost가 결과입니다.",
        "d53c-w19": "Had I seen은 If I had seen을 도치한 형태이고, that you sent가 message를 설명합니다.",
        "d53c-w20": "Should you need는 If you should need와 같은 격식 있는 미래 조건이고, where you can study가 place를 설명합니다.",
        "d53c-w21": "if Mina studies hard가 실제 가능한 조건이고, will pass가 예상되는 결과입니다.",
        "d53c-w22": "was at home yesterday는 실제 과거에 집에 있었는지를 나타내는 조건입니다. 가정법 과거의 were와 구별합니다.",
        "d53c-w23": "If I were you는 현실과 다른 상황을 가정하는 표현이고, would wait가 가정한 결과입니다.",
        "d53c-w24": "had known her number와 could have called가 과거의 조건과 전화할 수 있었던 결과를 나타냅니다.",
        "d53c-w25": "첫 had는 과거완료를 만드는 조동사이고 두 번째 had는 have의 과거분사입니다. would have helped가 결과입니다.",
        "d53c-w26": "without your help가 과거의 숨은 조건이고, could not have finished가 그 결과입니다.",
        "d53c-w27": "otherwise 뒤에는 지도를 확인하지 않았더라면이라는 조건이 숨어 있고, might have gotten lost가 가능성 있는 결과입니다.",
        "d53c-w28": "as though she were the leader는 실제 리더가 아닐 수 있다는 현실과의 거리를 나타냅니다.",
        "d53c-w29": "otherwise 뒤에는 코트를 입지 않으면이라는 현실적인 조건이 숨어 있고, may get cold가 가능한 결과입니다.",
        "d53c-w30": "Should Mina arrive는 If Mina should arrive와 같은 격식 있는 미래 조건이고, ask her to wait가 명령의 내용입니다.",
    },
    **{
        "d54-w1": "Here가 장소를 먼저 제시하고, comes 뒤에 실제 주어 the bus가 옵니다.",
        "d54-w2": "대명사 주어 he는 동사 앞에 두어 Here he comes라고 합니다. 명사 주어일 때와 어순이 다릅니다.",
        "d54-w3": "앞 문장의 현재형 일반동사 likes를 받아 So do I라고 합니다. do가 likes를 대신합니다.",
        "d54-w4": "앞 문장의 현재 부정 does not drink를 받아 Neither do I라고 합니다.",
        "d54-w5": "앞 문장의 조동사 can을 그대로 사용해 So can Joon이라고 합니다.",
        "d54-w6": "장소 On the hill을 먼저 제시하고, stood 뒤에 실제 주어 a small house를 둔 장소 도치입니다.",
        "d54-w7": "Beside the door가 장소를 먼저 보여 주고, stood 뒤에 새로 소개하는 주어 a man이 옵니다.",
        "d54-w8": "앞 문장의 be동사 was를 받아 So was Joon이라고 합니다.",
        "d54-w9": "앞 문장의 과거 일반동사 saw를 받아 So did Mina라고 합니다. did가 saw를 대신합니다.",
        "d54-w10": "Had I known은 If I had known을 도치한 가정법 표현이며, 의문문이 아닙니다.",
        "d54-w11": "On the table이 장소를 먼저 제시하고, lay 뒤에 the book이 옵니다. that Mina had bought가 book을 설명합니다.",
        "d54-w12": "앞 문장의 현재 일반동사 like를 받아 So does the student라고 합니다. student가 3인칭 단수이므로 does를 씁니다.",
        "d54-w13": "앞 문장의 can을 받아 So can the tallest student in the class라고 합니다. 최상급 표현 전체가 주어입니다.",
        "d54-w14": "Beside the door 뒤에 stood와 students가 오고, waiting for the teacher가 students를 설명합니다.",
        "d54-w15": "앞 문장의 could not을 받아 Neither could Joon이라고 합니다. 조동사 could가 주어 앞에 옵니다.",
        "d54-w16": "On the shelf가 장소를 먼저 제시하고 was 뒤에 the box가 옵니다. that I was looking for yesterday가 box를 설명합니다.",
        "d54-w17": "앞 문장의 want를 받아 So does Mina라고 합니다. Mina가 3인칭 단수이므로 does를 씁니다.",
        "d54-w18": "Beside the place where we first met가 장소를 먼저 제시하고 was 뒤에 a small cafe가 옵니다. where절은 place를 설명합니다.",
        "d54-w19": "앞 문장의 would를 받아 So would Mina라고 합니다. 가정한 결과를 나타내는 조동사를 그대로 반복합니다.",
        "d54-w20": "Had I known은 과거완료 조건의 도치이고, that you recommended가 book을 설명합니다. would have bought가 결과입니다.",
        "d54-w21": "There가 장소·존재를 먼저 제시하고, goes 뒤에 실제 주어 the train이 옵니다.",
        "d54-w22": "대명사 주어 she는 There she goes처럼 동사 앞에 둡니다.",
        "d54-w23": "앞 문장의 is를 받아 So am I라고 합니다. 주어가 I이므로 be동사 형태가 am으로 바뀝니다.",
        "d54-w24": "앞 문장의 cannot을 받아 Nor can Mina라고 합니다. 부정 의미를 이어 주며 can이 주어 앞에 옵니다.",
        "d54-w25": "앞 문장의 was not을 받아 Neither was Joon이라고 합니다.",
        "d54-w26": "앞 문장의 현재완료 has not finished를 받아 Neither have I라고 합니다. 주어 I에 맞춰 have를 씁니다.",
        "d54-w27": "앞 문장의 현재 일반동사 enjoy를 받아 So does Mina라고 합니다. does가 enjoy를 대신합니다.",
        "d54-w28": "Gone이 문장 앞으로 나와 지나간 상태를 먼저 제시하고, are 뒤에 the days가 옵니다. when절은 days를 설명합니다.",
        "d54-w29": "Were I you는 If I were you를 도치한 가정법 표현이고, would wait가 결과입니다.",
        "d54-w30": "Should you need는 If you should need와 같은 격식 있는 미래 조건입니다.",
    },
    **{
        "d54b-w1": "부정어 Never가 문두에 오면 현재완료 조동사 have가 주어 I 앞으로 옵니다.",
        "d54b-w2": "부정 의미의 Rarely가 문두에 오고, be동사 is가 주어 Mina 앞으로 도치됩니다.",
        "d54b-w3": "Little이 거의 예상하지 못했다는 부정 의미로 문두에 와서 과거 조동사 did가 주어 앞으로 옵니다.",
        "d54b-w4": "Only then이 문두에 오면 주절에서 did I understand처럼 부분도치가 일어납니다.",
        "d54b-w5": "Only after절 자체는 평서 어순이고, 그 뒤의 주절에서 did Joon ask처럼 도치합니다.",
        "d54b-w6": "Not until절 안은 평서 어순으로 두고, 주절에서 did I understand로 도치합니다.",
        "d54b-w7": "Not only가 문두에 오면 첫 절에서 did Mina solve로 도치하고, but she also explained가 이어집니다.",
        "d54b-w8": "No sooner와 than이 짝을 이루며, 첫 절은 No sooner had Joon arrived처럼 과거완료 도치가 됩니다.",
        "d54b-w9": "Hardly와 when이 짝을 이루며, 첫 절에서 had Mina closed처럼 조동사와 주어가 도치됩니다.",
        "d54b-w10": "Only Mina가 문장의 주어이므로 도치하지 않고 Only Mina knew라고 합니다.",
        "d54b-w11": "Never가 문두에 와서 have I read로 도치하고, as interesting as와 that you recommended가 book을 설명합니다.",
        "d54b-w12": "Only after절 뒤의 주절에서 did Mina understand로 도치하고, that she had made가 mistake를 설명합니다.",
        "d54b-w13": "Not until절 안은 평서 어순이고 주절에서 did I remember로 도치합니다. where we first met가 place를 설명합니다.",
        "d54b-w14": "Not only did Mina run으로 첫 절을 도치하고, but she also ran으로 두 번째 행동을 연결합니다.",
        "d54b-w15": "Hardly가 문두에 와서 did I recognize로 도치하고, waiting beside the door가 student를 설명합니다.",
        "d54b-w16": "No sooner had Mina arrived와 than이 짝을 이루고, that we were waiting for가 bus를 설명합니다.",
        "d54b-w17": "Only after절 뒤 주절에서 did Joon realize로 도치하고, that the problem was easier가 realize의 내용을 나타냅니다.",
        "d54b-w18": "Had I known은 If I had known의 도치이고, never는 주절의 have made를 부정합니다.",
        "d54b-w19": "Only Mina가 주어이므로 도치하지 않습니다. why I left는 knew의 목적어인 명사절입니다.",
        "d54b-w20": "Scarcely와 when이 짝을 이루며, Scarcely had Joon begun처럼 첫 절에서 도치합니다. standing by the window가 student를 설명합니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_conditional_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d53c-")
    },
    "lib/features/english_grammar/data/grammar_practice_inversion1_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d54-")
    },
    "lib/features/english_grammar/data/grammar_practice_inversion2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d54b-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-53C.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-54.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-54B.docx",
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
