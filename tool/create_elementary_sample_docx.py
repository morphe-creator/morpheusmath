from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor


OUT = Path('docs/초등국어_문법학습소_소단원_예시_글자와소리.docx')


def set_cell_shading(cell, fill):
    properties = cell._tc.get_or_add_tcPr()
    shading = OxmlElement('w:shd')
    shading.set(qn('w:fill'), fill)
    properties.append(shading)


def set_font(run, size=10.5, bold=False, color='000000'):
    run.font.name = '맑은 고딕'
    run._element.rPr.rFonts.set(qn('w:ascii'), 'Malgun Gothic')
    run._element.rPr.rFonts.set(qn('w:hAnsi'), 'Malgun Gothic')
    run._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.color.rgb = RGBColor.from_string(color)


def add_text(doc, text='', size=10.5, bold=False, color='000000', space_after=5):
    paragraph = doc.add_paragraph()
    paragraph.paragraph_format.space_after = Pt(space_after)
    paragraph.paragraph_format.line_spacing = 1.35
    run = paragraph.add_run(text)
    set_font(run, size, bold, color)
    return paragraph


def add_heading(doc, text, level=1):
    paragraph = doc.add_paragraph(style=f'Heading {level}')
    paragraph.paragraph_format.space_before = Pt(12 if level == 1 else 8)
    paragraph.paragraph_format.space_after = Pt(5)
    run = paragraph.add_run(text)
    set_font(run, 15 if level == 1 else 12, True)
    return paragraph


def add_label_paragraph(doc, label, text, color='1F4E79'):
    paragraph = doc.add_paragraph()
    paragraph.paragraph_format.left_indent = Inches(0.15)
    paragraph.paragraph_format.space_after = Pt(5)
    paragraph.paragraph_format.line_spacing = 1.35
    lead = paragraph.add_run(label)
    set_font(lead, 10.5, True, color)
    body = paragraph.add_run(text)
    set_font(body, 10.5)
    return paragraph


def add_question(doc, number, question, choices, answer, explanation):
    add_heading(doc, f'문제 {number}', 2)
    add_text(doc, question, 11, True, space_after=6)
    for index, choice in enumerate(choices):
        add_text(doc, f'{index + 1}. {choice}', 10.5, space_after=2)
    answer_paragraph = doc.add_paragraph()
    answer_paragraph.paragraph_format.left_indent = Inches(0.15)
    answer_paragraph.paragraph_format.space_before = Pt(6)
    answer_paragraph.paragraph_format.space_after = Pt(8)
    answer_run = answer_paragraph.add_run(f'정답 {answer}  ')
    set_font(answer_run, 10.5, True, 'C00000')
    explanation_run = answer_paragraph.add_run(explanation)
    set_font(explanation_run, 10.5, False, '404040')


def main():
    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Inches(0.7)
    section.bottom_margin = Inches(0.7)
    section.left_margin = Inches(0.8)
    section.right_margin = Inches(0.8)

    styles = doc.styles
    styles['Normal'].font.name = '맑은 고딕'
    styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    styles['Normal'].font.size = Pt(10.5)

    title = doc.add_paragraph(style='Title')
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title.paragraph_format.space_after = Pt(10)
    run = title.add_run('초등 국어 문법학습소 소단원 예시')
    set_font(run, 20, True)

    subtitle = doc.add_paragraph()
    subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
    subtitle.paragraph_format.space_after = Pt(16)
    run = subtitle.add_run('초등 1 2학년군  글자와 소리')
    set_font(run, 12, False, '404040')

    add_text(doc, '이 문서는 앱의 한 소단원이 실제 Word 파일에서 어떻게 구성되는지 확인하기 위한 예시야. 학습자는 개념을 읽고, 핵심 기억을 확인한 뒤, 개념문제 A와 연습문제를 순서대로 풀어 보게 돼.', 10.5, space_after=12)

    add_heading(doc, '소단원 학습 순서', 1)
    sequence = doc.add_table(rows=1, cols=3)
    sequence.style = 'Table Grid'
    headers = ['1 개념 정리', '2 개념문제 A', '3 연습문제']
    for cell, text in zip(sequence.rows[0].cells, headers):
        set_cell_shading(cell, 'D9EAF7')
        cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = cell.paragraphs[0].add_run(text)
        set_font(run, 10.5, True)
    row = sequence.add_row()
    descriptions = ['쉬운 설명과 생활 예시를 읽어 봐.', '배운 개념을 바로 확인해 봐.', '조금 바꾼 상황에 적용해 봐.']
    for cell, text in zip(row.cells, descriptions):
        cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = cell.paragraphs[0].add_run(text)
        set_font(run, 9.5)

    add_heading(doc, '소단원 1  글자와 소리', 1)
    add_label_paragraph(doc, '학습 목표  ', '자음과 모음을 구별하고, 글자와 소리가 이어지는 모습을 이해해 봐.')
    add_label_paragraph(doc, '오늘의 약속  ', '어려운 말이 나오면 예시를 소리 내어 읽으면서 뜻을 확인해 봐.')

    add_heading(doc, '개념 정리', 1)
    concepts = [
        ('오늘 배울 것', '오늘은 글자와 소리가 어떻게 이어지는지 알아볼 거야.', []),
        ('소리와 글자는 다를 수 있어', '우리가 귀로 듣는 것은 소리이고, 눈으로 읽고 쓰는 것은 글자야. 글자는 소리를 나타내기 위해 사용해.', ['“가”라는 글자를 보고 [가]라는 소리를 내 봐.']),
        ('자음과 모음', '자음과 모음은 한글을 이루는 기본 글자야. 자음과 모음이 만나면 “가”, “나”처럼 하나의 글자가 될 수 있어.', ['ㄱ + ㅏ = 가', 'ㄴ + ㅏ = 나']),
        ('글자를 소리 내어 읽어 봐', '글자를 읽을 때는 모양만 보지 말고 어떤 소리가 나는지 함께 생각해 봐. 글자와 소리를 연결하면 읽기가 쉬워져.', ['나 → [나]', '다 → [다]']),
        ('자음과 모음이 만나면', '자음과 모음이 정해진 자리에 모이면 하나의 글자가 돼. 앞에 오는 소리와 뒤에 오는 소리를 차례로 읽어 보면 좋아.', ['ㅁ + ㅏ = 마', 'ㅂ + ㅗ = 보', 'ㅅ + ㅜ = 수']),
        ('받침이 있는 글자도 읽어 봐', '글자 아래에 자음이 붙어 있으면 받침이라고 해. 받침까지 살펴보고 글자를 끝까지 읽어 봐.', ['ㄱ + ㅏ + ㄴ = 간', '밥 → [밥]', '꽃 → [꽃]']),
    ]
    for title_text, body, examples in concepts:
        add_heading(doc, title_text, 2)
        add_text(doc, body)
        for example in examples:
            add_label_paragraph(doc, '예시  ', example, '9C6500')

    add_heading(doc, '핵심 기억', 2)
    for item in [
        '자음과 모음이 만나면 하나의 글자가 될 수 있어.',
        '글자를 읽을 때는 모양과 소리를 함께 살펴봐.',
        '받침이 있는 글자는 글자 아래까지 확인하고 끝까지 읽어 봐.',
    ]:
        add_text(doc, f'• {item}', 10.5, space_after=3)

    doc.add_page_break()
    add_heading(doc, '개념문제 A', 1)
    add_text(doc, '개념 설명을 읽은 뒤 바로 확인하는 문제야. 보기의 순서는 앱에서 섞여서 나타나.', 10.5, space_after=10)
    add_question(doc, 1, '다음 중 자음과 모음이 함께 이루어진 글자는 무엇일까요?', ['ㄱ', 'ㅏ', '가', 'ㅎ'], '3번', '‘가’는 자음 ㄱ과 모음 ㅏ가 함께 모여서 이루어진 글자야.')
    add_question(doc, 2, '다음 중 모음은 무엇일까요?', ['ㄴ', 'ㅗ', 'ㅁ', 'ㅅ'], '2번', 'ㅗ는 모음이야. ㄴ, ㅁ, ㅅ은 자음이야.')

    doc.add_page_break()
    add_heading(doc, '연습문제', 1)
    add_text(doc, '배운 내용을 새로운 보기와 상황에 적용해 보는 문제야.', 10.5, space_after=10)
    add_question(doc, 1, '다음 중 자음과 모음이 바르게 모인 글자는 무엇일까요?', ['ㄱㅏ', '가', 'ㄴㅏ', 'ㅁㅗ'], '2번', '자음과 모음이 한 글자 안에 모이면 ‘가’처럼 읽고 쓸 수 있어.')
    add_question(doc, 2, '“나비”를 읽을 때 가장 먼저 확인할 것은 무엇일까요?', ['글자의 색깔', '글자의 소리', '글자의 크기', '글자가 놓인 위치'], '2번', '글자를 읽을 때는 글자 모양과 함께 어떤 소리가 나는지 확인해야 해.')

    add_heading(doc, '앱 적용 기준', 1)
    add_text(doc, '이 예시처럼 한 소단원 안에 개념 설명, 핵심 기억, 개념문제 A, 연습문제가 함께 들어가도록 구성하면 돼. 앱에서는 개념 설명과 핵심 기억을 한 장씩 넘기고, 문제는 정답과 해설을 확인한 뒤 다음으로 이동하는 방식으로 연결돼.', 10.5)
    doc.save(OUT)
    print(OUT.resolve())


if __name__ == '__main__':
    main()
