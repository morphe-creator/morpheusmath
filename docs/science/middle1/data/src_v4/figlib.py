# -*- coding: utf-8 -*-
import json, os, io, math
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, Polygon, Ellipse, Rectangle, FancyArrowPatch, PathPatch, Wedge
from matplotlib.path import Path
from PIL import Image, ImageDraw, ImageFont

W, H = 1600, 1200
SC = 1.12
FB = '/usr/share/fonts/truetype/sand-box/google/Gothic A1/GothicA1-Bold.ttf'
FR = '/usr/share/fonts/truetype/sand-box/google/Gothic A1/GothicA1-Regular.ttf'
if not os.path.exists(FR): FR = FB
ICON_DIR = '/workspace/m1s/fig/icons'
BLUE='#1F63C4'; RED='#D8453B'; GREEN='#2E9150'; ORANGE='#F2872C'; PURPLE='#6D4FA8'; GRAY='#4A5568'
TEAL='#1E9AA0'; YEL='#F6C945'; INK='#1F2937'; PANEL='#F3F6FB'; EDGE='#B6C3D6'; PINK='#E56B9A'
LBLUE='#DCEBFB'; LGREEN='#DDF3E4'; LRED='#FBE1DE'; LORANGE='#FDE9D2'; LPURPLE='#E8E1F5'; LYEL='#FFF4CC'; LGRAY='#E8ECF1'

_fcache = {}
def font(size, bold=True):
    k = (size, bold)
    if k not in _fcache: _fcache[k] = ImageFont.truetype(FB if bold else FR, int(size))
    return _fcache[k]

class Canvas:
    def __init__(self, bg='white'):
        self.fig = plt.figure(figsize=(W/100, H/100), dpi=100)
        self.ax = self.fig.add_axes([0, 0, 1, 1])
        self.ax.set_xlim(0, W); self.ax.set_ylim(H, 0); self.ax.axis('off')
        self.fig.patch.set_facecolor(bg)
        self.texts = []; self.icons = []; self.z = 1
    # ---- shapes (pixel coords, y down)
    def rect(self, x, y, w, h, fc=PANEL, ec=EDGE, lw=3, r=0, z=None, ls='-', alpha=1):
        if r: p = FancyBboxPatch((x+r, y+r), w-2*r, h-2*r, boxstyle=f'round,pad={r}', fc=fc, ec=ec, lw=lw, ls=ls, alpha=alpha, zorder=z or self._z())
        else: p = Rectangle((x, y), w, h, fc=fc, ec=ec, lw=lw, ls=ls, alpha=alpha, zorder=z or self._z())
        self.ax.add_patch(p); return p
    def circ(self, x, y, r, fc=BLUE, ec='none', lw=2, z=None, alpha=1):
        p = Circle((x, y), r, fc=fc, ec=ec, lw=lw, alpha=alpha, zorder=z or self._z()); self.ax.add_patch(p); return p
    def ell(self, x, y, w, h, fc=BLUE, ec='none', lw=2, ang=0, z=None, alpha=1):
        p = Ellipse((x, y), w, h, angle=ang, fc=fc, ec=ec, lw=lw, alpha=alpha, zorder=z or self._z()); self.ax.add_patch(p); return p
    def poly(self, pts, fc=BLUE, ec='none', lw=2, z=None, alpha=1, closed=True):
        p = Polygon(pts, closed=closed, fc=fc, ec=ec, lw=lw, alpha=alpha, zorder=z or self._z()); self.ax.add_patch(p); return p
    def line(self, pts, c=INK, lw=3, z=None, ls='-', cap='round', alpha=1):
        xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
        self.ax.plot(xs, ys, color=c, lw=lw, ls=ls, solid_capstyle=cap, zorder=z or self._z(), alpha=alpha)
    def arrow(self, p0, p1, c=INK, lw=5, hw=22, hl=26, z=None, ls='-', rad=0):
        a = FancyArrowPatch(p0, p1, arrowstyle=f'-|>,head_width={hw/10},head_length={hl/10}', mutation_scale=10,
                            color=c, lw=lw, zorder=z or self._z(), ls=ls, shrinkA=0, shrinkB=0,
                            connectionstyle=f'arc3,rad={rad}')
        self.ax.add_patch(a); return a
    def bez(self, pts, fc='none', ec=INK, lw=3, z=None, closed=False, alpha=1):
        # pts: list of (x,y) for quadratic/cubic path: use smooth closed spline via catmull-rom
        P = self._spline(pts, closed)
        p = Polygon(P, closed=closed, fc=fc, ec=ec, lw=lw, zorder=z or self._z(), alpha=alpha, joinstyle='round'); self.ax.add_patch(p); return p
    def _spline(self, pts, closed, n=14):
        pts = [np.array(p, float) for p in pts]; out = []
        N = len(pts)
        rng = range(N) if closed else range(N-1)
        for i in rng:
            p0 = pts[(i-1) % N] if (closed or i > 0) else pts[i]
            p1 = pts[i]; p2 = pts[(i+1) % N]
            p3 = pts[(i+2) % N] if (closed or i+2 < N) else pts[(i+1) % N]
            for t in np.linspace(0, 1, n, endpoint=False):
                out.append(0.5*((2*p1) + (-p0+p2)*t + (2*p0-5*p1+4*p2-p3)*t*t + (-p0+3*p1-3*p2+p3)*t**3))
        if not closed: out.append(pts[-1])
        return np.array(out)
    def _z(self):
        self.z += 1; return self.z
    # ---- overlay layer
    def text(self, x, y, s, size=34, color=INK, ha='center', va='center', bold=True):
        size = size*SC
        if size < float(os.environ.get('MINPX','32.5')): size = float(os.environ.get('MINPX','32.5'))
        self.texts.append(dict(x=x, y=y, s=s, size=size, color=color, ha=ha, va=va, bold=bold))
    def icon(self, name, cx, cy, h=None, w=None, flip=False):
        self.icons.append(dict(name=name, cx=cx, cy=cy, h=h, w=w, flip=flip))
    def badge(self, x, y, n, color=BLUE, r=26):
        self.circ(x, y, r, fc='white', ec=color, lw=4)
        self.text(x, y+1, str(n), size=r*1.1, color=color)
    # ---- render
    def _base(self):
        buf = io.BytesIO(); self.fig.savefig(buf, format='png', dpi=100, facecolor=self.fig.get_facecolor()); buf.seek(0)
        im = Image.open(buf).convert('RGBA')
        if im.size != (W, H): im = im.resize((W, H), Image.LANCZOS)
        return im
    def render(self, with_text):
        im = self._base()
        for ic in self.icons:
            src = Image.open(f"{ICON_DIR}/{ic['name']}.png").convert('RGBA')
            if ic['flip']: src = src.transpose(Image.FLIP_LEFT_RIGHT)
            if ic['h']: s = ic['h']/src.size[1]
            else: s = ic['w']/src.size[0]
            src = src.resize((max(1, int(src.size[0]*s)), max(1, int(src.size[1]*s))), Image.LANCZOS)
            im.alpha_composite(src, (int(ic['cx']-src.size[0]/2), int(ic['cy']-src.size[1]/2)))
        if with_text:
            d = ImageDraw.Draw(im)
            for t in self.texts:
                f = font(t['size'], t['bold'])
                lines = t['s'].split('\n'); lh = t['size']*1.25
                total = lh*len(lines)
                y0 = t['y'] - (total/2 if t['va'] == 'center' else 0 if t['va'] == 'top' else total)
                for i, ln in enumerate(lines):
                    w = d.textlength(ln, font=f)
                    x = t['x'] - (w/2 if t['ha'] == 'center' else 0 if t['ha'] == 'left' else w)
                    d.text((x, y0 + i*lh + lh/2), ln, font=f, fill=t['color'], anchor='lm')
        return im.convert('RGB')
    def save(self, fid, outdir):
        os.makedirs(f'{outdir}/webp', exist_ok=True); os.makedirs(f'{outdir}/base', exist_ok=True); os.makedirs(f'{outdir}/labels', exist_ok=True)
        full = self.render(True); base = self.render(False)
        full.save(f'{outdir}/{fid}.png', optimize=True)
        full.resize((1280, 960), Image.LANCZOS).save(f'{outdir}/webp/{fid}.webp', 'WEBP', quality=80, method=6)
        base.resize((1280, 960), Image.LANCZOS).save(f'{outdir}/base/{fid}.webp', 'WEBP', quality=80, method=6)
        lab = [dict(text=t['s'], x=round(t['x']/W, 4), y=round(t['y']/H, 4), size=round(t['size']/H, 4), color=t['color'], ha=t['ha'], va=t['va'], bold=t['bold']) for t in self.texts]
        json.dump(dict(figureId=fid, canvas=[W, H], labels=lab), open(f'{outdir}/labels/{fid}.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
        plt.close(self.fig)

def panel(c, x, y, w, h, title=None, color=BLUE, tint=PANEL, r=24):
    c.rect(x, y, w, h, fc=tint, ec=color, lw=4, r=r)
    if title:
        c.rect(x+22, y-24, len(title)*30+60, 52, fc=color, ec='none', r=14)
        c.text(x+22+(len(title)*30+60)/2, y+2, title, size=30, color='white')

def step_box(c, x, y, w, h, title, sub=None, color=BLUE, tint=LBLUE, num=None):
    c.rect(x, y, w, h, fc=tint, ec=color, lw=4, r=22)
    if num: c.badge(x+34, y+34, num, color, 26)
