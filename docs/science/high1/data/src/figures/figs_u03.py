# -*- coding: utf-8 -*-
"""U03 그림 1~11 (FG-IACB-01~08, FG-IHEA-01~03) — 산과 염기, 반응에서의 열"""
from figlib import *
import json, math
SPEC = json.load(open('/workspace/h1s2/figures/src/fig_specs.json', encoding='utf8'))
def T(fid): return SPEC[fid]['table']
HB = '#E8743B'; NA = '#3C78C8'; CL = '#2E9E5B'; OH = '#8E5BC6'     # H⁺, Na⁺, Cl⁻, OH⁻ 구슬 색
ACID = '#D9534F'; BASE = '#2F6DB5'; LACID = '#FBE3E0'; LBASE = '#DCEBFB'
CLR = {'노란색': '#FFE45C', '초록색': '#9AD983', '파란색': '#7DB0F2', '무색': 'white', '붉은색': '#F58A8E', '(주황색)': '#FFB772', '보라색': '#CDAEE9',
       '붉은색 계열': '#F58A8E', '푸른색·초록색 계열': '#86CFE0'}

def card(c, x, y, w, h, fc='white', ec=EDGE): c.rect(x, y, w, h, fc=fc, ec=ec, lw=3, r=20)
def bubbles(c, pts, r=9): 
    for (x, y) in pts: c.circ(x, y, r, fc='white', ec=INK, lw=2)
def lemon(c, x, y, s=1.0):
    ell(c, x, y, 120*s, 84*s, fc='#F7DB3D'); c.poly([(x+58*s, y), (x+78*s, y-8*s), (x+62*s, y+10*s)], fc='#F7DB3D'); c.poly([(x-60*s, y), (x-80*s, y-8*s), (x-62*s, y+10*s)], fc='#F7DB3D')
    c.poly([(x, y-40*s), (x+30*s, y-62*s), (x+22*s, y-34*s)], fc=GREEN)
def litmus(c, x, y, col0, col1, s=1.0):
    c.rect(x-110*s, y-26*s, 70*s, 52*s, fc=col0, ec=INK, lw=2, r=4); c.arrow((x-24*s, y), (x+20*s, y), GRAY, 6, 22, 20); c.rect(x+30*s, y-26*s, 70*s, 52*s, fc=col1, ec=INK, lw=2, r=4)
def ribbon_tube(c, x, y, bub=True, s=1.0):
    testtube(c, x, y-70*s, 80*s, 190*s, liquid='#DDEBF7', level=0.7); c.rect(x-8*s, y-20*s, 16*s, 100*s, fc='#B8C0CC', ec=INK, lw=2, r=3)
    if bub: bubbles(c, [(x-20*s, y+20*s), (x+16*s, y-10*s), (x-4*s, y-40*s)], 8)
def marble(c, x, y, bub=True):
    beaker(c, x, y-70, 170, 160, liquid='#DDEBF7', level=0.6)
    c.poly([(x-40, y+90), (x-50, y+50), (x+10, y+30), (x+50, y+60), (x+36, y+90)], fc='#F2F2F2', ec=INK, lw=3)
    if bub: bubbles(c, [(x-30, y+10), (x+14, y-8), (x+40, y+20)], 9)
def bulb(c, x, y):
    c.circ(x, y-20, 44, fc='#FFE45C', ec=INK, lw=4); c.rect(x-24, y+22, 48, 30, fc=GRAY, ec='none', r=6)
    for k in range(7):
        a = math.radians(-160 + k*20); c.line([(x+58*math.cos(a), y-20+58*math.sin(a)), (x+78*math.cos(a), y-20+78*math.sin(a))], YEL, 6)
def electrode_beaker(c, x, y):
    beaker(c, x, y-40, 150, 130, liquid='#DDEBF7', level=0.6); c.rect(x-44, y-60, 12, 120, fc=GRAY, ec='none'); c.rect(x+32, y-60, 12, 120, fc=GRAY, ec='none')
def soap(c, x, y):
    c.rect(x-60, y-10, 120, 70, fc='#F7B9C8', ec=INK, lw=3, r=20); bubbles(c, [(x-40, y-34), (x+10, y-50), (x+50, y-30), (x-8, y-24)], 16)
def egg(c, x, y, soft=False):
    ell(c, x, y, 110, 140 if not soft else 110, fc='#FBFBF7', ec=INK, lw=3); ell(c, x, y+4, 52, 52, fc=YEL)
def bottle(c, x, y):
    c.rect(x-40, y-30, 80, 110, fc='#DDEBF7', ec=INK, lw=3, r=14); c.rect(x-18, y-62, 36, 36, fc='#DDEBF7', ec=INK, lw=3, r=6); c.rect(x-22, y-80, 44, 20, fc=BASE, ec='none', r=5)
def pill(c, x, y):
    c.rect(x-70, y-30, 140, 60, fc='white', ec=INK, lw=3, r=30); c.rect(x, y-30, 70, 60, fc='#F58A8E', ec=INK, lw=3, r=30)
def field(c, x, y):
    c.rect(x-120, y+10, 240, 80, fc='#9A7B58', ec='none', r=10)
    for dx in (-80, -10, 60):
        c.line([(x+dx, y+10), (x+dx, y-40)], GREEN, 6); c.poly([(x+dx, y-20), (x+dx+34, y-44), (x+dx+26, y-8)], fc=GREEN); c.poly([(x+dx, y-8), (x+dx-34, y-32), (x+dx-26, y+4)], fc=GREEN)
    for dx in (-100, -50, 20, 90, 105): c.circ(x+dx, y+40+(dx % 20), 7, fc='#F2F2F2')
def lemon_fish(c, x, y):
    fish(c, x-50, y, 1.3, '#8FA3B8'); lemon(c, x+80, y+10, 0.7)
def factory(c, x, y):
    c.rect(x-90, y-20, 150, 100, fc='#9AA3AF', ec='none', r=4); c.rect(x+30, y-80, 30, 110, fc='#7C8591', ec='none', r=3); c.rect(x-70, y, 40, 40, fc='#D5DBE3', ec='none', r=3)
    for (dx, dy, rr) in ((50, -100, 14), (66, -126, 18), (88, -158, 22)): c.circ(x+dx, y+dy, rr, fc='#D5DBE3')
    c.rect(x+60, y+60, 80, 20, fc='#7C8591', ec='none', r=4); bubbles(c, [(x+150, y+84), (x+140, y+98)], 7) if False else None
def stack_cards(c, labels, results, fc_res, head, hcol, hlight, arts):
    pass

def prop_figure(fid, head, hcol, hlight, arts, names, results, res_fc):
    c = new(750)
    box(c, 40, 20, 1520, 710, fc=hlight, ec=hcol, lw=4, r=26)
    chip(c, 70, 40, 360, 64, head, hcol, 'white', 36)
    cw = 280; gap = 20; x0 = 70
    for k in range(5):
        x = x0 + k*(cw+gap)
        card(c, x, 125, cw, 585)
        arts[k](c, x+cw/2, 225)
        chip(c, x+14, 405, cw-28, 104, names[k], PANEL, INK, 32, ec=EDGE)
        c.arrow((x+cw/2, 518), (x+cw/2, 555), GRAY, 8, 28, 24)
        chip(c, x+14, 565, cw-28, 125, results[k], res_fc, INK, 32)
    return c

def f01():
    arts = [lambda c, x, y: lemon(c, x, y+20, 1.3), lambda c, x, y: litmus(c, x, y+30, '#7EA3E6', '#F07A7A', 1.0), lambda c, x, y: ribbon_tube(c, x, y+10),
            lambda c, x, y: marble(c, x, y+10), lambda c, x, y: (electrode_beaker(c, x, y+95), bulb(c, x, y-5))]
    t = T('FG-IACB-01')
    return prop_figure('FG-IACB-01', '산 수용액', ACID, LACID, arts, ['신맛', '푸른색\n리트머스 종이', '마그네슘 리본', '탄산 칼슘\n(대리석)', '전류'],
                       ['신맛이 난다', '붉게 변한다', '수소 기체가\n발생한다', '이산화 탄소가\n발생한다', '전류가 흐른다'], 'white')

def f02():
    arts = [lambda c, x, y: soap(c, x, y+20), lambda c, x, y: litmus(c, x, y+30, '#F07A7A', '#7EA3E6', 1.0), lambda c, x, y: ribbon_tube(c, x, y+10, bub=False),
            lambda c, x, y: egg(c, x, y+30), lambda c, x, y: (electrode_beaker(c, x, y+95), bulb(c, x, y-5))]
    return prop_figure('FG-IACB-02', '염기 수용액', BASE, LBASE, arts, ['쓴맛과\n미끈거림', '붉은색\n리트머스 종이', '마그네슘 리본', '삶은 달걀 흰자', '전류'],
                       ['쓴맛이 나고\n미끈거린다', '푸르게 변한다', '변화가 없다', '물러지며 녹는다', '전류가 흐른다'], 'white')

def ion_row(c, x, y, ions, r=30, gap=20):
    """ions=[(색, 부호, 이름)] 구슬과 이름 칩을 가로로 나열"""
    cx = x
    for col, sg, nm in ions:
        plus_minus_bead(c, cx+r, y, r, col, sg); chip(c, cx+2*r+10, y-30, 100, 60, nm, 'white', INK, 34, ec=EDGE); cx += 2*r + 10 + 100 + gap
    return cx

def f03():
    t = T('FG-IACB-03'); header, rows = t[0], t[1:]
    colw = [290, 190, 640, 360]; top = 360
    H = fit_canvas(top, colw, header, rows); c = new(H)
    for x, col, tint, ttl, chem, ions in ((40, ACID, LACID, '산', 'HCl', [(HB, '+', 'H⁺'), (CL, '-', 'Cl⁻')]), (820, BASE, LBASE, '염기', 'NaOH', [(NA, '+', 'Na⁺'), (OH, '-', 'OH⁻')])):
        box(c, x, 20, 740, 320, fc=tint, ec=col, lw=4, r=24)
        chip(c, x+25, 40, 190, 64, ttl, col, 'white', 36); chip(c, x+235, 40, 470, 64, '이온화 반응식', 'white', INK, 32, ec=col)
        chip(c, x+40, 170, 190, 80, chem, 'white', INK, 38, ec=col)
        c.arrow((x+240, 210), (x+320, 210), GRAY, 9, 32, 28)
        cx = x+350
        for (bc, sg, nm) in ions:
            plus_minus_bead(c, cx+40, 190, 40, bc, sg); chip(c, cx+5, 245, 110, 60, nm, 'white', INK, 34, ec=EDGE); cx += 185
    fills = [[LGRAY, LACID if r[1] == '산' else LBASE, LGRAY, LGRAY] for r in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=GRAY, size=32)
    return c

def f04():
    t = T('FG-IACB-04'); header, rows = t[0], t[1:]
    colw = [330, 400, 400, 390]; top = 360
    H = fit_canvas(top, colw, header, rows); c = new(H)
    box(c, 40, 20, 1520, 320, fc=PANEL, ec=EDGE, lw=3, r=24)
    # 붉은 양배추 즙 시험관 3개
    for x, liq, nm in ((290, '#B58BD9', '붉은 양배추 즙'), (800, '#F0737A', '식초'), (1310, '#6AA8EA', '비눗물')):
        testtube(c, x, 50, 90, 190, liquid=liq, level=0.72); chip(c, x-170, 262, 340, 62, nm, 'white', INK, 32, ec=EDGE)
    fills = []; tcs = []
    for r in rows:
        f = [LGRAY]; 
        for s in r[1:]:
            f.append(CLR.get(s) or ({'푸른 종이가 붉게 변함': LACID, '변화 없음': LGRAY, '붉은 종이가 푸르게 변함': LBASE}.get(s, LGRAY)))
        fills.append(f)
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, ACID, GREEN, BASE], size=32)
    return c

def f05():
    t = T('FG-IACB-05'); header, rows = t[0], t[1:]
    colw = [165, 185, 255, 355, 520]; top = 470
    H = fit_canvas(top, colw, header, rows); c = new(H)
    box(c, 40, 20, 1520, 430, fc=PANEL, ec=EDGE, lw=3, r=24)
    # HCl 수용액 + NaOH 수용액 → 물 + 남는 이온
    card(c, 60, 40, 330, 260, fc=LACID, ec=ACID); card(c, 430, 40, 330, 260, fc=LBASE, ec=BASE)
    chip(c, 75, 55, 300, 60, 'HCl 수용액', ACID, 'white', 32); chip(c, 445, 55, 300, 60, 'NaOH 수용액', BASE, 'white', 32)
    plus_minus_bead(c, 140, 190, 36, HB, '+'); plus_minus_bead(c, 280, 190, 36, CL, '-'); plus_minus_bead(c, 510, 190, 36, NA, '+'); plus_minus_bead(c, 650, 190, 36, OH, '-')
    chip(c, 90, 240, 100, 52, 'H⁺', 'white', INK, 32); chip(c, 235, 240, 100, 52, 'Cl⁻', 'white', INK, 32); chip(c, 460, 240, 100, 52, 'Na⁺', 'white', INK, 32); chip(c, 600, 240, 110, 52, 'OH⁻', 'white', INK, 32)
    c.arrow((785, 170), (850, 170), GRAY, 9, 32, 28)
    card(c, 870, 40, 330, 260, fc=LGREEN, ec=GREEN); chip(c, 885, 55, 300, 60, '짝을 지어 물', GREEN, 'white', 32)
    plus_minus_bead(c, 930, 190, 30, HB, '+'); plus_minus_bead(c, 992, 190, 30, OH, '-')
    c.arrow((1032, 190), (1060, 190), GRAY, 6, 22, 18)
    chip(c, 1068, 150, 118, 80, 'H₂O', 'white', INK, 34, ec=GREEN)
    card(c, 1230, 40, 310, 260, fc='white', ec=EDGE); chip(c, 1245, 52, 280, 90, '반응에 참여하지\n않는 이온', GRAY, 'white', 32)
    plus_minus_bead(c, 1310, 190, 36, NA, '+'); plus_minus_bead(c, 1450, 190, 36, CL, '-')
    chip(c, 1260, 240, 100, 52, 'Na⁺', 'white', INK, 32); chip(c, 1400, 240, 100, 52, 'Cl⁻', 'white', INK, 32)
    chip(c, 60, 330, 1480, 100, 'H⁺ + OH⁻ → H₂O', LGREEN, INK, 40, ec=GREEN)
    fills = [[LACID, LBASE, LGREEN, LGRAY, LGRAY] for _ in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[ACID, BASE, GREEN, GRAY, GRAY], size=32)
    return c

def f06():
    rows = T('FG-IACB-06')[1:]
    H = 1110; c = new(H)
    gx0, gx1, gy0, gy1 = 190, 1500, 520, 70
    c.rect(150, 20, 1410, 660, fc=PANEL, ec=EDGE, lw=3, r=20)
    def px(v): return gx0 + (gx1-gx0-80)*v/100
    def py(tp): return gy0 - (gy0-gy1-60)*(tp-18)/(26-18)
    for tp in (20, 22, 24, 25): hline(c, gx0, gx1-30, py(tp), EDGE, 2, '--')
    pts = [(px(float(r[0])), py(float(r[2]))) for r in rows]
    c.line(pts, BLUE, 8)
    for (x, y) in pts: c.circ(x, y, 11, fc=BLUE, ec='white', lw=3)
    axes(c, gx0, gy0, gx1, gy1)
    for r in rows:
        w = 68 if len(r[0]) < 3 else 84
        chip(c, px(float(r[0]))-w/2, gy0+14, w, 52, r[0], 'white', INK, 32)
    for tp in (20, 22, 24, 25): chip(c, 60, py(tp)-26, 80, 52, str(tp), 'white', INK, 32)
    chip(c, gx0+10, 30, 560, 56, '혼합 용액의 최고 온도(℃)', BLUE, 'white', 32)
    chip(c, 880, 600, 620, 56, 'HCl 수용액의 부피(mL)', BLUE, 'white', 32)
    c.rect(40, 710, 1520, 380, fc=LGRAY, ec='none', r=20)
    chip(c, 60, 725, 560, 56, 'BTB 용액의 색', GRAY, 'white', 32)
    cmap = {'파란색': '#6AA8EA', '초록색': '#7FCB6E', '노란색': '#FFE45C'}
    for r in rows:
        x = px(float(r[0]))
        testtube(c, x, 800, 74, 160, liquid=cmap[r[3]], level=0.7)
        chip(c, x-54, 985, 108, 52, r[3], 'white', INK, 32)
    return c

def f07():
    t = T('FG-IACB-07'); header, rows = t[0], t[1:]
    colw = [250, 420, 330, 500]; top = 250
    H = fit_canvas(top, colw, header, rows); c = new(H)
    arts = [pill, field, lemon_fish, lambda c, x, y: factory(c, x-30, y+30)]
    for k in range(4):
        x = 40 + k*385; card(c, x, 20, 370, 210, fc=PANEL)
        arts[k](c, x+185, 120)
    fills = [[LGRAY, LACID if '산성' in r[1] and '염기' not in r[1][:2] else LBASE, LBASE if '염기성' in r[2] else (LACID if '산성' in r[2] else LBASE), LGREEN] for r in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, ACID, BASE, GREEN], size=32)
    return c

def bead_grid(c, x, y, items, cols, r=20, gap=6):
    """items=[(개수, 색, 부호)] → 격자에 구슬을 채운다"""
    seq = []
    for n, col, sg in items: seq += [(col, sg)]*n
    for i, (col, sg) in enumerate(seq):
        cx = x + (i % cols)*(2*r+gap) + r; cy = y + (i // cols)*(2*r+gap) + r
        plus_minus_bead(c, cx, cy, r, col, sg)
    rows_n = (len(seq)+cols-1)//cols
    return rows_n*(2*r+gap)

def f08():
    t = T('FG-IACB-08'); rows = t[1:]
    H = 1130; c = new(H)
    # 범례
    chip(c, 40, 20, 150, 56, '이온', GRAY, 'white', 32)
    lx = 210
    for col, sg, nm in ((HB, '+', 'H⁺'), (CL, '-', 'Cl⁻'), (NA, '+', 'Na⁺'), (OH, '-', 'OH⁻')):
        plus_minus_bead(c, lx+22, 48, 22, col, sg); chip(c, lx+52, 20, 110, 56, nm, 'white', INK, 32, ec=EDGE); lx += 190
    chip(c, 1010, 20, 550, 56, '10 mL마다 각 이온 2개', LGRAY, INK, 32)
    chip(c, 280, 96, 360, 56, '반응 전', GRAY, 'white', 32); chip(c, 700, 96, 400, 56, '반응 후 남은 이온', GRAY, 'white', 32)
    spec = [('(가)', 20, 30, [(4, CL, '-'), (6, NA, '+'), (2, OH, '-')], 'Cl⁻ 4개, Na⁺ 6개, OH⁻ 2개'),
            ('(나)', 30, 30, [(6, CL, '-'), (6, NA, '+')], 'Cl⁻ 6개, Na⁺ 6개'),
            ('(다)', 40, 20, [(8, CL, '-'), (4, NA, '+'), (4, HB, '+')], 'H⁺ 4개, Cl⁻ 8개, Na⁺ 4개')]
    for k, (nm, a, b, after, txt) in enumerate(spec):
        y = 170 + k*320; r = rows[k]
        h_, oh_ = a//10*2, b//10*2; nrem = min(h_, oh_)   # 10 mL마다 각 이온 2개, H⁺ 1개와 OH⁻ 1개가 짝을 지어 물이 됨
        calc = {'Cl⁻': h_, 'Na⁺': oh_, 'OH⁻': oh_-nrem, 'H⁺': h_-nrem}
        assert {nmz: n for (n, col_, sg_), nmz in zip(after, [{CL: 'Cl⁻', NA: 'Na⁺', OH: 'OH⁻', HB: 'H⁺'}[x[1]] for x in after]) } == {k: v for k, v in calc.items() if v}, (nm, after, calc)
        assert sum(n for n, _, _ in after) == int(r[4][:-1])
        assert r[0] == nm and r[1] == str(a) and r[2] == str(b) and r[3] == txt, (r, nm)
        c.rect(40, y, 1520, 300, fc=PANEL, ec=EDGE, lw=3, r=22)
        chip(c, 60, y+20, 110, 60, nm, GREEN, 'white', 36)
        chip(c, 60, y+95, 230, 180, f'HCl 수용액\n{a} mL\n+\nNaOH 수용액\n{b} mL', 'white', INK, 32) if False else None
        chip(c, 60, y+95, 230, 96, f'HCl {a} mL', LACID, INK, 32); chip(c, 60, y+200, 230, 80, f'NaOH {b} mL', LBASE, INK, 32)
        # 반응 전 구슬: H⁺ CL⁻ (HCl a mL), Na⁺ OH⁻ (NaOH b mL)
        bead_grid(c, 320, y+30, [(a//10*2, HB, '+'), (a//10*2, CL, '-'), (b//10*2, NA, '+'), (b//10*2, OH, '-')], 5, 19)
        c.arrow((660, y+150), (720, y+150), GRAY, 9, 32, 28)
        bead_grid(c, 750, y+30, after, 4, 19)
        chip(c, 1010, y+30, 520, 100, txt, 'white', INK, 32, ec=EDGE)
        chip(c, 1010, y+150, 250, 64, f'총 {r[4]}', LGRAY, INK, 32); chip(c, 1280, y+150, 250, 64, r[5], LACID if r[5] == '산성' else (LBASE if r[5] == '염기성' else LGREEN), INK, 32)
    return c

def energy_fig(fid, kind):
    t = T(fid); header, rows = t[0], t[1:]
    colw = [330, 520, 470, 180]; top = 470
    H = fit_canvas(top, colw, header, rows); c = new(H)
    hot = (kind == 'exo'); col = ACID if hot else BASE; tint = LACID if hot else LBASE
    box(c, 40, 20, 1000, 430, fc=PANEL, ec=EDGE, lw=3, r=24)
    axes(c, 120, 420, 1000, 50); chip(c, 140, 36, 150, 56, '에너지', GRAY, 'white', 32)
    yh, yl = 180, 300
    ya, yb = (yh, yl) if hot else (yl, yh)         # 반응물 / 생성물 높이
    c.rect(180, ya-14, 300, 28, fc=GRAY, ec='none', r=6); c.rect(660, yb-14, 300, 28, fc=GRAY, ec='none', r=6)
    chip(c, 260, ya-96 if hot else ya+28, 200, 56, '반응물', 'white', INK, 32, ec=EDGE)
    chip(c, 710, yb+28 if hot else yb-96, 200, 56, '생성물', 'white', INK, 32, ec=EDGE)
    c.line([(480, ya), (570, ya), (570, yb), (660, yb)], EDGE, 4, '--')
    c.arrow((570, ya+10), (570, yb-6), col, 10, 36, 32) if hot else c.arrow((570, ya-10), (570, yb+6), col, 10, 36, 32)
    chip(c, 600 if hot else 215, 208, 330, 60, '열을 방출함' if hot else '열을 흡수함', tint, INK, 34, ec=col)
    box(c, 1060, 20, 500, 430, fc=PANEL, ec=EDGE, lw=3, r=24)
    beaker(c, 1230, 200, 240, 190, liquid='#F7C5C0' if hot else '#BBDDF7', level=0.6)
    therm(c, 1420, 120, 170, 0.8 if hot else 0.25, col)
    chip(c, 1090, 36, 440, 56, '온도가 올라감' if hot else '온도가 내려감', tint, INK, 32, ec=col)
    fills = [[LGRAY, LGRAY, LGRAY, tint] for _ in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, GRAY, GRAY, col], size=32)
    return c

def f09(): return energy_fig('FG-IHEA-01', 'exo')
def f10(): return energy_fig('FG-IHEA-02', 'endo')

def f11():
    t = T('FG-IHEA-03'); header, rows = t[0], t[1:]
    colw = [250, 420, 220, 590]; top = 330
    H = fit_canvas(top, colw, header, rows); c = new(H)
    def lunch(c, x, y): c.rect(x-70, y-10, 140, 80, fc='#F2D9A4', ec=INK, lw=3, r=10); c.circ(x-20, y-24, 10, fc='white'); c.circ(x+20, y-40, 10, fc='white')
    def warmer(c, x, y): c.rect(x-60, y-20, 120, 90, fc='#F58A8E', ec=INK, lw=3, r=18)
    def stove(c, x, y): c.rect(x-70, y+10, 140, 60, fc='#C9CFD8', ec=INK, lw=3, r=10); flame(c, x, y+8, 0.8)
    def coldpack(c, x, y): c.rect(x-65, y-20, 130, 90, fc='#9CCBF2', ec=INK, lw=3, r=18)
    def bread(c, x, y): ell(c, x, y+30, 150, 80, fc='#D79B52', ec=INK, lw=3); 
    arts = [lunch, warmer, stove, coldpack, bread]
    for k in range(5):
        x = 40 + k*307; hot = rows[k][2] == '발열'
        card(c, x, 20, 290, 295, fc=LACID if hot else LBASE, ec=ACID if hot else BASE)
        arts[k](c, x+145, 120)
        chip(c, x+60, 235, 170, 60, rows[k][2], ACID if hot else BASE, 'white', 34)
        if hot: c.arrow((x+40, 185), (x+40, 150), ACID, 7, 24, 22); c.arrow((x+250, 185), (x+250, 150), ACID, 7, 24, 22)
        else: c.arrow((x+40, 150), (x+40, 185), BASE, 7, 24, 22); c.arrow((x+250, 150), (x+250, 185), BASE, 7, 24, 22)
    fills = [[LGRAY, LGRAY, LACID if r[2] == '발열' else LBASE, LGRAY] for r in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=GRAY, size=32)
    return c
