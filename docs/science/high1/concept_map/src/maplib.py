# -*- coding: utf-8 -*-
"""FG-H1S2-02-MAP 용 간이 그리기 라이브러리 (평면 스타일, matplotlib + PIL, 글자는 base에 굽지 않음)"""
import json, os, io
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, Polygon, Ellipse, Rectangle, FancyArrowPatch
from PIL import Image, ImageDraw, ImageFont

W = 1600
FD = '/usr/share/fonts/truetype/sand-box/google/Nanum Gothic/'
FB = FD + 'NanumGothic-Bold.ttf'
FR = FD + 'NanumGothic-Regular.ttf'
BLUE='#1F63C4'; ORANGE='#E2650F'; GREEN='#2E8B4F'; INK='#1F2937'; GRAY='#4A5568'; EDGE='#B6C3D6'
LBLUE='#DCEBFB'; LGREEN='#DDF3E4'; LORANGE='#FDE7CF'; LGRAY='#E8ECF1'; PANEL='#F6F8FC'; LYEL='#FFF4CC'
MIN_PX = 32

SUB = dict(zip('₀₁₂₃₄₅₆₇₈₉', '0123456789'))
SUP = dict(zip('⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻', '0123456789+–'))   # ⁻ 는 굵은 가는 줄(–)로 그린다(글꼴에 − 없음)
SCALE = 0.70      # 첨자 크기 비율
SUB_DY = 0.20     # 아래 첨자 기준선 내림
SUP_DY = -0.40    # 위 첨자 기준선 올림
BASE_DY = 0.34    # 줄 중심 → 기준선

_fc = {}
def font(size, bold):
    k = (round(size, 2), bold)
    if k not in _fc: _fc[k] = ImageFont.truetype(FB if bold else FR, max(1, int(round(size))))
    return _fc[k]
_mc = {}
def mfont(size, bold):
    k = (round(size, 2), bold)
    if k not in _mc:
        _mc[k] = ImageFont.truetype('/usr/share/fonts/opentype/noto/NotoSansCJK-%s.ttc' % ('Bold' if bold else 'Regular'), max(1, int(round(size))), index=1)
    return _mc[k]
_dm = ImageDraw.Draw(Image.new('L', (4, 4)))

def runs(s):
    """문자열 → [(문자열, 종류)] 종류: n / sub / sup (유니코드 첨자 문자를 실제 아래·위 첨자로 그림)"""
    out = []
    for ch in s:
        if ch in SUB: k, c = 'sub', SUB[ch]
        elif ch in SUP: k, c = 'sup', SUP[ch]
        elif ch in '\u2212\u2103': k, c = 'minus', ch   # NanumGothic에는 빼기 기호(−)가 없어 이 글자만 Noto Sans CJK KR 글리프로 그린다. 라벨 JSON에는 진짜 −(U+2212)로 저장
        else: k, c = 'n', ch
        if out and out[-1][1] == k: out[-1][0] += c
        else: out.append([c, k])
    return out

def line_width(s, size, bold):
    w = 0
    for t, k in runs(s):
        f = mfont(size, bold) if k == 'minus' else font(size if k == 'n' else size * SCALE, bold)
        w += _dm.textlength(t, font=f)
    return w

def measure(s, size, bold=True):
    return max(line_width(l, size, bold) for l in s.split('\n'))

class Canvas:
    def __init__(self, H):
        self.H = H
        self.fig = plt.figure(figsize=(W/100, H/100), dpi=100)
        self.ax = self.fig.add_axes([0, 0, 1, 1])
        self.ax.set_xlim(0, W); self.ax.set_ylim(H, 0); self.ax.axis('off')
        self.fig.patch.set_facecolor('white')
        self.texts = []; self.z = 1
    def _z(self): self.z += 1; return self.z
    def rect(self, x, y, w, h, fc=PANEL, ec=EDGE, lw=3, r=0, ls='-'):
        if r: p = FancyBboxPatch((x+r, y+r), w-2*r, h-2*r, boxstyle=f'round,pad={r}', fc=fc, ec=ec, lw=lw, ls=ls, zorder=self._z())
        else: p = Rectangle((x, y), w, h, fc=fc, ec=ec, lw=lw, ls=ls, zorder=self._z())
        self.ax.add_patch(p)
    def circ(self, x, y, r, fc=BLUE, ec='none', lw=2):
        self.ax.add_patch(Circle((x, y), r, fc=fc, ec=ec, lw=lw, zorder=self._z()))
    def poly(self, pts, fc=BLUE, ec='none', lw=2):
        self.ax.add_patch(Polygon(pts, closed=True, fc=fc, ec=ec, lw=lw, joinstyle='round', zorder=self._z()))
    def line(self, pts, c=INK, lw=3, ls='-'):
        self.ax.plot([p[0] for p in pts], [p[1] for p in pts], color=c, lw=lw, ls=ls, solid_capstyle='round', zorder=self._z())
    def arrow(self, p0, p1, c=INK, lw=8, hw=30, hl=30):
        """픽셀 단위로 정확히 그리는 화살표: lw=몸통 굵기(px), hw=머리 전체 폭(px), hl=머리 길이(px)"""
        x0, y0 = p0; x1, y1 = p1
        d = np.array([x1-x0, y1-y0], float); L = np.hypot(*d); u = d/L; n = np.array([-u[1], u[0]])
        base = np.array([x1, y1]) - u*hl
        self.poly([tuple(np.array([x1, y1])), tuple(base + n*hw/2), tuple(base - n*hw/2)], fc=c, ec='none')
        self.ax.add_patch(Polygon([tuple(np.array([x0, y0]) + n*lw/2), tuple(base + n*lw/2), tuple(base - n*lw/2), tuple(np.array([x0, y0]) - n*lw/2)],
                          closed=True, fc=c, ec='none', zorder=self._z()))
    def text(self, x, y, s, size=32, color=INK, ha='center', va='center', bold=True, maxw=None):
        assert size >= MIN_PX, (s, size)
        if not s.strip(): return   # 빈 문자열은 라벨로 만들지 않는다
        if maxw is not None and measure(s, size, bold) > maxw:
            raise SystemExit(f'폭 초과: {s!r} {measure(s, size, bold):.0f} > {maxw}')
        self.texts.append(dict(x=x, y=y, s=s, size=float(size), color=color, ha=ha, va=va, bold=bold))
    # ---- 묶음 요소
    def panel(self, x, y, w, h, title, color=GREEN, tint=PANEL):
        self.rect(x, y, w, h, fc=tint, ec=color, lw=4, r=24)
        tw = measure(title, 36) + 56
        self.rect(x+22, y-27, tw, 56, fc=color, ec='none', r=16)
        self.text(x+22+tw/2, y+1, title, 36, 'white')
    def pill(self, x, y, w, h, s, fc, tc, size=32, bold=True, ec='none', ha='center', pad=18):
        self.rect(x, y, w, h, fc=fc, ec=ec, lw=3, r=min(18, h/2.2))
        tx = x + w/2 if ha == 'center' else x + pad
        self.text(tx, y + h/2 + 1, s, size, tc, ha, 'center', bold)
    def badge(self, x, y, n, color=BLUE, r=26):
        self.circ(x, y, r, fc=color)
        self.text(x, y+1, str(n), 34, 'white')
    # ---- 렌더
    def _base(self):
        buf = io.BytesIO(); self.fig.savefig(buf, format='png', dpi=100, facecolor='white'); buf.seek(0)
        im = Image.open(buf).convert('RGB')
        if im.size != (W, self.H): im = im.resize((W, self.H), Image.LANCZOS)
        return im
    def render(self, with_text):
        im = self._base()
        if with_text:
            d = ImageDraw.Draw(im)
            for t in self.texts: draw_label(d, t)
        return im
    def save(self, fid, outdir):
        for sub in ('webp', 'base', 'labels'): os.makedirs(f'{outdir}/{sub}', exist_ok=True)
        full = self.render(True); base = self.render(False)
        full.save(f'{outdir}/{fid}.png', optimize=True)
        sw = 1280; sh = int(round(self.H * sw / W))
        full.resize((sw, sh), Image.LANCZOS).save(f'{outdir}/webp/{fid}.webp', 'WEBP', quality=80, method=6)
        base.resize((sw, sh), Image.LANCZOS).save(f'{outdir}/base/{fid}.webp', 'WEBP', quality=80, method=6)
        lab = [dict(text=t['s'], x=round(t['x']/W, 4), y=round(t['y']/self.H, 4), size=round(t['size']/self.H, 5),
                    color=t['color'], ha=t['ha'], va=t['va'], bold=t['bold']) for t in self.texts]
        json.dump(dict(figureId=fid, canvas=[W, self.H], font='NanumGothic', labels=lab),
                  open(f'{outdir}/labels/{fid}.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
        plt.close(self.fig)

def label_boxes(t, H):
    """라벨 1개의 줄별 글자 영역 (x0,y0,x1,y1) — 렌더와 검수가 같은 계산을 쓴다"""
    size = t['size']; lh = size * 1.3; lines = t['s'].split('\n'); n = len(lines)
    total = lh * n
    top = t['y'] - (total/2 if t['va'] == 'center' else 0 if t['va'] == 'top' else total)
    res = []
    for i, ln in enumerate(lines):
        w = line_width(ln, size, t['bold'])
        x0 = t['x'] - (w/2 if t['ha'] == 'center' else 0 if t['ha'] == 'left' else w)
        cy = top + lh*i + lh/2
        res.append((ln, x0, cy - 0.62*size, x0 + w, cy + 0.50*size, cy + BASE_DY*size))
    return res

def draw_label(d, t):
    for ln, x0, y0, x1, y1, base in label_boxes(t, 0):
        x = x0
        for s, k in runs(ln):
            sz = t['size'] if k == 'n' else t['size'] * SCALE
            by = base + (SUB_DY * t['size'] if k == 'sub' else SUP_DY * t['size'] if k == 'sup' else 0)
            f = mfont(t['size'], t['bold']) if k == 'minus' else font(sz, t['bold'])
            d.text((x, by), s, font=f, fill=t['color'], anchor='ls')
            x += d.textlength(s, font=f)
