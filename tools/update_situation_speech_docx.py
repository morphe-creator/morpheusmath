from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor


SOURCE = Path(r"C:\Users\janghwi\Downloads\상황별_말하기_문제스크립트_초안.docx")
OUTPUT = Path("docs/상황별_말하기_문제스크립트_수정본.docx")


def shade(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = tc_pr.find(qn("w:shd"))
    if shd is None:
        shd = OxmlElement("w:shd")
        tc_pr.append(shd)
    shd.set(qn("w:fill"), fill)


def set_cell_margins(cell, top=100, start=120, bottom=100, end=120):
    tc_pr = cell._tc.get_or_add_tcPr()
    tc_mar = tc_pr.first_child_found_in("w:tcMar")
    if tc_mar is None:
        tc_mar = OxmlElement("w:tcMar")
        tc_pr.append(tc_mar)
    for name, value in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = tc_mar.find(qn(f"w:{name}"))
        if node is None:
            node = OxmlElement(f"w:{name}")
            tc_mar.append(node)
        node.set(qn("w:w"), str(value))
        node.set(qn("w:type"), "dxa")


def set_cell_text(cell, text, bold=False, color="000000", size=10.5):
    cell.text = ""
    paragraph = cell.paragraphs[0]
    paragraph.paragraph_format.space_after = Pt(0)
    paragraph.paragraph_format.line_spacing = 1.05
    run = paragraph.add_run(text)
    run.bold = bold
    run.font.size = Pt(size)
    run.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    set_cell_margins(cell)


def add_heading(doc, text, level=1):
    paragraph = doc.add_paragraph(style=f"Heading {level}")
    paragraph.paragraph_format.space_before = Pt(12 if level == 1 else 8)
    paragraph.paragraph_format.space_after = Pt(5)
    run = paragraph.add_run(text)
    run.font.color.rgb = RGBColor(0, 0, 0)
    return paragraph


def add_pair_table(doc, rows):
    table = doc.add_table(rows=0, cols=2)
    table.autofit = False
    for key, value in rows:
        cells = table.add_row().cells
        cells[0].width = Cm(3.2)
        cells[1].width = Cm(13.5)
        shade(cells[0], "EAF3F8")
        shade(cells[1], "FFFFFF")
        set_cell_text(cells[0], key, bold=True, color="1F4E79")
        set_cell_text(cells[1], value)
    doc.add_paragraph().paragraph_format.space_after = Pt(1)


def add_script(doc, item):
    add_heading(doc, f"{item['no']}. {item['title']}", 2)
    add_pair_table(doc, [
        ("상대와 상황", f"{item['person']} · {item['context']}"),
        ("상대방 질문", item['question']),
        ("수락형 정답 후보", "\n".join(f"{i + 1}. {v}" for i, v in enumerate(item['accept']))),
        ("정중한 거절형 정답 후보", "\n".join(f"{i + 1}. {v}" for i, v in enumerate(item['decline']))),
        ("오답 후보", "\n".join(f"{i + 1}. {v}" for i, v in enumerate(item['wrong']))),
        ("대화의 목적", item['purpose']),
    ])
    paragraph = doc.add_paragraph()
    paragraph.paragraph_format.space_after = Pt(7)
    lead = paragraph.add_run("출제 메모: ")
    lead.bold = True
    lead.font.color.rgb = RGBColor(31, 78, 121)
    paragraph.add_run(item['note'])


additional = [
    {
        "no": 11, "title": "어른에게 다시 물어보기", "person": "어른",
        "context": "아이가 어른의 말을 잘 듣지 못했습니다.",
        "question": "오늘 준비물은 꼭 챙겨 오렴.",
        "accept": ["네, 알겠어요. 준비물을 챙길게요.", "네, 다시 한 번 말씀해 주실 수 있어요?"],
        "decline": ["죄송하지만 잘 못 들었어요. 다시 말씀해 주세요.", "무엇을 준비해야 하는지 한 번 더 알려 주세요."],
        "wrong": ["응? 뭐라고요?", "몰라요.", "그냥 알아서 할게요.", "듣고 싶지 않아요.", "왜요?"],
        "purpose": "잘 듣지 못했을 때 모르는 척하지 않고, 공손하게 다시 묻는 방법을 익혀요.",
        "note": "질문을 다시 하는 것은 잘못이 아니라 정확히 이해하기 위한 좋은 방법이라는 점을 알려 줍니다.",
    },
    {
        "no": 12, "title": "어른에게 허락 구하기", "person": "어른",
        "context": "아이가 어른의 물건을 사용하고 싶습니다.",
        "question": "왜 책상 위에 있는 가위를 보았니?",
        "accept": ["이 가위를 사용해도 될까요?", "종이를 자르고 싶은데, 써도 괜찮아요?"],
        "decline": ["먼저 허락을 받고 사용할게요.", "괜찮아요. 허락을 받은 뒤에 쓸게요."],
        "wrong": ["그냥 쓸 거예요.", "잠깐이면 돼요.", "왜 안 돼요?", "내가 먼저 봤어요.", "몰래 쓰면 안 들킬 거예요."],
        "purpose": "다른 사람의 물건은 먼저 허락을 받고 사용하는 습관을 익혀요.",
        "note": "위험할 수 있는 물건은 허락뿐 아니라 어른의 도움을 함께 요청하도록 합니다.",
    },
    {
        "no": 13, "title": "친구와 생각이 다를 때", "person": "친구",
        "context": "친구와 놀이 방법에 대한 생각이 다릅니다.",
        "question": "우리 팀은 이 규칙으로 놀자.",
        "accept": ["좋아. 네 생각도 들어 보고 정해 보자.", "그래. 서로 생각을 말해 보고 같이 정하자."],
        "decline": ["나는 조금 다른 생각이야. 다른 방법도 생각해 볼까?", "그 방법은 어려울 것 같아. 우리에게 맞는 방법을 찾아보자."],
        "wrong": ["내 말이 무조건 맞아.", "네 생각은 틀렸어.", "그럼 너랑 안 놀아.", "싫어. 내 마음대로 할 거야.", "네가 뭘 알아?"],
        "purpose": "생각이 다를 때 상대를 이기려 하기보다 서로의 생각을 듣고 방법을 찾는 연습을 해요.",
        "note": "정답을 하나의 의견으로 고정하지 말고, 말투와 태도가 적절한지를 판단하게 합니다.",
    },
    {
        "no": 14, "title": "친구에게 차례를 제안하기", "person": "친구",
        "context": "친구와 같은 장난감을 사용하고 싶습니다.",
        "question": "이 장난감은 내가 먼저 쓸래.",
        "accept": ["그래. 다 쓰면 나에게도 빌려줘.", "좋아. 이번에는 네가 먼저 하고 다음에는 내가 할게."],
        "decline": ["나도 쓰고 싶어. 우리 차례를 정해서 쓰면 어떨까?", "조금씩 번갈아 사용하자."],
        "wrong": ["안 돼. 내가 먼저 가져갈 거야.", "절대 안 빌려줘.", "힘센 사람이 먼저야.", "그냥 뺏을 거야.", "너는 구경만 해."],
        "purpose": "친구와 물건을 함께 사용할 때 차례와 약속을 정하는 방법을 익혀요.",
        "note": "항상 양보하는 것을 정답으로 삼지 않고, 공평하게 함께 사용하는 방법을 정답으로 둡니다.",
    },
    {
        "no": 15, "title": "기분이 상했을 때 말하기", "person": "친구",
        "context": "친구가 한 말 때문에 마음이 속상합니다.",
        "question": "왜 그렇게 조용해?",
        "accept": ["괜찮아. 조금 있다가 이야기할게.", "말해 줘서 고마워. 지금은 마음이 조금 속상해."],
        "decline": ["그 말을 들으니 마음이 속상했어. 다음에는 그렇게 말하지 말아 줘.", "나는 그런 말을 들으면 기분이 좋지 않아."],
        "wrong": ["너 때문에 화났어!", "상관하지 마.", "너도 똑같이 당해 봐.", "다시는 말 안 해.", "네가 알아서 생각해."],
        "purpose": "기분이 상했을 때 화를 내거나 참기만 하지 않고 자신의 마음과 부탁을 말해요.",
        "note": "‘나 전달법’처럼 내 마음을 중심으로 말하는 표현을 쉽게 익히도록 구성합니다.",
    },
    {
        "no": 16, "title": "동생에게 기다려 달라고 말하기", "person": "동생",
        "context": "동생이 바로 도와 달라고 하지만 아이도 할 일이 있습니다.",
        "question": "지금 같이 놀아 줘.",
        "accept": ["응, 이것만 끝내고 같이 놀자.", "알겠어. 조금만 기다리면 같이 놀아 줄게."],
        "decline": ["지금은 할 일이 있어. 끝나면 같이 놀자.", "잠깐만 기다려 줘. 곧 갈게."],
        "wrong": ["귀찮아. 혼자 놀아.", "계속 그러면 혼낼 거야.", "나한테 말 걸지 마.", "네가 알아서 해.", "싫어!"],
        "purpose": "도와주기 어려울 때 동생을 밀어내지 않고, 언제 함께할 수 있는지 알려 줘요.",
        "note": "어린 동생에게는 짧고 따뜻한 문장을 사용하고, 기다릴 수 있는 시간을 구체적으로 말해 줍니다.",
    },
    {
        "no": 17, "title": "동생의 감정을 물어보기", "person": "동생",
        "context": "동생이 놀이를 멈추고 울 것 같은 표정을 짓고 있습니다.",
        "question": "왜 그래?",
        "accept": ["무슨 일이야? 괜찮아?", "속상한 일이 있어? 내가 들어 줄게."],
        "decline": ["지금 말하기 싫으면 조금 쉬어도 돼.", "괜찮아질 때까지 옆에 있어 줄게."],
        "wrong": ["또 울어?", "울지 마.", "그럴 수도 있지.", "나도 몰라.", "그만 울어!"],
        "purpose": "동생의 마음을 억지로 바꾸려 하기보다 먼저 물어보고 곁에 있어 주는 방법을 익혀요.",
        "note": "정답은 문제를 즉시 해결하는 말보다 상대의 감정을 살피는 말로 구성합니다.",
    },
    {
        "no": 18, "title": "낯선 사람의 부탁을 거절하기", "person": "낯선 사람",
        "context": "낯선 사람이 아이에게 함께 가자고 합니다.",
        "question": "아저씨와 같이 가면 맛있는 것을 사 줄게.",
        "accept": ["싫어요. 부모님께 먼저 물어볼게요.", "안 가요. 가까운 어른에게 도움을 요청할게요."],
        "decline": ["모르는 사람과는 같이 가지 않아요.", "부모님에게 먼저 확인할게요."],
        "wrong": ["네, 같이 갈게요.", "맛있는 것만 주세요.", "조금만 따라갈게요.", "엄마에게 말하지 않을게요.", "어디로 가면 돼요?"],
        "purpose": "불편하거나 위험한 부탁을 받았을 때 분명하게 거절하고 믿을 수 있는 어른에게 알리는 방법을 익혀요.",
        "note": "안전 문제에서는 공손함보다 자신의 안전을 지키는 분명한 거절과 도움 요청을 우선합니다.",
    },
    {
        "no": 19, "title": "불편한 행동을 멈춰 달라고 말하기", "person": "친구",
        "context": "친구가 계속 몸을 밀거나 장난을 치고 있습니다.",
        "question": "친구가 계속 장난을 칩니다.",
        "accept": ["장난인 건 알지만 나는 불편해. 멈춰 줘.", "나는 싫어. 이제 그만해 줘."],
        "decline": ["계속하면 선생님이나 부모님께 도움을 요청할게.", "지금 멈추지 않으면 어른에게 말할게."],
        "wrong": ["나도 너를 세게 밀 거야.", "참고 있다가 나중에 복수할 거야.", "아무 말도 하지 말자.", "괜찮은 척할게.", "더 심하게 해 봐."],
        "purpose": "싫거나 불편한 행동을 분명히 말하고 필요할 때 어른에게 도움을 요청해요.",
        "note": "아이에게 무조건 참거나 맞서 싸우라고 하지 않고, 말하기와 도움 요청을 함께 가르칩니다.",
    },
    {
        "no": 20, "title": "약속을 지키기 어려울 때 알리기", "person": "친구",
        "context": "친구와 만나기로 했지만 갑자기 갈 수 없게 되었습니다.",
        "question": "오늘 같이 놀기로 한 것 기억하지?",
        "accept": ["응, 기억해. 꼭 갈게.", "알겠어. 약속한 시간에 만날게."],
        "decline": ["미안해. 오늘은 어려울 것 같아. 다른 날 만나도 될까?", "갑자기 일이 생겼어. 미리 알려 주려고 했어."],
        "wrong": ["몰라.", "그런 약속 한 적 없어.", "귀찮아졌어.", "네가 알아서 해.", "안 가도 괜찮잖아."],
        "purpose": "약속을 지키기 어려울 때 숨기지 않고 미리 알려 주며 다른 방법을 제안해요.",
        "note": "약속을 못 지키는 것 자체보다 아무 말 없이 약속을 어기는 태도가 문제임을 설명합니다.",
    },
]


doc = Document(SOURCE)

# 최근 수정본의 용어를 앱 데이터 구조와 통일한다.
for paragraph in doc.paragraphs:
    if "상황별 말하기 문제 스크립트 초안" in paragraph.text:
        for run in paragraph.runs:
            run.text = run.text.replace("상황별 말하기 문제 스크립트 초안", "상황별 말하기 문제 스크립트 수정본")
    for run in paragraph.runs:
        run.text = run.text.replace("긍정 정답 후보", "수락형 정답 후보")
        run.text = run.text.replace("부정 정답 후보", "정중한 거절형 정답 후보")
        run.text = run.text.replace("학습 해설", "대화의 목적")

for table in doc.tables:
    for row in table.rows:
        for cell in row.cells:
            cell.text = (
                cell.text.replace("긍정 정답 후보", "수락형 정답 후보")
                .replace("부정 정답 후보", "정중한 거절형 정답 후보")
                .replace("학습 해설", "대화의 목적")
            )
            for paragraph in cell.paragraphs:
                for run in paragraph.runs:
                    run.text = run.text.replace("긍정 정답 후보", "수락형 정답 후보")
                    run.text = run.text.replace("부정 정답 후보", "정중한 거절형 정답 후보")
                    run.text = run.text.replace("학습 해설", "대화의 목적")

add_heading(doc, "추가 문제 스크립트 11 20", 1)
for item in additional:
    add_script(doc, item)

add_heading(doc, "최종 수정 확인 항목", 1)
for text in [
    "상대방과 장소가 분명하게 제시되어 있는지 확인합니다.",
    "수락형과 정중한 거절형을 상황에 맞게 구분했는지 확인합니다.",
    "자연스러운 대체 표현을 오답으로 표시하지 않았는지 확인합니다.",
    "아이에게 항상 양보하거나 참으라고 가르치는 내용이 아닌지 확인합니다.",
    "불편하거나 위험한 상황에서는 분명한 거절과 어른에게 도움 요청하기를 우선합니다.",
    "최종 앱 출제는 허용 정답 후보 중 1개와 오답 3개로 구성하고 보기 순서를 무작위로 섞습니다.",
]:
    paragraph = doc.add_paragraph(style="List Bullet")
    paragraph.paragraph_format.space_after = Pt(2)
    paragraph.add_run(text)

doc.save(OUTPUT)
print(OUTPUT)
