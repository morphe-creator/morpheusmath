from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

OUT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath\docs\국어_문법학습소_교육과정_및_앱개선_검토보고서.docx")

def shade(cell, fill):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:fill'), fill)
    tcPr.append(shd)

def set_cell_text(cell, text, bold=False, color='000000', size=9):
    cell.text = ''
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    r = p.add_run(text)
    r.bold = bold
    r.font.name = 'Malgun Gothic'
    r._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    r.font.size = Pt(size)
    r.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER

def set_borders(table):
    tblPr = table._tbl.tblPr
    borders = tblPr.first_child_found_in('w:tblBorders')
    if borders is None:
        borders = OxmlElement('w:tblBorders')
        tblPr.append(borders)
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        tag = 'w:' + edge
        element = borders.find(qn(tag))
        if element is None:
            element = OxmlElement(tag)
            borders.append(element)
        element.set(qn('w:val'), 'single')
        element.set(qn('w:sz'), '4')
        element.set(qn('w:space'), '0')
        element.set(qn('w:color'), 'D9E1EA')

def add_heading(doc, text, level=1):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(12 if level == 1 else 8)
    p.paragraph_format.space_after = Pt(5)
    r = p.add_run(text)
    r.bold = True
    r.font.name = 'Malgun Gothic'
    r._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    r.font.size = Pt(14 if level == 1 else 11)
    r.font.color.rgb = RGBColor(31, 78, 121)

def add_body(doc, text):
    p = doc.add_paragraph(text)
    p.paragraph_format.space_after = Pt(5)
    p.paragraph_format.line_spacing = 1.12

def add_bullets(doc, items):
    for item in items:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(3)
        p.paragraph_format.line_spacing = 1.08
        p.add_run(item)

doc = Document()
sec = doc.sections[0]
sec.top_margin = Inches(0.65); sec.bottom_margin = Inches(0.65)
sec.left_margin = Inches(0.7); sec.right_margin = Inches(0.7)
styles = doc.styles
styles['Normal'].font.name = 'Malgun Gothic'
styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
styles['Normal'].font.size = Pt(10)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run('국어 문법학습소 및 AI 학습 시스템\n검토·개선 보고서')
r.bold = True; r.font.size = Pt(20); r.font.color.rgb = RGBColor(31,78,121)
r.font.name = 'Malgun Gothic'; r._element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
p = doc.add_paragraph('앱 현재 구현 점검 · 2022 개정 국어과 교육과정 대조 · 후속 설계안')
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.runs[0].font.size = Pt(10); p.runs[0].font.color.rgb = RGBColor(90,90,90)

add_heading(doc, '1. 핵심 결론')
add_body(doc, '현재 국어 문법학습소는 음운·단어·문장·담화·어문 규정·국어사까지 폭넓은 내용을 갖추고 있습니다. 코드 기준으로 핵심 주제는 30개, 총괄·복습 노드를 포함하면 42개의 학습 노드가 확인됩니다.')
add_body(doc, '다만 “학년별 2022 개정 정규 교육과정의 문법이 모두 반영되었다”고 판정하기에는 근거 연결이 부족합니다. 각 주제에 학년·학교급·성취기준 코드가 연결되어 있지 않아, 현재는 ‘영역 범위는 넓고 내용 기반은 강하지만, 학년별 추적성과 공식 기준 대조가 미완성’인 상태로 평가하는 것이 정확합니다.')

add_heading(doc, '2. 현재까지 앱 개선 작업 점검')
t = doc.add_table(rows=1, cols=3); t.alignment = WD_TABLE_ALIGNMENT.CENTER; set_borders(t)
for i, h in enumerate(['영역', '확인된 개선 내용', '판정']):
    set_cell_text(t.rows[0].cells[i], h, True, 'FFFFFF', 9); shade(t.rows[0].cells[i], '1F4E79')
rows = [
    ('비문학 지문 분석', '원문 전체 보기, 지문 영역 확장, 글자 크기 조절, 원문-문제 좌우 배치 및 문제 영역 확대 방향 반영', '대체로 반영'),
    ('문제 생성', 'AI 생성 문제 상태 표시, 유형별 생성, 통합 문제 생성 조건, 선택지 중복·길이·정답 편향 검토 방향 반영', '검증 규칙 추가 필요'),
    ('오답 다시풀기', '오답 문제를 팝업으로 제공하고 본문 스냅샷을 함께 저장·표시하는 방향 반영', '본문 누락 회귀 테스트 필요'),
    ('AI 사용·별 소모', '빠른/정밀 분석의 모델 연결, 문장 단위·유형 단위 별 소모, 이의제기 별 1개와 100자 논리 전송 정책 정리', '실제 호출·환불 로그 점검 필요'),
    ('이의제기', '정답 판정 뒤 이의제기 버튼 및 짧은 사용자 근거를 AI 검토에 포함하는 구조', '기능 정책 양호'),
]
for row in rows:
    cells = t.add_row().cells
    for i, val in enumerate(row): set_cell_text(cells[i], val, i == 0, '000000', 8.5)

add_heading(doc, '3. 국어 문법학습소의 현재 내용 inventory')
add_body(doc, '현재 코드의 6개 영역과 핵심 주제는 다음과 같습니다. 이 목록은 교육과정 대조의 출발점이며, 그 자체가 학년별 성취기준 충족을 의미하지는 않습니다.')
t = doc.add_table(rows=1, cols=3); t.alignment = WD_TABLE_ALIGNMENT.CENTER; set_borders(t)
for i, h in enumerate(['영역', '주요 주제', '현재 평가']):
    set_cell_text(t.rows[0].cells[i], h, True, 'FFFFFF', 9); shade(t.rows[0].cells[i], '1F4E79')
inventory = [
    ('음운', '음운·음절, 자음·모음 체계, 음운 변동, 교체·탈락·첨가·축약', '핵심 범위 충실'),
    ('단어', '형태소, 어근·접사·어간·어미, 단일어·복합어, 의미 관계, 품사·어종', '핵심 범위 충실'),
    ('문장', '주성분·부속성분·독립어, 문장 짜임, 종결·높임·시제, 피동·사동·부정·중의·인용절', '핵심 범위 충실'),
    ('담화', '발화 상황, 지시·대용·접속·생략, 담화 종류·매체·화행·공손 표현', '핵심 범위 양호'),
    ('어문 규정', '맞춤법, 사이시옷·두음·준말, 띄어쓰기, 표준어·외래어·로마자, 방언 관점', '규정 범위 양호'),
    ('국어사', '시대·자료, 중세 음운·표기, 중세 단어·문장, 근대 국어 변화', '핵심 범위 양호'),
]
for row in inventory:
    cells = t.add_row().cells
    for i, val in enumerate(row): set_cell_text(cells[i], val, i == 0, '000000', 8.5)

add_heading(doc, '4. 2022 개정 정규 교육과정 대조 결과')
add_body(doc, '대조 기준은 교육부 고시 제2022-33호의 [별책 5] 국어과 교육과정과 국가교육과정정보센터(NCIC)의 학교급별 성취기준 자료입니다. 2022 개정 교육과정은 초·중·고를 학교급과 과목 체계로 제시하므로, 고등학교는 단순히 ‘몇 학년 한 단원’으로만 매칭하기보다 공통국어 1·2 및 선택 과목의 성취기준으로 추적해야 합니다.')
t = doc.add_table(rows=1, cols=4); t.alignment = WD_TABLE_ALIGNMENT.CENTER; set_borders(t)
for i, h in enumerate(['대조 항목', '앱 반영 상태', '판정', '보완 방향']):
    set_cell_text(t.rows[0].cells[i], h, True, 'FFFFFF', 8.5); shade(t.rows[0].cells[i], '1F4E79')
matrix = [
    ('음운·음운 변동', '별도 이론·연습 노드와 변동 유형 존재', '강함', '학교급/성취기준 코드 부착'),
    ('형태소·단어 형성·품사', '형태소부터 품사·어종까지 단계화', '강함', '초·중·고 난이도와 평가 문항 연결'),
    ('문장 성분·짜임·문법 요소', '문장 짜임, 높임·시제·피동·사동·부정·중의·인용절 포함', '강함', '중학교 인용 표현·고교 표현 효과 기준 명시'),
    ('담화·화행·매체', '발화 상황, 담화 종류, 매체, 화행·공손 표현 포함', '양호', '세대·분야·매체별 언어 사용과 성취기준 연결'),
    ('맞춤법·표준어·띄어쓰기', '핵심 규정과 방언 관점 포함', '양호', '규칙 설명보다 실제 오류 해결형 평가 확대'),
    ('국어사', '중세·근대 국어를 별도 영역으로 구성', '양호', '시대별 성취기준·자료 탐구 활동 연결'),
    ('학년별 편성', '학년/학교급 필드와 공식 기준 코드가 없음', '미흡', 'curriculumMapping 데이터 모델 신설'),
    ('2022 개정의 적용·생산 역량', '일부 활동에 포함되나 기준별 추적 불가', '부분', '분석→판단→표현 생성 과제 추가'),
]
for row in matrix:
    cells = t.add_row().cells
    for i, val in enumerate(row): set_cell_text(cells[i], val, i == 0, '000000', 8)

add_heading(doc, '5. 부족하거나 추가 검토가 필요한 부분')
add_bullets(doc, [
    '학년별 보장성 부족: 현재 학습 노드에는 grade, schoolLevel, curriculumCode, achievementStandardCode가 없어 특정 학년의 모든 기준을 충족하는지 자동 확인할 수 없습니다.',
    '공식 기준 추적성 부족: 각 콘텐츠와 문제에 교육과정 출처, 기준 코드, 핵심 개념, 평가 의도를 함께 저장해야 합니다.',
    '언어 사용 맥락의 명시성 부족: 세대·분야·매체에 따른 표현 차이와 어휘의 쓰임, 표현 효과를 독립적인 학습·문제 유형으로 강화할 필요가 있습니다.',
    '적용형 문항 강화 필요: 맞춤법·띄어쓰기·피동·인용·높임을 단순 판별에 그치지 않고 실제 문장 수정, 상황별 표현 선택, 근거 설명으로 평가해야 합니다.',
    '고등학교 과목 체계 반영 필요: 공통국어 1·2와 선택 과목에 동일 콘텐츠가 어떻게 심화되는지 학습 경로를 분리해야 합니다.',
    '품질 운영 필요: AI 문제 생성 후 정답 편향, 선택지 길이, 중복 보기, 본문 근거 누락, 해설-정답 불일치를 자동 검사하고 실패 시 재생성·보류·별 환불 정책을 일관되게 적용해야 합니다.',
])

add_heading(doc, '6. 권장 구현 순서')
steps = [
    ('1단계', '교육과정 메타데이터 모델 추가', 'schoolLevel, gradeBand, subjectCourse, curriculumVersion, achievementStandardCode, contentTags를 주제·문항에 추가'),
    ('2단계', '매핑표 작성', '초등 1–2/3–4/5–6, 중학교 1–3, 고등학교 공통국어 1·2 및 관련 선택 과목별로 기준-주제-문항을 연결'),
    ('3단계', '누락·중복 리포트', '기준별 커버리지, 문항 수, 해설 유무, 적용형 문항 비율을 관리자 화면에서 확인'),
    ('4단계', '생성 품질 게이트', '정답 분포·길이·중복·근거·해설을 검사하고 기준 미달 문제는 사용자에게 노출하지 않음'),
    ('5단계', '교육과정 회귀 테스트', '교육과정 버전 변경 시 기존 문항과 매핑이 깨지는지 자동 검증'),
]
t = doc.add_table(rows=1, cols=3); t.alignment = WD_TABLE_ALIGNMENT.CENTER; set_borders(t)
for i, h in enumerate(['순서', '작업', '완료 조건']):
    set_cell_text(t.rows[0].cells[i], h, True, 'FFFFFF', 9); shade(t.rows[0].cells[i], '1F4E79')
for row in steps:
    cells = t.add_row().cells
    for i, val in enumerate(row): set_cell_text(cells[i], val, i == 0, '000000', 8.5)

add_heading(doc, '7. 참고 자료')
refs = [
    '교육부 고시 제2022-33호(2022.12.22), [별책 5] 국어과 교육과정: https://ncic.go.kr/board/B0031.cs?act=read&bwrId=1271&pageIndex=1&pageUnit=15',
    '국가교육과정정보센터(NCIC) 2022 개정 교육과정 자료 검색: https://ncic.re.kr/srch/result_more.do?cate=attach&order=desc&page=2&search=2022+%EA%B0%9C%EC%A0%95&sort=date',
    'NCIC 학교급별·교과별 성취기준 안내: https://ncic.go.kr/?act=read&bwrId=2021&m=12&pageIndex=10&pageUnit=15',
    '앱 내부 대조 대상: lib/features/korean_grammar/data/korean_grammar_forest.dart 및 korean_grammar_pages_*.dart',
]
add_bullets(doc, refs)
add_body(doc, '최종 판정: 국어 문법학습소는 내용 범위와 학습 구조의 기반은 충분합니다. 다음 단계의 핵심은 새로운 단원을 무작정 늘리는 것이 아니라, 현재 내용을 2022 개정 교육과정의 학년·학교급·성취기준에 정확히 매핑하고, 적용형 평가와 AI 문제 품질 검사를 결합하는 것입니다.')

OUT.parent.mkdir(parents=True, exist_ok=True)
doc.save(OUT)
print(OUT)

