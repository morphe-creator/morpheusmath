const path = require("path");
const sharp = require("sharp");

const ASSET = "C:/Users/janghwi/StudioProjects/morpheusmath/assets/image/history";
const W = 1152;
const H = 864;
const BG = { r: 245, g: 238, b: 220 };

(async () => {
  const leftW = 620;
  const rightW = W - leftW;
  const dolmen = await sharp(path.join(ASSET, "table_dolmen.jpg"))
    .resize({ width: leftW - 40, height: H - 90, fit: "contain", background: BG })
    .toBuffer();
  const dagger = await sharp(path.join(ASSET, "lute_dagger.jpg"))
    .resize({ width: rightW - 40, height: H - 90, fit: "contain", background: BG })
    .toBuffer();
  const dolmenMeta = await sharp(dolmen).metadata();
  const daggerMeta = await sharp(dagger).metadata();
  await sharp({
    create: { width: W, height: H, channels: 3, background: BG },
  })
    .composite([
      {
        input: dolmen,
        left: Math.round((leftW - dolmenMeta.width) / 2),
        top: Math.round((H - dolmenMeta.height) / 2) + 16,
      },
      {
        input: dagger,
        left: leftW + Math.round((rightW - daggerMeta.width) / 2),
        top: Math.round((H - daggerMeta.height) / 2) + 16,
      },
    ])
    .jpeg({ quality: 92 })
    .toFile(path.join(ASSET, "gojoseon_markers.jpg"));
  console.log("wrote gojoseon_markers.jpg", W, H);
})();
