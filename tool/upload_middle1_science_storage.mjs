// 중1 과학 인포그래픽(WebP) 업로드 도구.
// 기본은 DryRun: 목록·용량만 보여 주고 아무것도 올리지 않는다. --apply 일 때만 바뀐 파일을 올린다. 삭제는 하지 않는다.
// 인증: tools/content_upload 와 같은 방식. GOOGLE_APPLICATION_CREDENTIALS = 저장소 밖의 서비스 계정 키(JSON) 경로.
// 이 스크립트는 키 파일의 내용을 읽거나 출력하지 않고, 경로만 라이브러리에 넘긴다.
import { createRequire } from 'node:module';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const apply = process.argv.includes('--apply');
const bucketName = 'morphetrainning.firebasestorage.app';
const sourceRoot = path.join(root, 'docs', 'science', 'middle1');
const dataRoot = path.join(sourceRoot, 'data');
const imageRoot = path.join(sourceRoot, 'infographics', 'webp');
const remoteRoot = 'science/middle1/infographics';

const figureIds = new Set();
for (const name of fs.readdirSync(dataRoot).filter((n) => n.endsWith('.json'))) {
  const json = JSON.parse(fs.readFileSync(path.join(dataRoot, name), 'utf8'));
  for (const figure of json.figures ?? []) figureIds.add(figure.figureId);
}
const localNames = new Set(fs.readdirSync(imageRoot).filter((n) => n.endsWith('.webp')));
const requiredNames = [...figureIds].map((id) => `${id}.webp`).sort();
const missing = requiredNames.filter((n) => !localNames.has(n));
if (missing.length) throw new Error(`누락된 WebP: ${missing.join(', ')}`);

const files = requiredNames.map((name) => {
  const buf = fs.readFileSync(path.join(imageRoot, name));
  return {
    name,
    local: path.join(imageRoot, name),
    remote: `${remoteRoot}/${name}`,
    bytes: buf.length,
    sha256: createHash('sha256').update(buf).digest('hex'),
  };
});

let bucket = null;
const cred = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (cred && fs.existsSync(cred)) {
  const resolved = path.resolve(cred);
  if (resolved.toLowerCase().startsWith(root.toLowerCase() + path.sep)) {
    console.error('[중단] 키 파일이 저장소 안에 있습니다. 저장소 밖으로 옮기세요.');
    process.exit(1);
  }
  const req = createRequire(path.join(root, 'functions', 'package.json'));
  const { Storage } = req('@google-cloud/storage');
  bucket = new Storage({ keyFilename: resolved }).bucket(bucketName);
} else if (apply) {
  console.error('[중단] --apply 에는 GOOGLE_APPLICATION_CREDENTIALS(서비스 계정 키 경로)가 필요합니다. 아무것도 올리지 않았습니다.');
  process.exit(1);
}

const plan = [];
for (const f of files) {
  let state = 'unknown';
  if (bucket) {
    const file = bucket.file(f.remote);
    const [exists] = await file.exists();
    if (!exists) state = 'new';
    else {
      const [meta] = await file.getMetadata();
      state = meta.metadata?.sha256 === f.sha256 ? 'same' : 'changed';
    }
  }
  plan.push({ f, state });
}

const mb = (n) => (n / 1048576).toFixed(2) + ' MB';
const total = files.reduce((a, f) => a + f.bytes, 0);
console.log(`모드: ${apply ? 'APPLY(업로드)' : 'DryRun'}   버킷: gs://${bucketName}   원격 비교: ${bucket ? '함' : '안 함(자격 증명 없음)'}`);
for (const { f, state } of plan) console.log(`${state.padEnd(7)} ${String(f.bytes).padStart(9)}  ${f.remote}`);
const todo = plan.filter((p) => p.state !== 'same');
console.log(`합계: ${files.length}개, ${mb(total)} / 올릴 대상: ${todo.length}개, ${mb(todo.reduce((a, p) => a + p.f.bytes, 0))}`);
if (!apply) {
  console.log('DryRun 이므로 아무것도 올리지 않았습니다.');
  process.exit(0);
}

let uploaded = 0;
for (const { f } of todo) {
  await bucket.upload(f.local, {
    destination: f.remote,
    resumable: false,
    metadata: {
      contentType: 'image/webp',
      cacheControl: 'public, max-age=3600',
      metadata: { sha256: f.sha256 },
    },
  });
  const [meta] = await bucket.file(f.remote).getMetadata();
  if (Number(meta.size) !== f.bytes || meta.metadata?.sha256 !== f.sha256) {
    throw new Error(`검증 실패: ${f.remote}`);
  }
  uploaded += 1;
  console.log(`올림: ${f.remote}`);
}
console.log(`완료: ${uploaded}개 업로드. 삭제한 파일 없음.`);