from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

OUT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath\docs\math\유리식1_유리식의_뜻과_분모_조건.docx")
BLUE = (31, 78, 121)
GRAY = (75, 75, 75)


def font(run, size=10.2, bold=False, color=(0, 0, 0)):
    run.font.name = "Malgun Gothic"
    rpr = run._element.get_or_add_rPr()
    for key in ("ascii", "hAnsi", "eastAsia"):
        rpr.rFonts.set(qn(f"w:{key}"), "Malgun Gothic")
    run.font.size = Pt(size)
    run.bold = bold
    run.font.color.rgb = RGBColor(*color)


def shade(cell, fill):
    tcpr = cell._tc.get_or_add_tcPr()
    shd = tcpr.find(qn("w:shd"))
    if shd is None:
        shd = OxmlElement("w:shd")
        tcpr.append(shd)
    shd.set(qn("w:fill"), fill)


def margins(cell, top=130, start=160, bottom=130, end=160):
    tcpr = cell._tc.get_or_add_tcPr()
    mar = tcpr.first_child_found_in("w:tcMar")
    if mar is None:
        mar = OxmlElement("w:tcMar")
        tcpr.append(mar)
    for side, value in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = mar.find(qn(f"w:{side}"))
        if node is None:
            node = OxmlElement(f"w:{side}")
            mar.append(node)
        node.set(qn("w:w"), str(value))
        node.set(qn("w:type"), "dxa")


def para(p, before=0, after=5, line=1.28):
    p.paragraph_format.space_before = Pt(before)
    p.paragraph_format.space_after = Pt(after)
    p.paragraph_format.line_spacing = line


def text(p, value, size=10.2, bold=False, color=(0, 0, 0)):
    r = p.add_run(value)
    font(r, size, bold, color)
    return r


def cell_text(cell, label, value, fill=None):
    if fill:
        shade(cell, fill)
    margins(cell)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.TOP
    p = cell.paragraphs[0]
    para(p, after=3, line=1.22)
    text(p, label, 9.4, True, BLUE)
    text(p, "\n" + value, 10.0, False, GRAY)


def two_column(doc, left_title, left_text, right_title, right_text, fill="F7F9FB"):
    t = doc.add_table(rows=1, cols=2)
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = True
    cells = t.rows[0].cells
    cells[0].width = Cm(5.0)
    cells[1].width = Cm(10.2)
    cell_text(cells[0], left_title, left_text, fill)
    cell_text(cells[1], right_title, right_text, "FFFFFF")
    doc.add_paragraph().paragraph_format.space_after = Pt(0)
    return t


def section_heading(doc, value):
    p = doc.add_paragraph()
    para(p, before=11, after=5, line=1.1)
    text(p, value, 14, True, (0, 0, 0))


def body(doc, value):
    p = doc.add_paragraph()
    para(p, after=6)
    text(p, value)


def example_pair(doc, concept_problem, concept_dialogue, calc_problem, calc_dialogue):
    two_column(doc, "개념 확인 예제\n문제", concept_problem, "개념 확인 예제\n설명", concept_dialogue, "F1F5F8")
    two_column(doc, "연산 예제\n문제", calc_problem, "연산 예제\n설명", calc_dialogue, "FFF8E8")


def simple_table(doc, headers, rows):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(headers):
        c = t.rows[0].cells[i]
        shade(c, "D9EAF7")
        margins(c, 100, 120, 100, 120)
        p = c.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        para(p, after=0, line=1.15)
        text(p, h, 9.3, True)
    for row in rows:
        cs = t.add_row().cells
        for i, v in enumerate(row):
            margins(cs[i], 100, 120, 100, 120)
            cs[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            p = cs[i].paragraphs[0]
            para(p, after=0, line=1.18)
            text(p, v, 9.3)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def build():
    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Cm(1.6)
    sec.bottom_margin = Cm(1.5)
    sec.left_margin = Cm(1.7)
    sec.right_margin = Cm(1.7)
    doc.styles["Normal"].font.name = "Malgun Gothic"
    doc.styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    doc.styles["Normal"].font.size = Pt(10.2)

    p = doc.add_paragraph(style="Title")
    para(p, after=3, line=1.0)
    text(p, "유리식 1", 22, True, (0, 0, 0))
    p = doc.add_paragraph()
    para(p, after=12, line=1.1)
    text(p, "유리식의 뜻과 분모 조건", 12.5, True, (0, 0, 0))

    body(doc, "이번 단원은 식을 계산하기 전에 지켜야 할 기본 약속을 익히는 시간이다. 왼쪽에서는 오늘 기억할 요점과 문제를 확인하고, 오른쪽에서는 그 이유를 대화하듯 정리한다.")
    two_column(doc, "오늘의 요점", "유리식은 다항식과 다항식의 나눗셈으로 나타낸 식이다.\n\n분자는 0이어도 되지만 분모는 0이 되면 안 된다.", "오늘의 정리", "“분모부터 확인하자.” 이 한 문장을 기억하면 유리식의 첫 단계를 놓치지 않는다. 그래프와 점근선은 이후 내용으로 미룬다.", "F1F5F8")

    section_heading(doc, "유리식의 뜻")
    two_column(doc, "요점", "두 다항식의 나눗셈으로 나타낼 수 있는 식을 유리식이라고 한다. 상수도 다항식이므로 3 = 3/1도 유리식이다.", "정리", "“문자가 들어갔는지보다 어떤 꼴인지가 중요해요.”\n맞다. 분자와 분모가 다항식이면 유리식으로 볼 수 있다. 다만 분모가 0이 되는 값은 사용할 수 없다.", "F1F5F8")
    example_pair(doc,
        "(x + 1)/(x − 2)는 유리식인가?\n\n√(x + 1)는 유리식인가?",
        "첫 번째 식은 분자와 분모가 모두 다항식이므로 유리식이다. 두 번째 식은 문자가 근호 안에 있어 다항식의 나눗셈 꼴이 아니므로 유리식이 아니다.",
        "x = 3일 때 (x + 1)/(x − 2)의 값을 구해 보자.",
        "분모부터 본다. 3 − 2 = 1이므로 계산할 수 있다.\n(3 + 1)/(3 − 2) = 4/1 = 4이다.")

    section_heading(doc, "분자와 분모")
    two_column(doc, "요점", "분수의 위가 분자, 아래가 분모다. 유리식에서는 분모가 나눗셈을 할 수 있는지 결정한다.", "정리", "“분자는 결과를 만드는 재료이고, 분모는 계산 가능 여부를 알려 주는 문지기예요.”\n그래서 분자를 바로 계산하기보다 분모를 먼저 살펴야 한다.", "F1F5F8")
    example_pair(doc,
        "(2x + 3)/(x − 1)에서 분자와 분모를 각각 말해 보자.",
        "분자는 2x + 3, 분모는 x − 1이다. 아래에 있는 분모가 0이 되는 값이 있는지도 함께 확인한다.",
        "x = 1일 때 (2x + 3)/(x − 1)을 계산할 수 있는가?",
        "분모가 1 − 1 = 0이 된다. 따라서 이 값은 계산할 수 없고, x = 1은 사용할 수 없다.")

    section_heading(doc, "0으로 나눌 수 없는 이유")
    two_column(doc, "요점", "0/1 = 0이지만 1/0은 정의되지 않는다. 0/0도 정의되지 않는다.", "정리", "“0으로 나누면 왜 안 되나요?”\n나눗셈은 곱셈의 반대 연산이다. 1/0을 어떤 수라고 하면 0에 그 수를 곱해 1이 되어야 하는데, 0을 곱한 결과는 언제나 0이다. 그래서 정할 수 없다.", "F1F5F8")
    simple_table(doc, ["식", "결과", "판단"], [["0/1", "0", "분모가 0이 아니다"], ["1/0", "정의되지 않음", "분모가 0이다"], ["0/0", "정의되지 않음", "분모가 0이다"]])
    example_pair(doc,
        "다음 중 값이 0인 것과 정의되지 않는 것을 구분해 보자.\n0/5, 5/0, 0/0",
        "0/5만 값이 0이다. 나머지는 분모가 0이므로 정의되지 않는다. 1/0을 ‘무한대’라고 답하지 않도록 주의한다.",
        "계산해 보자. 0/7, 7/0, 0/0",
        "0/7 = 0이다. 7/0과 0/0은 모두 계산할 수 없다.\n공통점은 분모가 0이라는 것이다.")

    section_heading(doc, "분모 조건")
    two_column(doc, "요점", "문자가 들어 있는 유리식은 분모가 0이 되지 않도록 값의 범위를 제한한다. 이것을 분모 조건이라고 한다.", "정리", "“분모가 0이 되는 값만 빼면 되나요?”\n그렇다. 예를 들어 x − 2가 분모라면 x = 2만 제외하여 x ≠ 2라고 쓴다.", "F1F5F8")
    simple_table(doc, ["유리식", "분모가 0이 되는 값", "분모 조건"], [["(x + 1)/(x − 2)", "x = 2", "x ≠ 2"], ["3/x", "x = 0", "x ≠ 0"], ["(x² − 4)/(x + 2)", "x = −2", "x ≠ −2"]])
    example_pair(doc,
        "(x² + 1)/(x + 4)의 분모 조건을 말해 보자.",
        "분모 x + 4가 0이 되지 않아야 한다. x + 4 = 0이면 x = −4이므로 분모 조건은 x ≠ −4이다.",
        "x = −4와 x = 1을 각각 대입할 수 있는지 판단해 보자.",
        "x = −4이면 분모가 0이 되어 사용할 수 없다. x = 1이면 분모가 5이므로 대입할 수 있다.")

    section_heading(doc, "유리식인지 판단하기")
    two_column(doc, "요점", "근호, 지수, 삼각함수 안에 문자가 있다고 해서 모두 유리식이 되는 것은 아니다. 분자와 분모가 다항식인지 확인한다.", "정리", "“분모만 다항식이면 되나요?”\n아니다. 분자와 분모가 모두 다항식이어야 한다. 예를 들어 √x/(x + 1)은 분모는 다항식이지만 분자가 다항식이 아니므로 유리식이 아니다.", "F1F5F8")
    example_pair(doc,
        "다음 식이 유리식인지 판단해 보자.\n(x² + 1)/(x − 1), √x/(x + 1), 2ˣ",
        "첫 번째 식만 유리식이다. 나머지는 문자가 근호 안이나 지수에 있어 다항식의 나눗셈 꼴이 아니다.",
        "x = 2일 때 (x² + 1)/(x − 1)의 값을 구해 보자.",
        "분모 2 − 1은 0이 아니므로 계산할 수 있다.\n(2² + 1)/(2 − 1) = 5/1 = 5이다.")

    section_heading(doc, "약분할 때 이어지는 조건")
    two_column(doc, "요점", "약분한 뒤 식이 간단해져도 처음 유리식의 분모 조건은 남아 있다.", "정리", "“(x² − 4)/(x + 2)를 약분하면 x − 2인데, x = −2도 가능한가요?”\n처음 식의 분모가 0이 되므로 불가능하다. 약분은 식을 간단히 보이는 방법이지, 처음에 제외한 값을 되살리는 방법은 아니다.", "F1F5F8")
    example_pair(doc,
        "(x² − 4)/(x + 2)의 분모 조건과 약분 결과를 써 보자.",
        "x² − 4 = (x − 2)(x + 2)이므로 x + 2를 약분하면 x − 2가 된다. 그러나 처음 분모 때문에 x ≠ −2라는 조건은 그대로 남는다.",
        "x = −2와 x = 2에서 원래 식을 계산할 수 있는지 비교해 보자.",
        "x = −2는 분모가 0이므로 계산할 수 없다. x = 2는 분모 4이므로 계산할 수 있고, 결과는 0이다.")

    section_heading(doc, "한눈에 정리")
    two_column(doc, "기억할 것", "유리식은 다항식 ÷ 다항식이다.\n0/1 = 0\n1/0과 0/0은 정의되지 않음\n문자가 들어간 분수는 분모 조건부터 확인한다.", "스스로 말해 보기", "“유리식을 보면 무엇부터 확인할까?”\n→ 분모가 0이 되는 값이 있는지 먼저 확인한다.\n\n“분자는 0이어도 될까?”\n→ 된다. 분모만 0이 아니면 된다.", "F1F5F8")

    section_heading(doc, "확인 문제")
    two_column(doc, "문제", "1. 다음 중 유리식에 ○, 아닌 식에 ×를 표시하자.\n(가) (x + 3)/(x − 1)  (나) √(x + 3)  (다) 4  (라) 2ˣ\n\n2. (x² + 1)/(x + 4)의 분모 조건은?\n\n3. 분자는 0이어도 ________지만, 분모는 0이면 ________.", "정리", "1. (가) ○, (나) ×, (다) ○, (라) ×\n2. x ≠ −4\n3. 괜찮음, 정의되지 않음\n\n마지막으로 분모 조건을 먼저 확인하는 습관을 기억하자.", "F1F5F8")

    fp = sec.footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    para(fp, after=0, line=1.0)
    text(fp, "고등 연산학습소  ·  유리식 1", 8.2, False, (100, 100, 100))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(OUT)
    print(str(OUT))


if __name__ == "__main__":
    build()
