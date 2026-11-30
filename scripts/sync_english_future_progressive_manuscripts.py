from pathlib import Path

from docx import Document


ROOT = Path("docs/english_grammar")
FILES = [
    ROOT / "applied_manuscripts" / "E-GR-B-10.docx",
    ROOT / "applied_manuscripts" / "E-GR-B-10B.docx",
    ROOT / "tense_track" / "B10_미래시제_내용.docx",
    ROOT / "tense_track" / "B10_미래시제_연습_유형별.docx",
]

REPLACEMENTS = {
    "정해진 학사 일정 → begins.": "학교의 공식 일정으로 정해진 미래이므로 현재시제 begins를 사용할 수 있습니다.",
    "이미 세운 계획 → is going to buy.": "새 차를 사기로 미리 정한 계획이므로 is going to buy를 씁니다.",
    "미래 의지·계획적 의지 → will get up.": "내일 일찍 일어나겠다는 의지나 결심을 will get up으로 나타냅니다.",
    "의지·약속 → will wait.": "기다리겠다는 화자의 의지나 약속이므로 will wait를 씁니다.",
    "미래 예측·의지 → will study.": "내년의 일을 예측하거나 그렇게 하겠다는 의지를 will study로 나타냅니다.",
    "이미 세운 계획 → am going to see.": "의사를 만나기로 미리 정한 계획이므로 am going to see를 씁니다.",
    "임박 → are about to arrive.": "are about to arrive는 도착이 곧 일어날 상황을 나타냅니다.",
    "공식·정해진 예정 → is to begin.": "is to begin은 시험처럼 공식적으로 정해진 예정에 쓰입니다.",
    "시간표 → arrives.": "버스 시간표에 정해진 도착이므로 현재시제 arrives를 씁니다.",
    "이미 세운 계획 → am going to study.": "이번 주말에 공부하기로 미리 정한 계획이므로 am going to study를 씁니다.",
    "열 시에 이미 자는 중 → will be sleeping.": "at ten이라는 특정 미래 시점에 이미 자는 중인 장면이므로 will be sleeping을 씁니다.",
    "여덟 시에 요리 장면 → will be cooking.": "여덟 시라는 특정 미래 시점에 요리하는 중인 장면이므로 will be cooking을 씁니다.",
    "열 시에 할 행동 → will call.": "열 시에 할 한 번의 행동이므로 단순미래 will call을 씁니다.",
    "내일 이 시각의 비행 장면 → will be flying.": "내일 이 시각에 비행이 진행 중인 장면이므로 will be flying을 씁니다.",
    "도착 시각에 이미 식사 중 → will be eating.": "도착 시각에 이미 식사 중인 장면이므로 will be eating을 씁니다. When절에는 현재형 arrive를 씁니다.",
    "아홉 시에 시작하는 행동 → will start.": "아홉 시에 시작하는 한 번의 행동이므로 will start를 씁니다.",
    "아홉 시에 이미 일하는 중 → will be working.": "아홉 시라는 미래 시점에 이미 일하는 중인 장면이므로 will be working을 씁니다.",
    "다음 주 이 시각의 장면 → will be staying.": "다음 주 이 시각에 부산에 머무는 과정이 진행 중이므로 will be staying을 씁니다.",
    "미래의 상태 → will know.": "know는 상태동사이므로 진행형이 아닌 미래의 상태 will know를 씁니다.",
    "세 시가 과정의 중간 → will be crossing.": "오후 세 시에 버스가 다리를 건너는 과정의 중간을 보여 주므로 will be crossing을 씁니다.",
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
