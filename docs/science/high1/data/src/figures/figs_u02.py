# -*- coding: utf-8 -*-
"""U02 그림 1~9 (FG-IRDX-01~09) — 산화·환원"""
from figlib import *
import json
SPEC = json.load(open('/workspace/h1s2/figures/src/fig_specs.json', encoding='utf8'))
def T(fid): return SPEC[fid]['table']
OXI_L = LORANGE; RED_L = LBLUE
GOLD = '#E0A31A'; EL = '#F2C230'; OBEAD = '#E34D4D'; MBEAD = '#8A97A8'

def bead_s(c, x, y, r, col): bead(c, x, y, r, col)
def arrow_h(c, x0, x1, y, col=GRAY): c.arrow((x0, y), (x1, y), col, 9, 32, 28)
def make(fid, top_h, colw, fills_fn=None, hfc=GREEN, **kw):
    t = T(fid); header, rows = t[0], t[1:]
    H = fit_canvas(top_h, colw, header, rows, **kw)
    c = new(H)
    return c, header, rows

def f01():
    fid = 'FG-IRDX-01'; t = T(fid)
    rows = [[r[0].replace(' (', '\n('), r[1], r[2]] for r in t[1:]]
    colw = [740, 420, 340]; top = 330
    H = fit_canvas(top, colw, t[0], rows); c = new(H)
    # 왼쪽 산화 / 오른쪽 환원
    for x, col, tint, ttl, kind in ((40, ORANGE, LORANGE, '산화', 'get'), (820, BLUE, LBLUE, '환원', 'lose')):
        box(c, x, 20, 740, 290, fc=tint, ec=col, lw=4, r=24)
        chip(c, x+25, 40, 170, 64, ttl, col, 'white', 36)
        chip(c, x+215, 40, 480, 64, '산소를 얻음' if kind == 'get' else '산소를 잃음', 'white', INK, 34, ec=col)
        y = 200
        if kind == 'get':
            bead(c, x+110, y, 50, MBEAD); bead(c, x+250, y, 28, OBEAD); c.line([(x+165, y), (x+215, y)], INK, 1) if False else None
            arrow_h(c, x+320, x+420, y); bead(c, x+520, y, 50, MBEAD); bead(c, x+590, y+30, 28, OBEAD)
        else:
            bead(c, x+110, y, 50, MBEAD); bead(c, x+180, y+30, 28, OBEAD)
            arrow_h(c, x+260, x+360, y); bead(c, x+440, y, 50, MBEAD); bead(c, x+580, y, 28, OBEAD)
    legend_bead(c, 80, 284, 15, OBEAD, '산소', 32); legend_bead(c, 860, 284, 15, OBEAD, '산소', 32)
    fills = [[None, None, OXI_L if r[2] == '산화' else RED_L] for r in rows]
    tcs = [[None, None, ORANGE if r[2] == '산화' else BLUE] for r in rows]
    tab(c, 40, top, colw, t[0], rows, fills=fills, tcs=tcs, hfc=[GRAY, GRAY, GRAY], size=32)
    return c

def f02():
    fid = 'FG-IRDX-02'; t = T(fid)
    rows = [[r[0], r[2], r[3]] for r in t[1:]]; header = [t[0][0], t[0][2], t[0][3]]
    colw = [330, 560, 610]; top = 560
    H = fit_canvas(top, colw, header, rows); c = new(H)
    # (가) 도가니 가열
    box(c, 40, 20, 700, 520, fc=PANEL, ec=EDGE, lw=3, r=24); box(c, 780, 20, 780, 520, fc=PANEL, ec=EDGE, lw=3, r=24)
    chip(c, 60, 36, 330, 64, '(가) 구리 가열', ORANGE, 'white', 34)
    cx, cy = 390, 290
    c.poly([(cx-150, cy-40), (cx+150, cy-40), (cx+100, cy+60), (cx-100, cy+60)], fc='#C9CFD8', ec=INK, lw=4)
    ell(c, cx, cy-42, 270, 62, fc='#B5522E'); ell(c, cx, cy-60, 190, 40, fc='#C96A3F')
    c.line([(cx-190, cy+95), (cx+190, cy+95)], INK, 7); c.line([(cx-150, cy+95), (cx-150, cy+170)], INK, 7); c.line([(cx+150, cy+95), (cx+150, cy+170)], INK, 7)
    flame(c, cx, cy+215, 0.9)
    # (나) 시험관 + 석회수
    chip(c, 800, 36, 440, 64, '(나) 산화 구리 + 탄소', ORANGE, 'white', 34)
    c.rect(830, 250, 360, 100, fc='#EEF2F6', ec=INK, lw=5, r=40)
    c.rect(850, 280, 140, 40, fc='#2B2B2B', ec='none', r=10)
    c.line([(1190, 300), (1330, 300), (1330, 430)], INK, 7)
    testtube(c, 1330, 330, 150, 200, liquid='#E8ECF3', level=0.7)
    for bx, by in ((1305, 470), (1350, 440), (1330, 500), (1290, 430)): c.circ(bx, by, 9, fc='white', ec=INK, lw=2)
    flame(c, 920, 470, 1.0)
    chip(c, 1380, 230, 170, 60, '석회수', LBLUE, INK, 34)
    fills = [[LORANGE, LGRAY, LGRAY] for _ in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[ORANGE, GREEN, BLUE], size=32)
    return c

def f03():
    fid = 'FG-IRDX-03'; t = T(fid); header, rows = t[0], t[1:]
    colw = [560, 470, 470]; top = 330
    H = fit_canvas(top, colw, header, rows); c = new(H)
    chip(c, 40, 24, 300, 64, '산화된 물질', ORANGE, 'white', 34); chip(c, 360, 24, 300, 64, '환원된 물질', BLUE, 'white', 34)
    ys = 195
    # 반응식 한 줄 (칸 색으로 산화·환원 구분)
    items = [(300, 190, 'CuO', LBLUE, BLUE), (590, 150, 'H₂', LORANGE, ORANGE), (880, 130, 'Cu', 'white', EDGE), (1090, 190, 'H₂O', 'white', EDGE)]
    for x, w, s, fc, ec in items: chip(c, x, ys, w, 86, s, fc, INK, 40, ec=ec)
    c.text(540, ys+43, '+', 44, INK); c.text(810, ys+43, '→', 44, INK); c.text(1050, ys+43, '+', 44, INK)
    # 산소 이동 화살표(위쪽 곡선)
    pts = [(395 + (665-395)*k/20, ys-8 - 45*math.sin(math.pi*k/20)) for k in range(21)]
    c.line(pts[:-1], OBEAD, 8); c.arrow(pts[-2], (665, ys-6), OBEAD, 8, 34, 30)
    bead(c, 530, ys-58, 16, OBEAD)
    legend_bead(c, 720, 56, 16, OBEAD, '산소의 이동', 32)
    fills = [[None, LORANGE, LBLUE] for _ in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, ORANGE, BLUE], size=34)
    return c

def f04():
    fid = 'FG-IRDX-04'; t = T(fid); header, rows = t[0], t[1:]
    colw = [520, 580, 400]; top = 420
    H = fit_canvas(top, colw, header, rows); c = new(H)
    for x, col, tint, ttl, kind in ((40, ORANGE, LORANGE, '산화: 전자를 잃음', 'lose'), (820, BLUE, LBLUE, '환원: 전자를 얻음', 'gain')):
        box(c, x, 20, 740, 380, fc=tint, ec=col, lw=4, r=24)
        chip(c, x+25, 40, 520, 64, ttl, col, 'white', 34)
        y = 250
        if kind == 'lose':
            bead(c, x+130, y, 62, MBEAD); arrow_h(c, x+220, x+330, y)
            plus_minus_bead(c, x+440, y, 52, '#4C7FBF', '+')
            for k, (ex, ey) in enumerate(((x+560, y-60), (x+620, y-10))): bead(c, ex, ey, 20, EL)
            c.arrow((x+510, y-30), (x+545, y-52), GRAY, 5, 16, 14)
        else:
            plus_minus_bead(c, x+130, y, 52, '#4C7FBF', '+')
            for k, (ex, ey) in enumerate(((x+240, y-60), (x+300, y-10))): bead(c, ex, ey, 20, EL)
            c.arrow((x+270, y-80), (x+205, y-30), GRAY, 5, 16, 14) if False else None
            arrow_h(c, x+360, x+470, y); bead(c, x+580, y, 62, MBEAD)
    legend_bead(c, 560, 360, 20, EL, '전자', 32)
    fills = [[None, None, OXI_L if r[2] == '산화' else RED_L] for r in rows]
    tcs = [[None, None, ORANGE if r[2] == '산화' else BLUE] for r in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, tcs=tcs, hfc=GRAY, size=34)
    return c

def f05():
    fid = 'FG-IRDX-05'; t = T(fid); header, rows = t[0], t[1:]
    colw = [330, 640, 530]; top = 560
    H = fit_canvas(top, colw, header, rows); c = new(H)
    box(c, 40, 20, 1520, 520, fc=PANEL, ec=EDGE, lw=3, r=24)
    # 비커 + 푸른 용액 + 아연판
    bx, by, bw, bh = 220, 110, 520, 380
    beaker(c, bx+bw/2, by, bw, bh, liquid='#9CCBF2', level=0.72)
    c.rect(bx+90, by+70, 70, 290, fc='#9AA3AF', ec=INK, lw=3, r=6)
    c.rect(bx+90, by+190, 20, 160, fc='#B5522E', ec='none', r=4)
    for px, py in ((bx+260, by+230), (bx+350, by+300), (bx+430, by+240), (bx+300, by+340)): plus_minus_bead(c, px, py, 26, '#2F6DB5', '+')
    # 전자 이동 화살표
    for k, (ex, ey) in enumerate(((bx+150, by+20), (bx+210, by+20))): bead(c, ex, ey, 18, EL)
    c.arrow((bx+225, by+20), (bx+318, by+20), GRAY, 6, 22, 20) if False else None
    c.line([(bx+130, by+60), (bx+130, by+30), (bx+240, by+30)], GRAY, 6); c.arrow((bx+235, by+30), (bx+260, by+30), GRAY, 6, 22, 20)
    c.line([(bx+270, by+30), (bx+270, by+190)], GRAY, 6); c.arrow((bx+270, by+160), (bx+270, by+200), GRAY, 6, 24, 22)
    chip(c, 800, 60, 360, 64, '아연판(Zn)', 'white', INK, 34, ec=EDGE); chip(c, 800, 150, 560, 64, '푸른 용액(Cu²⁺ 이온)', 'white', INK, 34, ec=EDGE)
    chip(c, 800, 240, 560, 64, '붉은 갈색 고체(Cu)', 'white', INK, 34, ec=EDGE); legend_bead(c, 830, 350, 22, EL, '전자 2개가 Zn에서 Cu²⁺으로 이동', 34, maxw=720)
    chip(c, 800, 400, 560, 100, 'Zn → Zn²⁺ + 2e⁻', LORANGE, INK, 38) if False else None
    fills = [[LGRAY, LGRAY, LBLUE] for _ in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, GREEN, BLUE], size=32)
    return c

def f06():
    fid = 'FG-IRDX-06'; t = T(fid); header, rows = t[0], t[1:]
    colw = [330, 560, 560]; gap = 36; top = 20
    H = fit_canvas(top, colw, header, rows, gap=gap) ; c = new(H)
    fills = [[None, LORANGE, LBLUE] for _ in rows]; rp = []
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, ORANGE, BLUE], size=32, gap=gap, rowpos=rp)
    for (y, rh) in rp:
        for x0 in (40 + colw[0] + 4, 40 + colw[0] + gap + colw[1] + 4): c.poly([(x0, y+rh/2-14), (x0+gap-8, y+rh/2), (x0, y+rh/2+14)], fc=GRAY)
    return c

def f07():
    fid = 'FG-IRDX-07'; t = T(fid); header, rows = t[0], t[1:]
    colw = [200, 560, 360, 380]; top = 520
    H = fit_canvas(top, colw, header, rows); c = new(H)
    box(c, 40, 20, 1520, 480, fc=PANEL, ec=EDGE, lw=3, r=24)
    chip(c, 100, 190, 480, 130, '이산화 탄소 + 물', LBLUE, INK, 36, ec=BLUE); chip(c, 1020, 190, 480, 130, '포도당 + 산소', LORANGE, INK, 36, ec=ORANGE)
    pts = [(340 + 920*k/30, 190 - 100*math.sin(math.pi*k/30)) for k in range(31)]
    c.line(pts[:-1], GREEN, 10); c.arrow(pts[-2], (1260, 188), GREEN, 10, 40, 36)
    pts = [(1260 - 920*k/30, 320 + 100*math.sin(math.pi*k/30)) for k in range(31)]
    c.line(pts[:-1], ORANGE, 10); c.arrow(pts[-2], (340, 322), ORANGE, 10, 40, 36)
    chip(c, 650, 40, 300, 64, '광합성', GREEN, 'white', 36); chip(c, 620, 410, 360, 64, '세포호흡', ORANGE, 'white', 36)
    chip(c, 100, 340, 300, 60, '환원되는 쪽', BLUE, 'white', 32); chip(c, 1200, 340, 300, 60, '산화되는 쪽', ORANGE, 'white', 32)
    fills = [[LORANGE, LGRAY, LGRAY, LGRAY], [LGREEN, LGRAY, LGRAY, LGRAY]]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[GRAY, GRAY, GRAY, GRAY], size=32)
    return c

def f08():
    fid = 'FG-IRDX-08'; t = T(fid); header, rows = t[0], t[1:]
    colw = [470, 270, 760]; top = 400
    H = fit_canvas(top, colw, header, rows); c = new(H)
    # 가스레인지 / 자동차 / 화력 발전소
    for k in range(3): c.rect(40+k*250, 30, 235, 330, fc=PANEL, ec=EDGE, lw=3, r=22)
    x = 40
    c.rect(x+40, 200, 155, 80, fc='#C9CFD8', ec=INK, lw=3, r=10); c.rect(x+60, 280, 115, 14, fc=GRAY, ec='none'); flame(c, x+117, 190, 0.9)
    x = 290
    c.rect(x+25, 230, 185, 60, fc='#4C7FBF', ec='none', r=16); c.rect(x+60, 180, 110, 60, fc='#6C9BD3', ec='none', r=16)
    c.circ(x+65, 296, 26, fc=INK); c.circ(x+170, 296, 26, fc=INK); c.circ(x+65, 296, 11, fc='white'); c.circ(x+170, 296, 11, fc='white')
    x = 540
    c.rect(x+30, 200, 120, 130, fc='#9AA3AF', ec='none', r=4); c.rect(x+150, 120, 40, 210, fc='#7C8591', ec='none', r=4); c.rect(x+60, 240, 28, 50, fc='#C9CFD8', ec='none')
    for dx, dy, r in ((170, 90, 20), (190, 60, 26), (215, 36, 30)): c.circ(x+dx, dy+40, r, fc='#DDE2E8')
    # 반응 도식
    chip(c, 830, 30, 730, 64, '연료가 산소를 얻음(산화)', ORANGE, 'white', 34)
    chip(c, 830, 130, 190, 80, '연료', LORANGE, INK, 36, ec=ORANGE); c.text(1070, 170, '+', 44, INK); chip(c, 1120, 130, 190, 80, '산소', LGRAY, INK, 36)
    c.arrow((1215, 220), (1215, 270), GRAY, 8, 30, 26)
    chip(c, 830, 285, 320, 80, '이산화 탄소', LGRAY, INK, 36); c.text(1195, 325, '+', 44, INK); chip(c, 1240, 285, 160, 80, '물', LGRAY, INK, 36)
    fills = [[LORANGE, LGRAY, LGRAY] for _ in rows]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=[ORANGE, GRAY, GREEN], size=34)
    return c

def f09():
    fid = 'FG-IRDX-09'; t = T(fid); header, rows = t[0], t[1:]
    colw = [250, 470, 550, 230]; top = 520
    H = fit_canvas(top, colw, header, rows); c = new(H)
    box(c, 40, 20, 1520, 480, fc=PANEL, ec=EDGE, lw=3, r=24)
    c.poly([(150, 330), (190, 230), (300, 210), (400, 250), (430, 330)], fc='#B5622E', ec=INK, lw=4)
    chip(c, 100, 345, 380, 70, 'Fe₂O₃(철광석)', LORANGE, INK, 34, ec=ORANGE)
    c.rect(1120, 250, 330, 70, fc='#9AA3AF', ec=INK, lw=4, r=10); chip(c, 1110, 345, 350, 70, 'Fe(철)', LGRAY, INK, 34)
    pts = [(480 + 640*k/30, 220) for k in range(31)]
    c.arrow((500, 215), (1100, 215), BLUE, 12, 44, 38); c.arrow((1100, 345), (500, 345), ORANGE, 12, 44, 38)
    chip(c, 600, 90, 420, 70, '제련: Fe₂O₃ 환원', BLUE, 'white', 34); chip(c, 570, 385, 480, 70, '녹스는 과정: 철 산화', ORANGE, 'white', 34)
    fills = [[LGRAY, LGRAY, LGRAY, LBLUE], [LGRAY, LGRAY, LGRAY, LORANGE]]
    tab(c, 40, top, colw, header, rows, fills=fills, hfc=GRAY, size=32)
    return c
