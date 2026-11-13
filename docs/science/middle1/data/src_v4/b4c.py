# -*- coding: utf-8 -*-
from b4b import *

DK = '#7A8594'; LT = '#F1F3F6'

def phase(c, x, y, r, mode, k=0.0, z=None):
    # mode: new, first(right lit), full, last(left lit), waning gibbous with terminator k
    c.circ(x, y, r, fc=DK if mode != 'full' else LT, ec='#6B7C93', lw=4)
    if mode == 'first':
        c.poly(arcpts(x, y, r-1, -90, 90, 40), fc=LT, ec='none')
    elif mode == 'last':
        c.poly(arcpts(x, y, r-1, 90, 270, 40), fc=LT, ec='none')
    elif mode == 'wgib':
        c.circ(x, y, r, fc=LT, ec='#6B7C93', lw=4)
        pts = arcpts(x, y, r-1, -90, 90, 40)
        pts += [(x+k*r*math.cos(math.radians(a)), y+r*math.sin(math.radians(a))) for a in range(90, -91, -6)]
        c.poly(pts, fc=DK, ec='none')
    if mode != 'new':
        for dx, dy, rr in [(-.3, -.2, .16), (.3, .15, .2), (-.1, .45, .11)]:
            c.circ(x+dx*r, y+dy*r, rr*r, fc='#C9CED6', ec='none', alpha=.55)

def sun11():
    c = Canvas()
    c.rect(40, 40, 800, 1120, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    cx, cy, R = 480, 600, 290
    c.circ(cx, cy, R, fc='none', ec='#9AA8BC', lw=4, ls='--') if False else None
    c.line([(cx+R*math.cos(math.radians(a)), cy+R*math.sin(math.radians(a))) for a in range(0, 361, 4)], c='#9AA8BC', lw=4, ls='--')
    for yy in (480, 600, 720): c.arrow((60, yy), (130, yy), c=ORANGE, lw=6, hw=18, hl=20)
    c.text(110, 400, '태양 빛', size=36, color=ORANGE)
    earth(c, cx, cy, 68)
    c.poly(arcpts(cx, cy, 66, -90, 90, 30), fc='#1F3556', ec='none', alpha=.35)
    pos = [(180, '삭', 'new'), (90, '상현', 'first'), (0, '보름', 'full'), (-90, '하현', 'last')]
    lp = {180: (cx-R, cy-70, 'c'), 90: (cx+120, cy+R, 'l'), 0: (cx+R, cy-70, 'c'), -90: (cx+120, cy-R, 'l')}
    for a, nm, md in pos:
        mx, my = cx+R*math.cos(math.radians(a)), cy+R*math.sin(math.radians(a))
        phase(c, mx, my, 44, md if md != 'new' else 'first', 0) if False else None
        c.circ(mx, my, 44, fc=DK, ec='#6B7C93', lw=4)
        if md == 'new': pass
        else: c.poly(arcpts(mx, my, 43, 90, 270, 30), fc=LT, ec='none') if md in ('first', 'full', 'last') else None
        if md == 'full': c.circ(mx, my, 44, fc=LT, ec='#6B7C93', lw=4) if False else None
        lx, ly, _ = lp[a]
        c.rect(lx-len(nm)*20-12, ly-27, len(nm)*40+24, 54, fc='#EEF3FA', ec='none', z=40)
        c.text(lx, ly, nm, size=36, color=BLUE)
    ap = arcpts(cx, cy, R, 158, 126, 20)
    c.line(ap[:-1], c=GRAY, lw=7)
    c.arrow(ap[-2], ap[-1], c=GRAY, lw=7, hw=22, hl=24)
    c.text(cx, 1090, '북극 위에서 본 모습', size=34, color=GRAY)
    cards = [('삭', 'new', '음력 1일', '낮(해와 함께)'), ('상현달', 'first', '음력 7일', '저녁 6시 무렵'), ('보름달', 'full', '음력 15일', '한밤중'), ('하현달', 'last', '음력 22일', '새벽 6시 무렵')]
    for i, (t, md, d, h) in enumerate(cards):
        x = 860+(i % 2)*360; y = 40+(i//2)*570
        c.rect(x, y, 340, 550, fc='white', ec=BLUE, lw=5, r=26)
        c.text(x+170, y+52, t, size=42, color=BLUE)
        phase(c, x+170, y+175, 85, md)
        c.text(x+170, y+305, d, size=38, color=INK)
        c.line([(x+30, y+350), (x+310, y+350)], c='#E3E9F1', lw=3)
        c.text(x+170, y+395, '남쪽 하늘에', size=32, color=GRAY); c.text(x+170, y+437, '높이 뜨는 때', size=32, color=GRAY)
        c.rect(x+20, y+470, 300, 62, fc=LYEL, ec=ORANGE, lw=4, r=20)
        c.text(x+170, y+501, h, size=32, color=INK)
    return c

def clock(c, x, y, r, h, m, col=GRAY):
    c.circ(x, y, r, fc='white', ec=col, lw=6)
    for k in range(12):
        a = math.radians(30*k-90)
        c.line([(x+math.cos(a)*(r-16), y+math.sin(a)*(r-16)), (x+math.cos(a)*(r-6), y+math.sin(a)*(r-6))], c=col, lw=4)
    am = math.radians(6*m-90); ah = math.radians(30*(h % 12)+0.5*m-90)
    c.line([(x, y), (x+math.cos(am)*(r-24), y+math.sin(am)*(r-24))], c=RED, lw=6)
    c.line([(x, y), (x+math.cos(ah)*(r-45), y+math.sin(ah)*(r-45))], c=INK, lw=8)
    c.circ(x, y, 7, fc=INK, ec='none')

def sun12():
    c = Canvas()
    spec = [('음력 15일', 18, 0, '오후 6시', '—', 1.0), ('음력 16일', 18, 50, '오후 6시 50분', '50분 늦다', .9), ('음력 17일', 19, 40, '오후 7시 40분', '50분 늦다', .75), ('음력 18일', 20, 30, '오후 8시 30분', '50분 늦다', .55)]
    for i, (d, h, m, tx, dl, k) in enumerate(spec):
        x = 40+i*390; cx = x+182
        card(c, x, 40, 365, 1120, d, BLUE, 'white', tsize=42, th=100)
        c.rect(x+22, 150, 321, 330, fc='#E7EEF8', ec='none', r=20)
        hz = 430
        c.rect(x+22, hz, 321, 50, fc='#8AA080', ec='none')
        c.rect(x+22, 440, 321, 40, fc='#8AA080', ec='none', r=20)
        phase(c, cx, hz-62, 90, 'wgib', k) if i else phase(c, cx, hz-62, 90, 'full')
        c.rect(x+22, hz-2, 321, 60, fc='#8AA080', ec='none') if False else None
        c.text(x+36, 188, '동쪽', size=32, color=GRAY, ha='left')
        c.text(cx, 540, '달이 뜨는 시각', size=34, color=GRAY)
        clock(c, cx, 700, 110, h, m, BLUE)
        c.rect(x+30, 840, 305, 78, fc=LBLUE, ec=BLUE, lw=4, r=22)
        c.text(cx, 879, tx, size=36, color=BLUE)
        c.text(cx, 985, '전날과 비교', size=32, color=GRAY)
        c.rect(x+30, 1030, 305, 90, fc=LRED if dl != '—' else LGRAY, ec=RED if dl != '—' else GRAY, lw=4, r=22)
        c.text(cx, 1075, dl, size=40, color=RED if dl != '—' else GRAY)
    return c

def sphere(c, x, y, r, kind):
    if kind == 'sun':
        c.circ(x, y, r, fc=YEL, ec=ORANGE, lw=6)
    elif kind == 'moon':
        c.circ(x, y, r, fc=LT, ec='#6B7C93', lw=4)
    else:
        earth(c, x, y, r)

def lineup(c, y, x0, x1, x2, order, S=1.0, w=1560):
    # order: 'solar' (sun, moon, earth) or 'lunar' (sun, earth, moon)
    sr, er, mr = 95*S, 62*S, 26*S
    sx, mx, ex = x0, x1, x2
    if order == 'solar':
        # penumbra and umbra
        c.poly([(mx, y-mr), (ex-er*0.7, y-er*1.35), (ex-er*0.7, y+er*1.35), (mx, y+mr)], fc='#9AA8BC', ec='none', alpha=.35)
        c.poly([(mx, y-mr), (ex-er, y), (mx, y+mr)], fc='#3C4658', ec='none', alpha=.85)
    else:
        c.poly([(x1+er*0.3, y-er), (x2+mr*3.2, y-mr*2.6), (x2+mr*3.2, y+mr*2.6), (x1+er*0.3, y+er)], fc='#9AA8BC', ec='none', alpha=.35)
        c.poly([(x1, y-er), (x2+mr*3.2, y), (x1, y+er)], fc='#3C4658', ec='none', alpha=.85)
    sphere(c, sx, y, sr, 'sun')
    if order == 'solar':
        sphere(c, mx, y, mr, 'moon'); sphere(c, ex, y, er, 'earth')
        for dy in (-0.7, 0, 0.7): c.arrow((sx+sr+14, y+dy*mr*1.2), (mx-mr-14, y+dy*mr*1.2), c=ORANGE, lw=5, hw=14, hl=16)
    else:
        sphere(c, x1, y, er, 'earth'); sphere(c, x2, y, mr, 'moon')
        for dy in (-0.6, 0, 0.6): c.arrow((sx+sr+14, y+dy*er), (x1-er-18, y+dy*er), c=ORANGE, lw=5, hw=14, hl=16)

def eclipse_views(c, kind):
    # bottom row two cards
    for i in range(2):
        x = 40+i*780
        c.rect(x, 700, 740, 460, fc='white', ec=ORANGE if kind == 'solar' else BLUE, lw=5, r=26)
        col = ORANGE if kind == 'solar' else BLUE
        total = i == 0
        t = ('개기일식' if total else '부분일식') if kind == 'solar' else ('개기월식' if total else '부분월식')
        d = (['태양 전체가', '가려진다'] if total else ['태양 일부가', '가려진다']) if kind == 'solar' else (['달 전체가 그림자에', '들어간다'] if total else ['달 일부가 그림자에', '들어간다'])
        c.text(x+370, 765, t, size=44, color=col)
        cx, cy = x+370, 940
        if kind == 'solar':
            c.circ(cx, cy, 108, fc='#FFE9B0', ec='none', alpha=.8) if total else None
            c.circ(cx, cy, 82, fc=YEL, ec=ORANGE, lw=5)
            if total: c.circ(cx, cy, 82, fc='#2B3445', ec='#2B3445', lw=3)
            else: c.circ(cx+48, cy-10, 76, fc='#2B3445', ec='#2B3445', lw=3)
        else:
            c.circ(cx, cy, 82, fc=LT, ec='#6B7C93', lw=5)
            if total: c.circ(cx, cy, 82, fc='#A44A3A', ec='#6B7C93', lw=5)
            else:
                c.poly(arcpts(cx, cy, 80, -90, 90, 30), fc='#A44A3A', ec='none', alpha=.95)
                c.poly(arcpts(cx, cy, 80, -90, 90, 30), fc='#A44A3A', ec='none', alpha=0)
        if kind == 'solar':
            c.text(x+370, 1100, d[0]+' '+d[1], size=36, color=INK)
        else:
            c.text(x+370, 1070, d[0], size=36, color=INK); c.text(x+370, 1115, d[1], size=36, color=INK)

def sun13():
    c = Canvas()
    c.rect(40, 40, 1520, 620, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    y = 330
    lineup(c, y, 190, 860, 1330, 'solar')
    c.text(190, 190, '태양', size=38, color=ORANGE) if False else None
    c.text(190, 480, '태양', size=38, color=ORANGE)
    c.text(860, 220, '달 (삭)', size=38, color=GRAY)
    c.text(1330, 500, '지구', size=38, color=BLUE)
    c.text(1050, 480, '달의 그림자', size=36, color='#3C4658')
    c.line([(1050, 450), (1050, 345)], c='#3C4658', lw=4) if False else None
    c.text(800, 590, '태양 · 달 · 지구 순서로 일직선', size=36, color=GRAY)
    eclipse_views(c, 'solar')
    return c

def sun14():
    c = Canvas()
    c.rect(40, 40, 1520, 620, fc='#EEF3FA', ec=EDGE, lw=4, r=26)
    y = 330
    lineup(c, y, 190, 840, 1330, 'lunar')
    c.text(190, 480, '태양', size=38, color=ORANGE)
    c.text(840, 480, '지구', size=38, color=BLUE)
    c.text(1330, 210, '달 (보름달)', size=38, color=GRAY)
    c.text(1090, 480, '지구의 그림자', size=36, color='#3C4658')
    c.text(800, 590, '태양 · 지구 · 달 순서로 일직선', size=36, color=GRAY)
    eclipse_views(c, 'lunar')
    return c

def sun15():
    c = Canvas()
    rows = [('일식', ORANGE, 'solar', ['삭', '태양', '일부 지역(좁다)'], 40), ('월식', BLUE, 'lunar', ['보름달', '달', '밤인 지역 어디서나(넓다)'], 610)]
    for t, col, kind, vals, y0 in rows:
        c.rect(40, y0, 960, 550, fc='#EEF3FA', ec=col, lw=5, r=26)
        c.rect(1030, y0, 530, 550, fc='white', ec=col, lw=5, r=26)
        c.text(1295, y0+55, t, size=46, color=col)
        y = y0+260
        S = 0.8
        if kind == 'solar':
            lineup(c, y, 160, 560, 850, 'solar', S)
            c.text(160, y+120, '태양', size=34, color=ORANGE); c.text(560, y-70, '달', size=34, color=GRAY); c.text(850, y+95, '지구', size=34, color=BLUE)
            c.text(700, y+170, '달의 그림자가 지구에 닿는다', size=34, color='#3C4658')
        else:
            lineup(c, y, 160, 560, 850, 'lunar', S)
            c.text(160, y+120, '태양', size=34, color=ORANGE); c.text(560, y+95, '지구', size=34, color=BLUE); c.text(850, y-90, '달', size=34, color=GRAY)
            c.text(700, y+170, '지구의 그림자가 달에 닿는다', size=34, color='#3C4658')
        rr = [('달의 위상', vals[0]), ('가려지는 천체', vals[1]), ('볼 수 있는 곳', vals[2])]
        yy = y0+150
        for lab, v in rr:
            c.text(1060, yy, lab, size=32, color=GRAY, ha='left')
            c.text(1530, yy+52, v, size=38, color=col, ha='right')
            c.line([(1060, yy+92), (1530, yy+92)], c='#CFD8E3', lw=3)
            yy += 125
    return c

FIGS = {'FG-SUN-11': sun11, 'FG-SUN-12': sun12, 'FG-SUN-13': sun13, 'FG-SUN-14': sun14, 'FG-SUN-15': sun15}
