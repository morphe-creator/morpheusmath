"""Wire generated append-only social P2 lists into units 01-16."""

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "lib" / "features" / "social" / "data"
IMPORT = (
    "import 'package:morpheusmath/features/social/data/"
    "social_integrated_p2_additions.dart';"
)


def insert_before_list_end(text: str, next_field: str, spread: str) -> str:
    marker = f"\n  ],\n  {next_field}:"
    if marker not in text:
        raise ValueError(f"Cannot find list ending before {next_field}")
    return text.replace(
        marker,
        f"\n    ...{spread},\n  ],\n  {next_field}:",
        1,
    )


for unit in range(1, 17):
    path = DATA_DIR / (
        "social_integrated_unit1.dart"
        if unit == 1
        else f"social_integrated_unit{unit:02}.dart"
    )
    text = path.read_text(encoding="utf-8")
    prefix = f"socialInt2P2Unit{unit:02}"

    if IMPORT not in text:
        model_import = (
            "import 'package:morpheusmath/features/social/data/"
            "social_integrated_unit2.dart';"
        )
        if model_import not in text:
            raise ValueError(f"Missing model import in {path.name}")
        text = text.replace(model_import, model_import + "\n" + IMPORT, 1)

    text = insert_before_list_end(text, "glossary", f"{prefix}Sections")
    text = insert_before_list_end(text, "conceptQuestions", f"{prefix}Glossary")
    text = insert_before_list_end(text, "practiceQuestions", f"{prefix}ConceptQuestions")

    if unit == 1:
        old_practice = (
            "  practiceQuestions: [..._questionBank, ..._representativeQuestions],"
        )
        new_practice = (
            "  practiceQuestions: [\n"
            "    ..._questionBank,\n"
            "    ..._representativeQuestions,\n"
            f"    ...{prefix}PracticeQuestions,\n"
            "  ],"
        )
        if old_practice not in text:
            raise ValueError("Unit 01 practice field changed")
        text = text.replace(old_practice, new_practice, 1)
        text = text.replace(
            "  examQuestions: _practicalQuestions,",
            "  examQuestions: [\n"
            "    ..._practicalQuestions,\n"
            f"    ...{prefix}ExamQuestions,\n"
            "  ],",
            1,
        )
    else:
        text = insert_before_list_end(text, "examQuestions", f"{prefix}PracticeQuestions")
        text = insert_before_list_end(text, "thinkingSteps", f"{prefix}ExamQuestions")

    path.write_text(text, encoding="utf-8", newline="\n")
    print(path.relative_to(ROOT))
