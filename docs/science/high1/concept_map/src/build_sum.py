# -*- coding: utf-8 -*-
"""FG-H1S2-02-SUM: U02 '산화와 환원' 단원 전체 개념도(요점정리 대체 예시). 1600×1000, 문장 없이 낱말·식·화살표·아이콘만. 본 원고 내용만, 산화수 없음."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from maplib import *
from build_map import beaker, OXI, RED_, LOX, LRE, SOL, SOLP, PLATE, BROWN

FID = 'FG-H1S2-02-SUM'; OUT = '/workspace/h1s2/concept_map'; H = 1000

def lab_pill(c, x, y, w, h, s, kind, size=34):
    c.pill(x, y, w, h, s, OXI if kind == 'ox' else RED_ if kind == 're' else LGRAY, 'white' if kind in ('ox', 're') else INK, size)

def node(c, cx, cy, w, s, size=34):
    c.rect(cx-w/2, cy-35, w, 70, fc='white', ec=EDGE, lw=3, r=18)
    c.text(cx, cy+1, s, size, INK, maxw=w-12)

def cycle(c, x0, x1, y0, left, right, wl, wr, lab_fw, col_fw, lab_bw=None, col_bw=None):
    """왼쪽 노드 → 오른쪽 노드(정반응, 색 col_fw), 되돌아오는 화살표(col_bw)가 있으면 아래에 그린다"""
    cl, cr = x0 + wl/2, x1 - wr/2
    node(c, cl, y0+80, wl, left); node(c, cr, y0+80, wr, right)
    a0, a1 = cl + wl/2 + 12, cr - wr/2 - 12
    mid = (a0+a1)/2
    if lab_bw:
        c.text(mid, y0+22, lab_fw, 34, col_fw, maxw=a1-a0)
        c.arrow((a0, y0+62), (a1, y0+62), c=col_fw, lw=8, hw=28, hl=24)
        c.arrow((a1, y0+98), (a0, y0+98), c=col_bw, lw=8, hw=28, hl=24)
        c.text(mid, y0+138, lab_bw, 34, col_bw, maxw=a1-a0)
    else:
        c.text(mid, y0+36, lab_fw, 34, col_fw, maxw=a1-a0)
        c.arrow((a0, y0+80), (a1, y0+80), c=col_fw, lw=8, hw=28, hl=24)

def build():
    c = Canvas(H)
    GRN = GREEN
    # ---- 가지(연결선): 패널보다 먼저 그려 패널이 끝을 덮게 한다
    hubx0, hubx1, huby0, huby1 = 570, 1030, 135, 365
    c.line([(530, 250), (570, 250)], c=GRN, lw=9); c.line([(1030, 250), (1070, 250)], c=GRN, lw=9)
    c.line([(700, huby1-10), (270, 505)], c=GRN, lw=9); c.line([(800, huby1-10), (800, 505)], c=GRN, lw=9); c.line([(900, huby1-10), (1330, 505)], c=GRN, lw=9)
    # ---- 허브
    c.rect(hubx0, huby0, hubx1-hubx0, huby1-huby0, fc=GRN, ec='none', r=40)
    c.text(800, 190, '산화·환원', 46, 'white'); c.text(800, 252, '= 전자의 이동', 42, 'white')
    lab_pill(c, 600, 300, 140, 50, '산화', 'ox', 34); lab_pill(c, 860, 300, 140, 50, '환원', 're', 34)
    c.arrow((752, 318), (848, 318), c='white', lw=7, hw=22, hl=20); c.arrow((848, 334), (752, 334), c='white', lw=7, hw=22, hl=20)
    # ---- A 산소 기준 / B 전자 기준
    for x, title, a, b, f in [(20, '산소 기준', '산소를 얻음', '산소를 잃음', '2Mg + O₂ → 2MgO'), (1070, '전자 기준', '전자를 잃음', '전자를 얻음', 'Zn → Zn²⁺')]:
        c.panel(x, 60, 510, 310, title, GRN)
        lab_pill(c, x+25, 118, 130, 56, '산화', 'ox', 36); c.text(x+180, 147, a, 38, INK, 'left', maxw=300)
        lab_pill(c, x+25, 190, 130, 56, '환원', 're', 36); c.text(x+180, 219, b, 38, INK, 'left', maxw=300)
        c.rect(x+25, 270, 460, 70, fc=LGRAY, ec='none', r=20); c.text(x+255, 306, f, 38, INK, maxw=440)
    # ---- C 금속 + 금속 이온
    c.panel(20, 500, 500, 485, '금속 + 금속 이온', GRN)
    blocks = [('Zn + Cu²⁺ → Zn²⁺ + Cu', ('산화  Zn', 'ox'), ('환원  Cu²⁺', 're')), ('Cu + 2Ag⁺ → Cu²⁺ + 2Ag', ('산화  Cu', 'ox'), ('환원  Ag⁺', 're')), ('Cu + Zn²⁺', ('반응 없음', 'gr'), None)]
    for k, (f, p1, p2) in enumerate(blocks):
        y0 = 545 + k*128
        c.text(270, y0+22, f, 34, INK, maxw=470)
        if p2: lab_pill(c, 40, y0+52, 220, 52, p1[0], p1[1], 34); lab_pill(c, 275, y0+52, 220, 52, p2[0], p2[1], 34)
        else: lab_pill(c, 40, y0+52, 455, 52, p1[0], p1[1], 34)
        if k < 2: c.line([(45, y0+118), (495, y0+118)], c=EDGE, lw=3, ls='--')
    c.rect(40, 920, 460, 52, fc=LYEL, ec='none', r=16); c.text(270, 946, '전자를 잃으려는 정도  Zn > Cu', 33, INK, maxw=450)
    # ---- D 황산 구리 + 아연판
    c.panel(550, 500, 500, 485, '황산 구리 + 아연판', GRN)
    beaker(c, 660, 575, 130, 135, SOL, 0.75, plate=True, deposit=False)
    beaker(c, 940, 575, 130, 135, SOLP, 0.75, plate=True, deposit=True)
    c.arrow((735, 650), (865, 650), c=GRAY, lw=9, hw=34, hl=30)
    c.text(660, 748, '푸른색', 36, BLUE, maxw=180); c.text(940, 748, '옅어짐', 36, GRAY, maxw=180)
    c.circ(780, 794, 11, fc=BROWN); c.text(800, 794, '붉은 갈색 Cu', 34, BROWN, 'left', maxw=240)
    rows = [('Cu²⁺', '6 → 2', 're'), ('Zn²⁺', '0 → 4', 'ox'), ('SO₄²⁻', '6 → 6', 'gr')]
    for k, (ion, n, kind) in enumerate(rows):
        y = 830 + k*48
        col = RED_ if kind == 're' else OXI if kind == 'ox' else GRAY
        c.rect(570, y, 460, 44, fc=LBLUE if kind == 're' else LOX if kind == 'ox' else LGRAY, ec='none', r=14)
        c.text(595, y+23, ion, 34, col, 'left', maxw=170); c.text(1005, y+23, n, 34, col, 'right', maxw=200)
    c.text(660, 826, '이온 수', 32, GRAY, 'left') if False else None
    # ---- E 생활 속 산화·환원
    c.panel(1080, 500, 500, 485, '생활 속', GRN)
    cycle(c, 1105, 1555, 528, 'CO₂', 'C₆H₁₂O₆', 100, 180, '광합성', RED_, '세포호흡', OXI)
    c.line([(1105, 682), (1555, 682)], c=EDGE, lw=3, ls='--')
    cycle(c, 1105, 1555, 692, 'Fe₂O₃', 'Fe', 150, 100, '철 제련', RED_, '녹슮', OXI)
    c.line([(1105, 852), (1555, 852)], c=EDGE, lw=3, ls='--')
    cycle(c, 1105, 1555, 855, 'CH₄', 'CO₂ + H₂O', 110, 250, '연소', OXI)
    return c

if __name__ == '__main__':
    c = build(); c.save(FID, OUT); print('saved', FID)
