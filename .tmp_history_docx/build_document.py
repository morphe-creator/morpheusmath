from pathlib import Path
import re
from docx import Document
from docx.shared import Mm, Pt, RGBColor
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

root = Path(__file__).resolve().parents[1]
timeline = (root / 'lib/features/history/data/history_timeline.dart').read_text(encoding='utf-8')
details = (root / 'lib/features/history/data/history_timeline_explanations.dart').read_text(encoding='utf-8')
rows = details.split("static const _data = '''", 1)[1].split("'''", 1)[0].strip().splitlines()
explanations = {}
for row in rows:
    title, cause, flow, meaning = row.split('|')
    assert title not in explanations
    explanations[title] = (cause, flow, meaning)
eras = []
for chunk in timeline.split('    HistoryTimelineEra(')[1:]:
    head, events = chunk.split('events: [', 1)
    value = lambda text, key: re.search(key + r": '([^']*)'", text).group(1)
    era = {'title': value(head, 'titleKo'), 'span': value(head, 'spanKo'), 'events': []}
    for event in re.findall(r'HistoryTimelineEvent\((.*?)\),', events, re.S):
        title = value(event, 'titleKo')
        note = re.search(r"noteKo: '([^']*)'", event)
        era['events'].append({'title': title, 'year': value(event, 'yearKo'), 'note': note.group(1) if note else '', 'detail': explanations[title], 'high': 'HistoryTimelineLevel.highSchool' in event})
    eras.append(era)
assert sum(len(e['events']) for e in eras) == len(explanations) == 216

doc = Document()
sec = doc.sections[0]
sec.page_width, sec.page_height = Mm(210), Mm(297)
sec.top_margin, sec.bottom_margin = Mm(19), Mm(18)
sec.left_margin = sec.right_margin = Mm(20)
sec.footer_distance = Mm(9)
for name in ['Normal', 'Title', 'Subtitle', 'Heading 1', 'Heading 2']:
    style = doc.styles[name]
    style.font.name = '맑은 고딕'
    style.element.get_or_add_rPr().get_or_add_rFonts().set(qn('w:eastAsia'), '맑은 고딕')
    style.font.color.rgb = RGBColor(0, 0, 0)
normal = doc.styles['Normal']
normal.font.size = Pt(10.5)
normal.paragraph_format.line_spacing = 1.18
normal.paragraph_format.space_after = Pt(5)
normal.paragraph_format.widow_control = True
doc.styles['Title'].font.size = Pt(26)
doc.styles['Heading 1'].font.size = Pt(19)
doc.styles['Heading 1'].paragraph_format.space_after = Pt(10)
doc.styles['Heading 2'].font.size = Pt(12)
doc.styles['Heading 2'].paragraph_format.space_before = Pt(13)
doc.styles['Heading 2'].paragraph_format.space_after = Pt(5)

doc.add_paragraph('한국사 연표 사건별 해설', 'Title')
doc.add_paragraph('역사학습소 역사 카드 학습 자료', 'Subtitle')
doc.add_paragraph('선사 시대부터 현대까지 한국사 연표의 216개 항목을 시대별로 정리했습니다. 각 사건의 배경과 원인, 전개와 결과, 역사적 의미를 함께 읽으며 사건 사이의 관계를 이해할 수 있습니다.')
doc.add_paragraph('연도와 사건명 아래에 기존 연표의 요약을 싣고, 이어서 역사 카드에 추가한 세 가지 해설을 담았습니다. 고등 표시가 있는 항목은 앱의 고등 학습 항목입니다.')
doc.add_paragraph('차례', 'Heading 1')
for i, era in enumerate(eras, 1):
    p = doc.add_paragraph(f"{i:02d}  {era['title']}    {len(era['events'])}개 항목")
    p.paragraph_format.space_after = Pt(7)
doc.add_paragraph('읽을 때 유의할 점', 'Heading 2')
doc.add_paragraph('시대별 분류와 항목 순서는 앱의 연표를 따릅니다. 서로 다른 시대의 연도 범위는 일부 겹칩니다. 같은 해에 일어난 사건이라도 직접적인 원인과 결과는 아닐 수 있으며, 전승의 연대와 역사적으로 확인된 사실도 구분해서 읽습니다.')
doc.add_paragraph('연표 참고 자료', 'Heading 2')
doc.add_paragraph('국사편찬위원회 우리역사넷의 주요 연표 및 한국사 연대기\nhttps://contents.history.go.kr\n해설은 앱의 학습용 요약이며 원문을 그대로 옮긴 인용문이 아닙니다.')

number = 0
for i, era in enumerate(eras, 1):
    h = doc.add_paragraph(f"{i:02d} {era['title']}", 'Heading 1')
    h.paragraph_format.page_break_before = True
    p = doc.add_paragraph(f"{era['span']}    총 {len(era['events'])}개 항목")
    p.paragraph_format.keep_with_next = True
    for event in era['events']:
        number += 1
        p = doc.add_paragraph(f"{number:03d} {event['title']}", 'Heading 2')
        p = doc.add_paragraph(event['year'] + ('   고등' if event['high'] else ''))
        p.paragraph_format.keep_with_next = True
        p.runs[0].bold = True
        if event['note']:
            p = doc.add_paragraph(event['note'])
            p.paragraph_format.keep_with_next = True
        for j, (label, text) in enumerate(zip(['배경과 원인', '전개와 결과', '역사적 의미'], event['detail'])):
            p = doc.add_paragraph()
            p.add_run(label + '  ').bold = True
            p.add_run(text)
            p.paragraph_format.keep_together = True
            p.paragraph_format.keep_with_next = j < 2

footer = sec.footer.paragraphs[0]
footer.alignment = 2
footer.add_run('한국사 연표 사건별 해설   ').font.size = Pt(8)
field = OxmlElement('w:fldSimple'); field.set(qn('w:instr'), 'PAGE')
footer._p.append(field)
doc.core_properties.title = '한국사 연표 사건별 해설'
doc.core_properties.subject = '216개 역사 카드의 배경과 원인 전개와 결과 역사적 의미'
doc.core_properties.author = ''
out = root / 'docs/exports/한국사_연표_사건별_해설_216개.docx'
out.parent.mkdir(parents=True, exist_ok=True)
doc.save(out)
# Verify source fidelity, count and all three explanation fields after saving.
saved = '\n'.join(p.text for p in Document(out).paragraphs)
for era in eras:
    for e in era['events']:
        assert e['title'] in saved and e['year'] in saved
        for text in e['detail']:
            assert text in saved
print(f'Created {out}; verified {number} events in {len(eras)} eras.')
