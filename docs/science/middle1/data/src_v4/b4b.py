# -*- coding: utf-8 -*-
from b4a import *

def arcpts(cx, cy, r, a0, a1, n=40):
    return [(cx+r*math.cos(math.radians(a0+(a1-a0)*k/n)), cy+r*math.sin(math.radians(a0+(a1-a0)*k/n))) for k in range(n+1)]

def star6(c, x, y, r, fc='white', ec=ORANGE):
    pts = []
    for k in range(16):
        rr = r if k % 2 == 0 else r*0.42
        a = math.radians(-90+22.5*k); pts.append((x+rr*math.cos(a), y+rr*math.sin(a)))
    c.poly(pts, fc=fc, ec=ec, lw=3)

def sun05():
    c = Canvas()
    c.rect(40, 40, 940, 1120, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    cx, cy = 510, 600
    for k, r in enumerate(range(450, 290, -16)):
        c.circ(cx, cy, r, fc='#F6D58A', ec='none', alpha=.16)
    c.circ(cx, cy, 292, fc='#E5574B', ec='none')
    c.circ(cx, cy, 268, fc='#F9B93A', ec=ORANGE, lw=5)
    rng = random.Random(5)
    for k in range(90):
        a = rng.uniform(0, 6.283); rr = 262*math.sqrt(rng.uniform(0, .85))
        c.circ(cx+math.cos(a)*rr, cy+math.sin(a)*rr, rng.uniform(7, 11), fc='#FBD36E' if k % 2 else '#F2A32A', ec='none', alpha=.5)
    # prominences
    for a0, a1, h in [(-64, -46, 105), (-86, -76, 60), (-30, -22, 50)]:
        pts = []
        for k in range(31):
            t = math.pi*k/30; a = math.radians(a0+(a1-a0)*k/30); rr = 285+h*math.sin(t)
            pts.append((cx+rr*math.cos(a), cy+rr*math.sin(a)))
        c.line(pts, c='#D8453B', lw=16, z=c.z+3)
    # flare + spots
    fa = math.radians(-12); fx, fy = cx+170*math.cos(fa), cy+170*math.sin(fa)
    spot(c, fx-45, fy+36, 22); spot(c, fx-90, fy+60, 12)
    star6(c, fx, fy-4, 46)
    feats = {}
    cards = [('홍염', RED, ['솟아오르는', '불꽃 모양의 가스'], (cx+385*math.cos(math.radians(-55)), cy+385*math.sin(math.radians(-55)))),
             ('플레어', PURPLE, ['흑점 부근의', '폭발적인 현상'], (fx+22, fy-10)),
             ('코로나', ORANGE, ['가장 바깥 대기', '개기일식 때 볼 수 있다'], (cx+395*math.cos(math.radians(12)), cy+395*math.sin(math.radians(12)))),
             ('채층', '#C23B30', ['광구 바로 위의', '붉고 얇은 대기층'], (cx+281*math.cos(math.radians(35)), cy+281*math.sin(math.radians(35)))),
             ('광구', BLUE, ['밝게 빛나는', '태양의 둥근 표면'], (cx+130*math.cos(math.radians(70)), cy+130*math.sin(math.radians(70))))]
    for k, (t, col, ls, pt) in enumerate(cards):
        y = 55+k*214
        c.rect(1010, y, 550, 190, fc='white', ec=col, lw=5, r=26)
        c.text(1040, y+48, t, size=42, color=col, ha='left')
        c.text(1040, y+108, ls[0], size=34, color=INK, ha='left')
        c.text(1040, y+152, ls[1], size=34, color=INK, ha='left')
        c.line([(1010, y+95), pt], c=col, lw=4, z=60)
        c.circ(pt[0], pt[1], 9, fc=col, ec='white', lw=3, z=61)
    return c

def satellite(c, x, y, s=1.0, bad=False):
    c.rect(x-70*s, y-14*s, 50*s, 28*s, fc='#7DB4EE', ec=BLUE, lw=4)
    c.rect(x+20*s, y-14*s, 50*s, 28*s, fc='#7DB4EE', ec=BLUE, lw=4)
    c.rect(x-20*s, y-22*s, 40*s, 44*s, fc='#D4D8DE', ec=GRAY, lw=4, r=6)
    c.line([(x, y-22*s), (x, y-40*s)], c=GRAY, lw=4); c.circ(x, y-42*s, 5*s, fc=RED, ec='none')
    if bad: xmark(c, x, y, 40*s, RED, 10)

def aurora(c, cx, cy, r, side=-1):
    for k, col in enumerate([GREEN, '#3BB58A', PURPLE]):
        rr = r+14+k*16
        pts = arcpts(cx, cy, rr, -90-48, -90+48) if side < 0 else arcpts(cx, cy, rr, 90-48, 90+48)
        c.line(pts, c=col, lw=12, alpha=.85)

def sun06():
    c = Canvas()
    c.rect(40, 40, 1520, 600, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    sun(c, 190, 340, 100, 14)
    rng = random.Random(3)
    for yy in (230, 340, 450):
        c.arrow((330, yy), (880, yy), c=ORANGE, lw=7, hw=20, hl=24)
    for k in range(34):
        c.circ(rng.uniform(350, 860), rng.uniform(205, 475), 7, fc=RED, ec='none', alpha=.85)
    c.text(610, 150, '태양에서 날아오는 입자', size=38, color=ORANGE)
    c.text(190, 520, '태양', size=38, color=ORANGE)
    ex, ey = 1090, 345
    earth(c, ex, ey, 130)
    aurora(c, ex, ey, 130, -1); aurora(c, ex, ey, 130, 1)
    c.text(ex, 590, '지구', size=38, color=BLUE)
    satellite(c, 1370, 190, 1.0)
    c.text(1370, 270, '인공위성', size=34, color=GRAY)
    c.text(ex, 100, '극지방의 오로라', size=36, color=GREEN)
    cards = [('극지방의 하늘', ['오로라가', '자주 나타난다'], GREEN), ('지구의 통신', ['전파가 방해받아', '통신 장애'], BLUE), ('인공위성', ['고장이 나거나', '오작동할 수 있다'], PURPLE), ('송전 시설', ['전기가 끊기는', '문제가 생길 수 있다'], ORANGE)]
    for i, (t, ls, col) in enumerate(cards):
        x = 40+i*390; cx = x+182
        card(c, x, 680, 365, 480, None, col, 'white')
        c.text(cx, 735, t, size=38, color=col)
        c.rect(x+22, 785, 321, 210, fc='#F3F7FC', ec='none', r=20)
        iy = 890
        if i == 0:
            c.rect(cx-120, iy-85, 240, 170, fc='#1F3556', ec='none', r=14)
            for k, (dx, col2) in enumerate([(-60, '#5BD68A'), (0, '#8EE6B0'), (60, '#6BC7E8')]):
                pts = [(cx+dx+12*math.sin(t_/3+k), iy-70+t_*10) for t_ in range(0, 12)]
                c.line(pts, c=col2, lw=14, alpha=.75)
            c.poly([(cx-120, iy+85), (cx-50, iy+10), (cx+10, iy+85)], fc='#34506F', ec='none')
            c.poly([(cx-20, iy+85), (cx+60, iy+25), (cx+120, iy+85)], fc='#2A4260', ec='none')
        elif i == 1:
            c.poly([(cx-45, iy+85), (cx, iy-35), (cx+45, iy+85)], fc='none', ec=GRAY, lw=6)
            c.line([(cx-25, iy+35), (cx+25, iy+35)], c=GRAY, lw=5)
            c.circ(cx, iy-45, 9, fc=GRAY, ec='none')
            for k, rr in enumerate((38, 62, 86)):
                c.line(arcpts(cx, iy-45, rr, -135, -45), c=BLUE, lw=6, alpha=.8)
            xmark(c, cx+50, iy-75, 24, RED, 10)
        elif i == 2:
            satellite(c, cx, iy+10, 1.4, True)
        else:
            for sx in (-1, 1):
                c.line([(cx+sx*8, iy-80), (cx+sx*50, iy+85)], c=GRAY, lw=7)
            for yy, w in [(iy-55, 36), (iy-10, 58)]:
                c.line([(cx-w-30, yy), (cx+w+30, yy)], c=GRAY, lw=6)
            c.line([(cx-12, iy-50), (cx+32, iy-5), (cx-30, iy-3), (cx+36, iy+60)], c=GRAY, lw=4)
            c.line([(cx-100, iy-55), (cx-170, iy-35)], c=GRAY, lw=3) if False else None
            c.poly([(cx+18, iy-85), (cx-14, iy-10), (cx+4, iy-10), (cx-12, iy+55), (cx+34, iy-28), (cx+14, iy-28)], fc=YEL, ec=ORANGE, lw=3, z=c.z+9)
        c.text(cx, 1065, ls[0], size=34, color=INK)
        c.text(cx, 1110, ls[1], size=34, color=INK)
    return c

def lens(c, x, y, h, w, fc=LBLUE, ec=BLUE):
    c.ell(x, y, w, h, fc=fc, ec=ec, lw=5)

def moon_cr(c, x, y, r):
    c.circ(x, y, r, fc='#D4D8DE', ec='#8A94A2', lw=3)
    for dx, dy, rr in [(-.3, -.2, .18), (.3, .15, .22), (-.1, .45, .12)]:
        c.circ(x+dx*r, y+dy*r, rr*r, fc='#B3BAC4', ec='none')

def sun07():
    c = Canvas()
    c.rect(40, 40, 1520, 470, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    ty = 290
    c.poly([(330, ty-90), (1180, ty-90), (1180, ty+90), (330, ty+90)], fc='#E2E8F0', ec=GRAY, lw=5)
    c.rect(1180, ty-42, 110, 84, fc='#CBD3DF', ec=GRAY, lw=5, r=6)
    lens(c, 330, ty, 180, 38)
    lens(c, 1010, ty, 80, 24, '#FFF4CC', ORANGE)
    F = (860, ty)
    for dy in (-70, 0, 70):
        c.arrow((100, ty+dy), (322, ty+dy), c=ORANGE, lw=5, hw=14, hl=16)
    for sg in (-1, 1):
        c.line([(336, ty+sg*70), F, (1010, ty-sg*20)], c=ORANGE, lw=5)
        c.line([(1010, ty-sg*20), (1360, ty-sg*20)], c=ORANGE, lw=5, alpha=.7)
    c.circ(F[0], F[1], 9, fc=RED, ec='white', lw=2)
    c.ell(1390, ty, 90, 56, fc='white', ec=GRAY, lw=5)
    c.circ(1390, ty, 17, fc=BLUE, ec='none')
    c.arrow((330, 430), (855, 430), c=RED, lw=6, hw=18, hl=20)
    c.arrow((855, 430), (330, 430), c=RED, lw=6, hw=18, hl=20)
    c.text(595, 478, '대물렌즈의 초점 거리: 600 mm', size=36, color=RED)
    c.rect(256, 74, 150, 56, fc='white', ec=BLUE, lw=4, r=18, z=50); c.text(331, 102, '대물렌즈', size=34, color=BLUE)
    c.line([(331, 130), (331, ty-92)], c=BLUE, lw=4)
    c.rect(930, 74, 160, 56, fc='white', ec=ORANGE, lw=4, r=18, z=50); c.text(1010, 102, '접안렌즈', size=34, color=ORANGE)
    c.line([(1010, 130), (1010, ty-44)], c=ORANGE, lw=4)
    c.rect(800, 74, 0, 0)
    c.text(860, 342, '초점', size=34, color=RED)
    for i, (f, m, col) in enumerate([(20, 30, BLUE), (10, 60, RED), (25, 24, GREEN)]):
        x = 40+i*520; cx = x+240
        card(c, x, 550, 480, 610, f'접안렌즈 {f} mm', col, 'white', tsize=42, th=100)
        c.circ(cx, 790, 150, fc='#1F3556', ec=GRAY, lw=6)
        moon_cr(c, cx, 790, 2.2*m)
        # clip look: ring cover
        c.text(x+30, 985, '배율', size=34, color=GRAY, ha='left')
        c.text(x+450, 985, f'{m}배', size=62, color=col, ha='right')
        c.line([(x+30, 1030), (x+450, 1030)], c='#CFD8E3', lw=3)
        c.rect(x+40, 1060, 400, 80, fc=LYEL, ec=col, lw=4, r=22)
        c.text(cx, 1100, f'600 ÷ {f} = {m}', size=40, color=INK)
    return c

def sun08():
    c = Canvas()
    for i, (t, col, meth, caut) in enumerate([('태양 관측', ORANGE, ['투영판 또는', '태양 전용 필터'], ['맨눈이나 망원경으로', '직접 보지 않는다']),
                                             ('달 관측', BLUE, ['쌍안경이나', '망원경'], ['낮은 배율부터', '시작한다']),
                                             ('별자리 관측', PURPLE, ['맨눈과', '별자리 지도'], ['밝은 불빛이 없는', '곳을 고른다'])]):
        x = 40+i*520; cx = x+240
        card(c, x, 40, 480, 1120, t, col, 'white', tsize=42, th=100)
        c.rect(x+20, 140, 440, 490, fc='#EEF3FA' if i < 2 else '#1F3556', ec='none', r=20)
        if i == 0:
            sun(c, cx+120, 230, 40, 12)
            c.poly([(cx-120, 390), (cx-90, 355), (cx+20, 300), (cx+50, 335), (cx-60, 400)], fc='#CBD3DF', ec=GRAY, lw=5)
            c.line([(cx-100, 360), (cx-100, 470)], c=GRAY, lw=7)
            c.rect(cx-170, 470, 340, 120, fc='white', ec=GRAY, lw=5, r=10)
            c.circ(cx, 530, 45, fc='#F9B93A', ec=ORANGE, lw=4)
            spot(c, cx-10, 520, 9)
            c.arrow((cx+60, 335), (cx+20, 445), c=ORANGE, lw=4, hw=14, hl=16, ls='--') if False else None
        elif i == 1:
            moon_cr(c, cx+110, 240, 58)
            c.rect(cx-90, 440, 70, 130, fc='#7F8CA0', ec=STEELE, lw=5, r=14)
            c.rect(cx+20, 440, 70, 130, fc='#7F8CA0', ec=STEELE, lw=5, r=14)
            c.rect(cx-30, 480, 60, 36, fc=STEEL, ec=STEELE, lw=5)
            c.rect(cx-82, 400, 54, 44, fc=GRAY, ec=STEELE, lw=4, r=8)
            c.rect(cx+28, 400, 54, 44, fc=GRAY, ec=STEELE, lw=4, r=8)
            c.line([(cx-55, 396), (cx+60, 310)], c=ORANGE, lw=4, ls='--') if False else None
            c.arrow((cx+10, 380), (cx+85, 310), c=ORANGE, lw=5, hw=16, hl=18, ls='--')
        else:
            rng = random.Random(8)
            for k in range(46): c.circ(rng.uniform(x+40, x+440), rng.uniform(160, 400), rng.choice([2.5, 3.5, 4.5]), fc='white', ec='none', alpha=.8)
            pts = [(cx-70, 190), (cx-60, 250), (cx-30, 280), (cx, 285), (cx+30, 280), (cx+60, 250), (cx+75, 195)]
            c.line([pts[0], pts[2], pts[3], pts[4], pts[6]], c='#9DB4D8', lw=3)
            c.line([pts[1], pts[2]], c='#9DB4D8', lw=3); c.line([pts[4], pts[5]], c='#9DB4D8', lw=3)
            for p in pts: c.circ(p[0], p[1], 8, fc=YEL, ec='none')
            c.rect(cx-130, 410, 260, 190, fc='white', ec=PURPLE, lw=5, r=14)
            for k in range(14): c.circ(cx-100+(k*53) % 200, 440+(k*37) % 130, 4, fc=PURPLE, ec='none')
            c.line([(cx-60, 450), (cx-15, 520), (cx+40, 500), (cx+80, 560)], c=PURPLE, lw=3)
        c.text(cx, 690, '알맞은 방법', size=34, color=GRAY)
        c.rect(x+30, 725, 420, 140, fc=LGRAY, ec=col, lw=5, r=22)
        c.text(cx, 775, meth[0], size=36, color=INK); c.text(cx, 818, meth[1], size=36, color=INK)
        c.text(cx, 915, '주의할 점', size=34, color=RED)
        c.rect(x+30, 950, 420, 170, fc=LRED, ec=RED, lw=5, r=22)
        c.text(cx, 1005, caut[0], size=36, color=RED); c.text(cx, 1058, caut[1], size=36, color=RED)
    return c

def sun09():
    c = Canvas()
    c.rect(40, 40, 920, 1120, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    ex, ey, R = 400, 640, 240
    sun(c, 880, ey, 62, 12)
    for yy in (ey-120, ey, ey+120): c.arrow((800, yy), (675, yy), c=ORANGE, lw=6, hw=18, hl=20)
    c.circ(ex, ey, R, fc='#CFE5FA', ec=BLUE, lw=6)
    c.poly(arcpts(ex, ey, R-3, 90, 270, 60), fc='#1F3556', ec='none', alpha=.28)
    for rr in (80, 160): c.circ(ex, ey, rr, fc='none', ec='#7DB4EE', lw=2)
    c.circ(ex, ey, 9, fc=RED, ec='none')
    c.arrow(arcpts(ex, ey, R+55, 62, -62, 40)[-2], arcpts(ex, ey, R+55, 62, -62, 40)[-1], c=GREEN, lw=10, hw=26, hl=28)
    c.line(arcpts(ex, ey, R+55, 62, -62, 40)[:-1], c=GREEN, lw=10)
    c.text(ex+30, ey-R-110, '지구의 자전 방향', size=36, color=GREEN) if False else None
    c.text(ex, 150, '북극 위에서 본 지구', size=38, color=GRAY)
    c.text(ex, 205, '자전 방향: 서 → 동', size=36, color=GREEN)
    obs = [(90, '오전 6시', BLUE), (0, '낮 12시', RED), (-90, '오후 6시', PURPLE)]
    for a, t, col in obs:
        px, py = ex+R*math.cos(math.radians(a)), ey+R*math.sin(math.radians(a))
        tx, ty_ = -math.sin(math.radians(a)), math.cos(math.radians(a))
        c.line([(px-tx*70, py-ty_*70), (px+tx*70, py+ty_*70)], c=col, lw=6, z=c.z+4)
        c.circ(px, py, 15, fc=col, ec='white', lw=3, z=c.z+6)
        lx, ly = ex+(R-100)*math.cos(math.radians(a)), ey+(R-100)*math.sin(math.radians(a))
        c.rect(lx-85, ly-30, 170, 60, fc='white', ec=col, lw=4, r=18, z=c.z+8)
        c.text(lx, ly, t, size=34, color=col)
    c.text(ex, ey+36, '북극', size=32, color=RED) if False else None
    c.text(880, ey+135, '태양', size=36, color=ORANGE)
    c.text(ex, 1100, '시계 반대 방향으로 돈다', size=34, color=GRAY) if False else None
    cards = [('오전 6시 · 0°', BLUE, '동쪽 지평선 근처', 'e'), ('낮 12시 · 90°', RED, '남쪽 하늘 높은 곳', 's'), ('오후 6시 · 180°', PURPLE, '서쪽 지평선 근처', 'w')]
    for k, (t, col, d, pos) in enumerate(cards):
        y = 40+k*370; x = 990
        c.rect(x, y, 570, 350, fc='white', ec=col, lw=5, r=26)
        c.text(x+30, y+45, t, size=38, color=col, ha='left')
        sx, sy, sw, sh = x+25, y+85, 520, 165
        c.rect(sx, sy, sw, sh, fc='#CFE5FA', ec='none', r=14)
        c.rect(sx, sy+sh-34, sw, 34, fc='#8AA080', ec='none')
        c.rect(sx, sy+sh-34, sw, 34, fc='#8AA080', ec='none', r=14)
        hz = sy+sh-34; c.line([(sx+sw/2+185*math.cos(math.pi*k/40), hz-82*math.sin(math.pi*k/40)) for k in range(41)], c='#9AA8BC', lw=3, ls='--')
        px = {'e': sx+75, 's': sx+sw/2, 'w': sx+sw-75}[pos]; py = {'e': sy+sh-34, 's': sy+sh-34-82, 'w': sy+sh-34}[pos]
        if pos == 's':
            c.circ(px, py, 24, fc=YEL, ec=ORANGE, lw=5, z=c.z+1)
            for q in range(8):
                a = 2*math.pi*q/8; c.line([(px+math.cos(a)*32, py+math.sin(a)*32), (px+math.cos(a)*46, py+math.sin(a)*46)], c=ORANGE, lw=5)
        if pos != 's':
            c.circ(px, py, 24, fc=YEL, ec=ORANGE, lw=5, z=c.z+1)
            c.rect(px-50, py, 100, 40, fc='#8AA080', ec='none', z=c.z+3)
        for lx, tt in [(sx+55, '동'), (sx+sw/2, '남'), (sx+sw-55, '서')]:
            c.text(lx, sy+sh+30, tt, size=32, color=GRAY)
        c.text(x+285, y+323, d, size=34, color=INK)
    return c

def conste(c, bx, by, name, kind, w=260, h=140):
    c.rect(bx-w/2, by-h/2, w, h, fc='#1F3556', ec='#9DB4D8', lw=3, r=16)
    S = {'leo': ([(-60, 12), (-62, -16), (-42, -36), (-16, -34), (-8, -10), (50, -26), (78, 6)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 4), (4, 0)]),
         'sco': ([(-78, -22), (-58, -36), (-38, -20), (-28, 0), (-14, 18), (6, 28), (32, 22), (46, 4), (40, -14), (-96, -6), (-80, -48)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (7, 8), (0, 9), (1, 10)]),
         'peg': ([(-45, -28), (25, -32), (35, 12), (-35, 18), (-85, -42), (80, 34)], [(0, 1), (1, 2), (2, 3), (3, 0), (0, 4), (2, 5)]),
         'ori': ([(-38, -36), (38, -36), (-13, 0), (0, 0), (13, 0), (-30, 36), (38, 36), (0, -50)], [(0, 2), (1, 4), (2, 3), (3, 4), (2, 5), (4, 6), (0, 7), (7, 1)])}[kind]
    pts, ed = S; oy = by-18
    for a, b in ed: c.line([(bx+pts[a][0], oy+pts[a][1]*0.9), (bx+pts[b][0], oy+pts[b][1]*0.9)], c='#9DB4D8', lw=3)
    for p in pts: c.circ(bx+p[0], oy+p[1]*0.9, 7, fc=YEL, ec='none')
    c.text(bx, by+h/2-24, name, size=34, color='white')

def sun10():
    c = Canvas()
    cx, cy, R = 800, 610, 280
    c.circ(cx, cy, R, fc='none', ec='#9AA8BC', lw=4)
    sun(c, cx, cy, 56, 14)
    c.text(cx, cy+125, '태양', size=36, color=ORANGE)
    seasons = [('봄', 180, '사자자리', 'leo', GREEN), ('여름', 90, '전갈자리', 'sco', RED), ('가을', 0, '페가수스자리', 'peg', ORANGE), ('겨울', -90, '오리온자리', 'ori', BLUE)]
    boxes = {180: (215, cy), 90: (cx, 1075), 0: (1385, cy), -90: (cx, 120)}
    for t, a, nm, kd, col in seasons:
        ex, ey = cx+R*math.cos(math.radians(a)), cy+R*math.sin(math.radians(a))
        bx, by = boxes[a]
        ux, uy = math.cos(math.radians(a)), math.sin(math.radians(a))
        earth(c, ex, ey, 46)
        conste(c, bx, by, nm, kd)
        h = 75 if a in (180, 0) else 75
        sx0, sy0 = ex+ux*58, ey+uy*58
        ex2 = bx-ux*(130 if a in (180, 0) else 75*1.0) if False else None
        if a == 180: tx, ty = bx+130+8, by
        elif a == 0: tx, ty = bx-130-8, by
        elif a == 90: tx, ty = bx, by-70-8
        else: tx, ty = bx, by+70+8
        c.arrow((sx0, sy0), (tx, ty), c=col, lw=6, hw=18, hl=20)
        lx, ly = {180: (ex, ey-90), 90: (ex+95, ey), 0: (ex, ey-90), -90: (ex+95, ey)}[a]
        c.rect(lx-45 if t != '여름' and t != '겨울' else lx-30, ly-28, 90 if t not in ('여름', '겨울') else 90, 56, fc='white', ec=col, lw=4, r=18, z=50)
        c.text(lx+(0 if t in ('봄', '가을') else 15), ly, t, size=36, color=col)
    ap = arcpts(cx, cy, R+70, 150, 118, 20)
    c.line(ap[:-1], c=GRAY, lw=7)
    c.arrow(ap[-2], ap[-1], c=GRAY, lw=7, hw=22, hl=24)
    c.text(150, 880, '지구의 공전 방향', size=34, color=GRAY, ha='left')
    c.text(60, 60, '한밤중 남쪽 하늘에\n보이는 별자리', size=36, color=GRAY, ha='left', va='top')
    return c

FIGS = {'FG-SUN-05': sun05, 'FG-SUN-06': sun06, 'FG-SUN-07': sun07, 'FG-SUN-08': sun08, 'FG-SUN-09': sun09, 'FG-SUN-10': sun10}
