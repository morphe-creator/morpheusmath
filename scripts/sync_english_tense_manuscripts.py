from pathlib import Path

from docx import Document


ROOT = Path("docs/english_grammar")
FILES = [
    ROOT / "applied_manuscripts" / "E-GR-B-08.docx",
    ROOT / "applied_manuscripts" / "E-GR-B-08B.docx",
    ROOT / "tense_track" / "B08_현재시제_내용.docx",
    ROOT / "tense_track" / "B08_현재시제_연습_유형별.docx",
]

REPLACEMENTS = {
    "always가 반복되는 습관을 알아차리게 해 주는 단서입니다.": "always는 반복되는 습관을 알려 주는 단서입니다. She가 3인칭 단수이므로 drink는 drinks가 됩니다.",
    "일반 사실·진리를 현재시제로 표현합니다.": "일반적으로 성립하는 사실과 진리는 현재시제로 표현합니다.",
    "시간표에 정해진 미래 일정은 현재시제로 표현할 수 있습니다.": "시간표에 정해진 미래 일정은 현재시제로 표현할 수 있습니다. 개인의 계획과 구별해야 합니다.",
    "③ 문장의 형태를 만듭니다. 진행 중이면 am/is/are + 동사-ing, 습관·사실이면 단순현재를 사용합니다.": "③ 문장의 형태를 정합니다. 지금 진행 중인 일이면 am/is/are + 동사-ing를 쓰고, 습관이나 사실이면 단순현재를 씁니다.",
    "I am reading a book.  →  나는 책을 읽고 있다.": "I am reading a book.  →  나는 지금 책을 읽고 있다.",
    "She is cooking.  →  그녀는 요리하고 있다.": "She is cooking.  →  그녀는 지금 요리하고 있다.",
    "They are waiting.  →  그들은 기다리고 있다.": "They are waiting.  →  그들은 지금 기다리고 있다.",
    "I am staying at a hotel this week.": "I am staying at a hotel this week.  →  나는 이번 주에 호텔에 머물고 있다.",
}


def iter_paragraphs(document):
    yield from document.paragraphs
    for table in document.tables:
        for row in table.rows:
            for cell in row.cells:
                yield from cell.paragraphs


for path in FILES:
    document = Document(path)
    changed = 0
    for paragraph in iter_paragraphs(document):
        new_text = paragraph.text
        for old, new in REPLACEMENTS.items():
            new_text = new_text.replace(old, new)
        if new_text != paragraph.text:
            paragraph.text = new_text
            changed += 1
    document.save(path)
    print(f"{path.name}: {changed} paragraphs changed")
