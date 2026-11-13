# -*- coding: utf-8 -*-
"""U01 그림 1~7 (FG-IGEO-01~07)"""
from figlib import *
import math

W_ = 1600

def trilobite(c, x, y, s=1.0, col='#6E5B45'):
    ell(c, x, y, 78*s, 40*s, fc=col)
    for k in (-1, 0, 1): c.line([(x+k*16*s, y-18*s), (x+k*16*s, y+18*s)], ROCK1, 3)
    ell(c, x-34*s, y, 20*s, 34*s, fc=col)
def ammonite(c, x, y, s=1.0, col='#7A6A4F'):
    spiral(c, x, y, 3*s, 26*s, 2.3, col, 7*s)
def nummulite(c, x, y, s=1.0, col='#8A7A56'):
    c.circ(x, y, 20*s, fc=col); c.circ(x, y, 11*s, fc=ROCK3); c.circ(x, y, 5*s, fc=col)
def coral(c, x, by, s=1.0, col='#E96A5B'):
    for dx, h in ((-26, 70), (0, 100), (26, 60)):
        c.line([(x+dx*s, by), (x+dx*s*1.3, by-h*s)], col, 11*s)
        c.line([(x+dx*s*1.15, by-h*s*0.6), (x+dx*s*1.15+16*s, by-h*s*0.85)], col, 9*s)
    c.circ(x, by, 9*s, fc=col)
def fern(c, x, by, s=1.0, col=GREEN):
    c.line([(x, by), (x+6*s, by-110*s)], DKGREEN, 6*s)
    for k in range(6):
        yy = by - 12*s - k*17*s; ln = (38 - k*4.5)*s
        c.line([(x+k*1*s, yy), (x-ln, yy-14*s)], col, 6*s); c.line([(x+k*1*s, yy), (x+ln, yy-14*s)], col, 6*s)

def f01():
    c = new(1240)
    # 절벽 단면
    x0, x1 = 50, 700
    c.rect(x0, 120, x1-x0, 700, fc=ROCK1, ec='none', r=0)
    bands = [(120, 340, ROCK3), (340, 580, ROCK2), (580, 820, ROCK1)]
    for y0, y1, col in bands: c.rect(x0, y0, x1-x0, y1-y0, fc=col, ec='none', r=0)
    for y in (340, 580): c.line([(x0, y), (x1, y)], '#7A6E5A', 4, '--')
    c.rect(x0, 100, x1-x0, 26, fc=GREEN, ec='none', r=0)
    for x in (140, 330, 520, 640): nummulite(c, x, 230, 1.0)
    for x, y in ((210, 450), (420, 480), (600, 430)): ammonite(c, x, y, 1.15)
    for x, y in ((130, 690), (330, 720), (540, 680), (630, 760)): trilobite(c, x, y, 1.1)
    # 오른쪽 설명 칸
    rows = [(230, '화폐석', '신생대의 지층'), (460, '암모나이트', '중생대의 지층'), (700, '삼엽충', '고생대의 지층')]
    for cy, name, era in rows:
        c.arrow((705, cy), (770, cy), GRAY, 8, 26, 24)
        chip(c, 780, cy-34, 230, 68, name, 'white', INK, 34, ec=EDGE)
        chip(c, 1025, cy-34, 215, 68, '표준 화석', PURPLE, 'white', 32)
        c.arrow((1248, cy), (1290, cy), GRAY, 8, 26, 24)
        chip(c, 1298, cy-34, 262, 68, era, LPURPLE, INK, 34)
    # 시상 화석
    c.line([(40, 880), (1560, 880)], EDGE, 4, '--')
    c.rect(40, 905, 1520, 300, fc=LTEAL, ec='none', r=24)
    for cy, name, env, icon in [(980, '산호', '따뜻하고 얕은 바다', 'c'), (1125, '고사리', '따뜻하고 습한 육지', 'f')]:
        c.circ(150, cy, 62, fc='white')
        (coral(c, 150, cy+36, 0.62) if icon == 'c' else fern(c, 150, cy+40, 0.62))
        chip(c, 250, cy-34, 250, 68, name, 'white', INK, 34, ec=EDGE)
        chip(c, 520, cy-34, 230, 68, '시상 화석', TEAL, 'white', 32)
        c.arrow((760, cy), (840, cy), GRAY, 8, 26, 24)
        chip(c, 850, cy-34, 520, 68, env, 'white', INK, 34, ec=EDGE)
    return c

def f02():
    c = new(1100)
    L, R = 50, 1550; sc = (R-L)/46.0
    spans = [('선캄브리아시대', 46, 5.4, '#8FA0B8'), ('고생대', 5.4, 2.5, GREEN), ('중생대', 2.5, 0.66, TEAL), ('신생대', 0.66, 0, ORANGE)]
    xs = []
    for name, a, b, col in spans:
        xa, xb = L+(46-a)*sc, L+(46-b)*sc
        c.rect(xa, 140, xb-xa, 130, fc=col, ec='white', lw=3, r=0); xs.append((xa, xb, name, col))
    tx(c, (xs[0][0]+xs[0][1])/2, 205, '선캄브리아시대', 40, 'white')
    tx(c, L+10, 100, '약 46억 년 전', 32, INK, 'left'); tx(c, R-10, 100, '현재', 32, INK, 'right')
    # 작은 구간 표시선 + 칸
    for k, (cy, txt) in enumerate([(340, '고생대'), (420, '중생대'), (500, '신생대')]):
        xa, xb, name, col = xs[k+1]; xm = (xa+xb)/2
        c.line([(xm, 272), (xm, cy), (1100, cy)], col, 5)
        chip(c, 700, cy-33, 400, 66, {'고생대': '고생대  5억 4000만 년 전', '중생대': '중생대  2억 5000만 년 전', '신생대': '신생대  6600만 년 전'}[txt], col, 'white', 32)
    # 시계
    cx, cy, r = 400, 800, 210
    c.circ(cx, cy, r+12, fc='white', ec=INK, lw=6)
    hrs = 21.18
    wedge(c, cx, cy, r, 270, 270+15*hrs, fc='#8FA0B8')
    a1 = 270+15*hrs
    d1 = (5.4-2.5)/46*360; d2 = (2.5-0.66)/46*360; d3 = 0.66/46*360
    wedge(c, cx, cy, r, a1, a1+d1, fc=GREEN); wedge(c, cx, cy, r, a1+d1, a1+d1+d2, fc=TEAL); wedge(c, cx, cy, r, a1+d1+d2, 270+360, fc=ORANGE)
    for h in range(24):
        a = math.radians(270+15*h); L1 = 26 if h % 3 == 0 else 14
        c.line([(cx+(r+12)*math.cos(a), cy+(r+12)*math.sin(a)), (cx+(r+12-L1)*math.cos(a), cy+(r+12-L1)*math.sin(a))], 'white' if h != 21 else INK, 5)
    c.circ(cx, cy, 14, fc='white')
    # 21시 표시
    a = math.radians(a1)
    c.line([(cx, cy), (cx+(r+60)*math.cos(a), cy+(r+60)*math.sin(a))], INK, 6)
    chip(c, cx+(r+70)*math.cos(a)-95, cy+(r+70)*math.sin(a)-34, 100, 62, '21시', INK, 'white', 34)
    tx(c, cx, cy-r-48, '24시', 34, INK)
    # 설명 칸(문장 없이)
    c.rect(760, 640, 790, 130, fc=LGRAY, ec='none', r=20)
    c.rect(790, 678, 54, 54, fc='#8FA0B8', ec='none', r=10)
    tx(c, 870, 705, '선캄브리아시대', 36, INK, 'left'); tx(c, 1180, 705, '→ 21시가 넘어서 끝', 36, INK, 'left')
    c.rect(760, 800, 790, 170, fc=LGRAY, ec='none', r=20)
    for k, col in enumerate([GREEN, TEAL, ORANGE]): c.rect(790+k*20, 838, 54, 54, fc=col, ec='white', lw=2, r=6)
    tx(c, 900, 865, '고생대·중생대·신생대', 36, INK, 'left')
    tx(c, 900, 925, '합쳐도 마지막 3시간이 안 됨', 36, INK, 'left')
    return c

def mini_map(c, x, y, w, h, kind):
    c.rect(x, y, w, h, fc=SEA, ec='none', r=14)
    L = '#8BBF6B'
    def blob(pts): c.poly([(x+px*w, y+py*h) for px, py in pts], fc=L)
    if kind == 0:
        blob([(.12, .3), (.3, .22), (.38, .4), (.2, .5)]); blob([(.55, .55), (.75, .5), (.82, .72), (.6, .8)]); blob([(.62, .18), (.8, .15), (.85, .3), (.66, .32)])
        for px, py in ((.45, .3), (.4, .68)): c.circ(x+px*w, y+py*h, 10, fc=L)
    elif kind == 1:
        blob([(.2, .2), (.55, .1), (.82, .25), (.78, .6), (.55, .88), (.3, .75), (.15, .5)])
    elif kind == 2:
        blob([(.08, .25), (.4, .15), (.45, .5), (.38, .85), (.15, .7)]); blob([(.58, .12), (.88, .22), (.92, .6), (.7, .88), (.55, .5)])
    else:
        blob([(.05, .2), (.22, .12), (.3, .4), (.2, .7), (.1, .45)]); blob([(.32, .15), (.55, .1), (.6, .5), (.5, .85), (.4, .6)])
        blob([(.64, .22), (.92, .2), (.9, .55), (.7, .5)]); blob([(.74, .7), (.9, .68), (.9, .88), (.76, .86)])

def f03():
    c = new(930)
    cols = [('선캄브리아시대', '#8FA0B8', '뜨거웠다가\n점차 식음', '대륙이 만들어지고\n움직임', '세균, 남세균'),
            ('고생대', GREEN, '대체로 온난\n후기 남반구 빙하', '말에 모든 대륙이\n모여 판게아 형성', '삼엽충, 어류,\n양서류, 양치식물'),
            ('중생대', TEAL, '대체로 온난\n극지방 빙하 거의 없음', '판게아가 갈라지며\n대서양이 생김', '공룡, 암모나이트,\n겉씨식물'),
            ('신생대', ORANGE, '점점 한랭\n후기 빙하기 반복', '현재와 비슷한\n수륙 분포', '포유류, 속씨식물,\n인류')]
    cw = 335; x0 = 215; gap = 12
    chip(c, 40, 160, 160, 100, '기후', LGRAY, INK, 32); chip(c, 40, 270, 160, 190, '수륙\n분포', LGRAY, INK, 32)
    chip(c, 40, 472, 160, 100, '수륙 분포\n설명', LGRAY, INK, 32) if False else None
    chip(c, 40, 590, 160, 100, '대표\n생물', LGRAY, INK, 32)
    for k, (era, col, cl, ld, lf) in enumerate(cols):
        x = x0 + k*(cw+gap)
        chip(c, x, 50, cw, 78, era, col, 'white', 34 if k else 32)
        c.rect(x, 140, cw, 120, fc=LORANGE if k != 3 else LBLUE, ec='none', r=14)
        tx(c, x+cw/2, 200, cl, 32, INK, maxw=cw-16)
        mini_map(c, x, 270, cw, 190, k)
        if k == 1: chip(c, x+cw/2-75, 340, 150, 56, '판게아', 'white', INK, 32)
        if k == 2: chip(c, x+cw/2-60, 396, 120, 52, '대서양', 'white', INK, 32) if False else chip(c, x+cw/2-65, 400, 130, 52, '대서양', 'white', TEAL, 32)
        c.rect(x, 472, cw, 100, fc=LGRAY, ec='none', r=14); tx(c, x+cw/2, 523, ld, 32, INK, maxw=cw-16)
        c.rect(x, 590, cw, 100, fc=LGREEN, ec='none', r=14); tx(c, x+cw/2, 641, lf, 32, INK, maxw=cw-16)
    c.line([(40, 735), (1560, 735)], EDGE, 4, '--')
    steps = ['남세균(광합성)', '산소 증가', '오존층 형성', '육상 진출']
    sw = 310
    for k, s in enumerate(steps):
        x = 60 + k*(sw+88)
        chip(c, x, 790, sw, 84, s, LTEAL if k < 3 else TEAL, INK if k < 3 else 'white', 34, ec=TEAL)
        if k < 3: c.arrow((x+sw+8, 832), (x+sw+78, 832), TEAL, 9, 30, 26)
    return c

def f04():
    c = new(1100)
    hdr = [(40, 100, ''), ]
    rows = [('산소 증가\n오존층 형성', '육지로 진출', '고생대', 'o2'), ('따뜻하고 습한 기후', '양치식물이 울창한 숲\n(석탄이 됨)', '고생대 석탄기', 'sun'),
            ('대륙의 분리', '생물 집단이 격리되어\n독자적으로 변함', '중생대 이후', 'split'), ('기후 한랭화(빙하기)', '추위에 알맞은\n포유류가 번성함', '신생대', 'snow')]
    chip(c, 190, 50, 440, 64, '환경 변화', ORANGE, 'white', 34); chip(c, 760, 50, 470, 64, '생물에 나타난 변화', GREEN, 'white', 34); chip(c, 1260, 50, 300, 64, '시대의 예', GRAY, 'white', 34)
    for k, (cause, eff, era, ic) in enumerate(rows):
        y = 150 + k*235; cy = y + 100
        c.rect(40, y, 1520, 200, fc=PANEL, ec=EDGE, lw=3, r=24)
        c.circ(105, cy, 50, fc=LORANGE)
        if ic == 'o2':
            for dx, dy, r_ in ((-14, 8, 14), (8, -14, 11), (14, 14, 9)): c.circ(105+dx, cy+dy, r_, fc=SKY)
        elif ic == 'sun': sun(c, 105, cy, 20)
        elif ic == 'split':
            c.poly([(70, cy-20), (100, cy-30), (98, cy+30), (72, cy+24)], fc='#8BBF6B'); c.poly([(112, cy-28), (142, cy-14), (138, cy+26), (110, cy+30)], fc='#8BBF6B')
        else:
            for a in (0, 60, 120): c.line([(105+30*math.cos(math.radians(a)), cy+30*math.sin(math.radians(a))), (105-30*math.cos(math.radians(a)), cy-30*math.sin(math.radians(a)))], SKY, 7)
        chip(c, 190, cy-62, 440, 124, cause, LORANGE, INK, 34)
        c.arrow((640, cy), (750, cy), GRAY, 12, 40, 34)
        chip(c, 760, cy-62, 470, 124, eff, LGREEN, INK, 34)
        chip(c, 1260, cy-40, 280, 80, era, 'white', INK, 32, ec=EDGE)
    return c

def f05():
    c = new(960)
    L, R = 120, 1520; sc = (R-L)/5.4
    X = lambda m: R - m*sc
    ext = [(4.4, '오르도비스기 말', '85 %', 'up'), (3.7, '데본기 후기', '75 %', 'down'), (2.5, '페름기 말', '90 % 이상', 'up'),
           (2.0, '트라이아스기 말', '80 %', 'down'), (0.66, '백악기 말', '75 %', 'up')]
    top, ax_y = 250, 640
    c.rect(L-10, top-40, R-L+30, ax_y-top+40, fc='#F6F8FC', ec='none', r=0)
    def lv(x): return 450 - (x-L)/(R-L)*150
    cur = [(L, lv(L))]
    pcv = {4.4: 85, 3.7: 75, 2.5: 90, 2.0: 80, 0.66: 75}
    for m_ in sorted(pcv, reverse=True):
        xe = X(m_); cur += [(xe-60, lv(xe-60)), (xe, lv(xe)+pcv[m_]*1.9), (xe+70, lv(xe+70)+10)]
    cur.append((R, lv(R))); cur.sort()
    for m, nm, pc, pos in ext: c.line([(X(m), top-30), (X(m), ax_y)], RED2, 4, '--')
    c.line(cur, BLUE, 9)
    axes(c, L-10, ax_y, R+30, top-60)
    tx(c, L, ax_y+44, '약 5억 4000만 년 전', 32, INK, 'left'); tx(c, R, ax_y+44, '현재', 32, INK, 'right')
    chip(c, 40, 60, 330, 64, '생물의 종류 수', BLUE, 'white', 32)
    c.rect(40, 890, 52, 40, fc=LRED, ec=RED2, lw=3, r=8); tx(c, 110, 910, '해양 생물 종의 감소(추정)', 32, INK, 'left')
    for m, nm, pc, pos in ext:
        xe = X(m)
        if pos == 'up':
            chip(c, min(max(xe-150, 400), 1260), 60, 300, 120, nm + '\n' + pc, LRED, INK, 32, ec=RED2)
            c.line([(xe, 180), (xe, top-30)], RED2, 4)
        else:
            chip(c, xe-150, 760, 300, 120, nm + '\n' + pc, LRED, INK, 32, ec=RED2)
            c.line([(xe, ax_y+4), (xe, 760)], RED2, 4)
    return c

def f06():
    c = new(1000)
    chip(c, 40, 40, 440, 64, '가설', GRAY, 'white', 34); chip(c, 510, 40, 520, 64, '지지하는 증거', GREEN, 'white', 34); chip(c, 1060, 40, 500, 64, '설명하기 어려운 점', ORANGE, 'white', 34)
    rows = [('소행성 충돌', '경계층에 이리듐이 많음\n큰 충돌 구덩이가 있음', '충돌 전부터 줄어들던\n생물이 있음', 'ast'),
            ('대규모\n화산 폭발', '넓게 분포한 용암 지대\n이산화 탄소 증가에 따른\n기후 변화', '화산 활동이 오래 이어져\n갑작스러운 멸종 속도를\n설명하기 어려움', 'vol'),
            ('기후·해수면 변화,\n해양 산소 감소', '해양 생물이 줄어든 시기의\n산소 부족 흔적(검은 퇴적층)', '육상 생물의 멸종까지\n설명하기 어려움', 'oxy')]
    for k, (h, ev, hard, ic) in enumerate(rows):
        y = 130 + k*285; h_ = 255
        c.rect(40, y, 1520, h_, fc=PANEL, ec=EDGE, lw=3, r=24)
        cx, cy = 120, y+h_/2
        c.circ(cx, cy, 62, fc='white')
        if ic == 'ast':
            c.circ(cx+8, cy+10, 30, fc='#8A7A66'); c.line([(cx-50, cy-50), (cx-12, cy-12)], ORANGE, 12); c.line([(cx-34, cy-52), (cx-6, cy-24)], YEL, 8)
        elif ic == 'vol':
            c.poly([(cx-50, cy+44), (cx-12, cy-24), (cx+12, cy-24), (cx+50, cy+44)], fc='#8A5A44'); flame(c, cx, cy-20, 0.7)
        else:
            c.rect(cx-46, cy+4, 92, 44, fc=SKY, ec='none'); c.rect(cx-46, cy+30, 92, 18, fc='#2B2F3A', ec='none')
            for dx in (-24, 4, 28): c.circ(cx+dx, cy-14, 9, fc=SKY)
        chip(c, 205, y+25, 285, h_-50, h, 'white', INK, 34, ec=EDGE)
        chip(c, 510, y+25, 520, h_-50, ev, LGREEN, INK, 34)
        chip(c, 1060, y+25, 460, h_-50, hard, LORANGE, INK, 34)
    return c

def f07():
    c = new(1100)
    # 곡선: 대멸종 전 → 직후 → 회복 후
    L, R = 120, 1540; top, ax_y = 120, 520
    c.rect(L, top, R-L, ax_y-top, fc='#F6F8FC', ec='none')
    xe = 600
    pts = [(L+10, 280), (L+200, 260), (xe-30, 250), (xe, 460), (xe+120, 470), (xe+300, 430), (xe+600, 330), (xe+850, 268), (R-20, 258)]
    c.line([(xe, top), (xe, ax_y)], RED2, 4, '--')
    c.line(pts, BLUE, 10)
    axes(c, L, ax_y, R+10, top-30)
    chip(c, 150, ax_y+25, 300, 64, '대멸종 전', LGRAY, INK, 34); chip(c, xe-90, ax_y+25, 300, 64, '직후', LRED, INK, 34, ec=RED2); chip(c, 1000, ax_y+25, 300, 64, '회복 후', LGREEN, INK, 34)
    chip(c, L+20, top+20, 330, 62, '생물의 종류 수', BLUE, 'white', 32)
    chip(c, xe+20, top+20, 240, 62, '대멸종', RED2, 'white', 34)
    # 아래 표
    chip(c, 40, 650, 330, 64, '대멸종', GRAY, 'white', 34); chip(c, 400, 650, 560, 64, '크게 줄어든 생물', ORANGE, 'white', 34); chip(c, 1060, 650, 500, 64, '이후 번성한 생물', GREEN, 'white', 34)
    for k, (a, b, d) in enumerate([('페름기 말', '삼엽충 등\n고생대의 해양 생물', '파충류(중생대)'), ('백악기 말', '공룡, 암모나이트', '포유류(신생대)')]):
        y = 735 + k*170
        c.rect(30, y, 1540, 150, fc=PANEL, ec=EDGE, lw=3, r=22)
        chip(c, 50, y+35, 310, 80, a, 'white', INK, 34, ec=EDGE); chip(c, 400, y+22, 560, 106, b, LORANGE, INK, 34)
        c.arrow((970, y+75), (1050, y+75), GRAY, 10, 34, 30)
        chip(c, 1060, y+35, 480, 80, d, LGREEN, INK, 34)
    return c
