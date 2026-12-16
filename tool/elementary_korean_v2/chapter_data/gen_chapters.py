#!/usr/bin/env python3
"""나머지 21단원 챕터 데이터(s11/s12/s21/s22.py) → lib/src/data/chapters_*.dart 생성기.

    python3 tool/chapter_data/gen_chapters.py

생성된 Dart 파일은 손으로 고치지 말고 이 폴더의 데이터 파일을 고친 뒤 다시 만든다.
"""
from __future__ import annotations

import importlib.util
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIB = HERE.parent.parent / 'lib' / 'src' / 'data'

KINDS = ['who', 'where', 'how', 'did']
TERM = {'1-1': '1학년 1학기', '1-2': '1학년 2학기', '2-1': '2학년 1학기', '2-2': '2학년 2학기'}

PUNCT_WHY = {
    '.': '마침표(.)는 알려 주는 말이나 마음을 차분히 끝낼 때 써요.',
    '?': '물음표(?)는 궁금한 것을 묻고 대답을 기다릴 때 써요.',
    '!': '느낌표(!)는 기쁘거나 놀란 마음을 힘주어 말할 때 써요.',
}

# (틀린 부호, 정답 부호) → 웃긴 반응 틀
PUNCT_OOPS = {
    ('!', '.'): '"{l}!" 하고 크게 외쳤어요. 깜짝! 지금은 차분히 말할 때예요.',
    ('?', '.'): '"{l}?" 하고 물으니 헷갈리는 것처럼 들려요. 지금은 알려 주는 말이에요.',
    ('.', '!'): '"{l}." 조금 시큰둥하게 들려요. 표정처럼 마음을 힘주어 말해 봐요!',
    ('?', '!'): '"{l}?" 하고 물으니 정말인지 헷갈려하는 것 같아요. 표정을 다시 보세요!',
    ('!', '?'): '"{l}!" 묻는 말인데 소리를 꽥 질렀어요. 듣는 친구가 깜짝 놀라요!',
    ('.', '?'): '"{l}." 혼잣말처럼 들려서 아무도 대답하지 않아요. 대답을 기다리는 표는?',
}


def q(s: str) -> str:
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


def load(name: str):
    spec = importlib.util.spec_from_file_location(name, HERE / f'{name}.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.CHAPTERS


def story(s, slug, n) -> str:
    title, art, narr, question, before, after, full, choices = s
    assert sum(1 for c in choices if c[1]) == 1, title
    assert len({c[0] for c in choices}) == len(choices), title
    out = [
        '  StoryScene(',
        f'    title: {q(title)},',
        f'    art: ArtScene.{art},',
        f'    narration: {q(narr)},',
        f'    question: {q(question)},',
        f'    promptBefore: {q(before)},',
        f'    promptAfter: {q(after)},',
        f'    fullSentence: {q(full)},',
        '    choices: [',
    ]
    for i, (word, ok, variant, reaction, horong) in enumerate(choices):
        sfx = f'{slug}_ok_{n}' if ok else f'funny_{variant}'
        out += [
            '      StoryChoice(',
            f'        word: {q(word)},',
            f'        correct: {"true" if ok else "false"},',
            f'        variant: ArtVariant.{variant},',
            f'        reactionNarration: {q(reaction)},',
            f'        horongSays: {q(horong)},',
            f'        sfxDetail: {q(sfx)},',
            '      ),',
        ]
    out += ['    ],', '  ),']
    return '\n'.join(out)


def sentence(s) -> str:
    art, hint, answer, wrongs, notes = s
    pools = {}
    for i, k in enumerate(KINDS):
        w = wrongs[k]
        assert len(w) == 2, (hint, k)
        # 정답 자리를 칸마다 바꿔 섞는다
        pos = (i + len(answer[i])) % 3
        p = list(w)
        p.insert(pos, answer[i])
        pools[k] = p
    blocks = [b for k in KINDS for b in pools[k]]
    assert len(set(blocks)) == len(blocks), f'블록 중복: {hint}'
    out = [
        '  SentenceItem(',
        f'    art: ArtScene.{art},',
        f'    pictureHint: {q(hint)},',
        f'    answer: [{", ".join(q(a) for a in answer)}],',
        '    pool: {',
    ]
    for k in KINDS:
        out.append(f'      BlockKind.{k}: [{", ".join(q(b) for b in pools[k])}],')
    out += ['    },', '    oddNotes: {']
    for k in KINDS:
        for w in wrongs[k]:
            out.append(f'      {q(w)}: {q(f"{w}? {notes[k]}")},')
    out += ['    },', '  ),']
    return '\n'.join(out)


def detective(d, idx) -> str:
    art, clue, mood, lines, correct, punct, line_oops, solved_art, solved_mood, solved_says = d[:10]
    why = d[10] if len(d) > 10 else PUNCT_WHY[punct]
    assert punct in '.?!'
    assert set(line_oops) == {i for i in range(len(lines)) if i != correct}, clue
    out = [
        '  DetectiveItem(',
        f'    art: ArtScene.{art},',
        f'    clue: {q(clue)},',
        f'    mood: Mood.{mood},',
        f'    lines: [{", ".join(q(l) for l in lines)}],',
        f'    correctLine: {correct},',
        f'    correctPunct: {q(punct)},',
        '    lineOops: {',
    ]
    for i in sorted(line_oops):
        out.append(f'      {i}: {q(line_oops[i])},')
    out += ['    },', '    punctOops: {']
    for p in '!?.':
        if p != punct:
            out.append(f'      {q(p)}: {q(PUNCT_OOPS[(p, punct)].format(l=lines[correct]))},')
    out += [
        '    },',
        f'    punctWhy: {q(why)},',
        f'    bubbleLeft: {"true" if idx % 2 == 0 else "false"},',
    ]
    if solved_art:
        out.append(f'    solvedArt: ArtScene.{solved_art},')
    out += [f'    solvedMood: Mood.{solved_mood},', f'    solvedSays: {q(solved_says)},', '  ),']
    return '\n'.join(out)


def chapter(ch) -> str:
    code = ch['code']
    if code.startswith('P-'):
        term, unit = '1·2학년 더하기', int(code[2:])
    else:
        term = TERM[code[:3]]
        unit = int(code[4:])
    var = ch['var']
    base = var[1:].replace('Chapter', '')
    slug = ch['id'].split('-kor-')[1].replace('-', '_')
    assert len(ch['stories']) == 3 and len(ch['sentences']) == 3 and len(ch['detectives']) == 3, code
    parts = [f'// ───────────────────────── {code} {ch["title"]} ─────────────────────────', '']
    parts.append(f'const k{base}Stories = <StoryScene>[')
    parts += [story(s, slug, n + 1) for n, s in enumerate(ch['stories'])]
    parts += ['];', '', f'const k{base}Sentences = <SentenceItem>[']
    parts += [sentence(s) for s in ch['sentences']]
    parts += ['];', '', f'const k{base}Detectives = <DetectiveItem>[']
    parts += [detective(d, i) for i, d in enumerate(ch['detectives'])]
    parts += ['];', '']
    parts += [
        f'/// {term} {unit}단원 「{ch["title"]}」.',
        f'const {var} = ElemKoChapter(',
        f'  id: {q(ch["id"])},',
        f'  title: {q(ch["title"])},',
        f'  unitCode: {q(code)},',
        f'  unitLabel: {q(f"{term} {unit}단원")},',
        f'  playHint: {q(ch["hint"])},',
        f'  stories: k{base}Stories,',
        f'  sentences: k{base}Sentences,',
        f'  detectives: k{base}Detectives,',
        f'  cardName: {q(ch["card"])},',
        f'  cardCaption: {q(ch["caption"])},',
        f'  learnedWords: [{", ".join(q(w) for w in ch["learned"])}],',
        f'  orbReason: {q(ch["title"] + " 챕터를 끝까지 마쳤어요")},',
        f'  rewardSays: {q(ch["says"])},',
        *([f'  coverArt: ArtScene.{ch["cover"]},'] if ch.get('cover') else []),
        ');',
        '',
    ]
    return '\n'.join(parts)


def main() -> None:
    for name, label in [('s11', '1학년 1학기'), ('s12', '1학년 2학기 (나머지)'), ('s21', '2학년 1학기'), ('s22', '2학년 2학기'), ('sp', '1·2학년 더하기')]:
        if not (HERE / f'{name}.py').exists():
            continue
        chapters = load(name)
        head = [
            f'/// {label} 챕터 콘텐츠 (100% 자체 창작). tool/chapter_data/gen_chapters.py 가 생성한다 — 직접 고치지 말 것.',
            '/// 은설·흑설·ColorBurst 캐릭터는 쓰지 않는다.',
            'library;',
            '',
            "import 'chapter.dart';",
            "import 'content.dart';",
            "import 'models.dart';",
            '',
        ]
        body = '\n'.join(chapter(c) for c in chapters)
        out = LIB / ('chapters_plus.dart' if name == 'sp' else f'chapters_{name[1:2]}_{name[2:3]}.dart')
        out.write_text('\n'.join(head) + body, encoding='utf-8')
        print(out.name, [c['code'] for c in chapters])


if __name__ == '__main__':
    main()
