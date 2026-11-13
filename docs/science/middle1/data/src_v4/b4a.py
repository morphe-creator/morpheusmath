# -*- coding: utf-8 -*-
from b3c import *

def balloon(c, cx, cy, r, fc='#F6A9A0', ec=RED, wr=False, knot=True):
    c.circ(cx, cy, r, fc=fc, ec=ec, lw=5)
    c.ell(cx-r*0.35, cy-r*0.4, r*0.3, r*0.18, fc='white', ec='none', alpha=.6, ang=-35)
    if knot:
        c.poly([(cx-9, cy+r+14), (cx+9, cy+r+14), (cx, cy+r-3)], fc=ec, ec='none')
    if wr:
        for dx, dy, L in [(-.45, .1, .35), (.15, .35, .3), (-.1, -.2, .25)]:
            c.line([(cx+dx*r, cy+dy*r), (cx+(dx+L)*r, cy+(dy+.08)*r)], c=ec, lw=3, alpha=.7)

def bag(c, cx, cy, w, h, puff, fc='#F7B05B', ec='#B8651A'):
    cr = 30
    P = [(cx-w/2, cy-h/2+cr), (cx-w/2-puff, cy), (cx-w/2, cy+h/2-cr), (cx+w/2, cy+h/2-cr), (cx+w/2+puff, cy), (cx+w/2, cy-h/2+cr)]
    c.bez(P, fc=fc, ec=ec, lw=5, closed=True)
    for yy in (cy-h/2, cy+h/2-cr):
        c.rect(cx-w/2, yy, w, cr, fc='#E8933A', ec=ec, lw=5)
        for k in range(1, 9):
            c.line([(cx-w/2+k*w/9, yy+4), (cx-w/2+k*w/9, yy+cr-4)], c=ec, lw=3, alpha=.6)
    c.ell(cx, cy, w*0.62, h*0.3, fc='#FFF4CC', ec=ec, lw=3)

def inward(c, cx, cy, rx, ry, n, L, col=GRAY, a0=-90):
    for k in range(n):
        a = math.radians(a0+360*k/n)
        p = (cx+math.cos(a)*(rx+L), cy+math.sin(a)*(ry+L)); q = (cx+math.cos(a)*rx, cy+math.sin(a)*ry)
        c.arrow(p, q, c=col, lw=6, hw=18, hl=20)

def fl10():
    c = Canvas()
    spec = [('해수면 근처', 0, '1기압', '60 mL', BLUE, 190, 250, 14, 12, 80), ('높은 산 위', 1, '0.5기압', '120 mL', RED, 240, 315, 22, 6, 45)]
    for i, (t, k, pr, vol, col, bw, bh, puff, na, L) in enumerate(spec):
        x = 40+i*780; cx = x+370
        card(c, x, 40, 740, 1120, t, col, 'white', tsize=48, th=110)
        sc = '#DCEBFB' if k == 0 else '#E8F1FA'
        c.rect(x+25, 140, 690, 560, fc=sc, ec='none', r=22)
        if k == 0:
            c.rect(x+25, 600, 690, 100, fc='#BFDDF6', ec='none', r=22)
            c.rect(x+25, 600, 690, 40, fc='#BFDDF6', ec='none')
            for q in range(5):
                c.line([(x+70+q*140, 640), (x+110+q*140, 625), (x+150+q*140, 640)], c=BLUE, lw=5, alpha=.6)
        else:
            c.poly([(x+25, 700), (x+25, 640), (x+190, 470), (x+300, 570), (x+470, 330), (x+715, 600), (x+715, 700)], fc='#B8C4D2', ec='none', alpha=.9)
            c.poly([(x+400, 400), (x+470, 330), (x+535, 395), (x+490, 380), (x+465, 410), (x+440, 385)], fc='white', ec='none')
            c.rect(x+25, 660, 690, 40, fc='#C9D3DF', ec='none', r=22)
        by = 420
        inward(c, cx, by, bw/2+puff+22, bh/2+22, na, L, GRAY)
        bag(c, cx, by, bw, bh, puff)
        c.text(cx, 745, '바깥 압력', size=34, color=GRAY, ha='center')
        c.rect(x+50, 790, 640, 120, fc='#F3F6FB', ec=col, lw=4, r=22)
        c.text(cx, 850, pr, size=64, color=col)
        c.text(cx, 950, '봉지의 부피', size=34, color=GRAY)
        c.rect(x+50, 995, 640, 130, fc=LRED if k else LBLUE, ec=col, lw=5, r=24)
        c.text(cx, 1060, vol, size=64, color=col)
    return c

def pingpong(c, cx, cy, r, dent):
    c.circ(cx, cy, r, fc='white', ec='#6B7C93', lw=5)
    if dent:
        c.poly([(cx+r*0.15, cy-r*0.95), (cx+r*0.95, cy-r*0.2), (cx+r*0.35, cy-r*0.25)], fc='#CBD3DD', ec='#6B7C93', lw=3)

def bottle(c, cx, cy, w, h, crumple):
    c.rect(cx-w*0.2, cy-h/2-24, w*0.4, 24, fc=BLUE, ec='#1A4E9E', lw=4, r=4)
    c.rect(cx-w*0.2, cy-h/2, w*0.4, 20, fc='#DCEBFB', ec='#6B7C93', lw=4)
    if crumple:
        L = []; R = []
        n = 6; top = cy-h/2+20; bot = cy+h/2
        for k in range(n+1):
            yy = top+(bot-top)*k/n; ind = (w*0.22 if k % 2 else 0)
            L.append((cx-w/2+ind, yy)); R.append((cx+w/2-ind, yy))
        pts = L+R[::-1]
        c.poly(pts, fc='#EAF2FA', ec='#6B7C93', lw=5)
    else:
        c.rect(cx-w/2, cy-h/2+20, w, h-20, fc='#EAF2FA', ec='#6B7C93', lw=5, r=26)

def snow(c, x, y, s=16):
    for k in range(3):
        a = math.radians(60*k)
        c.line([(x-math.cos(a)*s, y-math.sin(a)*s), (x+math.cos(a)*s, y+math.sin(a)*s)], c=BLUE, lw=4)

def fl11():
    c = Canvas()
    spec = [('탁구공\n뜨거운 물', RED, '높아진다', '커져서\n공이 펴진다', 1),
            ('풍선\n냉동실', BLUE, '낮아진다', '작아져서\n풍선이\n쪼그라든다', 2),
            ('페트병\n햇볕', RED, '높아진다', '커져서\n병이 팽팽해진다', 3),
            ('풍선\n따뜻한 곳→찬 곳', BLUE, '낮아진다', '작아진다', 4)]
    for i, (t, col, tv, vv, k) in enumerate(spec):
        x = 40+i*390; cx = x+182
        card(c, x, 40, 365, 1120, None, col, 'white')
        c.text(cx, 110, t, size=34, color=col)
        for j, (py, lab) in enumerate([(200, '처음'), (480, '나중')]):
            c.rect(x+22, py, 321, 230, fc='#F3F7FC', ec='none', r=20)
            c.text(x+36, py+30, lab, size=32, color=GRAY, ha='left')
            oy = py+125; after = j == 1
            if k == 1:
                if not after: pingpong(c, cx, oy, 62, True)
                else:
                    c.rect(cx-90, oy-5, 180, 105, fc='#F6B98B', ec='#6B7C93', lw=5, r=10)
                    pingpong(c, cx, oy-20, 62, False)
                    for q in (-50, 0, 50): c.line([(cx+q, oy-100), (cx+q+14, oy-85), (cx+q, oy-70)], c=RED, lw=4, alpha=.6)
            elif k == 2:
                if not after: balloon(c, cx, oy-5, 74)
                else:
                    c.rect(cx-95, oy-70, 215, 170, fc='#DCEBFB', ec=BLUE, lw=5, r=10)
                    snow(c, cx+88, oy-40, 14); snow(c, cx-68, oy+68, 14)
                    balloon(c, cx, oy-5, 46, wr=True)
            elif k == 3:
                bottle(c, cx-20, oy+10, 88, 150, not after)
                if after:
                    c.circ(cx+100, oy-65, 26, fc=YEL, ec=ORANGE, lw=5)
                    for q in range(8):
                        a = 2*math.pi*q/8
                        c.line([(cx+100+math.cos(a)*36, oy-65+math.sin(a)*36), (cx+100+math.cos(a)*52, oy-65+math.sin(a)*52)], c=ORANGE, lw=5)
            else:
                if not after:
                    balloon(c, cx-30, oy-5, 74); therm(c, cx+110, oy-80, oy+50, .85, RED, 20, False)
                else:
                    balloon(c, cx-30, oy-5, 50, wr=True); therm(c, cx+110, oy-80, oy+50, .22, BLUE, 20, False)
        c.arrow((cx, 438), (cx, 475), c=col, lw=8, hw=24, hl=22)
        c.text(x+30, 780, '온도', size=32, color=GRAY, ha='left')
        c.text(x+335, 780, tv, size=38, color=col, ha='right')
        c.line([(x+30, 830), (x+335, 830)], c='#CFD8E3', lw=3)
        c.text(x+30, 880, '부피', size=32, color=GRAY, ha='left')
        c.rect(x+22, 930, 321, 190, fc=LRED if col == RED else LBLUE, ec=col, lw=5, r=24)
        c.text(cx, 1025, vv, size=36, color=col)
    return c

def fl12():
    c = Canvas()
    spec = [('가  주사기 누르기', BLUE, '온도, 기체의 양', '압력', '압력이 커지면\n부피가 작아진다'),
            ('나  풍선 따뜻하게', RED, '압력, 기체의 양', '온도', '온도가 높아지면\n부피가 커진다'),
            ('다  물속 깊이 가져가기', TEAL, '온도, 기체의 양', '깊이(압력)', '깊이 갈수록\n부피가 작아진다')]
    for i, (t, col, same, chg, res) in enumerate(spec):
        x = 40+i*520; cx = x+240
        card(c, x, 40, 480, 1120, t, col, 'white', tsize=34, th=90)
        c.rect(x+20, 140, 440, 380, fc='#F3F7FC', ec='none', r=20)
        if i == 0:
            bot = 495; face = 360
            c.rect(cx-60, bot-300, 120, 300+12, fc='#EEF4FB', ec=STEELE, lw=6, r=10)
            c.rect(cx-59, face, 118, bot-face, fc='#DCEBFA', ec='none')
            c.rect(cx-60, face-24, 120, 24, fc=STEEL, ec=STEELE, lw=5, r=4)
            c.line([(cx, face-24), (cx, face-50)], c=STEELE, lw=9)
            c.rect(cx-78, face-64, 156, 16, fc=STEEL, ec=STEELE, lw=4, r=4)
            for q in range(2):
                c.rect(cx-62, face-64-(q+1)*40, 124, 36, fc='#7F8CA0', ec=STEELE, lw=4, r=6)
                c.text(cx, face-64-(q+1)*40+18, '추', size=29, color='white')
            c.rect(cx-90, face-160, 180, 114, fc='none', ec=ORANGE, lw=6, r=12, ls='--')
            for k in range(5):
                c.circ(cx-35+(k*29)%72, face+22+((k*37)%60), 9, fc='#7DB4EE', ec=BLUE, lw=3)
        elif i == 1:
            c.rect(cx-130, 400, 260, 100, fc='#F6B98B', ec='#6B7C93', lw=5, r=12)
            c.poly([(cx-30, 250), (cx+30, 250), (cx+30, 320), (cx+90, 460), (cx-90, 460), (cx-30, 320)], fc='#EAF2FA', ec=STEELE, lw=5)
            c.rect(cx-34, 232, 68, 20, fc=STEEL, ec=STEELE, lw=4, r=4)
            balloon(c, cx, 190, 52, knot=False)
            flame(c, cx, 560, 1.0) if False else None
            c.rect(cx-150, 385, 300, 130, fc='none', ec=ORANGE, lw=6, r=14, ls='--')
            for q in (-70, 0, 70): c.line([(cx+q, 395), (cx+q+14, 410), (cx+q, 425)], c=RED, lw=4, alpha=.7) if False else None
        else:
            c.rect(cx-190, 160, 380, 340, fc='#CFE5FA', ec=BLUE, lw=5, r=14)
            balloon(c, cx, 410, 42, knot=False)
            c.arrow((cx-150, 175), (cx-150, 480), c=BLUE, lw=6, hw=18, hl=20)
            c.rect(cx-185, 165, 370, 335, fc='none', ec=ORANGE, lw=6, r=14, ls='--')
        yy = 545
        for lab, val, fc, ec in [('같게 하는 것', same, '#F3F6FB', GRAY), ('바꾸는 것', chg, LORANGE, ORANGE), ('변하는 것', '부피', LPURPLE, PURPLE)]:
            c.text(x+30, yy, lab, size=32, color=GRAY, ha='left')
            c.rect(x+22, yy+30, 436, 78, fc=fc, ec=ec, lw=5, r=22)
            c.text(cx, yy+69, val, size=38, color=ec)
            yy += 140
        c.rect(x+22, 975, 436, 150, fc=LGREEN, ec=GREEN, lw=5, r=24)
        c.text(cx, 1050, res, size=36, color=GREEN)
    return c

def planet(c, x, y, r, fc, ec, ring=None, spot=False):
    if ring:
        c.ell(x, y, r*(2.7 if ring == '#BFA24A' else 2.35), r*0.75, fc='none', ec=ring, lw=max(3, r/7), ang=-12, z=c.z+1)
    c.circ(x, y, r, fc=fc, ec=ec, lw=max(2, min(4, r/6)))
    if spot: c.circ(x+r*0.3, y+r*0.25, r*0.2, fc='#C8553D', ec='none')

PL = [('수성', .4, '#B5B5B5', '#7A7A7A'), ('금성', .9, '#F2D49B', '#C8A04A'), ('지구', 1, '#4C8DD6', BLUE), ('화성', .5, '#E0795A', '#9C3F25'),
      ('목성', 11, '#E8C08C', '#B08550'), ('토성', 9, '#F0DDA0', '#BFA24A'), ('천왕성', 4, '#8ADBE0', TEAL), ('해왕성', 4, '#5B8FE0', BLUE)]

def sun01():
    c = Canvas()
    c.rect(40, 40, 1520, 1120, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    cx, cy = 800, 600
    rad = [90, 140, 190, 240, 350, 410, 470, 530]
    ang = [200, 40, 300, 150, 235, 10, 120, 330]
    for r in rad: c.circ(cx, cy, r, fc='none', ec='#9AA8BC', lw=3)
    # asteroid belt
    rng = random.Random(7)
    for k in range(120):
        a = rng.uniform(0, 6.283); rr = 295+rng.uniform(-14, 14)
        c.circ(cx+math.cos(a)*rr, cy+math.sin(a)*rr, rng.uniform(2.5, 5), fc='#8A7B6B', ec='none')
    # comet
    comet = (1090, 330)
    d = math.hypot(comet[0]-cx, comet[1]-cy); ux, uy = (comet[0]-cx)/d, (comet[1]-cy)/d
    nx, ny = -uy, ux
    c.poly([(comet[0]+nx*14, comet[1]+ny*14), (comet[0]-nx*14, comet[1]-ny*14), (comet[0]+ux*190, comet[1]+uy*190)], fc='#BFD8F2', ec='none', alpha=.95)
    c.circ(comet[0], comet[1], 16, fc='white', ec='#6B7C93', lw=4)
    # sun
    for k in range(16):
        a = 2*math.pi*k/16
        c.line([(cx+math.cos(a)*60, cy+math.sin(a)*60), (cx+math.cos(a)*76, cy+math.sin(a)*76)], c=ORANGE, lw=7)
    c.circ(cx, cy, 52, fc=YEL, ec=ORANGE, lw=6)
    pr = [10, 14, 16, 12, 30, 26, 20, 20]
    pos = []
    for k, (n, s, fc, ec) in enumerate(PL):
        a = math.radians(ang[k]); px, py = cx+math.cos(a)*rad[k], cy+math.sin(a)*rad[k]; pos.append((px, py))
        planet(c, px, py, pr[k], fc, ec, ring='#BFA24A' if n == '토성' else None, spot=(n == '목성'))
    ex, ey = pos[2]
    c.circ(ex+34, ey-24, 7, fc='#D4D8DE', ec='#8A94A2', lw=3)
    c.circ(ex, ey, 31, fc='none', ec='#8A94A2', lw=2, ls='--') if False else None
    # labels
    def lab(txt, tx, ty, px, py, ha, col, sub=None):
        w = 40+len(txt)*40
        bx = tx if ha == 'left' else tx-w
        c.rect(bx, ty-32, w, 64, fc='white', ec=col, lw=4, r=18, z=50)
        c.text(bx+w/2, ty, txt, size=36, color=col)
        sx = bx+w if ha == 'left' else bx
        c.line([(sx, ty), (px, py)], c=col, lw=4, z=45)
        c.circ(px, py, 7, fc=col, ec='white', lw=2, z=46)
    lab('태양', 70, 600, cx-52, cy, 'left', ORANGE)
    lab('혜성', 1340, 200, comet[0]+8, comet[1]-6, 'left', BLUE)
    lab('달(위성)', 70, 880, ex+34, ey-24, 'left', GRAY)
    lab('소행성대', 70, 280, cx+math.cos(math.radians(235))*295, cy+math.sin(math.radians(235))*295, 'left', '#8A5A2B')
    lab('행성', 1340, 900, pos[7][0], pos[7][1], 'left', GREEN)
    return c

def fig_sun02():
    c = Canvas()
    c.rect(40, 40, 1520, 1120, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    s = 16.0; gap = 62; x = 110; ys = 500
    c.arrow((130, 130), (1470, 130), c=ORANGE, lw=7, hw=22, hl=26)
    c.text(130, 190, '태양에서 가까운 순서', size=38, color=ORANGE, ha='left')
    for k, (n, R, fc, ec) in enumerate(PL):
        r = R*s; px = x+r; x += 2*r+gap
        planet(c, px, ys, r, fc, ec, spot=(n == '목성'))
        yl = 740+(k % 2)*150
        c.line([(px, ys+r+14), (px, yl-50)], c='#9AA8BC', lw=3, ls='--')
        c.rect(px-70, yl-48, 140, 160, fc='white', ec=ec if k != 7 else BLUE, lw=4, r=18) if False else None
        c.badge(px, yl-20, k+1, ec if ec not in ('#7A7A7A',) else GRAY, 24)
        c.text(px, yl+44, n, size=36, color=INK)
        c.text(px, yl+92, f'{R:g}', size=34, color=RED)
    c.text(70, 1115, '숫자는 반지름 (지구 = 1)', size=34, color=GRAY, ha='left')
    return c

def fig_sun03():
    c = Canvas()
    S = 8.0
    for i, (t, col, names) in enumerate([('지구형 행성', ORANGE, [0, 1, 2, 3]), ('목성형 행성', BLUE, [4, 5, 6, 7])]):
        x = 40+i*780
        card(c, x, 40, 740, 1120, t, col, 'white', tsize=48, th=110)
        c.rect(x+25, 140, 690, 400, fc='#EEF3FA', ec='none', r=22)
        if i == 0:
            c.circ(x+150, 330, 11*S, fc='none', ec='#9AA8BC', lw=4)
            c.text(x+150, 330, '목성\n크기', size=32, color='#7A8BA3')
            for q, k in enumerate(names):
                n, R, fc, ec = PL[k]; nx = x+330+q*105
                planet(c, nx, 330, R*S, fc, ec)
                c.text(nx, 470, n, size=34, color=INK)
        else:
            gap = 64; tot = sum(PL[k][1]*S*2 for k in names)+3*gap
            px = x+370-tot/2
            for k in names:
                n, R, fc, ec = PL[k]; r = R*S
                cxp = px+r
                planet(c, cxp, 330, r, fc, ec, ring='#BFA24A' if n == '토성' else ec, spot=(n == '목성'))
                c.text(cxp, 490 if n != '토성' else 490, n, size=34, color=INK)
                px += 2*r+gap
        c.text(x+370, 515, '두 그림은 같은 비율로 그렸다', size=32, color=GRAY) if False else None
        rows = [('크기', '작다' if i == 0 else '크다'), ('표면 상태', '단단한 암석 표면' if i == 0 else '기체가 두껍게 둘러싼다'),
                ('고리', '없다' if i == 0 else '있다'), ('위성 수', '적다' if i == 0 else '많다')]
        yy = 620
        for lab, v in rows:
            c.text(x+40, yy, lab, size=32, color=GRAY, ha='left')
            c.text(x+700, yy, v, size=38, color=col, ha='right')
            c.line([(x+40, yy+48), (x+700, yy+48)], c='#CFD8E3', lw=3)
            yy += 130
        c.text(x+370, 1135, '', size=32)
    return c

def sun_disc(c, cx, cy, r, rng, grains=True):
    c.circ(cx, cy, r, fc='#F9B93A', ec=ORANGE, lw=6)
    if grains:
        for k in range(140):
            a = rng.uniform(0, 6.283); rr = r*math.sqrt(rng.uniform(0, 0.88))
            c.circ(cx+math.cos(a)*rr, cy+math.sin(a)*rr, rng.uniform(7, 11), fc='#FBD36E' if k % 2 else '#F2A32A', ec='none', alpha=.55)

def spot(c, x, y, r):
    c.circ(x, y, r*1.6, fc='#B8741C', ec='none', alpha=.8)
    c.circ(x, y, r, fc='#3A2A1E', ec='none')

def fig_sun04():
    c = Canvas()
    xs = [300, 800, 1300]; cy = 430; R = 205
    for k, x in enumerate(xs):
        rng = random.Random(11)
        sun_disc(c, x, cy, R, rng)
        dx = [-110, 10, 130][k]
        spot(c, x+dx, cy-30+k*8, 26); spot(c, x+dx+55, cy+25+k*5, 14)
        c.text(x, 130, ['1일째', '3일째', '5일째'][k], size=40, color=GRAY)
        if k < 2: c.arrow((x+R+25, cy), (xs[k+1]-R-25, cy), c=GRAY, lw=7, hw=22, hl=22)
    # badges in disc 1
    c.badge(xs[0]-R+20, cy+R-40, 1, BLUE, 26)
    c.line([(xs[0]-R+40, cy+R-52), (xs[0]-R+75, cy+R-110)], c=BLUE, lw=4)
    c.badge(xs[0]-60, cy-130, 2, RED, 26)
    c.line([(xs[0]-72, cy-105), (xs[0]-100, cy-58)], c=RED, lw=4)
    c.circ(xs[0]+110, cy+10, 56, fc='none', ec='white', lw=6)
    c.badge(xs[0]+110, cy-100, 3, PURPLE, 26)
    c.line([(xs[0]+110, cy-74), (xs[0]+110, cy-46)], c=PURPLE, lw=4)
    cards = [('1', BLUE, '광구', '밝게 빛나는 표면', '약 6000 °C'), ('2', RED, '흑점', '주변보다 온도가 낮아 어둡다', '약 4000 °C'), ('3', PURPLE, '쌀알무늬', '광구 아래의 대류로 생긴다', '쌀알 모양')]
    for k, (n, col, t, d, v) in enumerate(cards):
        x = 40+k*520
        c.rect(x, 740, 480, 400, fc='white', ec=col, lw=5, r=26)
        c.badge(x+55, 810, n, col, 28)
        c.text(x+105, 810, t, size=48, color=col, ha='left')
        c.line([(x+30, 870), (x+450, 870)], c='#E3E9F1', lw=3)
        c.text(x+240, 960, d if k != 1 else '주변보다 온도가 낮아', size=34, color=INK)
        if k == 1: c.text(x+240, 1010, '어둡게 보인다', size=34, color=INK)
        c.rect(x+90, 1040, 300, 78, fc=LRED if k != 2 else LPURPLE, ec=col, lw=4, r=22) if False else None
        if k != 1: c.text(x+240, 1050, v if k == 0 else '대류 때문에', size=40 if k == 0 else 34, color=col)
        else: c.text(x+240, 1075, v, size=40, color=col)
    return c

FIGS = {'FG-FL-10': fl10, 'FG-FL-11': fl11, 'FG-FL-12': fl12, 'FG-SUN-01': sun01, 'FG-SUN-02': fig_sun02, 'FG-SUN-03': fig_sun03, 'FG-SUN-04': fig_sun04}
