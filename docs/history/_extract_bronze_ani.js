const fs = require("fs");
const path = require("path");
const JSZip = require("jszip");

(async () => {
  const file = path.join(
    __dirname,
    "levels",
    "중등한국사 수정본",
    "HST2-111-02_청동기_개념+문제_애니.docx",
  );
  const zip = await JSZip.loadAsync(fs.readFileSync(file));
  const xml = await zip.file("word/document.xml").async("string");
  const names = Object.keys(zip.files);
  console.log("files", names.filter((n) => n.includes("media") || n.endsWith(".xml")).slice(0, 40).join("\n"));
  const paras = xml.split(/<w:p[ >]/);
  const lines = [];
  for (const p of paras) {
    const style = (p.match(/w:val="(Heading[123]|Title)"/) || [])[1] || "";
    const t = [...p.matchAll(/<w:t[^>]*>([^<]*)<\/w:t>/g)]
      .map((x) => x[1])
      .join("")
      .replace(/&amp;/g, "&")
      .replace(/&lt;/g, "<")
      .replace(/&gt;/g, ">");
    if (!t.trim()) continue;
    lines.push((style ? `[${style}] ` : "") + t.trim());
  }
  const out = path.join(__dirname, "_tmp_hst2_111_02_ani.txt");
  fs.writeFileSync(out, lines.join("\n"), "utf8");
  console.log("lines", lines.length, "tbl", (xml.match(/<w:tbl[ >]/g) || []).length, "draw", (xml.match(/<w:drawing/g) || []).length);
  console.log("->", out);
})();
