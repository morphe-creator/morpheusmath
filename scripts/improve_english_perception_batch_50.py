import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d49-w11": "them은 축구하는 동작의 주체인 목적어이고, watch가 시제를 담당하므로 play는 원형 목적격보어입니다.",
    "d49-w12": "the dog가 달리는 주체이고 running은 그 동작이 진행 중인 장면을 나타내는 목적격보어입니다.",
    "d49-w13": "her가 떠나는 주체이고 saw가 과거시제를 담당하므로 leave는 원형 목적격보어입니다.",
    "d49-w14": "her가 떠나는 주체이고 leaving은 떠나는 동작이 진행 중인 장면을 나타냅니다.",
    "d49-w15": "him이 소리치는 주체이며 heard가 시제를 담당하므로 shout는 원형 목적격보어입니다.",
    "d49-w16": "him이 소리치는 주체이고 shouting은 소리가 진행 중인 장면을 나타내는 목적격보어입니다.",
    "d49-w17": "the boys가 달리는 주체이고 watched가 시제를 담당하므로 run은 원형 목적격보어입니다.",
    "d49-w18": "the boys가 달리는 주체이며 running은 지켜본 순간에 달리기가 진행 중이었음을 나타냅니다.",
    "d49-w19": "the house가 흔들리는 주체이고 felt가 시제를 담당하므로 shake는 원형 목적격보어입니다.",
    "d49-w20": "the house가 흔들리는 주체이고 shaking은 흔들림이 진행 중인 장면을 나타냅니다.",
    "d49-w21": "them이 길을 건너는 주체이고 the street는 cross의 목적어입니다. saw가 시제를 담당하므로 cross는 원형입니다.",
    "d49-w22": "them이 건너는 주체이며 crossing은 길을 건너는 동작이 진행 중인 장면을 나타냅니다.",
    "d49-w23": "me가 이름을 부르는 주체이고 her name은 call의 목적어입니다. heard가 시제를 담당하므로 call은 원형입니다.",
    "d49-w24": "me가 부르는 주체이고 calling은 이름을 부르는 동작이 진행 중인 장면을 나타냅니다.",
    "d49-w25": "her가 노래하는 주체이고 a song은 sing의 목적어입니다. watched가 시제를 담당하므로 sing은 원형입니다.",
    "d49-w26": "her가 노래하는 주체이고 singing은 노래하는 동작이 진행 중인 장면을 나타냅니다.",
    "d49-w27": "running은 dog를 꾸미는 현재분사입니다. 목적어 뒤 목적격보어가 아니라 명사 앞에서 개의 상태를 설명합니다.",
    "d49-w28": "the children이 노는 주체이고 playing은 목적격보어입니다. in the park는 노는 장소를 설명합니다.",
    "d49-w29": "the birds가 노래하는 주체이고 heard가 시제를 담당하므로 sing은 원형 목적격보어입니다.",
    "d49-w30": "the birds가 노래하는 주체이며 singing은 노래가 진행 중인 소리를 나타내는 목적격보어입니다.",
    "d49b-w1": "my name은 불리는 대상이므로 called라는 과거분사가 수동 관계를 나타냅니다. heard는 지각동사입니다.",
    "d49b-w2": "the man은 기자들에게 둘러싸이는 대상이므로 surrounded by가 수동 관계를 나타냅니다.",
    "d49b-w3": "my arm은 잡아당김을 받는 대상이므로 pulled라는 과거분사를 목적격보어로 씁니다.",
    "d49b-w4": "her가 노래하는 주체이므로 sing은 원형 목적격보어입니다. 능동 관계이며 과거분사가 아닙니다.",
    "d49b-w5": "her가 노래하는 주체이고 singing은 노래가 진행 중인 장면을 나타냅니다.",
    "d49b-w6": "the door가 닫힌 결과 상태에 있으므로 closed를 목적격보어로 씁니다.",
    "d49b-w7": "the door와 locked가 상태 관계를 이루며, find 뒤의 목적격보어가 문 상태를 설명합니다.",
    "d49b-w8": "keep the door closed는 문을 닫힌 상태로 계속 두었다는 5형식입니다. closed가 목적격보어입니다.",
    "d49b-w9": "능동 지각동사 saw 뒤에서 him이 enter의 주체이므로 원형 enter를 씁니다.",
    "d49b-w10": "지각동사가 수동태 was seen이 되면 능동의 원형 enter 앞에 to가 붙어 to enter가 됩니다.",
    "d49b-w11": "능동 구조에서 her가 sing의 주체이므로 원형 sing을 씁니다. heard가 시제를 담당합니다.",
    "d49b-w12": "hear가 수동태 was heard가 되면서 능동의 원형 sing 앞에 to가 붙어 to sing이 됩니다.",
    "d49b-w13": "the window가 깨진 대상이므로 broken이라는 과거분사가 수동 관계와 결과 상태를 나타냅니다.",
    "d49b-w14": "my hand는 잡히는 대상이므로 held라는 과거분사를 목적격보어로 씁니다.",
    "d49b-w15": "the bell이 울리는 대상이라는 수동적 의미로 rung을 사용합니다. heard가 지각동사입니다.",
    "d49b-w16": "him이 뛰는 주체이므로 원형 run을 씁니다. 목적어와 목적격보어가 능동 관계입니다.",
    "d49b-w17": "him이 뛰는 주체이고 running은 달리기가 진행 중인 장면을 나타냅니다.",
    "d49b-w18": "him은 붙잡히는 대상이므로 caught라는 과거분사가 수동 관계를 나타냅니다.",
    "d49b-w19": "the window가 깨진 결과 상태에 있으므로 broken을 목적격보어로 씁니다. find는 상태를 발견하는 5형식입니다.",
    "d49b-w20": "keep the window closed는 창문을 닫힌 상태로 계속 두었다는 5형식입니다.",
    "d49b-w21": "her가 방을 나가는 주체이므로 능동 지각동사 saw 뒤에 원형 leave를 씁니다.",
    "d49b-w22": "see가 수동태 was seen이 되면서 능동의 원형 leave 앞에 to가 붙어 to leave가 됩니다.",
    "d49b-w23": "him이 소리치는 주체이므로 능동 지각동사 heard 뒤에 원형 shout를 씁니다.",
    "d49b-w24": "hear가 수동태 was heard가 되면서 원형 shout 앞에 to가 붙어 to shout가 됩니다.",
    "d49b-w25": "the song은 불리는 대상이므로 sung이라는 과거분사가 수동 관계를 나타냅니다.",
    "d49b-w26": "the door가 잠긴 결과 상태에 있으므로 locked를 목적격보어로 씁니다.",
    "d49b-w27": "the letter가 쓰이는 대상이므로 written이라는 과거분사가 수동 관계를 나타냅니다.",
    "d49b-w28": "us가 들어가는 주체이므로 능동 지각동사 saw 뒤에 목적격 us와 원형 enter를 씁니다.",
    "d49b-w29": "see가 수동태 were seen이 되면서 능동의 원형 enter 앞에 to가 붙어 to enter가 됩니다.",
    "d49b-w30": "keep the door locked는 문을 잠긴 상태로 계속 두었다는 5형식이며 locked가 목적격보어입니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_perception_bank.dart"): [k for k in UPDATES if k.startswith("d49-")],
}


# d49b lives in the same Dart file.
FILES[Path("lib/features/english_grammar/data/grammar_practice_perception_bank.dart")].extend(
    k for k in UPDATES if k.startswith("d49b-")
)


for path, ids in FILES.items():
    text = path.read_text(encoding="utf-8")
    for item_id in ids:
        explanation = UPDATES[item_id]
        pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)(?:'(?:[^'\\]|\\.)*'\s*)+(?=,\s*distractors:)"
        text, count = re.subn(pattern, rf"\g<1>'{explanation}'", text, count=1, flags=re.DOTALL)
        if count != 1:
            raise SystemExit(f"could not update {item_id}: {count}")
    path.write_text(text, encoding="utf-8", newline="\n")


for path in [
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49B.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49C.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
