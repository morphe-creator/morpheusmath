import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.join(__dirname, '..', 'lib', 'l10n');
const py = fs.readFileSync(path.join(__dirname, 'merge_l10n_keys.py'), 'utf8');

function extractDict(name) {
  const marker = `${name} = `;
  const start = py.indexOf(marker);
  if (start < 0) throw new Error(`Missing ${name}`);
  const braceStart = py.indexOf('{', start);
  let i = braceStart + 1;
  let depth = 1;
  let inStr = false;
  let strQuote = '';
  while (i < py.length && depth > 0) {
    const ch = py[i];
    if (inStr) {
      if (ch === strQuote && py[i - 1] !== '\\') inStr = false;
      i++;
      continue;
    }
    if (ch === '"' || ch === "'") {
      inStr = true;
      strQuote = ch;
      i++;
      continue;
    }
    if (ch === '{') depth++;
    else if (ch === '}') depth--;
    i++;
  }
  const raw = py.slice(braceStart, i);
  const jsonish = raw
    .replace(/'/g, '"')
    .replace(/,\s*}/g, '}')
    .replace(/,\s*]/g, ']');
  return JSON.parse(jsonish);
}

const NEW_KEYS = extractDict('NEW_KEYS');
const PLACEHOLDERS = extractDict('PLACEHOLDERS');

for (const locale of ['en', 'ko', 'ja', 'zh']) {
  const filePath = path.join(ROOT, `app_${locale}.arb`);
  const data = JSON.parse(fs.readFileSync(filePath, 'utf8'));
  let added = 0;
  for (const [key, translations] of Object.entries(NEW_KEYS)) {
    if (data[key]) continue;
    data[key] = translations[locale];
    if (PLACEHOLDERS[key]) {
      data[`@${key}`] = { placeholders: PLACEHOLDERS[key] };
    }
    added++;
  }
  fs.writeFileSync(filePath, JSON.stringify(data, null, 2) + '\n', 'utf8');
  console.log(`Updated app_${locale}.arb: +${added} keys`);
}