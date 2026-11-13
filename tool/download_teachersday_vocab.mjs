import { mkdir, writeFile } from 'node:fs/promises';

const boards = [
  { board: '155', grade: 'H1' },
  { board: '152', grade: 'H2' },
];
const targetPattern = /고([12])-((?:2025|2026))년\s*(\d+)월\s*모의고사/;

await mkdir('tmp/teachersday_vocab', { recursive: true });

for (const { board, grade } of boards) {
  const boardHtml = await (await fetch(`https://www.teachersdayenglish.com/${board}/`)).text();
  const links = [...new Set(
    [...boardHtml.matchAll(/href="([^"]*bmode=view[^\"]*idx=\d+[^"]*)"/g)]
      .map((m) => m[1].replaceAll('&amp;', '&')),
  )];
  for (const link of links) {
    const detail = await (await fetch(`https://www.teachersdayenglish.com${link}`)).text();
    const title = detail.match(/<title[^>]*>([\s\S]*?)<\/title>/i)?.[1]
      ?.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim() ?? '';
    const match = title.match(targetPattern);
    if (!match) continue;
    const year = match[2];
    const month = match[3].padStart(2, '0');
    const idx = link.match(/idx=(\d+)/)?.[1] ?? 'unknown';
    const attachments = [...new Set(
      [...detail.matchAll(/href="([^"]*post_file_download[^"]*)"/g)].map((m) => m[1]),
    )];
    for (let i = 0; i < attachments.length; i += 1) {
      const response = await fetch(`https://www.teachersdayenglish.com${attachments[i]}`);
      if (!response.ok || !response.headers.get('content-type')?.includes('pdf')) continue;
      const bytes = Buffer.from(await response.arrayBuffer());
      const filename = `${grade}_${year}_${month}_${idx}_${i}.pdf`;
      await writeFile(`tmp/teachersday_vocab/${filename}`, bytes);
      console.log(`${filename} ${bytes.length}`);
    }
  }
}
