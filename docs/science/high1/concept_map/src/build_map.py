# -*- coding: utf-8 -*-
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from maplib import *
from matplotlib.patches import Polygon as MPoly

FID = 'FG-H1S2-02-MAP'
OUT = '/workspace/h1s2/concept_map'
ADV_PANEL = os.environ.get('ADV_PANEL', '0') == '1'   # 기본: 원래 개념도(심화 칸 없음). 심화 칸은 별도 그림 FG-IRDA-MAP로 옮김
OXI = ORANGE; RED_ = BLUE            # 산화=주황, 환원=파랑
LOX = LORANGE; LRE = LBLUE
BROWN = '#B5622E'; SOL = '#46B0F2'; SOLP = '#CDEBFB'; PLATE = '#9AA5B1'

def beaker(c, cx, top, w, h, liquid, level=0.7, plate=False, deposit=False):
    x0 = cx - w/2
    liq_top = top + h*(1-level)
    c.poly([(x0+6, liq_top), (x0+w-6, liq_top), (x0+w-14, top+h-6), (x0+14, top+h-6)], fc=liquid, ec='none')
    if plate:   # 아연판 (기울어진 판)
        px = cx + 8
        pts = [(px-14, top-34), (px+10, top-34), (px+34, top+h-26), (px+10, top+h-26)]
        c.poly(pts, fc=PLATE, ec='#6B7686', lw=2)
        if deposit:
            c.poly([(px-1, liq_top+14), (px+20, liq_top+14), (px+36, top+h-26), (px+10, top+h-26)], fc=BROWN, ec='none')
            for (dx, dy) in [(8, 24), (22, 52), (14, 78), (30, 96)]:
                c.circ(px+dx-3, liq_top+dy, 6, fc=BROWN)
    c.poly([(x0, top), (x0+10, top+h), (x0+w-10, top+h), (x0+w, top)], fc='none', ec='#5B6675', lw=5)
    c.line([(x0-8, top), (x0+w+8, top)], c='#5B6675', lw=5)

def build(H):
    c = Canvas(H)
    # ================= 머리말 =================
    t1, t2 = '산화와 환원', ', 무엇이 어디로 옮겨 갈까?'
    sz = 66
    w1, w2 = measure(t1, sz), measure(t2, sz)
    x0 = W/2 - (w1+w2)/2
    c.text(x0, 76, t1, sz, ORANGE, 'left'); c.text(x0+w1, 76, t2, sz, INK, 'left')
    sub = '산소의 이동에서 전자의 이동까지, 한 장으로 정리하기'
    sw = measure(sub, 36) + 90
    c.rect(W/2-sw/2, 134, sw, 62, fc=LBLUE, ec='none', r=30)
    c.text(W/2, 166, sub, 36, INK, 'center', 'center', False)

    # ================= 1행: 두 기준 + 핵심 =================
    y = 250; PX, PW = 30, 1020
    c.panel(PX, y, PW, 500, '산화·환원을 보는 두 가지 기준', GREEN)
    cw = 470
    for i, (name, a, b, ex1, ex2) in enumerate([
            ('산소로 보면', '산소를 얻음', '산소를 잃음', '2Mg + O₂ → 2MgO', 'Mg는 산소를 얻음'),
            ('전자로 보면', '전자를 잃음', '전자를 얻음', 'Zn → Zn²⁺', '전자 2개를 잃음')]):
        cx0 = 50 + i*510; cy0 = y + 52
        c.rect(cx0, cy0, cw, 300, fc='white', ec=EDGE, lw=3, r=20)
        c.pill(cx0, cy0, cw, 58, name, GREEN, 'white', 38)
        c.pill(cx0+16, cy0+74, cw-32, 54, '', LOX, INK)
        c.text(cx0+34, cy0+102, '산화', 34, OXI, 'left'); c.text(cx0+140, cy0+102, a, 34, INK, 'left')
        c.pill(cx0+16, cy0+138, cw-32, 54, '', LRE, INK)
        c.text(cx0+34, cy0+166, '환원', 34, RED_, 'left'); c.text(cx0+140, cy0+166, b, 34, INK, 'left')
        c.text(cx0+cw/2, cy0+226, ex1, 34, INK)
        c.text(cx0+cw/2, cy0+268, ex2, 32, GRAY, 'center', 'center', False)
    # 두 기준 연결 (두 관점은 같은 반응을 달리 본 것)
    ly = y + 52 + 300 + 16
    c.rect(50, ly, 980, 110, fc=LGREEN, ec=GREEN, lw=3, r=20)
    c.text(540, ly+32, '산화:  산소를 얻음  =  전자를 잃음', 36, INK)
    c.text(540, ly+78, '환원:  산소를 잃음  =  전자를 얻음', 36, INK)
    # 핵심 박스
    c.rect(1070, y, 500, 500, fc='#FFF3E3', ec=ORANGE, lw=4, r=28)
    c.rect(1094, y-30, 130, 60, fc=ORANGE, ec='none', r=20); c.text(1159, y+1, '핵심', 40, 'white')
    for k, s in enumerate(['산화와 환원은', '항상 동시에', '일어난다']):
        c.text(1320, y+86+k*56, s, 44, INK)
    for k, s in enumerate(['한 물질이 산소를 얻으면', '다른 물질은 산소를 잃고,', '한 물질이 전자를 잃으면', '다른 물질이 그 전자를 얻는다.']):
        c.text(1320, y+272+k*46, s, 32, GRAY, 'center', 'center', False)
    c.pill(1096, y+436, 448, 54, '잃은 전자 수 = 얻은 전자 수', GREEN, 'white', 34)

    # ================= 2행: 반응식 판별 + 금속·금속 이온 =================
    y2 = y + 500 + 62
    lw_, rx, rw = 740, 790, 780
    c.panel(30, y2, lw_, 560, '반응식에서 짝 찾기', GREEN)
    c.text(400, y2+62, '산소를 얻으면 산화, 잃으면 환원', 34, INK)
    hy = y2 + 104
    c.pill(50, hy, 436, 50, '반응식', LGRAY, INK, 34)
    c.pill(496, hy, 120, 50, '산화', OXI, 'white', 34)
    c.pill(626, hy, 120, 50, '환원', RED_, 'white', 34)
    rows = [('CuO + H₂ → Cu + H₂O', 'H₂', 'CuO'), ('2CuO + C → 2Cu + CO₂', 'C', 'CuO'),
            ('2Mg + CO₂ → 2MgO + C', 'Mg', 'CO₂'), ('Fe₂O₃ + 3CO → 2Fe + 3CO₂', 'CO', 'Fe₂O₃')]
    for i, (eq, o, r_) in enumerate(rows):
        ry = hy + 62 + i*72
        c.rect(50, ry, 696, 62, fc='white', ec=EDGE, lw=2, r=14)
        c.text(70, ry+32, eq, 32, INK, 'left')
        c.text(556, ry+32, o, 32, OXI, 'center'); c.text(686, ry+32, r_, 32, RED_, 'center')
    ny = hy + 62 + 4*72 + 6
    c.text(400, ny+22, '반응 계수는 판단에 필요 없다', 32, GRAY, 'center', 'center', False)
    c.text(400, ny+68, '산소가 없는 반응은 전자의 이동으로 판단', 32, GRAY, 'center', 'center', False)

    c.panel(rx, y2, rw, 560, '금속과 금속 이온 수용액의 반응', GREEN)
    exps = [('아연판 + 황산 구리 수용액', 'Zn + Cu²⁺ → Zn²⁺ + Cu', ('Zn 산화', OXI, LOX), ('Cu²⁺ 환원', RED_, LRE)),
            ('구리선 + 질산 은 수용액', 'Cu + 2Ag⁺ → Cu²⁺ + 2Ag', ('Cu 산화', OXI, LOX), ('Ag⁺ 환원', RED_, LRE)),
            ('구리판 + 황산 아연 수용액', '반응 없음 (전자 이동 없음)', None, None)]
    for i, (nm, eq, p1, p2) in enumerate(exps):
        ey = y2 + 50 + i*128
        c.rect(rx+16, ey, rw-32, 116, fc='white', ec=EDGE, lw=3, r=18)
        c.badge(rx+56, ey+58, i+1, GREEN if p1 else GRAY, 26)
        c.text(rx+100, ey+34, nm, 34, INK, 'left')
        c.text(rx+100, ey+84, eq, 32, INK if p1 else GRAY, 'left', 'center', bool(p1))
        if p1:
            c.pill(rx+rw-236, ey+14, 206, 44, p1[0], p1[2], p1[1], 32)
            c.pill(rx+rw-236, ey+62, 206, 44, p2[0], p2[2], p2[1], 32)
        else:
            c.pill(rx+rw-236, ey+36, 206, 44, '반응 없음', LGRAY, GRAY, 32)
    fy = y2 + 50 + 3*128 + 4
    c.rect(rx+16, fy, rw-32, 104, fc=LGREEN, ec=GREEN, lw=3, r=18)
    c.text(rx+rw/2, fy+32, '금속마다 전자를 잃으려는 정도가 다르다', 34, INK)
    c.text(rx+rw/2, fy+76, 'Cu는 Zn보다 전자를 내놓기 어렵다', 34, INK)

    # ================= 3행: 황산 구리 수용액 색 변화 + 이온 수 =================
    y3 = y2 + 560 + 62
    c.panel(30, y3, 900, 650, '아연판 + 황산 구리 수용액', GREEN)
    stepx = [50, 350, 650]; stepw = 270; sy = y3 + 52; sh = 420
    heads = ['반응 전', '전자의 이동', '반응 후']
    for i, sx in enumerate(stepx):
        c.rect(sx, sy, stepw, sh, fc='white', ec=EDGE, lw=3, r=20)
        c.badge(sx+36, sy+38, i+1, GREEN, 26)
        c.text(sx+78, sy+38, heads[i], 34, INK, 'left')
        if i == 0: beaker(c, sx+stepw/2-8, sy+110, 150, 150, SOL, 0.72, plate=True)
        if i == 2: beaker(c, sx+stepw/2-8, sy+110, 150, 150, SOLP, 0.72, plate=True, deposit=True)
        if i == 1:   # 전자 이동 모형
            cy_ = sy+170
            c.circ(sx+62, cy_, 38, fc=PLATE, ec='#6B7686', lw=3)
            c.circ(sx+208, cy_, 38, fc=SOL, ec='#1F7FC4', lw=3)
            c.arrow((sx+108, cy_), (sx+160, cy_), c=GRAY, lw=8, hw=30, hl=26)
            c.circ(sx+128, cy_-30, 10, fc='#F2B400'); c.circ(sx+146, cy_-30, 10, fc='#F2B400')
    # 단계별 설명
    T = [[('푸른색 황산 구리', 32, INK, False), ('수용액에', 32, INK, False), ('아연판을 넣음', 32, INK, False)],
         [('Zn → Zn²⁺', 34, OXI, True), ('전자 2개를 잃음', 32, INK, False), ('Cu²⁺이 얻는다', 32, INK, False)],
         [('붉은 갈색 Cu가', 32, INK, False), ('달라붙고', 32, INK, False), ('푸른색은 옅어짐', 32, INK, False)]]
    for i, sx in enumerate(stepx):
        for k, (s, z, col, b) in enumerate(T[i]):
            c.text(sx+stepw/2, sy+300+k*46, s, z, col, 'center', 'center', b, maxw=stepw-14)
    # 화살표 사이
    for sx in (stepx[0]+stepw, stepx[1]+stepw):
        c.arrow((sx+3, sy+200), (sx+27, sy+200), c=GREEN, lw=8, hw=34, hl=22)
    # 색 칩
    cy_ = sy + sh + 40
    chips = [(BROWN, 'Cu  붉은 갈색'), ('#222222', 'CuO  검은색'), (SOL, 'Cu²⁺  푸른색')]
    for k, (col, s) in enumerate(chips):
        cx_ = 56 + k*296
        c.circ(cx_+18, cy_, 20, fc=col)
        c.text(cx_+50, cy_, s, 32, INK, 'left')
    c.rect(50, cy_+38, 850, 62, fc=LYEL, ec='#E5B800', lw=3, r=18)
    c.text(475, cy_+70, '푸른색이 옅어짐 = Cu²⁺이 줄어듦', 34, INK)

    c.panel(950, y3, 620, 650, '이온 수 비교 (수업용 자료)', GREEN)
    ix = 970; iy = y3 + 54
    c.pill(ix, iy, 150, 50, '이온', LGRAY, INK, 32)
    c.pill(ix+160, iy, 215, 50, '반응 전(개)', LGRAY, INK, 32)
    c.pill(ix+385, iy, 215, 50, '반응 후(개)', LGRAY, INK, 32)
    ions = [('Cu²⁺', SOL, '#1F7FC4', 6, 2), ('SO₄²⁻', '#C9CFD8', '#6B7686', 6, 6), ('Zn²⁺', '#F6B26B', ORANGE, 0, 4)]
    for k, (nm, fc, ec, a, b) in enumerate(ions):
        ry = iy + 62 + k*104
        c.rect(ix, ry, 600, 94, fc='white', ec=EDGE, lw=2, r=14)
        c.text(ix+75, ry+47, nm, 34, INK)
        for col_, n_ in ((ix+160, a), (ix+385, b)):
            c.text(col_+24, ry+47, str(n_), 38, INK)
            for d_ in range(n_):
                c.circ(col_+62+(d_%3)*38, ry+30+(d_//3)*36, 14, fc=fc, ec=ec, lw=3)
    ny = iy + 62 + 3*104 + 8
    c.text(1260, ny+22, 'Cu²⁺ 4개 감소 = Zn²⁺ 4개 생성', 33, INK)
    c.text(1260, ny+68, 'Zn 4개 반응, 전자 4 × 2 = 8개 이동', 33, INK)
    c.text(1260, ny+114, '양이온 전하의 합 12 → 12 (같다)', 33, INK)
    c.text(1260, ny+160, 'SO₄²⁻은 6개 그대로', 33, INK)

    # ================= 4행: 광합성·호흡 / 철 =================
    y4 = y3 + 650 + 62
    def node(x, yy, w, lines, fc, ec):
        c.rect(x, yy, w, 176, fc=fc, ec=ec, lw=4, r=22)
        n = len(lines)
        for k, s in enumerate(lines):
            c.text(x+w/2, yy+88+(k-(n-1)/2)*48, s, 34, INK, maxw=w-16)
    def cycle(x, yy, w, ltxt, rtxt, topl, botl, nw):
        node(x, yy, nw, ltxt, LGRAY, EDGE); node(x+w-nw, yy, nw, rtxt, LGRAY, EDGE)
        ax0, ax1 = x+nw+12, x+w-nw-12
        c.text((ax0+ax1)/2, yy+24, topl, 34, RED_)
        c.arrow((ax0, yy+68), (ax1, yy+68), c=RED_, lw=9, hw=34, hl=30)
        c.arrow((ax1, yy+110), (ax0, yy+110), c=OXI, lw=9, hw=34, hl=30)
        c.text((ax0+ax1)/2, yy+152, botl, 34, OXI)
    c.panel(30, y4, 740, 600, '광합성과 세포호흡', GREEN)
    cycle(50, y4+52, 700, ['CO₂ + H₂O'], ['C₆H₁₂O₆ + O₂'], '광합성', '세포호흡', 250)
    c.pill(50, y4+244, 700, 54, '', LRE, INK); c.text(66, y4+272, '광합성', 34, RED_, 'left'); c.text(190, y4+272, 'CO₂ 환원, 에너지 저장', 34, INK, 'left')
    c.pill(50, y4+308, 700, 54, '', LOX, INK); c.text(66, y4+336, '세포호흡', 34, OXI, 'left'); c.text(222, y4+336, '포도당 산화, 에너지 방출', 34, INK, 'left')
    c.rect(50, y4+378, 700, 202, fc='white', ec=EDGE, lw=2, r=16)
    c.text(66, y4+416, '광합성', 32, RED_, 'left'); c.text(66, y4+544, '세포호흡', 32, OXI, 'left')
    c.text(214, y4+416, '6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂', 33, INK, 'left', maxw=520)
    c.text(214, y4+544, 'C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O', 33, INK, 'left', maxw=520)
    c.text(214, y4+480, '서로 반대 방향의 반응', 32, GRAY, 'left', 'center', False)

    c.panel(790, y4, 780, 600, '철의 제련과 녹', GREEN)
    cycle(810, y4+52, 740, ['철광석', '(주성분 Fe₂O₃)'], ['철', 'Fe'], '제련', '녹슮', 300)
    c.rect(810, y4+244, 740, 176, fc='white', ec=EDGE, lw=2, r=16)
    c.text(826, y4+278, '제련', 33, RED_, 'left'); c.text(930, y4+278, 'Fe₂O₃ + 3CO → 2Fe + 3CO₂', 33, INK, 'left', maxw=600)
    c.text(930, y4+322, 'Fe₂O₃ 환원, CO 산화', 32, GRAY, 'left', 'center', False)
    c.text(826, y4+386, '녹슮', 33, OXI, 'left'); c.text(930, y4+386, '4Fe + 3O₂ → 2Fe₂O₃ (철 산화)', 33, INK, 'left', maxw=600)
    c.rect(810, y4+434, 740, 146, fc=LGREEN, ec=GREEN, lw=3, r=16)
    c.text(1180, y4+466, '녹 방지: 산소와 물의 접촉을 막는다', 33, INK, maxw=700)
    c.text(1180, y4+510, '(페인트·기름·도금)', 33, INK)
    c.text(1180, y4+552, '물과 산소가 함께 있으면 녹이 잘 슨다', 32, GRAY, 'center', 'center', False, maxw=700)

    # ================= 5행: 연소 =================
    y5 = y4 + 600 + 62
    c.panel(30, y5, 1540, 150, '연료의 연소', GREEN)
    c.text(60, y5+62, '메테인', 34, OXI, 'left'); c.text(190, y5+62, 'CH₄ + 2O₂ → CO₂ + 2H₂O', 34, INK, 'left')
    c.text(60, y5+110, '연료가 산소를 얻는 산화, 열과 빛이 나온다', 33, GRAY, 'left', 'center', False)
    c.pill(1010, y5+40, 530, 90, '', LOX, INK)
    c.text(1275, y5+68, '산소가 부족하면', 33, INK); c.text(1275, y5+108, '2C + O₂ → 2CO (불완전 연소)', 33, INK)

    y6 = y5 + 150 + 62; PH6 = 0
    if ADV_PANEL:
        PH6 = 50 + 276 + 14 + 276 + 14 + 112 + 18
        c.panel(30, y6, 1540, PH6, '심화: 산화수로 보면', GREEN)
        def cell(x, yy, title, lines, tcol=GREEN):
            c.rect(x, yy, 745, 276, fc='white', ec=EDGE, lw=3, r=20)
            c.pill(x, yy, 745, 54, title, tcol, 'white', 34)
            for k, (s_, col, b_) in enumerate(lines):
                c.text(x+372, yy+100+k*47, s_, 33, col, 'center', 'center', b_, maxw=715)
        ra = y6 + 50; rb = ra + 276 + 14; rc = rb + 276 + 14
        cell(50, ra, '전자를 당기는 힘이 다르다', [('전기 음성도  O > C > H', INK, True), ('공유 전자는 센 쪽(O)으로 치우침', INK, False),
             ('넘어간 것으로 약속한 전하', INK, False), ('= 산화수', OXI, True)])
        cell(815, ra, '산화수 규칙', [('홑원소물질의 원자: 0', INK, False), ('단원자 이온: 이온의 전하', INK, False),
             ('화합물에서 O는 −2, H는 +1', INK, True), ('합: 중성 0, 이온은 이온의 전하', INK, False)])
        cell(50, rb, '산화수가 늘면 산화, 줄면 환원', [('CH₄ + 2O₂ → CO₂ + 2H₂O', INK, True), ('C: −4 → +4  증가 8, 산화', OXI, True),
             ('O 4개: 0 → −2  감소 8, 환원', RED_, True), ('증가한 합 = 감소한 합', GRAY, False)])
        cell(815, rb, '광합성과 호흡 속 탄소', [('CO₂의 C +4, 포도당의 C 평균 0', INK, True), ('광합성  C +4 → 0  환원', RED_, True),
             ('세포호흡  C 0 → +4  산화', OXI, True), ('산소가 양쪽에 있어도 판단 가능', GRAY, False)])
        c.rect(50, rc, 1510, 112, fc=LGREEN, ec=GREEN, lw=3, r=20)
        c.text(805, rc+34, '산화제는 자신이 환원, 환원제는 자신이 산화', 34, INK)
        c.text(805, rc+80, 'Fe₂O₃ + 3CO → 2Fe + 3CO₂:  산화제 Fe₂O₃, 환원제 CO', 33, GRAY, 'center', 'center', False)

    # ================= 맨 아래 핵심 띠 =================
    yb = (y6 + PH6 + 50) if ADV_PANEL else (y5 + 150 + 50)
    kp = [('산소를 얻거나 전자를 잃으면 산화, 산소를 잃거나 전자를 얻으면 환원', ORANGE),
          ('산화와 환원은 항상 동시에 일어나고, 잃은 전자 수 = 얻은 전자 수', BLUE),
          ('금속은 산화, 금속 이온은 환원 — 푸른색은 Cu²⁺이 줄면 옅어진다', GREEN),
          ('연소·녹슮·세포호흡은 산화, 철의 제련·광합성은 환원', GRAY),
          ]
    if ADV_PANEL: kp.append(('심화: 산화수가 늘면 산화, 줄면 환원 — 광합성에서 C는 +4 → 0 (환원)', ORANGE))
    bh = 60; gap = 10
    c.rect(30, yb, 1540, len(kp)*bh+(len(kp)-1)*gap+40, fc='#F3F6FB', ec=EDGE, lw=3, r=26)
    for k, (s, col) in enumerate(kp):
        ky = yb + 20 + k*(bh+gap)
        c.badge(80, ky+bh/2, k+1, col, 28)
        c.text(130, ky+bh/2+1, s, 33, INK, 'left')
    end = yb + len(kp)*bh + (len(kp)-1)*gap + 40 + 40
    return c, end

if __name__ == '__main__':
    c, end = build(4000)
    plt.close(c.fig)
    H = int(end)
    c, end2 = build(H)
    c.save(FID, OUT)
    print('H', H)
