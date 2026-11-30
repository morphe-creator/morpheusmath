from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.shared import Cm, Pt, RGBColor
from docx.oxml.ns import qn, nsdecls
from docx.oxml import parse_xml


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")
OUT = ROOT / "docs"

DOCS = [
    {
        "id": "M-GEO-68",
        "name": "다면체의 구성",
        "file": "개념정리_중1도형_M-GEO-68_다면체의구성.docx",
        "meaning": "다면체는 평평한 다각형 면으로 둘러싸인 입체야. 면이 만나는 선은 모서리, 모서리가 만나는 점은 꼭짓점이라고 불러.",
        "derivation": "n각기둥은 밑면 2개와 옆면 n개라서 면이 n+2개야. 밑면의 모서리 2n개에 옆으로 잇는 n개를 더하면 모서리는 3n개, 꼭짓점은 위아래 밑면에 n개씩 있어 2n개야. n각뿔은 밑면 1개와 옆면 n개라서 면이 n+1개고, 모서리는 2n개, 꼭짓점은 n+1개야.",
        "remember": "문제에서 면·모서리·꼭짓점의 순서를 먼저 확인해. 수가 거꾸로 나오면 각기둥은 3n, 각뿔은 2n을 이용해 밑면의 변 수를 찾아.",
        "examples": [
            ("각기둥 면 수", "밑면이 오각형인 각기둥의 면 수", "5+2=7개"),
            ("각기둥 모서리 수", "밑면이 오각형인 각기둥의 모서리 수", "3×5=15개"),
            ("각기둥 꼭짓점 수", "밑면이 오각형인 각기둥의 꼭짓점 수", "2×5=10개"),
            ("각뿔의 세 수", "밑면이 사각형인 각뿔의 면·모서리·꼭짓점", "5·8·5"),
            ("각뿔대 판별", "각뿔을 밑면과 평행하게 자른 입체", "각뿔대"),
            ("역산", "모서리 18개인 각기둥의 밑면", "3n=18이므로 육각기둥"),
        ],
    },
    {
        "id": "M-GEO-69",
        "name": "부채꼴 중심각의 성질",
        "file": "개념정리_중1도형_M-GEO-69_부채꼴중심각의성질.docx",
        "meaning": "같은 원에서는 호의 길이와 부채꼴의 넓이가 중심각에 정비례해. 중심각이 차지하는 원의 비율을 그대로 호와 넓이에 적용하면 돼.",
        "derivation": "호의 길이는 2πr×중심각/360°이고 부채꼴 넓이는 πr²×중심각/360°야. 주어진 호나 넓이를 식에 거꾸로 넣으면 중심각을 찾을 수 있어.",
        "remember": "중심각이 2배가 되면 같은 원에서 호와 넓이도 2배가 돼. 하지만 현의 길이는 중심각에 항상 정비례하지 않아.",
        "examples": [
            ("중심각 2배", "같은 원에서 중심각을 60°에서 120°로 바꾸면", "호와 넓이 모두 2배"),
            ("호로 중심각", "r=6cm, 호=2πcm", "2π=12π×θ/360°이므로 θ=60°"),
            ("넓이로 중심각", "r=6cm, 넓이=9πcm²", "9π=36π×θ/360°이므로 θ=90°"),
            ("삼각형 해석", "호=2πcm, r=6cm", "1/2×2π×6=6πcm²"),
            ("정비례 판단", "중심각에 정비례하지 않는 양", "현의 길이"),
            ("연결 계산", "r=4cm, 중심각=90°인 호", "2π×4×90/360°=2πcm"),
        ],
    },
    {
        "id": "M-GEO-70",
        "name": "색칠한 부분",
        "file": "개념정리_중1도형_M-GEO-70_색칠한부분.docx",
        "meaning": "색칠한 부분은 전체 도형에서 빈 부분을 빼거나, 같은 조각을 더해서 구해. 먼저 넓이를 묻는지 둘레를 묻는지 확인해.",
        "derivation": "반원은 원의 절반이라 1/2πr²이고, 사분원은 원의 1/4이야. 중심각이 120°인 부채꼴은 전체 원의 1/3이므로 πr²×1/3으로 계산해.",
        "remember": "현과 호 사이가 색칠되면 활꼴, 반지름 둘과 호 사이가 색칠되면 부채꼴이야. 둘레 문제에서는 직선으로 된 지름이나 반지름도 빠뜨리지 않아.",
        "examples": [
            ("활꼴 이름", "현과 호로 둘러싸인 색칠 영역", "활꼴"),
            ("반원 넓이", "r=4cm인 반원", "1/2×π×4²=8πcm²"),
            ("사분원 2개", "r=4cm인 사분원 2개의 넓이", "반원이라 8πcm²"),
            ("부채꼴", "r=6cm, 중심각=120°", "π×6²×120/360°=12πcm²"),
            ("반원 둘레", "r=4cm인 반원", "지름 8+호 4π=(8+4π)cm"),
            ("뺀 넓이", "한 변 4cm 정사각형에서 r=2cm 반원 제거", "16−2πcm²"),
        ],
    },
    {
        "id": "M-GEO-71",
        "name": "원뿔 전개도·원뿔대",
        "file": "개념정리_중1도형_M-GEO-71_원뿔전개도·원뿔대.docx",
        "meaning": "원뿔을 펼치면 옆면은 부채꼴, 밑면은 원이 돼. 전개도 부채꼴의 호를 말아 밑면 원을 만들기 때문에 호의 길이와 밑면 원주는 같아.",
        "derivation": "밑면 반지름을 r, 모선을 ℓ이라 하면 2πr=2πℓ×중심각/360°야. 옆넓이는 1/2×호×ℓ=πrℓ이고, 겉넓이는 πr²+πrℓ이 돼. 원뿔대 부피는 1/3π(R²+Rr+r²)h야.",
        "remember": "원뿔대는 원뿔을 밑면과 평행하게 잘라 낸 입체라서 두 밑면이 원이고 옆면은 사다리꼴이야. 큰 반지름 R과 작은 반지름 r을 섞지 않아.",
        "examples": [
            ("전개도 중심각", "r=3cm, ℓ=6cm", "360°×3/6=180°"),
            ("옆넓이", "r=3cm, ℓ=5cm", "π×3×5=15πcm²"),
            ("겉넓이", "r=3cm, ℓ=5cm", "π×3²+15π=24πcm²"),
            ("원뿔대 부피", "R=4cm, r=2cm, h=3cm", "1/3π(16+8+4)×3=28πcm³"),
            ("원뿔대 판별", "원뿔을 평행하게 자른 입체", "원뿔대"),
            ("호와 원주", "원뿔 전개도에서 부채꼴 호", "밑면 원의 둘레와 같아"),
        ],
    },
    {
        "id": "M-GEO-72",
        "name": "구와 원기둥",
        "file": "개념정리_중1도형_M-GEO-72_구와원기둥.docx",
        "meaning": "구의 겉넓이는 4πr², 부피는 4/3πr³이야. 원기둥은 같은 원이 높이만큼 쌓인 모양이라 부피가 πr²h야.",
        "derivation": "반구의 곡면은 2πr²이고 밑면까지 포함하면 3πr²야. 반구 부피는 구의 절반이라 2/3πr³이고, 높이가 구의 지름인 원기둥과 비교하면 원뿔·구·원기둥의 부피 비가 1:2:3이 돼.",
        "remember": "반구 겉넓이를 물을 때 밑면 포함 여부를 먼저 읽어. 구를 꼭 감싸는 원기둥의 높이는 구의 지름 2r이야.",
        "examples": [
            ("반구 겉넓이", "r=3cm, 밑면 포함", "3π×3²=27πcm²"),
            ("반구 부피", "r=3cm", "2/3π×3³=18πcm³"),
            ("부피 비", "원뿔·구·원기둥, 높이는 지름", "1:2:3"),
            ("감싸는 원기둥", "r=3cm인 구", "원기둥 높이=6cm"),
            ("원기둥 부피", "r=3cm, h=6cm", "π×3²×6=54πcm³"),
            ("구 겉넓이", "r=3cm", "4π×3²=36πcm²"),
        ],
    },
]


def set_run_font(run, size=10.5, bold=False, color=None):
    run.font.name = "맑은 고딕"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "맑은 고딕")
    run.font.size = Pt(size)
    run.bold = bold
    if color:
        run.font.color.rgb = RGBColor(*color)


def add_text(doc, text, size=10.5, bold=False, color=None, align=None):
    p = doc.add_paragraph()
    if align:
        p.alignment = align
    run = p.add_run(text)
    set_run_font(run, size=size, bold=bold, color=color)
    p.paragraph_format.space_after = Pt(5)
    return p


def build(item):
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Cm(1.5)
    section.bottom_margin = Cm(1.5)
    section.left_margin = Cm(1.7)
    section.right_margin = Cm(1.7)

    title = doc.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title.add_run(f"중1 도형 개념정리 · {item['id']}\n{item['name']}")
    set_run_font(run, size=20, bold=True, color=(31, 78, 121))
    title.paragraph_format.space_after = Pt(14)

    add_text(doc, "친구에게 설명하듯 읽고, 마지막 예제로 바로 확인해 봐.", size=11, color=(89, 89, 89), align=WD_ALIGN_PARAGRAPH.CENTER)

    for heading, body in [
        ("1. 뜻", item["meaning"]),
        ("2. 왜 그런지", item["derivation"]),
        ("3. 기억할 점", item["remember"]),
    ]:
        add_text(doc, heading, size=14, bold=True, color=(31, 78, 121))
        add_text(doc, body, size=11)

    add_text(doc, "【유형별 예제】", size=15, bold=True, color=(31, 78, 121))
    add_text(doc, "문제 유형마다 하나씩 골라 계산 흐름을 확인해 봐.", size=10.5, color=(89, 89, 89))
    table = doc.add_table(rows=1, cols=3)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = "Table Grid"
    headers = ["유형", "문제", "독립 계산 답"]
    for cell, text in zip(table.rows[0].cells, headers):
        cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
        cell.text = ""
        p = cell.paragraphs[0]
        r = p.add_run(text)
        set_run_font(r, size=10, bold=True, color=(255, 255, 255))
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        cell._tc.get_or_add_tcPr().append(parse_xml('<w:shd {} w:fill="1F4E79"/>'.format(nsdecls("w"))))
    for kind, question, answer in item["examples"]:
        cells = table.add_row().cells
        for cell, text in zip(cells, [kind, question, answer]):
            cell.text = ""
            p = cell.paragraphs[0]
            r = p.add_run(text)
            set_run_font(r, size=9.5)
            p.paragraph_format.space_after = Pt(0)
    for row in table.rows:
        row.cells[0].width = Cm(3.2)
        row.cells[1].width = Cm(7.6)
        row.cells[2].width = Cm(5.0)

    add_text(doc, "검산 메모: π는 그대로 두고, 각도·반지름·높이를 식에 대입한 뒤 단위를 확인해.", size=10, color=(89, 89, 89))
    path = OUT / item["file"]
    doc.save(path)
    print(path)


for entry in DOCS:
    build(entry)
