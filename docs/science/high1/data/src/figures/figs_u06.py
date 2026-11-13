# -*- coding: utf-8 -*-
from figkit import *
import math
BG = '#F6FAF2'
def nchip(c, x, y, s, w=None, fc='white', tc=INK, ec=EDGE, h=52):
    chip(c, x, y, w or (30*len(s)+44), h, s, fc, tc, 32, ec=ec)
# ---- 아이콘 (cx, cy 중심)
def i_fan(c, x, y, s=1.0):
    c.circ(x, y, 62*s, fc='#E3F2FD', ec=INK, lw=3)
    for k in range(3):
        a = k*2*math.pi/3
        ell(c, x+26*s*math.cos(a), y+26*s*math.sin(a), 50*s, 24*s, fc=BLUE, angle=math.degrees(a))
    c.circ(x, y, 9*s, fc=INK)
    c.rect(x-8*s, y+62*s, 16*s, 36*s, fc=GRAY, ec='none'); c.rect(x-34*s, y+94*s, 68*s, 10*s, fc=GRAY, ec='none', r=4)
def i_solar(c, x, y, s=1.0): panel(c, x, y+10*s, 150*s, 100*s); sun(c, x-40*s, y-70*s, 16*s)
def i_phone(c, x, y, s=1.0):
    c.rect(x-34*s, y-62*s, 68*s, 124*s, fc='#37474F', ec='none', r=10); c.rect(x-27*s, y-50*s, 54*s, 92*s, fc='#B2EBF2', ec='none'); bolt(c, x, y-4*s, 0.6*s)
def i_flash(c, x, y, s=1.0):
    c.rect(x-70*s, y-18*s, 110*s, 36*s, fc=GRAY, ec='none', r=8); c.poly([(x+40*s, y-26*s), (x+68*s, y-42*s), (x+68*s, y+42*s), (x+40*s, y+26*s)], fc='#546E7A')
    for dy in (-34, 0, 34): c.line([(x+78*s, y+dy*s), (x+118*s, y+dy*1.5*s)], YEL, 7)
def i_speaker(c, x, y, s=1.0):
    c.rect(x-44*s, y-60*s, 88*s, 120*s, fc='#455A64', ec='none', r=10); c.circ(x, y-22*s, 14*s, fc='#B0BEC5'); c.circ(x, y+16*s, 26*s, fc='#B0BEC5'); c.circ(x, y+16*s, 12*s, fc='#455A64')
    for r in (18, 34): c.line([(x+60*s+r*0.2, y-r*s*0.9), (x+60*s+r*0.9*s, y), (x+60*s+r*0.2, y+r*s*0.9)], BLUE, 5)
def i_dam(c, x, y, s=1.0, water=True):
    if water: c.rect(x-150*s, y-40*s, 110*s, 100*s, fc='#8CC8F0', ec='none')
    c.poly([(x-50*s, y-60*s), (x-14*s, y-60*s), (x+50*s, y+60*s), (x-50*s, y+60*s)], fc='#9AA3AF')
    if water:
        for k in range(3): c.line([(x+10*s+k*10*s, y+40*s+k*0), (x+50*s+k*14*s, y+48*s), (x+90*s+k*14*s, y+52*s)], BLUE, 6) if False else None
        c.line([(x+30*s, y+48*s), (x+70*s, y+54*s), (x+110*s, y+60*s)], BLUE, 8)
def i_bike(c, x, y, s=1.0):
    for dx in (-52, 52): c.circ(x+dx*s, y+24*s, 34*s, fc='none', ec=INK, lw=5)
    c.line([(x-52*s, y+24*s), (x-8*s, y-26*s), (x+36*s, y-26*s), (x+52*s, y+24*s)], INK, 6); c.line([(x-8*s, y-26*s), (x+4*s, y+24*s), (x-52*s, y+24*s)], INK, 6)
    arr(c, (x-120*s, y-50*s), (x-70*s, y-50*s), ORANGE, 6, 22, 18)
def i_pot(c, x, y, s=1.0):
    c.rect(x-60*s, y-10*s, 120*s, 70*s, fc='#78909C', ec='none', r=12); c.rect(x-70*s, y-18*s, 140*s, 14*s, fc='#546E7A', ec='none', r=5)
    for dx in (-30, 0, 30): c.line([(x+dx*s, y-30*s), (x+(dx+8)*s, y-50*s), (x+(dx-8)*s, y-68*s), (x+dx*s, y-86*s)], '#B0BEC5', 6)
def i_apple(c, x, y, s=1.0):
    c.circ(x-16*s, y, 38*s, fc=RED2); c.circ(x+16*s, y, 38*s, fc=RED2); ell(c, x+12*s, y-44*s, 40*s, 18*s, fc=GREEN, angle=-30); c.line([(x, y-30*s), (x, y-46*s)], BROWN, 5)
def i_atom(c, x, y, s=1.0):
    for ang in (0, 60, 120): ell(c, x, y, 150*s, 52*s, fc='none', ec=BLUE, lw=4, angle=ang)
    c.circ(x, y, 14*s, fc=RED2)
def i_wind(c, x, y, s=1.0):
    for k, dy in enumerate((-30, 0, 30)):
        c.line([(x-70*s, y+dy*s), (x+30*s, y+dy*s)], '#90A4AE', 7); c.circ(x+40*s, y+dy*s, 10*s, fc='none', ec='#90A4AE', lw=5)
def i_leaf(c, x, y, s=1.0): ell(c, x, y, 120*s, 70*s, fc=GREEN, angle=30); c.line([(x-50*s, y+34*s), (x+50*s, y-34*s)], DKGREEN, 5)
def i_coal(c, x, y, s=1.0):
    for dx, dy, r in ((-30, 20, 30), (22, 24, 28), (-6, -16, 28)): c.circ(x+dx*s, y+dy*s, r*s, fc='#37474F', ec='#607D8B', lw=3)
def i_geo(c, x, y, s=1.0):
    c.rect(x-80*s, y+10*s, 160*s, 50*s, fc='#8D6E63', ec='none'); ell(c, x, y+50*s, 90*s, 40*s, fc=RED2)
    for dx in (-20, 20): c.line([(x+dx*s, y+10*s), (x+(dx+8)*s, y-12*s), (x+(dx-8)*s, y-34*s), (x+dx*s, y-56*s)], '#B0BEC5', 6)
def i_cell(c, x, y, s=1.0):
    c.rect(x-70*s, y-50*s, 60*s, 110*s, fc='#4FC3F7', ec=INK, lw=3, r=10); c.rect(x+10*s, y-50*s, 60*s, 110*s, fc='#EF9A9A', ec=INK, lw=3, r=10)
    c.line([(x-40*s, y-50*s), (x-40*s, y-76*s), (x+40*s, y-76*s), (x+40*s, y-50*s)], INK, 5); bolt(c, x, y-100*s, 0.35*s) if False else None
def i_pole_turbine(c, x, y, s=1.0):
    c.line([(x, y+90*s), (x, y-10*s)], '#CFD8DC', 10); turbine(c, x, y-10*s, 70*s)
def i_window(c, x, y, s=1.0):
    c.rect(x-60*s, y-60*s, 120*s, 120*s, fc='#E3F2FD', ec=INK, lw=4); c.line([(x, y-60*s), (x, y+60*s)], INK, 4); c.line([(x-60*s, y), (x+60*s, y)], INK, 4)
    c.rect(x-48*s, y-48*s, 96*s, 96*s, fc='none', ec='#90A4AE', lw=3)
def i_strip(c, x, y, s=1.0):
    c.rect(x-80*s, y-20*s, 160*s, 40*s, fc='#ECEFF1', ec=INK, lw=3, r=8)
    for dx in (-48, -16, 16): c.rect(x+(dx-6)*s, y-8*s, 12*s, 16*s, fc=INK, ec='none')
    c.circ(x+54*s, y, 9*s, fc=GREEN); c.line([(x-80*s, y)], INK, 1) if False else None
def grid(c, y0, rows, cols, items, h=300, pad=16, label_h=60, total=1520, x0=40, fcs=None):
    """items: [(icon_fn, name, sub)]"""
    w = (total - pad*(cols-1))/cols
    for k, it in enumerate(items):
        r, q = divmod(k, cols); x = x0 + q*(w+pad); y = y0 + r*(h+pad)
        card(c, x, y, w, h, fc='white')
        it[0](c, x+w/2, y+(h-label_h-(60 if len(it) > 2 and it[2] else 0))/2 - 6)
        yy = y+h-label_h-8
        if len(it) > 2 and it[2]:
            chip(c, x+10, yy-62, w-20, 54, it[2], LGRAY, INK, 32); 
        chip(c, x+10, yy, w-20, label_h, it[1], (fcs[k] if fcs else GRAY), 'white', 32)

def f01():
    fid = 'FG-IENR-01'; t = T(fid)
    b, a, d = int(t[1][2]), int(t[2][2]), int(t[3][2]); assert b - a == d
    def art(c):
        c.rect(40, 20, 1520, 460, fc=BG, ec=EDGE, lw=3, r=24)
        pos = [(160, 140), (260, 190), (160, 250), (270, 310)]
        for (x, y) in pos: bead(c, x, y, 34, '#4D8FEA')
        nchip(c, 60, 400, '수소 원자핵 4개', 340, 'white')
        arr(c, (400, 230), (780, 230), GRAY, 14, 44, 36)
        bead(c, 1000, 230, 90, ORANGE)
        nchip(c, 840, 400, '헬륨 원자핵 1개', 340, 'white')
        for k in range(10):
            a_ = math.radians(k*36 + 12); c.line([(1000+110*math.cos(a_), 230+110*math.sin(a_)), (1000+170*math.cos(a_), 230+170*math.sin(a_))], YEL, 9)
        nchip(c, 1260, 120, '빛', 100, LYELLOW, INK, YEL); nchip(c, 1260, 190, '열', 100, LRED, INK, RED2)
        arr(c, (1200, 230), (1250, 146), YEL, 7, 22, 18) if False else None
    return std(fid, 500, art, [1, 1.6, 1.4], hfc=GRAY)

def f02():
    fid = 'FG-IENR-02'
    def art(c):
        c.rect(40, 20, 1520, 500, fc=BG, ec=EDGE, lw=3, r=24)
        sun(c, 190, 270, 60)
        items = [(lambda c, x, y: (tree(c, x, y+60, 0.8), None)[1], '광합성'), (i_wind, '바람'), (lambda c, x, y: (cloud(c, x, y-6, 0.8), drop(c, x-14, y+26, 9), drop(c, x+20, y+30, 8)), '물의 순환'), (i_coal, '화석 연료')]
        for k, (fn, nm) in enumerate(items):
            x = 440 + k*280 if False else 480; 
        # 위에서 아래로 4줄
        for k, (fn, nm) in enumerate(items):
            y = 40 + k*120
            card(c, 560, y, 760, 108, fc='white')
            fn(c, 680, y+54) if nm != '광합성' else tree(c, 680, y+92, 0.55)
            chip(c, 790, y+22, 320, 64, nm, GRAY, 'white', 34)
            arr(c, (260, 270), (550, y+54), YEL, 9, 30, 24)
        for k, lab in enumerate(['빛에너지 → 화학 에너지', '태양의 열에너지 → 공기의 운동 에너지', '태양의 열에너지 → 높은 곳 물의 위치 에너지', '옛 생물이 저장한 화학 에너지가 땅속에 남음']):
            pass
    return std(fid, 540, art, [1.1, 3, 1.6], hfc=GRAY)

def f03():
    fid = 'FG-IENR-03'; t = T(fid)
    fns = [lambda c, x, y: i_fan(c, x, y-6, 0.8), lambda c, x, y: i_solar(c, x, y+4, 0.9), lambda c, x, y: i_phone(c, x, y, 1.0), i_flash, i_speaker, lambda c, x, y: i_dam(c, x+20, y, 0.9)]
    names = [r[0] for r in t[1:]]
    def art(c):
        c.rect(30, 20, 1540, 650, fc=BG, ec=EDGE, lw=3, r=24)
        grid(c, 40, 2, 3, [(fns[k], names[k]) for k in range(6)], h=300, pad=16)
    colw = cw(1.2, 2, 1.6)
    H = fit_canvas(700, colw, t[0], t[1:]); c = new(H); art(c)
    tab(c, 40, 700, colw, t[0], t[1:], hfc=GRAY)
    return c

def dial(c, x, y, sc, r=110):
    c.circ(x, y, r, fc='white', ec=INK, lw=4)
    for k in range(-5, 6):
        a = math.radians(-90 + k*12); L = 14 if k % 1 == 0 else 8
        c.line([(x+(r-6)*math.cos(a), y+(r-6)*math.sin(a)), (x+(r-18)*math.cos(a), y+(r-18)*math.sin(a))], INK, 3)
    a = math.radians(-90 + sc*12); c.line([(x, y+10), (x+(r-26)*math.cos(a), y+(r-26)*math.sin(a))], RED2, 7); c.circ(x, y+10, 9, fc=INK)

def f04():
    fid = 'FG-IENR-04'
    def panel_(c, x0, ttl, direction, needle, first):
        c.rect(x0, 30, 740, 470, fc='white', ec=EDGE, lw=3, r=20)
        chip(c, x0+10, 40, 720, 60, ttl, GRAY, 'white', 34)
        coil(c, x0+250, 330, 170, 110, 6)
        mx = x0+80 if direction > 0 else x0+250
        magnet(c, mx+40, 330, 140, 46)
        if direction > 0: arr(c, (x0+60, 150), (x0+200, 150), BLUE, 8, 30, 26)
        else: arr(c, (x0+250, 150), (x0+110, 150), BLUE, 8, 30, 26)
        c.line([(x0+335, 330), (x0+400, 330), (x0+400, 280), (x0+460, 280)], INK, 5)
        c.line([(x0+170, 385), (x0+170, 480), (x0+470, 480), (x0+470, 330)], INK, 5)
        dial(c, x0+560, 280, 2*direction, 100)
        nchip(c, x0+400, 110, needle, 320, LYELLOW, INK, YEL)
        if first:
            nchip(c, x0+90, 240, '막대자석', 170, LGRAY, INK, 'none') if False else nchip(c, x0+50, 205, '막대자석', 170, LGRAY, INK, 'none')
            nchip(c, x0+250, 205, '코일', 100, LGRAY, INK, 'none')
            nchip(c, x0+510, 395, '검류계', 140, LGRAY, INK, 'none')
    def art(c):
        c.rect(40, 20, 1520, 520, fc=BG, ec=EDGE, lw=3, r=24)
        panel_(c, 60, '자석을 코일 속으로 넣는다', 1, '오른쪽으로 2눈금', True); panel_(c, 800, '자석을 코일에서 뺀다', -1, '왼쪽으로 2눈금', False)
        nchip(c, 60+215, 230, '코일', 100, LGRAY, INK, 'none') if False else None
    return std(fid, 560, art, [2.6, 1.5])

def f05():
    fid = 'FG-IENR-05'
    def art(c):
        c.rect(40, 20, 1520, 540, fc=BG, ec=EDGE, lw=3, r=24)
        srcs = ['고온 고압 증기', '떨어지는 물', '바람']
        for k, s in enumerate(srcs):
            nchip(c, 60, 60 + k*150, s, 270, LBLUE, INK, BLUE); arr(c, (340, 86+k*150), (470, 250), BLUE, 8, 28, 24)
        turbine(c, 560, 260, 90); nchip(c, 460, 380, '터빈', 200, GRAY, 'white', ec='none')
        c.rect(650, 252, 220, 16, fc=GRAY, ec='none')
        c.rect(870, 120, 450, 300, fc='white', ec=INK, lw=4, r=20); nchip(c, 960, 140, '발전기', 280, GRAY, 'white', ec='none') if False else nchip(c, 1000, 430, '발전기', 280, GRAY, 'white', ec='none')
        coil(c, 1090, 260, 220, 150, 6)
        magnet(c, 1090, 260, 150, 46)
        nchip(c, 1210, 150, '코일', 100, LGRAY) if False else None
        nchip(c, 905, 140, '자석', 100, LGRAY); nchip(c, 1180, 140, '코일', 100, LGRAY)
        c.line([(1320, 260), (1420, 260)], INK, 6); arr(c, (1420, 260), (1470, 260), YEL, 8, 26, 22) if False else None
        bulb(c, 1470, 250, 1.0); nchip(c, 1400, 330, '전류', 140, LYELLOW, INK, YEL)
    return std(fid, 590, art, [1.2, 1.6, 1.5])

def f06():
    fid = 'FG-IENR-06'
    def art(c):
        c.rect(40, 20, 1520, 600, fc=BG, ec=EDGE, lw=3, r=24)
        rows = [('화력 발전', '화석 연료를 태운다', i_coal, 0), ('원자력 발전', '우라늄의 핵분열', i_atom, 1)]
        for r, (nm, how, ic, k) in enumerate(rows):
            y = 40 + r*290
            chip(c, 60, y, 250, 56, nm, GRAY, 'white', 34)
            card(c, 60, y+70, 330, 190, fc='white'); ic(c, 225, y+140, 0.8); nchip(c, 70, y+198, how, 310, LORANGE, INK, 'none')
            arr(c, (400, y+165), (500, y+165), GRAY, 9, 30, 24)
            card(c, 510, y+70, 310, 190, fc='white'); cloud(c, 665, y+130, 1.2); nchip(c, 520, y+198, '고온 고압 증기', 290, LGRAY, INK, 'none')
            arr(c, (830, y+165), (930, y+165), GRAY, 9, 30, 24)
            card(c, 940, y+70, 260, 190, fc='white'); turbine(c, 1070, y+140, 60); nchip(c, 950, y+198, '터빈', 240, LGRAY, INK, 'none')
            arr(c, (1210, y+165), (1300, y+165), GRAY, 9, 30, 24)
            card(c, 1310, y+70, 250, 190, fc='white'); bolt(c, 1435, y+140, 1.0); nchip(c, 1320, y+198, '발전기', 230, LGRAY, INK, 'none')
    return std(fid, 640, art, [1, 1.6, 1.8, 2.8], hfc=GRAY)

def hbars(c, x, y0, rows, vmax, wmax, colors, bh=64, gap=26, namew=260, unit=''):
    for i, (nm, v) in enumerate(rows):
        y = y0 + i*(bh+gap)
        chip(c, x, y, namew, bh, nm, PANEL, INK, 32, ec=EDGE)
        c.rect(x+namew+16, y, v/vmax*wmax, bh, fc=colors[i], ec='none', r=8)
        chip(c, x+namew+16+v/vmax*wmax+10, y+6, 130 if len(str(v)) < 4 else 150, 52, f'{v}{unit}', 'white', INK, 32, ec='none')

def f07():
    fid = 'FG-IENR-07'; t = T(fid)
    rows = [(r[0], int(r[1])) for r in t[1:]]; assert rows[0][1] == 100
    colw = cw(1.2, 1.6, 2.4)
    top = 110 + 4*90 + 20
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    c.rect(40, 20, 1520, top-30, fc=BG, ec=EDGE, lw=3, r=24)
    chip(c, 70, 34, 760, 56, t[0][1], GRAY, 'white', 32)
    hbars(c, 70, 110, rows, 100, 760, [RED2, PURPLE, YEL, GREEN], bh=64, gap=26, namew=250)
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c

def f08():
    fid = 'FG-IENR-08'; t = T(fid)
    k = 2.0
    data = [(r[0], int(r[1]), int(r[2]), int(r[3])) for r in t[1:]]
    for nm, s, l, h in data: assert s == l + h == 100
    colw = cw(1.2, 1.6, 1.1, 1.1, 1.5)
    top = 560
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    c.rect(40, 20, 1520, top-30, fc=BG, ec=EDGE, lw=3, r=24)
    for i, (nm, s, l, h) in enumerate(data):
        y = 40 + i*260
        chip(c, 60, y, 240, 56, nm, GRAY, 'white', 34); nchip(c, 60, y+80, '전기 에너지', 250, LBLUE, INK, 'none')
        c.rect(330, y+40, 150, s*k, fc=BLUE, ec='none', r=6); nchip(c, 500, y+40+s*k/2-26, f'{s} J', 140, LBLUE, INK, 'none')
        nchip(c, 330, y+40+s*k+6, '전기 에너지', 220, LBLUE, INK, 'none') if False else None
        arr(c, (650, y+40+s*k/2), (770, y+40+s*k/2), GRAY, 10, 34, 28)
        c.rect(800, y+40, 150, l*k, fc=YEL, ec='none', r=6); c.rect(800, y+40+l*k, 150, h*k, fc=RED2, ec='none', r=6)
        nchip(c, 970, y+40+l*k/2-26 if l*k > 52 else y+36, f'{l} J', 140, LYELLOW, INK, 'none'); nchip(c, 970, y+40+l*k+h*k/2-26 + (0 if l*k > 52 else 20), f'{h} J', 140, LRED, INK, 'none')
        nchip(c, 1140, y+40+l*k/2-26 if l*k > 52 else y+36, '빛에너지', 200, LYELLOW, INK, 'none'); nchip(c, 1140, y+40+l*k+h*k/2-26 + (0 if l*k > 52 else 20), '열에너지', 200, LRED, INK, 'none')
    nchip(c, 330, 520-24, '전기 에너지', 220, LBLUE, INK, 'none') if False else None
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c

def f09():
    fid = 'FG-IENR-09'; t = T(fid)
    rows = [(r[0], int(r[2]), int(r[3]), int(r[4])) for r in t[1:]]
    for (nm, u, l, e), r in zip(rows, t[1:]): assert u + l == 100 and e == u
    colw = cw(1.2, 1, 1.2, 1.1, 0.8)
    top = 100 + 5*92 + 70
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    c.rect(40, 20, 1520, top-30, fc=BG, ec=EDGE, lw=3, r=24)
    tx(c, 1345, 66, '효율', 32)
    for i, (nm, u, l, e) in enumerate(rows):
        y = 100 + i*92
        chip(c, 60, y, 270, 70, nm, PANEL, INK, 34, ec=EDGE)
        c.rect(350, y, u*9, 70, fc=GREEN, ec='none', r=8); c.rect(350+u*9, y, l*9, 70, fc=LGRAY, ec='none', r=8)
        nchip(c, 1280, y+9, f'{e} %', 130, LGREEN, INK, GREEN)
    legend_bead(c, 360, 66, 15, GREEN, '유용한 출력 에너지', 32); legend_bead(c, 860, 66, 15, '#C8CED8', '흩어진 열 등', 32)
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c

def f10():
    fid = 'FG-IENR-10'; t = T(fid)
    w = [int(r[1]) for r in t[1:]]; h = [int(r[2]) for r in t[1:]]; kwh = [float(r[3]) for r in t[1:]]
    for a, b, k in zip(w, h, kwh): assert abs(a*b/1000 - k) < 1e-9
    colw = cw(1.2, 1, 1, 1.2)
    top = 520
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    c.rect(40, 20, 1520, top-30, fc=BG, ec=EDGE, lw=3, r=24)
    # 막대: 전력 사용량
    base = 440; kk = 21
    for i, (nm, col) in enumerate((('백열전구', ORANGE), ('LED 전구', GREEN))):
        bx = 120 + i*260; hh = kwh[i]*kk
        c.rect(bx, base-hh, 150, hh, fc=col, ec='none', r=6)
        nchip(c, bx-10, base-hh-62, f'{kwh[i]:g} kWh', 170, 'white', INK, 'none')
        chip(c, bx-30, base+8, 190, 52, nm, PANEL, INK, 32, ec=EDGE) if False else tx(c, bx+75, base+34, nm, 32)
    c.line([(80, base), (620, base)], INK, 4)
    # 아이콘 3개(이중창, 멀티탭)
    card(c, 700, 50, 380, 400, fc='white'); i_window(c, 890, 190, 1.2); nchip(c, 740, 360, '이중창', 300, LBLUE, INK, 'none')
    card(c, 1100, 50, 440, 400, fc='white'); i_strip(c, 1320, 190, 1.4); nchip(c, 1120, 360, '대기 전력 차단 멀티탭', 400, LGREEN, INK, 'none')
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c

def f11():
    fid = 'FG-IENR-11'; t = T(fid)
    fns = [i_solar, i_pole_turbine, i_dam, i_geo, i_leaf, i_cell]
    items = [(fns[k], t[k+1][0], t[k+1][1]) for k in range(6)]
    colw = cw(1, 1.2, 2.2)
    top = 40 + 2*356 + 30
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    c.rect(30, 20, 1540, top-30, fc=BG, ec=EDGE, lw=3, r=24)
    grid(c, 40, 2, 3, items, h=340, pad=16, label_h=60)
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c

def lineg(c, x0, x1, y0, y1, xlab, series, vmax, ticks):
    axes(c, x0, y0, x1+50, y1-30)
    ya = lambda v: y0 - v/vmax*(y0-y1)
    xk = lambda i: x0 + 70 + i*(x1-x0-110)/(len(xlab)-1)
    for v in ticks:
        hline(c, x0, x1+30, ya(v), EDGE, 2); chip(c, 40, ya(v)-24, 110, 48, str(v), 'white', INK, 32, ec='none')
    for i, s in enumerate(xlab): tx(c, xk(i), y0+34, s, 32)
    for vals, col, ls in series:
        curveline(c, [(xk(i), ya(v)) for i, v in enumerate(vals)], col, 9, True, 12)

def f12():
    fid = 'FG-IENR-12'; t = T(fid)
    xl = [r[0] for r in t[1:]]; S = [int(r[1]) for r in t[1:]]; W = [int(r[2]) for r in t[1:]]; Tt = [int(r[3]) for r in t[1:]]
    assert [a+b for a, b in zip(S, W)] == Tt
    colw = cw(1, 1, 1, 1)
    top = 640
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    lineg(c, 190, 1460, 560, 120, xl, [(S, ORANGE, '-'), (W, BLUE, '-'), (Tt, GRAY, '-')], 150, [0, 50, 100, 150])
    legend_bead(c, 220, 50, 16, ORANGE, '태양광 발전량', 32); legend_bead(c, 640, 50, 16, BLUE, '풍력 발전량', 32); legend_bead(c, 1020, 50, 16, GRAY, '합계', 32)
    tx(c, 1535, 600, '시각', 32)
    tab(c, 40, top, colw, t[0], t[1:], hfc=[GRAY, ORANGE, BLUE, GRAY])
    return c

def f13():
    fid = 'FG-IENR-13'; t = T(fid)
    nm = [r[0] for r in t[1:4]]; a = [int(r[1]) for r in t[1:4]]; b = [int(r[2]) for r in t[1:4]]
    assert sum(a) == 100 and sum(b) == 100 and int(t[4][1]) == 100 and int(t[4][2]) == 100
    colw = cw(1.4, 1, 1)
    top = 600
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    x0, y0, y1 = 190, 500, 90
    axes(c, x0, y0, 1560, y1-20)
    ya = lambda v: y0 - v/80*(y0-y1-20)
    for v in (20, 40, 60, 80):
        hline(c, x0, 1530, ya(v), EDGE, 2); chip(c, 40, ya(v)-24, 110, 48, str(v), 'white', INK, 32, ec='none')
    gw = 440
    for i in range(3):
        gx = x0 + 60 + i*gw
        c.rect(gx, ya(a[i]), 130, y0-ya(a[i]), fc=GRAY, ec='none'); c.rect(gx+140, ya(b[i]), 130, y0-ya(b[i]), fc=GREEN, ec='none')
        nchip(c, gx+5, ya(a[i])-58, str(a[i]), 120, 'white', INK, 'none'); nchip(c, gx+145, ya(b[i])-58, str(b[i]), 120, 'white', INK, 'none')
        tx(c, gx+135, y0+34, nm[i], 32)
    legend_bead(c, 220, 40, 16, GRAY, t[0][1], 32); legend_bead(c, 640, 40, 16, GREEN, t[0][2], 32)
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c

def f14():
    fid = 'FG-IENR-14'; t = T(fid)
    fns = [i_bike, lambda c, x, y: i_dam(c, x+30, y, 0.9), i_pot, lambda c, x, y: sun(c, x, y, 34), lambda c, x, y: (bulb(c, x-10, y-10, 1.2), bolt(c, x+60, y+10, 0.8)), i_apple, i_atom, i_speaker]
    items = [(fns[k], t[k+1][0], t[k+1][2]) for k in range(8)]
    colw = cw(1, 1.4, 1.8)
    top = 40 + 2*350 + 30
    H = fit_canvas(top, colw, t[0], t[1:]); c = new(H)
    c.rect(30, 20, 1540, top-30, fc=BG, ec=EDGE, lw=3, r=24)
    grid(c, 40, 2, 4, [(it[0], it[1]) for it in items], h=334, pad=16, label_h=60)
    tab(c, 40, top, colw, t[0], t[1:], hfc=GRAY)
    return c
