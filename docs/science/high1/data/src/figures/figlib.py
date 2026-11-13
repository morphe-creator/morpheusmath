# -*- coding: utf-8 -*-
"""고1 통합과학2 그림 칸 채우기용 공용 라이브러리 (평면 스타일, matplotlib 바탕 + PIL 글자 오버레이)
 maplib(중1 때 쓰던 개념도 라이브러리)를 그대로 쓰고, 도형·아이콘 보조 함수를 더한다."""
import sys, os, math
sys.path.insert(0, '/workspace/h1s2/concept_map/src')
from maplib import *          # Canvas, W, 색, measure, label_boxes ...
from maplib import Canvas as _Canvas
from matplotlib.patches import Ellipse, Wedge, Arc

OXI = ORANGE; RED_ = BLUE
PURPLE = '#6B4FBB'; TEAL = '#0E8A8A'; YEL = '#F2B01E'; BROWN = '#B5622E'; SAND = '#EBDDB8'; SEA = '#BFE0F5'
LPURPLE = '#E9E3F8'; LTEAL = '#D6F0EE'; LYELLOW = '#FFF1BF'; SKY = '#46B0F2'; PINK = '#F3A6B8'; DKGREEN = '#1F6B3B'
ROCK1 = '#C9B79C'; ROCK2 = '#B3C0A4'; ROCK3 = '#D9C581'; RED2 = '#D63F3F'; LRED = '#FBE0E0'

def ell(c, x, y, w, h, fc=BLUE, ec='none', lw=2, angle=0):
    c.ax.add_patch(Ellipse((x, y), w, h, angle=angle, fc=fc, ec=ec, lw=lw, zorder=c._z()))
def wedge(c, x, y, r, a0, a1, fc=BLUE, ec='none', lw=2, width=None):
    c.ax.add_patch(Wedge((x, y), r, a0, a1, width=width, fc=fc, ec=ec, lw=lw, zorder=c._z()))
def curve(c, pts, col=INK, lw=4, ls='-'): c.line(pts, col, lw, ls)
def spiral(c, cx, cy, r0, r1, turns, col, lw=6, a0=0):
    n = 120; pts = []
    for i in range(n+1):
        t = i/n; a = a0 + turns*2*math.pi*t; r = r0 + (r1-r0)*t
        pts.append((cx + r*math.cos(a), cy + r*math.sin(a)))
    c.line(pts, col, lw)
def bead(c, x, y, r, col, ec='white'): c.circ(x, y, r, fc=col, ec=ec, lw=3)

def chip(c, x, y, w, h, s, fc=LGRAY, tc=INK, size=32, bold=True, ec='none', ha='center'):
    """둥근 칸 + 글자(칸 폭 안에 들어가는지 검사)"""
    c.pill(x, y, w, h, s, fc, tc, size, bold, ec, ha)
    # 폭 검사
    lines = s.split('\n'); mw = max(measure(l, size, bold) for l in lines)
    assert mw <= w - 16, f'칸 폭 초과: {s!r} {mw:.0f}>{w-16}'
    assert len(lines)*size*1.3 <= h + 6, f'칸 높이 초과: {s!r}'

def tx(c, x, y, s, size=32, color=INK, ha='center', va='center', bold=True, maxw=None):
    c.text(x, y, s, size, color, ha, va, bold, maxw)

def box(c, x, y, w, h, fc=PANEL, ec=EDGE, lw=3, r=18): c.rect(x, y, w, h, fc=fc, ec=ec, lw=lw, r=r)

def table(c, x, y, colw, rowh, header, rows, hfc=GREEN, htc='white', fills=None, tcs=None, size=32, hsize=32, gap=8, hh=None, bolds=None):
    """표: header(list) rows(list of list). rowh: int 또는 list. fills[r][k], tcs[r][k] 로 칸 색 지정. 위치 반환(마지막 y)"""
    hh = hh or rowh if isinstance(rowh, int) else (hh or 64)
    cx = x
    for k, h in enumerate(header):
        if h is None: cx += colw[k] + gap; continue
        chip(c, cx, y, colw[k], hh, h, hfc if not isinstance(hfc, list) else hfc[k], htc, hsize); cx += colw[k] + gap
    cy = y + hh + gap
    for r, row in enumerate(rows):
        rh = rowh if isinstance(rowh, int) else rowh[r]
        cx = x
        for k, s in enumerate(row):
            fc = (fills[r][k] if fills and fills[r][k] else LGRAY) if fills else LGRAY
            tc = (tcs[r][k] if tcs and tcs[r][k] else INK) if tcs else INK
            b = True if not bolds else bolds[r][k]
            if s is not None:
                c.rect(cx, cy, colw[k], rh, fc=fc, ec='none', lw=0, r=14)
                lines = s.split('\n'); mw = max(measure(l, size, b) for l in lines)
                assert mw <= colw[k] - 14, f'표 칸 폭 초과: {s!r} {mw:.0f}>{colw[k]-14}'
                assert len(lines)*size*1.3 <= rh + 6, f'표 칸 높이 초과: {s!r}'
                c.text(cx + colw[k]/2, cy + rh/2 + 1, s, size, tc, 'center', 'center', b)
            cx += colw[k] + gap
        cy += rh + gap
    return cy

def beaker(c, cx, top, w, h, liquid=None, level=0.6, plate=None, deposit=None, rim=INK):
    """비커(옆면). liquid=액 색, level=액 높이 비율"""
    x0, x1 = cx - w/2, cx + w/2; y1 = top + h
    if liquid:
        ly = y1 - h*level
        c.poly([(x0+5, ly), (x1-5, ly), (x1-5, y1-4), (x0+5, y1-4)], fc=liquid)
    c.line([(x0, top-8), (x0, y1), (x1, y1), (x1, top-8)], rim, 7)
    c.line([(x0-10, top-8), (x0+8, top-8)], rim, 7); c.line([(x1-8, top-8), (x1+10, top-8)], rim, 7)

def testtube(c, cx, top, w, h, liquid=None, level=0.6, rim=INK):
    x0, x1 = cx - w/2, cx + w/2; yb = top + h - w/2
    if liquid:
        ly = top + h*(1-level)
        c.poly([(x0+4, ly), (x1-4, ly), (x1-4, yb), (x0+4, yb)], fc=liquid); wedge(c, cx, yb, w/2-4, 180, 360, fc=liquid)
        wedge(c, cx, yb, w/2-4, 180, 360, fc=liquid)
    c.line([(x0, top), (x0, yb)], rim, 6); c.line([(x1, top), (x1, yb)], rim, 6)
    wedge(c, cx, yb, w/2, 180, 360, fc='none', ec=rim, lw=0)
    arc_pts = [(cx + (w/2)*math.cos(math.radians(a)), yb + (w/2)*math.sin(math.radians(a))) for a in range(0, 181, 10)]
    c.line(arc_pts, rim, 6)
    c.line([(x0-8, top), (x1+8, top)], rim, 6)

def therm(c, cx, top, h, level=0.5, col=RED2):
    """온도계: 몸통 h, 수은 level(0~1)"""
    w = 26
    c.rect(cx-w/2, top, w, h, fc='white', ec=INK, lw=4, r=13)
    c.circ(cx, top+h+14, 24, fc=col, ec=INK, lw=4)
    fh = (h-16)*level
    c.rect(cx-7, top+h-fh, 14, fh+10, fc=col, ec='none', r=0)
    c.circ(cx, top+h+14, 19, fc=col)
    for k in range(5):
        yy = top + 18 + k*(h-36)/4
        c.line([(cx+w/2+4, yy), (cx+w/2+16, yy)], INK, 3)

def flame(c, cx, by, s=1.0, col=ORANGE):
    pts = [(cx, by-80*s), (cx+34*s, by-30*s), (cx+26*s, by), (cx-26*s, by), (cx-34*s, by-30*s)]
    c.poly(pts, fc=col); c.circ(cx, by-14*s, 26*s, fc=col)
    c.circ(cx, by-12*s, 14*s, fc=YEL)

def drop(c, cx, cy, s, col=BLUE):
    c.circ(cx, cy+s*0.35, s*0.7, fc=col); c.poly([(cx, cy-s*1.3), (cx-s*0.62, cy+s*0.1), (cx+s*0.62, cy+s*0.1)], fc=col)

def sun(c, cx, cy, r, col=YEL):
    for k in range(12):
        a = math.radians(k*30)
        c.line([(cx+(r+10)*math.cos(a), cy+(r+10)*math.sin(a)), (cx+(r+30)*math.cos(a), cy+(r+30)*math.sin(a))], col, 8)
    c.circ(cx, cy, r, fc=col)

def tree(c, cx, by, s=1.0, col=GREEN):
    c.rect(cx-9*s, by-70*s, 18*s, 70*s, fc=BROWN, ec='none')
    c.circ(cx, by-100*s, 50*s, fc=col); c.circ(cx-32*s, by-75*s, 34*s, fc=col); c.circ(cx+32*s, by-75*s, 34*s, fc=col)

def fish(c, cx, cy, s=1.0, col=ORANGE, flip=1):
    ell(c, cx, cy, 90*s, 46*s, fc=col)
    c.poly([(cx-flip*40*s, cy), (cx-flip*72*s, cy-26*s), (cx-flip*72*s, cy+26*s)], fc=col)
    c.circ(cx+flip*24*s, cy-6*s, 5*s, fc='white')

def hline(c, x0, x1, y, col=EDGE, lw=3, ls='--'): c.line([(x0, y), (x1, y)], col, lw, ls)
def vline(c, x, y0, y1, col=EDGE, lw=3, ls='--'): c.line([(x, y0), (x, y1)], col, lw, ls)

def axes(c, x0, y0, x1, y1, col=INK, lw=5, hl=22):
    """x0,y0=원점(왼쪽 아래), x1=오른쪽 끝, y1=위쪽 끝(화면 좌표: y1<y0)"""
    c.arrow((x0, y0), (x1, y0), col, lw, hl, hl); c.arrow((x0, y0), (x0, y1), col, lw, hl, hl)

def plus_minus_bead(c, x, y, r, col, sign):
    """부호가 든 이온 구슬(부호는 도형으로 그림: 글자 아님)"""
    bead(c, x, y, r, col)
    k = r*0.5
    c.line([(x-k, y), (x+k, y)], 'white', max(4, r*0.2))
    if sign == '+': c.line([(x, y-k), (x, y+k)], 'white', max(4, r*0.2))

def legend_bead(c, x, y, r, col, s, size=32, color=INK, sign=None, maxw=None):
    if sign: plus_minus_bead(c, x, y, r, col, sign)
    else: bead(c, x, y, r, col)
    c.text(x+r+14, y, s, size, color, 'left', 'center', True, maxw)

def new(H=1200): return _Canvas(H)

def save(c, fid, outdir): c.save(fid, outdir)

# ---------------------------------------------------------------- 자동 줄바꿈 표 (공용)
LH = 1.3
def wrap(s, size, maxw, bold=True):
    """공백 단위로 줄바꿈(명시적 \\n 은 유지). 한 단어가 칸보다 넓으면 글자 단위로 자른다."""
    out = []
    for para in s.split('\n'):
        words = para.split(' '); cur = ''
        for w in words:
            t = (cur + ' ' + w) if cur else w
            if measure(t, size, bold) <= maxw: cur = t
            else:
                if cur: out.append(cur)
                if measure(w, size, bold) > maxw:
                    tmp = ''
                    for ch in w:
                        if measure(tmp + ch, size, bold) <= maxw: tmp += ch
                        else: out.append(tmp); tmp = ch
                    cur = tmp
                else: cur = w
        out.append(cur)
    return '\n'.join(out)

def tab(c, x, y, colw, header, rows, fills=None, hfc=GREEN, htc='white', size=32, hsize=32, gap=8, pad=13, minrh=64, tcs=None, dry=False, hmin=64, rowpos=None):
    """줄바꿈이 자동인 표. 반환: 표 끝 y. dry=True 면 그리지 않고 높이만 계산(c=None 가능)."""
    def cellw(k): return colw[k] - 2*14
    hl = [wrap(h, hsize, cellw(k)) for k, h in enumerate(header)]
    hh = max(hmin, max(len(t.split('\n')) for t in hl)*hsize*LH + 2*pad)
    cy = y
    if not dry:
        cx = x
        for k, t in enumerate(hl):
            col = hfc[k] if isinstance(hfc, list) else hfc
            c.rect(cx, cy, colw[k], hh, fc=col, ec='none', lw=0, r=14)
            c.text(cx + colw[k]/2, cy + hh/2 + 1, t, hsize, htc, 'center', 'center', True); cx += colw[k] + gap
    cy += hh + gap
    for r, row in enumerate(rows):
        wl = [wrap(s, size, cellw(k)) if s is not None else None for k, s in enumerate(row)]
        rh = max(minrh, max(len(t.split('\n')) for t in wl if t is not None)*size*LH + 2*pad)
        if not dry:
            cx = x
            for k, t in enumerate(wl):
                if t is not None:
                    fc = (fills[r][k] if fills and fills[r][k] else LGRAY) if fills else LGRAY
                    tc = (tcs[r][k] if tcs and tcs[r][k] else INK) if tcs else INK
                    c.rect(cx, cy, colw[k], rh, fc=fc, ec='none', lw=0, r=14)
                    c.text(cx + colw[k]/2, cy + rh/2 + 1, t, size, tc, 'center', 'center', True)
                cx += colw[k] + gap
        if rowpos is not None: rowpos.append((cy, rh))
        cy += rh + gap
    return cy - gap

def tab_h(colw, header, rows, **kw): return tab(None, 0, 0, colw, header, rows, dry=True, **kw)

def fit_canvas(top_h, colw, header, rows, bottom=30, **kw):
    """위쪽 그림 높이 top_h 아래에 표를 놓을 캔버스 높이 계산"""
    return int(top_h + tab_h(colw, header, rows, **kw) + bottom)
