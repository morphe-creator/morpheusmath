import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d53-w1": "had left가 이미 끝난 과거의 사실과 다른 조건을 나타내고, would have caught가 그 결과를 나타냅니다.",
        "d53-w2": "had studied는 과거에 실제로 충분히 공부하지 않았다는 가정이고, would have passed가 결과입니다.",
        "d53-w3": "had known이 과거의 조건이고, could have called가 그때 전화할 수 있었던 가능·기회를 나타냅니다.",
        "d53-w4": "had left가 과거의 조건이고, might have avoided가 교통 체증을 피했을지도 모른다는 가능성을 나타냅니다.",
        "d53-w5": "had known about the meeting이 과거의 조건이고, would have attended가 참석했을 결과입니다.",
        "d53-w6": "had not stayed up과 would not have been이 각각 과거의 조건과 결과를 부정합니다.",
        "d53-w7": "had not forgotten her key가 과거의 조건이고, could have entered가 집에 들어갈 수 있었던 가능·기회입니다.",
        "d53-w8": "첫 had는 과거완료를 만드는 조동사이고, 두 번째 had는 have의 과거분사입니다. would have helped가 결과입니다.",
        "d53-w9": "had checked가 과거의 조건이고, would not have gotten lost가 길을 잃지 않았을 결과입니다.",
        "d53-w10": "had listened가 과거의 조건이고, might have avoided가 문제를 피했을지도 모른다는 가능성입니다.",
        "d53-w11": "had bought와 would have read가 과거의 조건과 결과이고, that you recommended가 book을 설명합니다.",
        "d53-w12": "had remembered where I put the box가 과거의 조건입니다. where절은 상자를 둔 장소를 나타내고, would have found가 결과입니다.",
        "d53-w13": "had left가 과거의 조건이고, could have avoided가 가장 붐비는 시간을 피할 수 있었던 가능성을 나타냅니다.",
        "d53-w14": "had listened와 would have understood가 과거의 조건과 결과이고, made us solve는 사역동사 구조입니다.",
        "d53-w15": "had seen her singing은 지각동사 see 뒤에 목적어 her와 현재분사 singing을 둔 구조이며, might have remembered가 결과입니다.",
        "d53-w16": "had woken up이 과거의 조건이고, would not have needed가 버스를 잡으러 뛸 필요가 없었을 결과입니다. to catch the bus는 목적입니다.",
        "d53-w17": "조건은 had started로 과거를 가리키고, 결과는 might be로 현재 상태를 가리키는 혼합 가정법입니다.",
        "d53-w18": "had slept가 과거의 조건이고, would not be so tired now가 현재의 결과입니다.",
        "d53-w19": "were more careful이 현재 성향에 대한 가정이고, would not have sent가 그 성향과 연결된 과거 결과입니다.",
        "d53-w20": "had not gotten lost가 과거의 조건이고, would have arrived가 해가 지기 전 도착했을 결과입니다.",
        "d53-w21": "had taken a taxi가 과거의 조건이고, would have arrived on time이 그 결과입니다.",
        "d53-w22": "had brought an umbrella가 과거의 조건이고, would not have gotten wet가 젖지 않았을 결과입니다.",
        "d53-w23": "had practiced가 과거의 조건이고, could have played better가 더 잘 연주할 수 있었던 가능·능력입니다.",
        "d53-w24": "had asked me가 과거의 조건이고, would have helped가 그 부탁에 응했을 결과입니다.",
        "d53-w25": "had not missed the bus가 부정 조건이고, would have arrived earlier가 그 결과입니다.",
        "d53-w26": "had been better가 과거의 날씨 상태에 대한 조건이고, could have gone hiking이 가능한 결과입니다.",
        "d53-w27": "had been here가 과거의 존재 상태에 대한 조건이고, could have helped가 가능한 결과입니다.",
        "d53-w28": "had known the answer가 과거의 조건이고, would have told가 답을 말했을 결과입니다.",
        "d53-w29": "had reserved a table가 과거의 조건이고, would not have waited so long이 오래 기다리지 않았을 결과입니다.",
        "d53-w30": "had saved more money가 과거의 조건이고, could have bought가 노트북을 살 수 있었던 가능·기회를 나타냅니다.",
    },
    **{
        "d53b-w1": "knew는 현재 답을 모르는 현실과 다른 바람을 나타냅니다. wish 뒤의 과거형은 현재의 아쉬움에 쓰입니다.",
        "d53b-w2": "had studied는 이미 지나간 공부를 실제와 다르게 바라는 표현입니다. wish 뒤의 과거완료가 과거의 아쉬움을 나타냅니다.",
        "d53b-w3": "would stop은 비가 앞으로 그치기를 바라는 변화나 의지를 나타냅니다. 현재 사실과 다른 상태를 말하는 could와 구별됩니다.",
        "d53b-w4": "could swim은 현재 수영 능력이 지금보다 나아지기를 바라는 표현입니다.",
        "d53b-w5": "as if he knew everything은 Joon이 실제로 모든 것을 아는 것은 아니라는 거리감을 나타냅니다.",
        "d53b-w6": "as if it is going to rain은 비가 올 가능성을 현실적인 판단으로 표현합니다.",
        "d53b-w7": "without your help는 현재의 숨은 조건이며, If I did not have your help로 바꾸어 생각할 수 있습니다.",
        "d53b-w8": "without your help가 과거의 숨은 조건이고, could not have finished가 그때 일을 끝내지 못했을 결과입니다.",
        "d53b-w9": "otherwise 뒤에는 택시를 타지 않았더라면이라는 숨은 조건이 있고, would have been late가 과거 결과입니다.",
        "d53b-w10": "Had I known은 If I had known을 도치한 형태입니다. 의문문이 아니라 과거완료 조건문입니다.",
        "d53b-w11": "had는 현재 그 책을 가지고 있기를 바라는 과거형이고, that you recommended가 book을 설명합니다.",
        "d53b-w12": "could speak가 현재 영어 능력이 더 좋아지기를 바라는 표현이고, better than I do now가 현재와의 비교를 나타냅니다.",
        "d53b-w13": "had understood는 이미 지나간 이해에 대한 아쉬움이고, that the teacher made us solve가 problem을 설명합니다.",
        "d53b-w14": "had seen이 실제로 보지 않은 과거의 일을 본 것처럼 가정하고, singing은 지각동사 뒤에서 him의 동작을 나타냅니다.",
        "d53b-w15": "without a quieter place to study는 현재의 숨은 조건이고, to study는 장소의 용도를 나타냅니다.",
        "d53b-w16": "without the help that you gave me가 과거의 숨은 조건이고, could not have solved가 그 결과입니다. that절은 help를 설명합니다.",
        "d53b-w17": "otherwise 뒤에는 지도를 확인하지 않았더라면이라는 조건이 숨어 있고, might have gotten lost가 가능성 있는 과거 결과입니다.",
        "d53b-w18": "Had I seen은 If I had seen을 도치한 형태이고, that you sent가 message를 설명합니다.",
        "d53b-w19": "Were I more confident는 If I were more confident를 도치한 형태입니다. would speak more slowly가 가정한 결과입니다.",
        "d53b-w20": "Should you need는 If you should need와 같은 격식 있는 미래 조건입니다. where you can study가 place를 설명합니다.",
        "d53b-w21": "had는 현재 시간이 더 있기를 바라는 과거형입니다. 실제 현재와 다른 바람을 나타냅니다.",
        "d53b-w22": "were는 Mina가 현재 여기에 없는 현실과 다른 상태를 바라는 표현입니다.",
        "d53b-w23": "had called는 이미 지나간 전화를 실제와 다르게 바라는 과거완료입니다.",
        "d53b-w24": "had not sent는 이미 메시지를 보낸 과거를 부정적으로 되돌아보는 wish 표현입니다.",
        "d53b-w25": "would listen은 Joon의 앞으로의 행동이 달라지기를 바라는 표현입니다.",
        "d53b-w26": "if only I knew는 현재 무엇을 해야 할지 모르는 아쉬움을 강하게 나타냅니다. what to do는 knew의 내용입니다.",
        "d53b-w27": "if only I had listened는 지나간 조언을 듣지 않은 일을 아쉬워하는 과거완료 표현입니다.",
        "d53b-w28": "as though she were the leader는 Mina가 실제 리더가 아닐 수 있다는 현실과의 거리를 나타냅니다.",
        "d53b-w29": "otherwise 뒤에는 코트를 입지 않으면이라는 현실적인 조건이 숨어 있고, may get cold가 가능한 미래 결과입니다.",
        "d53b-w30": "Should Mina arrive는 If Mina should arrive와 같은 격식 있는 미래 조건이고, ask her to wait가 주절의 명령입니다.",
    },
    **{
        "d53c-w1": "if it rains tomorrow가 실제 가능한 미래 조건이고, will stay가 그 결과입니다.",
        "d53c-w2": "knew는 현재 답을 모르는 현실과 거리를 둔 가정이고, would tell이 결과입니다.",
        "d53c-w3": "had left와 would have caught가 지나간 과거의 조건과 그 결과를 나타냅니다.",
        "d53c-w4": "조건은 had gone으로 과거이고, 결과는 would not be로 현재 상태를 나타내는 혼합 가정법입니다.",
        "d53c-w5": "wish I knew는 현재 답을 모르는 현실과 다른 바람입니다.",
        "d53c-w6": "wish I had studied는 이미 지나간 공부를 더 했더라면 좋았겠다는 과거의 아쉬움입니다.",
        "d53c-w7": "as if he knew everything은 실제로 모든 것을 아는 것은 아닐 수 있다는 거리감을 나타냅니다.",
        "d53c-w8": "without your help는 과거의 숨은 조건이고, could not have finished가 그 결과입니다.",
        "d53c-w9": "otherwise 뒤에는 택시를 타지 않았더라면이라는 조건이 숨어 있고, would have been late가 결과입니다.",
        "d53c-w10": "Had I known은 If I had known을 도치한 형태이며, 의문문이 아닙니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_conditional2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d53-")
    },
    "lib/features/english_grammar/data/grammar_practice_conditional3_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d53b-")
    },
    "lib/features/english_grammar/data/grammar_practice_conditional_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d53c-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-53.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-53B.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-53C.docx",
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
