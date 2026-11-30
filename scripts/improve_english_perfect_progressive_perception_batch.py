import re
from pathlib import Path

from docx import Document


UPDATES = {
    "b11d-c21": "오늘 밤 숙제를 끝내는 미래 행동 자체를 말하므로 단순미래 will finish를 씁니다.",
    "b11d-c22": "열 시라는 미래 기준점까지 숙제를 끝낸 상태가 될 것이므로 미래완료 will have finished를 씁니다.",
    "b11d-c23": "그때까지 파리를 두 번 방문한 경험이 누적되므로 will have visited를 씁니다.",
    "b11d-c24": "금요일까지 끝내겠다는 미래 행동을 말하므로 will finish를 씁니다. 금요일 시점에 이미 완료된 상태를 강조하면 미래완료가 됩니다.",
    "b11d-c25": "금요일이라는 미래 기준점에 보고서가 이미 끝난 상태를 말하므로 will have finished를 씁니다.",
    "b11d-c26": "우리가 도착할 미래 기준점까지 영화가 시작된 상태가 될 것이므로 will have started를 씁니다.",
    "b11d-c27": "내년이라는 기준점까지 이곳에 산 기간이 5년이 되므로 will have lived를 씁니다.",
    "b11d-c28": "다음 주까지 책 읽기를 끝낸 상태가 될 것이므로 will have read를 씁니다.",
    "b11d-c29": "내일 보고서를 끝내는 행동을 말하므로 단순미래 will finish를 씁니다.",
    "b11d-c30": "네가 도착할 미래 기준점까지 저녁을 먹은 상태가 될 것이므로 will have eaten을 씁니다.",
    "d57-w1": "for two hours가 지금까지 이어진 기간을 나타내므로 현재완료진행형 have been studying을 씁니다. 공부 과정에 초점을 둡니다.",
    "d57-w2": "since this morning이 시작점부터 현재까지 이어진 기간을 나타내므로 has been raining을 씁니다.",
    "d57-w3": "lately와 현재까지 이어진 상태가 함께 제시되므로 has not been sleeping을 씁니다.",
    "d57-w4": "Joon이 도착한 과거 기준점까지 한 시간 동안 기다림이 이어졌으므로 had been waiting을 씁니다.",
    "d57-w5": "과거의 피곤함이 나타난 시점까지 달리기가 계속된 과정이 원인이므로 had been running을 씁니다.",
    "d57-w6": "다음 달이라는 미래 기준점까지 5년 동안 거주하는 과정이 이어지므로 will have been living을 씁니다.",
    "d57-w7": "정오라는 미래 기준점까지 네 시간 동안 일하는 과정이 이어지므로 will have been working을 씁니다.",
    "d57-w8": "for three hours가 기간을 나타내고 현재까지 공부가 이어지므로 have been studying을 씁니다.",
    "d57-w9": "과거의 특정 시점까지 눈이 내리는 과정이 계속되었으므로 had been snowing을 씁니다.",
    "d57-w10": "현재까지 이어진 읽기 과정과 기간을 나타내므로 have been reading을 씁니다.",
    "d57-w11": "미래 기준점까지 기다림이 계속될 것이므로 will have been waiting을 씁니다.",
    "d57-w12": "현재까지 이어진 비의 과정을 말하므로 has been raining을 씁니다.",
    "d57-w13": "과거 기준점까지 두 시간 동안 일한 과정이 이어졌으므로 had been working을 씁니다.",
    "d57-w14": "다음 달까지 이곳에서 산 기간과 이어지는 거주 과정을 함께 나타내므로 will have been living을 씁니다.",
    "d57-w15": "최근까지 이어진 운동 과정의 결과로 피곤한 상태가 되었으므로 has been exercising을 씁니다.",
    "d57-w16": "현재까지 계속된 기다림의 기간을 묻는 질문이므로 have you been waiting을 씁니다.",
    "d57-w17": "그가 도착한 과거 시점까지 기다림이 계속되었고, 그 결과 모두가 피곤해졌으므로 had been waiting을 씁니다.",
    "d57-w18": "that he has been writing for years가 책을 수식하며, 오랫동안 이어진 집필 과정을 나타냅니다.",
    "d57-w19": "밤새 공부한 과정이 먼저 이어진 뒤 현재 쉬는 장면이 보이므로 had been studying을 씁니다.",
    "d57-w20": "밤새 계속 일한 과거의 과정을 반대로 가정하고 결과는 현재의 피곤함이므로 had not been working을 씁니다.",
    "d57-w21": "lately가 최근부터 현재까지 이어진 일을 나타내므로 has been working을 씁니다.",
    "d57-w22": "since noon이 기다림의 시작점을 나타내고 현재까지 이어지므로 have been waiting을 씁니다.",
    "d57-w23": "How long이 현재까지 이어진 학습 기간을 묻기 때문에 have you been learning을 씁니다.",
    "d57-w24": "all morning이 아침부터 현재까지 이어진 읽기 과정을 나타내므로 have been reading을 씁니다.",
    "d57-w25": "for ten years가 기간을 나타내며 거주 과정이 현재까지 이어져 have been living을 씁니다.",
    "d57-w26": "own은 소유라는 상태를 나타내므로 진행형이 아닌 현재완료 has owned를 씁니다.",
    "d57-w27": "belong to는 소속 상태를 나타내므로 진행형이 아닌 현재완료 has belonged to를 씁니다.",
    "d57-w28": "버스가 온 과거 기준점까지 한 시간 동안 기다림이 이어졌으므로 had been waiting을 씁니다.",
    "d57-w29": "내년이라는 미래 기준점까지 20년 동안 가르치는 과정이 이어지므로 will have been teaching을 씁니다.",
    "d57-w30": "has been to Japan twice는 일본에 간 경험 횟수를 나타내는 현재완료이며, 완료진행형이 아닙니다.",
    "d49-w1": "him은 뛰는 동작의 주체인 목적어이고, saw가 과거시제를 담당합니다. run은 동작 전체를 본 의미의 원형 목적격보어입니다.",
    "d49-w2": "him이 뛰는 주체이고 running은 그 동작이 진행 중인 장면을 나타내는 목적격보어입니다.",
    "d49-w3": "her가 노래하는 동작의 주체이며 heard가 시제를 담당하므로 sing은 원형 목적격보어입니다.",
    "d49-w4": "her가 노래하는 주체이고 singing은 노래가 진행 중인 장면을 보여 주는 목적격보어입니다.",
    "d49-w5": "the children이 노는 주체이고 watched가 시제를 담당하므로 play는 원형 목적격보어입니다.",
    "d49-w6": "the children이 노는 주체이며 playing은 지켜본 순간에 놀이가 진행 중이었음을 나타냅니다.",
    "d49-w7": "the ground가 흔들리는 주체이고 felt가 시제를 담당하므로 shake는 원형 목적격보어입니다.",
    "d49-w8": "him이 문을 여는 주체이고 the door는 open의 목적어입니다. saw가 과거를 담당하므로 open은 원형입니다.",
    "d49-w9": "him이 문을 여는 주체이고 opening은 문을 여는 동작이 진행 중인 장면을 나타냅니다.",
    "d49-w10": "her가 sing의 주체이고 the song은 sing의 목적어, beautifully는 노래하는 방식을 설명합니다. heard가 시제를 담당합니다.",
}


CODE_FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_tense_bank.dart"): [k for k in UPDATES if k.startswith("b11d-")],
    Path("lib/features/english_grammar/data/grammar_practice_perf_prog_bank.dart"): [k for k in UPDATES if k.startswith("d57-")],
    Path("lib/features/english_grammar/data/grammar_practice_perception_bank.dart"): [k for k in UPDATES if k.startswith("d49-")],
}


for path, ids in CODE_FILES.items():
    text = path.read_text(encoding="utf-8")
    for item_id in ids:
        explanation = UPDATES[item_id]
        pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^']*)'"
        text, count = re.subn(pattern, rf"\g<1>'{explanation}'", text, count=1, flags=re.DOTALL)
        if count != 1:
            raise SystemExit(f"could not update {item_id} in {path}: {count}")
    path.write_text(text, encoding="utf-8", newline="\n")


DOC_FILES = [
    Path("docs/english_grammar/applied_manuscripts/E-GR-B-11D.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-57.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49B.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49C.docx"),
]


def paragraphs(document):
    yield from document.paragraphs
    for table in document.tables:
        for row in table.rows:
            for cell in row.cells:
                yield from cell.paragraphs


for path in DOC_FILES:
    document = Document(path)
    changed = 0
    for paragraph in paragraphs(document):
        # Preserve document structure; only replace exact short explanations when present.
        new_text = paragraph.text
        for item_id, explanation in UPDATES.items():
            if item_id in new_text:
                new_text = re.sub(r"\s*→.*$", "", new_text)
                new_text = new_text.replace(item_id, f"{item_id}: {explanation}")
        if new_text != paragraph.text:
            paragraph.text = new_text
            changed += 1
    document.save(path)
    print(f"{path.name}: {changed} paragraphs changed")

print(f"updated {len(UPDATES)} sentence explanations")
