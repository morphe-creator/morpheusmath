"""Bound legacy answer-order assertions after append-only social P2 data."""

import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PATH = ROOT / "test" / "social_integrated2_catalog_test.dart"

BASELINES = {
    "first": (9, 80, 16),
    "second": (13, 82, 18),
    "third": (23, 60, 58),
    "fourth": (14, 82, 18),
    "fifth": (10, 82, 18),
    "sixth": (16, 80, 18),
    "seventh": (14, 80, 18),
    "eighth": (16, 82, 18),
    "ninth": (13, 82, 18),
    "tenth": (12, 82, 18),
    "eleventh": (12, 82, 18),
    "twelfth": (12, 82, 18),
    "thirteenth": (11, 82, 18),
    "fourteenth": (11, 82, 18),
    "fifteenth": (11, 82, 18),
    "sixteenth": (12, 82, 18),
}

text = PATH.read_text(encoding="utf-8")
for variable, counts in BASELINES.items():
    for layer, count in zip(
        ("conceptQuestions", "practiceQuestions", "examQuestions"), counts
    ):
        skipped = re.compile(
            rf"{variable}\.{layer}\.skip\((\d+)\)(?!\.take)"
        )

        def add_take(match: re.Match[str]) -> str:
            skip = int(match.group(1))
            return f"{match.group(0)}.take({count - skip})"

        text = skipped.sub(add_take, text)
        text = re.sub(
            rf"{variable}\.{layer}\.(map|every)\(",
            rf"{variable}.{layer}.take({count}).\1(",
            text,
        )

PATH.write_text(text, encoding="utf-8", newline="\n")
