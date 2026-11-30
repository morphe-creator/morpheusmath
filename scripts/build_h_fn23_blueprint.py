from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs/math_operations/levels/고등/공수2_·_함수의_일반/H-FN-23_함수1_개념정리_설계원고.docx"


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


def set_table_borders(table, color="D9D9D9", size="6"):
    tbl_pr = table._tbl.tblPr
    borders = tbl_pr.first_child_found_in("w:tblBorders")
    if borders is None:
        borders = OxmlElement("w:tblBorders")
        tbl_pr.append(borders)
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        tag = qn(f"w:{edge}")
        node = borders.find(tag)
        if node is None:
            node = OxmlElement(f"w:{edge}")
            borders.append(node)
        node.set(qn("w:val"), "single")
        node.set(qn("w:sz"), size)
        node.set(qn("w:space"), "0")
        node.set(qn("w:color"), color)


def set_cell_text(cell, text, bold=False, color="000000", size=10.5):
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.line_spacing = 1.18
    run = p.add_run(text)
    run.bold = bold
    run.font.name = "Malgun Gothic"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    run.font.size = Pt(size)
    run.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    set_cell_margins(cell)


def add_table(doc, headers, rows, widths=None):
    table = doc.add_table(rows=1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = True
    set_table_borders(table)
    for i, header in enumerate(headers):
        set_cell_text(table.rows[0].cells[i], header, bold=True, color="FFFFFF", size=10)
        set_cell_shading(table.rows[0].cells[i], "365F91")
    for row_index, row in enumerate(rows):
        cells = table.add_row().cells
        for i, value in enumerate(row):
            set_cell_text(cells[i], value, size=9.5)
            if row_index % 2 == 1:
                set_cell_shading(cells[i], "F3F6FA")
    if widths:
        for row in table.rows:
            for i, width in enumerate(widths):
                row.cells[i].width = Inches(width)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)
    return table


def add_bullet(doc, text, level=0):
    p = doc.add_paragraph(style="List Bullet" if level == 0 else "List Bullet 2")
    p.paragraph_format.space_after = Pt(3)
    p.paragraph_format.line_spacing = 1.18
    p.add_run(text)
    return p


def add_body(doc, text, bold_lead=None):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.28
    if bold_lead and text.startswith(bold_lead):
        p.add_run(bold_lead).bold = True
        p.add_run(text[len(bold_lead):])
    else:
        p.add_run(text)
    return p


def add_heading(doc, text, level=1):
    p = doc.add_heading(text, level=level)
    p.paragraph_format.keep_with_next = True
    return p


def page_break(doc):
    doc.add_page_break()


doc = Document()
section = doc.sections[0]
section.top_margin = Inches(0.65)
section.bottom_margin = Inches(0.65)
section.left_margin = Inches(0.72)
section.right_margin = Inches(0.72)

styles = doc.styles
normal = styles["Normal"]
normal.font.name = "Malgun Gothic"
normal._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
normal.font.size = Pt(10.5)
normal.font.color.rgb = RGBColor(0, 0, 0)
normal.paragraph_format.space_after = Pt(5)
normal.paragraph_format.line_spacing = 1.25
for name, size, color in (("Title", 22, "000000"), ("Heading 1", 15, "000000"), ("Heading 2", 12, "000000"), ("Heading 3", 10.5, "000000")):
    style = styles[name]
    style.font.name = "Malgun Gothic"
    style._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    style.font.size = Pt(size)
    style.font.color.rgb = RGBColor.from_string(color)
    style.font.bold = True

title = doc.add_paragraph(style="Title")
title.alignment = WD_ALIGN_PARAGRAPH.LEFT
title.add_run("고등 함수의 정의 개념정리 설계 원고")
sub = doc.add_paragraph()
sub.paragraph_format.space_after = Pt(14)
sub.add_run("H-FN-23 함수1  개념 설명과 예제 연습의 기준 원고").bold = True

add_body(doc, "이 원고는 함수의 정의를 처음 배우는 학습자가 그래프와 대응 모형을 관찰하고, 말로 판단한 뒤, 식과 구간 조건으로 확장하도록 설계한 기준 문서입니다. 앱의 오른쪽 탭, 예제연습, 정식 문제, Word 문서를 같은 개념 기준으로 맞추는 데 사용합니다.")
add_heading(doc, "설계 원칙", 1)
add_bullet(doc, "수식을 먼저 제시하지 않고 입력 x에서 무엇이 일어나는지 말로 확인한다.")
add_bullet(doc, "함수의 조건과 일대일함수의 조건을 분리한다.")
add_bullet(doc, "정의역과 공역이 주어졌을 때만 함수 여부를 최종 판단한다.")
add_bullet(doc, "그래프는 오른쪽 탭에서 충분한 크기로 전환하고, 좌표·끝점·정의역을 함께 표시한다.")
add_bullet(doc, "예제연습은 성취도 점수에 포함하지 않고 이해를 위한 단계로 둔다.")

add_heading(doc, "전체 학습 흐름", 1)
add_table(doc, ["단계", "학습자 경험", "앱 구성"], [
    ["1 개념 보기", "x가 y를 선택하는 장면을 본다", "왼쪽 요점 · 오른쪽 설명"],
    ["2 탭 확인", "설명과 그래프를 번갈아 본다", "설명 · 그래프 · 대응 모형 탭"],
    ["3 예제연습", "풀이를 읽고 같은 유형을 따라 한다", "예제 1 · 예제 2 · 직접 판단"],
    ["4 정식 연습", "새로운 문항을 스스로 판단한다", "기존 유형별 10문항"],
    ["5 오답 복습", "틀린 이유를 말로 다시 확인한다", "오답 해설과 관련 예제 연결"],
], widths=[1.05, 3.15, 2.65])

page_break(doc)
add_heading(doc, "페이지 1 함수의 조건", 1)
add_heading(doc, "요점정리", 2)
add_body(doc, "함수의 조건: 정의역 X의 각 원소 x는 공역 Y의 원소를 정확히 하나씩 선택한다.")
add_body(doc, "x가 선택하지 않으면 함수가 아니고, x가 두 개 이상의 y를 선택해도 함수가 아니다. 여러 x가 같은 y를 선택하거나, 공역의 일부 y가 선택받지 않아도 함수일 수 있다.")
add_heading(doc, "오른쪽 탭 구성", 2)
add_table(doc, ["탭", "보여줄 내용", "판정 포인트"], [
    ["일차함수", "x축의 어느 x에서 출발해도 직선과 한 번 만남", "x마다 y 하나"],
    ["이차함수", "y=x²에서 x=1과 x=−1이 모두 y=1을 선택", "여러 x가 같은 y를 골라도 함수"],
    ["원", "x=3에서 y=4와 y=−4가 함께 나타남", "한 x에 y가 둘이면 함수 아님"],
    ["세로선 검사", "세로선을 움직여 그래프와 만나는 횟수 확인", "한 x에서 점 하나인지 확인"],
], widths=[1.15, 4.1, 1.6])
add_heading(doc, "예제연습", 2)
add_heading(doc, "예제 1  기본 조건", 3)
add_body(doc, "문제: 정의역의 x=1, 2, 3이 각각 y=5, 5, 7을 선택합니다. 함수일까요?")
add_body(doc, "풀이: 1은 5 하나, 2도 5 하나, 3은 7 하나를 선택합니다. 서로 다른 x가 같은 y를 선택하는 것은 허용됩니다. 모든 x가 정확히 하나의 y를 선택하므로 함수입니다. 다만 일대일함수는 아닙니다.")
add_heading(doc, "예제 2  함수가 아닌 대응", 3)
add_body(doc, "문제: x=2가 y=1과 y=4를 동시에 선택합니다. 함수일까요?")
add_body(doc, "풀이: 하나의 x에서 y가 두 개 나오면 x 하나에 출력이 하나로 정해지지 않습니다. 따라서 함수가 아닙니다.")
add_heading(doc, "직접 판단", 3)
add_body(doc, "1은 a, 2는 b, 3은 대응하지 않습니다. 함수일까요? 정답은 함수가 아닙니다. 정의역의 3이 선택할 y가 없기 때문입니다.")

page_break(doc)
add_heading(doc, "페이지 2 정의역 공역 치역", 1)
add_heading(doc, "요점정리", 2)
add_table(doc, ["용어", "쉬운 설명", "확인 질문"], [
    ["정의역", "입력으로 허용한 x의 집합", "어떤 x를 넣을 수 있는가?"],
    ["공역", "출력이 속하도록 미리 정한 y의 집합", "출력은 어느 집합에 들어가야 하는가?"],
    ["치역", "실제로 나온 y의 집합", "실제로 선택받은 y는 무엇인가?"],
], widths=[1.2, 3.55, 2.1])
add_heading(doc, "오른쪽 탭 구성", 2)
add_table(doc, ["탭", "내용"], [
    ["대응 모형 1", "모든 x가 하나씩 선택하는 함수"],
    ["대응 모형 2", "한 x가 두 y를 선택하는 함수 아님"],
    ["대응 모형 3", "어떤 x가 선택하지 않는 함수 아님"],
    ["대응 모형 4", "여러 x가 같은 y를 선택하는 함수"],
    ["대응 모형 5", "공역 일부가 선택받지 않는 함수"],
], widths=[1.55, 5.3])
add_heading(doc, "예제연습", 2)
add_heading(doc, "예제 1  세 집합 읽기", 3)
add_body(doc, "문제: X={1,2,3}, Y={a,b,c,d}, 1→a, 2→a, 3→c일 때 정의역, 공역, 치역을 말해 봅니다.")
add_body(doc, "풀이: 입력으로 허용한 x가 1, 2, 3이므로 정의역은 X={1,2,3}입니다. 출력 후보 전체가 a, b, c, d이므로 공역은 Y={a,b,c,d}입니다. 실제로 선택받은 값은 a와 c뿐이므로 치역은 {a,c}입니다.")
add_heading(doc, "예제 2  공역을 다 채우지 않아도 되는 이유", 3)
add_body(doc, "문제: 공역이 {1,2,3,4}이고 치역이 {1,3}이면 함수가 될 수 있을까요?")
add_body(doc, "풀이: 함수의 조건은 각 x에 y가 정확히 하나 정해지는 것입니다. 공역의 모든 값이 선택받아야 하는 것은 아닙니다. 따라서 치역이 공역보다 작아도 함수가 될 수 있습니다.")
add_heading(doc, "직접 판단", 3)
add_body(doc, "정의역 {1,2,3}, 공역 {0,1}에서 1→0, 2→1, 3→0입니다. 함수이며, 치역은 {0,1}입니다.")

page_break(doc)
add_heading(doc, "페이지 3 함수식과 정의역", 1)
add_heading(doc, "요점정리", 2)
add_body(doc, "함수식은 x를 넣었을 때 y가 하나로 정해지는지 확인합니다. 단, 정의역과 공역이 함께 주어졌다면 넣을 수 있는 x의 범위와 출력 y가 공역에 들어가는지도 확인해야 합니다.")
add_heading(doc, "오른쪽 탭 구성", 2)
add_table(doc, ["탭", "예시", "설명"], [
    ["일차식", "y=2x+1", "허용된 모든 x에서 y가 하나"],
    ["이차식", "y=x²", "서로 다른 x가 같은 y를 가져도 함수"],
    ["제곱근식", "y=√x", "x≥0에서만 값이 정해짐"],
    ["유리식", "y=1/x", "x=0에서는 값이 정해지지 않음"],
    ["두 값이 나오는 식", "y²=x+1", "x>−1에서 y가 두 개"],
], widths=[1.35, 1.8, 3.7])
add_heading(doc, "예제연습", 2)
add_heading(doc, "예제 1  정의역이 정해진 식", 3)
add_body(doc, "문제: 정의역이 {−1,0,2}이고 f(x)=x²일 때 치역은 무엇일까요?")
add_body(doc, "풀이: 정의역에 있는 값만 차례로 넣습니다. f(−1)=1, f(0)=0, f(2)=4입니다. 실제로 나온 값만 모으면 치역은 {0,1,4}입니다.")
add_heading(doc, "예제 2  유리식", 3)
add_body(doc, "문제: y=1/x는 모든 실수에서 함수일까요?")
add_body(doc, "풀이: x=0이면 1/0이 되어 값이 정의되지 않습니다. 정의역을 x≠0인 실수로 정하면 허용된 모든 x에 y가 하나씩 정해집니다. 따라서 그 정의역에서는 함수입니다.")
add_heading(doc, "예제 3  공역까지 확인하기", 3)
add_body(doc, "문제: 정의역이 실수 전체, 공역이 음이 아닌 실수이고 f(x)=x²이면 함수일까요?")
add_body(doc, "풀이: 모든 실수 x에서 x²은 음이 아닌 값입니다. 출력이 공역 안에 들어가고 x마다 값이 하나이므로 함수입니다.")

page_break(doc)
add_heading(doc, "페이지 4 그래프에서 함수 판정", 1)
add_heading(doc, "요점정리", 2)
add_body(doc, "그래프에 세로선을 그었을 때, 정의역에 포함된 각 x에서 그래프와 만나는 점이 정확히 하나이면 함수입니다. y축 방향에 빈 구간이 있어도 함수의 조건에는 문제가 없지만, 그 구간은 치역에 포함되지 않습니다.")
add_heading(doc, "오른쪽 탭 구성", 2)
add_table(doc, ["탭", "그래프", "설명에 반드시 표시할 것"], [
    ["그래프 1", "직선", "정의역, 세로선 한 번"],
    ["그래프 2", "y=x²", "여러 x가 같은 y를 가짐"],
    ["그래프 3", "원", "한 x에서 y 두 개"],
    ["그래프 4", "y=|x| 또는 계단", "꺾이거나 끊겨도 x마다 y 하나"],
    ["그래프 5", "y=√x", "정의역 x≥0, 치역 y≥0"],
    ["그래프 6", "y=1/x", "정의역 x≠0, x=0의 빈자리"],
], widths=[1.05, 1.75, 4.05])
add_heading(doc, "예제연습", 2)
add_heading(doc, "예제 1  세로선 검사", 3)
add_body(doc, "문제: 원의 그래프에 세로선을 움직이면 어떤 x에서 두 점을 만납니다. 함수일까요?")
add_body(doc, "풀이: 그 x 하나에 위쪽 y와 아래쪽 y가 함께 있습니다. 하나의 x에 y가 두 개이므로, 원 전체는 y를 x의 함수로 나타내지 못합니다.")
add_heading(doc, "예제 2  빈 구간의 의미", 3)
add_body(doc, "문제: 그래프가 x=0에서 끊겨 있고 정의역이 모든 실수로 주어졌습니다. 함수일까요?")
add_body(doc, "풀이: 정의역에 x=0이 포함되어 있는데 그래프 위에 대응하는 y가 없습니다. 따라서 함수가 아닙니다. 반대로 정의역을 x≠0으로 제한하면 이 빈자리는 함수 조건을 어기지 않습니다.")
add_heading(doc, "예제 3  y축의 빈 구간", 3)
add_body(doc, "문제: 그래프의 치역에 y=2부터 y=4 사이가 비어 있습니다. 이것만으로 함수가 아닐까요?")
add_body(doc, "풀이: 함수는 모든 y를 사용할 필요가 없습니다. 각 x에서 y가 하나씩 정해지는지만 확인합니다. 따라서 y축의 빈 구간만으로는 함수가 아니라고 할 수 없습니다.")

page_break(doc)
add_heading(doc, "페이지 5 제한된 정의역과 공역", 1)
add_heading(doc, "요점정리", 2)
add_body(doc, "정의역이 D, 공역이 C로 제한되어 있다면 D에 속하는 x만 보고, 그 x에서 나온 y가 C 안에 들어가는지 확인합니다. 그래프 전체가 아니라 주어진 정의역과 공역의 범위 안에서 함수인지 판단합니다.")
add_heading(doc, "오른쪽 탭 구성", 2)
add_table(doc, ["탭", "판정 대상", "결론"], [
    ["그래프 1", "D 안의 모든 x에 y 하나, 출력이 C 안", "올바른 함수"],
    ["그래프 2", "일부 y가 C에서 선택받지 않음", "그래도 함수"],
    ["그래프 3", "D 안의 한 x에서 y 두 개", "함수 아님"],
    ["그래프 4", "D 안의 어떤 x에 대응하는 y 없음", "함수 아님"],
], widths=[1.05, 4.35, 1.45])
add_heading(doc, "예제연습", 2)
add_heading(doc, "예제 1  정의역 제한으로 함수가 되는 경우", 3)
add_body(doc, "문제: y=1/x에서 정의역을 x≠0인 실수로 제한하고 공역을 실수 전체로 정했습니다. 함수일까요?")
add_body(doc, "풀이: 정의역에서 x=0을 제외했으므로 분모가 0이 되는 입력이 없습니다. 허용된 모든 x에 y가 하나씩 정해지고, 그 값은 실수입니다. 따라서 함수입니다.")
add_heading(doc, "예제 2  공역 제한 때문에 함수가 아닌 경우", 3)
add_body(doc, "문제: 정의역은 실수 전체, 공역은 음의 실수 전체, 식은 f(x)=x²입니다. 함수일까요?")
add_body(doc, "풀이: x=1을 넣으면 y=1이 나옵니다. 그런데 1은 음의 실수가 아니므로 공역에 들어가지 않습니다. 이 정의역과 공역으로는 함수가 아닙니다. 공역을 음이 아닌 실수로 바꾸면 함수가 됩니다.")
add_heading(doc, "예제 3  구간식의 빈틈과 겹침", 3)
add_body(doc, "문제: x<0에서는 x+1, x≥0에서는 2x로 정한 구간식은 함수일까요?")
add_body(doc, "풀이: 두 구간은 겹치지 않고 모든 실수를 빠짐없이 나눕니다. 그래서 모든 x가 정확히 하나의 식에 들어갑니다. 함수입니다. 반대로 x≤0과 x≥−1처럼 겹치는 구간에서 두 식의 값이 다르면 함수가 아닙니다.")

page_break(doc)
add_heading(doc, "예제연습 운영안", 1)
add_body(doc, "예제연습은 정식 문제를 풀기 전에 학습자가 판정 언어를 익히는 단계입니다. 정답 번호를 빠르게 고르는 것보다, 함수인지 아닌지를 한 문장으로 설명하는 것을 목표로 합니다.")
add_table(doc, ["예제 단계", "화면 행동", "해설 방식"], [
    ["예제 1", "문제와 풀이를 함께 표시", "핵심 문장과 관찰 순서를 색으로 구분"],
    ["예제 2", "정답을 고른 뒤 풀이 확인", "왜 맞고 다른 판단은 왜 틀렸는지 설명"],
    ["직접 판단", "그래프 또는 대응 모형을 보고 말로 판단", "정답보다 판정 근거를 먼저 보여줌"],
], widths=[1.3, 2.75, 2.8])
add_heading(doc, "해설 문장 규칙", 2)
add_bullet(doc, "‘x마다 y가 하나’라는 판정 문장을 먼저 제시한다.")
add_bullet(doc, "그 다음 그래프, 화살표, 식 중 무엇을 확인했는지 말한다.")
add_bullet(doc, "정의역·공역 조건이 있으면 그 범위를 반드시 다시 언급한다.")
add_bullet(doc, "‘그래프가 곡선이라서’, ‘y가 중복되어서’처럼 잘못된 이유는 직접 반박한다.")
add_bullet(doc, "수식 계산은 필요한 만큼만 쓰고, 계산 결과가 함수 조건과 어떻게 연결되는지 설명한다.")

add_heading(doc, "검수 체크리스트", 2)
add_table(doc, ["검수 항목", "통과 기준"], [
    ["개념 정확성", "각 x에 공역의 원소가 정확히 하나 대응한다는 정의가 유지된다."],
    ["유형 연결", "연습문제의 20개 그래프 유형이 개념 또는 예제에 모두 등장한다."],
    ["그래프 정확성", "축, 눈금, 끝점, 구간, 점근선이 문제 설명과 일치한다."],
    ["문장 이해도", "수식 없이도 함수 여부를 말로 설명할 수 있다."],
    ["탭 동작", "설명과 그래프를 전환해도 본문이 잘리지 않고 그래프가 충분히 크다."],
    ["문항 연계", "예제의 판정 기준과 정식 문제의 정답 및 해설이 일치한다."],
    ["문서 동기화", "앱 개념, 연습문제, Word 원고가 같은 정의역·공역·치역 표현을 사용한다."],
], widths=[1.55, 5.3])

add_heading(doc, "다음 구현 순서", 2)
add_body(doc, "첫 구현에서는 페이지 1과 페이지 2의 대응 모형 탭을 먼저 만들고, 5개 예제연습을 연결합니다. 그 다음 그래프 렌더러를 좌표와 끝점까지 검증한 뒤 페이지 4와 페이지 5의 그래프 탭을 확장합니다. 마지막으로 정식 20개 그래프 문제를 예제 기준과 대조해 통합 검수합니다.")

doc.core_properties.title = "고등 함수의 정의 개념정리 설계 원고"
doc.core_properties.subject = "H-FN-23 함수의 정의 개념 설명과 예제 연습 설계"
doc.core_properties.author = "MorpheusMath"
doc.save(OUT)
print(OUT)
