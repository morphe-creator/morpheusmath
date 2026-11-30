from pathlib import Path
import re

from docx import Document


ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "lib/features/english_grammar/data/grammar_practice_verb_vs_verbal_bank.dart"

EXPLANATIONS = {
    "d59b-w11": "관계절의 중심동사구는 have been studying이고, 주절의 중심동사구는 are waiting입니다. who가 students를 설명합니다.",
    "d59b-w12": "waiting outside는 students를 현재분사로 수식하고, 주절의 중심동사구는 have been studying입니다.",
    "d59b-w13": "주절의 중심동사는 is이고, that Mina bought yesterday는 book을, what I have been looking for는 is의 보어를 설명합니다.",
    "d59b-w14": "Having finished the report는 주절보다 먼저 끝난 일을 압축하고, started가 중심동사입니다. that절의 중심동사는 recommended입니다.",
    "d59b-w15": "saw가 중심동사이고, standing by the door와 talking to Mina가 the boy를 이어서 설명하는 준동사 수식입니다.",
    "d59b-w16": "주절의 중심동사는 was이고, that절의 tried와 than절의 expected도 각각 절의 중심동사입니다.",
    "d59b-w17": "주절의 중심동사는 was이며, why절의 decided와 that절의 was raining이 각각 별도의 절을 이끕니다.",
    "d59b-w18": "suggest는 동명사를 목적어로 취하므로 suggested restarting을 쓰고, that Joon was using이 computer를 설명합니다.",
    "d59b-w19": "주절의 중심동사는 decided이고, who절 안에서는 will have been working이 하나의 미래완료진행 중심동사구입니다.",
    "d59b-w20": "accepted가 주절의 중심동사이고, Not knowing은 부수 상황을 나타내는 분사구문입니다. 두 what절에는 wanted와 had brought가 있습니다.",
    "d59b-w21": "realized 뒤 that절 안에 who절이 들어 있습니다. who절의 중심동사구는 had been waiting이고, 주절 안의 중심동사구는 had not been able입니다.",
    "d59b-w22": "tried using은 방법으로 시험해 본다는 뜻이고, that Joon recommended yesterday가 method를 설명합니다.",
    "d59b-w23": "handed가 주절의 중심동사이고, Having finished는 먼저 끝난 일을, standing by the door는 colleague를 설명합니다.",
    "d59b-w24": "was가 주절의 중심동사이고, What I had been looking for가 주어입니다. that the teacher had left가 material을 설명합니다.",
    "d59b-w25": "when절의 arrived, 관계절의 had been working, 주절의 stopped가 각각 중심동사이고, to take a short break는 멈춘 목적입니다.",
    "d59b-w26": "are가 주절의 중심동사이고, waiting outside는 students를 현재분사로 수식합니다.",
    "d59b-w27": "has been studying 전체가 현재완료진행의 하나의 중심동사구이며, since morning은 시작점을 나타냅니다.",
    "d59b-w28": "because절의 was와 주절의 went가 각각 중심동사이므로 분사구문이 아니라 두 절로 이루어진 문장입니다.",
    "d59b-w29": "What Mina wants to buy가 주어 명사절이고, 그 안의 wants와 주절의 is가 각각 중심동사입니다.",
    "d59b-w30": "is already being used가 주절의 중심동사구이고, installed yesterday는 machine을 과거분사로 수식합니다.",
}


def replace_explanation(source: str, item_id: str, explanation: str) -> str:
    pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
    updated, count = re.subn(
        pattern,
        lambda match: match.group(1) + repr(explanation),
        source,
        count=1,
        flags=re.S,
    )
    if count != 1:
        raise ValueError(f"could not update {item_id}")
    return updated


source = TARGET.read_text(encoding="utf-8")
for item_id, explanation in EXPLANATIONS.items():
    source = replace_explanation(source, item_id, explanation)
TARGET.write_text(source, encoding="utf-8")
print(f"updated source: {TARGET.name}")

doc = ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-59B.docx"
document = Document(str(doc))
print(f"document preserved: {doc} ({len(document.paragraphs)} paragraphs)")
print(f"total updated: {len(EXPLANATIONS)}")
