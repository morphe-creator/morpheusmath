import re
from pathlib import Path

from docx import Document


CODE = Path("lib/features/english_grammar/data/grammar_practice_tense_bank.dart")

UPDATES = {
    "b11-c11": "현재의 거주 사실을 말하므로 단순현재 live를 씁니다. 지금 이 순간의 행동이 아니라 지속되는 사실입니다.",
    "b11-c12": "usually가 반복 습관을 나타내므로 단순현재 walks를 씁니다. He에 맞춰 walk에 -s를 붙입니다.",
    "b11-c13": "now가 말하는 순간 진행 중인 장면을 가리키므로 현재진행형 is reading을 씁니다.",
    "b11-c14": "like는 선호라는 상태를 나타내므로 보통 진행형이 아닌 단순현재 like를 씁니다.",
    "b11-c15": "then은 과거의 특정 시점을 가리키므로 그때의 상태를 was tired로 나타냅니다.",
    "b11-c16": "when I was young이라는 과거 기간 안에서 매일 반복한 일이므로 과거형 played를 씁니다.",
    "b11-c17": "말하는 순간 도와주겠다고 결정하고 약속하는 상황이므로 will help를 씁니다.",
    "b11-c18": "this weekend에 하기로 미리 정한 계획이므로 be going to를 사용해 am going to visit라고 합니다.",
    "b11-c19": "구름이라는 현재의 근거를 보고 비를 예상하므로 is going to rain을 씁니다.",
    "b11-c20": "기차 출발이 바로 일어날 상황이므로 is about to leave를 씁니다. 단순한 먼 미래가 아닙니다.",
    "b11-c21": "열 시에 전화하겠다는 한 번의 미래 행동을 will call로 나타냅니다. 그 시각에 통화 중이라는 뜻은 아닙니다.",
    "b11-c22": "열 시라는 미래의 특정 시점에 일하는 중인 장면이므로 will be working을 씁니다.",
    "b11-c23": "내일 이 시각에 비행이 진행 중인 장면을 보여 주므로 will be flying을 씁니다.",
    "b11-c24": "내일 열 시라는 기준 시점에 차를 마시는 중이므로 will be drinking을 씁니다.",
    "b11-c25": "공식적으로 정해진 예정이므로 be to 구문인 are to meet를 씁니다.",
    "b11-c26": "매일 저녁 반복되는 습관이므로 단순현재 studies를 씁니다. She에 맞춰 -ies 형태가 됩니다.",
    "b11-c27": "현재 진행 중인 장면이므로 현재진행형 are waiting을 씁니다. They와 함께 be동사 are를 사용합니다.",
    "b11-c28": "in 2019가 끝난 과거 시점을 가리키므로 단순과거 moved를 씁니다.",
    "b11-c29": "내일 오후 3시에 버스가 다리를 건너는 과정의 중간을 나타내므로 will be crossing을 씁니다.",
    "b11-c30": "내일 알게 될 미래의 상태를 말하므로 will know를 씁니다. know는 상태동사라 진행형으로 쓰지 않습니다.",
    "b11b-c1": "정확한 시점 없이 지금까지의 경험을 말하므로 현재완료 have seen을 씁니다.",
    "b11b-c2": "숙제를 끝낸 일이 현재의 완료 상태와 연결되므로 현재완료 has finished를 씁니다. She에 맞춰 has를 사용합니다.",
    "b11b-c3": "열쇠를 잃어버린 일이 지금도 열쇠가 없는 결과로 이어지므로 현재완료 have lost를 씁니다.",
    "b11b-c4": "과거에 시작해 지금까지 이어지는 기간이므로 has studied와 for three years를 함께 씁니다.",
    "b11b-c5": "yesterday라는 끝난 과거 시점이 있으므로 현재완료가 아니라 단순과거 saw를 씁니다.",
    "b11b-c6": "정확한 시점보다 지금까지의 경험을 말하므로 현재완료 have seen을 씁니다.",
    "b11b-c7": "열쇠를 잃은 과거의 일이 현재의 분실 상태와 연결되므로 has lost를 씁니다.",
    "b11b-c8": "last year는 이미 끝난 과거 기간이므로 현재완료가 아니라 단순과거 visited를 씁니다.",
    "b11b-c9": "중학교 때라는 시작점부터 지금까지 아는 상태가 이어지므로 have known과 since를 씁니다.",
    "b11b-c10": "지금까지 일본에 간 경험의 횟수를 말하므로 현재완료 have been을 씁니다.",
    "b11b-c11": "가 본 시점을 밝히지 않고 지금까지의 경험을 말하므로 have been to를 씁니다.",
    "b11b-c12": "숙제를 끝낸 결과가 현재와 이어지는 완료를 나타내므로 has finished를 씁니다.",
    "b11b-c13": "열쇠를 잃어 지금도 찾지 못하는 결과가 남아 있으므로 have lost를 씁니다.",
    "b11b-c14": "3년 전부터 지금까지 이어지는 기간이므로 has studied와 for three years를 씁니다.",
    "b11b-c15": "yesterday가 끝난 과거 시점을 명시하므로 단순과거 saw를 씁니다.",
    "b11b-c16": "언제 보았는지보다 지금까지 본 경험 자체가 중요하므로 have seen을 씁니다.",
    "b11b-c17": "in 2020은 끝난 과거의 시점이므로 현재완료가 아니라 단순과거 moved를 씁니다.",
    "b11b-c18": "3년 전부터 지금까지 거주가 이어지고 있으므로 have lived와 for three years를 씁니다.",
    "b11b-c19": "일본에 간 경험의 횟수를 지금까지의 범위에서 말하므로 have been을 씁니다.",
    "b11b-c20": "yesterday가 만남이 끝난 시점을 나타내므로 단순과거 met를 씁니다.",
    "b11b-c21": "구체적인 과거 시점 없이 영화를 본 경험을 말하므로 have seen을 씁니다.",
    "b11b-c22": "2021년부터 현재까지 거주가 이어지는 시작점과 기간이므로 has lived와 since를 씁니다.",
    "b11b-c23": "last year는 끝난 과거 기간이므로 단순과거 visited를 씁니다.",
    "b11b-c24": "already가 지금 기준으로 숙제를 끝낸 완료를 강조하므로 have already finished를 씁니다.",
    "b11b-c25": "yesterday가 잃어버린 시점을 끝난 과거로 한정하므로 단순과거 lost를 씁니다.",
    "b11b-c26": "열쇠를 잃은 일이 현재의 분실 상태와 연결되므로 has lost를 씁니다.",
    "b11b-c27": "지금까지 부산에 간 경험을 말하고 특정 시점을 제시하지 않으므로 have been을 씁니다.",
    "b11b-c28": "5년 전부터 현재까지 이어지는 거주 기간이므로 has lived와 for five years를 씁니다.",
    "b11b-c29": "last year가 끝난 과거 시점을 가리키므로 현재완료가 아닌 단순과거 saw를 씁니다.",
    "b11b-c30": "중학교 때부터 지금까지 아는 상태가 이어지므로 have known과 since를 씁니다.",
}

text = CODE.read_text(encoding="utf-8")
for item_id, explanation in UPDATES.items():
    pattern = rf"(gCompose\('{re.escape(item_id)}'.*?\], )'[^']*'(, distractors.*)"
    text, count = re.subn(pattern, rf"\g<1>'{explanation}'\g<2>", text, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit(f"could not update {item_id}: {count}")
CODE.write_text(text, encoding="utf-8", newline="\n")


DOC_FILES = [
    Path("docs/english_grammar/applied_manuscripts/E-GR-B-11.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-B-11B.docx"),
    Path("docs/english_grammar/tense_track/B11_시제종합_내용.docx"),
    Path("docs/english_grammar/tense_track/B11_시제종합_연습_유형별.docx"),
]

DOC_REPLACEMENTS = {
    "현재 거주 사실 → live.": UPDATES["b11-c11"],
    "usually → 현재 습관 walks.": UPDATES["b11-c12"],
    "지금 진행 장면 → is reading.": UPDATES["b11-c13"],
    "상태·태도 → 단순현재 like.": UPDATES["b11-c14"],
    "그때의 상태 → was tired.": UPDATES["b11-c15"],
    "과거 구간 안의 반복 → played.": UPDATES["b11-c16"],
    "말하는 순간 결정·약속 → will help.": UPDATES["b11-c17"],
    "this weekend에 할 일을 미리 계획한 상황이므로 am going to visit를 씁니다.": UPDATES["b11-c18"],
    "현재 근거의 예상 → is going to rain.": UPDATES["b11-c19"],
    "바로 직전 is about to leave는 출발이 곧 일어날 상황을 나타냅니다.": UPDATES["b11-c20"],
    "열 시에 할 행동 → will call.": UPDATES["b11-c21"],
    "열 시에 이미 진행 중 → will be working.": UPDATES["b11-c22"],
    "미래 시각의 비행 장면 → will be flying.": UPDATES["b11-c23"],
    "미래 특정 시각의 진행 → will be drinking.": UPDATES["b11-c24"],
    "공식 예정 → are to meet.": UPDATES["b11-c25"],
    "매일 습관 → studies.": UPDATES["b11-c26"],
    "현재 진행 중인 장면이므로 are waiting을 씁니다. 주어 They에는 are가 알맞습니다.": UPDATES["b11-c27"],
    "지나간 연도 → moved.": UPDATES["b11-c28"],
    "그 시각이 과정의 중간 → will be crossing.": UPDATES["b11-c29"],
    "미래의 상태 → will know.": UPDATES["b11-c30"],
    "지금까지의 경험 → have been.": UPDATES["b11b-c1"],
    "지금까지 하던 일이 끝남 → has finished.": UPDATES["b11b-c2"],
    "과거 일이 지금 상태에 영향 → have lost.": UPDATES["b11b-c3"],
    "기간 + 지금까지 → has studied + for.": UPDATES["b11b-c4"],
    "yesterday → 단순과거 saw.": UPDATES["b11b-c5"],
    "정확한 시점보다 지금까지의 경험 → have seen.": UPDATES["b11b-c6"],
    "시작점부터 지금까지 → have known + since.": UPDATES["b11b-c9"],
    "지금까지의 경험 횟수 → have been.": UPDATES["b11b-c10"],
    "기간 + 지금까지 → have lived + for.": UPDATES["b11b-c18"],
    "in 2020 → 끝난 과거 → moved.": UPDATES["b11b-c17"],
    "last year → 단순과거 visited.": UPDATES["b11b-c23"],
    "지금 기준 완료 → have already finished.": UPDATES["b11b-c24"],
    "지금과 연결된 결과 → has lost.": UPDATES["b11b-c26"],
    "지금까지의 경험 → have been.": UPDATES["b11b-c27"],
    "기간 + 지금까지 → has lived + for.": UPDATES["b11b-c28"],
    "last year → 단순과거 saw.": UPDATES["b11b-c29"],
    "시작점 + 지금까지 → have known + since.": UPDATES["b11b-c30"],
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
