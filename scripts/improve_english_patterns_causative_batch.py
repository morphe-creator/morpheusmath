import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d50-w21": "can 뒤에는 주어와 관계없이 동사원형 sing을 씁니다. can이 노래할 수 있다는 가능을 나타냅니다.",
    "d50-w22": "taste 뒤의 sweet은 케이크의 맛을 설명하는 형용사 주격보어입니다. 부사 sweetly가 아닙니다.",
    "d50-w23": "gave는 받는 사람 me와 주어진 물건 a book을 함께 취하는 4형식입니다. book 앞에는 부정관사 a가 필요합니다.",
    "d50-w24": "주어가 He이므로 현재시제 동사에 -s를 붙여 plays를 씁니다. every day는 반복을 나타내는 시간 수식어구입니다.",
    "d50-w25": "was cleaned는 be동사와 과거분사가 결합한 수동태입니다. the room이 청소되는 대상이고 by Mina는 행위자입니다.",
    "d50-w26": "sent는 me와 a letter 두 목적어를 취하는 4형식입니다. me는 받는 사람이고 a letter는 보내진 물건입니다.",
    "d50-w27": "kept는 the room을 clean한 상태로 유지했다는 5형식입니다. clean은 목적격보어인 형용사입니다.",
    "d50-w28": "My sister가 주어이고 reads가 동사, English books가 목적어입니다. every night은 반복되는 시간을 나타냅니다.",
    "d50-w29": "became은 상태 변화를 나타내는 연결동사이고 quiet은 The room의 상태를 설명하는 주격보어입니다.",
    "d50-w30": "made는 me를 sad한 상태로 만들었다는 5형식입니다. me와 sad가 주어와 보어처럼 연결됩니다.",
    "d51-w1": "Swimming 전체가 문장의 주어인 동명사구입니다. is 뒤의 fun은 Swimming을 설명하는 주격보어입니다.",
    "d51-w2": "swimming은 boy 앞에서 소년을 꾸미는 현재분사입니다. 명사 앞 수식이므로 목적격보어가 아닙니다.",
    "d51-w3": "the boy가 수영하는 주체이고 swimming은 목적어의 진행 중 행동을 설명하는 목적격보어입니다.",
    "d51-w4": "to do가 homework를 의미상 목적어로 취해 ‘해야 할 숙제’를 만듭니다. to부정사의 수식 용법입니다.",
    "d51-w5": "broken은 window가 깨진 결과 상태를 나타내며 window를 앞에서 꾸미는 과거분사입니다.",
    "d51-w6": "Reading English books 전체가 주어인 동명사구이고, 안쪽에서 reading이 English books를 목적어로 취합니다.",
    "d51-w7": "want 뒤의 to read가 원하는 내용을 나타내고 the book은 read의 목적어입니다. carefully는 읽는 방식을 설명합니다.",
    "d51-w8": "to buy milk는 밖에 나간 목적을 나타내는 to부정사구입니다. buy가 milk를 목적어로 취합니다.",
    "d51-w9": "to sit on이 chair를 뒤에서 수식하며 chair는 sit on의 전치사 목적어입니다.",
    "d51-w10": "It은 가주어이고 실제 내용은 to exercise regularly입니다. to부정사구가 진짜 주어 역할을 합니다.",
    "d51-w11": "make + 목적어 + 동사원형 구조입니다. him이 clean의 주체이므로 cleaned나 to clean이 아니라 clean을 씁니다.",
    "d51-w12": "him이 청소하는 주체이고 cleaning은 그 행동이 진행 중인 장면을 나타내는 목적격보어입니다.",
    "d51-w13": "have + 목적어 + 과거분사 구조입니다. the room은 청소를 받는 대상이므로 cleaned를 씁니다.",
    "d51-w14": "made + 목적어 + 형용사 구조의 5형식입니다. me가 sad한 상태가 되었으므로 sad가 목적격보어입니다.",
    "d51-w15": "my name은 불리는 대상이므로 called라는 과거분사가 수동 관계를 나타냅니다.",
    "d51-w16": "make + 목적어 + 동사원형 구조입니다. him이 leave의 주체이므로 to leave가 아니라 leave를 씁니다.",
    "d51-w17": "saw + 목적어 + 동사원형 구조입니다. him이 leave의 주체이고 saw가 과거시제를 담당합니다.",
    "d51-w18": "get + 목적어 + to부정사 구조이므로 him 뒤에 to help를 씁니다. make와 달리 get은 to를 요구합니다.",
    "d51-w19": "feel이 연결동사로 쓰여 soft가 The fabric의 상태를 설명하는 주격보어가 됩니다. 목적어가 없는 2형식입니다.",
    "d51-w20": "felt + 목적어 + 원형의 5형식입니다. the ground가 shake의 주체이고 shake는 원형 목적격보어입니다.",
    "d51-w21": "have + 목적어 + 과거분사 구조입니다. my computer는 수리를 받는 대상이고 repaired가 목적격보어입니다.",
    "d51-w22": "was called가 문장 전체의 수동태입니다. My name이 불리는 대상이며, I heard my name called와 구조가 다릅니다.",
    "d51-w23": "make의 수동태는 be made + to부정사입니다. He was made to wait에서 wait 앞에 to가 필요합니다.",
    "d51-w24": "지각동사 see가 수동태 was seen이 되면서 능동의 원형 enter가 to enter로 바뀝니다.",
    "d51-w25": "hear의 수동태가 was heard이고, 능동의 원형 sing 앞에 to가 붙어 to sing이 됩니다.",
    "d51-w26": "him이 길을 건너는 주체이고 crossing은 동작이 진행 중인 장면을 나타내는 목적격보어입니다.",
    "d51-w27": "get + 목적어 + 과거분사 구조입니다. my phone은 수리를 받는 대상이므로 fixed를 씁니다.",
    "d51-w28": "made + 목적어 + 동사원형 구조입니다. me가 clean의 주체이고 the room은 clean의 목적어입니다.",
    "d51-w29": "It은 가주어이고 실제 내용은 for him to finish the work입니다. for him은 to finish의 의미상 주어입니다.",
    "d51-w30": "her가 우는 주체이고 crying은 우는 동작이 진행 중인 장면을 나타내는 목적격보어입니다.",
    "d52-w1": "and가 두 절을 대등하게 연결합니다. 앞절은 I opened the door, 뒤절은 he came in이라는 완전한 절입니다.",
    "d52-w2": "but이 피곤했다는 내용과 숙제를 끝냈다는 대조를 나타냅니다. 두 절의 주어와 동사가 각각 완성되어 있습니다.",
    "d52-w3": "or가 선택 관계를 나타냅니다. can이 두 동사구에 공통으로 쓰이므로 두 번째 절에서는 come만 사용합니다.",
    "d52-w4": "so가 비가 온 상황과 집에 머문 결과를 연결합니다. 앞절은 원인, 뒤절은 결과입니다.",
    "d52-w5": "and가 She의 두 상태인 kind와 careful을 연결합니다. 두 형용사가 같은 주격보어 자리에 나란히 놓입니다.",
    "d52-w6": "and가 opened와 walked를 연결하며 두 동작의 주어 He가 공통입니다. 두 번째 He를 반복하지 않습니다.",
    "d52-w7": "apples, oranges, bananas, grapes가 모두 bought의 목적어로 나열됩니다. 마지막 항목 앞에 and를 둡니다.",
    "d52-w8": "both A and B 구조로 reading과 swimming을 같은 목적어 자리에 연결합니다. 두 동명사의 형태를 맞춥니다.",
    "d52-w9": "either A or B 구조로 tea와 coffee 중 하나를 선택한다는 뜻을 만듭니다.",
    "d52-w10": "not only A but also B 구조로 kind와 patient를 같은 보어 자리에 연결합니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_eval_bank.dart"): [k for k in UPDATES if k.startswith("d50-")],
    Path("lib/features/english_grammar/data/grammar_practice_eval2_bank.dart"): [k for k in UPDATES if k.startswith("d51-")],
    Path("lib/features/english_grammar/data/grammar_practice_coord_conj_bank.dart"): [k for k in UPDATES if k.startswith("d52-")],
}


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
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-50.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-51.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
