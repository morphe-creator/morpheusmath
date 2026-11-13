from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

OUT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath\docs\math\유리식1_유리식의_뜻과_분모_조건.docx")
BLUE = (31, 78, 121)
GRAY = (65, 65, 65)


def run_font(run, size=10.3, bold=False, color=(0, 0, 0)):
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


def fmt(p, before=0, after=5, line=1.25):
    p.paragraph_format.space_before = Pt(before)
    p.paragraph_format.space_after = Pt(after)
    p.paragraph_format.line_spacing = line


def add_text(p, value, size=10.3, bold=False, color=(0, 0, 0)):
    r = p.add_run(value)
    run_font(r, size, bold, color)


def cell_content(cell, title, value, fill):
    shade(cell, fill)
    margins(cell)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.TOP
    p = cell.paragraphs[0]
    fmt(p, after=3, line=1.22)
    add_text(p, title, 9.3, True, BLUE)
    add_text(p, "\n" + value, 10.0, False, GRAY)


def two_col(doc, left_title, left_text, right_title, right_text, fill="F1F5F8"):
    t = doc.add_table(rows=1, cols=2)
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = True
    t.rows[0].cells[0].width = Cm(5.0)
    t.rows[0].cells[1].width = Cm(10.2)
    cell_content(t.rows[0].cells[0], left_title, left_text, fill)
    cell_content(t.rows[0].cells[1], right_title, right_text, "FFFFFF")
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def heading(doc, value):
    p = doc.add_paragraph()
    fmt(p, before=11, after=5, line=1.1)
    add_text(p, value, 14, True, (0, 0, 0))


def make_grid(doc, headers, rows):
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
        add_text(p, value, 9.3, True)
    for row in rows:
        cells = t.add_row().cells
        for i, value in enumerate(row):
            margins(cells[i], 100, 120, 100, 120)
            cells[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            p = cells[i].paragraphs[0]
            fmt(p, after=0, line=1.18)
            add_text(p, value, 9.3)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def problem(doc, number, question, answer):
    two_col(doc, f"연산 문제 {number}\n문제", question, f"연산 문제 {number}\n풀이", answer, "FFF8E8")


def build():
    doc = Document()
    s = doc.sections[0]
    s.top_margin = Cm(1.6)
    s.bottom_margin = Cm(1.5)
    s.left_margin = Cm(1.7)
    s.right_margin = Cm(1.7)
    doc.styles["Normal"].font.name = "Malgun Gothic"
    doc.styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    doc.styles["Normal"].font.size = Pt(10.3)

    p = doc.add_paragraph(style="Title")
    fmt(p, after=3, line=1.0)
    add_text(p, "유리식 1", 22, True, (0, 0, 0))
    p = doc.add_paragraph()
    fmt(p, after=12, line=1.1)
    add_text(p, "유리식의 구분과 개수 세기", 12.5, True, (0, 0, 0))

    heading(doc, "유리식의 구분")
    two_col(doc, "요점", "유리식은 다항식과 분수식으로 이루어진다.\n\n유리식 = 다항식 + 분수식\n\n따라서 다항식도 유리식에 포함된다.", "정리", "“다항식은 유리식이 아닌가요?”\n\n다항식도 유리식이다. 다항식은 분모를 1로 생각하면 다항식 ÷ 다항식의 꼴로 나타낼 수 있기 때문이다. 그래서 유리식을 셀 때는 다항식과 분수식을 모두 센다.")
    make_grid(doc, ["식의 모습", "분류"], [["x² + 1", "다항식이며 유리식"], ["3x − 2", "다항식이며 유리식"], ["(x + 1)/(x − 2)", "분수식이며 유리식"], ["√x/(x + 1)", "분수 꼴이지만 유리식 아님"], ["2ˣ", "유리식 아님"]])

    heading(doc, "분수식과 다항식")
    two_col(doc, "요점", "문제에서 분수식의 개수와 다항식의 개수를 따로 묻는다면, 식이 제시된 모양을 기준으로 센다.\n\n유리식의 개수는 분수식과 다항식을 합쳐 센다.", "정리", "“그럼 한 식을 두 번 세나요?”\n\n문제에서 묻는 대상이 다르기 때문이다. 분수식의 개수는 분수 꼴만 세고, 다항식의 개수는 다항식만 센다. 유리식의 개수는 두 종류를 합친 전체 개수다.")
    two_col(doc, "개념 확인 예제\n문제", "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n① x² + 1\n② (x + 1)/(x − 2)\n③ 3x − 4\n④ √x/(x + 1)", "개념 확인 예제\n설명", "분수식은 ②로 1개, 다항식은 ①과 ③으로 2개이다.\n\n유리식은 다항식과 분수식을 합친 것이므로 ①, ②, ③으로 3개이다. ④는 분수 꼴이지만 유리식은 아니다.")

    heading(doc, "연산 문제 보기")
    problem(doc, 1, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\nx + 1, (x + 2)/(x − 1), x² − 3x, √x/(x + 1)", "분수식 2개 중 유리식인 것은 (x + 2)/(x − 1) 하나이다. 다항식은 x + 1, x² − 3x로 2개이다. 유리식은 분수식 하나와 다항식 두 개를 합쳐 3개이다.")
    problem(doc, 2, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n3, 1/(x + 1), 2x² + 1, (x² − 1)/(x − 3), 2ˣ", "분수식은 1/(x + 1), (x² − 1)/(x − 3)으로 2개이다. 다항식은 3, 2x² + 1로 2개이다. 유리식은 4개이다. 2ˣ는 유리식이 아니다.")
    problem(doc, 3, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n(x − 1)/(x + 1), x³, 5x − 2, √(x + 2), 1/(x − 4), x² + x + 1", "분수식은 첫 번째와 다섯 번째로 2개이다. 다항식은 x³, 5x − 2, x² + x + 1로 3개이다. 유리식은 2 + 3 = 5개이다.")
    problem(doc, 4, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n0, (2x + 1)/(x − 2), x² − 4, √x, 3/(x + 5)", "분수식은 두 번째와 다섯 번째로 2개이다. 다항식은 0, x² − 4로 2개이다. 유리식은 4개이다. √x는 유리식이 아니다.")
    problem(doc, 5, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n2x + 3, (x² + 1)/(x − 1), 4x², 1/(x + 2), 3ˣ, √(x + 1)", "분수식은 두 번째와 네 번째로 2개이다. 다항식은 2x + 3, 4x²로 2개이다. 유리식은 4개이다. 3ˣ과 √(x + 1)은 유리식이 아니다.")
    problem(doc, 6, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n(x + 1)/(x − 1), x⁴ − 1, 7, √x/(x + 3), (x² − 4)/(x + 2), 2x", "분수 꼴은 첫 번째, 네 번째, 다섯 번째로 3개이다. 이 중 유리식인 분수식은 첫 번째와 다섯 번째로 2개이다. 다항식은 x⁴ − 1, 7, 2x로 3개이므로 유리식은 5개이다.")
    problem(doc, 7, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n1/(x − 2), x² + 2x + 1, (x − 3)/(x + 3), 5x, 2ˣ, √(x − 1)", "분수식은 첫 번째와 세 번째로 2개이다. 다항식은 x² + 2x + 1, 5x로 2개이다. 유리식은 4개이다.")
    problem(doc, 8, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n−2, x³ + x, (x + 4)/(x − 4), 0, √x, 5/(x + 1), 2ˣ", "분수식은 세 번째와 여섯 번째로 2개이다. 다항식은 −2, x³ + x, 0으로 3개이다. 유리식은 5개이다. √x와 2ˣ는 유리식이 아니다.")
    problem(doc, 9, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n(x² − 9)/(x + 3), x² − 9, 4x − 1, 1/(x² + 1), √(x² + 1)", "분수식은 첫 번째와 네 번째로 2개이다. 다항식은 x² − 9, 4x − 1로 2개이다. 유리식은 4개이다. √(x² + 1)은 유리식이 아니다.")
    problem(doc, 10, "다음 식에서 분수식, 다항식, 유리식의 개수를 각각 구하자.\n\n3x², (x + 2)/(x − 5), 1/(x + 1), x − 7, √x/(x − 1), 6, 2ˣ", "분수식은 두 번째, 세 번째, 다섯 번째로 3개이다. 이 중 유리식은 두 번째와 세 번째로 2개이다. 다항식은 3x², x − 7, 6으로 3개이다. 따라서 유리식은 2 + 3 = 5개이다.")

    heading(doc, "정답 정리")
    two_col(doc, "문제", "1  2  3  4  5\n6  7  8  9  10", "정답", "1. 분수식 2, 다항식 2, 유리식 3\n2. 2, 2, 4\n3. 2, 3, 5\n4. 2, 2, 4\n5. 2, 2, 4\n6. 2, 3, 5\n7. 2, 2, 4\n8. 2, 3, 5\n9. 2, 2, 4\n10. 분수식 3, 다항식 3, 유리식 5")

    footer = s.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    fmt(footer, after=0, line=1.0)
    add_text(footer, "고등 연산학습소  ·  유리식 1", 8.2, False, (100, 100, 100))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(OUT)
    print(str(OUT))


if __name__ == "__main__":
    build()
