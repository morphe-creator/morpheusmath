from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.style import WD_STYLE_TYPE
from PIL import Image, ImageDraw, ImageFont

def font(size, bold=False):
    candidates = [
        r'C:\Windows\Fonts\malgunbd.ttf' if bold else r'C:\Windows\Fonts\malgun.ttf',
        r'C:\Windows\Fonts\gulim.ttc',
    ]
    for candidate in candidates:
        if Path(candidate).exists():
            return ImageFont.truetype(candidate, size)
    return ImageFont.load_default()

def centered(draw, xy, text, fnt, fill):
    box = draw.multiline_textbbox((0, 0), text, font=fnt, align='center')
    draw.multiline_text((xy[0] - (box[2]-box[0])/2, xy[1] - (box[3]-box[1])/2), text, font=fnt, fill=fill, align='center')

def arrow(draw, start, end, fill='#888888', width=5):
    draw.line([start, end], fill=fill, width=width)
    import math
    ang = math.atan2(end[1]-start[1], end[0]-start[0])
    tip = end
    for delta in (2.6, -2.6):
        p = (tip[0] - 18*math.cos(ang+delta), tip[1] - 18*math.sin(ang+delta))
        draw.line([tip, p], fill=fill, width=width)

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
ASSETS = DOCS / "assets"
DOCS.mkdir(exist_ok=True)
ASSETS.mkdir(exist_ok=True)

BLUE = "17365D"
LIGHT = "EAF2F8"
MID = "D9EAF7"
GRAY = "666666"

def set_cell_shading(cell, fill):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = tcPr.find(qn('w:shd'))
    if shd is None:
        shd = OxmlElement('w:shd')
        tcPr.append(shd)
    shd.set(qn('w:fill'), fill)

def set_cell_text(cell, text, bold=False, color=None, size=9):
    cell.text = ""
    p = cell.paragraphs[0]
    r = p.add_run(str(text))
    r.bold = bold
    r.font.name = "Malgun Gothic"
    r._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕')
    r.font.size = Pt(size)
    if color:
        r.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER

def add_table(doc, headers, rows, widths=None):
    table = doc.add_table(rows=1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = 'Table Grid'
    for i, h in enumerate(headers):
        set_cell_text(table.rows[0].cells[i], h, True, "FFFFFF", 9)
        set_cell_shading(table.rows[0].cells[i], BLUE)
    for row in rows:
        cells = table.add_row().cells
        for i, value in enumerate(row):
            set_cell_text(cells[i], value, False, None, 8.5)
            if len(table.rows) % 2 == 0:
                set_cell_shading(cells[i], "F7FAFC")
    if widths:
        for row in table.rows:
            for i, width in enumerate(widths):
                row.cells[i].width = Inches(width)
    doc.add_paragraph()
    return table

def add_bullets(doc, items):
    for item in items:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(3)
        p.add_run(item)

def diagram_structure(path):
    im = Image.new('RGB', (1400, 620), 'white'); d = ImageDraw.Draw(im)
    colors = ['#4F81BD', '#70AD47', '#ED7D31']; xs = [280, 700, 1120]
    for x, label, color in zip(xs, ['변화와\n다양성', '환경과\n에너지', '과학과\n미래 사회'], colors):
        d.ellipse((x-120, 150, x+120, 390), fill=color); centered(d, (x,270), label, font(34, True), 'white')
    arrow(d, (405,270), (575,270)); arrow(d, (825,270), (995,270))
    centered(d, (700, 510), '통합적 과학 소양 · 현상 이해 → 근거 기반 판단 → 실천', font(30, True), '#17365D')
    im.save(path)

def diagram_architecture(path):
    im = Image.new('RGB', (1500, 460), 'white'); d = ImageDraw.Draw(im)
    labels = ['과목\n통합과학2', '영역·단원\n3개 영역', '주제\n성취기준 연결', '학습 노드\n개념·연습·실험', '평가·피드백\n문항·오개념']
    xs = [150, 450, 750, 1050, 1350]
    for i, (x, label) in enumerate(zip(xs, labels)):
        d.rounded_rectangle((x-115, 150, x+115, 310), radius=20, fill='#EAF2F8' if i < 4 else '#D9EAD3', outline='#4F81BD', width=4)
        centered(d, (x,230), label, font(25, True), '#17365D')
        if i < 4: arrow(d, (x+125,230), (xs[i+1]-125,230), width=4)
    im.save(path)

def diagram_cycle(path):
    im = Image.new('RGB', (1200, 600), 'white'); d = ImageDraw.Draw(im)
    nodes = [('현상',(600,100)), ('질문',(930,250)), ('자료·모형',(800,450)), ('해석',(400,450)), ('판단·실천',(270,250))]
    for label, (x,y) in nodes:
        d.rounded_rectangle((x-110,y-45,x+110,y+45), radius=18, fill='#FFF2CC', outline='#C9A227', width=4)
        centered(d,(x,y),label,font(28,True),'#5B4A00')
    for (_, p1), (_, p2) in zip(nodes, nodes[1:] + nodes[:1]): arrow(d,p1,p2,width=4)
    centered(d,(600,560),'설명 중심 학습: 핵심 문장 → 개념 구분 → 예시 → 오개념 → 미니 확인',font(22),'#17365D')
    im.save(path)

def setup_doc():
    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Inches(.65); sec.bottom_margin = Inches(.65); sec.left_margin = Inches(.75); sec.right_margin = Inches(.75)
    styles = doc.styles
    normal = styles['Normal']
    normal.font.name = 'Malgun Gothic'; normal._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕'); normal.font.size = Pt(10)
    for name, size, color in [('Title', 24, BLUE), ('Heading 1', 16, BLUE), ('Heading 2', 12, '2F5597')]:
        st = styles[name]; st.font.name = 'Malgun Gothic'; st._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕'); st.font.size = Pt(size); st.font.color.rgb = RGBColor.from_string(color)
    return doc

def add_heading(doc, text, level=1):
    p = doc.add_heading(text, level=level)
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(5)
    return p

def main():
    structure = ASSETS / 'integrated_science2_structure.png'
    architecture = ASSETS / 'integrated_science2_architecture.png'
    cycle = ASSETS / 'integrated_science2_learning_cycle.png'
    diagram_structure(structure); diagram_architecture(architecture); diagram_cycle(cycle)
    doc = setup_doc()
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run('통합과학2 콘텐츠 작성 계획'); r.bold = True; r.font.size = Pt(25); r.font.color.rgb = RGBColor.from_string(BLUE)
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run('과학 학습소의 고1 과정 확장 및 개념·문항·삽화 설계안'); r.font.size = Pt(12); r.font.color.rgb = RGBColor.from_string(GRAY)
    doc.add_paragraph()
    p = doc.add_paragraph('작성 목적: 현재 과학 학습소의 중학교 중심 구조를 고1 통합과학2까지 확장하면서, 교육과정 근거·학습 화면 구조·콘텐츠 품질 기준을 하나의 실행 계획으로 정리한다.')
    p.paragraph_format.space_after = Pt(8)
    doc.add_picture(str(structure), width=Inches(6.6)); doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    p = doc.add_paragraph('그림 1. 통합과학2의 세 영역을 통합적 과학 소양으로 연결하는 구성'); p.alignment = WD_ALIGN_PARAGRAPH.CENTER; p.runs[0].italic = True

    add_heading(doc, '1. 현재 상태와 핵심 결론')
    add_bullets(doc, [
        '현재 과학 학습소는 영역·존·주제 구조를 바탕으로 주제별 개념(-T)과 연습(-P)을 분리해 제공하는 방향이 잡혀 있다.',
        '학습소에는 중1·중2 필터가 있으나, 고1 과목·과정 단계와 통합과학1·2를 식별하는 메타데이터 및 필터는 아직 확장해야 한다.',
        '통합과학2는 단순한 고등학교 주제 추가가 아니라, 변화와 다양성·환경과 에너지·과학과 미래 사회를 자료 해석과 실천 판단으로 연결하는 통합형 콘텐츠로 설계한다.',
        '개념 설명은 국어·영어 문법 학습소의 방식처럼 핵심 문장, 개념 구분, 예시, 대표 오개념, 짧은 확인 문제의 순서로 통일한다.'
    ])

    add_heading(doc, '2. 현재 앱 구조와 필요한 확장')
    add_table(doc, ['구분', '현재 구조', '통합과학2 확장 방향'], [
        ('콘텐츠 분류', '영역·존·주제 중심', '과목·학교급·학년·영역·단원·주제·성취기준을 함께 저장'),
        ('학습 노드', '개념(-T)과 연습(-P)', '개념·기억팩·연습·탐구/실험·통합문항으로 세분화'),
        ('필터', '전체·중1·중2 중심', '전체·중1·중2·고1 통합과학1·고1 통합과학2'),
        ('실험/탐구', '실험 영역과 학습 영역이 분리', '공통 메타데이터로 연결하고 과정·결과·안전 유의점까지 표시'),
        ('품질 점검', '문항 및 보기 편향 점검 진행', '최장 보기 정답 비율·정답 위치·해설 표현·교육과정 범위를 자동 점검')
    ], [1.1, 2.25, 3.05])
    doc.add_picture(str(architecture), width=Inches(6.6)); doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    p = doc.add_paragraph('그림 2. 과목에서 평가·피드백까지 이어지는 콘텐츠 데이터 구조'); p.alignment = WD_ALIGN_PARAGRAPH.CENTER; p.runs[0].italic = True

    add_heading(doc, '3. 통합과학2 교육과정 기준 목차')
    p = doc.add_paragraph('2022 개정 교육과정의 통합과학2는 다음 세 영역을 중심으로 구성한다. 세부 주제는 앱에서 단원·주제·개념 노드로 나누어 작성한다.')
    add_table(doc, ['영역', '작성할 핵심 주제', '콘텐츠 포인트'], [
        ('변화와 다양성', '지질 시대 환경 변화와 생물다양성\n변이와 자연선택\n산화·환원\n산·염기와 중화\n화학 반응과 에너지 출입', '시간축·증거·모형·반응 관찰을 연결하고, 생명·화학 개념을 자료 해석으로 통합'),
        ('환경과 에너지', '생태계 상호작용과 평형\n온실 효과·지구 온난화·기후 변화\n대기·해양 순환과 엘니뇨·사막화\n태양 에너지·핵융합\n발전·에너지 전환·효율·재생에너지', '관계망·순환·에너지 흐름을 도식과 그래프로 표현하고 선택·판단 문제로 확장'),
        ('과학과 미래 사회', '감염병과 과학\n빅데이터\n인공지능·로봇·사물인터넷\n과학기술 윤리와 시민 참여', '데이터 읽기, 불확실성, 사회적 의사결정, 책임 있는 기술 사용을 강조')
    ], [1.2, 2.8, 2.4])
    add_heading(doc, '교육과정 경계 메모', 2)
    add_bullets(doc, [
        '산·염기 단원은 아레니우스의 정의를 중심으로 하고, 중화 과정의 온도 변화와 지시약 색 변화처럼 관찰 가능한 현상을 우선한다.',
        '자연선택은 변이·환경 선택압·세대에 따른 빈도 변화의 연결을 설명하되, 고등학교 수준을 넘어서는 수학적 모델은 선택적으로만 사용한다.',
        '에너지와 기후 단원은 원인-과정-결과-대응의 흐름을 분명히 하고, 자료 출처와 단위 읽기를 함께 가르친다.',
        '과학과 미래 사회 단원은 기술의 장점만 나열하지 않고 개인정보, 편향, 안전, 접근성, 시민 참여를 함께 다룬다.'
    ])

    add_heading(doc, '4. 주제별 콘텐츠 작성 템플릿')
    add_table(doc, ['노드', '필수 구성', '작성 규칙'], [
        ('개념 페이지', '핵심 문장·개념 정의·관계 모형·예시·오개념·연계 개념', '첫 화면에서 한 문장으로 답하고, 뒤에서 이유와 모형을 단계적으로 확장'),
        ('기억팩', '정의·비교·대표 예·한 줄 암기·미니 확인', '비슷한 개념을 표로 구분하고, 단순 암기보다 구별 기준을 제시'),
        ('연습 문제', '개념 확인→설명→자료 해석→통합 적용', '한 주제당 난이도와 문항 유형을 분산하고 보기 길이·정답 위치를 점검'),
        ('탐구/실험', '질문·준비물·절차·안전·관찰·해석·한계', '그림은 장치와 변인을 명확히 하는 경우에만 사용'),
        ('해설/피드백', '정답 근거·오답 이유·다음 개념 연결', '정답만 반복하지 않고 오답이 생기는 사고 경로를 설명')
    ], [1.15, 2.65, 2.6])
    doc.add_picture(str(cycle), width=Inches(5.9)); doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    p = doc.add_paragraph('그림 3. 설명형 학습의 기본 순환: 현상에서 판단과 실천까지'); p.alignment = WD_ALIGN_PARAGRAPH.CENTER; p.runs[0].italic = True

    add_heading(doc, '5. 삽화 활용 원칙')
    add_bullets(doc, [
        '삽화는 장식보다 설명을 위해 사용한다. 그림을 보지 않아도 되는 경우에는 넣지 않고, 그림을 통해 관계·변화·순서를 더 빨리 이해할 수 있을 때 사용한다.',
        '권장 유형: 지질 시대 타임라인, 산화·환원 입자/전자 이동 모형, 중화 실험 장치와 pH 변화, 먹이망과 에너지 피라미드, 온실 효과 에너지 흐름, 발전·에너지 전환 흐름도, 데이터-인공지능 처리 과정.',
        '모든 삽화에는 짧은 캡션과 학습 질문을 붙인다. 예: “이 그림에서 에너지가 이동하는 방향은 어디인가?”',
        '색상만으로 의미를 구분하지 않고 라벨·기호·선 종류를 함께 사용하여 접근성을 확보한다.',
        '실험 삽화에는 안전 주의점을 함께 표시하고, 실제 장치와 모형의 차이를 명시한다.'
    ])

    add_heading(doc, '6. 데이터 모델 및 화면 작업 계획')
    p = doc.add_paragraph('각 노드에 다음 메타데이터를 공통으로 부여한다: schoolStage, course, grade, domain, unit, topic, nodeKind, achievementStandards, prerequisiteTopicIds, illustrationType, difficulty.')
    add_table(doc, ['단계', '작업', '완료 기준'], [
        ('1단계', '과목·학교급·학년 메타데이터와 필터 추가', '고1 통합과학1·2가 중1·중2와 충돌 없이 표시되고, 학습·실험 화면에서 동일 기준으로 필터링'),
        ('2단계', '변화와 다양성 콘텐츠 작성', '5개 핵심 주제의 개념·기억팩·연습·필요 삽화 완성'),
        ('3단계', '환경과 에너지 콘텐츠 작성', '생태계·기후·에너지 전환을 관계망과 그래프로 연결'),
        ('4단계', '과학과 미래 사회 콘텐츠 작성', '감염병·데이터·AI·윤리의 자료 기반 문항 완성'),
        ('5단계', '통합 문항·품질 자동 점검', '정답 위치·최장 보기 정답 비율 40% 이하·표현·교육과정 범위 점검 통과')
    ], [0.75, 3.1, 2.55])

    add_heading(doc, '7. 초기 백로그')
    add_table(doc, ['우선순위', '주제', '산출물', '상태'], [
        ('P0', '메타데이터·필터', '모델·필터·기본 테스트', '착수'),
        ('P0', '지질 시대와 생물다양성', '타임라인 삽화·개념·자료 문항', '대기'),
        ('P0', '생태계 상호작용과 평형', '먹이망·에너지 피라미드·탐구', '대기'),
        ('P1', '산화·환원 / 산·염기·중화', '입자 모형·실험 삽화·해설', '대기'),
        ('P1', '기후 변화와 대기·해양 순환', '순환도·그래프·대응 문항', '대기'),
        ('P1', '에너지 전환과 재생에너지', '전환 흐름도·효율 문항', '대기'),
        ('P2', '감염병·빅데이터·AI·윤리', '자료 읽기·토론형 문항', '대기')
    ], [0.7, 2.0, 2.7, 1.0])

    add_heading(doc, '8. 검수 체크리스트')
    add_bullets(doc, [
        '교육과정 용어가 중학교 개념과 고등학교 개념 사이에서 일관되며, 정의의 범위가 과도하게 넓거나 좁지 않은가?',
        '개념 설명이 핵심 문장→구분 기준→예시→오개념→미니 확인 순서로 읽히는가?',
        '객관식 보기의 길이와 문장 구조가 자연스럽고, 최장 보기가 정답인 비율이 40% 이하인가?',
        '정답 번호가 특정 위치에 몰리지 않고, 보기 순서 랜덤화 후에도 해설과 정답 매핑이 유지되는가?',
        '삽화가 학습 질문과 연결되고, 라벨·단위·방향·범례가 충분한가?',
        '개념 노드와 연습 노드가 서로 연결되고, 선수 개념이 없는 학습자도 진입할 수 있는가?'
    ])

    add_heading(doc, '9. 참고 기준')
    refs = [
        '한국대학교육협의회, 2022 개정 교육과정 통합과학2 예시 문항 자료: https://www.kcue.or.kr/_upload/high/2024/09/30/application_75c9d84d809946455784c54988d792b7.pdf',
        '한국과학창의재단, 2022 개정 과학과 교육과정 개발 자료: https://kofac-cdn.kofac.re.kr/kofac/jnrepo/upload/jnBrdBoard/202304/f7fb13a6ded2492cb2d6763c908d5bfd_1682062999298.pdf',
        '경기도교육청, 2022 개정 교육과정 관련 자료: https://www.goe.go.kr/resource/goe/na/bbs_2675/2025/11/440be2e7-ba28-4f17-ad8f-1fec4a47af70.pdf',
        '통합과학2 단원 구성 참고 자료: https://www.wonedu.org/hs-science/%ED%86%B5%ED%95%A9%EA%B3%BC%ED%95%992/'
    ]
    for ref in refs:
        doc.add_paragraph(ref, style='List Bullet')
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(10)
    r = p.add_run('다음 실행 권장: 1단계 메타데이터·필터를 먼저 적용한 뒤, 변화와 다양성의 첫 주제인 “지질 시대 환경 변화와 생물다양성”부터 개념 페이지와 삽화를 실제 앱 데이터로 작성한다.')
    r.bold = True; r.font.color.rgb = RGBColor.from_string(BLUE)
    out = DOCS / '통합과학2_콘텐츠작성_계획서.docx'
    doc.save(out)
    print(out)

if __name__ == '__main__':
    main()
