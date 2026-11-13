# -*- coding: utf-8 -*-
from figlib import *
from b1_u02a import mini_cell, mito, nucleus
import math

TEALT = '#D6F0F1'

def rbc(c, cx, cy, r):
    c.circ(cx, cy, r, fc='#E4574E', ec='#A8302A', lw=5)
    c.circ(cx, cy, r*0.58, fc='#C73F37', ec='none')
    c.circ(cx-r*0.12, cy-r*0.14, r*0.30, fc='#E98A82', ec='none', alpha=.8)

def neuron(c, x, y):
    P = '#8F73CC'
    bx, by = x+120, y+125
    # dendrites (short, branching) on top and left
    for ang, L in [(-165, 80), (-125, 90), (-85, 80), (-45, 78), (175, 70)]:
        a = math.radians(ang)
        mx_, my_ = bx+L*math.cos(a), by+L*math.sin(a)
        c.line([(bx, by), (mx_, my_)], c=P, lw=9)
        for da in (-.6, .6):
            c.line([(mx_, my_), (mx_+42*math.cos(a+da), my_+42*math.sin(a+da))], c=P, lw=6)
    # axon: curved path down-right
    pts = [(bx+10, by+45), (bx+30, by+105), (bx+70, by+165), (bx+100, by+225), (bx+125, by+275)]
    c.line(pts, c=P, lw=9)
    for (px, py, ang) in [(bx+38, by+118, 70), (bx+83, by+183, 58), (bx+113, by+246, 66)]:
        c.ell(px, py, 66, 38, fc='#FFE08A', ec='#D79A1B', lw=4, ang=ang)
    ex, ey = bx+125, by+275
    for dx in (-48, 0, 48):
        c.line([(ex, ey), (ex+dx, ey+42)], c=P, lw=6)
        c.circ(ex+dx, ey+46, 9, fc=P, ec='none')
    c.circ(bx, by, 52, fc='#CDBBEB', ec=PURPLE, lw=6)
    c.circ(bx-3, by, 19, fc='#8F73CC', ec='none')

def muscle(c, x, y):
    cx = x+180
    for k in range(3):
        yy = y+110+k*105
        c.rect(cx-150, yy, 300, 80, fc='#F6B4A0', ec='#B5472B', lw=5, r=40)
        for s in range(-5, 6):
            c.line([(cx+s*24, yy+14), (cx+s*24, yy+66)], c='#C9654A', lw=4, alpha=.8)
        for nx in (-100+k*35, 60+k*30):
            c.ell(cx+nx, yy+14, 34, 18, fc='#6A5ACD', ec='white', lw=2)

def epith(c, x, y):
    cx, cy = x+180, y+215
    R = 44
    rows = [(-1, [-1, 0, 1]), (0, [-1.5, -.5, .5, 1.5]), (1, [-1, 0, 1])]
    for r_, cols in rows:
        for q in cols:
            px = cx+q*(R*1.78); py = cy+r_*(R*1.55)
            pts = [(px+R*math.cos(math.radians(60*k+30)), py+R*math.sin(math.radians(60*k+30))) for k in range(6)]
            c.poly(pts, fc='#B7E3E6', ec='#1E8A90', lw=5)
            c.circ(px, py, 13, fc='#4A7BD0', ec='white', lw=2)

def cell04():
    c = Canvas()
    cards = [('적혈구', '가운데가 오목한\n납작한 원반', '산소를\n운반해요', RED, LRED, 'rbc'),
             ('신경 세포', '가늘고 긴\n돌기가 있어요', '신호를\n전달해요', PURPLE, LPURPLE, 'neuron'),
             ('근육 세포', '가늘고 길쭉한\n섬유 모양', '수축·이완으로\n몸을 움직여요', ORANGE, LORANGE, 'muscle'),
             ('상피 세포', '납작하고 빈틈\n없이 붙어 있어요', '몸의 표면을\n덮어 보호해요', TEAL, TEALT, 'epith')]
    W_, H_ = 740, 500
    for i, (nm, shape, fn, col, tint, kind) in enumerate(cards):
        x = 40+(i % 2)*780; y = 40+(i//2)*520
        c.rect(x, y, W_, H_, fc=tint, ec=col, lw=5, r=28)
        c.rect(x+16, y+16, 350, H_-32, fc='white', ec=col, lw=3, r=22)
        if kind == 'rbc':
            rbc(c, x+130, y+150, 78); rbc(c, x+250, y+250, 82); rbc(c, x+135, y+350, 72)
        elif kind == 'neuron': neuron(c, x+30, y+20)
        elif kind == 'muscle': muscle(c, x+4, y+30)
        else: epith(c, x+4, y+20)
        c.text(x+545, y+62, nm, size=44, color=col)
        c.rect(x+385, y+112, 112, 46, fc=col, ec=col, lw=2, r=14); c.text(x+441, y+135, '모양', size=29, color='white')
        c.text(x+385, y+215, shape, size=29, color=INK, ha='left')
        c.rect(x+385, y+292, 148, 46, fc=col, ec=col, lw=2, r=14); c.text(x+459, y+315, '하는 일', size=29, color='white')
        c.text(x+385, y+395, fn, size=29, color=INK, ha='left')
    c.rect(300, 1085, 1000, 80, fc=LYEL, ec=YEL, lw=4, r=24)
    c.text(800, 1125, '모양은 하는 일에 알맞아요', size=38, color=INK)
    return c

def tag(c, cx, cy, s, col):
    c.rect(cx-82, cy-27, 164, 54, fc=col, ec='white', lw=3, r=16)
    c.text(cx, cy, s, size=29, color='white')

def level_icon(c, kind, mx, my, plant, green=False):
    if kind == '세포':
        mini_cell(c, mx, my, 70)
    elif kind == '조직':
        for r_ in range(3):
            for q in range(3): mini_cell(c, mx-60+q*60, my-60+r_*60, 26)
    elif kind == '기관':
        if not plant:
            c.poly([(mx, my+90), (mx-95, my-5), (mx-85, my-70), (mx-40, my-85), (mx, my-45), (mx+40, my-85), (mx+85, my-70), (mx+95, my-5)], fc='#E05858', ec='#9E2323', lw=5)
            c.line([(mx-30, my-80), (mx-40, my-120)], c='#9E2323', lw=10); c.line([(mx+30, my-80), (mx+45, my-120)], c='#4A7BD0', lw=10)
        else:
            c.icon('leaf', mx, my, h=200)
    elif kind == '기관계':
        c.line([(mx-80, my+55), (mx, my-45), (mx+80, my+55)], c='#C98A1B', lw=14)
        c.circ(mx-80, my+55, 34, fc='#E05858', ec='#9E2323', lw=4); c.circ(mx, my-45, 34, fc='#F0A36B', ec='#B3601E', lw=4); c.circ(mx+80, my+55, 34, fc='#9B7FD6', ec='#5A3FA0', lw=4)
    elif kind == '조직계':
        for k, (nm, col) in enumerate([('표피', BLUE), ('관다발', ORANGE), ('기본', GREEN)]):
            yy = my-105+k*82
            c.rect(mx-100, yy, 200, 66, fc='white', ec=col, lw=5, r=20)
            c.text(mx, yy+33, nm, size=30, color=col)
    else:
        c.icon('rose' if plant else 'tiger', mx, my, **(dict(h=250) if plant else dict(w=210)))

def cell06():
    c = Canvas()
    cw, gap, x0 = 270, 37, 55
    A = ['세포', '조직', '기관', '기관계', '개체']
    Pl = ['세포', '조직', '조직계', '기관', '개체']
    for row, (title, col, tint, ys, seq, hl, tg) in enumerate([('동물', ORANGE, LORANGE, 105, A, '기관계', '동물만'), ('식물', GREEN, LGREEN, 640, Pl, '조직계', '식물만')]):
        c.rect(55, ys-85, 200, 66, fc=col, ec=col, lw=3, r=18); c.text(155, ys-52, title, size=40, color='white')
        bh = 430
        for i, nm in enumerate(seq):
            x = x0+i*(cw+gap)
            ishl = (nm == hl)
            c.rect(x, ys, cw, bh, fc=tint, ec=RED if ishl else col, lw=8 if ishl else 5, r=26)
            c.text(x+cw/2, ys+55, nm, size=42, color=RED if ishl else col)
            c.rect(x+16, ys+105, cw-32, 300, fc='white', ec=col, lw=3, r=18)
            level_icon(c, nm, x+cw/2, ys+255, row == 1)
            if ishl: tag(c, x+cw/2, ys+bh-4, tg, RED)
            if i < 4: c.arrow((x+cw+2, ys+bh/2), (x+cw+gap-2, ys+bh/2), c=GRAY, lw=6, hw=26, hl=22)
    c.rect(300, 1100, 1000, 70, fc=LYEL, ec=YEL, lw=4, r=22)
    c.text(800, 1135, '기관계는 동물에만, 조직계는 식물에만 있어요', size=34, color=INK)
    return c

def cell07():
    c = Canvas()
    lv = [('개체', PURPLE, LPURPLE), ('기관계', RED, LRED), ('기관', ORANGE, LORANGE), ('조직계', TEAL, TEALT), ('조직', GREEN, LGREEN), ('세포', BLUE, LBLUE)]
    ex_a = {'개체': '호랑이 한 마리\n사람 한 명', '기관계': '소화계 · 순환계\n호흡계', '기관': '위 · 소장\n심장 · 폐', '조직계': None, '조직': '근육 조직 · 상피 조직\n신경 조직', '세포': '근육 세포\n신경 세포'}
    ex_p = {'개체': '장미 한 그루', '기관계': None, '기관': '뿌리 · 줄기 · 잎\n꽃 · 열매', '조직계': '표피 · 관다발 ·\n기본 조직계', '조직': '표피 조직\n울타리 조직', '세포': '공변세포\n울타리 조직 세포'}
    c.rect(60, 36, 520, 70, fc=ORANGE, ec=ORANGE, lw=3, r=18); c.text(320, 71, '동물의 예', size=40, color='white')
    c.rect(1020, 36, 520, 70, fc=GREEN, ec=GREEN, lw=3, r=18); c.text(1280, 71, '식물의 예', size=40, color='white')
    rh, gap = 148, 28
    for i, (nm, col, tint) in enumerate(lv):
        y = 122+i*(rh+gap)
        c.rect(640, y, 320, rh, fc=tint, ec=col, lw=5, r=28)
        c.text(800, y+rh/2, nm, size=46, color=col)
        for (bx, key, d) in ((60, nm, ex_a), (1020, nm, ex_p)):
            t = d[key]
            if t is None:
                c.rect(bx, y+8, 520, rh-16, fc='#F5F6F8', ec='#AAB4C2', lw=3, r=20, ls=(0, (6, 5)))
                c.text(bx+260, y+rh/2, '동물에는 없음' if bx == 60 else '식물에는 없음', size=32, color='#7A8492')
            else:
                c.rect(bx, y+8, 520, rh-16, fc='white', ec=col, lw=3, r=20)
                c.text(bx+260, y+rh/2, t, size=32, color=INK)
        if i < 5:
            c.arrow((800, y+rh+gap-3), (800, y+rh+3), c=GRAY, lw=5, hw=22, hl=18)
    return c

FIGS = {'FG-CELL-04': cell04, 'FG-CELL-06': cell06, 'FG-CELL-07': cell07}
