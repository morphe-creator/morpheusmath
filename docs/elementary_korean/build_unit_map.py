#!/usr/bin/env python3
"""초1~2 국어 단원 지도 md + docx를 같은 번호로 생성한다."""
from __future__ import annotations

from pathlib import Path

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

OUT = Path(__file__).resolve().parent

PRINCIPLES = [
    "놀이형 그림책 수업이다. 구몬식 문제지(반복 빈칸·기계적 문항 나열) 형태는 쓰지 않는다.",
    "한 놀이의 호흡은 3~5분. 아이가 한 장면·한 문장·한 말풍선을 끝까지 해 보고 바로 반응을 받는다.",
    "읽어 주기(TTS)와 효과음을 쓴다. 화면의 말은 스피커 아이콘으로 들을 수 있다.",
    "네 가지 놀이 틀을 단원에 배정한다: 그림책 모험, 말덩어리, 표정·말풍선 탐정, 동화 도감.",
    "한 단원은 가능하면 네 틀을 짧은 챕터 한 호흡으로 묶고, 여의치 않으면 주 틀 1~2개를 앞에 둔다.",
    "이 지도의 단원명은 2022 개정 교육과정 1~2학년군 성취기준을 바탕으로 한 모페스쿨 자체 구성이다. 특정 교과서 출판사의 단원명을 그대로 옮기지 않았다.",
    "1-1·1-2·2-1·2-2 전 24단원을 챕터로 모두 채웠다. 모든 챕터는 네 틀(그림책 3장면 → 말덩어리 3문항 → 표정·말풍선 탐정 3문항 → 동화 도감)을 한 호흡으로 묶는다. 표의 놀이 틀 칸은 그 단원에서 특히 힘을 준 틀이다.",
    "앱에서는 챕터 고르기 화면에서 학년·학기 탭으로 단원을 고른다. 각 학기 첫 단원은 늘 열려 있고, 앞 단원을 마치면 다음 단원이 열린다.",
]

# (code, title, goals, frames, status)
# frames: 그림책 모험 / 말덩어리 / 표정·말풍선 탐정 / 동화 도감 / 전 틀
UNITS = {
    "1학년 1학기": [
        ("1-1-01", "안녕, 우리 학교", "인사하기, 자기소개, 학교 언어예절의 첫걸음", "그림책 모험, 동화 도감", "완성"),
        ("1-1-02", "자음과 모음을 만나요", "한글 자모의 이름과 소리", "그림책 모험, 말덩어리", "완성"),
        ("1-1-03", "소리가 글자가 돼요", "자음·모음을 모아 음절·짧은 낱말 읽기", "그림책 모험, 말덩어리", "완성"),
        ("1-1-04", "낱말을 읽어요", "가까운 사물·이름 낱말을 소리 내어 읽기", "그림책 모험, 동화 도감", "완성"),
        ("1-1-05", "문장을 읽어요", "짧은 문장, 띄어 읽는 감각", "말덩어리, 그림책 모험", "완성"),
        ("1-1-06", "내 마음을 말해요", "기쁨·슬픔 등 감정 낱말로 느낌 표현하기", "표정·말풍선 탐정, 동화 도감", "완성"),
    ],
    "1학년 2학기": [
        ("1-2-01", "숲속 팻말과 받침", "받침이 있는 말의 소리와 뜻(산·밤·꽃, 받/밭 등)", "전 틀", "완성"),
        ("1-2-02", "문장을 끝내는 표", "마침표·물음표·느낌표의 쓰임", "표정·말풍선 탐정, 말덩어리", "완성"),
        ("1-2-03", "숲속 소풍과 흉내 내는 말", "흉내 내는 말(의성어·의태어), 짧은 문장, 문장부호", "전 틀", "완성"),
        ("1-2-04", "고맙습니다, 안녕", "상황에 맞는 인사와 고마움 표현, 높임 입문", "전 틀", "완성"),
        ("1-2-05", "친구에게 전하는 말", "주고받는 말, 짧은 이야기 순서", "그림책 모험, 표정·말풍선 탐정", "완성"),
        ("1-2-06", "그림과 글을 함께 읽어요", "그림 단서를 보며 내용 짐작하기", "표정·말풍선 탐정, 동화 도감", "완성"),
    ],
    "2학년 1학기": [
        ("2-1-01", "이야기의 처음·중간·끝", "짧은 이야기의 순서를 따라 읽기", "그림책 모험, 말덩어리", "완성"),
        ("2-1-02", "높여 말하는 우리말", "높임 표현을 상황에 맞게 고르기", "표정·말풍선 탐정, 그림책 모험", "완성"),
        ("2-1-03", "문장을 이어 주는 말", "그리고, 그래서 등으로 문장을 자연스럽게 잇기", "말덩어리", "완성"),
        ("2-1-04", "마음을 담아 전해요", "고마움·미안함 등 마음을 짧은 글로 담기", "그림책 모험, 동화 도감", "완성"),
        ("2-1-05", "동시와 노래", "운율과 흉내 내는 말을 느끼며 읽기", "그림책 모험, 동화 도감", "완성"),
        ("2-1-06", "묻고 답하는 말", "질문과 대답, 물음표와 어울리는 말투", "표정·말풍선 탐정", "완성"),
    ],
    "2학년 2학기": [
        ("2-2-01", "중심이 되는 말", "짧은 글에서 중요한 낱말·문장 찾기", "그림책 모험, 표정·말풍선 탐정", "완성"),
        ("2-2-02", "의견과 이유", "내 생각과 그 까닭을 짧게 말하기", "말덩어리, 표정·말풍선 탐정", "완성"),
        ("2-2-03", "상상하여 이어 봐요", "이야기 뒷부분을 상상해 이어 가기", "그림책 모험, 동화 도감", "완성"),
        ("2-2-04", "느낌과 생각을 나눠요", "인물의 마음과 내 느낌을 연결하기", "표정·말풍선 탐정, 동화 도감", "완성"),
        ("2-2-05", "문장을 다듬어요", "어순과 문장부호를 살려 문장 다듬기", "말덩어리, 표정·말풍선 탐정", "완성"),
        ("2-2-06", "내가 만든 이야기 도감", "배운 말을 모아 자랑하고 다시 읽기", "동화 도감", "완성"),
    ],
}

# 챕터 요약 — 도감 카드 이름과 모으는 말 (lib/src/data 의 cardName·cardCaption 과 같다)
import importlib.util as _ilu


def _load_cards() -> dict[str, tuple[str, str]]:
    cards = {
        "1-2-01": ("숲속 팻말", "산 · 밤 · 꽃"),
        "1-2-03": ("숲속 소풍", "깡충깡충 · 주룩주룩 · 동글동글"),
        "1-2-04": ("고맙습니다, 안녕", "안녕 · 안녕하세요 · 고맙습니다"),
    }
    data = OUT.parent / "tool" / "chapter_data"
    for name in ("s11", "s12", "s21", "s22"):
        spec = _ilu.spec_from_file_location(name, data / f"{name}.py")
        mod = _ilu.module_from_spec(spec)
        spec.loader.exec_module(mod)
        for ch in mod.CHAPTERS:
            cards[ch["code"]] = (ch["card"], ch["caption"])
    return cards


CARDS = _load_cards()


def chapter_lines() -> list[str]:
    out = []
    for rows in UNITS.values():
        for code, title, *_ in rows:
            card, caption = CARDS[code]
            out.append(f"{code} {title} — 도감 카드 「{card}」: {caption}")
    return out


FRAMES = [
    ("그림책 모험", "장면을 보고 이야기에 어울리는 낱말·표현을 고른다. 엉뚱한 답을 고르면 장면이 웃기게 바뀌고, 알맞은 답을 고르면 칭찬과 함께 다음 장면으로 간다."),
    ("말덩어리", "누가·어디서·어떻게·무엇을 했는지 블록을 칸에 넣어 한 문장을 만든다. 어색한 조합은 재미있는 힌트로 다시 고르게 한다."),
    ("표정·말풍선 탐정", "표정과 상황을 살펴 어울리는 대사와 문장부호를 붙인다. 정답을 맞히면 인물이 안심하거나 미소 짓는 마무리 장면이 따른다."),
    ("동화 도감", "그 챕터에서 만난 말을 카드와 단어 칩으로 모은다. 호롱의 구슬·별빛 파편은 블록게임과 이어진다."),
]


def write_md() -> Path:
    lines = [
        "# 모페스쿨 초1~2 국어 단원 지도 (2022 개정)",
        "",
        "지도 번호는 이 문서와 같은 폴더의 Word 파일(`초12_국어_단원지도.docx`)과 같다.",
        "",
        "## 운영 원칙",
        "",
    ]
    for p in PRINCIPLES:
        lines.append(f"- {p}")
    lines += ["", "## 놀이 틀", ""]
    for name, desc in FRAMES:
        lines.append(f"- **{name}**: {desc}")
    for term, rows in UNITS.items():
        lines += ["", f"## {term}", "", "| 번호 | 단원 | 핵심 학습 목표 | 놀이 틀 | 상태 |", "| --- | --- | --- | --- | --- |"]
        for code, title, goals, frames, status in rows:
            lines.append(f"| {code} | {title} | {goals} | {frames} | {status} |")
    lines += ["", "## 챕터 구성 (24단원 완성)", ""]
    for i, item in enumerate(chapter_lines(), 1):
        lines.append(f"{i}. {item}")
    lines.append("")
    path = OUT / "초12_국어_단원지도.md"
    path.write_text("\n".join(lines), encoding="utf-8")
    return path


def set_run_font(run, name="Noto Sans CJK KR", size=11, bold=False, color=None):
    run.font.name = name
    run._element.rPr.rFonts.set(qn("w:eastAsia"), name)
    run.font.size = Pt(size)
    run.bold = bold
    if color:
        run.font.color.rgb = color


def write_docx() -> Path:
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Cm(1.8)
    section.bottom_margin = Cm(1.8)
    section.left_margin = Cm(1.8)
    section.right_margin = Cm(1.8)

    style = doc.styles["Normal"]
    style.font.name = "Noto Sans CJK KR"
    style.font.size = Pt(11)
    style._element.rPr.rFonts.set(qn("w:eastAsia"), "Noto Sans CJK KR")

    h = doc.add_heading("", level=0)
    r = h.add_run("모페스쿨 초1~2 국어 단원 지도 (2022 개정)")
    set_run_font(r, size=20, bold=True, color=RGBColor(0x2B, 0x7A, 0x43))

    p = doc.add_paragraph()
    r = p.add_run("지도 번호는 같은 폴더의 마크다운(`초12_국어_단원지도.md`)과 동일하다. 구몬식 문제지 형태는 쓰지 않으며, 한 놀이는 3~5분, TTS와 효과음을 사용한다.")
    set_run_font(r, size=11)

    h = doc.add_heading("", level=1)
    r = h.add_run("운영 원칙")
    set_run_font(r, size=16, bold=True, color=RGBColor(0x4A, 0x34, 0x26))
    for item in PRINCIPLES:
        bp = doc.add_paragraph(style="List Bullet")
        r = bp.add_run(item)
        set_run_font(r, size=11)

    h = doc.add_heading("", level=1)
    r = h.add_run("놀이 틀")
    set_run_font(r, size=16, bold=True, color=RGBColor(0x4A, 0x34, 0x26))
    for name, desc in FRAMES:
        bp = doc.add_paragraph(style="List Bullet")
        r = bp.add_run(f"{name}: {desc}")
        set_run_font(r, size=11)

    for term, rows in UNITS.items():
        h = doc.add_heading("", level=1)
        r = h.add_run(term)
        set_run_font(r, size=16, bold=True, color=RGBColor(0x4A, 0x34, 0x26))
        table = doc.add_table(rows=1, cols=5)
        table.style = "Table Grid"
        hdr = ["번호", "단원", "핵심 학습 목표", "놀이 틀", "상태"]
        for i, name in enumerate(hdr):
            cell = table.rows[0].cells[i]
            cell.text = ""
            rr = cell.paragraphs[0].add_run(name)
            set_run_font(rr, size=10, bold=True, color=RGBColor(0xFF, 0xFF, 0xFF))
            shading = cell._teProp if False else cell._tc.get_or_add_tcPr()
            # set header bg
            from docx.oxml import OxmlElement
            shd = OxmlElement("w:shd")
            shd.set(qn("w:fill"), "2B7A43")
            shd.set(qn("w:val"), "clear")
            shading.append(shd)
        for row in rows:
            cells = table.add_row().cells
            for i, val in enumerate(row):
                cells[i].text = ""
                rr = cells[i].paragraphs[0].add_run(val)
                set_run_font(rr, size=10, bold=(i == 0 or val == "완성"))
        # column widths
        widths = [Cm(2.0), Cm(4.2), Cm(6.4), Cm(3.6), Cm(1.6)]
        for row in table.rows:
            for i, w in enumerate(widths):
                row.cells[i].width = w

    h = doc.add_heading("", level=1)
    r = h.add_run("챕터 구성 (24단원 완성)")
    set_run_font(r, size=16, bold=True, color=RGBColor(0x4A, 0x34, 0x26))
    for item in chapter_lines():
        bp = doc.add_paragraph(style="List Bullet")
        r = bp.add_run(item)
        set_run_font(r, size=11)

    path = OUT / "초12_국어_단원지도.docx"
    doc.save(path)
    return path


if __name__ == "__main__":
    md = write_md()
    docx = write_docx()
    print(md)
    print(docx)
