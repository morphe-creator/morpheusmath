import json
import os
import re
from pathlib import Path
from pypdf import PdfReader

ASSET_DIR = Path('assets/words')
PDF_DIR = Path('tmp/teachersday_vocab')
OUTPUT = ASSET_DIR / 'high_recent_mock_2025_2026.json'

stopwords = {
    'about', 'after', 'again', 'against', 'among', 'because', 'before', 'being',
    'between', 'could', 'during', 'every', 'from', 'have', 'into', 'more',
    'other', 'over', 'such', 'than', 'that', 'their', 'there', 'these',
    'they', 'this', 'through', 'under', 'were', 'which', 'with', 'would',
}

known = {}
for path in ASSET_DIR.glob('*.json'):
    try:
        data = json.loads(path.read_text(encoding='utf-8'))
    except Exception:
        continue
    for theme in data.get('themes', []):
        for word in theme.get('words', []):
            en = str(word.get('en', '')).strip().lower()
            ko = str(word.get('ko', '')).strip()
            if len(en) >= 3 and ko and en not in known:
                known[en] = ko


def normalize_text(text):
    return re.sub(r'\s+', ' ', text.replace('\x00', ' ')).lower()


def words_in_source(pdf_path):
    try:
        reader = PdfReader(str(pdf_path))
    except Exception as error:
        print(f'skip {pdf_path.name}: {error}')
        return []
    try:
        text = normalize_text(' '.join(page.extract_text() or '' for page in reader.pages))
    except Exception as error:
        print(f'skip {pdf_path.name}: {error}')
        return []
    found = []
    for en, ko in known.items():
        if en in stopwords or en.isdigit():
            continue
        pattern = r'(?<![a-z])' + re.escape(en).replace(r'\ ', r'\s+') + r'(?![a-z])'
        match = re.search(pattern, text)
        if match:
            found.append((match.start(), en, ko))
    found.sort(key=lambda item: item[0])
    deduped = []
    seen = set()
    for _, en, ko in found:
        if en in seen:
            continue
        seen.add(en)
        deduped.append({'en': en, 'ko': ko, 'priority': 1})
    return deduped[:140]


themes = []
pdf_glob = os.environ.get('MOCK_VOCAB_GLOB', 'H[12]_2025_*_1.pdf')
for pdf_path in sorted(PDF_DIR.glob(pdf_glob)):
    match = re.match(r'H([12])_(2025)_(\d{2})_', pdf_path.name)
    if not match:
        continue
    grade, year, month = match.groups()
    words = words_in_source(pdf_path)
    print(f'{pdf_path.name}: {len(words)} mapped words')
    if len(words) < 20:
        continue
    themes.append({
        'id': f'H{grade}.RECENT.{year}.{month}',
        'grade': 'high',
        'name_ko': f'고{grade} {year}년 {int(month)}월 모의고사 기출어휘',
        'name_en': f'High {grade} {year} Mock Exam Vocabulary',
        'subtitle_ko': '공개 어휘장 기반 핵심 단어',
        'source_url': (
            'https://www.teachersdayenglish.com/'
            + ('155/' if grade == '1' else '152/')
        ),
        'words': words,
    })

# 공개 해설에서 제공된 2026년 회차는 별도 수집 파일의 항목을 이어 붙인다.
try:
    existing = json.loads(OUTPUT.read_text(encoding='utf-8'))
    for theme in existing.get('themes', []):
        # 2026년 6월 고3은 기존 상세 어휘 파일을 유지하므로 중복 등록하지 않는다.
        if theme.get('id') == 'H3.RECENT.2026.06':
            continue
        if theme.get('id', '').startswith(('H1.RECENT.', 'H2.RECENT.', 'H3.RECENT.')):
            themes.append(theme)
except Exception:
    pass

unique_themes = {}
for theme in themes:
    unique_themes[theme['id']] = theme
themes = sorted(unique_themes.values(), key=lambda theme: theme['id'])
output = {
    'description': (
        '2025~2026년 공개된 고1·고2 모의고사 어휘장과 고3 공개 해설에서 '
        '학습용 단어·뜻만 정리한 최근 기출어휘 목록. 원문 지문은 저장하지 않음.'
    ),
    'source_note': (
        '고1·고2 2025년 3·6·9·10월 공개 어휘장, 고3 2026년 공개 해설 핵심 단어를 '
        '회차별로 분리하고 영문 중복을 회차 안에서 제거함.'
    ),
    'themes': themes,
}
OUTPUT.write_text(json.dumps(output, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(f'wrote {len(themes)} themes, {sum(len(t["words"]) for t in themes)} words')
for theme in themes:
    print(theme['id'], len(theme['words']))
