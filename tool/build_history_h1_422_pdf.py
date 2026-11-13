from pathlib import Path

from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import PageBreak, Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs/history/concept_notes/고등한국사/pdf/HST1-422_식민지_잔재_청산_노력_개념정리.pdf"
FONT = "C:/Windows/Fonts/malgun.ttf"
FONT_BOLD = "C:/Windows/Fonts/malgunbd.ttf"
pdfmetrics.registerFont(TTFont("Malgun", FONT))
pdfmetrics.registerFont(TTFont("Malgun-Bold", FONT_BOLD))

styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name="KTitle", parent=styles["Title"], fontName="Malgun-Bold", fontSize=20, leading=26, alignment=TA_CENTER, textColor="#3E2723", spaceAfter=8))
styles.add(ParagraphStyle(name="KSub", parent=styles["Normal"], fontName="Malgun", fontSize=10, leading=15, alignment=TA_CENTER, textColor="#666666", spaceAfter=14))
styles.add(ParagraphStyle(name="KSection", parent=styles["Heading2"], fontName="Malgun-Bold", fontSize=14, leading=19, textColor="#4E342E", spaceBefore=10, spaceAfter=7))
styles.add(ParagraphStyle(name="KPage", parent=styles["Heading3"], fontName="Malgun-Bold", fontSize=11.5, leading=16, textColor="#5D4037", spaceBefore=7, spaceAfter=5))
styles.add(ParagraphStyle(name="KBody", parent=styles["BodyText"], fontName="Malgun", fontSize=9.5, leading=14, spaceAfter=4))
styles.add(ParagraphStyle(name="KSmall", parent=styles["BodyText"], fontName="Malgun", fontSize=8.5, leading=12.5, textColor="#555555"))
styles.add(ParagraphStyle(name="KQ", parent=styles["BodyText"], fontName="Malgun", fontSize=9, leading=13, spaceAfter=5))


def P(text, style="KBody"):
    return Paragraph(str(text).replace("\n", "<br/>"), styles[style])


def pane(left, right):
    table = Table([[P("요점", "KSmall"), P("설명 · 용어", "KSmall")], [P(left), P(right)]], colWidths=[66 * mm, 114 * mm], repeatRows=1)
    table.setStyle(TableStyle([
        ("FONTNAME", (0, 0), (-1, -1), "Malgun"),
        ("BACKGROUND", (0, 0), (-1, 0), "#F3F3F3"),
        ("BOX", (0, 0), (-1, -1), 0.5, "#AAAAAA"),
        ("INNERGRID", (0, 0), (-1, -1), 0.35, "#AAAAAA"),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 6), ("RIGHTPADDING", (0, 0), (-1, -1), 6),
        ("TOPPADDING", (0, 0), (-1, -1), 5), ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
    ]))
    return table


def topic(story, title, pages, memory, questions):
    story.append(P(title, "KSection"))
    for page_title, points, explanation in pages:
        story.append(P(page_title, "KPage"))
        story.append(pane(points, explanation))
        story.append(Spacer(1, 4))
    story.append(P("반드시 남을 말", "KPage"))
    story.append(pane("\n".join(memory[0]), "\n".join(memory[1])))
    story.append(P("문제와 해설", "KPage"))
    for i, (q, a, why) in enumerate(questions, 1):
        story.append(P(f"예시 {i}  【문제】 {q}", "KQ"))
        story.append(P(f"【정답】 {a}<br/>【해설】 {why}", "KSmall"))
    story.append(PageBreak())


def footer(canvas, doc):
    canvas.saveState()
    canvas.setFont("Malgun", 8)
    canvas.setFillColorRGB(0.45, 0.45, 0.45)
    canvas.drawCentredString(A4[0] / 2, 12 * mm, f"모페스쿨 역사학습실 · HST1-422 · {doc.page}")
    canvas.restoreState()


story = [P("고등한국사 4-2-2  식민지 잔재 청산 노력", "KTitle"), P("반민 특위 · 국회 프락치 사건 · 농지 개혁", "KSub")]

topic(story, "HST1-422-01  반민법과 반민 특위", [
    ("1. 청산이 늦어진 까닭", "광복 뒤 친일파 청산 요구\n미군정이 총독부 관료와 경찰을 유지\n한 줄: 청산 지연은 특위가 서기 전 미군정의 유지와 관련된다", "미군정은 혼란 방지를 내세워 조선 총독부 관료와 경찰 일부를 계속 활용했습니다."),
    ("2. 제헌 국회의 법", "1948년 9월 제헌 국회가 반민족 행위 처벌법 제정\n일제의 식민 통치와 침략 전쟁 협력 행위 처벌", "반민법은 정부 수립 뒤 제헌 국회가 만든 법입니다."),
    ("3. 특위가 서다", "1948년 10월 반민족 행위 특별 조사 위원회 구성\n1949년 1월부터 조사·체포 본격화", "반민 특위는 반민법에 따라 친일 혐의자를 조사한 제헌 국회 산하 위원회입니다."),
    ("4. 반공이라는 벽", "이승만 정부가 반공을 앞세워 특위에 비협조\n특위 활동 제한과 해산 요구", "정부는 친일 청산보다 반공을 앞세웠고, 특위 활동에 협조하지 않았습니다."),
], (["미군정=친일 관료 유지 → 청산 지연", "반민법 1948. 9. → 특위 1948. 10. → 본격 1949. 1."], ["반민법은 제헌 국회가 만들었습니다.", "이승만 정부는 특위에 비협조했습니다."]), [
    ("반민족 행위 처벌법을 제정한 곳은?", "제헌 국회", "미군정이나 좌우 합작 위원회가 아니라 제헌 국회가 1948년 9월 제정했습니다."),
])

topic(story, "HST1-422-02  특위의 좌절", [
    ("1. 소장파 의원을 겨누다", "1949년 5월부터 김약수 등 소장파 국회의원을 잇달아 구속\n반민족 행위자 처벌에 적극적이던 의원들이 주요 대상\n한 줄: 반민특위 의원 체포 사건으로만 볼 수 없다", "이문원·이구수·최태규 의원의 구속을 시작으로 김약수 국회부의장 등 소장파 의원들이 연행·구속되었습니다. 이들은 정부를 비판하고 반민족 행위자 처벌에 적극적이었습니다."),
    ("2. 남로당 지령 혐의", "남로당 지령을 받아 활동했다는 혐의\n외국군 철수·군사고문단 설치 반대 진언서가 쟁점\n국가보안법 위반 혐의로 수사·기소\n한 줄: ‘프락치’는 당시 정부가 붙인 혐의의 이름", "정부와 검찰은 의원들이 남조선노동당의 지령을 받아 국회 안에서 프락치 활동을 했다고 발표했습니다. 혐의와 재판 결과, 이후의 역사적 평가는 구분해야 합니다."),
    ("3. 반민 특위와 이어지다", "국회 프락치 사건으로 소장파 의원들이 힘을 잃음\n6월 6일 경찰의 반민 특위 사무실 습격\n7월 반민법 개정으로 공소시효를 1949년 8월 말까지 단축", "의원 구속, 경찰 습격, 법 개정이 겹치며 특위의 활동 기반이 무너졌습니다. 프락치 사건과 특위 습격 사건은 서로 다른 사건입니다."),
    ("4. 국회의 견제력이 약해지다", "소장파 의원들이 의원직을 잃거나 활동 제한\n정부를 비판·견제하던 국회의 힘 약화\n한 줄: 특위 약화와 국회 약화를 함께 낳다", "이 사건은 반민 특위뿐 아니라 이승만 정부에 대한 국회의 견제 기능도 약화시킨 정치 사건입니다."),
    ("5. 사건의 역사적 의미", "반민족 행위자 처벌의 흐름이 크게 끊김\n친일 세력의 공직·경찰 잔류와 국회 약화\n한 줄: 반공이 반민족 청산과 국회 민주주의를 누른 사례", "국회 프락치 사건은 반민 특위 습격 사건, 김구 암살 사건과 함께 1949년 6월의 정치적 공세 속에서 이해되기도 합니다."),
], (["1949.5~8 김약수 등 소장파 의원 구속·기소", "남로당 지령 혐의·국가보안법 위반 / 진언서가 쟁점", "의원 구속 → 특위 습격 → 공소시효 단축 → 특위 약화", "반민특위 약화 + 국회 견제력 약화"], ["반민특위 의원만의 사건이 아닙니다.", "프락치는 당시 정부가 제시한 혐의 표현입니다.", "특위 습격과는 별개 사건이지만 같은 약화 흐름에서 봅니다."]), [
    ("국회 프락치 사건에 대한 설명으로 알맞은 것은?", "소장파 국회의원들이 남로당 연계 혐의로 구속·기소된 사건", "특위가 프락치를 체포한 사건이 아니라, 반민족 행위자 처벌에 적극적이던 의원들이 체포된 사건입니다."),
    ("반민 특위 사무실을 습격한 세력은?", "친일 경찰", "노덕술 등 친일 경찰 검거에 반발해 경찰이 특위 사무실을 습격했습니다."),
])

topic(story, "HST1-422-03  농지 개혁", [
    ("1. 땅을 갈던 사람", "광복 당시 대다수가 소작농\n경자유전 요구", "농사짓는 사람이 땅을 소유해야 한다는 원칙입니다."),
    ("2. 유상의 길", "1949년 농지 개혁법 제정, 1950년 시행\n남쪽은 유상 매입·유상 분배", "남한의 농지 개혁은 북쪽의 무상 몰수·무상 분배와 달랐습니다."),
    ("3. 3정보와 지가 증권", "한 가구 3정보 상한\n지주에게 지가 증권으로 보상", "지가 증권은 지주에게 준 보상 문서입니다."),
    ("4. 자영농과 부담", "지주·소작제가 거의 사라지고 자영농 증가\n나눈 땅이 작고 상환 부담 존재", "남쪽은 유상으로 소유권을 이전했으며, 북쪽처럼 매매·저당을 금지한 방식은 아니었습니다."),
], (["경자유전 / 법 1949·시행 1950", "유상 매입·유상 분배·3정보·지가 증권"], ["남쪽 농지 개혁은 무상이 아닙니다.", "6·25로 개혁이 한동안 중단되고 대상이 줄었습니다."]), [
    ("농사짓는 사람이 그 땅을 가져야 한다는 원칙은?", "경자유전", "농민이 자신의 땅에서 농사짓는다는 뜻입니다."),
])

story.pop()  # remove trailing page break
OUT.parent.mkdir(parents=True, exist_ok=True)
doc = SimpleDocTemplate(str(OUT), pagesize=A4, rightMargin=15 * mm, leftMargin=15 * mm, topMargin=14 * mm, bottomMargin=19 * mm, title="고등한국사 4-2-2 식민지 잔재 청산 노력")
doc.build(story, onFirstPage=footer, onLaterPages=footer)
print(OUT)
