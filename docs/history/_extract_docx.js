const fs = require("fs");
const path = require("path");
const JSZip = require("jszip");

const src = process.argv[2];
const outDir = process.argv[3];
if (!src || !outDir) {
  console.error("usage: node _extract_docx.js <docx> <outDir>");
  process.exit(1);
}

(async () => {
  const mediaDir = path.join(outDir, "media");
  fs.mkdirSync(mediaDir, { recursive: true });
  const zip = await JSZip.loadAsync(fs.readFileSync(src));
  const xml = await zip.file("word/document.xml").async("string");
  const text = xml
    .replace(/<w:tab\/>/g, "\t")
    .replace(/<w:br[^/]*\/>/g, "\n")
    .replace(/<\/w:p>/g, "\n")
    .replace(/<[^>]+>/g, "")
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&#x([0-9A-Fa-f]+);/g, (_, h) => String.fromCharCode(parseInt(h, 16)))
    .replace(/\n{3,}/g, "\n\n");
  fs.writeFileSync(path.join(outDir, "extract.txt"), text, "utf8");
  const names = [];
  zip.folder("word/media").forEach((n, f) => {
    if (!f.dir) names.push(n);
  });
  for (const n of names) {
    const buf = await zip.file("word/media/" + n).async("nodebuffer");
    fs.writeFileSync(path.join(mediaDir, n), buf);
  }
  console.log("chars", text.length, "media", names.join(","));
})();
