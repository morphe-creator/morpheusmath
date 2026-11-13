# -*- coding: utf-8 -*-
from figkit import *
SPACE = '#EEF3FB'; ATM = '#CFE6F7'; GROUND = '#C9E4B8'
def nchip(c, x, y, s, w=None, fc='white', tc=INK, ec=EDGE):
    chip(c, x, y, w or (28*len(s)+44), 52, s, fc, tc, 34, ec=ec)

def f01():
    fid = 'FG-ICLM-01'; t = T(fid)
    v = {r[0]: int(r[1]) for r in t[1:]}
    refl, atm, srf, out = v['우주로 반사'], v['대기가 흡수'], v['지표가 흡수'], v['우주로 내보내는 지구 복사']
    assert refl + atm + srf == 100 and atm + srf == out == 70
    def art(c):
        c.rect(40, 20, 1520, 300, fc=SPACE, ec='none', r=0)
        c.rect(40, 320, 1520, 110, fc=ATM, ec='none'); c.rect(40, 430, 1520, 150, fc=GROUND, ec='none')
        c.rect(40, 20, 1520, 560, fc='none', ec=EDGE, lw=3, r=24)
        sun(c, 130, 110, 40)
        nchip(c, 60, 185, '100', 100)
        k = 0.3
        arr(c, (230, 130), (510, 322), YEL, 100*k*0.45, 36, 30)   # 입사(굵기 참고)
        # 반사
        arr(c, (510, 322), (790, 110), '#8E9BB0', refl*k, 36, 30)
        nchip(c, 820, 60, '우주로 반사', 250, LGRAY); nchip(c, 820, 125, str(refl), 100, LGRAY)
        # 대기 흡수
        arr(c, (240, 175), (840, 380), ORANGE, atm*k, 36, 30)
        nchip(c, 880, 340, str(atm), 100, LORANGE); nchip(c, 1000, 340, '대기가 흡수', 250, LORANGE)
        # 지표 흡수
        arr(c, (240, 215), (1010, 488), RED2, srf*k, 36, 30)
        nchip(c, 1040, 470, str(srf), 100, LRED); nchip(c, 1160, 470, '지표가 흡수', 250, LRED)
        # 지구 복사
        arr(c, (1450, 320), (1450, 60), BLUE, out*k, 36, 30)
        nchip(c, 1100, 120, '우주로 내보내는\n지구 복사', 290, LBLUE, ) if False else None
        c.rect(1080, 70, 290, 110, fc=LBLUE, ec='none', r=20)
        tx(c, 1225, 100, '우주로 내보내는', 32); tx(c, 1225, 148, '지구 복사', 32)
        nchip(c, 1370, 200, str(out), 100, LBLUE) if False else nchip(c, 1330, 200, str(out), 100, LBLUE)
        nchip(c, 60, 345, '대기', 100, 'white'); nchip(c, 60, 480, '지표', 100, 'white')
    return std(fid, 600, art, [2, 0.8, 3.4], hfc=GRAY)

def f02():
    fid = 'FG-ICLM-02'; t = T(fid)
    v = {r[0]: int(r[1]) for r in t[1:]}
    S = v['지표가 흡수하는 태양 복사']; Y = v['대기가 흡수하는 태양 복사']; E = v['지표가 방출하는 지구 복사']; D = v['지구 복사 중 우주로 곧바로 나가는 양']; A = v['지구 복사 중 대기가 흡수하는 양']
    B = v['대기가 지표로 되돌려 보내는 복사(대기 복사)']; U = v['대기가 우주로 내보내는 복사']
    assert D + A == E and S + B == E                 # 지표의 에너지 출입이 같음
    assert Y + A == B + U                            # 대기의 에너지 출입이 같음(20 + 90 = 50 + 60)
    assert S + Y == D + U                            # 지구 전체: 흡수한 태양 복사 = 우주로 나가는 양(70)
    def art(c):
        c.rect(40, 20, 1520, 300, fc=SPACE, ec='none'); c.rect(40, 320, 1520, 130, fc=ATM, ec='none'); c.rect(40, 450, 1520, 150, fc=GROUND, ec='none')
        c.rect(40, 20, 1520, 580, fc='none', ec=EDGE, lw=3, r=24)
        k = 0.28
        nchip(c, 60, 345, '대기', 100); nchip(c, 60, 500, '지표', 100)
        sun(c, 150, 90, 34)
        # 태양 복사: 지표가 흡수(S), 대기가 흡수(Y)
        arr(c, (200, 150), (200, 520), YEL, S*k, 36, 30)
        nchip(c, 235, 160, '태양 복사', 210, 'white'); nchip(c, 235, 224, str(S), 100, 'white')
        arr(c, (470, 110), (470, 410), YEL, max(Y*k, 6), 30, 26)
        c.rect(500, 100, 270, 110, fc=LYELLOW, ec='none', r=20); tx(c, 635, 130, '대기가 흡수하는', 32); tx(c, 635, 178, '태양 복사', 32)
        nchip(c, 500, 225, str(Y), 100, LYELLOW)
        # 지표 -> 대기 흡수, 곧바로 우주
        arr(c, (620, 480), (620, 360), RED2, A*k, 36, 30)
        nchip(c, 655, 372, str(A), 100, LRED)
        arr(c, (800, 480), (800, 50), RED2, max(D*k, 6), 30, 26)
        nchip(c, 835, 100, str(D), 100, LRED)
        nchip(c, 500, 520, '지구 복사', 210, LRED); nchip(c, 720, 520, str(E), 100, LRED)
        # 대기 -> 우주 / 지표
        arr(c, (1050, 340), (1050, 50), ORANGE, U*k, 36, 30)
        c.rect(1085, 70, 290, 110, fc=LORANGE, ec='none', r=20); tx(c, 1230, 100, '우주로 내보내는', 32); tx(c, 1230, 148, '복사', 32)
        nchip(c, 1085, 200, str(U), 100, LORANGE)
        arr(c, (1400, 400), (1400, 540), PURPLE, B*k, 36, 30)
        nchip(c, 1170, 480, '대기 복사', 210, LPURPLE); nchip(c, 1270, 405, str(B), 100, LPURPLE)
    colw = cw(3.4, 1)
    H = fit_canvas(615, colw, t[0], t[1:], pad=8, minrh=58); c = new(H)   # 표가 한 줄 늘어도 전체 크기가 그대로이도록 줄 안쪽 여백만 줄인다
    art(c)
    tab(c, 40, 615, colw, t[0], t[1:], hfc=GRAY, pad=8, minrh=58)
    return c

def f03():
    fid = 'FG-ICLM-03'; t = T(fid)
    lo = [int(t[1][1]), int(t[1][2])]; hi = [int(t[2][1]), int(t[2][2])]
    assert lo[0] - lo[1] == 20 and hi[1] - hi[0] == 20
    def art(c):
        c.rect(40, 20, 1520, 600, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        cx, cy, R = 380, 330, 190
        c.circ(cx, cy, R, fc='#CFE3F6', ec=INK, lw=4)
        # 저위도 띠
        import math
        hy = 70; pts = []
        for a in range(-60, 61, 6):
            y = a/60*hy; pts.append((cx - math.sqrt(R*R - y*y), cy + y))
        for a in range(60, -61, -6):
            y = a/60*hy; pts.append((cx + math.sqrt(R*R - y*y), cy + y))
        c.poly(pts, fc='#F6C177', ec='none')
        c.circ(cx, cy, R, fc='none', ec=INK, lw=4)
        nchip(c, cx-80, cy-26, '저위도', 160, '#F6C177', INK, 'none')
        nchip(c, cx-80, cy-R+42, '고위도', 160, '#CFE3F6', INK, 'none'); nchip(c, cx-80, cy+R-94, '고위도', 160, '#CFE3F6', INK, 'none')
        # 대기, 해양 화살표
        for (r, col, nm, dx) in ((R+40, RED2, '대기 순환', 0), (R+95, BLUE, '해류', 0)):
            for sgn in (-1, 1):
                pts = [(cx + r*math.cos(math.radians(a)), cy + sgn*r*math.sin(math.radians(a))) for a in range(6, 64, 4)]
                c.line(pts[:-1], col, 9); arr(c, pts[-2], pts[-1], col, 9, 34, 28)
        nchip(c, cx+R+95, cy-5, '대기 순환', 190, LRED, INK, RED2) if False else None
        nchip(c, 40+30, 40, '대기 순환', 200, LRED, INK, RED2); nchip(c, 40+30, 105, '해류', 200, LBLUE, INK, BLUE)
        # 오른쪽: 에너지 출입 막대
        base = 540; kk = 2.6
        for gi, (nm, vals, col) in enumerate((('저위도', lo, '#F6C177'), ('고위도', hi, '#CFE3F6'))):
            gx = 790 + gi*380
            nchip(c, gx+20, 50, nm, 200, col, INK, 'none')
            for bi, (vv, cc, lab) in enumerate(((vals[0], YEL, '흡수하는 태양 복사'), (vals[1], RED2, '방출하는 지구 복사'))):
                bx = gx + bi*150
                c.rect(bx, base - vv*kk, 120, vv*kk, fc=cc, ec='none')
                nchip(c, bx+10, base - vv*kk - 62, str(vv), 100, 'white')
            tx(c, gx+135, base+34, '', 32)
        legend_bead(c, 810, 575, 14, YEL, '흡수하는 태양 복사', 32); legend_bead(c, 1230, 575, 14, RED2, '방출하는 지구 복사', 32)
        nchip(c, 800+20, 130, '20 남는다', 220, LYELLOW, INK, YEL) if False else None
        nchip(c, 1100-0, 130, '20 남는다', 230, LYELLOW, INK, YEL) if False else None
        nchip(c, 810, 100, '20 남는다', 230, LYELLOW, INK, YEL); nchip(c, 1190, 100, '20 부족하다', 230, LRED, INK, RED2)
    return std(fid, 640, art, [1, 1.4, 1.4, 1.4, ][:4] if False else [1.2, 1.4, 1.4, 1])

def f04():
    fid = 'FG-ICLM-04'; t = T(fid)
    yrs = [r[0] for r in t[1:]]; co = [float(r[1]) for r in t[1:]]; tp = [float(r[2]) for r in t[1:]]
    colw = cw(1, 2, 2)
    H = fit_canvas(640, colw, t[0], t[1:]); c = new(H)
    # 두 자료는 단위가 달라 한 그래프에 겹치지 않고 위아래 두 칸으로 나눈다. 각 칸의 눈금은 0·50·100 단위의 깔끔한 수로 둔다.
    x0, x1 = 190, 1400
    xk = lambda i: x0 + 80 + i*(x1-x0-130)/5
    # (가) 이산화 탄소 농도 250~450 ppm
    ya0, ya1 = 300, 100
    ya = lambda v: ya0 - (v-250)/(450-250)*(ya0-ya1)
    axes(c, x0, ya0, x1+60, ya1-30)
    for v in (250, 300, 350, 400, 450):
        if v > 250: hline(c, x0, x1+40, ya(v), EDGE, 2)
        chip(c, 40, ya(v)-22, 130, 44, str(v), 'white', BLUE, 32)
    curveline(c, [(xk(i), ya(co[i])) for i in range(6)], BLUE, 9, True, 12)
    chip(c, 190, 14, 480, 52, t[0][1], BLUE, 'white', 32)
    # (나) 평균 기온 편차 0.0~1.0 ℃
    yb0, yb1 = 548, 420
    yb = lambda v: yb0 - v/1.0*(yb0-yb1)
    axes(c, x0, yb0, x1+60, yb1-30)
    for v in (0.0, 0.5, 1.0):
        if v > 0: hline(c, x0, x1+40, yb(v), EDGE, 2)
        chip(c, 40, yb(v)-22, 130, 44, f'{v:.1f}', 'white', ORANGE, 32)
    curveline(c, [(xk(i), yb(tp[i])) for i in range(6)], ORANGE, 9, True, 12)
    chip(c, 190, 330, 400, 52, t[0][2], ORANGE, 'white', 32)
    for i in range(6): tx(c, xk(i), yb0+36, yrs[i], 32)
    tx(c, 1520, yb0+36, '연도', 32)
    tab(c, 40, 640, colw, t[0], t[1:], hfc=GRAY, fills=[[None, LBLUE, LORANGE] for _ in t[1:]])
    return c

def f05():
    fid = 'FG-ICLM-05'; t = T(fid); names = [r[0] for r in t[1:]]
    def node(c, x, y, w, h, title, col, icon):
        c.rect(x, y, w, h, fc='white', ec=col, lw=5, r=22)
        icon(c, x+w/2, y+(h-70)/2 + 6)
        chip(c, x+10, y+h-70, w-20, 60, title, col, 'white', 32)
    def i_gas(c, x, y):
        cloud(c, x, y, 1.3, '#A9B2C0'); arr(c, (x-60, y+70), (x-60, y+20), RED2, 8, 26, 22) if False else None
    def i_temp(c, x, y): therm(c, x, y-60, 120, 0.8)
    def i_ice(c, x, y):
        c.poly([(x-70, y+40), (x-40, y-40), (x+30, y-50), (x+70, y+40)], fc='#DFF1FB', ec='#8EC9E8', lw=4); drop(c, x+90, y+30, 14, BLUE)
    def i_sea(c, x, y):
        for k, dy in enumerate((20, 50)): c.line([(x-90+i*18, y+dy+8*math.sin(i)) for i in range(11)], BLUE, 7)
        arr(c, (x, y+10), (x, y-60), RED2, 9, 28, 22)
    def i_ext(c, x, y):
        cloud(c, x, y-14, 1.2, '#8693A6'); bolt(c, x+6, y+34, 0.7)
    def i_eco(c, x, y): tree(c, x-50, y+60, 0.7); fish(c, x+50, y+30, 0.8, ORANGE)
    def art(c):
        c.rect(40, 20, 1520, 520, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        w, h = 330, 200
        X = [60, 450, 840, 1230]
        node(c, X[0], 40, w, h, '온실 기체 증가', GRAY, i_gas)
        node(c, X[1], 40, w, h, names[0], RED2, i_temp)
        node(c, X[2], 40, w, h, names[1], BLUE, i_ice)
        node(c, X[3], 40, w, h, names[2], '#2F6DB5', i_sea)
        for a in range(3): arr(c, (X[a]+w+4, 140), (X[a+1]-4, 140), GRAY, 9, 30, 26)
        node(c, 450, 330, w, h, names[3], '#8A5A9E', i_ext); node(c, 840, 330, w, h, names[4], GREEN, i_eco)
        c.line([(615, 244), (615, 285), (1005, 285), (1005, 326)], GRAY, 9); arr(c, (1005, 296), (1005, 326), GRAY, 9, 30, 26)
        arr(c, (615, 244), (615, 326), GRAY, 9, 30, 26)
    return std(fid, 560, art, [1.3, 4])

def f06():
    fid = 'FG-ICLM-06'
    def sea_panel(c, x, y, w, h, title, el):
        c.rect(x, y, w, h, fc='white', ec=EDGE, lw=3, r=20)
        chip(c, x+10, y+10, w-20, 56, title, GRAY, 'white', 34)
        sy = y+190
        c.rect(x+10, sy, w-20, 190, fc='#BBDDF7', ec='none')
        # 따뜻한 해수
        if not el: ell(c, x+w*0.28, sy+60, 250, 90, fc='#F4A261')
        else: ell(c, x+w*0.7, sy+60, 250, 90, fc='#F4A261')
        # 무역풍
        if not el: arr(c, (x+w-40, y+130), (x+60, y+130), GRAY, 14, 44, 36)
        else: arr(c, (x+w-40, y+130), (x+w-170, y+130), GRAY, 5, 26, 24)
        # 동/서
        chip(c, x+14, sy+212, 150, 48, '서태평양', 'white', INK, 32, ec='none') if False else None
        chip(c, x+14, sy+198, 170, 48, '서태평양', 'white', INK, 32, ec='none'); chip(c, x+w-184, sy+198, 170, 48, '동태평양', 'white', INK, 32, ec='none')
        chip(c, x+w/2-85, y+76, 170, 48, '무역풍', LGRAY, INK, 32)
        if not el: arr(c, (x+w-80, sy+160), (x+w-80, sy+60), BLUE, 9, 30, 24)
        nm = '용승' if not el else None
    def art(c):
        c.rect(40, 20, 1520, 560, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        W = 480
        sea_panel(c, 60, 40, W, 520, '평상시', False); sea_panel(c, 60+W+30, 40, W, 520, '엘니뇨', True)
        legend_bead(c, 90, 520, 14, '#F4A261', '따뜻한 해수', 32) if False else None
        nchip(c, 60+W-190, 40+190+110, '용승', 110, 'white', BLUE, 'none') if False else None
        # 범례
        legend_bead(c, 80, 535, 14, '#F4A261', '따뜻한 해수', 32); legend_bead(c, 400, 535, 14, BLUE, '용승', 32)
        # 사막화
        x = 60 + 2*(W+30)
        c.rect(x, 40, 460, 520, fc='white', ec=EDGE, lw=3, r=20); chip(c, x+10, 50, 440, 56, '사막화', GRAY, 'white', 34)
        sun(c, x+360, 190, 36, YEL)
        for dx, ww, hh in ((135, 250, 120), (320, 240, 90)): ell(c, x+dx, 360, ww, hh, fc='#F0DDA8')
        c.rect(x+10, 360, 440, 190, fc='#F0DDA8', ec='none')
        for dx in (90, 220, 340):
            c.line([(x+dx, 470), (x+dx-16, 420)], '#8A6D3B', 5); c.line([(x+dx, 470), (x+dx+16, 424)], '#8A6D3B', 5); c.line([(x+dx, 470), (x+dx, 410)], '#8A6D3B', 5)
    return std(fid, 600, art, [1, 1.7, 1.6, 1.7], hfc=GRAY)

def f07():
    fid = 'FG-ICLM-07'; t = T(fid)
    temp = [float(r[2].split()[0]) for r in t[1:]]; sea = [float(r[3].split()[0]) for r in t[1:]]
    assert temp == [4, 3, 1.5] and sea == [80, 60, 40]
    cols = [RED2, ORANGE, GREEN]; names = ['(가)', '(나)', '(다)']
    colw = cw(1, 2.2, 1.6, 1.6)
    H = fit_canvas(650, colw, t[0], t[1:]); c = new(H)
    # 왼쪽: 배출 곡선
    box(c, 40, 20, 760, 610, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
    ax0, ay0, ax1, ay1 = 130, 540, 760, 130
    axes(c, ax0, ay0, ax1, ay1-20)
    chip(c, 60, 36, 400, 56, '온실 기체 배출', GRAY, 'white', 32)
    xs = lambda f: ax0 + 40 + f*(ax1-ax0-100)       # f: 0(지금)~1(2100년)
    ys = lambda v: ay0 - v/1.0*(ay0-ay1-30)
    pts_a = [(xs(f), ys(0.45 + 0.5*f)) for f in (0, .25, .5, .75, 1)]
    pts_b = [(xs(f), ys(0.45)) for f in (0, .25, .5, .75, 1)]
    pts_c = [(xs(0), ys(.45)), (xs(.5), ys(0.0)), (xs(1), ys(0.0))]
    for pts, col in ((pts_a, cols[0]), (pts_b, cols[1]), (pts_c, cols[2])): c.line(pts, col, 9)
    vline(c, xs(.5), ay0, ay1+10, EDGE, 3)
    tx(c, xs(0), ay0+34, '지금', 32); tx(c, xs(.5), ay0+34, '2050년', 32); tx(c, xs(1), ay0+34, '2100년', 32)
    tx(c, ax0-30, ys(0), '0', 32)
    for i in range(3): chip(c, [640, 640, 640][i], [ys(0.95)-6, ys(0.45)-60, ys(0.0)-62][i], 100, 48, names[i], 'white', cols[i], 34, ec=cols[i])
    # 오른쪽: 막대
    for gi, (ttl, vals, unit, vmax) in enumerate((('2100년 기온 상승', temp, '℃', 4), ('2100년 해수면 상승', sea, 'cm', 80))):
        gx = 840 + gi*385
        box(c, gx, 20, 365, 610, fc='white', ec=EDGE, lw=3, r=24)
        chip(c, gx+10, 36, 345, 56, ttl, GRAY, 'white', 32) if False else None
        chip(c, gx+10, 36, 345, 56, ['기온 상승', '해수면 상승'][gi], GRAY, 'white', 32) if False else None
        c.rect(gx+10, 36, 345, 56, fc=GRAY, ec='none', r=14); tx(c, gx+182, 64, ttl, 32, 'white'); 
        for k in range(3):
            bx = gx + 14 + k*116; hh = vals[k]/vmax*380
            c.rect(bx, 540-hh, 100, hh, fc=cols[k], ec='none')
            lab = (f'{vals[k]:g} ' + unit)
            chip(c, bx-6, 540-hh-56, 112, 48, lab, 'white', INK, 32, ec='none')
            tx(c, bx+50, 574, names[k], 32)
    tab(c, 40, 650, colw, t[0], t[1:], hfc=GRAY, fills=[[None]*4 for _ in t[1:]], tcs=[[cols[i], None, None, None] for i in range(3)])
    return c
import math
