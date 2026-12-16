"""초3~6 국어 단원 데이터 도우미. 데이터 파일(u31.py …)이 이 함수들로 단원을 적는다."""

DOMAINS = {'listen': '듣기·말하기', 'read': '읽기', 'write': '쓰기', 'grammar': '문법', 'lit': '문학', 'media': '매체'}
KINDS = ('meaning', 'why', 'remember')


def U(code, slug, title, std, dom, goal, learned, cards, probs, note=None):
    return dict(code=code, slug=slug, title=title, std=std, dom=dom, goal=goal, learned=learned, cards=cards, probs=probs, note=note)


def C(kind, title, lines, board):
    assert kind in KINDS, kind
    return dict(kind=kind, title=title, lines=lines, board=board)


def ch(stem, opts, ans, explain, hint, passage=None, adv=False):
    return dict(type='choice', stem=stem, opts=opts, ans=ans, explain=explain, hint=hint, passage=passage, adv=adv)


def ox(stem, ans, explain, hint, passage=None, adv=False):
    return dict(type='ox', stem=stem, opts=['O', 'X'], ans=0 if ans else 1, explain=explain, hint=hint, passage=passage, adv=adv)


def od(stem, items, explain, hint, passage=None, adv=False):
    return dict(type='order', stem=stem, opts=items, ans=-1, explain=explain, hint=hint, passage=passage, adv=adv)


def pk(stem, sentences, ans, explain, hint, adv=False):
    return dict(type='pick', stem=stem, opts=sentences, ans=ans, explain=explain, hint=hint, passage=None, adv=adv)
