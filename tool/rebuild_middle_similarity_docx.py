from pathlib import Path
import shutil

from PIL import Image, ImageDraw, ImageFont
from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_SECTION
from docx.shared import Inches, Pt, RGBColor


ROOT = Path('docs')
FONT_PATH = Path(r'C:\Windows\Fonts\malgun.ttf')
FONT_BOLD_PATH = Path(r'C:\Windows\Fonts\malgunbd.ttf')


def font(size, bold=False):
    path = FONT_BOLD_PATH if bold and FONT_BOLD_PATH.exists() else FONT_PATH
    return ImageFont.truetype(str(path), size)


def base_canvas():
    return Image.new('RGB', (1200, 720), 'white')


def line(draw, a, b, fill='#1f2937', width=5):
    draw.line((a[0], a[1], b[0], b[1]), fill=fill, width=width)


def label(draw, text, xy, color='#111827', size=30, bold=False):
    draw.text(xy, text, fill=color, font=font(size, bold))


def triangle(draw, a, b, c, outline='#1f2937', width=5, fill='#eef6ff'):
    draw.polygon([a, b, c], fill=fill)
    line(draw, a, b, outline, width)
    line(draw, b, c, outline, width)
    line(draw, c, a, outline, width)


def make_diagram(level, path):
    image = base_canvas()
    draw = ImageDraw.Draw(image)
    if level == '39':
        triangle(draw, (120, 560), (330, 180), (470, 560), fill='#e8f4ff')
        triangle(draw, (710, 560), (850, 300), (1010, 560), outline='#157a6e', fill='#eafaf5')
        label(draw, '△ABC', (230, 600), '#1d4ed8', 30, True)
        label(draw, '△DEF', (810, 600), '#157a6e', 30, True)
        label(draw, 'AA · SAS · SSS', (370, 70), '#111827', 34, True)
        label(draw, '대응각 같음', (85, 125), '#1d4ed8', 23)
        label(draw, '대응변의 비 같음', (720, 125), '#157a6e', 23)
    elif level == '40':
        triangle(draw, (130, 570), (300, 190), (480, 570), fill='#e8f4ff')
        triangle(draw, (700, 570), (850, 250), (1060, 570), outline='#157a6e', fill='#eafaf5')
        line(draw, (165, 505), (445, 505), '#2563eb', 10)
        line(draw, (745, 505), (1015, 505), '#059669', 10)
        label(draw, '8', (290, 515), '#1d4ed8', 28, True)
        label(draw, '12', (865, 515), '#047857', 28, True)
        label(draw, '2 : 3', (500, 100), '#111827', 38, True)
        label(draw, '길이 · 높이 · 둘레', (390, 650), '#111827', 25)
    elif level == '74':
        triangle(draw, (600, 100), (140, 620), (1060, 620), fill='#f8fbff')
        d = (370, 360)
        e = (830, 360)
        line(draw, d, e, '#2563eb', 7)
        draw.polygon([(600, 100), d, e], fill='#dbeafe')
        label(draw, '넓이비 = 닮음비²', (360, 45), '#111827', 34, True)
        label(draw, '1 : 4', (515, 390), '#1d4ed8', 30, True)
        label(draw, '부피비 = 닮음비³', (405, 670), '#047857', 25)
    elif level == '75':
        triangle(draw, (600, 90), (150, 620), (1050, 620), fill='#f8fbff')
        d, e = (380, 360), (820, 360)
        line(draw, d, e, '#dc2626', 8)
        line(draw, (150, 620), (1050, 620), '#2563eb', 8)
        label(draw, 'D', (350, 330), '#dc2626', 28, True)
        label(draw, 'E', (830, 330), '#dc2626', 28, True)
        label(draw, 'DE ∥ BC', (455, 395), '#dc2626', 32, True)
        label(draw, 'AD : AB = DE : BC', (330, 680), '#111827', 27)
    else:
        triangle(draw, (600, 80), (150, 630), (1050, 630), fill='#f8fbff')
        m1, m2, m3 = (375, 355), (825, 355), (600, 630)
        line(draw, (600, 80), m3, '#2563eb', 5)
        line(draw, (150, 630), m2, '#2563eb', 5)
        line(draw, (1050, 630), m1, '#2563eb', 5)
        draw.ellipse((590, 345, 610, 365), fill='#dc2626')
        label(draw, 'G', (620, 330), '#dc2626', 30, True)
        label(draw, '6조각의 넓이가 같음', (385, 35), '#111827', 34, True)
        label(draw, 'AG : GD = 2 : 1', (430, 680), '#1d4ed8', 27)
    image.save(path)


CONTENT = {
    '39': {
        'title': '삼각형의 닮음 조건',
        'subtitle': 'M G E O 39 · 중2 도형의 닮음',
        'concepts': [
            ('닮음의 뜻', '사진을 일정한 비율로 키우거나 줄여서 모양이 같아지면 두 도형은 닮음이야. △ABC ∽ △DEF처럼 대응 순서대로 써. 대응변의 비는 모두 같고 대응각은 각각 같아. 합동은 닮음비가 1 : 1인 특별한 경우야.'),
            ('삼각형의 닮음 조건', 'SSS는 세 쌍의 대응변의 비가 같을 때, SAS는 두 쌍의 대응변의 비와 그 끼인각이 같을 때, AA는 두 쌍의 대응각이 같을 때야. 세 각의 합이 180°라서 각은 두 개만 확인하면 돼.'),
            ('조건을 적용하는 순서', '먼저 꼭짓점의 대응 순서를 맞춰. 그다음 길이의 비인지 각의 크기인지 구분하고, SAS라면 반드시 두 변 사이의 끼인각인지 확인해. 직각이등변삼각형은 항상 닮음이지만 이등변삼각형이라는 사실만으로는 부족해.'),
        ],
        'examples': ['AB=6, AC=8, ∠A=50°와 DE=9, DF=12, ∠D=50° → 6:9=8:12=2:3이고 끼인각이 같으므로 SAS 닮음이야.', '세 변이 4, 6, 8과 6, 9, 12 → 대응변의 비가 모두 2:3이므로 SSS 닮음이야.', '∠A=55°, ∠E=70°인 △ABC ∽ △DEF → ∠B=70°, 따라서 ∠F=55°야.', '∠A=90°, AH⊥BC, BH=4, CH=9 → AH²=BH×CH=36이므로 AH=6이야.'],
        'close': '대응 순서, 대응변의 비, 끼인각, 각 두 개를 차례로 확인해. SSS·SAS·AA가 삼각형의 닮음 조건이야.',
    },
    '40': {
        'title': '닮음비로 길이 구하기',
        'subtitle': 'M G E O 40 · 중2 도형의 닮음',
        'concepts': [
            ('닮음비와 길이', '닮음비가 m : n이면 대응변과 높이의 비도 m : n이야. 작은 도형의 길이에 n/m을 곱하면 큰 도형의 대응 길이를 구할 수 있어.'),
            ('둘레와 넓이 구분', '둘레는 길이를 더한 값이라 닮음비와 같은 비가 돼. 넓이는 가로와 세로가 함께 변해서 닮음비의 제곱을 써. 길이를 넓이처럼 제곱하면 안 돼.'),
            ('그림자와 축척', '같은 시각의 그림자는 햇빛이 평행해서 생기는 AA 닮음이야. 축척은 지도와 실제 길이의 비라서 같은 단위로 바꾼 뒤 비례식을 세우면 돼.'),
        ],
        'examples': ['닮음비 2 : 3, 작은 변 8 → 큰 변은 8×3÷2=12야.', '닮음비 3 : 5, 큰 변 15 → 작은 변은 15×3÷5=9야.', '닮음비 2 : 5, 작은 둘레 12 → 큰 둘레는 12×5÷2=30이야.', '키 1.6m, 그림자 2m, 나무 그림자 10m → 나무 높이는 1.6×10÷2=8m야.', '축척 1 : 25000 지도에서 8cm → 8×25000=200000cm=2km야.'],
        'close': '변·높이·둘레는 닮음비 그대로, 넓이는 제곱, 부피는 세제곱이야. 그림자와 축척도 대응하는 양의 순서를 지켜.',
    },
    '74': {
        'title': '닮은 도형의 넓이비와 부피비',
        'subtitle': 'M G E O 74 · 중2 도형의 닮음',
        'concepts': [
            ('넓이의 비', '닮음비가 m : n이면 밑변과 높이도 m : n으로 변해. 넓이는 밑변×높이÷2라서 m² : n²이 돼. 겉넓이도 넓이의 합이므로 같은 제곱비를 써.'),
            ('부피의 비', '가로·세로·높이가 모두 같은 비로 변하면 부피는 세 길이를 곱하니까 m³ : n³이야. 원기둥이나 원뿔도 닮은 입체라면 같은 원리를 적용해.'),
            ('비를 거꾸로 읽기', '넓이비에서 닮음비를 찾을 때는 제곱근, 부피비에서 찾을 때는 세제곱근을 생각해. 높이만 절반인 원뿔의 물 부피가 절반이 아닌 이유도 세 방향이 함께 줄기 때문이야.'),
        ],
        'examples': ['닮음비 2 : 3, 작은 넓이 20 → 큰 넓이는 20×9÷4=45야.', '넓이비 4 : 9, 작은 변 6 → 닮음비 2 : 3이므로 큰 변은 9야.', '닮음비 1 : 3, 작은 부피 2π → 큰 부피는 2π×3³=54π야.', '부피비 8 : 27 → 닮음비 2 : 3, 겉넓이비는 4 : 9야.', '높이 12인 원뿔 그릇에 높이 6까지 물을 부으면 부피비는 (1/2)³이야.'],
        'close': '넓이와 겉넓이는 제곱, 부피는 세제곱이야. 넓이비와 부피비에서 닮음비를 거꾸로 찾는 것도 연습해.',
    },
    '75': {
        'title': '평행선과 선분의 비',
        'subtitle': 'M G E O 75 · 중2 도형의 닮음',
        'concepts': [
            ('삼각형에서 평행선', '△ABC에서 DE∥BC이면 △ADE∽△ABC야. 그래서 AD : AB = AE : AC = DE : BC가 돼. 조각끼리의 비 AD : DB = AE : EC도 함께 기억해.'),
            ('평행선의 역', 'AD : DB = AE : EC처럼 두 직선에서 잘린 조각의 비가 같으면 DE∥BC라고 거꾸로 판단할 수 있어. 작은 삼각형과 큰 삼각형의 비인지 조각끼리의 비인지 먼저 구분해.'),
            ('중점연결정리', '삼각형의 두 변의 중점을 이은 선분은 나머지 한 변과 평행하고 길이는 절반이야. 세 변의 중점을 이은 삼각형은 원래 삼각형과 닮음비 1 : 2라서 넓이는 1 : 4야.'),
        ],
        'examples': ['AD=3, AB=9, BC=12, DE∥BC → DE=12×3÷9=4야.', 'AD:DB=4:6, AE=6 → 4:6=6:EC라서 EC=9야.', '세 평행선에서 4:6=x:9 → x=4×9÷6=6이야.', 'BC=14인 삼각형의 중점연결선 MN → MN=14÷2=7이야.', '세 변 8, 10, 12인 삼각형의 중점 삼각형 둘레 → 30÷2=15야.'],
        'close': '평행선이면 닮음과 비례식을 먼저 찾아. 중점 두 개면 평행·절반, 넓이는 길이비의 제곱을 떠올려.',
    },
    '76': {
        'title': '무게중심과 넓이',
        'subtitle': 'M G E O 76 · 중2 삼각형의 성질',
        'concepts': [
            ('중선과 무게중심', '꼭짓점과 마주 보는 변의 중점을 이은 선분이 중선이야. 세 중선은 한 점에서 만나고 그 점이 무게중심 G야. G는 꼭짓점 쪽부터 AG : GD = 2 : 1로 나눠.'),
            ('무게중심과 넓이', '중선 하나는 삼각형 넓이를 이등분해. 세 중선을 모두 그으면 같은 넓이의 6조각이 생기고, △GAB·△GBC·△GCA는 각각 전체 넓이의 1/3이야.'),
            ('다른 중심과 구분하기', '외심은 세 변의 수직이등분선, 내심은 세 내각의 이등분선, 무게중심은 세 중선의 교점이야. 정삼각형에서만 세 중심이 한 점으로 겹쳐.'),
        ],
        'examples': ['AG=10 → AG:GD=2:1이므로 GD=5야.', '중선 AD=15 → AG=15×2÷3=10이야.', '△ABC의 넓이가 36 → △GBC의 넓이는 36÷3=12야.', '넓이 48인 삼각형의 6조각 중 한 조각 → 48÷6=8이야.', 'G를 지나 BC와 평행한 EF, BC=18 → 닮음비 2:3이므로 EF=12야.', 'AD=27인 이중 무게중심 → GD=9, G′D=3이므로 AG′=24야.'],
        'close': '중선의 교점은 무게중심, 꼭짓점 쪽 비는 2 : 1, 넓이는 3등분과 6등분을 기억해. 외심·내심과 선의 종류를 섞지 마.',
    },
}


def set_run_font(run, size=10.5, bold=False, color='000000'):
    run.font.name = 'Malgun Gothic'
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.color.rgb = RGBColor.from_string(color)


def add_paragraph(doc, text, size=10.5, bold=False, color='000000', space_after=5):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing = 1.18
    r = p.add_run(text)
    set_run_font(r, size, bold, color)
    return p


def build_doc(level, data, image_path):
    matches = list(ROOT.glob(f'*M-GEO-{level}*.docx'))
    if not matches:
        raise FileNotFoundError(f'M-GEO-{level} docx not found')
    output = matches[0]
    backup = output.with_name(output.name + '.bak_20261027c')
    if not backup.exists():
        shutil.copy2(output, backup)

    doc = Document()
    section = doc.sections[0]
    section.top_margin = Inches(0.65)
    section.bottom_margin = Inches(0.65)
    section.left_margin = Inches(0.75)
    section.right_margin = Inches(0.75)
    normal = doc.styles['Normal']
    normal.font.name = 'Malgun Gothic'
    normal.font.size = Pt(10.5)
    for style_name, size in [('Title', 22), ('Heading 1', 15), ('Heading 2', 12)]:
        style = doc.styles[style_name]
        style.font.name = 'Malgun Gothic'
        style.font.size = Pt(size)
        style.font.bold = True
        style.font.color.rgb = RGBColor(0, 0, 0)

    title = doc.add_paragraph(style='Title')
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = title.add_run(data['title'])
    set_run_font(r, 22, True)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run_font(p.add_run(data['subtitle']), 10.5, False, '4B5563')
    add_paragraph(doc, '이 문서는 앱의 개념 페이지와 같은 순서로 뜻, 설명, 유형별 예제를 정리한 학습 자료야.', 10.5, False, '374151', 12)

    doc.add_picture(str(image_path), width=Inches(6.0))
    doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    cap = doc.add_paragraph()
    cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run_font(cap.add_run('참고 그림: 개념의 핵심 관계를 한눈에 보기'), 9, False, '6B7280')

    for index, (heading, body) in enumerate(data['concepts'], 1):
        doc.add_heading(f'{index}. {heading}', level=1)
        add_paragraph(doc, body, 11, False, '111827', 8)

    doc.add_heading('유형별 예제', level=1)
    for index, example in enumerate(data['examples'], 1):
        p = doc.add_paragraph(style='List Number')
        p.paragraph_format.space_after = Pt(5)
        p.paragraph_format.line_spacing = 1.15
        set_run_font(p.add_run(example), 10.5)

    doc.add_heading('최종정리', level=1)
    add_paragraph(doc, data['close'], 11, True, '111827', 6)
    add_paragraph(doc, '개념이해 문제에서는 그림의 대응 순서와 문제에서 묻는 양을 먼저 확인한 뒤 계산해.', 10.5, False, '374151', 0)
    doc.save(output)
    return output


def main():
    image_dir = Path('tool/_mgeo_similarity_work')
    image_dir.mkdir(parents=True, exist_ok=True)
    try:
        outputs = []
        for level, data in CONTENT.items():
            image_path = image_dir / f'M-GEO-{level}.png'
            make_diagram(level, image_path)
            outputs.append(build_doc(level, data, image_path))
        for output in outputs:
            print(output)
    finally:
        shutil.rmtree(image_dir, ignore_errors=True)


if __name__ == '__main__':
    main()
