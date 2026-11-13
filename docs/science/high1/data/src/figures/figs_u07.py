# -*- coding: utf-8 -*-
from figkit import *
from figs_u06 import nchip, i_fan, i_speaker, i_phone, i_pole_turbine, BG
import math

def arc_pts(x, y, r, a0=40, a1=140, n=14):
    return [(x+r*math.cos(math.radians(a0+(a1-a0)*i/n)), y-r*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
def wifi(c, x, y, s=1.0, col=BLUE):
    for r in (26, 46, 66): c.line(arc_pts(x, y, r*s), col, 6)
    c.circ(x, y, 7*s, fc=col)
# ---- 아이콘
def ico_kit(c, x, y, s=1.0):
    c.rect(x-62*s, y-32*s, 124*s, 64*s, fc='white', ec=INK, lw=3, r=10); c.rect(x-40*s, y-16*s, 52*s, 32*s, fc='#E3F2FD', ec=INK, lw=2)
    c.line([(x-26*s, y-16*s), (x-26*s, y+16*s)], RED2, 5); c.line([(x-6*s, y-16*s), (x-6*s, y+16*s)], RED2, 5); c.circ(x+38*s, y, 10*s, fc=GRAY)
def ico_analyze(c, x, y, s=1.0):
    bar_icon(c, x-62*s, y+44*s, [30*s, 62*s, 46*s, 84*s], BLUE, w=20*s, gap=8*s)
    c.circ(x+26*s, y-8*s, 30*s, fc='none', ec=INK, lw=5); c.line([(x+48*s, y+14*s), (x+80*s, y+46*s)], INK, 9)
def ico_pill(c, x, y, s=1.0):
    c.rect(x-60*s, y-24*s, 60*s, 48*s, fc=RED2, ec=INK, lw=3, r=22*s); c.rect(x, y-24*s, 60*s, 48*s, fc='white', ec=INK, lw=3, r=22*s)
def ico_syringe(c, x, y, s=1.0):
    c.line([(x-44*s, y+44*s), (x+24*s, y-24*s)], '#90A4AE', 26*s); c.line([(x-44*s, y+44*s), (x+24*s, y-24*s)], '#E3F2FD', 14*s)
    c.line([(x+24*s, y-24*s), (x+54*s, y-54*s)], INK, 7*s); c.line([(x+40*s, y-68*s), (x+68*s, y-40*s)], INK, 9*s); c.line([(x-60*s, y+60*s), (x-44*s, y+44*s)], INK, 4*s)
def ico_card(c, x, y, s=1.0):
    c.rect(x-60*s, y-38*s, 120*s, 76*s, fc=BLUE, ec=INK, lw=3, r=10); c.rect(x-60*s, y-16*s, 120*s, 18*s, fc='white', ec='none'); c.circ(x+36*s, y+22*s, 9*s, fc=YEL)
def ico_db(c, x, y, s=1.0):
    ell(c, x, y+42*s, 112*s, 38*s, fc=GRAY); c.rect(x-56*s, y-42*s, 112*s, 84*s, fc=GRAY, ec='none'); ell(c, x, y-42*s, 112*s, 38*s, fc='#7C8799')
    for yy in (-14, 14): c.line([(x+56*s*math.cos(math.pi*i/16), y+yy*s+19*s*math.sin(math.pi*i/16)) for i in range(17)], 'white', 3)
def ico_text(c, x, y, s=1.0):
    c.rect(x-52*s, y-46*s, 104*s, 92*s, fc='white', ec=INK, lw=3, r=8)
    for dy in (-26, -6, 14, 32): c.line([(x-34*s, y+dy*s), (x+(34 if dy != 32 else 8)*s, y+dy*s)], GRAY, 6)
def ico_photo(c, x, y, s=1.0):
    c.rect(x-56*s, y-42*s, 112*s, 84*s, fc='#E3F2FD', ec=INK, lw=3, r=8); c.poly([(x-56*s+3, y+42*s-3), (x-16*s, y-8*s), (x+14*s, y+24*s), (x+30*s, y+8*s), (x+56*s-3, y+42*s-3)], fc=GREEN); c.circ(x+28*s, y-18*s, 11*s, fc=YEL)
def ico_pin(c, x, y, s=1.0):
    c.poly([(x-22*s, y-8*s), (x+22*s, y-8*s), (x, y+44*s)], fc=RED2); c.circ(x, y-18*s, 28*s, fc=RED2); c.circ(x, y-18*s, 10*s, fc='white')
def ico_map(c, x, y, s=1.0, dots=(), route=False):
    c.rect(x-70*s, y-48*s, 140*s, 96*s, fc='#E8F5E9', ec=INK, lw=3, r=10)
    if route: c.line([(x-50*s, y+30*s), (x-10*s, y+6*s), (x+10*s, y-20*s), (x+50*s, y-30*s)], BLUE, 8); c.circ(x+50*s, y-30*s, 9*s, fc=RED2)
    for dx, dy, r in dots: c.circ(x+dx*s, y+dy*s, r*s, fc=RED2)
def ico_shop(c, x, y, s=1.0):
    c.rect(x-62*s, y-46*s, 124*s, 92*s, fc='white', ec=INK, lw=3, r=10)
    for k in range(3): c.rect(x-50*s+k*36*s, y-34*s, 30*s, 30*s, fc=[ORANGE, SKY, GREEN][k], ec='none', r=4); c.rect(x-50*s+k*36*s, y+4*s, 30*s, 10*s, fc=LGRAY, ec='none')
    c.rect(x-50*s, y+24*s, 100*s, 12*s, fc=YEL, ec='none', r=5)
def ico_hospital(c, x, y, s=1.0):
    c.rect(x-70*s, y-46*s, 140*s, 100*s, fc='white', ec=INK, lw=3, r=6); c.rect(x-8*s, y-38*s, 16*s, 44*s, fc=RED2, ec='none'); c.rect(x-22*s, y-24*s, 44*s, 16*s, fc=RED2, ec='none'); c.rect(x-14*s, y+22*s, 28*s, 32*s, fc=GRAY, ec='none')
def ico_factory(c, x, y, s=1.0):
    c.rect(x-80*s, y-8*s, 160*s, 62*s, fc=GRAY, ec='none'); c.rect(x+44*s, y-62*s, 22*s, 56*s, fc='#546E7A', ec='none')
    c.poly([(x-80*s, y-8*s), (x-80*s, y-40*s), (x-40*s, y-8*s), (x-40*s, y-40*s), (x, y-8*s)], fc='#78909C')
    c.circ(x-46*s, y+50*s, 13*s, fc=ORANGE); c.line([(x-46*s, y+50*s), (x-12*s, y+14*s), (x+26*s, y+32*s)], ORANGE, 11); c.line([(x+26*s, y+32*s), (x+36*s, y+54*s)], INK, 6)
def ico_house(c, x, y, s=1.0):
    c.rect(x-60*s, y-4*s, 120*s, 64*s, fc='white', ec=INK, lw=3); c.poly([(x-76*s, y-4*s), (x, y-58*s), (x+76*s, y-4*s)], fc=RED2, ec=INK, lw=3); c.rect(x-12*s, y+26*s, 24*s, 34*s, fc=GRAY, ec='none')
def ico_chipcard(c, x, y, s=1.0):
    for k in range(4):
        d = -36+k*24; c.line([(x+d*s, y-46*s), (x+d*s, y+46*s)], GRAY, 6); c.line([(x-46*s, y+d*s), (x+46*s, y+d*s)], GRAY, 6)
    c.rect(x-34*s, y-34*s, 68*s, 68*s, fc='#455A64', ec='none', r=8); c.circ(x, y, 12*s, fc='#4FC3F7')
def ico_flask(c, x, y, s=1.0):
    c.poly([(x-16*s, y-54*s), (x+16*s, y-54*s), (x+16*s, y-18*s), (x+56*s, y+44*s), (x-56*s, y+44*s), (x-16*s, y-18*s)], fc='#E3F2FD', ec=INK, lw=3)
    c.poly([(x-30*s, y+8*s), (x+30*s, y+8*s), (x+56*s, y+44*s), (x-56*s, y+44*s)], fc=GREEN)
def ico_file(c, x, y, s=1.0):
    c.rect(x-48*s, y-56*s, 96*s, 112*s, fc='white', ec=INK, lw=3, r=8)
    for dy in (-30, -10, 10): c.line([(x-30*s, y+dy*s), (x+30*s, y+dy*s)], GRAY, 6)
    c.rect(x-30*s, y+26*s, 40*s, 18*s, fc=SKY, ec='none', r=4)
def ico_scale(c, x, y, s=1.0):
    c.line([(x-44*s, y-24*s), (x+44*s, y-24*s)], INK, 6); c.line([(x, y-24*s), (x, y+30*s)], INK, 6); c.line([(x-26*s, y+32*s), (x+26*s, y+32*s)], INK, 7)
    for d in (-44, 44):
        c.line([(x+d*s, y-24*s), (x+(d-14)*s, y+8*s)], INK, 3); c.line([(x+d*s, y-24*s), (x+(d+14)*s, y+8*s)], INK, 3); c.line([(x+(d-18)*s, y+8*s), (x+(d+18)*s, y+8*s)], INK, 6)
def ico_shield(c, x, y, s=1.0):
    c.poly([(x-34*s, y-34*s), (x+34*s, y-34*s), (x+34*s, y+6*s), (x, y+44*s), (x-34*s, y+6*s)], fc='#4FC3F7', ec=INK, lw=3)
    c.line([(x-14*s, y-4*s), (x-2*s, y+12*s), (x+18*s, y-16*s)], 'white', 7)
def ico_virus(c, x, y, s=1.0):
    for k in range(10):
        a = k*math.pi/5; c.line([(x+46*s*math.cos(a), y+46*s*math.sin(a)), (x+64*s*math.cos(a), y+64*s*math.sin(a))], PURPLE, 6); c.circ(x+68*s*math.cos(a), y+68*s*math.sin(a), 7*s, fc=PURPLE)
    c.circ(x, y, 46*s, fc='#B39DDB', ec=PURPLE, lw=3); c.circ(x-14*s, y-10*s, 8*s, fc='white'); c.circ(x+14*s, y+12*s, 6*s, fc='white')
def ico_wheat(c, x, y, s=1.0):
    c.line([(x, y+56*s), (x, y-40*s)], BROWN, 6)
    for k in range(4):
        yy = y-40*s+k*22*s; ell(c, x-18*s, yy, 30*s, 14*s, fc=YEL, angle=-40); ell(c, x+18*s, yy, 30*s, 14*s, fc=YEL, angle=40)
    drop(c, x+70*s, y+20*s, 26*s*0.8)
def ico_datalock(c, x, y, s=1.0):
    bar_icon(c, x-60*s, y+40*s, [34*s, 60*s, 46*s], BLUE, w=22*s, gap=8*s); lock(c, x+40*s, y+4*s, 0.9*s)
def ico_bus(c, x, y, s=1.0):
    c.rect(x-80*s, y-42*s, 160*s, 80*s, fc=YEL, ec=INK, lw=3, r=14)
    for k in range(4): c.rect(x-66*s+k*36*s, y-30*s, 28*s, 28*s, fc='#E3F2FD', ec=INK, lw=2)
    c.circ(x-46*s, y+40*s, 15*s, fc=INK); c.circ(x+46*s, y+40*s, 15*s, fc=INK)
def ico_stop(c, x, y, s=1.0):
    c.rect(x-4*s, y-50*s, 8*s, 100*s, fc=GRAY, ec='none'); c.circ(x, y-52*s, 26*s, fc=BLUE, ec=INK, lw=3); c.rect(x-10*s, y-60*s, 20*s, 16*s, fc='white', ec='none', r=3)
def ico_gear_chart(c, x, y, s=1.0):
    gear(c, x-24*s, y-10*s, 34*s, GRAY); gear(c, x+50*s, y+34*s, 20*s, ORANGE)
def ico_x(c, x, y, s=1.0): c.line([(x-18*s, y-18*s), (x+18*s, y+18*s)], RED2, 9); c.line([(x-18*s, y+18*s), (x+18*s, y-18*s)], RED2, 9)
def ico_plus(c, x, y, s=1.0): c.line([(x-18*s, y), (x+18*s, y)], GREEN, 9); c.line([(x, y-18*s), (x, y+18*s)], GREEN, 9)
def ico_heart(c, x, y, s=1.0):
    c.circ(x-22*s, y-12*s, 26*s, fc=RED2); c.circ(x+22*s, y-12*s, 26*s, fc=RED2); c.poly([(x-47*s, y-2*s), (x+47*s, y-2*s), (x, y+50*s)], fc=RED2)
def ico_magnifier_bars(c, x, y, s=1.0):
    bar_icon(c, x-60*s, y+40*s, [30*s, 56*s, 44*s], BLUE, w=20*s, gap=8*s)
    c.circ(x+24*s, y-8*s, 30*s, fc='none', ec=INK, lw=5); c.line([(x+46*s, y+14*s), (x+76*s, y+44*s)], INK, 9)
def ico_antibody(c, x, y, s=1.0, col=GREEN, ang=0):
    a = math.radians(ang); R = lambda dx, dy: (x+(dx*math.cos(a)-dy*math.sin(a))*s, y+(dx*math.sin(a)+dy*math.cos(a))*s)
    c.line([R(0, 40), R(0, 0)], col, 11); c.line([R(0, 0), R(-30, -34)], col, 11); c.line([R(0, 0), R(30, -34)], col, 11)
def ico_protein(c, x, y, s=1.0, col=RED2):
    c.circ(x, y, 24*s, fc=col)
    for k in range(6):
        a = k*math.pi/3; c.line([(x+24*s*math.cos(a), y+24*s*math.sin(a)), (x+38*s*math.cos(a), y+38*s*math.sin(a))], col, 6)
def ico_strand(c, x, y, s=1.0, n=5, cols=(BLUE, ORANGE)):
    c.line([(x, y-46*s), (x, y+46*s)], GRAY, 6)
    for k in range(n):
        yy = y-40*s+k*80*s/(n-1); c.line([(x-18*s, yy), (x+18*s, yy)], cols[k%2], 7)
def ico_strip(c, x, y, s=1.0, color=True):
    c.rect(x-70*s, y-18*s, 140*s, 36*s, fc='white', ec=INK, lw=3, r=8); c.rect(x-6*s, y-14*s, 8*s, 28*s, fc=RED2 if color else LGRAY, ec='none'); c.rect(x+22*s, y-14*s, 8*s, 28*s, fc=RED2, ec='none')

def panel_(c, top, x=30):
    c.rect(x, 20, 1540, top-30, fc=BG, ec=EDGE, lw=3, r=24)

# ========================= IFUT-01
def f01():
    fid = 'FG-IFUT-01'; t = T(fid); names = [r[0] for r in t[1:]]; assert names == ['진단', '추적', '치료', '예방']
    TOP = 430
    def art(c):
        panel_(c, TOP)
        icons = [ico_kit, ico_analyze, ico_pill, ico_syringe]; xs = [220, 600, 980, 1360]
        for i, x in enumerate(xs):
            c.circ(x, 160, 96, fc='white', ec=EDGE, lw=4); icons[i](c, x, 160, 0.9)
            chip(c, x-110, 276, 220, 58, names[i], GRAY, 'white', 34)
            if i < 3: arr(c, (x+108, 160), (xs[i+1]-108, 160), GRAY, 12, 40, 32)
        c.line([(1360, 338), (1360, 386), (220, 386)], GRAY, 8, '--'); arr(c, (220, 386), (220, 342), GRAY, 8, 30, 24)
    return std(fid, TOP, art, weights=[0.7, 1.5, 1.9])

# ========================= IFUT-02
def f02():
    fid = 'FG-IFUT-02'; t = T(fid); names = [r[0] for r in t[1:]]; assert names == ['핵산 검사', '항원 검사', '항체 검사']
    TOP = 400
    def draw(c, k, cx, cy, w, ha):
        yy = cy - 24
        if k == 0:
            ico_strand(c, cx-190, yy, 0.85, 5)
            arr(c, (cx-155, yy), (cx-112, yy), GRAY, 6, 18, 14)
            for xx in (cx-70, cx-24): ico_strand(c, xx, yy, 0.85, 5)
            arr(c, (cx+10, yy), (cx+52, yy), GRAY, 6, 18, 14)
            for xx in (cx+90, cx+130, cx+170, cx+210): ico_strand(c, xx, yy, 0.85, 5)
        else:
            col = GREEN if k == 1 else BLUE
            ico_antibody(c, cx-110, yy+28, 1.2, col, 0); ico_protein(c, cx-110, yy-34, 1.0, RED2)
            ico_strip(c, cx+90, yy+10, 1.1)
    def art(c):
        panel_(c, TOP)
        cardrow(c, 40, TOP-70, 3, draw, names, lh=64, gap=16)
    return std(fid, TOP, art, weights=[0.8, 1.1, 1.5, 1.6])

# ========================= IFUT-03
def f03():
    fid = 'FG-IFUT-03'; t = T(fid); new_ = [int(r[1]) for r in t[1:]]; cum = [int(r[2]) for r in t[1:]]; wk = [r[0] for r in t[1:]]
    run = 0
    for a, b in zip(new_, cum): run += a; assert run == b
    TOP = 800
    def art(c):
        c.rect(30, 20, 1540, 370, fc=BG, ec=EDGE, lw=3, r=24); c.rect(30, 400, 1540, 390, fc=BG, ec=EDGE, lw=3, r=24)
        xk = lambda i: 300 + i*270
        # (위) 신규 환자 수 막대
        y0 = 330; ya = lambda v: y0 - v*3
        axes(c, 190, y0, 1540, 70)
        for i, v in enumerate(new_):
            c.rect(xk(i)-60, ya(v), 120, y0-ya(v), fc=BLUE, ec='none', r=6); nchip(c, xk(i)-50, ya(v)-58, str(v), 100, 'white', INK, 'none')
            tx(c, xk(i), y0+32, wk[i], 32)
        legend_bead(c, 1000, 52, 16, BLUE, t[0][1], 32)
        # (아래) 누적 환자 수 선
        y1 = 730; yb = lambda v: y1 - v
        axes(c, 190, y1, 1540, 450)
        pts = [(xk(i), yb(v)) for i, v in enumerate(cum)]
        curveline(c, pts, ORANGE, 9, True, 12)
        for i, v in enumerate(cum):
            nchip(c, xk(i)-50, yb(v)-66, str(v), 100, 'white', INK, 'none'); tx(c, xk(i), y1+32, wk[i], 32)
        legend_bead(c, 230, 440, 16, ORANGE, t[0][2], 32)
    return std(fid, TOP, art, weights=[0.8, 1.2, 1.2])

# ========================= IFUT-04
def f04():
    fid = 'FG-IFUT-04'; t = T(fid); assert [r[0] for r in t[1:]] == ['많은 양', '빠른 속도', '다양한 형태']
    TOP = 520
    srcs = [(ico_card, '교통 카드'), (ico_text, '글'), (ico_photo, '사진'), (lambda c, x, y: i_speaker(c, x-8, y, 0.75), '소리'), (ico_pin, '위치')]
    def art(c):
        panel_(c, TOP)
        w = (1480-4*20)/5
        for k, (fn, nm) in enumerate(srcs):
            x = 50 + k*(w+20); card(c, x, 40, w, 230)
            fn(c, x+w/2, 40+76, ) if False else fn(c, x+w/2, 40+88)
            chip(c, x+10, 40+230-66, w-20, 56, nm, PANEL, INK, 32, ec=EDGE)
            arr(c, (x+w/2, 276), (800 + (k-2)*90, 340), GRAY, 8, 26, 22)
        ico_db(c, 800, 410, 1.1)
        chip(c, 920, 380, 230, 58, '빅데이터', GRAY, 'white', 34)
    return std(fid, TOP, art, weights=[0.9, 1.7, 1.7])

# ========================= IFUT-05
def f05():
    fid = 'FG-IFUT-05'; t = T(fid); names = [r[0] for r in t[1:]]; assert names == ['수집', '저장', '분석', '활용']
    TOP = 380
    def draw(c, k, cx, cy, w, ha):
        if k == 0: ico_card(c, cx-60, cy+4, 0.8); ico_stop(c, cx+90, cy+8, 0.9)
        elif k == 1: ico_db(c, cx, cy, 1.0)
        elif k == 2: ico_analyze(c, cx, cy, 1.0)
        else: ico_bus(c, cx, cy, 1.0)
    def art(c):
        panel_(c, TOP)
        gap = 70; w = (1480 - 3*gap)/4
        cardrow(c, 40, TOP-80, 4, draw, names, x0=50, total=1480, gap=gap, lh=64)
        for k in range(3):
            xa = 50 + k*(w+gap) + w
            arr(c, (xa+8, 40+(TOP-80)/2), (xa+gap-8, 40+(TOP-80)/2), GRAY, 12, 38, 30)
    return std(fid, TOP, art, weights=[0.7, 1.4, 1.8])

# ========================= IFUT-06
def f06():
    fid = 'FG-IFUT-06'; t = T(fid); names = [r[0] for r in t[1:]]
    TOP = 440
    icons = [lambda c, x, y: ico_map(c, x, y, 1.0, route=True), lambda c, x, y: ico_map(c, x, y, 1.0, dots=[(-30, -10, 14), (10, 16, 18), (40, -22, 10), (-8, 30, 9)]), ico_shop]
    def draw(c, k, cx, cy, w, ha):
        icons[k](c, cx, cy-34)
        yy = cy+ha/2-62
        lock(c, cx-150, yy+26, 0.7); chip(c, cx-110, yy, 260, 54, t[0][3], LYELLOW, INK, 32, ec='none')
    def art(c):
        panel_(c, TOP)
        cardrow(c, 40, TOP-80, 3, draw, names, x0=50, total=1480, gap=16, lh=64)
    return std(fid, TOP, art, weights=[1.2, 1.1, 1.1, 1.5])

# ========================= IFUT-07
def f07():
    fid = 'FG-IFUT-07'; t = T(fid); names = [r[0] for r in t[1:]]; assert names == ['데이터 준비', '학습', '예측', '평가·개선']
    TOP = 440
    def draw(c, k, cx, cy, w, ha):
        yy = cy - 30
        if k == 0:
            for dx, nm in ((-80, '고양이'), (80, '강아지')):
                ico_photo(c, cx+dx, yy-10, 0.6); chip(c, cx+dx-70, yy+42, 140, 52, nm, LYELLOW, INK, 32, ec='none')
        elif k == 1:
            ico_photo(c, cx-90, yy, 0.55); arr(c, (cx-40, yy), (cx+10, yy), GRAY, 6, 18, 14); ico_gear_chart(c, cx+80, yy, 1.0)
        elif k == 2:
            ico_photo(c, cx-80, yy, 0.6); arr(c, (cx-20, yy), (cx+22, yy), GRAY, 6, 18, 14); chip(c, cx+30, yy-26, 120, 52, '고양이', LYELLOW, INK, 32, ec='none')
        else:
            ico_photo(c, cx-90, yy, 0.55); ico_x(c, cx-90, yy, 1.4); arr(c, (cx-34, yy), (cx+16, yy), GRAY, 6, 18, 14)
            ico_photo(c, cx+10+60, yy, 0.55); ico_plus(c, cx+90, yy-52, 0.9)
    def art(c):
        panel_(c, TOP)
        gap = 70; w = (1480-3*gap)/4
        cardrow(c, 40, TOP-80, 4, draw, names, x0=50, total=1480, gap=gap, lh=64)
        for k in range(3):
            xa = 50 + k*(w+gap) + w; arr(c, (xa+8, 40+(TOP-80)/2), (xa+gap-8, 40+(TOP-80)/2), GRAY, 12, 38, 30)
    return std(fid, TOP, art, weights=[0.8, 1.5, 1.6])

# ========================= IFUT-08
def f08():
    fid = 'FG-IFUT-08'; t = T(fid); assert [r[0] for r in t[1:]] == ['센서', '제어 장치', '구동 장치', '사물인터넷']
    TOP = 480
    def art(c):
        c.rect(30, 20, 750, TOP-30, fc=BG, ec=EDGE, lw=3, r=24); c.rect(800, 20, 770, TOP-30, fc=BG, ec=EDGE, lw=3, r=24)
        rx, ry = 410, 270
        c.rect(rx-122, ry-38, 24, 76, fc=INK, ec='none', r=6); c.rect(rx+98, ry-38, 24, 76, fc=INK, ec='none', r=6)
        c.circ(rx, ry, 112, fc='#ECEFF1', ec=INK, lw=4)
        c.rect(rx-32, ry-132, 64, 20, fc='#4FC3F7', ec=INK, lw=3, r=6)
        c.rect(rx-46, ry-34, 92, 66, fc='#C8E6C9', ec=INK, lw=3, r=8); ico_chipcard(c, rx, ry-1, 0.5)
        c.circ(rx-70, ry+62, 20, fc=ORANGE, ec=INK, lw=3)
        chip(c, 60, 50, 150, 54, t[1][0], GRAY, 'white', 34); c.line([(210, 77), (300, 77), (rx-30, ry-122)], GRAY, 5)
        chip(c, 560, 120, 200, 54, t[2][0], GRAY, 'white', 34); c.line([(560, 147), (500, 160), (rx+46, ry-20)], GRAY, 5)
        chip(c, 60, 380, 200, 54, t[3][0], GRAY, 'white', 34); c.line([(260, 407), (310, 360), (rx-70, ry+62)], GRAY, 5)
        # 사물인터넷
        px, py = 1185, 270
        chip(c, 960, 40, 300, 56, t[4][0], GRAY, 'white', 34)
        for (qx, qy) in ((930, 230), (1450, 210), (1185, 420)): c.line([(px, py), (qx, qy)], BLUE, 6, '--')
        i_phone(c, px, py, 1.1)
        bulb(c, 930, 240, 1.4); i_fan(c, 1450, 210, 0.55)
        c.circ(1185, 425, 36, fc='#ECEFF1', ec=INK, lw=3); c.rect(1170, 385, 30, 10, fc='#4FC3F7', ec=INK, lw=2, r=3)
        wifi(c, 1260, 190, 0.7)
        chip(c, 1240, 330, 190, 54, '스마트폰', PANEL, INK, 32, ec=EDGE)
    return std(fid, TOP, art, weights=[0.9, 1.7, 1.7])

# ========================= IFUT-09
def f09():
    fid = 'FG-IFUT-09'; t = T(fid); names = [r[0] for r in t[1:]]; assert names == ['인공지능', '로봇', '사물인터넷']
    TOP = 440
    def scene(k, c, cx, y):
        if k == 0: ico_hospital(c, cx-50, y); ico_photo(c, cx+84, y+10, 0.5); c.circ(cx+100, y-8, 22, fc='none', ec=INK, lw=4); c.line([(cx+116, y+8), (cx+136, y+28)], INK, 7)
        elif k == 1: ico_factory(c, cx, y)
        else: ico_house(c, cx-30, y); wifi(c, cx+90, y+10, 0.8)
    def draw(c, k, cx, cy, w, ha):
        scene(k, c, cx, cy-40)
        yy = cy+ha/2-62
        lock(c, cx-170, yy+26, 0.7); chip(c, cx-130, yy, 300, 54, t[0][2], LYELLOW, INK, 32, ec='none')
    def art(c):
        panel_(c, TOP)
        cardrow(c, 40, TOP-80, 3, draw, names, x0=50, total=1480, gap=16, lh=64)
    return std(fid, TOP, art, weights=[0.9, 1.7, 1.7])

# ========================= IFUT-10
def f10():
    fid = 'FG-IFUT-10'; t = T(fid); h = t[0]
    TOP = 470
    def art(c):
        panel_(c, TOP)
        lx, rx, by = 380, 1220, 130
        c.rect(790, by, 20, 250, fc=GRAY, ec='none'); c.rect(700, 370, 200, 26, fc=GRAY, ec='none', r=8)
        c.line([(lx, by), (rx, by)], INK, 10); c.circ(800, by, 16, fc=INK)
        chip(c, 690, 36, 220, 54, '쟁점', GRAY, 'white', 34)
        for x in (lx, rx):
            c.line([(x, by), (x-100, 250)], INK, 4); c.line([(x, by), (x+100, 250)], INK, 4); c.rect(x-120, 250, 240, 22, fc=GRAY, ec='none', r=10)
        ico_magnifier_bars(c, lx, 205, 0.8); ico_heart(c, rx, 205, 0.8)
        chip(c, lx-330, 300, 660, 60, h[1], LBLUE, INK, 34, ec='none'); chip(c, rx-290, 300, 580, 60, h[2], LRED, INK, 34, ec='none')
    return std(fid, TOP, art, weights=[1.2, 1.5, 1.6])

# ========================= IFUT-11
def f11():
    fid = 'FG-IFUT-11'; t = T(fid); assert t[1][0] == '찬성' and t[2][0] == '반대'
    TOP = 440
    def art(c):
        panel_(c, TOP)
        lx, rx = 330, 1240
        for x, col, nm, ev in ((lx, GREEN, '찬성', t[1][1]), (rx, RED2, '반대', t[2][1])):
            c.rect(x-10, 150, 20, 210, fc=GRAY, ec='none'); c.rect(x-150, 50, 300, 120, fc=col, ec=INK, lw=4, r=14); tx(c, x, 110, nm, 58, 'white')
        chip(c, lx-260, 310, 560, 58, t[1][1], LGREEN, INK, 32, ec='none'); chip(c, rx-330, 310, 640, 58, t[2][1], LRED, INK, 32, ec='none') if False else chip(c, rx-300, 310, 600, 58, t[2][1], LRED, INK, 32, ec='none')
        ico_text(c, 790, 160, 1.3); c.circ(850, 215, 38, fc='none', ec=INK, lw=6); c.line([(878, 243), (915, 280)], INK, 11)
        chip(c, 680, 330, 230, 58, '증거의 질', GRAY, 'white', 34)
    return std(fid, TOP, art, weights=[1.1, 1.6, 2.2])

# ========================= IFUT-12
def f12():
    fid = 'FG-IFUT-12'; t = T(fid); names = [r[0] for r in t[1:]]; assert names == ['연구 윤리', '자료 윤리', '인공지능 윤리']
    TOP = 400
    def draw(c, k, cx, cy, w, ha):
        fns = [ico_flask, ico_file, ico_chipcard]
        fns[k](c, cx-70, cy+6, 1.1)
        ico_scale(c, cx+80, cy-50, 0.9); ico_shield(c, cx+84, cy+56, 0.9)
    def art(c):
        panel_(c, TOP)
        cardrow(c, 40, TOP-80, 3, draw, names, x0=50, total=1480, gap=16, lh=64)
    return std(fid, TOP, art, weights=[0.9, 1.6, 1.6])

# ========================= IFUT-13
def f13():
    fid = 'FG-IFUT-13'; t = T(fid); names = [r[0] for r in t[1:]]
    TOP = 440
    icons = [ico_virus, lambda c, x, y: (earth(c, x-20, y+6, 56), cloud(c, x+60, y-34, 0.6)), ico_wheat, ico_datalock]
    def draw(c, k, cx, cy, w, ha): icons[k](c, cx, cy-8, ) if k != 0 else ico_virus(c, cx, cy-8, 0.9)
    def art(c):
        panel_(c, TOP)
        cardrow(c, 40, 300, 4, draw, names, x0=50, total=1480, gap=16, lh=64)
        chip(c, 140, 360, 560, 58, t[0][2], GRAY, 'white', 34); tx(c, 800, 389, '+', 48)
        chip(c, 900, 360, 560, 58, t[0][3], PANEL, INK, 34, ec=EDGE)
    return std(fid, TOP, art, weights=[1.0, 1.0, 1.4, 1.2])
