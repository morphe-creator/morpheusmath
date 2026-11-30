from pathlib import Path

from docx import Document


ROOT = Path("docs/english_grammar")
FILES = [
    ROOT / "applied_manuscripts" / "E-GR-B-09.docx",
    ROOT / "applied_manuscripts" / "E-GR-B-10.docx",
    ROOT / "tense_track" / "B09_과거시제_내용.docx",
    ROOT / "tense_track" / "B10_미래시제_내용.docx",
]

REPLACEMENTS = {
    "yesterday → 지난 사건 → opened.": "yesterday가 끝난 과거의 일을 가리키므로 과거형 opened를 씁니다.",
    "last year → 과거 → visited.": "last year는 이미 끝난 시점을 나타내므로 visit의 과거형 visited를 씁니다.",
    "ago → 과거 → left.": "ago는 지금보다 이전의 끝난 시점을 나타냅니다. leave의 과거형은 불규칙형 left입니다.",
    "yesterday → 과거. read 철자는 같고 발음은 /red/.": "yesterday가 과거를 나타내므로 read의 과거형을 씁니다. 철자는 같지만 이 문장에서는 /red/로 읽습니다.",
    "과거의 한 사건 → opened.": "이미 끝난 한 사건을 말하므로 open의 과거형 opened를 씁니다.",
    "의지·약속 → will help.": "말하는 순간의 의지나 약속을 나타내므로 will help를 씁니다.",
    "이미 세운 계획 → am going to study.": "이미 세운 계획을 말하므로 am going to study를 씁니다. 단순한 즉석 결정과 구별합니다.",
    "바로 시작되기 직전 → is about to start.": "is about to + 동사원형은 일이 곧 일어나려는 순간을 나타냅니다.",
    "시간표·프로그램 → starts.": "시간표에 정해진 일정은 미래의 일이어도 현재시제 starts로 나타낼 수 있습니다.",
    "지금의 결정 → will answer.": "전화를 받겠다는 결정을 지금 내리는 상황이므로 will answer가 알맞습니다.",
    "현재의 근거가 있는 예측 → is going to rain.": "눈앞의 먹구름이라는 현재의 근거를 보고 예측하므로 is going to rain을 씁니다.",
    "시간표 자체 → leaves.": "기차 시간표에 정해진 출발은 미래라도 현재시제 leaves로 표현할 수 있습니다.",
    "공식적으로 정해진 예정 → is to visit.": "is to + 동사원형은 공식적으로 정해진 예정이나 지시를 나타냅니다.",
    "화자의 예측 → will rain.": "I think로 드러난 화자의 판단·예측이므로 will rain을 씁니다.",
    "떠나기 직전 → am about to leave.": "am about to + 동사원형은 떠나기 바로 직전의 상황을 나타냅니다.",
    "공식적인 지시·의무 → are to remain.": "are to + 동사원형은 공식적인 지시나 정해진 의무를 나타낼 수 있습니다.",
    "지금 내린 결정 → will take.": "다음 기차를 타겠다는 결정을 지금 내리는 상황이므로 will take를 씁니다.",
    "우리가 세운 계획 → are going to meet.": "이미 세운 만남의 계획을 are going to meet으로 나타냅니다.",
}


def paragraphs(document):
    yield from document.paragraphs
    for table in document.tables:
        for row in table.rows:
            for cell in row.cells:
                yield from cell.paragraphs


for path in FILES:
    document = Document(path)
    changed = 0
    for paragraph in paragraphs(document):
        new_text = paragraph.text
        for old, new in REPLACEMENTS.items():
            new_text = new_text.replace(old, new)
        if new_text != paragraph.text:
            paragraph.text = new_text
            changed += 1
    document.save(path)
    print(f"{path.name}: {changed} paragraphs changed")
