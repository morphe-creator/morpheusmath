# -*- coding: utf-8 -*-
"""고1 통합과학2 U02 심화학습 파일: 「심화: 산화수로 보는 산화·환원」
U02 본 원고(u02_data.py·sci_build.py)는 건드리지 않고, sci_build의 클래스·함수를 가져다 쓴다.
실행: python3 u02_adv_data.py [출력 폴더]   (기본 /workspace/h1s2/advanced)"""
import sys, os, re, json
sys.path.insert(0, '/workspace/h1s2')
import sci_build as sb
from sci_build import (Unit, R, SUB, FORMULA, finalize, validate, positions, render_comm, CIRC, COURSE, WD_ALIGN_PARAGRAPH, Pt, Cm,
                       SS_PAT, split_subsup, SUBCH, SUPCH, M_NS, W, SW, ANY_ID, clean, strip_tag, fig_file, parse_xml, subprocess)

# ---------------- 수식: 위 첨자도 진짜 첨자(OMML sSup)로 ----------------
def _r(t): return f'<m:r><m:t xml:space="preserve">{t}</m:t></m:r>'
def _omml_text(text):
    out = ''; buf = ''; pos = 0
    for m in SS_PAT.finditer(text):
        buf += text[pos:m.start()]; pos = m.end()
        g = m.group(); kind = 'sub' if g[0] in SUBCH else 'sup'
        s = ''.join((SUBCH if kind == 'sub' else SUPCH)[c] for c in g)
        if buf:
            if buf[:-1]: out += _r(buf[:-1])
            base = buf[-1]; buf = ''
            tag = 'sSub' if kind == 'sub' else 'sSup'
            out += f'<m:{tag}><m:e>{_r(base)}</m:e><m:{kind}>{_r(s)}</m:{kind}></m:{tag}>'
        else:
            out += _r(g)
    buf += text[pos:]
    if buf: out += _r(buf)
    return out
def parts_omml2(ps):
    out = ''
    for p in ps:
        if 'r' in p: out += _omml_text(p['r'])
        elif 'sub' in p:
            out += f'<m:sSub><m:e><m:r><m:t>{p["sub"][0]}</m:t></m:r></m:e><m:sub><m:r><m:t>{p["sub"][1]}</m:t></m:r></m:sub></m:sSub>'
        elif 'frac' in p:
            out += f'<m:f><m:num>{parts_omml2(p["frac"][0])}</m:num><m:den>{parts_omml2(p["frac"][1])}</m:den></m:f>'
    return out
sb.parts_omml = parts_omml2      # 이 프로세스 안에서만 바꾼다(본 원고 소스 파일은 그대로)

def EQ(s):
    """'CuO + H₂ → Cu + H₂O' 처럼 아래 첨자 문자가 든 식을 수식 parts(R/SUB)로. 위 첨자는 문자 그대로 두고 조판 단계에서 진짜 첨자로 바꾼다."""
    parts = []; buf = ''; i = 0
    while i < len(s):
        ch = s[i]
        if ch in SUBCH:
            j = i
            while j < len(s) and s[j] in SUBCH: j += 1
            num = ''.join(SUBCH[c] for c in s[i:j]); base = buf[-1:] if buf else ''
            if buf[:-1]: parts.append(R(buf[:-1]))
            buf = ''; parts.append(SUB(base, num)); i = j
        else: buf += ch; i += 1
    if buf: parts.append(R(buf))
    return parts

# ---------------- 데이터 ----------------
STEM = '고1통합과학2_U02_심화_산화수로_보는_산화환원'
TID = 'IS2-AD-01'
U = Unit('H1S2-02-ADV', 2, '심화: 산화수로 보는 산화·환원', STEM, ['10통과2-01-03'],
  'U02 본 원고에서 산화와 환원을 산소의 이동과 전자의 이동으로 배웠다. 이 심화학습 파일에서는 「산화수」라는 숫자 하나로 산소가 없는 반응이나 산소가 양쪽에 모두 있는 반응까지 같은 방법으로 판단해 본다. 원자마다 전자를 당기는 힘(전기 음성도)이 다르다는 데서 출발해, 산화수를 정하는 규칙, 산화수의 증가와 감소, 광합성·세포호흡 속 탄소, 산화제와 환원제를 차례로 익히고, 마지막에 「개념과 풀이」가 붙은 심화 문항으로 확인한다.',
  ['이 파일은 U02 본 원고(고1통합과학2_U02_산화와_환원)와 별개의 심화학습 파일이다. 본 원고의 소스·docx·json은 수정하지 않았고, 본 원고는 산화수를 다루지 않는 그대로이다.',
   'ID 규칙: 토픽 IS2-AD-01(AD = 심화학습, 본 원고의 IS2-CD-05~07과 겹치지 않음), 개념 IS2-AD-01-T#1~5, 그림 FG-IRDA-01~05, 심화 문항 IS2-AD-01-A1~A3(본 원고의 IS2-CD-06-A1~A3, IS2-CD-07-A1과 겹치지 않음). 앞으로 번호는 더하기만 한다.',
   '확인 필요: 교과서 5종 대조(전기 음성도와 산화수 규칙을 다루는 깊이, 산화제·환원제 표기)가 남아 있다. 포도당 속 탄소의 산화수 0은 탄소 6개의 평균값이다.',
   '표와 문항의 값은 모두 정수이다. 화학식의 아래·위 첨자는 JSON에 유니코드 문자(₂, ²⁺ 등)로 저장했고 문서에는 실제 첨자로 넣었다. 앱 글꼴에서 보이는지 확인이 필요하다.'], None)

t = U.topic(TID, '심화', '산화수로 보는 산화·환원', ['10통과2-01-03'],
  ['원자마다 전자를 당기는 힘(전기 음성도)이 달라서 분자에서는 공유 전자가 한쪽으로 치우친다. 이 치우침까지 전자가 넘어간 것으로 약속해 센 전하가 산화수이다.',
   '산화수 규칙: 홑원소물질의 원자는 0, 단원자 이온은 이온의 전하, 화합물에서 O는 −2, H는 +1이고, 산화수의 합은 중성 화합물에서 0, 다원자 이온에서 이온의 전하이다.',
   '산화수가 증가하면 산화, 감소하면 환원이다. 증가한 산화수의 합과 감소한 산화수의 합은 같다.',
   'CO₂의 C는 +4, 포도당의 C는 평균 0이다. 광합성에서 C는 환원되고 세포호흡에서 C는 산화된다.',
   '산화제는 상대를 산화시키고 자신은 환원되는 물질(산화수 감소), 환원제는 상대를 환원시키고 자신은 산화되는 물질(산화수 증가)이다.'])

# ---- 1
U.section(t, '금속과 비금속으로만 나누면 왜 부족할까?',
  '이온 결합 물질(MgO)에서는 전자가 실제로 옮겨 가지만, H₂O나 CO₂ 같은 분자에서는 공유 전자가 한쪽으로 치우칠 뿐이다. 원자마다 전자를 당기는 힘(전기 음성도)이 달라서 생기는 일이며, 이 치우침까지 포함해 산화·환원을 판단하려고 산화수를 쓴다.',
  ['지금까지 산화·환원을 산소가 옮겨 가는 것, 전자가 옮겨 가는 것으로 배웠어. 마그네슘이 타서 산화 마그네슘(MgO)이 될 때는 마그네슘 원자가 전자 2개를 잃어 Mg²⁺이 되고 산소가 그 전자를 얻어 O²⁻이 되니까, 전자가 정말로 옮겨 갔다고 말할 수 있었지.',
   '그런데 물(H₂O)이나 이산화 탄소(CO₂)는 어떨까? 이런 물질은 원자들이 전자를 서로 내놓고 받는 것이 아니라 전자를 함께 쓰며 결합한 분자야. 전자가 한 원자에서 다른 원자로 완전히 넘어가지 않으니 「전자를 잃었다, 얻었다」라고 말하기가 애매해져. 금속은 전자를 잃고 비금속은 전자를 얻는다고만 나누면 여기서 막혀 버려.',
   '실마리는 원자마다 전자를 당기는 힘이 다르다는 사실이야. 이 힘의 세기를 전기 음성도라고 해. 물 분자에서 산소와 수소가 전자를 함께 쓰지만 산소가 더 세게 당기니까 공유한 전자가 산소 쪽으로 치우쳐. 그러면 산소는 전자를 조금 더 얻은 것처럼, 수소는 조금 잃은 것처럼 볼 수 있어.',
   '이산화 탄소도 같아. 산소가 탄소보다 전자를 세게 당겨서 탄소와 산소 사이의 공유 전자가 산소 쪽으로 쏠려 있어. 탄소, 수소, 산소를 비교하면 산소가 가장 세고 그다음이 탄소, 수소 순이야. 반면 산소 분자(O₂)처럼 같은 원자끼리 결합하면 당기는 힘이 같아서 전자가 어느 쪽으로도 치우치지 않아.',
   '그래서 과학자들은 아이디어를 하나 냈어. 전자가 치우친 것까지 「전자가 완전히 넘어갔다」고 약속하고, 그때 각 원자가 갖게 되는 전하를 숫자로 적는 거야. 이 숫자가 산화수야. 이렇게 하면 이온 물질이든 분자든 같은 방법으로 전자의 이동을 따질 수 있어.'],
  ['MgO: 전자가 실제로 옮겨 감(Mg → Mg²⁺, O → O²⁻)', 'H₂O, CO₂: 공유 전자가 산소 쪽으로 치우침', 'O₂: 같은 원자끼리라 치우침이 없음'],
  dict(id='FG-IRDA-01', title='전자를 당기는 힘이 다르면 전자는 어떻게 될까?', kind='모형 + 표', slot='이온 결합(MgO)과 공유 결합(H₂O, CO₂, O₂)에서 전자가 옮겨 가거나 한쪽으로 치우치는 모습을 화살표로 비교한 그림',
       tableTitle='결합에 따른 전자의 모습',
       table=[['물질', '결합', '전자의 모습'], ['MgO', '이온 결합', 'Mg의 전자 2개가 O로 옮겨 감'], ['H₂O', '공유 결합', '공유 전자가 O 쪽으로 치우침'],
              ['CO₂', '공유 결합', '공유 전자가 O 쪽으로 치우침'], ['O₂', '공유 결합', '같은 원자끼리라 치우치지 않음']]),
  '표의 두 번째 열과 세 번째 열을 함께 봐. 이온 결합에서는 전자가 완전히 옮겨 가고, 공유 결합에서는 전자를 당기는 힘이 센 쪽으로 치우쳐. 같은 원자끼리 만나면 힘이 같아서 치우침이 없어.',
  ['공유 결합 분자에서 전자가 한 원자로 완전히 넘어가는 것은 아니다. 치우친 정도를 「완전히 넘어갔다」고 약속해서 계산하는 것이 산화수이다.',
   '전기 음성도가 크다는 것은 공유한 전자를 세게 당긴다는 뜻이다. 산소는 탄소·수소보다 크다.',
   '산화수는 본 개념(산소·전자 기준)을 넓힌 심화 내용이다. 본 개념에서 배운 기준과 결론이 서로 어긋나지 않는다.'],
  [('① 물 분자에서 공유 전자는 산소 쪽과 수소 쪽 중 어느 쪽으로 치우칠까?', '산소 쪽이다. 산소가 전자를 더 세게 당기기 때문이다.'), ('② O₂에서는 전자가 한쪽으로 치우칠까?', '치우치지 않는다. 같은 원자끼리라 당기는 힘이 같기 때문이다.')],
  why=('왜 금속·비금속 구분만으로는 부족할까?', '금속은 전자를 잃기 쉽고 비금속은 얻기 쉽다는 말은 이온 결합에는 잘 맞아. 하지만 비금속끼리 만든 분자에서는 어느 쪽이 전자를 얼마나 당기는지가 원자마다 달라서 따로 따져야 해.'),
  formulas=[FORMULA('전기 음성도:  O  >  C  >  H', note='산소가 공유 전자를 가장 세게 당긴다')],
  remember=['원자마다 공유한 전자를 당기는 힘(전기 음성도)이 다르다.', '공유 전자는 힘이 센 쪽(H₂O, CO₂에서는 산소)으로 치우친다.', '치우친 전자를 「완전히 넘어갔다」고 약속하고 센 전하가 산화수이다.'])

# ---- 2
U.section(t, '산화수는 어떻게 정할까?',
  '산화수는 공유 전자가 당기는 힘이 센 쪽으로 완전히 넘어갔다고 가정했을 때 각 원자가 갖는 전하이다. 홑원소물질의 원자는 0, 단원자 이온은 이온의 전하이고, 화합물에서는 O를 −2, H를 +1로 두고 산화수의 합이 0(다원자 이온은 이온의 전하)이 되도록 나머지 원자를 정한다.',
  ['산화수는 부호가 있는 정수로 쓰는 약속이야. 전자를 잃은 쪽은 +, 얻은 쪽은 −를 붙여서 +2, −2, 0처럼 적어. 규칙은 몇 개만 알면 돼.',
   '첫째, 홑원소물질을 이루는 원자의 산화수는 0이야. O₂, H₂, Fe, Cu처럼 같은 원자끼리 이루어진 물질은 당기는 힘이 같아서 전자가 치우치지 않으니까. 둘째, 단원자 이온의 산화수는 이온의 전하와 같아. Mg²⁺은 +2, Ag⁺은 +1, O²⁻은 −2야.',
   '셋째, 화합물에서 산소(O)의 산화수는 −2, 수소(H)의 산화수는 +1로 해. 산소가 수소나 탄소보다 전자를 세게 당기니까 산소는 전자를 얻은 쪽이라 −, 수소는 전자를 잃은 쪽이라 +가 되는 거지. 넷째, 중성인 화합물에서는 산화수를 모두 더하면 0이야. 다원자 이온이면 합이 이온의 전하와 같아.',
   '이제 써 보자. 물(H₂O)은 수소 2개와 산소 1개니까 2 × (+1) + (−2) = 0이 되어 합이 0이야. 이산화 탄소(CO₂)에서 탄소의 산화수를 x라고 하면 x + 2 × (−2) = 0이니까 x = +4야. 메테인(CH₄)은 x + 4 × (+1) = 0이라서 탄소가 −4야. 같은 탄소인데 +4도 되고 −4도 되지? 어떤 원자와 결합했느냐에 따라 산화수가 달라지기 때문이야.',
   '산화 철(Fe₂O₃)은 철의 산화수를 x라고 하면 2x + 3 × (−2) = 0이라서 x = +3이야. 황산 이온(SO₄²⁻)처럼 전하를 가진 다원자 이온은 합이 −2여야 하니까, 황의 산화수를 x라고 하면 x + 4 × (−2) = −2이고 x = +6이야.',
   '정리하면 순서는 이거야. 산소는 −2, 수소는 +1로 놓고, 모르는 원자의 산화수를 x로 두고, 전체 합이 0(이온이면 이온의 전하)이 되게 식을 세워서 풀어.'],
  ['H₂O: H +1, O −2 (합 2 × (+1) + (−2) = 0)', 'CO₂: C +4, O −2', 'CH₄: C −4, H +1', 'Fe₂O₃: Fe +3, O −2', 'SO₄²⁻: S +6, O −2 (합 −2)'],
  dict(id='FG-IRDA-02', title='산화수는 어떤 순서로 구할까?', kind='표형 + 순서도', slot='규칙 네 가지를 위쪽에 놓고, 아래쪽에 물질별로 식을 세워 산화수를 구하는 과정을 단계 칸으로 보인 그림',
       tableTitle='산화수 구하기',
       table=[['물질', '구하는 식', '산화수'], ['O₂', '홑원소물질', 'O 0'], ['Cu²⁺', '단원자 이온', 'Cu +2'], ['H₂O', '2 × (+1) + (−2) = 0', 'H +1, O −2'],
              ['CO₂', 'x + 2 × (−2) = 0', 'C +4'], ['CH₄', 'x + 4 × (+1) = 0', 'C −4'], ['Fe₂O₃', '2x + 3 × (−2) = 0', 'Fe +3'], ['SO₄²⁻', 'x + 4 × (−2) = −2', 'S +6']]),
  '표에서 식을 세운 뒤 x를 구하는 흐름을 따라가 봐. 산소는 −2, 수소는 +1로 먼저 놓고, 나머지 원자의 산화수를 합이 맞도록 정해.',
  ['산화수는 부호를 붙여 +4, −2, 0처럼 쓴다. 이온의 전하는 Cu²⁺처럼 숫자 다음에 부호를 쓴다.',
   '원자가 둘 이상 들어 있으면 산화수에 원자 수를 곱해서 더한다(Fe₂O₃는 철이 2개이므로 2x).',
   '과산화 수소(H₂O₂)처럼 O가 −2가 아닌 물질도 있지만, 이 파일에서는 O가 −2, H가 +1인 경우만 다룬다.',
   '탄소처럼 결합한 원자에 따라 산화수가 +4부터 −4까지 달라질 수 있다.'],
  [('① CO₂에서 C의 산화수는?', '+4이다. x + 2 × (−2) = 0이므로 x = +4이다.'), ('② Fe₂O₃에서 Fe의 산화수는?', '+3이다. 2x + 3 × (−2) = 0이므로 x = +3이다.')],
  why=('왜 O를 −2, H를 +1로 먼저 정할까?', '이 파일에 나오는 물질에서 산소는 전자를 가장 세게 당기는 쪽이고 수소는 당기는 힘이 약한 쪽이라서 산소는 −, 수소는 +가 되기 때문이야. 이 값이 정해져 있어야 나머지 원자의 산화수를 식으로 구할 수 있어.'),
  formulas=[FORMULA('CO₂ 속 C:  ', EQ('x + 2 × (−2) = 0'), '   →   x = +4'), FORMULA('Fe₂O₃ 속 Fe:  ', EQ('2x + 3 × (−2) = 0'), '   →   x = +3'),
            FORMULA('산화수의 합 = 0 (중성 화합물),   산화수의 합 = 이온의 전하 (다원자 이온)')],
  remember=['홑원소물질의 원자는 0, 단원자 이온은 이온의 전하이다.', '화합물에서 O는 −2, H는 +1이다.', '산화수의 합: 중성 화합물은 0, 다원자 이온은 이온의 전하이다.', '모르는 원자를 x로 두고 합이 맞도록 식을 세워 푼다.'])

# ---- 3
U.section(t, '산화수가 늘면 산화, 줄면 환원일까?',
  '원자가 전자를 잃으면 산화수가 커지고 전자를 얻으면 작아진다. 따라서 산화수가 증가하는 원자는 산화되고 감소하는 원자는 환원된다. 산소가 없는 반응이든 분자가 관련된 반응이든 같은 방법으로 판단할 수 있고, 증가한 산화수의 합과 감소한 산화수의 합은 같다.',
  ['본 개념에서 전자를 잃으면 산화, 얻으면 환원이라고 했지. 산화수는 전자가 이동한 것(또는 치우친 것)을 숫자로 적은 거니까, 전자를 잃으면 산화수가 커지고 전자를 얻으면 작아져.',
   '아연으로 확인해 보자. Zn이 Zn²⁺이 되면 산화수가 0에서 +2가 돼. 전자를 2개 잃어서 2만큼 커진 거야. 반대로 Cu²⁺이 Cu가 되면 +2에서 0이 되니까 2만큼 작아졌고 전자 2개를 얻은 거지. 그래서 산화수가 증가하면 산화, 감소하면 환원이라고 정리할 수 있어.',
   '이제 산소 기준과 맞는지 보자. CuO + H₂ → Cu + H₂O에서 구리의 산화수는 CuO에서 +2였다가 Cu에서 0이 돼. 줄었으니 환원이야. 수소는 H₂에서 0이었다가 H₂O에서 +1이 되니까 산화야. 산소는 −2 그대로라서 변하지 않아. 산소의 이동으로 본 결과(CuO 환원, H₂ 산화)와 똑같지?',
   '산화수가 제대로 힘을 쓰는 건 이럴 때야. CH₄ + 2O₂ → CO₂ + 2H₂O에서 탄소는 −4에서 +4로 8만큼 늘어서 산화야. 산소 원자는 0에서 −2로 줄어 환원이고, 수소는 +1 그대로야. 증가한 만큼 감소한 합도 같은지 확인해 봐. 탄소는 +8, 산소 원자 4개가 각각 2씩 줄어 합 8이야. 둘이 같아. 본 개념에서 배운 「잃은 전자 수 = 얻은 전자 수」를 산화수로 확인한 거야.',
   '정리하면 순서는 간단해. 반응 전후 각 원자의 산화수를 구하고, 늘어난 원자는 산화, 줄어든 원자는 환원이야. 산화수가 변하지 않은 원자는 판단에 쓰지 않아. 산화수가 변한 원자가 하나도 없으면 산화·환원 반응이 아니야.'],
  ['Zn → Zn²⁺: 0 → +2 (증가, 산화)', 'Cu²⁺ → Cu: +2 → 0 (감소, 환원)', 'CuO + H₂ → Cu + H₂O: Cu +2 → 0 환원, H 0 → +1 산화', 'CH₄ + 2O₂ → CO₂ + 2H₂O: C −4 → +4 산화, O 0 → −2 환원'],
  dict(id='FG-IRDA-03', title='산화수가 변하면 어떻게 판단할까?', kind='표형', slot='반응식 위에 원자별 산화수를 적고 증가는 위쪽 화살표, 감소는 아래쪽 화살표로 보인 그림',
       tableTitle='산화수의 증가와 감소',
       table=[['반응', '원자', '산화수 변화', '구분'],
              ['Zn + Cu²⁺ → Zn²⁺ + Cu', 'Zn', '0 → +2 (증가)', '산화'], ['Zn + Cu²⁺ → Zn²⁺ + Cu', 'Cu', '+2 → 0 (감소)', '환원'],
              ['2Mg + O₂ → 2MgO', 'Mg', '0 → +2 (증가)', '산화'], ['2Mg + O₂ → 2MgO', 'O', '0 → −2 (감소)', '환원'],
              ['CuO + H₂ → Cu + H₂O', 'Cu', '+2 → 0 (감소)', '환원'], ['CuO + H₂ → Cu + H₂O', 'H', '0 → +1 (증가)', '산화'],
              ['CH₄ + 2O₂ → CO₂ + 2H₂O', 'C', '−4 → +4 (증가)', '산화'], ['CH₄ + 2O₂ → CO₂ + 2H₂O', 'O', '0 → −2 (감소)', '환원']]),
  '표에서 산화수 변화 열의 화살표를 봐. 숫자가 커지면 산화, 작아지면 환원이야. 같은 반응의 두 줄에는 증가한 원자와 감소한 원자가 짝으로 나와.',
  ['산화수의 증감은 원자 단위로 따진다. 「CuO가 환원된다」는 CuO 속 Cu의 산화수가 줄었다는 뜻이다.',
   'CuO + H₂ → Cu + H₂O에서 산소는 −2 그대로이므로 판단에 쓰지 않는다.',
   '산화수가 변한 원자가 하나도 없으면 산화·환원 반응이 아니다.',
   '증가한 산화수의 합과 감소한 산화수의 합이 다르면 어디선가 잘못 센 것이다.'],
  [('① Zn + Cu²⁺ → Zn²⁺ + Cu에서 산화수가 증가하는 원자는?', 'Zn이다(0 → +2). Zn이 산화된다.'), ('② CH₄ + 2O₂ → CO₂ + 2H₂O에서 C의 산화수는 얼마나 증가할까?', '−4에서 +4가 되므로 8만큼 증가한다.')],
  why=('왜 산화수가 증가하면 산화일까?', '산화수는 전자를 잃으면 커지고 얻으면 작아지도록 정한 숫자이기 때문이야. 산화는 전자를 잃는 변화이니 산화수가 커지는 변화와 같아.'),
  formulas=[FORMULA('산화수 증가 = 산화,   산화수 감소 = 환원'), FORMULA(EQ('CH₄ + 2O₂ → CO₂ + 2H₂O'), note='C: −4 → +4 (증가 8),   O 4개: 0 → −2 (감소 2 × 4 = 8)')],
  remember=['산화수 증가 = 산화(전자를 잃음), 산화수 감소 = 환원(전자를 얻음)', '산화수가 변한 원자만 보고 판단한다.', '증가한 산화수의 합 = 감소한 산화수의 합(이동한 전자 수와 같다)'])

# ---- 4
U.section(t, '광합성과 호흡은 산소가 양쪽에 다 있는데 어떻게 판단할까?',
  '광합성과 세포호흡은 반응물과 생성물에 모두 산소가 들어 있어서 산소를 얻고 잃는 것만으로는 산화·환원을 판단하기 어렵다. 산화수로 보면 CO₂의 C는 +4, 포도당의 C는 평균 0이므로 광합성에서 C는 환원되고 세포호흡에서 C는 산화된다.',
  ['광합성 식 6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂를 다시 보자. 산소를 얻고 잃는 것으로 판단하려고 하면 막막해. 반응물에도 산소(CO₂, H₂O)가 있고 생성물에도 산소(C₆H₁₂O₆, O₂)가 있어서 어느 물질이 산소를 얻었고 잃었는지 한눈에 보이지 않거든.',
   '산화수는 이럴 때 편해. 원자마다 산화수만 구하면 되거든. CO₂에서 C는 +4야. 포도당(C₆H₁₂O₆)에서 C의 산화수를 x라고 하면 6x + 12 × (+1) + 6 × (−2) = 0이야. +12와 −12가 서로 없어지니까 6x = 0, 즉 x = 0이야. 포도당 속 탄소 6개의 산화수 평균이 0이라는 뜻이야.',
   '광합성에서 탄소는 CO₂의 +4에서 포도당의 0으로 4만큼 줄어. 산화수가 감소했으니 C는 환원돼. 그럼 늘어난 쪽은 어디일까? O₂가 되는 산소 원자 12개는 CO₂나 H₂O 속에서 −2였다가 O₂가 되면서 0이 되어 2씩 늘어. 탄소 6개가 4씩 줄어 24, 산소 원자 12개가 2씩 늘어 24라서 딱 맞아. 수소는 +1 그대로야.',
   '세포호흡은 반대 방향이야. C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O에서 탄소는 평균 0에서 +4로 4씩 늘어 산화돼. 산소 원자 12개는 O₂의 0에서 CO₂와 H₂O의 −2로 줄어 환원돼. 본 개념에서 「포도당이 산화된다」고 한 말이 산화수로 확인되는 거야.',
   '기억할 점이 있어. 포도당의 0은 탄소 6개의 평균이야. 실제로는 탄소마다 산화수가 달라서 전부 0인 건 아니야. 하지만 평균만으로도 산화·환원을 판단하는 데는 충분해.'],
  ['광합성: C +4 → 0 (감소, 환원), O₂가 되는 O −2 → 0 (증가, 산화)', '세포호흡: C 0 → +4 (증가, 산화), O₂였던 O 0 → −2 (감소, 환원)'],
  dict(id='FG-IRDA-04', title='산소가 양쪽에 있는 광합성과 호흡, 산화수로는 어떻게 읽을까?', kind='표형 + 순환도', slot='광합성과 세포호흡 순환도의 물질마다 탄소와 산소의 산화수를 적고 늘어난 쪽과 줄어든 쪽을 색으로 구분한 그림',
       tableTitle='광합성과 세포호흡의 산화수 변화',
       table=[['반응', '원자', '산화수 변화', '구분'], ['광합성', 'C', '+4 → 0 (감소)', '환원'], ['광합성', 'O₂가 되는 O', '−2 → 0 (증가)', '산화'],
              ['세포호흡', 'C', '0 → +4 (증가)', '산화'], ['세포호흡', 'O₂였던 O', '0 → −2 (감소)', '환원']]),
  '표를 위에서 아래로 읽어 봐. 광합성에서는 탄소가 환원되고 O₂가 되는 산소 쪽이 산화돼. 세포호흡에서는 그 반대야. 산소가 양쪽에 있어도 산화수는 원자마다 따로 구하니까 판단할 수 있어.',
  ['포도당 속 C의 산화수 0은 탄소 6개의 평균이다. 탄소마다 산화수가 같다는 뜻이 아니다.',
   '산화수의 변화량은 원자 1개당 값이 아니라 원자 수를 곱한 합으로 센다. 탄소는 6개이므로 4 × 6 = 24이다.',
   '포도당 속 산소(−2)와 모든 수소(+1)는 변하지 않는다. 변하는 것은 탄소와 O₂의 산소이다.'],
  [('① 6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂에서 CO₂ 속 C의 산화수는 어떻게 변할까?', '+4에서 0으로 감소하므로 환원된다.'), ('② 세포호흡에서 포도당 속 탄소는 산화일까 환원일까?', '산화수가 0에서 +4로 증가하므로 산화이다.')],
  why=('왜 광합성에서는 산소로 판단하기 어려울까?', '반응물과 생성물 양쪽에 산소 원자가 있어서 어느 물질이 산소를 얻고 잃었는지 한눈에 가려지지 않기 때문이야. 산화수는 원자마다 숫자가 바뀐 정도를 보니까 이런 경우에도 판단할 수 있어.'),
  formulas=[FORMULA('포도당 속 C:  ', EQ('6x + 12 × (+1) + 6 × (−2) = 0'), '   →   x = 0'),
            FORMULA('광합성:  C 6개 (+4 → 0) 감소 4 × 6 = 24,   O 12개 (−2 → 0) 증가 2 × 12 = 24')],
  examples_table=[['물질', 'C의 산화수', 'O의 산화수', 'H의 산화수'], ['CO₂', '+4', '−2', '—'], ['H₂O', '—', '−2', '+1'], ['C₆H₁₂O₆', '0 (평균)', '−2', '+1'], ['O₂', '—', '0', '—']],
  remember=['CO₂의 C는 +4, 포도당의 C는 평균 0이다.', '광합성에서 C는 환원(+4 → 0), 세포호흡에서 C는 산화(0 → +4)이다.', '산소가 양쪽에 있어도 산화수는 원자마다 구하면 판단할 수 있다.'])

# ---- 5
U.section(t, '산화제와 환원제는 무엇일까?',
  '다른 물질을 산화시키고 자신은 환원되는 물질이 산화제, 다른 물질을 환원시키고 자신은 산화되는 물질이 환원제이다. 산화제 속 원자는 산화수가 감소하고 환원제 속 원자는 산화수가 증가한다.',
  ['산화·환원은 항상 짝으로 일어난다고 했지. 이 짝에 이름을 붙여 볼게. 상대를 산화시키는 물질을 산화제, 상대를 환원시키는 물질을 환원제라고 해.',
   '헷갈리는 건 방향이야. 산화제는 상대의 전자를 빼앗아 상대를 산화시켜. 그러니까 산화제 자신은 전자를 얻어 환원돼. 환원제는 상대에게 전자를 내줘서 상대를 환원시켜. 그러니까 환원제 자신은 전자를 잃어 산화돼. 산화제는 자신이 환원되고, 환원제는 자신이 산화되는 거야.',
   'CuO + H₂ → Cu + H₂O에서 해 보자. 구리의 산화수가 +2에서 0으로 줄었으니 CuO가 환원돼. CuO는 H₂를 산화시켰으니 산화제야. 수소는 0에서 +1로 늘어 산화되었으니 H₂가 환원제야.',
   'Fe₂O₃ + 3CO → 2Fe + 3CO₂는 어떨까? Fe₂O₃에서 철은 +3, Fe는 0이라서 철 원자 2개가 3씩 줄어 합 6만큼 감소해. CO의 탄소는 +2이고 CO₂의 탄소는 +4라서 탄소 3개가 2씩 늘어 합 6이야. 줄어든 쪽이 든 Fe₂O₃가 산화제, 늘어난 쪽이 든 CO가 환원제야. 제철소에서 CO가 철광석의 산소를 떼어 내는 환원제 역할을 하는 거지.',
   '세포호흡은 어떨까? C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O에서 포도당 속 탄소는 산화되니까 포도당이 환원제이고, 산소 분자는 환원되니까 산소가 산화제야. 한 반응에서 산화제와 환원제는 항상 반응물 속에 짝으로 있어.'],
  ['CuO + H₂ → Cu + H₂O: 산화제 CuO, 환원제 H₂', '2Mg + O₂ → 2MgO: 산화제 O₂, 환원제 Mg', 'Fe₂O₃ + 3CO → 2Fe + 3CO₂: 산화제 Fe₂O₃, 환원제 CO', 'C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O: 산화제 O₂, 환원제 C₆H₁₂O₆'],
  dict(id='FG-IRDA-05', title='산화제와 환원제는 어떤 짝일까?', kind='표형', slot='산화제는 환원되고 환원제는 산화되는 두 물질을 서로 마주 보는 화살표로 이어 그린 그림',
       tableTitle='산화제와 환원제 찾기',
       table=[['반응', '산화제(자신은 환원)', '환원제(자신은 산화)'],
              ['Zn + Cu²⁺ → Zn²⁺ + Cu', 'Cu²⁺ (Cu +2 → 0)', 'Zn (Zn 0 → +2)'],
              ['CuO + H₂ → Cu + H₂O', 'CuO (Cu +2 → 0)', 'H₂ (H 0 → +1)'],
              ['2Mg + O₂ → 2MgO', 'O₂ (O 0 → −2)', 'Mg (Mg 0 → +2)'],
              ['Fe₂O₃ + 3CO → 2Fe + 3CO₂', 'Fe₂O₃ (Fe +3 → 0)', 'CO (C +2 → +4)'],
              ['C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O', 'O₂ (O 0 → −2)', 'C₆H₁₂O₆ (C 0 → +4)']]),
  '표의 두 번째 열은 산화수가 줄어든 원자가 든 물질이고 세 번째 열은 늘어난 원자가 든 물질이야. 산화제는 환원되는 물질, 환원제는 산화되는 물질이야.',
  ['「산화제가 산화된다」고 쓰지 않는다. 산화제는 상대를 산화시키고 자신은 환원된다.',
   '산화제와 환원제는 반응식 왼쪽(반응물)에서 고른다. 생성물은 산화제나 환원제가 아니다.',
   '한 반응에서 산화제와 환원제는 항상 짝으로 나온다.'],
  [('① Zn + Cu²⁺ → Zn²⁺ + Cu에서 산화제는?', 'Cu²⁺이다. 산화수가 +2에서 0으로 줄어 자신은 환원되고 Zn을 산화시킨다.'), ('② 2Mg + O₂ → 2MgO에서 환원제는?', 'Mg이다. 산화수가 0에서 +2로 늘어 자신은 산화되고 O₂를 환원시킨다.')],
  why=('왜 산화제는 자신이 환원될까?', '산화제는 상대에게서 전자를 빼앗아 상대를 산화시키기 때문이야. 전자를 얻은 산화제 자신은 산화수가 줄어 환원되는 거지.'),
  formulas=[FORMULA('산화제:  남을 산화시킴  =  자신은 환원 (산화수 감소)'), FORMULA('환원제:  남을 환원시킴  =  자신은 산화 (산화수 증가)')],
  remember=['산화제 = 상대를 산화시키고 자신은 환원(산화수 감소)', '환원제 = 상대를 환원시키고 자신은 산화(산화수 증가)', '산화제와 환원제는 반응물 속에서 짝으로 찾는다.'])

# ---------------- 심화 문항 ----------------
TAG = {1: '[심화 · 그림 2] ', 2: '[심화 · 그림 4] ', 3: '[심화 · 그림 5] '}
def adv(n, fig, sec, stem, material, boxes, pos, comm):
    return dict(topic=TID, diff='어', fig=fig, concept=f'{TID}-T#{sec}', kind='combo', ask='true', pos=pos,
                stem=TAG[n] + stem, material=material, boxes=boxes, commentary=comm)
ADVANCED = [
 adv(1, 'FG-IRDA-02', 2, '표는 세 물질 (가)~(다)와 산화수를 구할 원자 X를 나타낸 것이다. 화합물에서 O의 산화수는 −2, H의 산화수는 +1이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
   [['물질', 'X'], ['(가) CO₂', 'C'], ['(나) CH₄', 'C'], ['(다) SO₄²⁻', 'S']],
   [('ㄱ', ('(가)에서 X의 산화수는 +4이다.', True, 'x + 2 × (−2) = 0이므로 x = +4이다.')),
    ('ㄴ', ('(나)에서 X의 산화수는 +4이다.', False, 'x + 4 × (+1) = 0이므로 x = −4이다. +4가 아니다.')),
    ('ㄷ', ('(다)에서 X의 산화수는 (가)에서 X의 산화수보다 크다.', True, 'SO₄²⁻은 합이 −2이므로 x + 4 × (−2) = −2에서 x = +6이고, (가)의 +4보다 크다.'))], 2,
   dict(concepts=['산화수 규칙: 화합물에서 O는 −2, H는 +1이고, 중성 화합물은 산화수의 합이 0이다.',
                  '다원자 이온에서는 산화수의 합이 이온의 전하와 같다.',
                  '같은 탄소도 결합한 원자에 따라 산화수가 달라진다.'],
        strategy=['(가)~(다)에서 X의 산화수를 x로 놓는다.',
                  '원자 수를 곱해 산화수의 합을 식으로 쓴다(중성이면 0, 이온이면 이온의 전하).',
                  '식을 풀어 x를 구한다.',
                  '구한 값으로 보기를 판정하고 크기를 비교한다.'],
        traps=['(가)와 (나)는 같은 탄소인데 산화수의 부호가 반대이다. CH₄에서는 H가 +1이어서 C가 −4이다.',
               '(다)는 이온이므로 합이 0이 아니라 −2이다. 0으로 놓으면 x = +8이 되어 틀린다.'],
        solution=['(가) CO₂: x + 2 × (−2) = 0이므로 C는 +4이다.',
                  '(나) CH₄: x + 4 × (+1) = 0이므로 C는 −4이다.',
                  '(다) SO₄²⁻: x + 4 × (−2) = −2이므로 S는 +6이다.',
                  'ㄱ(○): (가)에서 C는 +4이다. ㄴ(×): (나)에서 C는 −4이다. ㄷ(○): +6은 +4보다 크다.'])),
 adv(2, 'FG-IRDA-04', 4, '표는 광합성 (가)와 세포호흡 (나)의 반응식이다. 화합물에서 H의 산화수는 +1, O의 산화수는 −2이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
   [['반응', '반응식'], ['(가) 광합성', '6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂'], ['(나) 세포호흡', 'C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O']],
   [('ㄱ', ('(나)에서 C₆H₁₂O₆ 속 C는 환원된다.', False, 'C의 산화수가 평균 0에서 +4로 증가하므로 산화된다.')),
    ('ㄴ', ('(가)에서 CO₂ 속 C의 산화수는 4만큼 감소한다.', True, 'CO₂의 C는 +4이고 C₆H₁₂O₆의 C는 평균 0이므로 4만큼 감소한다.')),
    ('ㄷ', ('(가)에서 O₂가 되는 산소 원자 12개의 산화수는 모두 합쳐 24만큼 증가한다.', True, '−2에서 0으로 2씩 증가하고 12개이므로 2 × 12 = 24이다. C 6개의 감소 합 4 × 6 = 24와 같다.'))], 4,
   dict(concepts=['C₆H₁₂O₆에서 C의 산화수는 6x + 12 × (+1) + 6 × (−2) = 0으로 구하며 평균이 0이다.',
                  '산화수 감소는 환원, 증가는 산화이다. 광합성에서 C는 환원되고 세포호흡에서 C는 산화된다.',
                  '증가한 산화수의 합과 감소한 산화수의 합은 같다(전자 수가 같다).'],
        strategy=['H는 +1, O는 −2로 놓고 CO₂와 C₆H₁₂O₆에서 C의 산화수를 구한다(+4, 0).',
                  '광합성과 세포호흡에서 C의 산화수가 어떻게 변하는지 비교해 ㄱ·ㄴ을 판정한다.',
                  'C 원자 수를 곱해 감소량의 합을 구한다.',
                  'O₂가 되는 산소 원자 수에 2를 곱해 증가량을 구하고 ㄷ을 판정하며 두 합이 같은지 확인한다.'],
        traps=['포도당 속 C의 산화수를 +4나 −4로 착각하기 쉽다. H 12개의 +12와 O 6개의 −12가 서로 없어지므로 C의 합은 0이다.',
               '산화수의 변화량은 원자 1개당 값이 아니라 원자 수를 곱한 합으로 센다. C는 6개이므로 4 × 6 = 24이다.',
               '산소가 반응식 양쪽에 있어도 산화수가 변하는 것은 O₂가 되는 산소뿐이다. 포도당 속 산소는 −2 그대로이다.'],
        solution=['CO₂에서 C는 +4이고 C₆H₁₂O₆에서 C는 평균 0이다.',
                  'ㄱ(×): (나)에서 C는 0에서 +4로 증가하므로 산화된다.',
                  'ㄴ(○): (가)에서 CO₂ 속 C는 +4에서 0으로 4만큼 감소한다.',
                  'ㄷ(○): (가)에서 C 6개의 감소 합은 4 × 6 = 24이고, O₂가 되는 산소 원자 12개는 −2에서 0으로 2 × 12 = 24만큼 증가해 서로 같다.'])),
 adv(3, 'FG-IRDA-05', 5, '표는 두 반응 (가)와 (나)의 반응식이다. 화합물에서 O의 산화수는 −2, H의 산화수는 +1이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
   [['반응', '반응식'], ['(가)', 'Fe₂O₃ + 3CO → 2Fe + 3CO₂'], ['(나)', 'CH₄ + 2O₂ → CO₂ + 2H₂O']],
   [('ㄱ', ('(가)에서 산화제는 Fe₂O₃이다.', True, 'Fe가 +3에서 0으로 감소하므로 Fe₂O₃가 환원되고, 환원되는 물질이 산화제이다.')),
    ('ㄴ', ('(가)에서 CO 속 C의 산화수는 2만큼 증가한다.', True, 'CO의 C는 +2, CO₂의 C는 +4이므로 2만큼 증가한다.')),
    ('ㄷ', ('(나)에서 산화수가 감소하는 원자는 H이다.', False, 'H는 CH₄와 H₂O에서 모두 +1이어서 변하지 않는다. 감소하는 원자는 O₂의 O(0 → −2)이다.'))], 1,
   dict(concepts=['산화수가 감소하는 원자가 든 반응물이 산화제이고(자신은 환원), 증가하는 원자가 든 반응물이 환원제이다(자신은 산화).',
                  'CO에서 O가 −2이므로 C는 +2이다.',
                  '연소에서는 O₂의 O가 0에서 −2로 감소하고 연료의 C는 증가한다.'],
        strategy=['(가)와 (나)에서 원자별 산화수를 구한다(O −2, H +1을 이용).',
                  '산화수가 증가하거나 감소하는 원자를 찾는다.',
                  '감소한 원자가 든 반응물을 산화제, 증가한 원자가 든 반응물을 환원제로 정한다.',
                  '보기마다 원자 이름과 증감량을 비교한다.'],
        traps=['CO 속 C의 산화수를 0이나 +4로 착각하기 쉽다. O가 −2이므로 C는 +2이다.',
               '「산화제는 산화된다」로 거꾸로 생각하기 쉽다. 산화제는 자신이 환원된다.',
               '(나)에서 H는 CH₄와 H₂O에서 모두 +1이라 변하지 않는다. 감소하는 원자는 O이다.'],
        solution=['(가): Fe는 +3에서 0으로 감소하고, C는 +2에서 +4로 증가한다. 따라서 Fe₂O₃는 산화제, CO는 환원제이다.',
                  '(나): C는 −4에서 +4로 증가하고, O는 0에서 −2로 감소하며, H는 +1 그대로이다.',
                  'ㄱ(○): 산화수가 감소하는 Fe가 든 Fe₂O₃가 산화제이다.',
                  'ㄴ(○): CO 속 C는 +2에서 +4로 2만큼 증가한다.',
                  'ㄷ(×): 감소하는 원자는 H가 아니라 O이다.'])),
]
BASIS = {1: ['IS2-AD-01-T#2'], 2: ['IS2-AD-01-T#3', 'IS2-AD-01-T#4'], 3: ['IS2-AD-01-T#3', 'IS2-AD-01-T#5']}


# ---------------- 전체 개념도 FG-IRDA-MAP (개념정리의 마지막 위치) ----------------
MAP_DIR = '/workspace/h1s2/concept_map'
MAP_FID = 'FG-IRDA-MAP'
MAP_TITLE = '산화수로 보면, 산화·환원은 어떻게 판단할까?'
MAP_POINTS = ['원자마다 전자를 당기는 힘이 달라 공유 전자가 치우친다 (O > C > H)',
              '산화수: 홑원소물질 0, 화합물에서 O −2, H +1, 합은 0',
              '산화수가 늘면 산화, 줄면 환원, 늘어난 합 = 줄어든 합',
              'CO₂의 C +4, 포도당의 C 평균 0: 광합성은 C 환원, 호흡은 C 산화',
              '산화제는 자신이 환원, 환원제는 자신이 산화']
MAP_CELLS = ['전자를 당기는 힘이 다르다', '산화수는 어떻게 정할까?', '산화수가 늘면 산화, 줄면 환원', '산소가 양쪽에 있어도 판단할 수 있다', '산화제와 환원제']

def map_overview(d):
    from PIL import Image
    im = Image.open(f'{MAP_DIR}/{MAP_FID}.png')
    lab = json.load(open(f'{MAP_DIR}/labels/{MAP_FID}.json', encoding='utf8'))
    return dict(figureId=MAP_FID, figureNo=len(d['figures']) + 1, title=MAP_TITLE, kind='전체 개념도(인포그래픽)',
                placement='개념정리 마지막(5. 산화제와 환원제 한눈에 정리 다음)',
                afterTopicId=d['topics'][-1]['topicId'], afterSectionNo=d['topics'][-1]['sections'][-1]['sectionNo'],
                sourceConceptIds=[f"{TID}-T#{n}" for n in range(1, 6)], cells=MAP_CELLS, keyPoints=MAP_POINTS,
                files=dict(png=f'concept_map/{MAP_FID}.png', webp=f'concept_map/webp/{MAP_FID}.webp', base=f'concept_map/base/{MAP_FID}.webp', labels=f'concept_map/labels/{MAP_FID}.json'),
                width=im.size[0], height=im.size[1], labelCount=len(lab['labels']), minFontPx=32)

def map_slices(tmp_dir):
    """개념도 PNG를 칸 사이 빈 줄에서 위·아래 둘로 잘라 쪽마다 한 장씩 넣는다(원본 PNG는 그대로)."""
    from PIL import Image
    import numpy as np
    im = Image.open(f'{MAP_DIR}/{MAP_FID}.png').convert('RGB')
    lab = json.load(open(f'{MAP_DIR}/labels/{MAP_FID}.json', encoding='utf8')); H = lab['canvas'][1]
    a_ = np.asarray(im).astype(int); bg = a_[2, 2]
    blank = (np.abs(a_ - bg).max(axis=2) < 6).all(axis=1)          # 한 줄이 통째로 바탕색인 줄 = 칸 사이 빈 줄
    runs = []; i = 0
    while i < len(blank):
        if blank[i]:
            j = i
            while j < len(blank) and blank[j]: j += 1
            runs.append((i, j)); i = j
        else: i += 1
    runs = [r for r in runs if 0.35*H < (r[0]+r[1])/2 < 0.65*H]
    assert runs, '자를 빈 줄이 없음'
    r0, r1 = min(runs, key=lambda r: abs((r[0]+r[1])/2 - 0.53*H)); split = (r0 + r1)//2
    os.makedirs(tmp_dir, exist_ok=True)
    a, b = f'{tmp_dir}/{MAP_FID}_1.png', f'{tmp_dir}/{MAP_FID}_2.png'
    im.crop((0, 0, im.size[0], split)).save(a); im.crop((0, split, im.size[0], im.size[1])).save(b)
    return a, b

def map_block(w, fig, teacher):
    import tempfile
    a, b = map_slices(tempfile.mkdtemp())
    alt = f"전체 개념도. {fig['title']} " + ' / '.join(fig['cells']) + ' / ' + ' / '.join(fig['keyPoints'])
    if teacher:
        h = w.heading(f"전체 개념도 · 그림 {fig['figureNo']} ({fig['figureId']})", 13, '1F3864', 8, 4); w.page_break_before(h)
        w.para('개념정리의 마지막 위치에 넣는 전체 개념도이다. 다섯 소주제(1~5)의 핵심을 한 장으로 모았다. 그림 파일: ' + fig['files']['png'] +
               f" ({fig['width']}×{fig['height']}px, 글자 {fig['minFontPx']}px 이상). 쪽 나눔을 위해 위·아래 두 쪽에 나누어 넣었다.", 9.5, False, '666666', after=4)
    w.picture(a, alt, 16.2, keep_next=False)
    w.page_break_before(w.para('', 2))
    w.picture(b, alt, 16.2, keep_next=False)
    w.para(f"그림 {fig['figureNo']}. {fig['title']}", 10, True, '444444', WD_ALIGN_PARAGRAPH.CENTER, 4)

def build_data():
    d = finalize(U, [], [], [], ADVANCED)
    for it in d['advanced']:
        b = BASIS[it['advancedNo']]
        for x in (it.get('boxes') or []) + it['options']: x['basis'] = list(b)
    d['unit']['parentUnitId'] = 'H1S2-02'; d['unit']['kind'] = '심화학습 파일'
    ov = map_overview(d); d['overviewFigures'] = [ov]; d['topics'][-1]['overviewFigureId'] = ov['figureId']
    return d

def check(d):
    errs, warns = validate(U, d)
    errs = [e for e in errs if not re.match(r'FG-IRDA-\d+: 지문 \d+개', e)]
    for w_ in warns: print('WARN', w_)
    if errs:
        for e in errs: print('ERR', e)
        raise SystemExit(f'검증 오류 {len(errs)}건')

# ---------------- DOCX ----------------
class SWA(SW):
    def formula(self, f):
        if self.math_mode == 'table': return self.formula_table(f)
        return W.formula(self, f)

def figure_box(w, d, s, fig):
    users = [f"심화 {it['advancedNo']}" for it in d['advanced'] if it['figureId'] == fig['figureId']]
    w.box(f"[그림 자리 {fig['figureNo']}] {fig['figureId']} · 인포그래픽 칸 · 4:3 · 나중에 채움(컨펌 후)",
          [f"제목(질문형): {fig['title']}", f"형식: {fig['kind']}", f"칸 메모(한 줄): {fig['slot']}",
           '문제 자료로 재사용: ' + (', '.join(users) if users else '-')], 'F7F7F7', '7A4B00', style='dashed')

def render_item(w, it, label, student_tag=False):
    mat = it.get('material')
    title = f"{label} · {it['itemId']} · {it['difficulty']} · {it['figureId']}"
    w.para(title, 10.5, True, '1F3864', after=2); w.para('자료', 10, True, '444444', after=2); w.grid(mat, True)
    lines = [it['stem']] + [f"{b['label']}. {b['text']}" for b in it['boxes']] + [f"{CIRC[i]} {o['text']}" for i, o in enumerate(it['options'])]
    w.box('문제', lines, 'FFFFFF')
    rows = [['선지', '판정', '이유']]
    for b in it['boxes']: rows.append([b['label'], '○' if b['truth'] else '×', b['reason']])
    for i, o in enumerate(it['options']): rows.append([CIRC[i], '○' if o['isAnswer'] else '×', o['reason']])
    w.grid(rows, True, [1.2, 1.2, 14.6], size=9.5)
    w.para(f"정답 {CIRC[it['answerIndex']]}", 10, True, '1E6B3A', after=4)

def build_teacher(d, path):
    w = SWA(); doc = w.doc; u = d['unit']; secs = [s for t in d['topics'] for s in t['sections']]
    w.heading(f"모페스쿨 - {COURSE} · {u['unitNo']}단원 산화와 환원 · 심화학습", 20, '1F3864', 2, 0)
    w.heading('산화수로 보는 산화·환원', 16, '2E5597', 2, 0)
    w.para(f"문서 단원 코드 {u['unitId']} (본 원고 {u['parentUnitId']}의 심화학습 파일) · 성취기준 " + ', '.join(f'[{s}]' for s in u['standards']) +
           " · 구조: 개념 > 심화(개념과 풀이)", 9.5, False, '666666', after=6)
    w.box('이 파일의 구성', [
        f"토픽 {len(d['topics'])}개(심화) · 개념 소주제 {len(secs)}개 · 그림 칸 {len(d['figures'])}개 · 전체 개념도 {len(d['overviewFigures'])}장({MAP_FID}, 개념 맨 끝)",
        f"심화 5지선다 {len(d['advanced'])}문항(문항마다 핵심 개념·풀이 전략·함정·풀이)",
        '개념은 대화체(~야), 문제는 시험체(~다). 캐릭터·말풍선·이름 라벨 없음. 숫자는 깨끗한 정수. 수식은 Word 수식 개체로 조판했고 아래·위 첨자와 빼기(−)는 진짜 첨자·진짜 −.',
        '소주제 그림은 칸(figureId + 한 줄 메모)만 남겼다. 문제에 필요한 값은 칸 아래 자료 표가 원본이다. 소주제 인포그래픽은 컨펌 후 마지막에 채운다. 전체 개념도(FG-IRDA-MAP)는 완성본을 개념 맨 끝에 넣었다.'], 'FFF8E1', '7A4B00')
    w.para(u['intro'], 10.5, False, '444444', after=6)
    rows = [['토픽 ID', '구분', '이름', '소주제', '그림 칸']]
    for t in d['topics']: rows.append([t['topicId'], t['status'], t['name'], ', '.join(str(s['sectionNo']) for s in t['sections']), ', '.join(s['figureId'] for s in t['sections'])])
    w.grid(rows, True, [2.6, 1.2, 4.2, 2.0, 7.0], size=9.5)
    w.box('기존 앵커와 신규 ID', u['anchors'], 'F2F2F2')
    w.heading('Ⅰ. 개념', 17, '1F3864', 4, 6)
    for t in d['topics']:
        w.heading(f"{t['topicId']} · {t['name']}  [{t['status']}]", 14, '2E5597', 6, 10)
        w.para('성취기준 ' + ', '.join(f'[{s}]' for s in t['standards']), 9.5, False, '666666', after=4)
        for s in t['sections']:
            fig = next(f for f in d['figures'] if f['figureId'] == s['figureId'])
            w.heading(f"{s['sectionNo']}. {s['title']}", 13)
            w.box('요점', [s['point']], 'FFF3C4', '7A4B00')
            w.para('이야기', 11, True, '1F3864')
            for ln in s['story']: w.para(ln)
            for f in s['formulas']: w.formula(f)
            if s['examples']: w.box('예시 정리', ['• ' + e for e in s['examples']], 'FFFFFF')
            if s.get('remember'): w.box('꼭 기억하기', ['• ' + e for e in s['remember']], 'FFF3C4', '7A4B00')
            if s.get('examplesTable'): w.grid(s['examplesTable'], True, None, size=9.5)
            figure_box(w, d, s, fig)
            w.para(f"그림 {fig['figureNo']}. " + fig['title'], 10, True, '444444', WD_ALIGN_PARAGRAPH.CENTER, 4)
            if fig.get('table'):
                w.para(f"자료 표(그림 {fig['figureNo']}에 들어갈 값 · {fig['tableTitle']})", 10, True, '444444', after=2); w.grid(fig['table'], True)
            w.box('그림 설명', [s['figureExplain']], 'E6F4EA', '1E6B3A')
            if s['why']: w.box('Why? 그럴까?  ' + s['why'][0], [s['why'][1]], 'E3F0FF', '1F3F7A')
            w.box('주의하기', s['caution'], 'FDE7E7', '8A1C1C')
            lines = []
            for q, a in s['checks']: lines += [q, '→ ' + a]
            w.box('짧은 점검', lines, 'F2F2F2')
        w.box(f"한눈에 정리 · {t['name']}", ['• ' + r for r in t['recap']], 'FFF8E1', '7A4B00')
    for ov in d['overviewFigures']: map_block(w, ov, True)
    w.heading('Ⅱ. 심화 — 개념과 풀이 (수능형)', 17, '1F3864', 10, 6)
    w.box('심화 단계의 약속', ['앞의 개념을 한 문제에서 엮어 자료를 해석하고 계산하는 수능형 문항이다.',
        '문항마다 「핵심 개념(어떤 개념이 결합되었나) → 풀이 전략(단계별) → 함정 포인트 → 풀이」를 붙였다. 학생용은 문제 쪽 다음 장에 개념과 풀이를 둔다.',
        '근거(basis)는 문항이 쓰는 개념 소주제의 conceptRef(IS2-AD-01-T#n)로 적었다. 이 파일에는 O/X 지문이 없다.'], 'FFF8E1', '7A4B00')
    for it in d['advanced']:
        render_item(w, it, f"심화 {it['advancedNo']}"); render_comm(w, it, False)
    pa = positions(d['advanced'])
    w.box('심화 점검표', ['정답 위치(심화): ' + ' / '.join(f"{CIRC[i]} {pa[i]}문항" for i in range(5)),
        '문항 → 정답: ' + ', '.join(f"{it['advancedNo']}번 {CIRC[it['answerIndex']]}" for it in d['advanced'])], 'F2F2F2')
    doc.save(path)

def build_student(d, path, math_mode='omml'):
    w = SWA(); w.math_mode = math_mode; doc = w.doc; u = d['unit']
    secs = [(t, s) for t in d['topics'] for s in t['sections']]
    w.footer(f"모페스쿨 · {COURSE} · {u['unitNo']}단원 심화 · 산화수로 보는 산화·환원")
    w.para(f'모페스쿨 · {COURSE}', 11, True, '2E5597', after=2)
    w.heading(f"{u['unitNo']}단원 심화  산화수로 보는 산화·환원", 22, '1F3864', 4, 0)
    w.para('이름 ____________________     날짜 ____________     점수 ________', 10.5, False, '444444', after=8)
    w.para(clean(u['intro']), 10.5, False, '444444', after=8)
    w.box('이 파일의 공부 순서', ['Ⅰ 개념 — 전자를 당기는 힘에서 출발해 산화수의 뜻과 규칙, 산화수로 보는 산화·환원, 산화제와 환원제를 이해한다. 개념의 마지막 쪽에 전체 개념도가 있다.',
        'Ⅱ 심화 — 수능형 문제를 풀고, 다음 쪽의 「개념과 풀이」로 어떻게 풀지 익힌다.',
        '정답과 해설 — 맨 뒤에 모았다. 먼저 풀어 보고 확인하자.'], 'FFF8E1', '7A4B00')
    w.para('차례 (개념)', 11, True, '1F3864', after=2)
    w.grid([['번호', '소주제']] + [[str(s['sectionNo']), s['title']] for _, s in secs], True, [1.6, 15.4], size=10)
    fig_by_id = {f['figureId']: f for f in d['figures']}
    for k, (t, s) in enumerate(secs):
        fig = fig_by_id[s['figureId']]
        h = w.heading(f"Ⅰ 개념 · {t['name']}", 10, '2E5597', 2, 0); w.page_break_before(h)
        w.heading(f"{s['sectionNo']}. {s['title']}", 15, '1F3864', 4, 2)
        w.box('요점', [clean(s['point'])], 'FFF3C4', '7A4B00')
        for ln in s['story']: w.para(clean(ln))
        for f in s['formulas']: w.formula(f)
        if s['examples']: w.box('예시 정리', ['• ' + clean(e) for e in s['examples']], 'FFFFFF')
        if s.get('remember'): w.box('꼭 기억하기', ['• ' + clean(e) for e in s['remember']], 'FFF3C4', '7A4B00')
        if s.get('examplesTable'): w.grid(s['examplesTable'], True, None, size=9.5)
        w.blank_box(5.2)
        cp = w.para(f"그림 {fig['figureNo']}. {fig['title']}", 10, True, '444444', WD_ALIGN_PARAGRAPH.CENTER, 6); cp.paragraph_format.space_before = Pt(4)
        w.para(f"그림 {fig['figureNo']}의 자료 ({fig['tableTitle']})", 10, True, '444444', after=2); w.grid(fig['table'], True, None, size=9.5)
        w.box('그림 설명', [clean(s['figureExplain'])], 'E6F4EA', '1E6B3A')
        w.box('Why? 그럴까?  ' + s['why'][0], [clean(s['why'][1])], 'E3F0FF', '1F3F7A')
        lines = []
        for q, a in s['checks']: lines += [clean(q), '답: ______________________________________________']
        bx = [('주의하기', [clean(x) for x in s['caution']], 'FDE7E7', '8A1C1C'), ('짧은 점검', lines, 'F2F2F2', '333333')]
        if k == len(secs) - 1: bx.append((f"한눈에 정리 · {t['name']}", ['• ' + clean(r) for r in t['recap']], 'FFF8E1', '7A4B00'))
        w.box2(bx)
    for ov in d['overviewFigures']:
        h = w.heading('Ⅰ 개념 · 전체 개념도', 10, '2E5597', 2, 0); w.page_break_before(h)
        map_block(w, ov, False)
    def render_q(it, no):
        stem = strip_tag(clean(it['stem']))
        p = w.para(f"{no}. {stem}", 10.5, True, None, after=3); p.paragraph_format.keep_with_next = True
        t_ = w.grid(it['material'], True, None, size=9.5)
        for r_ in t_.rows:
            for c in r_.cells:
                for pp in c.paragraphs: pp.paragraph_format.keep_with_next = True
        w.box('<보기>', [f"{b['label']}. {clean(b['text'])}" for b in it['boxes']], 'FFFFFF')
        for i, o in enumerate(it['options']):
            p = w.para(f"{CIRC[i]}  {clean(o['text'])}", 10.5, False, None, after=2)
            p.paragraph_format.left_indent = Cm(0.6); p.paragraph_format.keep_with_next = (i < 4)
        w.para('정답 (      )', 10, True, '444444', WD_ALIGN_PARAGRAPH.RIGHT, 8)
    h = w.heading('Ⅱ 심화 — 수능형 문제와 개념과 풀이', 18, '1F3864', 6, 0); w.page_break_before(h)
    w.para('수능형 문제이다. 한 문제 안에 여러 개념이 섞여 있다. 먼저 스스로 풀고, 다음 쪽의 「개념과 풀이」에서 어떤 개념이 쓰였고 어떤 순서로 풀며 어디서 틀리기 쉬운지 확인한다.', 10, False, '555555', after=6)
    for i, it in enumerate(d['advanced'], 1):
        if i > 1:
            h = w.heading(f"Ⅱ 심화 {i}", 10, '2E5597', 2, 0); w.page_break_before(h)
        render_q(it, i)
        h = w.heading(f"심화 {i}.  개념과 풀이", 14, '1F3864', 2, 0); w.page_break_before(h)
        render_comm(w, it, True)
    h = w.heading('정답과 해설', 18, '1F3864', 6, 0); w.page_break_before(h)
    w.heading('Ⅰ 개념 · 짧은 점검', 13, '2E5597', 2, 4)
    for t, s in secs:
        lines = []
        for q, a in s['checks']: lines += [clean(q), '→ ' + clean(a)]
        w.box(f"{s['sectionNo']}. {s['title']}", lines, 'F7F7F7')
    h = w.heading('Ⅱ 심화 · 정답과 해설', 13, '2E5597', 6, 4); w.page_break_before(h)
    for i, it in enumerate(d['advanced'], 1):
        p = w.para(f"{i}번   정답 {CIRC[it['answerIndex']]}", 10.5, True, '1E6B3A', after=2); p.paragraph_format.keep_with_next = True
        rows = [['선지', '판정', '이유']]
        for b in it['boxes']: rows.append([b['label'], '○' if b['truth'] else '×', clean(b['reason'])])
        for j, o in enumerate(it['options']): rows.append([CIRC[j], '○' if o['isAnswer'] else '×', clean(o['reason'])])
        w.grid(rows, True, [1.2, 1.2, 14.6], size=9.5)
    w.para('심화 정답 한눈에 보기(풀이는 심화 장에 있다):  ' + ',  '.join(f"{i}번 {CIRC[it['answerIndex']]}" for i, it in enumerate(d['advanced'], 1)), 10, True, '1E6B3A', after=2)
    doc.save(path)
    leaked = []
    for p_ in doc.paragraphs:
        if ANY_ID.search(p_.text): leaked.append(p_.text[:60])
    for t_ in doc.tables:
        for r_ in t_.rows:
            for c_ in r_.cells:
                if ANY_ID.search(c_.text): leaked.append(c_.text[:60])
    if leaked: raise SystemExit('학생용에 내부 ID 노출: ' + str(leaked[:5]))

def make_all(d, outd):
    os.makedirs(outd, exist_ok=True)
    build_teacher(d, f'{outd}/{STEM}.docx')
    build_student(d, f'{outd}/{STEM}_학생용.docx', 'omml')
    tmp = f'{outd}/_pdfsrc_{STEM}.docx'
    build_student(d, tmp, 'table')
    subprocess.run(['soffice', '--headless', '--convert-to', 'pdf', '--outdir', outd, tmp], capture_output=True, text=True, timeout=300)
    pdf_tmp = f'{outd}/_pdfsrc_{STEM}.pdf'
    if os.path.exists(pdf_tmp): os.replace(pdf_tmp, f'{outd}/{STEM}_학생용.pdf')
    os.remove(tmp)
    with open(f'{outd}/{STEM}_data.json', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(d, f, ensure_ascii=False, indent=2); f.write('\n')

if __name__ == '__main__':
    outd = sys.argv[1] if len(sys.argv) > 1 else '/workspace/h1s2/advanced'
    d = build_data(); check(d); make_all(d, outd)
    print('saved to', outd)
    print('sections', sum(len(t['sections']) for t in d['topics']), 'figures', len(d['figures']), 'advanced', [(i['itemId'], CIRC[i['answerIndex']], [o['text'] for o in i['options']]) for i in d['advanced']])
