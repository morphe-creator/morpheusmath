const sharp = require('sharp');
const path = require('path');
const fs = require('fs');

const session = String.raw`C:\Users\janghwi\.grok\sessions\C%3A%5CUsers%5Cjanghwi%5C.grok%5Cbin\01a017c9-bb30-7501-a350-c22bb3d1c2ae\images`;
const outDir = path.resolve(__dirname, '..', '..', 'assets', 'image', 'cast', 'supporters');

const jobs = [
  { src: path.join(session, '32.jpg'), name: 'mir.png' },
  { src: path.join(session, '29.jpg'), name: 'sora.png' },
  { src: path.join(session, '27.jpg'), name: 'rian.png' },
  { src: path.join(session, '30.jpg'), name: 'haon.png' },
];

function sampleKey(data, w, h) {
  const pts = [
    [2, 2], [w - 3, 2], [2, h - 3], [w - 3, h - 3],
    [Math.floor(w / 2), 2], [2, Math.floor(h / 2)],
  ];
  let r = 0, g = 0, b = 0;
  for (const [x, y] of pts) {
    const i = (y * w + x) * 4;
    r += data[i];
    g += data[i + 1];
    b += data[i + 2];
  }
  return [r / pts.length, g / pts.length, b / pts.length];
}

function isBackground(r, g, b, kr, kg, kb) {
  const dist = Math.hypot(r - kr, g - kg, b - kb);
  const magenta = r > 165 && b > 120 && g < 120 && r + b - 2 * g > 150;
  return dist < 62 || magenta;
}

function keyBuffer(data, w, h) {
  const [kr, kg, kb] = sampleKey(data, w, h);
  const n = w * h;
  const bg = new Uint8Array(n);
  const stack = [];
  const pushIf = (x, y) => {
    if (x < 0 || y < 0 || x >= w || y >= h) return;
    const p = y * w + x;
    if (bg[p]) return;
    const i = p * 4;
    if (!isBackground(data[i], data[i + 1], data[i + 2], kr, kg, kb)) return;
    bg[p] = 1;
    stack.push(p);
  };
  for (let x = 0; x < w; x++) {
    pushIf(x, 0);
    pushIf(x, h - 1);
  }
  for (let y = 0; y < h; y++) {
    pushIf(0, y);
    pushIf(w - 1, y);
  }
  while (stack.length) {
    const p = stack.pop();
    const x = p % w;
    const y = (p - x) / w;
    pushIf(x - 1, y);
    pushIf(x + 1, y);
    pushIf(x, y - 1);
    pushIf(x, y + 1);
  }
  for (let p = 0; p < n; p++) {
    if (bg[p]) continue;
    const i = p * 4;
    const r = data[i];
    const g = data[i + 1];
    const b = data[i + 2];
    const hole = r > 200 && g < 90 && b > 130 && r + b - 2 * g > 200;
    if (hole) bg[p] = 1;
  }
  const out = Buffer.from(data);
  for (let p = 0; p < n; p++) {
    const i = p * 4;
    if (!bg[p]) continue;
    const x = p % w;
    const y = (p - x) / w;
    let edge = false;
    for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) {
      const nx = x + dx;
      const ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      if (!bg[ny * w + nx]) {
        edge = true;
        break;
      }
    }
    if (edge) {
      out[i + 3] = 0;
      out[i] = 0;
      out[i + 1] = 0;
      out[i + 2] = 0;
    } else {
      out[i + 3] = 0;
      out[i] = 0;
      out[i + 1] = 0;
      out[i + 2] = 0;
    }
  }
  return out;
}

async function run() {
  fs.mkdirSync(outDir, { recursive: true });
  for (const job of jobs) {
    const img = sharp(job.src).ensureAlpha();
    const { data, info } = await img.raw().toBuffer({ resolveWithObject: true });
    const keyed = keyBuffer(data, info.width, info.height);
    const dest = path.join(outDir, job.name);
    await sharp(keyed, {
      raw: { width: info.width, height: info.height, channels: 4 },
    })
      .png()
      .toFile(dest);
    console.log('wrote', dest, info.width, info.height);
  }
}

run().catch((e) => {
  console.error(e);
  process.exit(1);
});
