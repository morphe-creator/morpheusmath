from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs' / '중1_1단원_과학적_탐구와_문명.docx'


def set_cell_shading(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = tc_pr.find(qn('w:shd'))
    if shd is None:
        shd = OxmlElement('w:shd')
        tc_pr.append(shd)
    shd.set(qn('w:fill'), fill)


def set_cell_border(cell, color='D9D9D9', size='6'):
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    borders = tc_pr.first_child_found_in('w:tcBorders')
    if borders is None:
        borders = OxmlElement('w:tcBorders')
        tc_pr.append(borders)
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        tag = 'w:' + edge
        element = borders.find(qn(tag))
        if element is None:
            element = OxmlElement(tag)
            borders.append(element)
        element.set(qn('w:val'), 'single')
        element.set(qn('w:sz'), size)
        element.set(qn('w:space'), '0')
        element.set(qn('w:color'), color)


def set_cell_text(cell, text, bold=False, color='000000'):
    cell.text = ''
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(3)
    run = p.add_run(text)
    run.bold = bold
    run.font.size = Pt(10)
    run.font.color.rgb = RGBColor.from_string(color)
    run.font.name = 'Malgun Gothic'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def add_table(doc, headers, rows):
    table = doc.add_table(rows=1, cols=len(headers))
    table.style = 'Table Grid'
    table.autofit = True
    for i, header in enumerate(headers):
        cell = table.rows[0].cells[i]
        set_cell_text(cell, header, bold=True, color='FFFFFF')
        set_cell_shading(cell, '365F91')
        set_cell_border(cell)
    for row_index, row in enumerate(rows):
        cells = table.add_row().cells
        for i, value in enumerate(row):
            set_cell_text(cells[i], value)
            set_cell_shading(cells[i], 'F3F6FA' if row_index % 2 else 'FFFFFF')
            set_cell_border(cells[i])
    doc.add_paragraph().paragraph_format.space_after = Pt(2)
    return table


def add_bullet(doc, text):
    p = doc.add_paragraph(style='List Bullet')
    p.paragraph_format.space_after = Pt(3)
    p.add_run(text)


def add_key(doc, label, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    r = p.add_run(label + ' ')
    r.bold = True
    r.font.color.rgb = RGBColor(54, 95, 145)
    p.add_run(text)


def heading(doc, text, level=1):
    p = doc.add_paragraph(text, style=f'Heading {level}')
    p.paragraph_format.keep_with_next = True
    return p


def main():
    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Cm(1.8)
    section.bottom_margin = Cm(1.8)
    section.left_margin = Cm(2.0)
    section.right_margin = Cm(2.0)

    styles = doc.styles
    styles['Normal'].font.name = 'Malgun Gothic'
    styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    styles['Normal'].font.size = Pt(10.5)
    styles['Normal'].paragraph_format.line_spacing = 1.18
    for name, size in [('Title', 24), ('Heading 1', 16), ('Heading 2', 12.5)]:
        styles[name].font.name = 'Malgun Gothic'
        styles[name]._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
        styles[name].font.size = Pt(size)
        styles[name].font.color.rgb = RGBColor(0, 0, 0)

    title = doc.add_paragraph('중1 1단원 과학적 탐구와 문명', style='Title')
    title.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p = doc.add_paragraph('관찰한 사실을 근거로 설명하고 과학기술의 영향을 판단하는 학습 자료')
    p.paragraph_format.space_after = Pt(14)
    p.runs[0].font.color.rgb = RGBColor(89, 89, 89)

    heading(doc, '이 단원에서 배울 것', 1)
    doc.add_paragraph(
        '이 단원은 탐구 절차의 이름을 외우는 단원이 아닙니다. '
        '관찰에서 출발해 확인할 질문을 만들고, 가설과 변인을 정한 뒤, '
        '자료를 근거로 결론을 말하는 방법을 배웁니다. '
        '또한 과학기술이 생활을 어떻게 바꾸었는지와 그 과정에서 생기는 환경 영향을 함께 살펴봅니다.'
    )
    add_bullet(doc, '관찰 → 의문 → 가설 → 변인 통제 → 자료 해석 → 결론의 흐름을 설명할 수 있다.')
    add_bullet(doc, '독립 변인, 종속 변인, 통제 변인을 실험 장면에서 구별할 수 있다.')
    add_bullet(doc, '비교군이 필요한 이유와 반복 실험의 의미를 설명할 수 있다.')
    add_bullet(doc, '과학기술의 편리함과 에너지·환경 영향을 함께 평가할 수 있다.')

    heading(doc, '1 과학적 탐구', 1)
    heading(doc, '1.1 관찰에서 의문으로', 2)
    doc.add_paragraph(
        '탐구는 답을 먼저 정하는 일에서 시작하지 않습니다. '
        '먼저 현상을 자세히 관찰하고, 이상하거나 설명이 필요한 점을 질문으로 바꿉니다.'
    )
    add_key(doc, '판단 순서', '사실을 관찰했는가 → 이상한 점을 찾았는가 → 확인할 물음으로 바꾸었는가')
    add_key(doc, '용어', '관찰은 현상을 자세히 보고 기록하는 일이고, 의문은 이유나 관계를 확인하고 싶은 물음입니다.')

    heading(doc, '1.2 가설은 확인할 예상', 2)
    doc.add_paragraph(
        '가설은 의문에 대한 잠정적인 예상입니다. 이미 증명된 결론이 아니므로 자료를 통해 확인할 수 있어야 합니다. '
        '가설을 세우면 무엇을 비교하고 무엇을 측정할지 정하기 쉬워집니다.'
    )
    add_key(doc, '좋은 가설', '결과를 미리 단정하지 않고, 실험이나 관찰 자료로 맞는지 확인할 수 있는 문장')
    add_key(doc, '주의', '자료가 가설을 지지하지 않으면 자료를 버리지 말고 가설이나 실험 설계를 다시 살핍니다.')

    heading(doc, '1.3 변인을 통제하는 이유', 2)
    doc.add_paragraph(
        '어떤 원인이 결과를 만들었는지 알려면 확인하려는 조건만 바꾸고 나머지는 같게 해야 합니다. '
        '두 조건을 동시에 바꾸면 결과가 무엇 때문인지 가릴 수 없습니다.'
    )
    add_table(doc, ['변인', '실험에서 하는 일', '에이크만 실험'], [
        ['독립 변인', '실험자가 일부러 바꾸는 조건', '먹이 종류'],
        ['종속 변인', '독립 변인에 따라 달라져 측정하는 결과', '각기병 여부'],
        ['통제 변인', '결과에 영향을 줄 수 있어 같게 유지하는 조건', '집·물·닭의 상태'],
    ])
    add_key(doc, '판단 순서', '무엇의 효과를 볼까 → 그것만 바꿀까 → 나머지는 같게 둘까')

    heading(doc, '1.4 실험군과 비교군', 2)
    doc.add_paragraph(
        '에이크만의 실험에서 현미를 먹인 무리만 보면 현미의 효과인지 시간이 지나 회복한 것인지 알기 어렵습니다. '
        '백미를 먹인 비교군을 함께 두면 두 무리의 차이를 비교해 원인을 더 타당하게 말할 수 있습니다.'
    )
    add_table(doc, ['무리', '먹이', '역할'], [
        ['실험군', '현미', '변화가 나타나는지 확인'],
        ['비교군', '백미', '현미가 없을 때와 비교하는 기준'],
    ])

    heading(doc, '1.5 자료 해석과 반복 실험', 2)
    doc.add_paragraph(
        '실험을 마치면 기록한 자료를 가설과 비교해 결론을 말합니다. 한 번의 결과만으로 단정하면 우연을 구별하기 어렵습니다. '
        '같은 설계를 여러 번 반복하고, 측정값이 조금씩 달라지는 오차도 함께 살펴야 합니다.'
    )
    add_key(doc, '자료 해석', '기록한 결과에서 차이와 규칙을 읽는 일')
    add_key(doc, '결론', '자료를 바탕으로 가설이 지지되는지 판단한 말')
    add_key(doc, '반복 실험', '같은 설계로 여러 번 수행해 우연의 영향을 줄이는 방법')
    add_key(doc, '오차', '측정값이 조금씩 달라지는 현상. 한 번만으로 단정하지 않는 이유입니다.')

    heading(doc, '1.6 탐구 한눈에 보기', 2)
    add_table(doc, ['단계', '핵심 질문'], [
        ['관찰·의문', '무슨 현상이 있고 무엇이 궁금한가?'],
        ['가설', '어떤 설명을 자료로 확인할 것인가?'],
        ['변인 통제', '무엇만 바꾸고 무엇을 같게 둘 것인가?'],
        ['자료 해석', '측정 결과는 어떤 차이와 규칙을 보이는가?'],
        ['결론·공유', '자료에 근거해 무엇을 말할 수 있는가?'],
    ])

    heading(doc, '2 과학과 문명', 1)
    heading(doc, '2.1 과학은 생각과 생활을 바꾼다', 2)
    doc.add_paragraph(
        '태양 중심설은 사람들이 우주를 이해하는 관점을 바꾸었습니다. '
        '암모니아 합성과 질소 비료는 식량 생산과 연결되었고, 증기 기관차와 정보 통신은 이동과 소식을 가깝게 만들었습니다. '
        '과학의 영향은 새로운 물건의 목록이 아니라 생각과 생활이 달라진 과정으로 읽어야 합니다.'
    )
    add_table(doc, ['사례', '달라진 점'], [
        ['태양 중심설', '우주에서 지구의 위치를 이해하는 관점이 달라짐'],
        ['암모니아 합성과 질소 비료', '농업 생산과 식량 문제에 영향을 줌'],
        ['증기 기관차', '사람과 물건을 더 멀리 빠르게 운반함'],
        ['정보 통신', '멀리 있는 사람과 소식을 연결함'],
    ])

    heading(doc, '2.2 편리함과 영향을 함께 평가하기', 2)
    doc.add_paragraph(
        '기술은 편리함만 남기지 않습니다. 기관차는 연료를 사용하고, 통신은 전기를 필요로 합니다. '
        '과학기술을 평가할 때는 무엇이 좋아졌는지와 함께 어떤 자원을 쓰고 환경에 어떤 영향이 남는지도 살펴야 합니다.'
    )
    add_table(doc, ['기술', '얻은 편리함', '함께 볼 영향'], [
        ['기관차', '물건을 먼 곳까지 운반', '연료 사용과 대기 오염'],
        ['정보 통신', '소식과 사람을 연결', '전기 사용과 전자 폐기물'],
    ])
    add_key(doc, '평가 순서', '무엇이 편리해졌나 → 무슨 자원을 쓰나 → 환경에 어떤 영향이 남나')

    heading(doc, '2.3 지속가능한 삶', 2)
    doc.add_paragraph(
        '지속가능한 삶은 지금의 필요를 채우면서 미래 세대가 사용할 자원과 환경도 남기는 삶입니다. '
        '교실의 전기 사용을 줄이고, 일회용품을 줄이며, 가까운 거리는 걷거나 대중교통을 이용하는 행동처럼 '
        '실제로 변화가 일어나는 실천으로 연결해야 합니다.'
    )
    add_key(doc, '핵심 기준', '현재의 편리함과 미래의 가능성을 함께 고려합니다.')
    add_key(doc, '실천 점검', '문제를 증거로 확인했는가 → 방법을 선택했는가 → 실제로 줄어드는지 확인했는가')

    heading(doc, '단원 요약', 1)
    add_bullet(doc, '탐구는 관찰에서 시작해 의문과 가설을 만들고, 변인을 통제한 뒤 자료에 근거해 결론을 내리는 과정이다.')
    add_bullet(doc, '독립 변인은 바꾸는 것, 종속 변인은 측정하는 결과, 통제 변인은 같게 두는 조건이다.')
    add_bullet(doc, '비교군과 반복 실험은 결과가 우연이나 다른 조건 때문인지 판단하는 데 도움을 준다.')
    add_bullet(doc, '과학기술은 생각과 생활을 바꾸며, 편리함과 에너지·환경 영향을 함께 평가해야 한다.')
    add_bullet(doc, '지속가능성은 현재의 필요와 미래 세대의 가능성을 함께 고려하는 기준이다.')

    heading(doc, '스스로 점검하기', 1)
    for question in [
        '현미와 백미를 비교한 실험에서 독립 변인과 종속 변인은 무엇인가?',
        '두 조건을 동시에 바꾸면 왜 결과의 원인을 말하기 어려운가?',
        '반복 실험이 필요한 이유를 우연과 오차라는 말로 설명해 보자.',
        '기관차나 정보 통신의 편리함과 환경 영향을 각각 한 가지씩 적어 보자.',
        '내가 실천할 수 있는 지속가능한 행동 하나와 그 효과를 확인할 방법을 적어 보자.',
    ]:
        p = doc.add_paragraph(style='List Number')
        p.paragraph_format.space_after = Pt(6)
        p.add_run(question)

    footer = section.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer.add_run('중1 과학 1단원 학습 자료').font.size = Pt(8)
    doc.core_properties.title = '중1 1단원 과학적 탐구와 문명'
    doc.core_properties.subject = '중학교 1학년 과학 학습 자료'
    doc.save(OUT)
    print(OUT)


if __name__ == '__main__':
    main()
