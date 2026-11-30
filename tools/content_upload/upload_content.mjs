// 개념정리·원고 파일 일괄 업로드 도구 (Node).
// 기본은 DryRun: 로컬 manifest를 만들고 목록·용량만 보여 준다. --apply 일 때만 바뀐 파일을 올린다. 삭제는 하지 않는다.
// 인증: GOOGLE_APPLICATION_CREDENTIALS = 저장소 밖의 서비스 계정 키(JSON) 경로.
import { createRequire } from 'node:module';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..', '..');
const apply = process.argv.includes('--apply');
const cfg = JSON.parse(fs.readFileSync(path.join(here, 'sources.json'), 'utf8'));

const sub = (tpl, m) => tpl.replace(/\$(\d)/g, (_, i) => m[+i]);
const files = [];
const addFile = (full, e) => {
  const buf = fs.readFileSync(full);
  files.push({
    id: e.fileId, subject: e.subject, level: e.level, unit: e.unit, ext: e.ext,
    local: e.local, remote: `content/${e.subject}/${e.level}/${e.unit}/${e.fileId}.${e.ext}`,
    displayName: e.displayName, title: e.title,
    sha256: createHash('sha256').update(buf).digest('hex'), bytes: buf.length,
  });
};
for (const s of cfg.sources) {
  if (s.files) {
    for (const e0 of s.files) {
      const e = { ...e0, ext: e0.ext || path.extname(e0.local).slice(1) };
      const full = path.join(root, e.local);
      if (!fs.existsSync(full)) { console.warn(`[경고] 파일 없음: ${e.local}`); continue; }
      addFile(full, e);
    }
    continue;
  }
  const re = new RegExp(s.pattern);
  for (const d of s.dirs) {
    const abs = path.join(root, d.dir);
    if (!fs.existsSync(abs)) { console.warn(`[경고] 폴더 없음: ${d.dir}`); continue; }
    for (const name of fs.readdirSync(abs).sort()) {
      const full = path.join(abs, name);
      if (!fs.statSync(full).isFile() || !name.endsWith('.' + d.ext)) continue;
      const m = name.normalize('NFC').match(re);
      if (!m) { console.warn(`[건너뜀] 규칙에 맞지 않는 이름: ${name}`); continue; }
      const buf = fs.readFileSync(full);
      const unit = sub(s.unit, m), fileId = sub(s.fileId, m);
      files.push({
        id: fileId, subject: s.subject, level: s.level, unit, ext: d.ext,
        local: path.posix.join(d.dir, name),
        remote: `content/${s.subject}/${s.level}/${unit}/${fileId}.${d.ext}`,
        displayName: name, title: sub(s.title, m).replaceAll('_', ' '),
        sha256: createHash('sha256').update(buf).digest('hex'), bytes: buf.length,
      });
    }
  }
}

const onlyIdx = process.argv.indexOf('--only');
const only = onlyIdx > 0 ? process.argv[onlyIdx + 1].split(',') : null;
if (only) {
  const keep = files.filter((f) => only.some((o) => `${f.subject}/${f.level}`.startsWith(o)));
  files.length = 0; files.push(...keep);
  console.log(`대상 제한: ${only.join(', ')} → ${files.length}개`);
}
const mb = (n) => (n / 1048576).toFixed(2) + ' MB';
const total = files.reduce((a, f) => a + f.bytes, 0);
const byExt = {};
for (const f of files) { byExt[f.ext] ??= { n: 0, b: 0 }; byExt[f.ext].n++; byExt[f.ext].b += f.bytes; }

let storage = null;
const cred = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (cred && fs.existsSync(cred)) {
  const req = createRequire(path.join(root, 'functions', 'package.json'));
  const { Storage } = req('@google-cloud/storage');
  storage = new Storage({ keyFilename: cred });
} else if (apply) {
  console.error('[중단] --apply 에는 GOOGLE_APPLICATION_CREDENTIALS(서비스 계정 키 경로)가 필요합니다.');
  process.exit(1);
}

const bucket = storage?.bucket(cfg.bucket);
const plan = [];
for (const f of files) {
  let state = 'unknown', version = 1;
  if (bucket) {
    const [exists] = await bucket.file(f.remote).exists();
    if (!exists) state = 'new';
    else {
      const [meta] = await bucket.file(f.remote).getMetadata();
      const cm = meta.metadata || {};
      version = Number(cm.version || 0) + (cm.sha256 === f.sha256 ? 0 : 1);
      state = cm.sha256 === f.sha256 ? 'same' : 'changed';
    }
  }
  f.version = version;
  plan.push({ f, state });
}

const manifest = { generated: new Date().toISOString(), bucket: cfg.bucket, files: files.map(({ ...f }) => f) };
fs.writeFileSync(path.join(here, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');

console.log(`모드: ${apply ? 'APPLY(업로드)' : 'DryRun'}   버킷: gs://${cfg.bucket}   원격 비교: ${bucket ? '함' : '안 함(자격 증명 없음)'}`);
for (const { f, state } of plan) console.log(`${state.padEnd(7)} ${String(f.bytes).padStart(9)}  ${f.remote}  ← ${f.displayName}`);
console.log(`합계: ${files.length}개, ${mb(total)}  ` + Object.entries(byExt).map(([e, v]) => `${e} ${v.n}개 ${mb(v.b)}`).join(' / '));
const grp = {};
for (const { f, state } of plan) {
  const k = `${f.subject}/${f.level}`; grp[k] ??= { docx: 0, pdf: 0, b: 0, same: 0, todo: 0, tb: 0 };
  const g = grp[k]; g[f.ext] = (g[f.ext] || 0) + 1; g.b += f.bytes;
  if (state === 'same') g.same++; else { g.todo++; g.tb += f.bytes; }
}
for (const [k, g] of Object.entries(grp)) console.log(`[과목] ${k}: docx ${g.docx} / pdf ${g.pdf}, ${mb(g.b)} | 이미 올라감 ${g.same} / 올릴 것 ${g.todo} (${mb(g.tb)})`);
const todo = plan.filter((p) => p.state === 'new' || p.state === 'changed' || (!bucket && p.state === 'unknown'));
console.log(`올릴 대상: ${todo.length}개, ${mb(todo.reduce((a, p) => a + p.f.bytes, 0))}${bucket ? '' : ' (원격 비교 없이 전부로 가정)'}`);

if (!apply) { console.log('DryRun 이므로 아무것도 올리지 않았습니다. manifest.json 만 갱신했습니다.'); process.exit(0); }

const ctype = { docx: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', pdf: 'application/pdf' };
for (const { f } of todo) {
  await bucket.upload(path.join(root, f.local), {
    destination: f.remote, resumable: false,
    metadata: {
      contentType: ctype[f.ext] || 'application/octet-stream',
      contentDisposition: `attachment; filename*=UTF-8''${encodeURIComponent(f.displayName)}`,
      cacheControl: 'private, max-age=3600',
      metadata: { sha256: f.sha256, version: String(f.version), fileId: f.id, unit: f.unit, title: encodeURIComponent(f.title) },
    },
  });
  const [meta] = await bucket.file(f.remote).getMetadata();
  if (Number(meta.size) !== f.bytes || meta.metadata?.sha256 !== f.sha256) throw new Error(`검증 실패: ${f.remote}`);
  console.log(`올림 v${f.version}: ${f.remote}`);
}
await bucket.upload(path.join(here, 'manifest.json'), { destination: 'content/manifest/index.json', resumable: false, metadata: { contentType: 'application/json', cacheControl: 'no-cache' } });
console.log(`완료: ${todo.length}개 업로드, manifest 업로드. 삭제한 파일 없음.`);
