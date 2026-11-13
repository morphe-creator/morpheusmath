from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

OUT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath\docs\math\유리식1_유리식의_뜻과_분모_조건.docx")
BLUE = (31, 78, 121)
GRAY = (70, 70, 70)


def set_font(run, size=10.2, bold=False, color=(0, 0, 0)):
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


def fmt(p, before=0, after=5, line=1.28):
    p.paragraph_format.space_before = Pt(before)
    p.paragraph_format.space_after = Pt(after)
    p.paragraph_format.line_spacing = line


def txt(p, value, size=10.2, bold=False, color=(0, 0, 0)):
    r = p.add_run(value)
    set_font(r, size, bold, color)


def body(doc, value):
    p = doc.add_paragraph()
    fmt(p, after=6)
    txt(p, value)


def cell_content(cell, title, value, fill):
    shade(cell, fill)
    margins(cell)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.TOP
    p = cell.paragraphs[0]
    fmt(p, after=3, line=1.22)
    txt(p, title, 9.4, True, BLUE)
    txt(p, "\n" + value, 10.0, False, GRAY)


def two_col(doc, lt, lv, rt, rv, left_fill="F1F5F8"):
    t = doc.add_table(rows=1, cols=2)
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = True
    t.rows[0].cells[0].width = Cm(5.0)
    t.rows[0].cells[1].width = Cm(10.2)
    cell_content(t.rows[0].cells[0], lt, lv, left_fill)
    cell_content(t.rows[0].cells[1], rt, rv, "FFFFFF")
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def example_pair(doc, cp, ce, op, oe):
    two_col(doc, "개념 확인 예제\n문제", cp, "개념 확인 예제\n설명", ce)
    two_col(doc, "연산 예제\n문제", op, "연산 예제\n설명", oe, "FFF8E8")


def heading(doc, value):
    p = doc.add_paragraph()
    fmt(p, before=11, after=5, line=1.1)
    txt(p, value, 14, True, (0, 0, 0))


def grid(doc, headers, rows):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, value in enumerate(headers):
        c = t.rows[0].cells[i]
        shade(c, "D9EAF7")
        margins(c, 100, 120, 100, 120)
        p = c.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        fmt(p, after=0, line=1.15)
        txt(p, value, 9.3, True)
    for row in rows:
        cells = t.add_row().cells
        for i, value in enumerate(row):
            margins(cells[i], 100, 120, 100, 120)
            cells[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            p = cells[i].paragraphs[0]
            fmt(p, after=0, line=1.18)
            txt(p, value, 9.3)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def build():
    doc = Document()
    s = doc.sections[0]
    s.top_margin = Cm(1.6)
    s.bottom_margin = Cm(1.5)
    s.left_margin = Cm(1.7)
    s.right_margin = Cm(1.7)
    doc.styles["Normal"].font.name = "Malgun Gothic"
    doc.styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    doc.styles["Normal"].font.size = Pt(10.2)

    p = doc.add_paragraph(style="Title")
    fmt(p, after=3, line=1.0)
    txt(p, "유리식 1", 22, True, (0, 0, 0))
    p = doc.add_paragraph()
    fmt(p, after=12, line=1.1)
    txt(p, "유리식의 구분과 0으로 나누기", 12.5, True, (0, 0, 0))

    body(doc, "이번 단원에서는 유리식을 복잡하게 계산하기 전에, 식의 종류를 구분하고 0으로 나누는 문제를 이해한다. 왼쪽은 요점과 문제, 오른쪽은 대화하듯 이어지는 정리와 설명이다.")
    two_col(doc, "이번 단원의 요점", "유리식인지 구분한다.\n\n0/1 = 0이다.\n\n1/0은 정의할 수 없다.", "이번 단원의 정리", "“0/1과 1/0은 모양이 비슷해 보여도 결과가 다르다.”\n\n이번 단원은 이 차이를 이해하고, 여러 식 중 유리식을 찾아내는 데 초점을 둔다.")

    heading(doc, "유리식의 구분")
    two_col(doc, "요점", "유리식은 다항식을 다항식으로 나눈 꼴로 나타낼 수 있는 식이다.\n\n다항식: 3, x + 1, x² − 2x + 1\n\n유리식: (x + 1)/(x − 2)", "정리", "“분수처럼 보이면 모두 유리식인가요?”\n\n아니다. 분수 꼴이라는 것과 유리식이라는 것은 구분해야 한다. √x/(x + 1)은 분수 꼴이지만 √x가 다항식이 아니므로 유리식은 아니다.")
    example_pair(doc, "다음 중 유리식을 골라 보자.\n① x² + 1\n② (x + 1)/(x − 2)\n③ √x/(x + 1)\n④ 2ˣ", "②가 유리식이다. ①은 다항식이고, ③은 분수 꼴이지만 유리식이 아니다. ④도 유리식이 아니다.", "다음 중 유리식을 모두 고르자.\n(x² − 1)/(x + 3), 2x − 1, √(x + 1), 1/(x − 4)", "(x² − 1)/(x + 3)과 1/(x − 4)가 유리식이다. 2x − 1은 다항식이고, √(x + 1)은 유리식이 아니다.")

    heading(doc, "0을 1로 나누기")
    two_col(doc, "요점", "0/1 = 0이다.\n\n0을 2, 5, 10처럼 0이 아닌 수로 나누어도 결과는 0이다.", "정리", "“나누어지는 수가 0이면 결과도 0인가요?”\n\n나누는 수가 0이 아니라면 그렇다. 예를 들어 0/2 = 0, 0/5 = 0이다. 여기서 중요한 것은 아래의 수가 0이 아니라는 점이다.")
    example_pair(doc, "다음 중 값이 0인 것을 골라 보자.\n① 0/2  ② 2/0  ③ 0/10  ④ 10/0", "①과 ③의 값이 0이다. ②와 ④는 0으로 나누는 식이므로 바로 다음 개념에서 따로 살펴본다.", "계산해 보자.\n0/7 + 0/3", "0/7 = 0이고 0/3 = 0이다. 따라서 0 + 0 = 0이다.")

    heading(doc, "1을 0으로 나누기")
    two_col(doc, "요점", "1/0은 정의할 수 없다.\n\n1/0.1 = 10이고, 1/0.01 = 100이다.", "정리", "“0에 가까운 수로 나누면 결과가 점점 커지네요.”\n\n맞다. 양의 수에서 0에 가까워질수록 결과가 커진다. 그렇다고 정확히 0일 때 결과를 ‘엄청 큰 수’로 정하지는 않는다. 수학에서는 1/0을 ‘정의할 수 없다’고 한다.")
    grid(doc, ["식", "결과"], [["1/1", "1"], ["1/0.1", "10"], ["1/0.01", "100"], ["1/0", "정의할 수 없음"]])
    example_pair(doc, "다음 중 정의할 수 없는 식을 고르자.\n① 0/2  ② 1/0  ③ 5/0  ④ 3/0.1", "②와 ③이다. 0으로 나누는 식은 결과를 정할 수 없다. ①은 0이고, ④는 30이다.", "1/0.001의 값을 구하고, 1/0과 비교해 보자.", "1/0.001 = 1000이다. 하지만 1/0은 1000보다 더 큰 어떤 수가 아니라, 애초에 정의할 수 없는 식이다.")

    heading(doc, "유리식 개수 세기")
    two_col(doc, "요점", "식의 종류를 섞어 놓았을 때는 각 식을 하나씩 보고 분류한다.\n\n분수 꼴인지, 유리식인지, 다항식인지 구분한다.", "정리", "“한 식을 여러 종류로 세면 안 되나요?”\n\n문제에서 무엇을 묻는지 먼저 읽는다. 여기서는 식이 제시된 모양을 기준으로 분류한다. 다항식과 분수 꼴을 먼저 나누고, 분수 꼴 중에서 유리식인지 확인한다.")
    grid(doc, ["식", "분류"], [["x² + 1", "다항식"], ["(x + 1)/(x − 2)", "분수 꼴, 유리식"], ["√x/(x + 1)", "분수 꼴, 유리식 아님"], ["2ˣ", "유리식 아님"], ["3x − 1", "다항식"]])
    example_pair(doc, "다음 식에서 분수 꼴, 유리식, 다항식의 개수를 각각 구하자.\n① x² + 1  ② (x + 1)/(x − 2)  ③ √x/(x + 1)  ④ 2ˣ  ⑤ 3x − 1", "분수 꼴은 ②와 ③으로 2개, 유리식은 ②로 1개, 다항식은 ①과 ⑤로 2개이다.", "다음 중 유리식의 개수를 구하자.\n(x − 1)/(x + 1), x², 1/(x − 2), √x, 2x + 3", "유리식은 첫 번째와 세 번째이므로 2개이다. x²와 2x + 3은 다항식이고, √x는 유리식이 아니다.")

    heading(doc, "값이 정의되지 않는 식 찾기")
    two_col(doc, "요점", "0으로 나누는 식은 정의할 수 없다.\n\n0/2처럼 0이 아닌 수로 나누는 식은 0이다.", "정리", "“큰 수가 나올 것 같은 것과, 정의할 수 없는 것은 다른가요?”\n\n다르다. 1/0.01은 100이라는 값이 있지만, 1/0은 값 자체를 정할 수 없다. 둘을 같은 방식으로 생각하지 않는다.")
    example_pair(doc, "다음 중 값이 정의되지 않는 식을 모두 고르자.\n① 0/1  ② 1/0  ③ 5/0  ④ 0/5  ⑤ 1/0.1", "②와 ③이다. ①과 ④는 0이고, ⑤는 10이다.", "다음 식의 결과를 ‘0’, ‘정의할 수 없음’, ‘계산 가능’ 중 하나로 분류하자.\n0/3, 2/0, 0/0, 4/0.2", "0/3은 0, 2/0과 0/0은 정의할 수 없음, 4/0.2는 계산 가능이다. 실제 값은 20이다.")

    heading(doc, "한눈에 정리")
    two_col(doc, "기억할 것", "0/1 = 0\n1/0 = 정의할 수 없음\n\n유리식은 다항식 ÷ 다항식으로 나타낼 수 있는 식\n\n분수 꼴이라고 모두 유리식은 아님", "스스로 설명해 보기", "“1/0은 왜 엄청 큰 수가 아닌가요?”\n\n1/0.1, 1/0.01처럼 결과가 커지는 현상과 1/0의 값을 정하는 일은 다르다. 수학에서는 1/0을 정의할 수 없다고 약속한다.")

    heading(doc, "확인 문제")
    two_col(doc, "문제", "1. 유리식을 모두 고르자.\n(x + 2)/(x − 1), √x/(x + 1), x² + 1, 1/(x − 3)\n\n2. 다음 중 정의할 수 없는 식을 고르자.\n0/4, 4/0, 1/0.01, 0/9\n\n3. 다음 식들 중 분수 꼴과 유리식의 개수를 구하자.\nx + 1, (x + 1)/(x − 2), √x/(x + 1), 2ˣ", "정리", "1. (x + 2)/(x − 1), 1/(x − 3)\n2. 4/0\n3. 분수 꼴 2개, 유리식 1개\n\n이 단원에서는 식을 구분하고, 0/1과 1/0을 구분하는 것이 핵심이다.")

    footer = s.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    fmt(footer, after=0, line=1.0)
    txt(footer, "고등 연산학습소  ·  유리식 1", 8.2, False, (100, 100, 100))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(OUT)
    print(str(OUT))


if __name__ == "__main__":
    build()
