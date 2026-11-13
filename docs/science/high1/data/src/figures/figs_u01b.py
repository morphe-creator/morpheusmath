# -*- coding: utf-8 -*-
"""U01 그림 8~14 (FG-IEVO-01~07)"""
from figlib import *
import math, random

def ladybug(c, x, y, s, spots, col=RED2):
    ell(c, x, y, 70*s, 58*s, fc=col); c.circ(x, y-30*s, 12*s, fc=INK)
    c.line([(x, y-28*s), (x, y+28*s)], INK, max(2, 3*s))
    for dx, dy in spots: c.circ(x+dx*s, y+dy*s, 6*s, fc=INK)
def flower(c, x, y, s, col):
    for k in range(5):
        a = math.radians(k*72-90); c.circ(x+22*s*math.cos(a), y+22*s*math.sin(a), 16*s, fc=col)
    c.circ(x, y, 11*s, fc=YEL)
def dumbbell(c, x, y, s):
    c.line([(x-40*s, y), (x+40*s, y)], INK, 9*s)
    for dx in (-46, 46):
        c.rect(x+dx*s-8*s, y-26*s, 16*s, 52*s, fc=GRAY, ec='none', r=4*s)
        c.rect(x+dx*s*1.32-6*s, y-18*s, 12*s, 36*s, fc=GRAY, ec='none', r=3*s)
def bar(c, x, y, w, h, parts, ec=INK):
    """가로 막대(쌓은 막대): parts=[(비율0~1, 색)]"""
    cx = x
    for fr, col in parts:
        if fr > 0: c.rect(cx, y, w*fr, h, fc=col, ec='none', r=0); cx += w*fr
    c.rect(x, y, w, h, fc='none', ec=ec, lw=3, r=0)
def moth(c, x, y, s, col, ec=INK):
    for sgn in (-1, 1): ell(c, x+sgn*20*s, y-6*s, 46*s, 26*s, fc=col, ec=ec, lw=2, angle=-sgn*28)
    ell(c, x, y+4*s, 14*s, 44*s, fc=ec); c.line([(x-4*s, y-20*s), (x-14*s, y-36*s)], ec, 2.5); c.line([(x+4*s, y-20*s), (x+14*s, y-36*s)], ec, 2.5)
def apple(c, x, y, r, col, col2=None):
    c.circ(x-r*0.32, y, r*0.72, fc=col); c.circ(x+r*0.32, y, r*0.72, fc=col); c.circ(x, y+r*0.18, r*0.8, fc=col)
    if col2: wedge(c, x, y+r*0.1, r*0.8, 20, 160, fc=col2)
    c.line([(x, y-r*0.65), (x+r*0.12, y-r*1.05)], BROWN, 6); c.poly([(x+r*0.14, y-r*0.9), (x+r*0.6, y-r*1.1), (x+r*0.4, y-r*0.7)], fc=GREEN)
def pine(c, x, by, s):
    c.rect(x-8*s, by-34*s, 16*s, 34*s, fc=BROWN, ec='none')
    for k, (w, y) in enumerate(((110, 30), (86, 80), (60, 124))):
        c.poly([(x, by-34*s-y*s-48*s), (x-w/2*s, by-34*s-y*s+8*s), (x+w/2*s, by-34*s-y*s+8*s)], fc=DKGREEN)
def cherry(c, x, by, s):
    c.rect(x-8*s, by-70*s, 16*s, 70*s, fc=BROWN, ec='none')
    for dx, dy, r in ((0, 100, 46), (-34, 74, 32), (34, 74, 32)): c.circ(x+dx*s, by-dy*s, r*s, fc=PINK)
def bird(c, x, y, s):
    ell(c, x, y, 78*s, 52*s, fc=BROWN); c.circ(x+34*s, y-14*s, 20*s, fc=BROWN); c.poly([(x+50*s, y-16*s), (x+72*s, y-10*s), (x+50*s, y-6*s)], fc=YEL)
    c.circ(x+40*s, y-18*s, 4*s, fc='white'); c.poly([(x-36*s, y), (x-72*s, y-12*s), (x-66*s, y+14*s)], fc='#7B4A24')
    c.line([(x-6*s, y+26*s), (x-6*s, y+46*s)], INK, 4); c.line([(x+10*s, y+26*s), (x+10*s, y+46*s)], INK, 4)
def ant(c, x, y, s):
    for dx, r in ((-34, 14), (0, 11), (34, 18)): c.circ(x+dx*s, y, r*s, fc=INK)
    for dx in (-10, 8, 24):
        c.line([(x+dx*s, y), (x+(dx-8)*s, y+26*s)], INK, 3); c.line([(x+dx*s, y), (x+(dx+8)*s, y+26*s)], INK, 3)
def grass(c, x, by, s):
    for dx, h in ((-30, 50), (-15, 74), (0, 90), (15, 70), (30, 48)): c.line([(x+dx*s, by), (x+dx*s*1.35, by-h*s)], GREEN, 7)
def hand_tongs(c, x, y, s):
    c.rect(x-24*s, y-130*s, 48*s, 90*s, fc='#E7B48F', ec='none', r=16*s)
    c.line([(x-6*s, y-42*s), (x-22*s, y+36*s)], GRAY, 9); c.line([(x+6*s, y-42*s), (x+22*s, y+36*s)], GRAY, 9)

def f08():
    c = new(1090)
    box(c, 40, 40, 740, 1010, fc=LGREEN, ec=GREEN, lw=4, r=26); box(c, 820, 40, 740, 1010, fc=LORANGE, ec=ORANGE, lw=4, r=26)
    chip(c, 70, 70, 360, 70, '유전자의 차이', GREEN, 'white', 36); chip(c, 450, 70, 300, 70, '유전됨', 'white', GREEN, 36, ec=GREEN)
    chip(c, 850, 70, 330, 70, '환경', ORANGE, 'white', 36); chip(c, 1200, 70, 330, 70, '유전되지 않음', 'white', ORANGE, 34, ec=ORANGE)
    rows_l = [('혈액형', 'blood', 70), ('무당벌레 딱지날개의 무늬', 'bug', 70), ('나팔꽃의 꽃 색\n(보라·분홍·흰색)', 'flo', 90)]
    for k, (t, ic, ch) in enumerate(rows_l):
        y = 170 + k*290
        c.rect(70, y, 680, 270, fc='white', ec='none', r=20)
        if ic == 'blood':
            for dx, col in ((200, RED2), (375, '#9B1C1C'), (550, '#E87878')): drop(c, dx, y+78, 44, col)
        elif ic == 'bug':
            ladybug(c, 200, y+80, 1.2, [(-16, -6), (14, -10), (-6, 16)]); ladybug(c, 375, y+80, 1.2, [(-18, 0), (0, -14), (18, 4), (4, 18)], YEL); ladybug(c, 550, y+80, 1.2, [], '#3A3A3A')
        else:
            for dx, col in ((200, PURPLE), (375, PINK), (550, '#F2F2F2')):
                flower(c, dx, y+78, 1.5, col)
        chip(c, 100, y+270-ch-18, 620, ch, t, PANEL, INK, 32, ec=EDGE)
    rows_r = [('운동으로 굵어진 팔 근육', 'dumb', '운동이라는 환경'), ('햇볕에 그을린 피부', 'sun', '햇빛이라는 환경')]
    for k, (t, ic, why) in enumerate(rows_r):
        y = 170 + k*440
        c.rect(850, y, 680, 420, fc='white', ec='none', r=20)
        if ic == 'dumb': dumbbell(c, 1190, y+95, 1.7)
        else:
            sun(c, 1020, y+85, 34)
            c.rect(1140, y+55, 120, 80, fc='#F0CDB0', ec='none', r=20); c.arrow((1275, y+95), (1330, y+95), GRAY, 8, 26, 24); c.rect(1340, y+55, 120, 80, fc='#B5733F', ec='none', r=20)
        chip(c, 880, y+200, 620, 70, why, LORANGE, INK, 34)
        chip(c, 880, y+295, 620, 100, t if len(t) < 14 else t, PANEL, INK, 34, ec=EDGE)
    return c

def f09():
    c = new(780)
    cw = 275; gap = 36; x0 = 40
    names = ['변이', '과잉 생산·경쟁', '선택', '유전', '집단의 변화']
    gen = ['개체마다 형질이\n조금씩 다름', '살 수 있는 수보다\n많이 태어나\n경쟁함', '환경에 알맞은\n개체가 더 많이\n살아남아 번식함', '살아남은 개체의\n형질이 자손에게\n전해짐', '세대가 지나며\n유리한 형질의\n비율이 늘어남']
    ab = ['항생제에\n견디는 정도가\n다른 세균이\n섞여 있음', '세균이\n빠르게 불어남', '견디는 세균만\n살아남음', '내성이\n후손에게 전해짐', '내성 세균의\n비율이 높아짐']
    c.rect(30, 130, 1540, 290, fc=LGREEN, ec='none', r=24); c.rect(30, 450, 1540, 290, fc=LORANGE, ec='none', r=24)
    chip(c, 50, 105, 150, 56, '내용', GREEN, 'white', 32); chip(c, 50, 425, 250, 56, '항생제 상황', ORANGE, 'white', 32)
    for k in range(5):
        x = x0 + k*(cw+gap)
        chip(c, x, 30, cw, 80, names[k], BLUE, 'white', 34)
        if k < 4: c.poly([(x+cw+4, 54), (x+cw+30, 70), (x+cw+4, 86)], fc=GRAY)
        chip(c, x, 185, cw, 215, gen[k], 'white', INK, 32)
        chip(c, x, 505, cw, 215, ab[k], 'white', INK, 32)
        c.poly([(x+cw/2-18, 418), (x+cw/2+18, 418), (x+cw/2, 446)], fc=GRAY) if False else None
    return c

def f10():
    c = new(870)
    # 왼쪽 장면
    c.rect(40, 40, 740, 520, fc='#8CCB8F', ec=GREEN, lw=5, r=20)
    random.seed(7)
    spots = []
    def ok(x, y): return all(math.hypot(x-a, y-b) > 62 for a, b in spots)
    pts = []
    while len(pts) < 24:
        x, y = random.randint(95, 725), random.randint(95, 520)
        if ok(x, y): spots.append((x, y)); pts.append((x, y))
    for k, (x, y) in enumerate(pts):
        col = '#7FBF84' if k % 2 == 0 else RED2; a = math.radians(random.randint(0, 80))
        d = 22; poly = [(x+d*math.cos(a+q), y+d*math.sin(a+q)) for q in (math.pi/4, 3*math.pi/4, 5*math.pi/4, 7*math.pi/4)]
        c.poly([(px*1.0, py*1.0) for px, py in poly], fc=col, ec='#5FA566' if col != RED2 else '#A82E2E', lw=2)
    hand_tongs(c, 640, 250, 1.0)
    chip(c, 60, 56, 250, 64, '초록색 도화지', 'white', DKGREEN, 32, ec=GREEN)
    for k, (t, w) in enumerate((('배경 = 환경', 340), ('색 = 변이', 340), ('집어 가는 사람 = 선택 요인', 720), ('남긴 색종이를 늘림 = 번식·유전', 720))):
        pass
    chip(c, 40, 590, 360, 70, '배경 = 환경', LGREEN, INK, 34); chip(c, 420, 590, 360, 70, '색 = 변이', LGREEN, INK, 34)
    chip(c, 40, 680, 740, 70, '집어 가는 사람 = 선택 요인', LORANGE, INK, 34)
    chip(c, 40, 770, 740, 70, '남은 것을 늘림 = 번식·유전', LORANGE, INK, 34)
    # 오른쪽 표 + 막대
    colw = [90, 175, 175, 90]; x = 810
    hdr = ['세대', '초록색\n색종이 수', '빨간색\n색종이 수', '전체']
    cx = x
    for k, h in enumerate(hdr):
        chip(c, cx, 40, colw[k], 96, h, [GRAY, GREEN, RED2, GRAY][k], 'white', 32); cx += colw[k] + 8
    bx = cx + 4; bw = 1560 - bx
    chip(c, bx, 40, bw, 96, '초록색의\n비율(%)', BLUE, 'white', 32)
    data = [(1, 50, 50), (2, 70, 30), (3, 85, 15), (4, 95, 5)]
    for r, (g, gr, rd) in enumerate(data):
        y = 150 + r*150; cx = x
        for k, s in enumerate((str(g), str(gr), str(rd), str(gr+rd))):
            assert gr + rd == 100
            c.rect(cx, y, colw[k], 130, fc=LGRAY, ec='none', r=14); c.text(cx+colw[k]/2, y+66, s, 36, INK); cx += colw[k] + 8
        bar(c, bx, y+30, bw, 70, [(gr/100, '#7FBF84'), (rd/100, RED2)])
    return c

def f11():
    c = new(1010)
    # 두 장면
    for k, (nm, trunk, light_n, dark_n) in enumerate((('산업화 이전', '#E9E3D5', 9, 1), ('공장 그을음이 심할 때', '#3B3B3B', 2, 8))):
        x = 40 + k*790
        c.rect(x, 40, 730, 430, fc='#DDEBF7', ec='none', r=22)
        c.rect(x+200, 40, 330, 430, fc=trunk, ec='none', r=0); c.rect(x+200, 40, 330, 430, fc='none', ec=INK, lw=3, r=0)
        random.seed(3+k); pts = []
        while len(pts) < 10:
            px, py = random.randint(x+250, x+480), random.randint(185, 435)
            if all(math.hypot(px-a, py-b) > 72 for a, b in pts): pts.append((px, py))
        cols = [(PANEL if k == 0 else '#EDE7D8')]*light_n + ['#2C2C2C']*dark_n; random.shuffle(cols)
        for (px, py), col in zip(pts, cols): moth(c, px, py, 1.0, col, ec=INK if col != '#2C2C2C' else '#8A8A8A')
        chip(c, x+80, 56, 570, 66, nm, 'white', INK, 34, ec=EDGE)
    # 표 + 막대
    colw = [430, 260, 260]; x = 40; hh = 96
    cx = x
    for k, h in enumerate(('시기', '밝은색 나방의\n비율', '어두운색 나방의\n비율')):
        chip(c, cx, 500, colw[k], hh, h, [GRAY, '#9A8F78', '#2C2C2C'][k], 'white', 32); cx += colw[k] + 8
    bx = cx + 6; bw = 1560 - bx
    chip(c, bx, 500, bw, hh, '나방 100마리 중 비율', BLUE, 'white', 32)
    for r, (nm, a, b) in enumerate((('산업화 이전', 90, 10), ('공장 그을음이 심할 때', 20, 80), ('대기오염을 줄인 뒤', 70, 30))):
        y = 612 + r*130; cx = x; assert a + b == 100
        for k, s in enumerate((nm, f'{a} %', f'{b} %')):
            c.rect(cx, y, colw[k], 112, fc=LGRAY, ec='none', r=14); c.text(cx+colw[k]/2, y+57, s, 34, INK); cx += colw[k] + 8
        bar(c, bx, y+22, bw, 68, [(a/100, '#EDE7D8'), (b/100, '#2C2C2C')])
    return c

def f12():
    c = new(870)
    cw = 490; xs = [40, 555, 1070]; top = 40; hcard = 790
    tint = [LGREEN, LBLUE, LYEL]; edge = [GREEN, BLUE, YEL]
    titles = ['유전적 다양성', '종 다양성', '생태계 다양성']; subs = ['같은 종 안의 유전자 차이', '종의 수와 개체 수 비율', '서로 다른 생태계']
    for k in range(3):
        box(c, xs[k], top, cw, hcard, fc=tint[k], ec=edge[k], lw=4, r=26)
        chip(c, xs[k]+25, top+22, cw-50, 76, titles[k], [GREEN, BLUE, '#B07F0A'][k], 'white', 36)
        chip(c, xs[k]+25, top+110, cw-50, 64, subs[k], 'white', INK, 32)
    # 1: 사과, 무당벌레
    x = xs[0]
    for dx, col, c2, nm in ((95, '#C0392B', None, '홍로'), (245, '#E07B5B', YEL, '부사'), (395, '#9CCB4A', None, '아오리')):
        apple(c, x+dx, 290, 56, col, c2); chip(c, x+dx-68, 365, 136, 62, nm, 'white', INK, 32)
    c.rect(x+25, 460, cw-50, 190, fc='white', ec='none', r=20)
    for dx, sp, col in ((95, [(-16, -6), (14, -10), (-6, 16)], RED2), (245, [(-18, 0), (0, -14), (18, 4), (4, 18)], YEL), (395, [], '#3A3A3A')): ladybug(c, x+dx, 540, 1.15, sp, col)
    chip(c, x+45, 590, cw-90, 0+0 or 0, '', LGRAY) if False else None
    chip(c, x+45, 665, cw-90, 70, '무당벌레의 여러 무늬', 'white', INK, 32, ec=EDGE)
    # 2: 공원
    x = xs[1]
    c.rect(x+25, 200, cw-50, 600, fc='white', ec='none', r=20)
    pine(c, x+90, 365, 0.65); cherry(c, x+245, 365, 0.85); bird(c, x+395, 310, 0.95)
    for dx, nm in ((90, '소나무'), (245, '벚나무'), (395, '참새')): chip(c, x+dx-66, 385, 132, 60, nm, LBLUE, INK, 32)
    ant(c, x+130, 505, 1.1); grass(c, x+345, 550, 1.2)
    for dx, nm in ((130, '개미'), (345, '잔디')): chip(c, x+dx-66, 580, 132, 60, nm, LBLUE, INK, 32)
    chip(c, x+45, 660, cw-90, 120, '종의 수가 많고\n각 종의 개체 수 비율이\n고를수록 높다', LBLUE, INK, 32) if False else chip(c, x+45, 665, cw-90, 110, '종이 많고 각 종의 개체\n수 비율이 고를수록 높다', LBLUE, INK, 32)
    # 3: 생태계
    x = xs[2]
    for r, nm in enumerate(('숲', '갯벌', '사막')):
        y = 200 + r*200
        c.rect(x+25, y, cw-50, 185, fc='white', ec='none', r=20)
        sx, sy, sw, sh = x+45, y+15, 300, 155
        if nm == '숲':
            c.rect(sx, sy, sw, sh, fc='#CDE8F8', ec='none', r=14); c.rect(sx, sy+sh-34, sw, 34, fc='#6DB36F', ec='none', r=0)
            tree(c, sx+90, sy+sh-10, 0.9); tree(c, sx+210, sy+sh-10, 0.75, DKGREEN)
        elif nm == '갯벌':
            c.rect(sx, sy, sw, sh, fc='#CDE8F8', ec='none', r=14); c.rect(sx, sy+60, sw, 36, fc=SEA, ec='none', r=0); c.rect(sx, sy+96, sw, sh-96, fc='#8B6B4E', ec='none', r=0)
            for dx in (40, 120, 210): c.line([(sx+dx, sy+120), (sx+dx+40, sy+120)], '#6E533B', 6)
        else:
            c.rect(sx, sy, sw, sh, fc='#FBE9C4', ec='none', r=14); sun(c, sx+230, sy+50, 22)
            c.poly([(sx, sy+sh), (sx+90, sy+70), (sx+190, sy+sh)], fc=SAND); c.poly([(sx+110, sy+sh), (sx+220, sy+95), (sx+sw, sy+sh)], fc='#E5CD8F')
        chip(c, x+365, y+62, 100, 62, nm, '#FFE9A6', INK, 32)
    chip(c, x+45, 790-0, 0, 0, '', LGRAY) if False else None
    return c

def f13():
    c = new(1090)
    # 장면
    c.rect(40, 30, 1520, 400, fc='#DDEBF7', ec='none', r=24)
    c.rect(40, 200, 1520, 230, fc=SEA, ec='none', r=0)
    c.rect(40, 150, 210, 280, fc='#B8BDC4', ec='#7C8591', lw=3, r=0)
    for yy in (200, 250, 300, 350): c.line([(40, yy), (250, yy)], '#7C8591', 3)
    c.rect(1340, 150, 220, 280, fc='#8B6B4E', ec='none', r=0)
    # 하수 배관
    c.rect(1310, 175, 120, 44, fc=GRAY, ec='none', r=0); c.poly([(1310, 220), (1190, 300), (1330, 300), (1330, 220)], fc='#8A7248')
    # 물고기
    fish(c, 470, 330, 0.9, ORANGE); fish(c, 560, 280, 0.8, ORANGE)
    fish(c, 880, 300, 1.7, '#4A5A70', flip=-1); c.poly([(780, 292), (800, 308), (780, 316), (800, 322)], fc='white')
    # 낚싯대(사람 없음)
    c.line([(1100, 110), (1000, 40)], BROWN, 8) if False else None
    c.line([(1450, 150), (1350, 60), (1210, 40)], BROWN, 7); c.line([(1210, 40), (1210, 250)], INK, 3); c.circ(1210, 262, 9, fc=INK)
    # 이름표
    chip(c, 60, 46, 260, 64, '서식지 파괴', 'white', INK, 32, ec=EDGE); chip(c, 640, 46, 190, 64, '외래종', 'white', INK, 32, ec=EDGE)
    chip(c, 1040, 340, 210, 64, '환경 오염', 'white', INK, 32, ec=EDGE); chip(c, 1330, 355, 210, 64, '남획', 'white', INK, 32, ec=EDGE)
    chip(c, 330, 345, 100, 0+60, '토종', LORANGE, INK, 32)
    chip(c, 760, 355, 0+210, 64, '큰입배스', LGRAY, INK, 32) if False else None
    rows = [['서식지 파괴·단편화', '숲 벌채, 도로 건설', '살 곳이 줄고 집단이 고립됨'], ['남획', '지나친 사냥과 어획', '개체 수가 회복되지 못해 줄어듦'],
            ['외래종', '큰입배스, 황소개구리', '토종 생물이 먹히거나\n경쟁에서 밀림'], ['환경 오염', '생활 하수, 기름 유출', '오염에 약한 생물이 줄어듦'], ['기후 변화', '지구 온난화', '알맞은 서식지가 달라져\n산호 백화 등이 일어남']]
    fills = [[LORANGE, LGRAY, LGRAY] for _ in rows]
    table(c, 40, 460, [350, 450, 706], [84, 84, 100, 84, 100], ['원인', '사례', '생물다양성에 미치는 영향'], rows, hfc=[ORANGE, GRAY, BLUE], fills=fills, size=32, hh=70)
    return c

def f14():
    c = new(900)
    rows = [('서식지 파괴·단편화', '보호 구역 지정,\n생태 통로 설치', '국립공원,\n도로 위 동물 이동 통로'), ('남획·불법 거래', '포획 금지,\n국제 거래 규제', '멸종 위기 야생생물 보호법,\n사이테스'),
            ('외래종', '반입 관리, 함부로\n풀어놓지 않기, 제거', '큰입배스·황소개구리 관리'), ('멸종 위험이 커진 종', '복원 사업, 종자 은행', '지리산 반달가슴곰 복원,\n씨앗 보관'), ('오염·기후 변화', '오염 물질과\n온실가스 줄이기', '일회용품 줄이기, 재활용')]
    xs = [40, 475, 1055]; ws = [340, 520, 505]
    for k, (h, col) in enumerate((('감소 원인', ORANGE), ('보전 방법', GREEN), ('예', GRAY))): chip(c, xs[k], 30, ws[k], 70, h, col, 'white', 34)
    for r, (a, b, d) in enumerate(rows):
        y = 125 + r*150
        chip(c, xs[0], y, ws[0], 130, a, LORANGE, INK, 32) if '\n' not in a else chip(c, xs[0], y, ws[0], 130, a, LORANGE, INK, 32)
        c.arrow((xs[0]+ws[0]+10, y+65), (xs[1]-8, y+65), GRAY, 8, 28, 24)
        chip(c, xs[1], y, ws[1], 130, b, LGREEN, INK, 32)
        chip(c, xs[2], y, ws[2], 130, d, LGRAY, INK, 32)
    return c
