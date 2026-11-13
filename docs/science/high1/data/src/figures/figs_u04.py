# -*- coding: utf-8 -*-
from figkit import *

def mushroom(c, x, y, s=1.0):
    c.rect(x-14*s, y-10*s, 28*s, 50*s, fc='#F3E9D2', ec='none', r=6); ell(c, x, y-14*s, 110*s, 70*s, fc='#C0504D')
    c.rect(x-60*s, y-10*s, 120*s, 30*s, fc='white', ec='none'); c.rect(x-14*s, y-10*s, 28*s, 50*s, fc='#F3E9D2', ec='none', r=6)

def f01():
    fid = 'FG-IECO-01'
    def art(c):
        c.rect(40, 20, 1520, 420, fc='#F4FAFF', ec=GREEN, lw=5, r=24)
        chip(c, 60, 36, 190, 56, '생태계', GREEN, 'white', 34)
        sun(c, 1440, 130, 34)
        water(c, 80, 260, 1440, 150); rock(c, 1420, 370, 1.0); rock(c, 1300, 385, 0.7)
        # 군집 틀
        c.rect(280, 150, 860, 262, fc='none', ec=ORANGE, lw=5, r=20, ls='--'); chip(c, 300, 160, 130, 52, '군집', ORANGE, 'white', 34)
        # 개체군 틀
        c.rect(310, 228, 480, 172, fc='none', ec=BLUE, lw=5, r=18, ls='--'); chip(c, 580, 238, 190, 52, '개체군', BLUE, 'white', 34)
        for (x, y) in ((400, 350), (520, 312), (620, 360), (730, 330)): fish(c, x, y, 1.0, ORANGE)
        c.rect(340, 296, 120, 98, fc='none', ec=RED2, lw=5, r=14); chip(c, 330, 244, 120, 52, '개체', RED2, 'white', 34)
        frog(c, 900, 340, 0.9)
        for dx in (0, 40, 80): c.line([(990+dx, 395), (995+dx, 300 - 20*(dx//40))], DKGREEN, 8)
        for (x, y) in ((870, 395), (930, 400), (1060, 400)): c.circ(x, y, 7, fc='#7E57C2')
    return std(fid, 460, art, [1.1, 2.2, 2.6], hfc=GRAY, colfills=[BLUE_L if False else None, None, None] if False else None)

def f02():
    fid = 'FG-IECO-02'
    def art(c):
        c.rect(40, 20, 1520, 470, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        sun(c, 150, 110, 38)
        # 생산자
        rice(c, 330, 250, 1.4); chip(c, 235, 280, 200, 56, '생산자', GREEN, 'white', 34)
        # 소비자
        grasshopper(c, 800, 190, 1.7); chip(c, 700, 280, 200, 56, '소비자', ORANGE, 'white', 34)
        # 분해자
        mushroom(c, 1330, 200, 1.5); chip(c, 1230, 280, 200, 56, '분해자', PURPLE, 'white', 34)
        arr(c, (200, 180), (270, 200), YEL, 8)
        chip(c, 100, 36, 130, 56, '햇빛', YEL, INK, 32) if False else None
        arr(c, (470, 200), (640, 200), GREEN, 10); chip(c, 470, 130, 150, 52, '유기물', LGREEN, INK, 32)
        arr(c, (950, 200), (1150, 200), ORANGE, 10); chip(c, 900, 118, 300, 52, '사체와 배설물', LORANGE, INK, 32)
        c.line([(1330, 360), (1330, 440), (330, 440), (330, 352)], PURPLE, 9)
        arr(c, (330, 400), (330, 346), PURPLE, 9)
        chip(c, 560, 380, 440, 56, '무기물로 분해하여 되돌림', LPURPLE, INK, 32) if False else chip(c, 700, 405, 230, 56, '무기물', LPURPLE, INK, 32)
    return std(fid, 510, art, [1, 2.6, 1.6], hfc=GRAY)

def f03():
    fid = 'FG-IECO-03'
    def art(c):
        c.rect(40, 20, 1520, 470, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        # 비생물 환경
        c.rect(70, 40, 760, 150, fc=LYELLOW, ec=YEL, lw=4, r=20); chip(c, 90, 56, 280, 56, '비생물 환경', YEL, INK, 34)
        sun(c, 480, 135, 24); rock(c, 650, 150, 0.8); water(c, 700, 140, 110, 40)
        # 생물
        c.rect(70, 300, 760, 170, fc=LGREEN, ec=GREEN, lw=4, r=20); chip(c, 90, 316, 180, 56, '생물', GREEN, 'white', 34)
        tree(c, 520, 450, 0.8); fish(c, 660, 410, 0.9, ORANGE)
        arr(c, (260, 195), (260, 295), BLUE, 11); chip(c, 290, 220, 140, 52, '작용', BLUE, 'white', 34)
        arr(c, (620, 295), (620, 195), ORANGE, 11); chip(c, 450, 220, 160, 52, '반작용', ORANGE, 'white', 34)
        # 생물 ↔ 생물
        c.rect(900, 40, 640, 430, fc='white', ec=EDGE, lw=3, r=20)
        grasshopper(c, 1020, 230, 1.2); frog(c, 1420, 230, 1.0)
        darr(c, (1110, 230), (1330, 230), PURPLE, 10); chip(c, 1100, 290, 250, 56, '상호 작용', PURPLE, 'white', 34)
        chip(c, 960, 380, 520, 52, '생물 ↔ 생물', LPURPLE, INK, 32) if False else None
    return std(fid, 510, art, [1.1, 1.8, 3.4], hfc=GRAY)

def f04():
    fid = 'FG-IECO-04'
    def art(c):
        c.rect(40, 20, 1520, 250, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        chip(c, 60, 32, 200, 52, '먹이사슬', GREEN, 'white', 34)
        xs = [320, 580, 840, 1100, 1360]
        fn = [rice, grasshopper, frog, snake, hawk]; nm = ['벼', '메뚜기', '개구리', '뱀', '매']
        for k, x in enumerate(xs):
            fn[k](c, x, 150, 0.95); chip(c, x-70, 200, 140, 52, nm[k], PANEL, INK, 32, ec=EDGE)
            if k < 4: arr(c, (x+85, 135), (xs[k+1]-85, 135), GRAY, 9)
        # 먹이그물
        c.rect(40, 290, 1520, 410, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        chip(c, 60, 302, 200, 52, '먹이그물', ORANGE, 'white', 34)
        P = dict(rice=(200, 600), gr=(480, 600), fly=(480, 470), frog=(760, 540), mouse=(1040, 440), snake=(1040, 610), hawk=(1380, 520))
        rice(c, *P['rice'], 0.8); grasshopper(c, *P['gr'], 0.75); fly(c, *P['fly'], 0.9); frog(c, P['frog'][0], P['frog'][1], 0.75)
        mouse(c, *P['mouse'], 0.9); snake(c, *P['snake'], 0.9); hawk(c, *P['hawk'], 0.85)
        for nm_, (x, y), dy in (('벼', P['rice'], 60), ('메뚜기', P['gr'], 56), ('파리', P['fly'], -50), ('개구리', P['frog'], 66), ('쥐', P['mouse'], -52), ('뱀', P['snake'], 54), ('매', P['hawk'], 70)):
            pass
        arr(c, (290, 590), (380, 590), GRAY, 8, 26, 22)
        arr(c, (590, 580), (680, 560), GRAY, 8, 26, 22)
        arr(c, (560, 480), (680, 520), GRAY, 8, 26, 22)
        arr(c, (860, 560), (960, 600), GRAY, 8, 26, 22)
        arr(c, (1160, 600), (1270, 545), GRAY, 8, 26, 22)
        arr(c, (1150, 450), (1270, 500), GRAY, 8, 26, 22)
        arr(c, (1040, 490), (1040, 548), GRAY, 8, 26, 22)
    t = T(fid)
    rows = t[1:]
    colw = cw(1, 1, 1.4); H = fit_canvas(730, colw, t[0], rows); c = new(H); art(c)
    # 이름 칩은 그림 위에 겹치지 않게 여백에 따로
    for nm_, x, y, dy in (('벼', 200, 600, 56), ('메뚜기', 480, 600, 52), ('파리', 480, 470, -66), ('개구리', 760, 540, 60), ('쥐', 1040, 440, -56), ('뱀', 1040, 610, 58), ('매', 1380, 520, 66)):
        w = 100 if len(nm_) < 3 else 150
        chip(c, x-w/2, y+dy-26 if dy > 0 else y+dy-26, w, 52, nm_, PANEL, INK, 32, ec=EDGE)
    tab(c, 40, 730, colw, t[0], rows, hfc=GRAY)
    return c

def pyr(c, cx, by, wbot, wtop, n, hh, cols, names, vals=None):
    """아래부터 n단. 단 폭은 wbot→wtop 선형(제일 윗단 위쪽은 wtop)"""
    for k in range(n):
        wb = wbot + (wtop-wbot)*k/n; wt = wbot + (wtop-wbot)*(k+1)/n; y1 = by - k*hh; y0 = y1 - hh + 4
        c.poly([(cx-wb/2, y1), (cx+wb/2, y1), (cx+wt/2, y0), (cx-wt/2, y0)], fc=cols[k], ec='white', lw=3)

def f05():
    fid = 'FG-IECO-05'
    cols = [GREEN, '#8BC34A', ORANGE, RED2]
    names = ['생산자', '1차 소비자', '2차 소비자', '3차 소비자']
    def art(c):
        c.rect(40, 20, 1520, 580, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        W = 370; xs = [60 + k*(W+13) for k in range(4)]
        shapes = [((300, 90), '개체 수'), ((300, 90), '생물량'), ((300, 90), '에너지'), None]
        for k in range(3):
            cx = xs[k] + W/2
            chip(c, xs[k], 36, W, 56, ['개체 수 피라미드', '생물량 피라미드', '에너지 피라미드'][k] if False else ['개체 수', '생물량', '에너지'][k], GRAY, 'white', 34)
            for j in range(4):
                wd = 320 - j*80; y = 500 - j*84
                c.poly([(cx-wd/2, y), (cx+wd/2, y), (cx+(wd-80)/2, y-80), (cx-(wd-80)/2, y-80)], fc=cols[j], ec='white', lw=3)
        # 개체 수 피라미드 이름 (왼쪽 두 번째 이후는 같은 순서 → 첫 피라미드에만 단 이름)
        # 참나무 숲 (뒤집힌 개체 수 피라미드)
        cx = xs[3] + W/2
        chip(c, xs[3], 36, W, 56, '참나무 숲', GRAY, 'white', 34)
        for j, wd in enumerate((90, 300)):
            y = 500 - j*84; c.rect(cx-wd/2, y-80, wd, 76, fc=cols[j], ec='white', lw=3, r=8)
        tree(c, cx-120, 498, 0.5)
        chip(c, xs[3]+20, 560, W-40, 0, '', GRAY) if False else None
        # 단 이름 범례 (첫 피라미드 왼쪽 위로 겹치지 않게 아래 줄)
        for j in range(4): legend_bead(c, 70 + j*380, 566, 16, cols[j], names[j], 32)
    return std(fid, 620, art, [1.5, 1.8, 1.4, 1.8], hfc=GRAY)

def f06():
    fid = 'FG-IECO-06'
    cols = [GREEN, '#8BC34A', ORANGE, RED2]
    def art(c):
        c.rect(40, 20, 1520, 560, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        cx = 420
        for j in range(4):
            wd = 560 - j*130; y = 540 - j*125
            c.poly([(cx-wd/2, y), (cx+wd/2, y), (cx+(wd-130)/2, y-118), (cx-(wd-130)/2, y-118)], fc=cols[j], ec='white', lw=3)
        names = ['생산자', '1차 소비자', '2차 소비자', '3차 소비자']; vals = ['1000', '100', '10', '1']
        for j in range(4):
            y = 540 - j*125 - 59
            chip(c, 1000-0, y-30, 0, 0, '', GRAY) if False else None
            tx(c, cx, y, vals[j], 36, 'white')
            chip(c, 760, y-27, 230, 54, names[j], PANEL, INK, 32, ec=EDGE)
        # 오른쪽 : 단계별 빠져나가는 에너지
        for j in range(4):
            y = 540 - j*125 - 59
            c.line([(990, y), (1040, y)], GRAY, 4)
            arr(c, (1040, y), (1130, y-30), RED2, 8, 26, 22); arr(c, (1040, y), (1130, y+30), BROWN, 8, 26, 22)
            chip(c, 1140, y-62, 140, 50, '호흡(열)', LRED, INK, 32) if False else None
        chip(c, 1140, 56, 400, 56, '호흡(열)', LRED, RED2, 34) if False else None
        legend_bead(c, 1150, 120, 14, RED2, '호흡(열)', 32); legend_bead(c, 1150, 175, 14, BROWN, '사체·배설물', 32)
        for j in range(3):
            y = 540 - j*125 - 118
            arr(c, (cx+300, y+60), (cx+300, y-2), GRAY, 6, 22, 18) if False else None
        for j in range(3):
            yy = 540 - (j+1)*125 + 3
            chip(c, 60, yy-26, 130, 52, '10 %', LYELLOW, INK, 34, ec=YEL)
    return std(fid, 600, art, [1.4, 1.6, 2.2], hfc=GRAY)

def f07():
    fid = 'FG-IECO-07'; t = T(fid)
    A = [int(v) for v in t[1][1:]]; B = [int(v) for v in t[2][1:]]
    assert A[1] == max(A) and B[2] == max(B) and A == A[:4]*2 and B == B[:4]*2
    colw = cw(2.2, *[1]*8)
    H = fit_canvas(660, colw, t[0], t[1:]); c = new(H)
    x0, x1, y0, y1 = 190, 1400, 580, 80
    axes(c, x0, y0, x1+60, y1-20)
    xk = lambda i: x0 + 70 + i*(x1-x0-100)/7
    ya = lambda v: y0 - v/800*(y0-y1-20); yb = lambda v: y0 - v/80*(y0-y1-20)
    for v in (200, 400, 600, 800):
        hline(c, x0, x1+40, ya(v), EDGE, 2); chip(c, 40, ya(v)-24, 130, 48, str(v), 'white', BLUE, 32)
        chip(c, 1475, ya(v)-24, 110, 48, str(v//10), 'white', ORANGE, 32)
    for i in range(8):
        tx(c, xk(i), y0+34, str(i+1), 32)
    curveline(c, [(xk(i), ya(A[i])) for i in range(8)], BLUE, 9, True, 12)
    curveline(c, [(xk(i), yb(B[i])) for i in range(8)], ORANGE, 9, True, 12)
    chip(c, 40, 20, 250, 52, '피식자 A', BLUE, 'white', 32); chip(c, 310, 20, 250, 52, '포식자 B', ORANGE, 'white', 32)
    chip(c, 640, 20, 130, 52, '시기', GRAY, 'white', 32) if False else None
    tx(c, 1530, y0+34, '시기', 32)
    tab(c, 40, 660, colw, t[0], t[1:], hfc=GRAY, fills=[[None]+[LBLUE]*8, [None]+[LORANGE]*8])
    return c

def f08():
    fid = 'FG-IECO-08'
    def art(c):
        c.rect(40, 20, 1520, 520, fc='#F6FAF2', ec=EDGE, lw=3, r=24)
        chip(c, 160, 60, 330, 80, '평형 상태', GREEN, 'white', 36)
        chip(c, 640, 60, 330, 80, '평형이 깨진다', RED2, 'white', 36)
        arr(c, (500, 100), (630, 100), GRAY, 9)
        arr(c, (805, 150), (440, 262), GRAY, 9); arr(c, (805, 150), (1150, 262), GRAY, 9)
        chip(c, 160, 270, 340, 70, '변화가 작으면', LGREEN, INK, 34, ec=GREEN)
        chip(c, 1030, 270, 330, 70, '변화가 크면', LRED, INK, 34, ec=RED2)
        arr(c, (330, 350), (330, 440), GREEN, 9)
        chip(c, 160, 450, 340, 70, '회복된다', GREEN, 'white', 34)
        c.line([(160, 485), (88, 485), (88, 100)], GREEN, 7, '--'); arr(c, (88, 100), (152, 100), GREEN, 7, 24, 20)
        arr(c, (1195, 350), (1195, 440), RED2, 9)
        chip(c, 1030, 450, 330, 70, '회복되기 어렵다', RED2, 'white', 34)
    return std(fid, 560, art, [1, 1.8, 2.4], hfc=GRAY)

def f09():
    fid = 'FG-IECO-09'; t = T(fid)
    E = [int(r[1]) for r in t[1:]]; N = [int(r[2]) for r in t[1:]]
    colw = cw(1, 1.3, 1.5, 1.3)
    H = fit_canvas(580, colw, t[0], t[1:]); c = new(H)
    x0, y0, y1 = 170, 500, 100
    axes(c, x0, y0, 1560, y1-10)
    ya = lambda v: y0 - v/800*(y0-y1-20)
    for v in (200, 400, 600, 800):
        hline(c, x0, 1530, ya(v), EDGE, 2); chip(c, 40, ya(v)-24, 110, 48, str(v), 'white', INK, 32)
    gw = 340
    for i in range(4):
        gx = x0 + 50 + i*gw
        c.rect(gx, ya(E[i]), 120, y0-ya(E[i]), fc=RED2, ec='none'); c.rect(gx+126, ya(N[i]), 120, y0-ya(N[i]), fc=BLUE, ec='none')
        tx(c, gx+123, y0+34, t[i+1][0], 32)
    legend_bead(c, 200, 40, 16, RED2, '외래종 개체 수', 32); legend_bead(c, 640, 40, 16, BLUE, '토종 물고기 개체 수', 32)
    tab(c, 40, 580, colw, t[0], t[1:], hfc=GRAY)
    return c
