from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor


OUT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath\docs\math\유리식1_유리식의_뜻과_분모_조건.docx")


def set_cell_shading(cell, fill):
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
    for side, value in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = tc_mar.find(qn(f"w:{side}"))
        if node is None:
            node = OxmlElement(f"w:{side}")
            tc_mar.append(node)
        node.set(qn("w:w"), str(value))
        node.set(qn("w:type"), "dxa")


def set_run_font(run, name="Malgun Gothic", size=None, bold=None, color=None):
    run.font.name = name
    run._element.get_or_add_rPr().rFonts.set(qn("w:ascii"), name)
    run._element.get_or_add_rPr().rFonts.set(qn("w:hAnsi"), name)
    run._element.get_or_add_rPr().rFonts.set(qn("w:eastAsia"), name)
    if size is not None:
        run.font.size = Pt(size)
    if bold is not None:
        run.bold = bold
    if color:
        run.font.color.rgb = RGBColor(*color)


def style_paragraph(paragraph, before=0, after=6, line=1.35):
    fmt = paragraph.paragraph_format
    fmt.space_before = Pt(before)
    fmt.space_after = Pt(after)
    fmt.line_spacing = line


def add_body(doc, text, bold_prefix=None):
    p = doc.add_paragraph()
    style_paragraph(p, after=7)
    if bold_prefix and text.startswith(bold_prefix):
        r = p.add_run(bold_prefix)
        set_run_font(r, size=10.5, bold=True)
        r2 = p.add_run(text[len(bold_prefix):])
        set_run_font(r2, size=10.5)
    else:
        r = p.add_run(text)
        set_run_font(r, size=10.5)
    return p


def add_bullet(doc, text):
    p = doc.add_paragraph(style="List Bullet")
    style_paragraph(p, after=3)
    r = p.add_run(text)
    set_run_font(r, size=10.5)
    return p


def add_heading(doc, text, level=1):
    p = doc.add_paragraph(style=f"Heading {level}")
    style_paragraph(p, before=12 if level == 1 else 8, after=5, line=1.15)
    r = p.add_run(text)
    set_run_font(r, size=15 if level == 1 else 12, bold=True, color=(31, 78, 121) if level == 1 else (45, 45, 45))
    return p


def add_callout(doc, label, text, fill="EAF2F8"):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = True
    cell = table.cell(0, 0)
    set_cell_shading(cell, fill)
    set_cell_margins(cell, top=150, start=180, bottom=150, end=180)
    p = cell.paragraphs[0]
    style_paragraph(p, after=0, line=1.3)
    r = p.add_run(label + "  ")
    set_run_font(r, size=10.5, bold=True, color=(31, 78, 121))
    r2 = p.add_run(text)
    set_run_font(r2, size=10.5)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def add_table(doc, headers, rows, widths=None):
    table = doc.add_table(rows=1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = "Table Grid"
    hdr = table.rows[0].cells
    for i, text in enumerate(headers):
        set_cell_shading(hdr[i], "D9EAF7")
        set_cell_margins(hdr[i])
        hdr[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
        p = hdr[i].paragraphs[0]
        style_paragraph(p, after=0, line=1.15)
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r = p.add_run(text)
        set_run_font(r, size=9.5, bold=True)
    for row in rows:
        cells = table.add_row().cells
        for i, text in enumerate(row):
            set_cell_margins(cells[i])
            cells[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            p = cells[i].paragraphs[0]
            style_paragraph(p, after=0, line=1.2)
            r = p.add_run(text)
            set_run_font(r, size=9.5)
    if widths:
        for row in table.rows:
            for cell, width in zip(row.cells, widths):
                cell.width = Cm(width)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)
    return table


def add_example(doc, number, question, answer):
    p = doc.add_paragraph()
    style_paragraph(p, before=6, after=2)
    r = p.add_run(f"예제 {number}  ")
    set_run_font(r, size=10.5, bold=True, color=(31, 78, 121))
    r2 = p.add_run(question)
    set_run_font(r2, size=10.5, bold=True)
    p2 = doc.add_paragraph()
    style_paragraph(p2, after=6)
    r3 = p2.add_run("풀이  ")
    set_run_font(r3, size=10.5, bold=True)
    r4 = p2.add_run(answer)
    set_run_font(r4, size=10.5)


def build():
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Cm(1.7)
    section.bottom_margin = Cm(1.6)
    section.left_margin = Cm(1.8)
    section.right_margin = Cm(1.8)

    styles = doc.styles
    styles["Normal"].font.name = "Malgun Gothic"
    styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    styles["Normal"].font.size = Pt(10.5)

    title = doc.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.LEFT
    style_paragraph(title, after=3, line=1.0)
    r = title.add_run("유리식 1")
    set_run_font(r, size=23, bold=True, color=(31, 78, 121))
    subtitle = doc.add_paragraph()
    style_paragraph(subtitle, after=15, line=1.1)
    r = subtitle.add_run("유리식의 뜻과 분모 조건")
    set_run_font(r, size=13, bold=True, color=(70, 70, 70))

    add_callout(doc, "이번 단원의 목표", "유리식이 어떤 식인지 알아보고, 분모가 0이 되면 안 되는 이유를 이해한다. 특히 0/1과 1/0을 구분하여 계산의 기준을 세운다.")

    add_heading(doc, "학습 범위", 1)
    add_body(doc, "이번 단원에서는 문자를 포함한 식을 계산하기 전에 꼭 알아야 할 기본 약속을 정리한다. 유리식의 뜻, 분자와 분모의 역할, 분모 조건을 다루며 그래프나 점근선은 여기서 다루지 않는다.")
    add_bullet(doc, "유리식은 다항식과 다항식의 나눗셈으로 나타낸 식이다.")
    add_bullet(doc, "분자는 0이어도 되지만 분모는 0이 되면 안 된다.")
    add_bullet(doc, "식에 문자가 들어 있으면 분모가 0이 되는 값을 먼저 확인한다.")

    add_heading(doc, "유리식이란 무엇인가", 1)
    add_body(doc, "유리식은 두 다항식의 나눗셈으로 나타낼 수 있는 식이다. 나누어지는 식을 분자, 나누는 식을 분모라고 부른다.")
    add_callout(doc, "정의", "분모가 0이 되지 않는다는 조건 아래에서, 다항식을 다항식으로 나눈 꼴로 나타낸 식을 유리식이라고 한다.", fill="F4F6F7")
    add_body(doc, "다항식에는 상수도 포함된다. 따라서 3은 3/1로 생각할 수 있고, 이 역시 유리식의 범위에 들어간다.")
    add_table(doc, ["식", "판단", "이유"], [
        ["(x + 1)/(x − 2)", "유리식", "분자와 분모가 모두 다항식이다."],
        ["(x² + 1)/(x − 1)", "유리식", "분자와 분모가 모두 다항식이다."],
        ["3", "유리식", "3 = 3/1로 나타낼 수 있다."],
        ["√(x + 1)", "유리식 아님", "문자가 근호 안에 있어 다항식의 나눗셈 꼴이 아니다."],
        ["2ˣ", "유리식 아님", "문자가 지수에 있어 다항식의 나눗셈 꼴이 아니다."],
    ], widths=[4.2, 3.0, 8.0])

    add_heading(doc, "분자와 분모의 역할", 1)
    add_body(doc, "분수에서 가로줄 위에 있는 식이 분자이고, 아래에 있는 식이 분모다. 예를 들어 (x + 1)/(x − 2)에서 x + 1은 분자, x − 2는 분모다.")
    add_body(doc, "분자는 전체 값의 크기를 결정하는 부분이고, 분모는 나눗셈이 가능한지 결정하는 부분이다. 그래서 유리식을 볼 때는 분자를 계산하기 전에 분모부터 확인하는 습관이 중요하다.")
    add_callout(doc, "기억할 문장", "분자는 0이어도 괜찮지만, 분모는 0이면 안 된다.", fill="FFF2CC")

    add_heading(doc, "0으로 나눌 수 없는 이유", 1)
    add_body(doc, "나눗셈은 곱셈의 반대 연산이다. a ÷ b = c라면 b × c = a가 되어야 한다. 그런데 b가 0이면 0에 어떤 수를 곱해도 결과는 항상 0이다.")
    add_body(doc, "따라서 1 ÷ 0을 어떤 수라고 정할 수 없다. 만약 1 ÷ 0 = c라고 하면 0 × c = 1이어야 하지만, 0 × c의 값은 언제나 0이기 때문이다.")
    add_table(doc, ["식", "결과", "이유"], [
        ["0/1", "0", "분모 1은 0이 아니고, 0을 1로 나눈 값은 0이다."],
        ["1/0", "정의되지 않음", "분모가 0이므로 나눗셈을 할 수 없다."],
        ["0/0", "정의되지 않음", "분모가 0이므로 나눗셈을 할 수 없다."],
        ["a/0", "정의되지 않음", "a의 값과 관계없이 분모가 0이다."],
    ], widths=[3.0, 4.0, 8.2])
    add_body(doc, "여기서 1/0을 ‘무한대’라고 쓰면 안 된다. 고등학교의 유리식 계산에서는 1/0을 값으로 정하지 않고 ‘정의되지 않음’이라고 표현한다.")

    add_heading(doc, "분모 조건 확인하기", 1)
    add_body(doc, "문자가 들어 있는 유리식에서는 분모가 0이 되지 않도록 문자의 값을 제한한다. 이 제한을 분모 조건이라고 한다.")
    add_table(doc, ["유리식", "분모가 0이 되는 값", "분모 조건"], [
        ["(x + 1)/(x − 2)", "x = 2", "x ≠ 2"],
        ["3/x", "x = 0", "x ≠ 0"],
        ["(x² − 4)/(x + 2)", "x = −2", "x ≠ −2"],
    ], widths=[5.3, 5.0, 4.9])
    add_body(doc, "분모 조건은 식을 약분한 뒤에도 처음 식에서 이어진다. 예를 들어 (x² − 4)/(x + 2)는 x = −2에서 처음부터 분모가 0이므로 사용할 수 없다. 약분하여 x − 2처럼 보이더라도 이 조건을 잊으면 안 된다.")

    add_heading(doc, "유리식과 유리함수의 관계", 1)
    add_body(doc, "유리식은 식의 종류를 말한다. 이 식을 이용해 y의 값이 x에 따라 정해지도록 나타내면 다음 단원에서 유리함수로 이어질 수 있다. 그러나 유리식 1에서는 그래프, 점근선, 정의역과 치역을 자세히 다루지 않는다. 먼저 식 자체와 분모 조건을 확실히 이해하는 것이 순서다.")

    add_heading(doc, "함께 풀어 보기", 1)
    add_example(doc, 1, "(2x + 1)/(x − 3)은 유리식인가?", "분자 2x + 1과 분모 x − 3이 모두 다항식이므로 유리식이다. 단, 분모가 0이 되지 않도록 x ≠ 3이다.")
    add_example(doc, 2, "0/5, 5/0, 0/0의 값을 각각 말해 보자.", "0/5 = 0이다. 5/0과 0/0은 분모가 0이므로 모두 정의되지 않는다.")
    add_example(doc, 3, "(x + 2)/(x − 1)에 x = 1을 대입할 수 있는가?", "대입하면 분모가 1 − 1 = 0이 된다. 따라서 x = 1은 사용할 수 없고, 분모 조건은 x ≠ 1이다.")
    add_example(doc, 4, "√x/(x + 1)은 유리식인가?", "분모 x + 1은 다항식이지만 분자 √x는 다항식이 아니다. 따라서 유리식이 아니다.")

    add_heading(doc, "자주 하는 실수", 1)
    add_bullet(doc, "0/1과 1/0을 모두 0 또는 무한대로 처리하는 실수: 분모가 0인지 먼저 확인한다.")
    add_bullet(doc, "0/0을 1로 생각하는 실수: 분모가 0이면 값은 정의되지 않는다.")
    add_bullet(doc, "약분한 뒤 분모 조건을 지우는 실수: 처음 식의 분모 조건을 끝까지 유지한다.")
    add_bullet(doc, "문자가 보이면 모두 다항식이라고 생각하는 실수: 근호, 지수, 삼각함수 안의 문자는 유리식 여부를 따져 보아야 한다.")

    add_heading(doc, "한눈에 정리", 1)
    add_callout(doc, "핵심", "유리식은 다항식 ÷ 다항식이다. 분자는 0이어도 되지만 분모는 0이 되면 안 된다. 따라서 유리식을 계산할 때는 분모 조건을 가장 먼저 확인한다.")
    add_bullet(doc, "0/1 = 0")
    add_bullet(doc, "1/0은 정의되지 않음")
    add_bullet(doc, "0/0은 정의되지 않음")
    add_bullet(doc, "(x + 1)/(x − 2)의 분모 조건은 x ≠ 2")

    add_heading(doc, "확인 문제", 1)
    add_body(doc, "1. 다음 중 유리식인 것에 ○, 아닌 것에 ×를 표시해 보자.")
    add_body(doc, "(가) (x + 3)/(x − 1)   (나) √(x + 3)   (다) 4   (라) 2ˣ")
    add_body(doc, "2. 다음 식의 분모 조건을 써 보자: (x² + 1)/(x + 4)")
    add_body(doc, "3. 빈칸에 알맞은 말을 넣어 보자: 분자는 0이어도 ________지만, 분모는 0이면 ________.")
    answer = doc.add_paragraph()
    style_paragraph(answer, before=7, after=0)
    r = answer.add_run("정답  1. (가) ○, (나) ×, (다) ○, (라) ×   2. x ≠ −4   3. 괜찮음, 정의되지 않음")
    set_run_font(r, size=9.5, color=(90, 90, 90))

    footer = section.footer
    fp = footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    style_paragraph(fp, after=0, line=1.0)
    fr = fp.add_run("고등 연산학습소  ·  유리식 1")
    set_run_font(fr, size=8.5, color=(110, 110, 110))

    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(OUT)
    print(OUT)


if __name__ == "__main__":
    build()
