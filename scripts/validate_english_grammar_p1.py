from __future__ import annotations

import csv
import json
from pathlib import Path

from docx import Document


ROOT = Path(__file__).resolve().parents[1] / "docs" / "english_grammar"


def document_text(path: Path) -> str:
    document = Document(path)
    return "\n".join(paragraph.text for paragraph in document.paragraphs)


def main() -> None:
    with (ROOT / "grammar_app_map_manifest.csv").open(
        "r", encoding="utf-8", newline=""
    ) as handle:
        rows = list(csv.DictReader(handle))

    errors: list[dict[str, str]] = []
    for row in rows:
        expected_title = f"{row['displayNumber']} {row['title']}"
        expected_map = f"앱 맵 {row['displayNumber']}"
        for relative in ("applied_manuscripts", "server_content/docx"):
            path = ROOT / relative / f"{row['familyId']}.docx"
            document = Document(path)
            title = document.paragraphs[0].text.strip() if document.paragraphs else ""
            footer = " | ".join(
                paragraph.text
                for section in document.sections
                for paragraph in section.footer.paragraphs
            )
            if (
                title != expected_title
                or expected_map not in footer
                or row["familyId"] not in footer
            ):
                errors.append(
                    {"path": str(path), "title": title, "footer": footer}
                )

    catalog = json.loads(
        (ROOT / "applied_manuscripts" / "catalog.json").read_text(encoding="utf-8")
    )
    quantity_text = document_text(
        ROOT / "applied_manuscripts" / "E-GR-B-QTY.docx"
    )
    d52x_text = document_text(
        ROOT / "applied_manuscripts" / "E-GR-D-52X.docx"
    )
    pdfs = list((ROOT / "server_content" / "pdf").glob("*.pdf"))

    result = {
        "manifestCount": len(rows),
        "uniqueFamilyIds": len({row["familyId"] for row in rows}),
        "catalogCount": len(catalog.get("copied", [])),
        "docxSyncErrors": errors,
        "appliedDocxCount": len(
            list((ROOT / "applied_manuscripts").glob("*.docx"))
        ),
        "serverDocxCount": len(
            list((ROOT / "server_content" / "docx").glob("*.docx"))
        ),
        "serverPdfCount": len(pdfs),
        "latestPdfMtime": max((path.stat().st_mtime for path in pdfs), default=0),
        "quantityManuscriptCorrect": all(
            token in quantity_text for token in ("many", "a few", "much", "a little")
        )
        and "수일치 심화1" not in quantity_text,
        "d52xNoLessThanFixed": (
            "무려 50명이나 되었다" in d52x_text
            or "무려 열 명이나 되었다" in d52x_text
        ),
    }
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
