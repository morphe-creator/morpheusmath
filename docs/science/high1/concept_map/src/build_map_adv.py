# -*- coding: utf-8 -*-
"""FG-IRDA-MAP: 심화 파일(고1통합과학2_U02_심화_산화수로_보는_산화환원)의 전체 개념도. 형식은 FG-H1S2-02-MAP과 같다."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from maplib import *
from build_map import OXI, RED_, LOX, LRE, SOL, PLATE

FID = 'FG-IRDA-MAP'
OUT = '/workspace/h1s2/concept_map'
YEL = '#F2B400'

def atom(c, x, y, r, fc, ec):
    c.circ(x, y, r, fc=fc, ec=ec, lw=3)

def build(H):
    c = Canvas(H)
    # ================= 머리말 =================
    t1, t2 = '산화수로 보면', ', 산화·환원은 어떻게 판단할까?'
    sz = 60
    w1, w2 = measure(t1, sz), measure(t2, sz)
    x0 = W/2 - (w1+w2)/2
    c.text(x0, 76, t1, sz, ORANGE, 'left'); c.text(x0+w1, 76, t2, sz, INK, 'left')
    sub = '전자를 당기는 힘에서 산화제·환원제까지, 한 장으로 정리하기'
    sw = measure(sub, 36) + 90
    c.rect(W/2-sw/2, 134, sw, 62, fc=LBLUE, ec='none', r=30)
    c.text(W/2, 166, sub, 36, INK, 'center', 'center', False)

    # ================= 1: 전자를 당기는 힘 =================
    y = 250
    c.panel(30, y, 1540, 442, '1. 전자를 당기는 힘이 다르다', GREEN)
    cards = [('MgO (이온 결합)', ['Mg의 전자 2개가', 'O로 옮겨 감', 'Mg → Mg²⁺, O → O²⁻']),
             ('H₂O, CO₂ (공유 결합)', ['공유 전자가', 'O 쪽으로 치우침', '전기 음성도  O > C > H']),
             ('O₂ (공유 결합)', ['같은 원자끼리라', '당기는 힘이 같아', '치우치지 않음'])]
    for i, (nm, ls) in enumerate(cards):
        cx0 = 50 + i*510; cy0 = y + 52; cw = 490
        c.rect(cx0, cy0, cw, 290, fc='white', ec=EDGE, lw=3, r=20)
        c.pill(cx0, cy0, cw, 54, nm, GREEN, 'white', 34)
        gy = cy0 + 104; mx = cx0 + cw/2
        if i == 0:
            atom(c, mx-130, gy, 36, PLATE, '#6B7686'); atom(c, mx+130, gy, 36, SOL, '#1F7FC4')
            c.arrow((mx-86, gy), (mx+84, gy), c=GRAY, lw=8, hw=30, hl=26)
            c.circ(mx-18, gy-28, 10, fc=YEL); c.circ(mx+12, gy-28, 10, fc=YEL)
        elif i == 1:
            atom(c, mx-130, gy, 36, '#C9CFD8', '#6B7686'); atom(c, mx+130, gy, 36, SOL, '#1F7FC4')
            c.circ(mx+64, gy-10, 10, fc=YEL); c.circ(mx+64, gy+14, 10, fc=YEL)
            c.arrow((mx-60, gy), (mx+36, gy), c=OXI, lw=6, hw=24, hl=20)
        else:
            atom(c, mx-130, gy, 36, SOL, '#1F7FC4'); atom(c, mx+130, gy, 36, SOL, '#1F7FC4')
            c.circ(mx-10, gy-12, 10, fc=YEL); c.circ(mx+10, gy+12, 10, fc=YEL)
        for k, s in enumerate(ls):
            c.text(mx, cy0+176+k*42, s, 33, INK if k < 2 else GRAY, 'center', 'center', k < 2, maxw=cw-20)
    c.rect(50, y+52+290+14, 1500, 62, fc=LGREEN, ec=GREEN, lw=3, r=18)
    c.text(800, y+52+290+14+31, '치우친 전자를 「완전히 넘어갔다」고 약속하고 센 전하 = 산화수', 34, INK, maxw=1480)

    # ================= 2: 산화수 규칙 =================
    y2 = y + 442 + 62
    c.panel(30, y2, 1540, 540, '2. 산화수는 어떻게 정할까?', GREEN)
    c.rect(50, y2+52, 600, 400, fc='white', ec=EDGE, lw=3, r=20)
    c.pill(50, y2+52, 600, 54, '산화수 규칙', GREEN, 'white', 34)
    rules = [('홑원소물질의 원자: 0', False), ('단원자 이온: 이온의 전하', False), ('화합물에서 O는 −2, H는 +1', True), ('합: 중성 0, 이온은 이온의 전하', False)]
    for k, (s, b) in enumerate(rules):
        c.badge(92, y2+156+k*64, k+1, GREEN, 24)
        c.text(134, y2+156+k*64, s, 33, INK, 'left', 'center', b, maxw=500)
    c.text(350, y2+156+4*64-6, '모르는 원자를 x로 두고 식을 세워 푼다', 32, GRAY, 'center', 'center', False, maxw=560)
    tx = 670; cols = [(tx, 150, '물질'), (tx+160, 400, '구하는 식'), (tx+570, 310, '산화수')]
    hy = y2 + 52
    for cx_, cw_, nm in cols: c.pill(cx_, hy, cw_, 54, nm, LGRAY, INK, 33)
    ex = [('H₂O', '2 × (+1) + (−2) = 0', 'H +1, O −2'), ('CO₂', 'x + 2 × (−2) = 0', 'C +4'), ('CH₄', 'x + 4 × (+1) = 0', 'C −4'),
          ('Fe₂O₃', '2x + 3 × (−2) = 0', 'Fe +3'), ('SO₄²⁻', 'x + 4 × (−2) = −2', 'S +6')]
    for k, (a, b, d) in enumerate(ex):
        ry = hy + 64 + k*66
        c.rect(tx, ry, 880, 58, fc='white', ec=EDGE, lw=2, r=14)
        c.text(tx+75, ry+30, a, 33, INK, 'center', 'center', True)
        c.text(tx+176, ry+30, b, 32, INK, 'left', 'center', False, maxw=380)
        c.text(tx+725, ry+30, d, 33, INK, 'center', 'center', True, maxw=300)
    c.rect(50, y2+52+400+14, 1500, 62-14+8, fc=LYEL, ec='#E5B800', lw=3, r=18)
    c.text(800, y2+52+400+14+28, '같은 탄소도 결합한 원자에 따라 산화수가 달라진다 (+4, −4)', 33, INK, maxw=1480)

    # ================= 3: 증가 = 산화, 감소 = 환원 =================
    y3 = y2 + 540 + 62
    c.panel(30, y3, 1540, 560, '3. 산화수가 늘면 산화, 줄면 환원', GREEN)
    c.pill(50, y3+52, 740, 56, '', LOX, INK); c.text(70, y3+80, '증가 = 산화', 36, OXI, 'left'); c.text(330, y3+80, '전자를 잃음', 34, INK, 'left')
    c.pill(810, y3+52, 740, 56, '', LRE, INK); c.text(830, y3+80, '감소 = 환원', 36, RED_, 'left'); c.text(1090, y3+80, '전자를 얻음', 34, INK, 'left')
    hy = y3 + 122
    c.pill(50, hy, 620, 50, '반응식', LGRAY, INK, 33); c.pill(680, hy, 430, 50, '산화', OXI, 'white', 33); c.pill(1120, hy, 430, 50, '환원', RED_, 'white', 33)
    rows = [('Zn + Cu²⁺ → Zn²⁺ + Cu', 'Zn  0 → +2', 'Cu  +2 → 0'), ('2Mg + O₂ → 2MgO', 'Mg  0 → +2', 'O  0 → −2'),
            ('CuO + H₂ → Cu + H₂O', 'H  0 → +1', 'Cu  +2 → 0'), ('CH₄ + 2O₂ → CO₂ + 2H₂O', 'C  −4 → +4', 'O  0 → −2')]
    for k, (eq, o, r_) in enumerate(rows):
        ry = hy + 58 + k*66
        c.rect(50, ry, 1500, 58, fc='white', ec=EDGE, lw=2, r=14)
        c.text(70, ry+30, eq, 32, INK, 'left', 'center', True, maxw=590)
        c.text(895, ry+30, o, 33, OXI, 'center'); c.text(1335, ry+30, r_, 33, RED_, 'center')
    ny = hy + 58 + 4*66 + 6
    c.rect(50, ny, 1500, 88, fc=LGREEN, ec=GREEN, lw=3, r=18)
    c.text(800, ny+28, '증가한 산화수의 합 = 감소한 산화수의 합', 34, INK)
    c.text(800, ny+66, 'CH₄ + 2O₂ → CO₂ + 2H₂O:  C +8,  O 4개 × 2 = 8', 32, GRAY, 'center', 'center', False)

    # ================= 4: 광합성과 세포호흡 =================
    y4 = y3 + 560 + 62
    c.panel(30, y4, 1540, 640, '4. 산소가 양쪽에 있어도 판단할 수 있다', GREEN)
    def node(x, yy, w, lines):
        c.rect(x, yy, w, 150, fc=LGRAY, ec=EDGE, lw=4, r=22)
        n = len(lines)
        for k, s in enumerate(lines): c.text(x+w/2, yy+75+(k-(n-1)/2)*46, s, 34, INK, maxw=w-16)
    nx, ny0 = 50, y4+52
    node(nx, ny0, 250, ['CO₂ + H₂O']); node(nx+490, ny0, 250, ['C₆H₁₂O₆ + O₂'])
    ax0, ax1 = nx+262, nx+478
    c.text((ax0+ax1)/2, ny0+22, '광합성', 34, RED_)
    c.arrow((ax0, ny0+62), (ax1, ny0+62), c=RED_, lw=9, hw=34, hl=30)
    c.arrow((ax1, ny0+98), (ax0, ny0+98), c=OXI, lw=9, hw=34, hl=30)
    c.text((ax0+ax1)/2, ny0+130, '세포호흡', 34, OXI)
    c.pill(50, y4+222, 740, 54, '', LRE, INK); c.text(66, y4+250, '광합성', 33, RED_, 'left'); c.text(190, y4+250, 'C  +4 → 0  환원', 33, INK, 'left')
    c.pill(50, y4+286, 740, 54, '', LOX, INK); c.text(66, y4+314, '광합성', 33, OXI, 'left'); c.text(190, y4+314, 'O₂가 되는 O  −2 → 0  산화', 33, INK, 'left', maxw=590)
    c.pill(50, y4+350, 740, 54, '', LOX, INK); c.text(66, y4+378, '세포호흡', 33, OXI, 'left'); c.text(222, y4+378, 'C  0 → +4  산화', 33, INK, 'left')
    c.pill(50, y4+414, 740, 54, '', LRE, INK); c.text(66, y4+442, '세포호흡', 33, RED_, 'left'); c.text(222, y4+442, 'O₂의 O  0 → −2  환원', 33, INK, 'left', maxw=550)
    tx = 810; cw = [230, 160, 160, 160]
    hy = y4 + 52
    xs = [tx, tx+240, tx+410, tx+580]
    for x_, w_, nm in zip(xs, cw, ['물질', 'C', 'O', 'H']): c.pill(x_, hy, w_, 54, nm, LGRAY, INK, 33)
    tab = [('CO₂', '+4', '−2', '—'), ('H₂O', '—', '−2', '+1'), ('C₆H₁₂O₆', '0 (평균)', '−2', '+1'), ('O₂', '—', '0', '—')]
    for k, row in enumerate(tab):
        ry = hy + 64 + k*72
        c.rect(tx, ry, 740, 64, fc='white', ec=EDGE, lw=2, r=14)
        for j, (x_, w_, s) in enumerate(zip(xs, cw, row)):
            c.text(x_+w_/2, ry+33, s, 33, INK, 'center', 'center', j == 0, maxw=w_-8)
    c.text(1180, hy+64+4*72+22, '산소는 원자마다 따로 센다', 32, GRAY, 'center', 'center', False)
    c.rect(50, y4+488, 1500, 100, fc=LGREEN, ec=GREEN, lw=3, r=18)
    c.text(800, y4+522, 'C 6개 +4 → 0: 감소 4 × 6 = 24   =   O 12개 −2 → 0: 증가 2 × 12 = 24', 33, INK, maxw=1480)
    c.text(800, y4+566, '포도당의 C 0은 탄소 6개의 평균이다', 32, GRAY, 'center', 'center', False)

    # ================= 5: 산화제와 환원제 =================
    y5 = y4 + 640 + 62
    c.panel(30, y5, 1540, 560, '5. 산화제와 환원제', GREEN)
    hy = y5 + 52
    c.pill(50, hy, 540, 54, '반응식', LGRAY, INK, 33); c.pill(600, hy, 470, 54, '산화제 (자신은 환원)', RED_, 'white', 33); c.pill(1080, hy, 470, 54, '환원제 (자신은 산화)', OXI, 'white', 33)
    rows = [('CuO + H₂ → Cu + H₂O', 'CuO  Cu +2 → 0', 'H₂  H 0 → +1'), ('Zn + Cu²⁺ → Zn²⁺ + Cu', 'Cu²⁺  +2 → 0', 'Zn  0 → +2'),
            ('Fe₂O₃ + 3CO → 2Fe + 3CO₂', 'Fe₂O₃  Fe +3 → 0', 'CO  C +2 → +4'), ('C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O', 'O₂  O 0 → −2', '포도당  C 0 → +4')]
    for k, (eq, a, b) in enumerate(rows):
        ry = hy + 64 + k*74
        c.rect(50, ry, 1500, 66, fc='white', ec=EDGE, lw=2, r=14)
        c.text(66, ry+34, eq, 31.99 if False else 32, INK, 'left', 'center', True, maxw=520)
        c.text(835, ry+34, a, 33, RED_, 'center', 'center', True, maxw=450); c.text(1315, ry+34, b, 33, OXI, 'center', 'center', True, maxw=450)
    ny = hy + 64 + 4*74 + 6
    c.rect(50, ny, 1500, 100, fc=LGREEN, ec=GREEN, lw=3, r=18)
    c.text(800, ny+34, '산화제는 상대를 산화시키고 자신은 환원된다', 34, INK)
    c.text(800, ny+74, '환원제는 상대를 환원시키고 자신은 산화된다', 34, INK)

    # ================= 맨 아래 번호 요점 =================
    yb = y5 + 560 + 50
    kp = [('원자마다 전자를 당기는 힘이 달라 공유 전자가 치우친다 (O > C > H)', ORANGE),
          ('산화수: 홑원소물질 0, 화합물에서 O −2, H +1, 합은 0', BLUE),
          ('산화수가 늘면 산화, 줄면 환원, 늘어난 합 = 줄어든 합', GREEN),
          ('CO₂의 C +4, 포도당의 C 평균 0: 광합성은 C 환원, 호흡은 C 산화', GRAY),
          ('산화제는 자신이 환원, 환원제는 자신이 산화', ORANGE)]
    bh = 60; gap = 10
    c.rect(30, yb, 1540, len(kp)*bh+(len(kp)-1)*gap+40, fc='#F3F6FB', ec=EDGE, lw=3, r=26)
    for k, (s, col) in enumerate(kp):
        ky = yb + 20 + k*(bh+gap)
        c.badge(80, ky+bh/2, k+1, col, 28)
        c.text(130, ky+bh/2+1, s, 33, INK, 'left', 'center', True, maxw=1400)
    end = yb + len(kp)*bh + (len(kp)-1)*gap + 40 + 40
    return c, end

if __name__ == '__main__':
    c, end = build(5000)
    plt.close(c.fig)
    H = int(end)
    c, end2 = build(H)
    c.save(FID, OUT)
    print('H', H)
