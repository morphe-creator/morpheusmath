# -*- coding: utf-8 -*-
"""Patch existing grammar files. UTF-8. No git."""
from pathlib import Path

ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")

def write(rel, text):
    path = ROOT / rel
    path.write_text(text, encoding="utf-8", newline="\n")
    print("patched", rel, "bytes", path.stat().st_size)

# ── grammar_basic_unit1.dart ─────────────────────────────
u = read("lib/features/english_grammar/data/grammar_basic_unit1.dart")
imp = "import 'package:morpheusmath/features/english_grammar/data/grammar_unit1_patterns.dart';\n"
add_imp = (
    "import 'package:morpheusmath/features/english_grammar/data/grammar_cycle2_intro.dart';\n"
    "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_capstone_bank.dart';\n"
    "import 'package:morpheusmath/features/english_grammar/data/grammar_unit1_patterns.dart';\n"
)
if "grammar_cycle2_intro.dart" not in u:
    if imp not in u:
        raise SystemExit("import anchor missing in basic_unit1")
    u = u.replace(imp, add_imp, 1)

old_cmt = "/// B-20: 동명사1 (명사 자리 · 성질이 남음 · 현재분사와 자리)\n"
new_cmt = (
    "/// B-20: 동명사1 (명사 자리 · 성질이 남음 · 현재분사와 자리)\n"
    "/// B-Q: 순환1 개념이해 퀴즈 / B-W: 순환1 작문 (이론 없음)\n"
    "/// M-00: 순환2 입문 · 의미 층을 쌓는 이유\n"
)
if "E-GR-B-Q" not in u.split("grammarBasicUnit1Levels", 1)[0]:
    u = u.replace(old_cmt, new_cmt, 1)

spread = (
    "    ...grammarCycle1CapstoneLevels,\n"
    "    ...grammarCycle2IntroLevels,\n"
)
if "...grammarCycle1CapstoneLevels" not in u:
    needle = "    goalKo: '동명사 자리·대상을 확인하고 문장을 만든다.',\n  ),\n];"
    if needle not in u:
        raise SystemExit("levels close needle missing")
    u = u.replace(
        needle,
        "    goalKo: '동명사 자리·대상을 확인하고 문장을 만든다.',\n  ),\n"
        + spread
        + "];",
        1,
    )

m00_case = "    case 'E-GR-M-00-T':\n      return m00Theory;\n"
if "E-GR-M-00-T" not in u:
    needle = "    case 'E-GR-B-20-T':\n      return b20Theory;\n    default:"
    if needle not in u:
        raise SystemExit("theory switch needle missing")
    u = u.replace(
        needle,
        "    case 'E-GR-B-20-T':\n      return b20Theory;\n"
        + m00_case
        + "    default:",
        1,
    )
write("lib/features/english_grammar/data/grammar_basic_unit1.dart", u)

# ── grammar_practice_banks.dart ──────────────────────────
b = read("lib/features/english_grammar/data/grammar_practice_banks.dart")
if "grammar_practice_capstone_bank.dart" not in b:
    b = b.replace(
        "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_tense_bank.dart';\n",
        "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_tense_bank.dart';\n"
        "import 'package:morpheusmath/features/english_grammar/data/grammar_practice_capstone_bank.dart';\n"
        "import 'package:morpheusmath/features/english_grammar/data/grammar_cycle2_intro.dart';\n",
        1,
    )
if "'E-GR-B-Q'" not in b:
    b = b.replace(
        "    'E-GR-B-20-P' => b20PracticeBank,\n    _ => const [],",
        "    'E-GR-B-20-P' => b20PracticeBank,\n"
        "    'E-GR-B-Q' => bqPracticeBank,\n"
        "    'E-GR-B-W' => bwPracticeBank,\n"
        "    'E-GR-M-00-P' => m00PracticeBank,\n"
        "    _ => const [],",
        1,
    )
if "'E-GR-B-Q'," not in b:
    b = b.replace(
        "    'E-GR-B-20-P',\n  ];",
        "    'E-GR-B-20-P',\n    'E-GR-B-Q',\n    'E-GR-M-00-P',\n  ];",
        1,
    )
write("lib/features/english_grammar/data/grammar_practice_banks.dart", b)

# ── grammar_practice_session.dart ────────────────────────
s = read("lib/features/english_grammar/data/grammar_practice_session.dart")
if "'E-GR-B-W'" not in s:
    s = s.replace(
        "  'E-GR-B-07-P',\n};",
        "  'E-GR-B-07-P',\n  'E-GR-B-W',\n};",
        1,
    )
hook = """  if (grammarPracticeIsComposeOnly(levelId)) {
    return take(GrammarPracticeKind.compose, grammarPracticePerType);
  }
"""
extra = """  if (grammarPracticeIsComposeOnly(levelId)) {
    return take(GrammarPracticeKind.compose, grammarPracticePerType);
  }
  if (levelId == 'E-GR-B-Q') {
    return take(GrammarPracticeKind.interpret, 10);
  }
  if (levelId == 'E-GR-M-00-P') {
    return [
      ...take(GrammarPracticeKind.interpret, 5),
      ...take(GrammarPracticeKind.compose, 5),
    ];
  }
"""
if "E-GR-B-Q" not in s.split("samplePracticeFor", 1)[-1]:
    if hook not in s:
        raise SystemExit("session hook missing")
    s = s.replace(hook, extra, 1)
write("lib/features/english_grammar/data/grammar_practice_session.dart", s)

# ── training screen zone for M-00 ────────────────────────
t = read("lib/features/english_grammar/presentation/grammar_training_screen.dart")
zone = """      (
        unit: 21,
        title: '동명사1',
        subtitle: 'B-20 · 명사 자리·성질',
        accent: Color(0xFF80DEEA),
      ),
"""
zone_add = """      (
        unit: 21,
        title: '동명사1',
        subtitle: 'B-20 · 명사 자리·성질',
        accent: Color(0xFF80DEEA),
      ),
      (
        unit: 24,
        title: '순환2 입문',
        subtitle: '의미 층을 쌓는 이유',
        accent: Color(0xFFFFCC80),
      ),
"""
if "unit: 24" not in t:
    if zone not in t:
        raise SystemExit("zone anchor missing")
    t = t.replace(zone, zone_add, 1)
write("lib/features/english_grammar/presentation/grammar_training_screen.dart", t)

# ── cycle1 curriculum next-steps note ────────────────────
c = read("docs/english_grammar/basic_cycle1_curriculum.md")
old8 = """## 8. 다음 작업

- [ ] B-03 개념 4페이지 전문 샘플  
- [ ] B-00~B-05 문제 풀 20문항씩  
- [ ] 족보 PDF 단원명 확정 매핑표  
- [ ] `E-GR-B-*` 레벨 정의 코드 스캐폴드  

이 문서가 **기초등급 라인·커리큘럼의 기준안**입니다.
"""
new8 = """## 8. 다음 작업

앱 반영(순환1): `E-GR-B-00` … `E-GR-B-20` 이론+연습, 캡스톤 `E-GR-B-Q`(개념이해 퀴즈) · `E-GR-B-W`(작문).

- [x] 순환1 맵 · 캡스톤 Q/W  
- [ ] 중급 이어가기: `docs/english_grammar/cycle2_curriculum.md` (앱은 M-00부터)  
- [ ] 심화 기준안: `docs/english_grammar/cycle3_curriculum.md`

이 문서가 **기초등급 라인·커리큘럼의 기준안**입니다.
"""
if "E-GR-B-Q" not in c:
    if old8 not in c:
        print("WARN: curriculum section 8 not exact, append note")
        c = c.rstrip() + "\n\n## 앱 반영 메모\n\n순환1 캡스톤: E-GR-B-Q / E-GR-B-W. 다음 등급 문서: cycle2_curriculum.md, cycle3_curriculum.md.\n"
    else:
        c = c.replace(old8, new8, 1)
    write("docs/english_grammar/basic_cycle1_curriculum.md", c)
else:
    print("curriculum already notes capstone")

print("ALL PATCHES OK")
