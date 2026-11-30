from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor


OUT = "docs/상황별_말하기_문제스크립트_초안.docx"


def shade(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = tc_pr.find(qn("w:shd"))
    if shd is None:
        shd = OxmlElement("w:shd")
        tc_pr.append(shd)
    shd.set(qn("w:fill"), fill)


def set_cell_margins(cell, top=100, start=120, bottom=100, end=120):
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    tc_mar = tc_pr.first_child_found_in("w:tcMar")
    if tc_mar is None:
        tc_mar = OxmlElement("w:tcMar")
        tc_pr.append(tc_mar)
    for m, v in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = tc_mar.find(qn(f"w:{m}"))
        if node is None:
            node = OxmlElement(f"w:{m}")
            tc_mar.append(node)
        node.set(qn("w:w"), str(v))
        node.set(qn("w:type"), "dxa")


def set_cell_text(cell, text, bold=False, color="000000", size=10.5):
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.05
    r = p.add_run(text)
    r.bold = bold
    r.font.size = Pt(size)
    r.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    set_cell_margins(cell)


def add_heading(doc, text, level=1):
    p = doc.add_paragraph(style=f"Heading {level}")
    p.paragraph_format.space_before = Pt(12 if level == 1 else 8)
    p.paragraph_format.space_after = Pt(5)
    run = p.add_run(text)
    run.font.color.rgb = RGBColor(0, 0, 0)
    return p


def add_pair_table(doc, rows):
    table = doc.add_table(rows=0, cols=2)
    table.autofit = False
    table.columns[0].width = Cm(3.2)
    table.columns[1].width = Cm(13.5)
    for key, value in rows:
        cells = table.add_row().cells
        cells[0].width = Cm(3.2)
        cells[1].width = Cm(13.5)
        shade(cells[0], "EAF3F8")
        shade(cells[1], "FFFFFF")
        set_cell_text(cells[0], key, bold=True, color="1F4E79")
        set_cell_text(cells[1], value)
    doc.add_paragraph().paragraph_format.space_after = Pt(1)


def add_question(doc, item):
    add_heading(doc, f"{item['no']}. {item['title']}", 2)
    add_pair_table(doc, [
        ("상대와 상황", f"{item['person']} · {item['context']}"),
        ("상대방 질문", item['question']),
        ("긍정 정답 후보", "\n".join(f"{i+1}. {v}" for i, v in enumerate(item['positive']))),
        ("부정 정답 후보", "\n".join(f"{i+1}. {v}" for i, v in enumerate(item['negative']))),
        ("오답 후보", "\n".join(f"{i+1}. {v}" for i, v in enumerate(item['wrong']))),
        ("학습 해설", item['explanation']),
    ])
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(7)
    r = p.add_run("출제 메모: ")
    r.bold = True
    r.font.color.rgb = RGBColor(31, 78, 121)
    p.add_run(item['note'])


items = [
    {
        "no": 1, "title": "간식을 먹고 싶을 때", "person": "어른", "context": "아이가 간식을 먹고 싶어 합니다.",
        "question": "간식 먹을래?",
        "positive": ["네, 좋아요. 감사합니다.", "네, 먹고 싶어요. 고맙습니다."],
        "negative": ["괜찮아요. 지금은 배가 불러서 나중에 먹을게요.", "고맙지만 지금은 먹지 않을게요."],
        "wrong": ["응, 줘.", "빨리 주세요.", "그냥 주세요.", "싫어요!", "왜 물어보세요?"],
        "explanation": "어른의 제안을 받아들일 때는 ‘네’, ‘감사합니다’처럼 공손한 표현을 함께 사용해요.",
        "note": "정답은 긍정 후보에서 1개를 선택하고, 부정 후보는 같은 상황의 확장 문제에서 사용합니다.",
    },
    {
        "no": 2, "title": "간식을 정중하게 거절할 때", "person": "어른", "context": "아이가 이미 배가 부릅니다.",
        "question": "지금 간식 먹을래?",
        "positive": ["괜찮아요. 지금은 배가 불러서 나중에 먹을게요.", "고맙지만 지금은 배가 불러요."],
        "negative": ["아니요, 괜찮아요. 다음에 먹을게요.", "지금은 먹지 않을게요. 고마워요."],
        "wrong": ["싫어요. 안 먹어요.", "됐어요.", "나중에요.", "왜 자꾸 물어보세요?", "그냥 안 먹을 거예요."],
        "explanation": "거절할 때도 감사 인사나 이유를 함께 말하면 더 부드럽고 정중하게 들려요. ‘나중에요’는 뜻은 통하지만 이유가 없어 조금 모호할 수 있어요.",
        "note": "‘나중에요’는 무조건 오답으로 고정하지 않고, 상황 설명에 따라 부분적으로 부족한 표현으로 다룹니다.",
    },
    {
        "no": 3, "title": "학교생활을 물었을 때", "person": "어른", "context": "어른이 학교생활을 물어봅니다.",
        "question": "오늘 학교에서 재미있었니?",
        "positive": ["네, 재미있었어요.", "네, 친구들과 놀아서 즐거웠어요."],
        "negative": ["오늘은 조금 피곤했어요.", "별로 재미있지는 않았어요."],
        "wrong": ["그냥요.", "몰라요.", "왜 물어보세요?", "말하기 싫어요.", "상관없어요."],
        "explanation": "기분이 좋지 않거나 재미없었던 날에도 짧고 공손하게 자신의 상태를 말할 수 있어요.",
        "note": "부정 정답도 무례한 표현이 아니라 솔직하고 공손한 표현으로 구성합니다.",
    },
    {
        "no": 4, "title": "도움을 부탁받았을 때", "person": "어른", "context": "아이가 숙제를 시작하려고 합니다.",
        "question": "이것을 도와줄 수 있겠니?",
        "positive": ["네, 도와드릴게요.", "네, 숙제를 조금 하고 도와드릴게요."],
        "negative": ["지금은 숙제를 해야 해서 조금 뒤에 도와드려도 될까요?", "지금은 어려워요. 숙제를 마치고 도와드릴게요."],
        "wrong": ["싫어요.", "제가 왜요?", "알아서 하세요.", "귀찮아요.", "지금 바쁘니까 안 돼요."],
        "explanation": "도와주기 어려운 때에는 이유를 말하고 가능한 시간을 함께 알려 주면 예의 있게 거절할 수 있어요.",
        "note": "거절을 나쁜 행동으로만 가르치지 않고, 정중하게 거절하는 방법까지 연습합니다.",
    },
    {
        "no": 5, "title": "친구의 놀이 제안에 답할 때", "person": "친구", "context": "친구가 함께 놀자고 합니다.",
        "question": "같이 놀래?",
        "positive": ["응, 좋아! 같이 놀자.", "좋아. 우리 같이 놀자."],
        "negative": ["미안해. 지금 하던 놀이를 끝내고 같이 놀자.", "지금은 조금 쉬고 싶어. 다음에 같이 놀자."],
        "wrong": ["싫어.", "너랑 안 놀아.", "나 혼자 놀 거야.", "저리 가.", "귀찮게 하지 마."],
        "explanation": "친구와 놀고 싶지 않을 때도 상대방의 기분을 생각하여 이유와 다음 약속을 함께 말할 수 있어요.",
        "note": "친구에게는 지나치게 딱딱한 존댓말보다 자연스럽고 부드러운 표현을 사용합니다.",
    },
    {
        "no": 6, "title": "물건을 빌려 달라는 친구에게", "person": "친구", "context": "친구가 연필을 빌려 달라고 합니다.",
        "question": "연필 좀 빌려줄래?",
        "positive": ["응, 다 쓰고 돌려줘.", "그래, 깨끗하게 쓰고 돌려줘."],
        "negative": ["미안해. 지금 내가 써야 해서 다음에 빌려줄게.", "지금은 하나뿐이라 빌려주기 어려워."],
        "wrong": ["안 돼. 네가 사.", "그냥 가져가.", "싫어!", "잃어버리면 네 책임이야.", "왜 빌려줘야 해?"],
        "explanation": "빌려줄 때는 사용 방법이나 돌려줄 약속을 함께 말하고, 어려울 때는 기분 나쁘지 않게 이유를 설명해요.",
        "note": "부정 정답도 단순한 거절이 아니라 친구 관계를 유지하는 표현으로 구성합니다.",
    },
    {
        "no": 7, "title": "친구가 실수로 미안하다고 할 때", "person": "친구", "context": "친구가 실수로 아이의 그림을 망쳤습니다.",
        "question": "미안해. 내가 그림을 망쳤어.",
        "positive": ["괜찮아. 다음에는 조심해 줘.", "속상하지만 괜찮아. 다음에는 조심하자."],
        "negative": ["많이 속상했어. 다음에는 꼭 조심해 줘.", "괜찮아. 같이 다시 그려 보자."],
        "wrong": ["너 때문에 망했어!", "다시는 안 놀아.", "됐어.", "일부러 그랬지?", "네가 알아서 다시 해."],
        "explanation": "속상한 마음을 숨기지 않으면서도 친구의 사과를 받아 주고 앞으로의 약속을 말할 수 있어요.",
        "note": "무조건 ‘괜찮아’라고만 하지 않고 감정과 부탁을 함께 표현하도록 합니다.",
    },
    {
        "no": 8, "title": "동생이 장난감을 같이 쓰고 싶어 할 때", "person": "동생", "context": "동생이 아이의 장난감을 보고 함께 놀고 싶어 합니다.",
        "question": "이 장난감 같이 가지고 놀아도 돼?",
        "positive": ["그래, 같이 재미있게 놀자.", "응, 같이 놀자. 차례대로 사용하자."],
        "negative": ["지금은 내가 먼저 놀고 조금 뒤에 같이 놀자.", "조금만 기다려 줘. 곧 같이 놀자."],
        "wrong": ["안 돼! 만지지 마.", "네가 알아서 해.", "빨리 가져가.", "귀찮아.", "저리 가."],
        "explanation": "동생에게는 쉬운 말로 차례와 기다리는 방법을 알려 주며 자상하게 말해요.",
        "note": "거절하더라도 동생을 밀어내지 않고 대안을 제시하는 표현을 정답으로 인정합니다.",
    },
    {
        "no": 9, "title": "동생이 모르는 문제를 물어볼 때", "person": "동생", "context": "동생이 문제를 풀다가 어려워합니다.",
        "question": "이 문제 어떻게 해?",
        "positive": ["괜찮아. 내가 천천히 알려 줄게.", "같이 생각해 보자. 내가 도와줄게."],
        "negative": ["지금은 나도 공부해야 해. 조금 있다가 알려 줄게.", "잠깐만 기다려 줘. 끝나면 같이 보자."],
        "wrong": ["그것도 몰라?", "나도 몰라.", "혼자 해.", "귀찮게 하지 마.", "네가 알아서 해."],
        "explanation": "도와주기 어려울 때도 동생을 놀리지 않고, 언제 도와줄 수 있는지 알려 주면 좋아요.",
        "note": "어린 학습자는 ‘도와주기’와 ‘잠시 기다려 달라고 말하기’를 모두 연습해야 합니다.",
    },
    {
        "no": 10, "title": "동생이 실수했을 때", "person": "동생", "context": "동생이 실수로 컵을 떨어뜨렸습니다.",
        "question": "내가 컵을 깨뜨렸어. 미안해.",
        "positive": ["괜찮아. 다치지 않았는지 먼저 보자.", "괜찮아. 다음에는 조심하면 돼."],
        "negative": ["놀라지 마. 내가 어른에게 알려 줄게.", "속상하지만 괜찮아. 다음에는 조심하자."],
        "wrong": ["왜 그랬어!", "엄마한테 혼날 거야.", "네가 치워.", "절대 안 용서해.", "말도 하지 마."],
        "explanation": "물건이 깨졌을 때는 먼저 다친 사람이 없는지 확인하고, 동생을 겁주기보다 어른에게 알리는 것이 좋아요.",
        "note": "안전 확인과 도움 요청을 함께 익히는 생활 밀착형 문제입니다.",
    },
]


doc = Document()
section = doc.sections[0]
section.top_margin = Cm(1.6)
section.bottom_margin = Cm(1.6)
section.left_margin = Cm(1.8)
section.right_margin = Cm(1.8)

styles = doc.styles
styles["Normal"].font.name = "맑은 고딕"
styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "맑은 고딕")
styles["Normal"].font.size = Pt(10.5)
for name, size in (("Title", 22), ("Heading 1", 15), ("Heading 2", 12.5)):
    styles[name].font.name = "맑은 고딕"
    styles[name]._element.rPr.rFonts.set(qn("w:eastAsia"), "맑은 고딕")
    styles[name].font.size = Pt(size)
    styles[name].font.bold = True
    styles[name].font.color.rgb = RGBColor(0, 0, 0)

title = doc.add_paragraph(style="Title")
title.alignment = WD_ALIGN_PARAGRAPH.LEFT
title.add_run("상황별 말하기 문제 스크립트 초안")

intro = doc.add_paragraph()
intro.paragraph_format.space_after = Pt(8)
intro.add_run("목적 ").bold = True
intro.add_run("어른, 친구, 동생에게 상황에 맞는 말투로 대답하는 연습을 위한 1차 참고자료입니다. 이 문서는 앱에 바로 반영하지 않고, 부모님과 기획자가 문장을 수정한 뒤 확정본을 앱 데이터로 옮기는 것을 전제로 합니다.")

add_heading(doc, "출제 원칙", 1)
for text in [
    "각 상황에는 긍정 정답 후보 2개와 부정 정답 후보 2개를 준비합니다.",
    "실제 출제는 정답 1개와 오답 3개로 구성하며, 정답 위치와 문제 순서는 무작위로 섞습니다.",
    "부정 정답은 무조건 거절하는 말이 아니라, 이유·감사·다음 약속을 포함한 자연스러운 표현으로 구성합니다.",
    "‘나중에요’처럼 완전히 틀리지는 않지만 뜻이 모호한 표현은 상황에 따라 오답 또는 설명이 필요한 표현으로 처리합니다.",
    "부모가 수정할 수 있도록 상대, 상황, 질문, 보기, 정답, 해설을 각각 분리해 관리합니다.",
]:
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.space_after = Pt(2)
    p.add_run(text)

add_heading(doc, "앱 출제 데이터 구성", 1)
add_pair_table(doc, [
    ("기본 문제", "상황 ID, 상대 유형, 상황 설명, 상대방 질문, 긍정 정답 후보 2개, 부정 정답 후보 2개, 오답 후보 5개, 해설"),
    ("실제 출제", "상황 의도에 맞는 정답 후보 1개 + 오답 후보 5개 중 3개"),
    ("보기 섞기", "정답 위치와 보기 순서를 매 출제마다 무작위 변경"),
    ("음성 재생", "부모 녹음이 있으면 부모 음성 우선 재생, 없으면 TTS 사용"),
])

add_heading(doc, "문제 스크립트 10개", 1)
for item in items:
    add_question(doc, item)

add_heading(doc, "수정할 때 확인할 내용", 1)
for text in [
    "아이들이 실제로 사용하는 말투인지 확인합니다.",
    "어른에게 지나치게 딱딱하거나 어려운 표현이 아닌지 확인합니다.",
    "친구에게 무조건 존댓말을 시키기보다 부드럽고 기분을 배려하는 표현인지 확인합니다.",
    "동생에게는 짧고 따뜻하며 따라 하기 쉬운 문장인지 확인합니다.",
    "정답 후보와 오답 후보가 상황에 따라 바뀔 수 있는지 검토합니다.",
]:
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.space_after = Pt(2)
    p.add_run(text)

doc.save(OUT)
print(OUT)
