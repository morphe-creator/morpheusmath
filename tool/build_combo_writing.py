"""복합작문 원고(JSON) → 앱 Dart 은행 + Word 원고.

원본: docs/english_combo_writing/combo_writing_a.json
출력: lib/features/english_combo_writing/data/combo_writing_bank.dart
      docs/english_combo_writing/복합작문_A띠_원고.docx
python build_combo_writing.py <json> <dart_out> <docx_out>
"""
import json, sys

def dq(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"

def dlist(xs):
    return '[' + ', '.join(dq(x) for x in xs) + ']'

def build_dart(d):
    out = []
    out.append('// 자동 생성: tool/build_combo_writing.py (docs/english_combo_writing/combo_writing_a.json)')
    out.append('// 직접 고치지 말고 JSON(=Word 원고와 같은 내용)을 고친 뒤 다시 만든다.')
    out.append('')
    out.append("import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';")
    out.append('')
    out.append('const comboWritingLevels = <ComboWritingLevel>[')
    for lv in d['levels']:
        out.append('  ComboWritingLevel(')
        out.append(f"    id: {dq(lv['id'])},")
        out.append(f"    number: {lv['number']},")
        out.append(f"    band: ComboWritingBand.{lv['band']},")
        out.append(f"    titleKo: {dq(lv['titleKo'])},")
        out.append(f"    subtitleKo: {dq(lv['subtitleKo'])},")
        out.append(f"    goalKo: {dq(lv['goalKo'])},")
        out.append(f"    grammarIds: {dlist(lv['grammarIds'])},")
        out.append(f"    prereqLevelIds: {dlist(lv['prereqLevelIds'])},")
        out.append('    items: [')
        for it in lv['items']:
            out.append('      ComboWritingItem(')
            out.append(f"        id: {dq(it['id'])},")
            out.append(f"        levelId: {dq(lv['id'])},")
            out.append(f"        promptKo: {dq(it['promptKo'])},")
            out.append(f"        correct: {dq(it['correct'])},")
            if it.get('accepted'):
                out.append('        accepted: [')
                for a in it['accepted']:
                    out.append(f'          {dq(a)},')
                out.append('        ],')
            out.append('        chunks: [')
            for c in it['chunks']:
                out.append('          ComboWritingChunk(')
                out.append(f"            id: {dq(c['id'])},")
                out.append(f"            textKo: {dq(c['textKo'])},")
                out.append(f"            grammarId: {dq(c['grammar'])},")
                out.append(f"            hintKo: {dq(c['hintKo'])},")
                out.append('            targets: [' + ', '.join(dlist(t) for t in c['targets']) + '],')
                out.append(f"            failKo: {dq(c['failKo'])},")
                out.append('          ),')
            out.append('        ],')
            out.append(f"        traps: {dlist(it['traps'])},")
            out.append(f"        explanation: {dq(it['explanation'])},")
            out.append('      ),')
        out.append('    ],')
        out.append('  ),')
    out.append('];')
    out.append('')
    out.append('ComboWritingLevel? comboWritingLevelById(String id) {')
    out.append('  for (final level in comboWritingLevels) {')
    out.append('    if (level.id == id) return level;')
    out.append('  }')
    out.append('  return null;')
    out.append('}')
    out.append('')
    return '\n'.join(out)

def build_docx(d, path):
    from docx import Document
    from docx.shared import Pt
    doc = Document()
    st = doc.styles['Normal']; st.font.name = 'Malgun Gothic'; st.font.size = Pt(10.5)
    doc.add_heading('영어 복합작문 A띠 원고 (두 문법 조합)', 0)
    doc.add_paragraph('이 Word와 combo_writing_a.json은 같은 내용이다. 문항을 고칠 때는 JSON을 고치고 '
                      'tool/build_combo_writing.py로 Dart 은행과 이 Word를 함께 다시 만든다. '
                      '정답 영어는 소리 내어 읽고 문법 슬롯과 대조해 검수한다.')
    gname = {k: v['nameKo'] for k, v in d['grammars'].items()}
    for lv in d['levels']:
        doc.add_heading(f"{lv['number']}단계 · {lv['id']} · {lv['titleKo']}", 1)
        doc.add_paragraph(f"{lv['subtitleKo']}\n목표: {lv['goalKo']}")
        doc.add_paragraph('선수 연습(별 1개 이상): ' + ', '.join(lv['prereqLevelIds']))
        doc.add_paragraph(f"은행 {len(lv['items'])}문항 · 한 판 6문항 · 5개 통과(1별) · 6개 3별")
        for i, it in enumerate(lv['items'], 1):
            doc.add_heading(f"{i}. {it['id']}", 2)
            p = doc.add_paragraph(); p.add_run('한글: ').bold = True; p.add_run(it['promptKo'])
            p = doc.add_paragraph(); p.add_run('덩어리: ').bold = True
            p.add_run(' / '.join(f"[{c['textKo']}] {gname.get(c['grammar'], c['grammar'])}" for c in it['chunks']))
            for c in it['chunks']:
                doc.add_paragraph(f"「{c['textKo']}」 힌트: {c['hintKo']}", style='List Bullet')
                doc.add_paragraph('   슬롯 목표: ' + ' | '.join(' '.join(t) for t in c['targets']) +
                                  f"  ·  흔들릴 때: {c['failKo']}")
            p = doc.add_paragraph(); p.add_run('정답: ').bold = True; p.add_run(it['correct'])
            if it.get('accepted'):
                p = doc.add_paragraph(); p.add_run('인정: ').bold = True
                p.add_run(' / '.join(it['accepted']))
            p = doc.add_paragraph(); p.add_run('함정 카드: ').bold = True; p.add_run(', '.join(it['traps']))
            p = doc.add_paragraph(); p.add_run('해설: ').bold = True; p.add_run(it['explanation'])
    doc.save(path)

if __name__ == '__main__':
    src, dart_out, docx_out = sys.argv[1:4]
    d = json.load(open(src, encoding='utf-8'))
    open(dart_out, 'w', encoding='utf-8', newline='\n').write(build_dart(d))
    if docx_out != '-':
        build_docx(d, docx_out)
