import re
from pathlib import Path

from docx import Document


CODE = Path("lib/features/english_grammar/data/grammar_practice_tense_bank.dart")

UPDATES = {
    "b11c-c1": "집에 도착한 과거 기준점보다 먼저 떠난 일이므로 had already left를 씁니다.",
    "b11c-c2": "우리가 도착한 시점보다 영화가 먼저 시작했으므로 had started를 씁니다.",
    "b11c-c3": "선생님이 들어온 과거 시점보다 시험을 끝낸 일이 먼저이므로 had finished를 씁니다.",
    "b11c-c4": "피곤했던 과거 상태의 원인이 그보다 앞서 잠을 적게 잔 일이므로 had slept를 씁니다.",
    "b11c-c5": "그녀가 역에 도착했을 때를 기준으로 기차가 먼저 떠났으므로 had left를 씁니다.",
    "b11c-c6": "전화한 과거 시점보다 잠든 일이 먼저 일어났으므로 had fallen asleep를 씁니다.",
    "b11c-c7": "어제 아홉 시의 한 과거 사건을 말하므로 단순과거 arrived를 씁니다. 더 앞선 기준점이 없습니다.",
    "b11c-c8": "after가 두 사건의 순서를 이미 보여 주므로 단순과거 finished와 went가 자연스럽습니다. 과거완료도 순서를 강조할 때는 가능하지만 필수는 아닙니다.",
    "b11c-c9": "내가 집에 온 과거 기준점보다 가족이 저녁을 먹은 일이 먼저이므로 had already eaten을 씁니다.",
    "b11c-c10": "긴장한 과거 시점보다 비행기를 타 본 경험이 앞서 없었으므로 had never flown을 씁니다.",
    "b11c-c11": "역에 도착한 시점보다 기차가 먼저 떠났으므로 had already left를 씁니다.",
    "b11c-c12": "내가 도착했을 때를 기준으로 Tom이 먼저 떠난 상태였으므로 had left를 씁니다.",
    "b11c-c13": "도착과 떠남이 이어진 한 장면으로 제시되어 두 동작을 단순과거 arrived와 left로 표현합니다.",
    "b11c-c14": "우리가 도착한 시점보다 영화가 먼저 시작했으므로 had started를 씁니다. By the time이 기준점을 분명히 합니다.",
    "b11c-c15": "아홉 시에 일어난 하나의 과거 사건을 말하므로 단순과거 arrived를 씁니다.",
    "b11c-c16": "기차가 8시 50분에 떠난 한 과거 사건이며 비교할 기준점이 없으므로 단순과거 left를 씁니다.",
    "b11c-c17": "전화한 시점보다 그녀가 먼저 떠난 상태였으므로 had already left를 씁니다.",
    "b11c-c18": "선생님이 들어온 시점보다 학생들이 시험을 먼저 끝냈으므로 had finished를 씁니다.",
    "b11c-c19": "after가 저녁 식사와 산책의 순서를 밝혀 주므로 단순과거 finished와 went를 사용합니다.",
    "b11c-c20": "before가 잠자리에 들기 전 문을 확인했다는 순서를 밝혀 주므로 단순과거 checked를 씁니다.",
    "b11c-c21": "엄마가 온 과거 기준점보다 숙제를 끝낸 일이 먼저이므로 had finished를 씁니다.",
    "b11c-c22": "회의가 시작된 시점보다 일을 끝낸 일이 먼저이므로 had finished를 씁니다.",
    "b11c-c23": "그녀가 교실에 들어온 시점에 수업은 이미 시작된 상태였으므로 had started를 씁니다.",
    "b11c-c24": "내가 집에 도착했을 때를 기준으로 남동생이 저녁을 먼저 먹었으므로 had already eaten을 씁니다.",
    "b11c-c25": "after절이 순서를 보여 주지만, 먼저 끝난 일을 강조하려고 had finished를 사용한 문장입니다. 단순과거 finished도 가능합니다.",
    "b11c-c26": "피곤했던 과거 상태보다 세 시간밖에 자지 못한 일이 앞서 있었으므로 had slept를 씁니다.",
    "b11c-c27": "긴장한 시점보다 비행기를 타 본 적이 없었던 경험이 앞서므로 had never flown을 씁니다.",
    "b11c-c28": "우리가 도착한 과거 기준점보다 영화가 먼저 시작했으므로 had started를 씁니다.",
    "b11c-c29": "어제 아홉 시에 일어난 한 과거 사건이므로 단순과거 arrived를 씁니다.",
    "b11c-c30": "전화한 시점보다 그녀가 먼저 잠들었으므로 had fallen asleep를 씁니다.",
    "b11d-c1": "열 시라는 미래 기준점까지 숙제를 끝낸 상태가 될 것이므로 미래완료 will have finished를 씁니다.",
    "b11d-c2": "다음 주라는 미래 시점까지 책 읽기를 끝낼 것이므로 will have read를 씁니다.",
    "b11d-c3": "우리가 도착할 미래 기준점까지 영화가 이미 시작된 상태일 것이므로 will have started를 씁니다.",
    "b11d-c4": "내년이라는 미래 기준점까지 이곳에 산 기간이 5년이 되므로 will have lived를 씁니다.",
    "b11d-c5": "내일 보고서를 끝내는 미래 행동 자체를 말하므로 단순미래 will finish를 씁니다.",
    "b11d-c6": "내일 저녁이라는 기준점까지 보고서를 완료해 둔 상태를 말하므로 will have finished를 씁니다.",
    "b11d-c7": "열 시에 도착하는 행동의 시점을 말하므로 단순미래 will arrive를 씁니다. 열 시까지 이미 도착한 상태라면 by ten과 미래완료를 씁니다.",
    "b11d-c8": "열 시라는 미래 기준점까지 도착이 끝난 상태를 말하므로 will have arrived를 씁니다.",
    "b11d-c9": "네가 집에 도착할 미래 기준점까지 저녁을 이미 먹은 상태가 될 것이므로 will have eaten을 씁니다.",
    "b11d-c10": "다음 달까지 Tom을 안 기간이 10년이 되므로 will have known을 씁니다. know는 상태동사입니다.",
    "b11d-c11": "다음 주 금요일이라는 기한까지 프로젝트가 완료된 상태가 될 것이므로 will have finished를 씁니다.",
    "b11d-c12": "열 시까지 도착을 마친 상태를 말하므로 will have arrived를 씁니다.",
    "b11d-c13": "정오라는 미래 기준점까지 보고서가 완료된 상태가 될 것이므로 will have finished를 씁니다.",
    "b11d-c14": "내년까지 방문 경험이 열 나라로 누적되므로 will have visited를 씁니다.",
    "b11d-c15": "다음 달까지 이곳에 산 기간이 10년이 되므로 will have lived를 씁니다.",
    "b11d-c16": "여섯 시라는 미래 기준점까지 일을 끝내 놓은 상태를 말하므로 will have finished를 씁니다.",
    "b11d-c17": "열 시까지 끝낼 미래 행동을 말할 뿐 완료된 상태를 기준으로 삼지 않으므로 will finish가 자연스럽습니다.",
    "b11d-c18": "열 시라는 기준점에 이미 일이 끝난 상태를 말하므로 will have finished를 씁니다.",
    "b11d-c19": "네가 도착할 때까지 저녁을 끝낸 상태가 될 것이므로 will have finished를 씁니다.",
    "b11d-c20": "열 시에 도착하는 행동을 말하므로 단순미래 will arrive를 씁니다. 열 시까지 도착 완료를 강조하면 will have arrived입니다.",
}

text = CODE.read_text(encoding="utf-8")
for item_id, explanation in UPDATES.items():
    pattern = rf"(gCompose\('{re.escape(item_id)}'.*?\], )'[^']*'(, distractors.*)"
    text, count = re.subn(pattern, rf"\g<1>'{explanation}'\g<2>", text, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit(f"could not update {item_id}: {count}")
CODE.write_text(text, encoding="utf-8", newline="\n")


DOC_FILES = [
    Path("docs/english_grammar/applied_manuscripts/E-GR-B-11C.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-B-11D.docx"),
    Path("docs/english_grammar/tense_track/B11_시제종합_내용.docx"),
    Path("docs/english_grammar/tense_track/B11_시제종합_연습_유형별.docx"),
]

DOC_REPLACEMENTS = {
    "도착 기준점보다 먼저 떠남 → had already left.": UPDATES["b11c-c1"],
    "도착 전에 영화가 시작 → had started.": UPDATES["b11c-c2"],
    "들어온 시점보다 먼저 끝남 → had finished.": UPDATES["b11c-c3"],
    "피곤함의 원인인 앞선 일 → had slept.": UPDATES["b11c-c4"],
    "도착 전에 기차가 떠남 → had left.": UPDATES["b11c-c5"],
    "전화 전에 이미 잠듦 → had fallen asleep.": UPDATES["b11c-c6"],
    "과거 사건 하나 → arrived.": UPDATES["b11c-c7"],
    "after가 순서를 이미 보여 줌 → finished도 자연스러움.": UPDATES["b11c-c8"],
    "도착 전에 이미 먹음 → had already eaten.": UPDATES["b11c-c9"],
    "긴장 이전의 경험 없음 → had never flown.": UPDATES["b11c-c10"],
    "had left → arrived 순서.": UPDATES["b11c-c11"],
    "도착 전에 떠남 → had left.": UPDATES["b11c-c12"],
    "도착과 이어져 떠남 → left.": UPDATES["b11c-c13"],
    "도착 기준점보다 먼저 시작 → had started.": UPDATES["b11c-c14"],
    "기준점 없는 과거 사건 → arrived.": UPDATES["b11c-c15"],
    "혼자 놓고 보면 단순과거 → left.": UPDATES["b11c-c16"],
    "전화 전에 이미 떠남 → had already left.": UPDATES["b11c-c17"],
    "들어온 시점보다 먼저 끝남 → had finished.": UPDATES["b11c-c18"],
    "after가 순서를 분명히 보여 줌 → finished.": UPDATES["b11c-c19"],
    "before가 순서를 보여 줌 → checked.": UPDATES["b11c-c20"],
    "엄마가 온 시점보다 먼저 끝남 → had finished.": UPDATES["b11c-c21"],
    "회의 시작보다 먼저 끝남 → had finished.": UPDATES["b11c-c22"],
    "들어온 시점에 이미 시작 → had started.": UPDATES["b11c-c23"],
    "도착 전에 이미 먹음 → had already eaten.": UPDATES["b11c-c24"],
    "먼저 끝난 일을 더 분명히 → had finished도 가능.": UPDATES["b11c-c25"],
    "피곤함보다 앞선 원인 → had slept.": UPDATES["b11c-c26"],
    "긴장 이전의 경험 없음 → had never flown.": UPDATES["b11c-c27"],
    "도착 기준점보다 먼저 → had started.": UPDATES["b11c-c28"],
    "어제 사건 하나 → arrived.": UPDATES["b11c-c29"],
    "전화 전에 이미 잠듦 → had fallen asleep.": UPDATES["b11c-c30"],
    "열 시라는 미래 기준점까지 끝내 놓음 → will have finished.": UPDATES["b11d-c1"],
    "다음 주까지 읽어 놓음 → will have read.": UPDATES["b11d-c2"],
    "도착 기준점까지 이미 시작 → will have started.": UPDATES["b11d-c3"],
    "내년 기준점까지 이어진 기간 → will have lived.": UPDATES["b11d-c4"],
    "내일 일어날 미래 행동 → will finish.": UPDATES["b11d-c5"],
    "내일 저녁 기준점까지 완료 → will have finished.": UPDATES["b11d-c6"],
    "열 시가 도착 시점 → will arrive.": UPDATES["b11d-c7"],
    "열 시 기준점까지 이미 도착 → will have arrived.": UPDATES["b11d-c8"],
    "도착 기준점까지 이미 먹음 → will have eaten.": UPDATES["b11d-c9"],
    "다음 달 기준점까지 이어진 기간 → will have known.": UPDATES["b11d-c10"],
    "금요일 기준점까지 완료 → will have finished.": UPDATES["b11d-c11"],
    "열 시까지 이미 도착 → will have arrived.": UPDATES["b11d-c12"],
    "정오 기준점까지 완료 → will have finished.": UPDATES["b11d-c13"],
    "내년까지 경험 누적 → will have visited.": UPDATES["b11d-c14"],
    "다음 달까지 이어진 기간 → will have lived.": UPDATES["b11d-c15"],
    "여섯 시 기준점까지 완료 → will have finished.": UPDATES["b11d-c16"],
    "by는 힌트일 뿐 단순미래도 가능 → will finish.": UPDATES["b11d-c17"],
    "열 시 기준점에서 이미 완료 → will have finished.": UPDATES["b11d-c18"],
    "도착 전까지 저녁 완료 → will have finished.": UPDATES["b11d-c19"],
    "언제 도착할까 → will arrive.": UPDATES["b11d-c20"],
}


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
        new_text = paragraph.text
        for old, new in DOC_REPLACEMENTS.items():
            new_text = new_text.replace(old, new)
        if new_text != paragraph.text:
            paragraph.text = new_text
            changed += 1
    document.save(path)
    print(f"{path.name}: {changed} paragraphs changed")

print(f"updated {len(UPDATES)} sentence explanations")
