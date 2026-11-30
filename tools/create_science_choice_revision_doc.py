from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor


OUTPUT = r'C:\Users\janghwi\StudioProjects\morpheusmath\docs\과학_보기변경_문항목록.docx'

ROWS = [
    ('S-INQ-01-P-2', '가설을 세우는 까닭', '무엇과 무엇을 비교하면 예상이 맞는지 보일지 설계를 정하려고', '무엇을 비교할지 정하려고', '정답의 설명을 핵심 행동으로 축약'),
    ('S-INQ-01-P-7', '집과 물을 같게 둔 까닭', '통제 변인으로 붙들어, 먹이 말고 다른 것이 결론을 훔치지 않게', '먹이 말고 다른 조건의 영향을 막으려고', '통제 변인의 역할을 짧게 표현'),
    ('S-INQ-01-P-8', '비교 무리가 없을 때 생기는 일', '나았다가 현미 때문인지 시간이 지나서인지 가리기 어렵다', '현미의 효과인지 시간의 효과인지 가리기 어렵다', '비교 대상과 판단 기준을 간결하게 정리'),
    ('S-INQ-01-P-12', '탐구 과정의 흐름', '의문 → 가설 → 변인을 가려 설계·수행 → 자료 → 결론', '의문 → 가설 → 변인 통제 → 자료 → 결론', '과정 단계의 핵심 용어로 정리'),
    ('S-INQ-01-P-14', '가설과 결론을 구분하는 까닭', '가설은 확인 전의 예상이고, 결론은 자료를 본 뒤의 말이라서', '가설은 예상, 결론은 자료 뒤 판단이라서', '문장형 설명을 개념 대비형으로 축약'),
    ('S-INQ-01-P-15', '온도와 젓기를 함께 바꾼 설계', '온도와 젓기를 같이 열어 무엇이 빠르기를 가른지 말할 수 없다', '온도와 젓기를 함께 바꿔 원인을 가릴 수 없다', '중복 표현을 제거'),
    ('S-INQ-01-P-18', '종속 변인을 재는 까닭', '종속 변인으로 따라서 달라지는 것을 보려고', '따라서 달라지는 결과를 측정하려고', '용어 설명을 자연스러운 문장으로 정리'),
    ('S-INQ-01-P-22', '변인의 세 이름을 일로 이해해야 하는 까닭', '결과가 무엇 때문에 나왔는지 가리는 일', '결과의 원인을 가리는 일', '핵심 의미만 남김'),
    ('S-INQ-01-P-27', '통제 변인을 두는 까닭', '먹이 말고 다른 것이 결론을 가져가지 않게 통제하려고', '먹이 외 조건의 영향을 막으려고', '비유적 표현을 교과서식 표현으로 변경'),
    ('S-INQ-01-P-29', '먹이와 온도를 함께 바꾼 설계', '먹이와 온도를 같이 바꿔 원인을 가릴 수 없다', '먹이와 온도를 함께 바꿔 원인을 가릴 수 없다', '조사어를 통일해 문장 흐름을 정리'),
    ('S-INQ-01-P-31', '반복 측정값이 다를 때', '오차일 수 있다. 자료를 버리지 말고 반복해 본다', '오차일 수 있어 반복해 본다', '해설성 후반부를 해설 영역으로 이동'),
    ('S-INQ-01-P-33', '현미와 백미 자료의 해석', '현미가 건강에 영향을 주었을 가능성이 있다. 다른 조건과 반복도 함께 확인한다', '현미의 영향 가능성을 확인하고 반복·조건도 살핀다', '단정하지 않는 해석은 유지하고 문장만 축약'),
    ('S-INQ-01-P-34', '반복 실험의 도움', '우연한 한 번의 결과인지 판단하는 데 도움이 된다', '우연인지 판단하는 데 도움이 된다', '핵심 판단 기준만 남김'),
    ('S-LIFE-01-P-3', '증기 기관차가 바꾼 삶', '많은 물건을 먼 곳까지 빠르게 옮긴다', '물건을 먼 곳까지 옮긴다', '질문의 핵심인 운송 기능만 남김'),
    ('S-LIFE-01-P-5', '지속가능한 삶의 평가', '에너지·환경 쟁점을 과학으로 말하고 실천한다', '에너지와 환경을 살피고 실천한다', '추상적인 표현을 행동 중심으로 정리'),
    ('S-LIFE-01-P-10', '태양 중심설의 영향', '태양 중심설이 우리가 어디에 서 있는지에 대한 말을 바꾼 것', '태양 중심설이 우주를 보는 관점을 바꾼 것', '문장 구조를 자연스럽게 단순화'),
    ('S-LIFE-01-P-17', '태양 중심설과 질소 비료의 영향 구분', '하나는 생각의 지도를, 하나는 식량의 도구를 밀었다는 가름', '생각의 변화와 식량 생산의 변화는 서로 다르다는 것', '비유적 표현을 학습용 표현으로 변경'),
    ('S-LIFE-01-P-24', '이 단원의 실천', '그 힘을 에너지를 덜 쓰게 돌리는 실천', '에너지 사용을 줄이는 실천', '불필요한 지시어 제거'),
    ('S-LIFE-01-P-25', '지속가능한 실천', '교실 불을 끄고, 자기 컵을 쓰며, 가까운 거리는 걷거나 대중교통을 탄다', '전기와 일회용품을 줄이고 가까운 거리는 걷는다', '사례를 대표 행동으로 묶음'),
    ('S-LIFE-01-P-26', '기관차의 편리함과 함께 볼 영향', '연료를 태워 에너지와 공기에 영향이 남는다는 것', '연료 사용의 에너지·환경 영향', '명사형 핵심어로 정리'),
    ('S-LIFE-01-P-28', '지속가능한 선택', '현재의 필요를 채우면서 미래의 가능성도 고려한다', '현재와 미래를 함께 고려한다', '정의형 문장으로 축약'),
    ('S-LIFE-01-P-29', '실천 효과 확인 방법', '실천 전후의 전력 사용량을 같은 기준으로 비교한다', '실천 전후 전력 사용량을 비교한다', '질문에 이미 제시된 조건을 중복하지 않음'),
    ('S-LIFE-01-P-30', '개인과 사회의 실천', '개인은 전기와 일회용품을 줄이고, 사회는 교통·에너지 방식을 바꾼다', '개인은 사용을 줄이고 사회는 에너지 방식을 바꾼다', '개인·사회 수준의 대비는 유지하고 예시를 압축'),
    ('P-ME-C1-06-P-1', '알짜힘의 뜻', '물체에 작용하는 모든 힘의 합력, 남는 순 힘', '모든 힘을 합한 알짜힘', '정의의 중복 표현 제거'),
    ('P-ME-C1-06-P-3', '책상 위 지우개가 가만히 있는 까닭', '중력과 받힘이 같아서 알짜힘이 0이라서', '중력과 받힘이 같아서', '질문과 해설에 이미 있는 결론을 중복하지 않음'),
    ('P-ME-C1-06-P-6', '힘이 운동 방향과 수직일 때', '속력은 그대로이고 방향이 변한다', '속력 유지·방향 변화', '두 결과를 병렬 개념으로 정리'),
    ('P-ME-C1-06-P-7', '비스듬히 던진 공의 포물선', '알짜힘이 운동 방향과 비스듬해 속력과 방향이 같이 변해서', '힘이 운동 방향과 비스듬해서', '이유의 상세 설명은 해설로 이동'),
    ('P-ME-C1-06-P-8', '알짜힘이 남는데 운동이 안 바뀌는 경우', '그 장면은 어색하다. 남는 힘은 운동 상태를 바꾼다', '어색하다. 남는 힘은 운동을 바꾼다', '판단과 근거를 간결하게 연결'),
    ('P-ME-C1-06-P-10', '알짜힘이 0일 때', '정지해 있거나 등속이다. 둘 중 하나다', '정지 또는 등속이다', '동일 의미의 반복 제거'),
    ('P-ME-C1-06-P-14', '원운동에서 수직인 알짜힘', '가는 방향과 직각이라 속력은 그대로 길만 꺾인다', '직각이라 속력은 그대로고 방향만 변한다', '표현을 표준적인 문장으로 정리'),
    ('P-ME-C1-06-P-17', '알짜힘 방향에 따라 결과가 다른 까닭', '나란이면 속력, 수직이면 방향, 비스듬이면 둘 다라서', '나란·수직·비스듬에 따라 달라서', '분류 설명을 핵심어로 축약'),
    ('P-ME-C1-06-P-23', '포물선 운동을 수직 힘만으로 읽는 경우', '부족하다. 나란한 조각이 속력도 바꾸기 때문이다', '부족하다. 나란한 힘도 속력을 바꾼다', '같은 개념을 더 짧게 표현'),
    ('P-ME-C1-06-P-24', '운동 방향과 나란한 알짜힘', '속력. 같은 쪽이면 커지고 반대면 작아진다', '속력. 힘의 방향에 따라 커지거나 작아진다', '조건을 자연스러운 한 문장으로 통합'),
    ('P-ME-C1-06-P-28', '세 방향의 힘을 한 일로 묶으면 안 되는 까닭', '남는 힘이 운동과 이루는 각이 달라, 바뀌는 이야기가 달라서', '힘과 운동의 각도가 달라서', '질문에 반복되는 설명을 제거'),
    ('P-ME-C1-01-P-10', '문을 밀고 서랍을 당기는 두 장면', '밀기와 당기기, 방향이 다른 힘이다', '밀기와 당기기', '정답 개념만 남김'),
    ('P-ME-C1-01-P-11', '축구공을 차서 빨라진 경우', '움직임을 더 빠르게 바꾼 일', '움직임을 빠르게 바꾼 일', '중복 부사 제거'),
    ('P-ME-C1-01-P-12', '손을 대지 않고 바라본 상자', '손이 닿아 밀거나 당기지 않으면 그 장면의 힘이 아니다', '손이 닿지 않아 힘이 작용하지 않는다', '교과서식 표현으로 정리'),
    ('P-ME-C1-01-P-15', '약하게 밀 때와 세게 밀 때의 차이', '이야기가 바뀌는 정도(세기)', '힘의 세기', '비유와 괄호 설명을 표준 용어로 변경'),
    ('P-ME-C1-01-P-18', '공을 받지 않고 둔 경우', '공에 닿지 않아 그 손의 힘이 없다', '공에 닿지 않아 힘이 없다', '주어 반복 제거'),
    ('P-ME-C1-02-P-3', '같은 돌을 달에 가져간 경우', '얼마나 있는지는 그대로이고, 당기는 힘은 약해진다', '질량은 그대로, 무게는 작아진다', '질량과 무게의 대비를 교과서 용어로 명확화'),
    ('P-ME-C1-02-P-8', '질량과 무게를 구분하는 까닭', '하나는 얼마나 있는지, 하나는 당기는 힘이라서', '질량은 양, 무게는 힘이라서', '개념어를 직접 사용'),
    ('P-ME-C1-02-P-16', '윗접시저울이 읽는 것', '얼마나 있는지(질량)', '질량', '질문에 이미 드러난 풀이 설명 제거'),
    ('P-ME-C1-02-P-19', '물병을 들 때 느끼는 것', '지구가 병을 당기는 힘(무게)', '병의 무게', '정답 개념을 명사형으로 정리'),
    ('P-ME-C1-04-P-9', '무거운 상자의 마찰', '책 가득 상자. 무거울수록 눌러 붙는 손이 세다', '책 가득 상자', '근거는 해설에 두고 정답은 선택 대상만 제시'),
    ('P-ME-C1-04-P-10', '걸을 때 마찰의 방향', '앞. 그래서 몸이 나간다', '앞', '방향을 묻는 문항에 맞게 단답형으로 정리'),
    ('P-ME-C1-04-P-14', '약하게 밀 때와 세게 밀 때의 마찰', '출발을 붙잡다가, 손이 더 세면 그때 미끄러진다', '출발을 막다가 움직이면 작아진다', '상황 설명을 한 문장으로 축약'),
    ('P-ME-C1-04-P-21', '경첩에 기름을 친 효과', '맞닿음을 미끄럽게 해 마찰을 줄인 일', '맞닿은 면의 마찰을 줄인 일', '어색한 명사화를 자연스럽게 수정'),
    ('P-ME-C1-04-P-22', '얼음판에서 미끄러진 까닭', '바닥이 발을 앞으로 붙잡지 못해서', '바닥이 발을 못 붙잡아서', '의미를 유지한 구어적 축약'),
    ('P-ME-C1-04-P-24', '거친 카펫에서 무거운 상자의 마찰', '거칠고 무거워서, 두 이야기가 겹쳐서', '거칠고 무거워서', '반복되는 비유 제거'),
]


def shade(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:fill'), fill)
    tc_pr.append(shd)


def set_cell_margins(cell, top=90, start=110, bottom=90, end=110):
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    tc_mar = tc_pr.first_child_found_in('w:tcMar')
    if tc_mar is None:
        tc_mar = OxmlElement('w:tcMar')
        tc_pr.append(tc_mar)
    for m, v in [('top', top), ('start', start), ('bottom', bottom), ('end', end)]:
        node = tc_mar.find(qn(f'w:{m}'))
        if node is None:
            node = OxmlElement(f'w:{m}')
            tc_mar.append(node)
        node.set(qn('w:w'), str(v))
        node.set(qn('w:type'), 'dxa')


def set_repeat_table_header(row):
    tr_pr = row._tr.get_or_add_trPr()
    tbl_header = OxmlElement('w:tblHeader')
    tbl_header.set(qn('w:val'), 'true')
    tr_pr.append(tbl_header)


def set_borders(table):
    tbl = table._tbl
    tbl_pr = tbl.tblPr
    borders = tbl_pr.first_child_found_in('w:tblBorders')
    if borders is None:
        borders = OxmlElement('w:tblBorders')
        tbl_pr.append(borders)
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        tag = f'w:{edge}'
        element = borders.find(qn(tag))
        if element is None:
            element = OxmlElement(tag)
            borders.append(element)
        element.set(qn('w:val'), 'single')
        element.set(qn('w:sz'), '4')
        element.set(qn('w:space'), '0')
        element.set(qn('w:color'), 'D9D9D9')


def add_cell_text(cell, text, bold=False, color=None, size=8.5):
    cell.text = ''
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.05
    r = p.add_run(text)
    r.bold = bold
    r.font.name = '맑은 고딕'
    r._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕')
    r.font.size = Pt(size)
    if color:
        r.font.color.rgb = RGBColor(*color)


doc = Document()
section = doc.sections[0]
section.top_margin = Inches(0.55)
section.bottom_margin = Inches(0.55)
section.left_margin = Inches(0.55)
section.right_margin = Inches(0.55)

styles = doc.styles
styles['Normal'].font.name = '맑은 고딕'
styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕')
styles['Normal'].font.size = Pt(9)
styles['Title'].font.name = '맑은 고딕'
styles['Title']._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕')
styles['Title'].font.color.rgb = RGBColor(0, 0, 0)

title = doc.add_paragraph(style='Title')
title.alignment = WD_ALIGN_PARAGRAPH.LEFT
title.add_run('과학 보기 변경 문항 목록')

p = doc.add_paragraph()
p.paragraph_format.space_after = Pt(8)
p.add_run('목적  ').bold = True
p.add_run('보기 길이 편향을 줄이기 위해 이번 검토에서 실제로 수정한 문항만 정리했습니다. 정답의 교육적 의미는 유지하고, 해설처럼 길어진 표현은 핵심 개념 중심으로 축약했습니다.')

summary = doc.add_paragraph()
summary.paragraph_format.space_after = Pt(10)
summary.add_run('수록 문항  ').bold = True
summary.add_run(f'{len(ROWS)}개  |  중1 1단원 과학, 중1 물리 문항 포함')

table = doc.add_table(rows=1, cols=5)
table.alignment = WD_TABLE_ALIGNMENT.CENTER
table.autofit = False
set_borders(table)
widths = [Inches(0.9), Inches(1.25), Inches(2.15), Inches(2.15), Inches(1.35)]
headers = ['문항 ID', '문항 주제', '변경 전 정답 보기', '변경 후 정답 보기', '변경 방향']
header = table.rows[0]
set_repeat_table_header(header)
for i, text in enumerate(headers):
    cell = header.cells[i]
    cell.width = widths[i]
    shade(cell, '1F4E78')
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    set_cell_margins(cell)
    add_cell_text(cell, text, bold=True, color=(255, 255, 255), size=8.5)

for row_index, data in enumerate(ROWS):
    cells = table.add_row().cells
    for i, text in enumerate(data):
        cells[i].width = widths[i]
        cells[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
        set_cell_margins(cells[i])
        if row_index % 2 == 1:
            shade(cells[i], 'F2F6FA')
        add_cell_text(cells[i], text, bold=(i == 0), size=8.1)

doc.add_paragraph()
note = doc.add_paragraph()
note.paragraph_format.space_before = Pt(4)
note.add_run('검토 메모  ').bold = True
note.add_run('과정 순서나 실험 설계처럼 정답에 설명이 필요한 문항은 의미를 훼손하지 않는 범위에서만 줄였습니다. 나머지 문항은 추가 검토 대상으로 남겨 두었습니다.')

doc.core_properties.title = '과학 보기 변경 문항 목록'
doc.core_properties.subject = '과학 객관식 보기 수정 내역'
doc.save(OUTPUT)
print(OUTPUT)
