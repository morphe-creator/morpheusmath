/**
 * 영어 문법학습소 Word 객관식 선지를 돌려 정답 번호가 ①~④에 고르게 가게 한다.
 * OX(① O / ② X)와 작문·빈칸 서술 정답은 그대로 둔다.
 *
 * 문항 번호 n의 목표 위치는 (n-1) % 선지수.
 * 실행: node docs/english_grammar/_rebalance_answer_keys.js [--apply]
 */
const fs = require('fs');
const path = require('path');
const JSZip = require(path.join(__dirname, '..', 'node_modules', 'jszip'));

const ROOT = path.join(__dirname, 'applied_manuscripts');
const APPLY = process.argv.includes('--apply');
const CIRCLES = ['①', '②', '③', '④', '⑤'];
const CIRCLE = Object.fromEntries(CIRCLES.map((c, i) => [c, i]));

function decode(s) {
  return s
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&#x([0-9A-Fa-f]+);/g, (_, h) =>
      String.fromCodePoint(parseInt(h, 16)),
    )
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(parseInt(n, 10)));
}

function escapeXml(s) {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

function paraText(pXml) {
  const texts = [];
  const re = /<w:t(?:\s[^>]*)?>([^<]*)<\/w:t>/g;
  let m;
  while ((m = re.exec(pXml))) texts.push(decode(m[1]));
  return texts.join('').replace(/\s+/g, ' ').trim();
}

function setParaText(pXml, text) {
  let first = true;
  const out = pXml.replace(/<w:t([^>]*)>([\s\S]*?)<\/w:t>/g, (m, attrs) => {
    if (first) {
      first = false;
      let a = attrs;
      if (!/xml:space=/.test(a)) a += ' xml:space="preserve"';
      return `<w:t${a}>${escapeXml(text)}</w:t>`;
    }
    return `<w:t${attrs}></w:t>`;
  });
  if (first) throw new Error('no w:t: ' + text.slice(0, 40));
  return out;
}

function rotateTo(arr, from, to) {
  if (from === to) return arr.slice();
  const out = arr.slice();
  const [item] = out.splice(from, 1);
  out.splice(to, 0, item);
  return out;
}

function splitXmlParas(xml) {
  const parts = [];
  const re = /<w:p[\s>][\s\S]*?<\/w:p>/g;
  let last = 0;
  let m;
  while ((m = re.exec(xml))) {
    if (m.index > last) parts.push({ type: 'gap', xml: xml.slice(last, m.index) });
    parts.push({ type: 'p', xml: m[0], text: paraText(m[0]) });
    last = m.index + m[0].length;
  }
  if (last < xml.length) parts.push({ type: 'gap', xml: xml.slice(last) });
  return parts;
}

function splitCircled(line) {
  return line
    .split(/(?=[①②③④⑤])/)
    .map((s) => s.trim())
    .filter(Boolean)
    .map((p) => {
      const m = p.match(/^([①②③④⑤])\s*(.*)$/);
      return m ? { mark: m[1], body: m[2].trim() } : null;
    })
    .filter(Boolean);
}

function splitArabicPacked(line) {
  const parts = line
    .split(/(?=[1-4](?:\s+\S|[A-Za-z가-힣“"'(]))/)
    .map((s) => s.trim())
    .filter(Boolean);
  if (parts.length < 2) return [];
  const out = [];
  for (const p of parts) {
    const m = p.match(/^([1-4])\s*(.+)$/);
    if (!m) return [];
    out.push({ mark: m[1], body: m[2].trim() });
  }
  return out;
}

function isOxChoices(choices) {
  if (choices.length > 2) return false;
  return choices.every((c) => /^[OX]$/i.test(c.body.replace(/[.\s]/g, '')));
}

function headingSection(line) {
  if (/(?:^|\d+\.\s*)작문/.test(line) && !/개념확인|연습문제/.test(line)) {
    return '작문';
  }
  if (/연습문제/.test(line)) return '연습';
  const m = line.match(/개념확인\s*([A-E])?/);
  if (m) return m[1] || '개념';
  return null;
}

function isAnswerHeading(line) {
  return /^(?:\d+\.\s*)?정답\s*[·・.]?\s*해설/.test(line);
}

function questionId(line, section) {
  let m = line.match(/^([A-E])(\d+)\.?\s/);
  if (m) return { id: `${m[1]}${m[2]}`, n: Number(m[2]), letter: m[1] };
  m = line.match(/^(\d+)\.\s+\S/);
  if (m) {
    const n = Number(m[1]);
    const prefix = !section || section === '개념' ? '' : section;
    return { id: `${prefix}${n}`, n, letter: prefix };
  }
  m = line.match(/^(\d+)\s+[A-Za-z가-힣“"'I]/);
  if (m) {
    const n = Number(m[1]);
    const prefix = !section || section === '개념' ? '' : section;
    return { id: `${prefix}${n}`, n, letter: prefix };
  }
  return null;
}

function inlineAnswerMark(line) {
  const m = line.match(/정답(?:\s*위치)?\s*[:：]?\s*([①②③④⑤])/);
  return m ? m[1] : null;
}

function parseKeyHits(line) {
  const hits = [];
  const push = (raw, mark) => {
    if (raw && mark && CIRCLE[mark] != null) hits.push({ raw, mark });
  };
  let m = line.match(/^(\d+)\.\s*(?:정답\s*[:：]\s*)?([①②③④⑤])/);
  if (m) push(m[1], m[2]);
  m = line.match(/^([A-E]\d+)\.?\s+정답\s*[:：]\s*([①②③④⑤])/);
  if (m) push(m[1], m[2]);
  m = line.match(/^([A-E]\d+)\.?\s+([①②③④⑤])/);
  if (m) push(m[1], m[2]);
  m = line.match(/^([A-E]\d+)\s*[—–\-]\s*([①②③④⑤])/);
  if (m) push(m[1], m[2]);
  m = line.match(/^(\d+)\s*[—–\-]\s*([①②③④⑤])/);
  if (m) push(m[1], m[2]);
  const re = /정답\s+([A-E]\d+)\s+([①②③④⑤])/g;
  while ((m = re.exec(line))) push(m[1], m[2]);
  return hits;
}

function extractPacked(line) {
  const circled = splitCircled(line);
  if (circled.length >= 2) {
    const idx = line.search(/[①②③④⑤]/);
    return {
      style: 'circle',
      jammed: false,
      stem: line.slice(0, idx),
      choices: circled,
    };
  }
  const idx = line.search(/[1-4](?:\s+\S|[A-Za-z가-힣“"'(])/);
  if (idx < 0) return null;
  const tail = line.slice(idx);
  const arabic = splitArabicPacked(tail);
  if (arabic.length >= 2 && arabic.length <= 4) {
    const jammed = /\d[A-Za-z가-힣]/.test(tail.replace(/\s/g, ' '));
    return {
      style: 'arabic',
      jammed: /[a-zA-Z가-힣][1-4]/.test(tail),
      stem: line.slice(0, idx),
      choices: arabic,
    };
  }
  return null;
}

function isChoicePara(line) {
  if (/^[①②③④⑤]\s*\S/.test(line)) return { style: 'circle', mark: line[0], body: line.slice(1).trim() };
  if (/^[1-4]\s+\S/.test(line) && !/^\d+\.\s/.test(line)) {
    return { style: 'arabic', mark: line[0], body: line.slice(1).trim() };
  }
  return null;
}

function formatChoices(choices, style, jammed) {
  if (style === 'circle') {
    return choices
      .map((c, i) => `${CIRCLES[i]} ${c.body}`)
      .join(jammed ? '' : ' ');
  }
  return choices
    .map((c, i) => `${i + 1} ${c.body}`)
    .join(jammed ? '' : ' ');
}

function pushKeys(keys, i, line, section) {
  const hits = parseKeyHits(line);
  for (const h of hits) {
    const letter = /^[A-E]/.test(h.raw)
      ? h.raw[0]
      : !section || section === '개념' || section === '작문'
        ? ''
        : section;
    const id = /^[A-E]/.test(h.raw) ? h.raw : `${letter}${h.raw}`;
    const n = Number(String(h.raw).replace(/^[A-E]/, '')) || Number(h.raw);
    keys.push({ i, id, n, mark: h.mark, line });
  }
  return hits.length;
}

function parseDoc(texts) {
  const groups = [];
  const keys = [];
  let section = '';
  let inKeys = false;
  let i = 0;
  while (i < texts.length) {
    const line = texts[i];
    if (!line) {
      i++;
      continue;
    }
    if (isAnswerHeading(line)) {
      inKeys = true;
      section = '';
      i++;
      continue;
    }
    const hs = headingSection(line);
    if (hs) {
      section = hs;
      i++;
      continue;
    }

    const hitN = pushKeys(keys, i, line, inKeys ? section : '');
    if (inKeys) {
      i++;
      continue;
    }
    if (section === '작문') {
      i++;
      continue;
    }
    if (hitN && inlineAnswerMark(line)) {
      i++;
      continue;
    }

    const qid = questionId(line, section);
    const packed = extractPacked(line);
    if (packed && packed.choices.length >= 2 && packed.choices.length <= 4) {
      let idInfo = qid;
      if (!idInfo) {
        for (let k = i; k >= Math.max(0, i - 6); k--) {
          const q = questionId(texts[k], section);
          if (q) {
            idInfo = q;
            break;
          }
        }
      }
      groups.push({
        id: idInfo ? idInfo.id : null,
        n: idInfo ? idInfo.n : null,
        letter: idInfo ? idInfo.letter : section,
        start: i,
        end: i,
        packed: true,
        style: packed.style,
        jammed: packed.jammed,
        stem: packed.stem,
        choices: packed.choices,
        choiceParas: [{ i, packed: true }],
      });
      i++;
      continue;
    }

    const ch0 = isChoicePara(line);
    if (ch0) {
      const run = [{ i, ...ch0 }];
      let j = i + 1;
      while (j < texts.length) {
        const c = isChoicePara(texts[j]);
        if (!c || c.style !== ch0.style) break;
        if (CIRCLE[c.mark] != null && CIRCLE[run[run.length - 1].mark] != null) {
          if (CIRCLE[c.mark] !== CIRCLE[run[run.length - 1].mark] + 1) break;
        } else if (
          /^\d$/.test(c.mark) &&
          /^\d$/.test(run[run.length - 1].mark) &&
          Number(c.mark) !== Number(run[run.length - 1].mark) + 1
        ) {
          break;
        }
        run.push({ i: j, ...c });
        j++;
      }
      if (run.length >= 2 && run.length <= 4) {
        let id = null;
        let n = null;
        let letter = section;
        for (let k = i - 1; k >= Math.max(0, i - 6); k--) {
          const q = questionId(texts[k], section);
          if (q) {
            id = q.id;
            n = q.n;
            letter = q.letter;
            break;
          }
        }
        groups.push({
          id,
          n,
          letter,
          start: i,
          end: j - 1,
          packed: false,
          style: ch0.style,
          jammed: false,
          stem: '',
          choices: run.map((r) => ({ mark: r.mark, body: r.body })),
          choiceParas: run,
        });
        i = j;
        continue;
      }
    }
    i++;
  }

  for (let g = 0; g < groups.length; g++) {
    const group = groups[g];
    const until =
      g + 1 < groups.length ? groups[g + 1].start : texts.length;
    const limit = Math.min(until, group.end + 14);
    for (let k = group.end + 1; k < limit; k++) {
      const mark = inlineAnswerMark(texts[k]);
      if (mark) {
        group.inlineKey = { i: k, mark, line: texts[k] };
        break;
      }
    }
  }

  const counters = {};
  for (const group of groups) {
    if (group.id) continue;
    const letter =
      group.letter && /^[A-E]$/.test(String(group.letter))
        ? group.letter
        : '';
    counters[letter] = (counters[letter] || 0) + 1;
    group.n = counters[letter];
    group.id = `${letter}${group.n}`;
  }

  return { groups, keys };
}

function resolveFrom(group) {
  if (group.inlineKey) return CIRCLE[group.inlineKey.mark];
  return null;
}

function keyId(k, group) {
  if (k.id) return k.id;
  return null;
}

async function rebalanceFile(file) {
  const buf = fs.readFileSync(file);
  const zip = await JSZip.loadAsync(buf);
  const xml = await zip.file('word/document.xml').async('string');
  const parts = splitXmlParas(xml);
  const pLocs = [];
  parts.forEach((part, i) => {
    if (part.type === 'p') pLocs.push(i);
  });
  const pParts = pLocs.map((loc) => parts[loc]);
  const texts = pParts.map((p) => p.text);
  const { groups, keys } = parseDoc(texts);

  const before = [0, 0, 0, 0, 0];
  const after = [0, 0, 0, 0, 0];
  let moved = 0;
  let ox = 0;
  let skipped = 0;
  const usedKeys = new Set();
  const notes = [];
  let seq = 0;

  const keysById = new Map();
  for (const k of keys) {
    if (!k.id) continue;
    if (!keysById.has(k.id)) keysById.set(k.id, []);
    keysById.get(k.id).push(k);
  }

  for (const group of groups) {
    if (isOxChoices(group.choices)) {
      ox++;
      continue;
    }
    let from = resolveFrom(group);
    const matchedKeys = (group.id ? keysById.get(group.id) || [] : []).filter(
      (k) => !usedKeys.has(k),
    );
    if (from == null && matchedKeys.length) {
      from = CIRCLE[matchedKeys[0].mark];
    }
    if (from == null) {
      skipped++;
      continue;
    }
    if (from < 0 || from >= group.choices.length) {
      skipped++;
      notes.push(`bad from ${group.id} ${from}`);
      continue;
    }
    seq++;
    const to = (seq - 1) % group.choices.length;
    before[from]++;
    after[to]++;
    if (from === to) {
      for (const k of matchedKeys) usedKeys.add(k);
      continue;
    }

    const rotated = rotateTo(group.choices, from, to).map((c, idx) => ({
      mark: group.style === 'circle' ? CIRCLES[idx] : String(idx + 1),
      body: c.body,
    }));

    if (APPLY) {
      if (group.packed) {
        const p = pParts[group.start];
        const newText = `${group.stem}${formatChoices(rotated, group.style, group.jammed)}`.replace(
          /\s+/g,
          (m) => (group.jammed ? m : ' '),
        );
        p.xml = setParaText(p.xml, newText.trim());
        p.text = newText.trim();
      } else {
        for (let c = 0; c < group.choiceParas.length; c++) {
          const para = group.choiceParas[c];
          const p = pParts[para.i];
          const mark =
            group.style === 'circle' ? CIRCLES[c] : String(c + 1);
          const newText = `${mark} ${rotated[c].body}`;
          p.xml = setParaText(p.xml, newText);
          p.text = newText;
        }
      }
      if (group.inlineKey) {
        const p = pParts[group.inlineKey.i];
        const newText = p.text.replace(
          /정답(?:\s*위치)?\s*[:：]?\s*[①②③④⑤]/,
          (m) => m.replace(/[①②③④⑤]/, CIRCLES[to]),
        );
        p.xml = setParaText(p.xml, newText);
        p.text = newText;
      }
      for (const k of matchedKeys) {
        const p = pParts[k.i];
        let newText = p.text;
        const markRe = '[①②③④⑤]';
        const dash = '[—–\\-]?';
        if (/^[A-E]\d+/.test(k.id) && newText.includes(k.id)) {
          newText = newText.replace(
            new RegExp(
              `(${k.id}\\.?\\s*(?:정답\\s*[:：]\\s*)?${dash}\\s*)${markRe}`,
            ),
            `$1${CIRCLES[to]}`,
          );
          newText = newText.replace(
            new RegExp(`(정답\\s+${k.id}\\s+)${markRe}`),
            `$1${CIRCLES[to]}`,
          );
        } else {
          newText = newText.replace(
            new RegExp(
              `(^${k.n}\\.?\\s*(?:정답\\s*[:：]\\s*)?${dash}\\s*)${markRe}`,
            ),
            `$1${CIRCLES[to]}`,
          );
        }
        p.xml = setParaText(p.xml, newText);
        p.text = newText;
        usedKeys.add(k);
      }
    } else {
      for (const k of matchedKeys) usedKeys.add(k);
    }
    moved++;
  }

  if (APPLY && moved) {
    const newXml = parts.map((part) => part.xml).join('');
    zip.file('word/document.xml', newXml);
    const out = await zip.generateAsync({
      type: 'nodebuffer',
      compression: 'DEFLATE',
      compressionOptions: { level: 6 },
    });
    fs.writeFileSync(file, out);
  }

  return {
    file: path.basename(file),
    groups: groups.length,
    moved,
    ox,
    skipped,
    before,
    after,
    keys: keys.length,
    notes,
  };
}

(async () => {
  const files = fs
    .readdirSync(ROOT)
    .filter((f) => f.endsWith('.docx') && !f.startsWith('~$'))
    .sort();
  const report = [];
  const before = [0, 0, 0, 0, 0];
  const after = [0, 0, 0, 0, 0];
  let moved = 0;
  let ox = 0;
  for (const name of files) {
    const r = await rebalanceFile(path.join(ROOT, name));
    report.push(r);
    moved += r.moved;
    ox += r.ox;
    for (let i = 0; i < 5; i++) {
      before[i] += r.before[i];
      after[i] += r.after[i];
    }
    if (r.moved || r.skipped || r.ox) {
      console.log(
        `${r.file} g=${r.groups} moved=${r.moved} ox=${r.ox} skip=${r.skipped} ${r.before.join('/')} -> ${r.after.join('/')}`,
      );
    }
  }
  const out = { apply: APPLY, before, after, moved, ox, report };
  fs.writeFileSync(
    path.join(__dirname, '_rebalance_report.json'),
    JSON.stringify(out, null, 2),
    'utf8',
  );
  console.log('MODE', APPLY ? 'APPLY' : 'DRY');
  console.log('moved', moved, 'ox', ox);
  console.log('before', before.join('/'), before.reduce((a, b) => a + b, 0));
  console.log('after ', after.join('/'), after.reduce((a, b) => a + b, 0));
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
