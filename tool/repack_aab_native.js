/**
 * Play는 AAB에서 APK를 만들 때 extractNativeLibs=false 로 .so 를 압축 해제
 * 없이 mmap 한다. AAB 안의 .so 가 deflate 이면 설치본이 실행 즉시 종료된다.
 * 이 스크립트는 .so 만 STORE + 16KB 정렬로 다시 담는다.
 */
const fs = require("fs");
const zlib = require("zlib");
const path = require("path");

const ALIGN = 16384;
const src = process.argv[2];
const dst = process.argv[3];
if (!src || !dst) {
  console.error("usage: node repack_aab_native.js in.aab out.aab");
  process.exit(1);
}

const buf = fs.readFileSync(src);

function parseCentral(buf) {
  const eocd = buf.lastIndexOf(Buffer.from([0x50, 0x4b, 0x05, 0x06]));
  if (eocd < 0) throw new Error("EOCD not found");
  let cdOff = buf.readUInt32LE(eocd + 16);
  const entries = [];
  let i = cdOff;
  while (i < eocd) {
    if (buf.readUInt32LE(i) !== 0x02014b50) break;
    const flag = buf.readUInt16LE(i + 8);
    const method = buf.readUInt16LE(i + 10);
    const time = buf.readUInt16LE(i + 12);
    const date = buf.readUInt16LE(i + 14);
    const crc = buf.readUInt32LE(i + 16);
    const comp = buf.readUInt32LE(i + 20);
    const uncomp = buf.readUInt32LE(i + 24);
    const nameLen = buf.readUInt16LE(i + 28);
    const extraLen = buf.readUInt16LE(i + 30);
    const commentLen = buf.readUInt16LE(i + 32);
    const localOff = buf.readUInt32LE(i + 42);
    const name = buf.slice(i + 46, i + 46 + nameLen);
    const extra = buf.slice(i + 46 + nameLen, i + 46 + nameLen + extraLen);
    const comment = buf.slice(
      i + 46 + nameLen + extraLen,
      i + 46 + nameLen + extraLen + commentLen,
    );
    const internal = buf.readUInt16LE(i + 36);
    const extAttr = buf.readUInt32LE(i + 38);
    const made = buf.readUInt16LE(i + 4);
    entries.push({
      flag,
      method,
      time,
      date,
      crc,
      comp,
      uncomp,
      localOff,
      name,
      extra,
      comment,
      internal,
      extAttr,
      made,
    });
    i += 46 + nameLen + extraLen + commentLen;
  }
  return { entries, eocd };
}

function localPayload(entry) {
  const loc = entry.localOff;
  if (buf.readUInt32LE(loc) !== 0x04034b50) {
    throw new Error("bad local " + entry.name.toString());
  }
  const nameLen = buf.readUInt16LE(loc + 26);
  const extraLen = buf.readUInt16LE(loc + 28);
  const dataOff = loc + 30 + nameLen + extraLen;
  return buf.slice(dataOff, dataOff + entry.comp);
}

function inflate(entry, payload) {
  if (entry.method === 0) return payload;
  if (entry.method === 8) return zlib.inflateRawSync(payload);
  throw new Error("method " + entry.method + " " + entry.name.toString());
}

const { entries } = parseCentral(buf);
const chunks = [];
const centrals = [];
let offset = 0;

function push(b) {
  chunks.push(b);
  offset += b.length;
}

for (const e of entries) {
  const nameStr = e.name.toString("utf8");
  const isSo = nameStr.endsWith(".so");
  const payload = localPayload(e);
  let method = e.method;
  let data = payload;
  let crc = e.crc;
  let comp = e.comp;
  let uncomp = e.uncomp;
  let extra = e.extra;

  if (isSo) {
    const raw = inflate(e, payload);
    method = 0;
    data = raw;
    crc = zlib.crc32(raw);
    comp = raw.length;
    uncomp = raw.length;
    extra = Buffer.alloc(0);
  }

  const nameLen = e.name.length;
  let extraLen = extra.length;
  const headerNoExtra = 30 + nameLen;
  let pad = 0;
  if (isSo) {
    const rem = (offset + headerNoExtra + extraLen) % ALIGN;
    if (rem !== 0) pad = ALIGN - rem;
    extra = Buffer.concat([extra, Buffer.alloc(pad)]);
    extraLen = extra.length;
  }

  const local = Buffer.alloc(30);
  local.writeUInt32LE(0x04034b50, 0);
  local.writeUInt16LE(20, 4);
  local.writeUInt16LE(e.flag & ~0x8, 6);
  local.writeUInt16LE(method, 8);
  local.writeUInt16LE(e.time, 10);
  local.writeUInt16LE(e.date, 12);
  local.writeUInt32LE(crc >>> 0, 14);
  local.writeUInt32LE(comp >>> 0, 18);
  local.writeUInt32LE(uncomp >>> 0, 22);
  local.writeUInt16LE(nameLen, 26);
  local.writeUInt16LE(extraLen, 28);

  const localOff = offset;
  push(local);
  push(e.name);
  if (extraLen) push(extra);
  push(data);

  const cextra = isSo ? Buffer.alloc(0) : e.extra;
  const central = Buffer.alloc(46);
  central.writeUInt32LE(0x02014b50, 0);
  central.writeUInt16LE(e.made, 4);
  central.writeUInt16LE(20, 6);
  central.writeUInt16LE(e.flag & ~0x8, 8);
  central.writeUInt16LE(method, 10);
  central.writeUInt16LE(e.time, 12);
  central.writeUInt16LE(e.date, 14);
  central.writeUInt32LE(crc >>> 0, 16);
  central.writeUInt32LE(comp >>> 0, 20);
  central.writeUInt32LE(uncomp >>> 0, 24);
  central.writeUInt16LE(nameLen, 28);
  central.writeUInt16LE(cextra.length, 30);
  central.writeUInt16LE(e.comment.length, 32);
  central.writeUInt16LE(0, 34);
  central.writeUInt16LE(e.internal, 36);
  central.writeUInt32LE(e.extAttr, 38);
  central.writeUInt32LE(localOff >>> 0, 42);
  centrals.push(Buffer.concat([central, e.name, cextra, e.comment]));
}

const cdOff = offset;
for (const c of centrals) push(c);
const cdSize = offset - cdOff;
const eocd = Buffer.alloc(22);
eocd.writeUInt32LE(0x06054b50, 0);
eocd.writeUInt16LE(0, 4);
eocd.writeUInt16LE(0, 6);
eocd.writeUInt16LE(entries.length, 8);
eocd.writeUInt16LE(entries.length, 10);
eocd.writeUInt32LE(cdSize >>> 0, 12);
eocd.writeUInt32LE(cdOff >>> 0, 16);
eocd.writeUInt16LE(0, 20);
push(eocd);

fs.writeFileSync(dst, Buffer.concat(chunks));
console.log("wrote", dst, "bytes", fs.statSync(dst).size);
