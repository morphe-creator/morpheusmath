# -*- coding: utf-8 -*-
"""Apply future perfect (미래완료) unit after past perfect on MorpheusMath."""
from __future__ import annotations
import re
from pathlib import Path

PC_ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")
BOX_ROOT = Path("/workspace/fp_apply_workdir")
ROOT = PC_ROOT if PC_ROOT.is_dir() else BOX_ROOT
DATA = ROOT / "lib" / "features" / "english_grammar" / "data"
NOTES = (
    ROOT
    / "docs"
    / "english_grammar"
    / "개념정리_수정본"
    / "_개정초안"
    / "b_future_perfect_APPLY_NOTES.txt"
)
SCRIPT_DIR = Path(__file__).resolve().parent

THRESHOLD = 22  # bump unitIndex / display numbers >= 22 by +1

RENUMBER_FILES = [
    "grammar_basic_unit1.dart",
    "grammar_infinitive_track.dart",
    "grammar_conjunction_track.dart",
    "grammar_indirect_question_track.dart",
    "grammar_adverb_clause_track.dart",
    "grammar_comparison_track.dart",
    "grammar_relative_track.dart",
    "grammar_subjunctive_track.dart",
    "grammar_cycle1_combo_track.dart",
    "grammar_cycle2_intro.dart",
    "grammar_cycle2_connect_track.dart",
    "grammar_cycle2_conj_prep_track.dart",
    "grammar_cycle2_agreement_track.dart",
    "grammar_cycle3_tense_track.dart",
    "grammar_cycle3_relative_track.dart",
    "grammar_cycle3_participle_track.dart",
    "grammar_cycle3_comparison_track.dart",
    "grammar_cycle3_mood_noun_track.dart",
    "grammar_cycle3_speech_track.dart",
    "grammar_cycle3_verbal_track.dart",
    "grammar_cycle3_causative_track.dart",
]


def bump_unit_index(text: str) -> str:
    def repl(m: re.Match) -> str:
        n = int(m.group(1))
        return f"unitIndex: {n + 1}" if n >= THRESHOLD else m.group(0)

    return re.sub(r"unitIndex:\s*(\d+)", repl, text)


def bump_title_ko(text: str) -> str:
    def repl(m: re.Match) -> str:
        n = int(m.group(1))
        suffix = m.group(2) or ""
        rest = m.group(3)
        if n >= THRESHOLD:
            return f"titleKo: '{n + 1}{suffix}{rest}'"
        return m.group(0)

    return re.sub(r"titleKo: '(\d+)([A-Za-z]?)([^']*)'", repl, text)


def bump_comment_unit_index(text: str) -> str:
    def repl_range(m: re.Match) -> str:
        a, sep, b = int(m.group(1)), m.group(2), int(m.group(3))
        if a >= THRESHOLD:
            return f"unitIndex {a + 1}{sep}{b + 1}"
        return m.group(0)

    text = re.sub(r"unitIndex\s+(\d+)\s*([–\-])\s*(\d+)", repl_range, text)

    def repl_single(m: re.Match) -> str:
        n = int(m.group(1))
        return f"unitIndex {n + 1}" if n >= THRESHOLD else m.group(0)

    text = re.sub(r"unitIndex\s+(\d+)(?!\s*[–\-])", repl_single, text)
    return text


def bump_map_parens(text: str) -> str:
    def repl(m: re.Match) -> str:
        n = int(m.group(1))
        return f"(맵 {n + 1})" if n >= THRESHOLD else m.group(0)

    return re.sub(r"\(맵\s*(\d+)\)", repl, text)


def renumber_file(path: Path) -> None:
    if not path.exists():
        print(f"MISSING renumber target: {path}")
        return
    original = path.read_text(encoding="utf-8")
    text = original
    text = bump_unit_index(text)
    text = bump_title_ko(text)
    text = bump_comment_unit_index(text)
    text = bump_map_parens(text)
    if text != original:
        path.write_text(text, encoding="utf-8", newline="\n")
        print(f"renumbered: {path.name}")
    else:
        print(f"unchanged (renumber): {path.name}")


def load_block(name: str) -> str:
    p = SCRIPT_DIR / name
    if not p.exists():
        raise SystemExit(f"missing block file: {p}")
    return p.read_text(encoding="utf-8")


def patch_basic_unit1(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    if "E-GR-B-11D-T" in text:
        print("basic_unit1 already has B-11D; skip content insert")
        return

    if "/// B-11C: 시제 · 과거완료 (맵 21; Word 「22」)" in text and "B-11D" not in text:
        text = text.replace(
            "/// B-11C: 시제 · 과거완료 (맵 21; Word 「22」)\n",
            "/// B-11C: 시제 · 과거완료 (맵 21; Word 「22」)\n"
            "/// B-11D: 시제 · 미래완료 (맵 22; Word 「23」)\n",
            1,
        )

    marker = "    id: 'E-GR-B-11C-P',"
    idx = text.find(marker)
    if idx < 0:
        raise SystemExit("B-11C-P not found")
    b12 = text.find("    id: 'E-GR-B-12-T',", idx)
    if b12 < 0:
        raise SystemExit("B-12-T not found after B-11C-P")
    insert_at = text.rfind("  const GrammarLevel(", 0, b12)
    level = load_block("b11d_level_insert.dart.txt")
    text = text[:insert_at] + level + text[insert_at:]

    text = text.replace(
        "    case 'E-GR-B-11C-T':\n      return b11cGlossary;\n",
        "    case 'E-GR-B-11C-T':\n      return b11cGlossary;\n"
        "    case 'E-GR-B-11D-T':\n      return b11dGlossary;\n",
        1,
    )
    text = text.replace(
        "    case 'E-GR-B-11C-T':\n      return b11cTheory;\n",
        "    case 'E-GR-B-11C-T':\n      return b11cTheory;\n"
        "    case 'E-GR-B-11D-T':\n      return b11dTheory;\n",
        1,
    )
    text = text.replace(
        "    case 'E-GR-B-11C-P':\n      return b11cPractice;\n",
        "    case 'E-GR-B-11C-P':\n      return b11cPractice;\n"
        "    case 'E-GR-B-11D-P':\n      return b11dPractice;\n",
        1,
    )

    path.write_text(text, encoding="utf-8", newline="\n")
    print("patched: grammar_basic_unit1.dart (levels+switches)")


def patch_tense_track(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    if "b11dTheory" in text:
        print("tense_track already has b11d; skip")
        return
    if "const b11cPractice = <GrammarMcProblem>[];" not in text:
        raise SystemExit("b11cPractice stub not found")
    block = load_block("b11d_theory_block.dart.txt")
    text = text.rstrip() + "\n" + block
    if not text.endswith("\n"):
        text += "\n"
    path.write_text(text, encoding="utf-8", newline="\n")
    print("patched: grammar_tense_track.dart (+b11d)")


def patch_practice_bank(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    if "b11dPracticeBank" in text:
        print("practice_tense_bank already has b11d; skip")
        return
    block = load_block("b11d_bank_block.dart.txt")
    text = text.rstrip() + "\n" + block
    if not text.endswith("\n"):
        text += "\n"
    path.write_text(text, encoding="utf-8", newline="\n")
    print("patched: grammar_practice_tense_bank.dart (+b11d bank)")


def patch_banks(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    if "E-GR-B-11D-P" in text:
        print("practice_banks already has B-11D; skip")
        return
    text = text.replace(
        "    'E-GR-B-11C-P' => b11cPracticeBank,\n",
        "    'E-GR-B-11C-P' => b11cPracticeBank,\n"
        "    'E-GR-B-11D-P' => b11dPracticeBank,\n",
        1,
    )
    text = text.replace(
        "    'E-GR-B-11C-P',\n",
        "    'E-GR-B-11C-P',\n    'E-GR-B-11D-P',\n",
        1,
    )
    path.write_text(text, encoding="utf-8", newline="\n")
    print("patched: grammar_practice_banks.dart")


def patch_session(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    if "E-GR-B-11D-P" in text:
        print("practice_session already has B-11D; skip")
        return
    text = text.replace(
        "  'E-GR-B-11C-P',\n",
        "  'E-GR-B-11C-P',\n  'E-GR-B-11D-P',\n",
        1,
    )
    old = "levelId == 'E-GR-B-11B-P' || levelId == 'E-GR-B-11C-P')"
    new = "levelId == 'E-GR-B-11B-P' || levelId == 'E-GR-B-11C-P' || levelId == 'E-GR-B-11D-P')"
    if old not in text:
        raise SystemExit("compose take(10) branch not found")
    text = text.replace(old, new, 1)
    path.write_text(text, encoding="utf-8", newline="\n")
    print("patched: grammar_practice_session.dart")


def verify() -> None:
    basic = (DATA / "grammar_basic_unit1.dart").read_text(encoding="utf-8")
    assert "E-GR-B-11D-T" in basic and "E-GR-B-11D-P" in basic
    assert "b11dGlossary" in basic and "b11dTheory" in basic and "b11dPractice" in basic
    assert "titleKo: '22 시제 · 미래완료'" in basic
    assert "titleKo: '23 전치사1'" in basic
    assert "titleKo: '21 시제 · 과거완료'" in basic
    tense = (DATA / "grammar_tense_track.dart").read_text(encoding="utf-8")
    assert "b11dTheory" in tense and "b11d-a1" in tense
    bank = (DATA / "grammar_practice_tense_bank.dart").read_text(encoding="utf-8")
    assert bank.count("gCompose('b11d-") == 30
    sess = (DATA / "grammar_practice_session.dart").read_text(encoding="utf-8")
    assert "E-GR-B-11D-P" in sess
    banks = (DATA / "grammar_practice_banks.dart").read_text(encoding="utf-8")
    assert "b11dPracticeBank" in banks
    print("verify OK")


def write_notes() -> None:
    NOTES.parent.mkdir(parents=True, exist_ok=True)
    notes = load_block("b_future_perfect_APPLY_NOTES.txt")
    NOTES.write_text(notes, encoding="utf-8", newline="\n")
    print(f"notes: {NOTES}")


def main() -> None:
    print(f"ROOT={ROOT}")
    assert DATA.is_dir(), DATA
    for name in RENUMBER_FILES:
        renumber_file(DATA / name)
    patch_tense_track(DATA / "grammar_tense_track.dart")
    patch_practice_bank(DATA / "grammar_practice_tense_bank.dart")
    patch_basic_unit1(DATA / "grammar_basic_unit1.dart")
    patch_banks(DATA / "grammar_practice_banks.dart")
    patch_session(DATA / "grammar_practice_session.dart")
    verify()
    write_notes()
    print("DONE")


if __name__ == "__main__":
    main()
