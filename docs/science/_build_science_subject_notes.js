/**
 * 물리·화학·생명·지구 개념정리 Word 4권.
 * node docs/science/_build_science_subject_notes.js
 */
const { writeBook } = require("./_science_notes_lib");

async function main() {
  const books = [
    ["과학_물리_개념정리.docx", require("./_notes_physics")],
    ["과학_화학_개념정리.docx", require("./_notes_chemistry")],
    ["과학_생명_개념정리.docx", require("./_notes_biology")],
    ["과학_지구과학_개념정리.docx", require("./_notes_earth")],
  ];
  for (const [name, book] of books) {
    await writeBook(book, name);
  }
  console.log("done 4 books");
}

main().catch((err) => { console.error(err); process.exit(1); });
