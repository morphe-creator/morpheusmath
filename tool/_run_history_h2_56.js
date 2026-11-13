const codes = process.argv.slice(2);
if (!codes.length) {
  console.error("usage: node tool/_run_history_h2_56.js 511 512 ...");
  process.exit(1);
}
(async () => {
  for (const code of codes) {
    const mod = require(`./export_history_h2_${code}_docx.js`);
    if (typeof mod.topics === "undefined") throw new Error("no topics in " + code);
    console.log("loaded", code, "topics", mod.topics.length);
  }
})().catch((e) => { console.error(e); process.exit(1); });
