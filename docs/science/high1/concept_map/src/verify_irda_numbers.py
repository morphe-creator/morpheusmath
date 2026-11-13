# -*- coding: utf-8 -*-
"""FG-IRDA-MAP 숫자 검수: 표·반응식 칸의 산화수·증감·합을 프로그램으로 다시 계산해 라벨과 대조."""
import json, re, sys, os
sys.path.insert(0, os.path.dirname(__file__))
from fractions import Fraction
os.environ['MAPID'] = 'FG-IRDA-MAP'
from verify_labels import parse_formula, norm
lab = json.load(open('/workspace/h1s2/concept_map/labels/FG-IRDA-MAP.json', encoding='utf8'))
texts = [l['text'] for l in lab['labels']]
T = '\n'.join(texts)
def has(s): return s in T
def ox_avg(formula, el, charge=0, known=None):
    """O −2, H +1(금속 수소화물 없음) 가정으로 el의 평균 산화수"""
    a, _ = parse_formula(formula)
    rest = charge
    for k, v in (known or {}).items(): rest -= v*a.get(k, 0)
    if 'O' in a and el != 'O': rest -= (-2)*a['O']
    if 'H' in a and el != 'H': rest -= 1*a['H']
    return Fraction(rest, a[el])
def fmt(v):
    v = float(v)
    s = ('+' if v > 0 else '−' if v < 0 else '') + ('%g' % abs(v))
    return s
bad = 0
def chk(desc, ok):
    global bad
    print(('OK ' if ok else 'XX '), desc); bad += (not ok)
# 산화수 규칙 표 (구하는 식 포함)
for f, el, ch, tail in [('H₂O', 'H', 0, 'H +1, O −2'), ('CO₂', 'C', 0, 'C +4'), ('CH₄', 'C', 0, 'C −4'), ('Fe₂O₃', 'Fe', 0, 'Fe +3'), ('SO₄²⁻', 'S', -2, 'S +6')]:
    v = ox_avg(f, el, ch); chk(f'{f}: {el} = {fmt(v)} (라벨 "{tail}" 존재)', has(tail) and tail.split()[0] == el and fmt(v) in tail.replace(' ', ' '))
for eq in ['2 × (+1) + (−2) = 0', 'x + 2 × (−2) = 0', 'x + 4 × (+1) = 0', '2x + 3 × (−2) = 0', 'x + 4 × (−2) = −2']:
    chk(f'식 라벨 있음: {eq}', has(eq))
# 식 값 계산
chk('2×(+1)+(−2)=0', 2*1-2 == 0); chk('x+2(−2)=0 → x=4', 4+2*-2 == 0); chk('x+4(+1)=0 → x=−4', -4+4 == 0)
chk('2x+3(−2)=0 → x=3', 2*3+3*-2 == 0); chk('x+4(−2)=−2 → x=6', 6+4*-2 == -2)
# 증감 표
rx = [('Zn  0 → +2', 0, 2, '산화'), ('Cu  +2 → 0', 2, 0, '환원'), ('Mg  0 → +2', 0, 2, '산화'), ('O  0 → −2', 0, -2, '환원'),
      ('H  0 → +1', 0, 1, '산화'), ('C  −4 → +4', -4, 4, '산화')]
for s, a, b, kind in rx:
    chk(f'{s} → {"산화" if b > a else "환원"} (표의 열: {kind})', has(s) and (b > a) == (kind == '산화'))
# 개별 원자 확인 (Zn, Cu²⁺, Mg, MgO의 Mg, CuO의 Cu, H₂, CH₄의 C, CO₂의 C)
chk('CuO의 Cu = +2', ox_avg('CuO', 'Cu') == 2); chk('MgO의 Mg = +2', ox_avg('MgO', 'Mg') == 2); chk('H₂O의 H = +1', ox_avg('H₂O', 'H') == 1)
chk('CH₄ 연소: C +8, O 4개 × 2 = 8', (4-(-4)) == 8 == 4*2)
# 광합성/호흡/산화제 표
for f, el, exp in [('CO₂', 'C', 4), ('C₆H₁₂O₆', 'C', 0), ('CO', 'C', 2)]:
    chk(f'{f}의 {el} = {exp}', ox_avg(f, el) == exp)
chk('표: CO₂ +4/−2/—', has('+4') and has('0 (평균)'))
chk('광합성 C 6개 4×6=24 = O 12개 2×12=24', 4*6 == 2*12 == 24); chk('포도당 H₂O 산소 −2, O₂ 0', ox_avg('H₂O', 'O') == -2)
for s in ['CuO  Cu +2 → 0', 'H₂  H 0 → +1', 'Cu²⁺  +2 → 0', 'Zn  0 → +2', 'Fe₂O₃  Fe +3 → 0', 'CO  C +2 → +4', 'O₂  O 0 → −2', '포도당  C 0 → +4']:
    chk(f'산화제·환원제 칸 "{s}" 있음', has(s))
chk('Fe₂O₃ + 3CO: Fe 감소 2×3=6, C 증가 3×2=6', 2*3 == 3*2)
chk('음수 기호는 모두 U+2212(−): 하이픈형 음수 없음', not re.search(r'(?<![A-Za-z0-9₀-₉])-\d', T) and '−' in T)
chk('은설/흑설 없음', '은설' not in T and '흑설' not in T)
print('불일치', bad); sys.exit(1 if bad else 0)
