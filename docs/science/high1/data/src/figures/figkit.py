# -*- coding: utf-8 -*-
"""U04~U07 공통 보조: 표 열 폭, 표+위쪽 그림 캔버스, 카드 줄, 간단한 아이콘"""
from figlib import *
import json, math
SPEC = json.load(open('/workspace/h1s2/figures/src/fig_specs.json', encoding='utf8'))
def T(fid): return SPEC[fid]['table']
def cw(*weights, total=1520, gap=8):
    n = len(weights); avail = total - gap*(n-1); s = sum(weights)
    w = [int(avail*x/s) for x in weights]; w[-1] += avail - sum(w); return w
def std(fid, top_h, art, weights=None, fills=None, hfc=GRAY, size=32, rows=None, header=None, tcs=None, colfills=None):
    t = T(fid); header = header or t[0]; rows = rows if rows is not None else t[1:]
    colw = cw(*(weights or [1]*len(header)))
    H = fit_canvas(top_h, colw, header, rows, size=size); c = new(H)
    art(c)
    if fills is None and colfills: fills = [list(colfills) for _ in rows]
    tab(c, 40, top_h, colw, header, rows, fills=fills, hfc=hfc, size=size, tcs=tcs)
    return c
def card(c, x, y, w, h, fc='white', ec=EDGE, lw=3): c.rect(x, y, w, h, fc=fc, ec=ec, lw=lw, r=20)
def cardrow(c, y, h, n, draw, labels=None, x0=40, total=1520, gap=16, lh=64, fc='white', ec=EDGE, lfc=None):
    """n개 카드를 가로로. draw(c, k, cx, cy, w, h_art) 로 그림, labels[k] 칩을 카드 아래쪽에"""
    w = (total - gap*(n-1))/n
    for k in range(n):
        x = x0 + k*(w+gap); card(c, x, y, w, h, fc=fc, ec=ec)
        ha = h - (lh+24 if labels else 0)
        draw(c, k, x+w/2, y+ha/2, w, ha)
        if labels: chip(c, x+12, y+h-lh-12, w-24, lh, labels[k], lfc or PANEL, INK, 32, ec=EDGE)
def arr(c, p0, p1, col=GRAY, lw=9, hw=32, hl=28): c.arrow(p0, p1, col, lw, hw, hl)
def darr(c, p0, p1, col=GRAY, lw=9): arr(c, p0, p1, col, lw); arr(c, p1, p0, col, lw)
# ---- 아이콘 (글자 없음)
def rice(c, x, y, s=1.0):
    for dx in (-18, 0, 18): c.line([(x+dx*s, y), (x+dx*1.6*s, y-90*s)], GREEN, 6)
    for dx in (-26, 26): ell(c, x+dx*s, y-96*s, 18*s, 34*s, fc=YEL)
    c.rect(x-40*s, y, 80*s, 12*s, fc=BROWN, ec='none', r=4)
def grasshopper(c, x, y, s=1.0):
    col = '#7CB342'
    c.line([(x-10*s, y+6*s), (x-34*s, y-30*s), (x-64*s, y+34*s)], '#4E7D1F', 7); c.line([(x+16*s, y+10*s), (x+18*s, y+38*s)], '#4E7D1F', 6)
    ell(c, x, y, 120*s, 36*s, fc=col); c.circ(x+60*s, y-6*s, 17*s, fc=col); c.circ(x+66*s, y-10*s, 4*s, fc=INK)
    c.line([(x+68*s, y-20*s), (x+96*s, y-44*s)], '#4E7D1F', 4)
def frog(c, x, y, s=1.0):
    ell(c, x, y, 120*s, 70*s, fc='#4CAF50'); c.circ(x-26*s, y-34*s, 16*s, fc='#4CAF50'); c.circ(x+26*s, y-34*s, 16*s, fc='#4CAF50'); c.circ(x-26*s, y-36*s, 6*s, fc=INK); c.circ(x+26*s, y-36*s, 6*s, fc=INK)
def snake(c, x, y, s=1.0):
    pts = [(x-80*s + 160*s*k/24, y + 22*s*math.sin(k/24*4*math.pi)) for k in range(25)]; c.line(pts, '#8D6E3F', int(16*s)); c.circ(pts[-1][0], pts[-1][1], 14*s, fc='#8D6E3F')
def hawk(c, x, y, s=1.0):
    c.poly([(x-90*s, y+10*s), (x, y-30*s), (x+90*s, y+10*s), (x, y+6*s)], fc='#6D4C41'); c.poly([(x-14*s, y-6*s), (x+14*s, y-6*s), (x, y+40*s)], fc='#6D4C41')
def mouse(c, x, y, s=1.0):
    ell(c, x, y, 90*s, 50*s, fc='#A1887F'); c.circ(x+34*s, y-22*s, 14*s, fc='#A1887F'); c.line([(x-44*s, y), (x-80*s, y+14*s)], '#A1887F', 5)
def fly(c, x, y, s=1.0):
    ell(c, x, y, 40*s, 26*s, fc=INK); ell(c, x-18*s, y-22*s, 36*s, 24*s, fc='#B3E5FC'); ell(c, x+18*s, y-22*s, 36*s, 24*s, fc='#B3E5FC')
def rock(c, x, y, s=1.0): c.poly([(x-70*s, y+30*s), (x-40*s, y-30*s), (x+20*s, y-40*s), (x+70*s, y+30*s)], fc='#9AA3AF')
def water(c, x, y, w, h): c.rect(x, y, w, h, fc='#BBDDF7', ec='none', r=10)
def bar_icon(c, x, y, heights, col=BLUE, w=26, gap=10):
    for i, hh in enumerate(heights): c.rect(x+i*(w+gap), y-hh, w, hh, fc=col, ec='none', r=4)
def bubble(c, x, y, w, h, fc='white', ec=INK):
    c.rect(x, y, w, h, fc=fc, ec=ec, lw=3, r=24); c.poly([(x+30, y+h-2), (x+60, y+h-2), (x+34, y+h+30)], fc=fc, ec='none')
def lock(c, x, y, s=1.0):
    c.rect(x-34*s, y-6*s, 68*s, 56*s, fc=YEL, ec=INK, lw=3, r=8); c.line([(x-20*s, y-6*s), (x-20*s, y-30*s), (x, y-44*s), (x+20*s, y-30*s), (x+20*s, y-6*s)], INK, 7); c.circ(x, y+22*s, 7*s, fc=INK)
def gear(c, x, y, r, col=GRAY):
    c.circ(x, y, r, fc=col)
    for k in range(8):
        a = k*math.pi/4; c.circ(x+(r+4)*math.cos(a), y+(r+4)*math.sin(a), r*0.28, fc=col)
    c.circ(x, y, r*0.4, fc='white')
def bolt(c, x, y, s=1.0): c.poly([(x+10*s, y-50*s), (x-26*s, y+8*s), (x-2*s, y+8*s), (x-12*s, y+50*s), (x+28*s, y-12*s), (x+2*s, y-12*s)], fc=YEL, ec=INK, lw=3)
def bulb(c, x, y, s=1.0, on=True):
    c.circ(x, y-14*s, 36*s, fc='#FFE45C' if on else '#E5E7EB', ec=INK, lw=3); c.rect(x-18*s, y+16*s, 36*s, 26*s, fc=GRAY, ec='none', r=5)
def person_free_label(c, *a): pass
def magnet(c, x, y, w=140, h=44):
    c.rect(x-w/2, y-h/2, w/2, h, fc='#E04B4B', ec=INK, lw=3, r=6); c.rect(x, y-h/2, w/2, h, fc='#4B7BE0', ec=INK, lw=3, r=6)
def coil(c, x, y, w=160, h=90, n=6):
    for k in range(n): ell(c, x-w/2+k*w/(n-1), y, 30, h, fc='none', ec='#B87333', lw=5)
def turbine(c, x, y, r=60):
    c.circ(x, y, 10, fc=INK)
    for k in range(3):
        a = k*2*math.pi/3 - math.pi/2; c.poly([(x, y), (x+r*math.cos(a-0.18), y+r*math.sin(a-0.18)), (x+r*math.cos(a+0.18), y+r*math.sin(a+0.18))], fc='white', ec=INK, lw=3)
def panel(c, x, y, w=150, h=100):
    c.rect(x-w/2, y-h/2, w, h, fc='#2F5DA8', ec=INK, lw=3, r=6)
    for k in (1, 2): c.line([(x-w/2+k*w/3, y-h/2), (x-w/2+k*w/3, y+h/2)], 'white', 2)
    c.line([(x-w/2, y), (x+w/2, y)], 'white', 2)
def cloud(c, x, y, s=1.0, col='#D5DBE3'):
    for dx, dy, r in ((-40, 10, 28), (0, -6, 36), (40, 8, 30), (0, 14, 30)): c.circ(x+dx*s, y+dy*s, r*s, fc=col)
def earth(c, x, y, r): c.circ(x, y, r, fc='#4C9BE8', ec=INK, lw=3); ell(c, x-r*0.3, y-r*0.2, r*0.7, r*0.5, fc='#6DBE6D'); ell(c, x+r*0.35, y+r*0.35, r*0.5, r*0.4, fc='#6DBE6D')
def curveline(c, pts, col=BLUE, lw=8, dots=True, r=10):
    c.line(pts, col, lw)
    if dots:
        for (x, y) in pts: c.circ(x, y, r, fc=col, ec='white', lw=3)
