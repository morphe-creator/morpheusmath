import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d49c-w1": "look 뒤의 tired는 She의 상태를 설명하는 주격보어입니다. 따라서 She = tired인 2형식입니다.",
    "d49c-w2": "sound 뒤의 beautiful은 음악의 상태를 설명하는 형용사 주격보어입니다. 부사 beautifully가 아닙니다.",
    "d49c-w3": "smell 뒤의 good은 수프의 상태를 설명하는 주격보어입니다. ‘좋게 냄새를 맡는다’가 아니라 ‘좋은 냄새가 난다’는 뜻입니다.",
    "d49c-w4": "taste 뒤의 sweet은 케이크의 맛 상태를 설명하는 주격보어입니다. 감각동사 뒤에는 형용사를 씁니다.",
    "d49c-w5": "feel 뒤의 soft는 천의 상태를 설명하는 주격보어입니다. 목적어가 없는 2형식이라 softly가 아니라 형용사 soft를 씁니다.",
    "d49c-w6": "feel 뒤의 tired는 I의 상태를 설명하는 주격보어입니다. I = tired인 2형식입니다.",
    "d49c-w7": "him은 뛰는 동작의 주체이고 run은 목적격보어입니다. saw + 목적어 + 원형의 5형식입니다.",
    "d49c-w8": "her는 노래하는 주체이고 singing은 진행 중인 동작을 나타내는 목적격보어입니다.",
    "d49c-w9": "them은 노는 동작의 주체이고 play는 원형 목적격보어입니다. watch + 목적어 + 원형 구조입니다.",
    "d49c-w10": "the ground는 흔들리는 주체이고 shake는 원형 목적격보어입니다. I feel tired와 달리 목적어가 있는 5형식입니다.",
    "d49c-w11": "look 뒤의 happy는 She의 상태를 설명하는 형용사 주격보어입니다. happily가 아닙니다.",
    "d49c-w12": "her는 우는 동작의 주체이고 crying은 진행 중인 동작을 나타내는 목적격보어입니다.",
    "d49c-w13": "sound 뒤의 strange는 음악의 상태를 설명하는 형용사 주격보어입니다. strangely가 아닙니다.",
    "d49c-w14": "him은 소리치는 주체이고 shout는 원형 목적격보어입니다. 감각동사 뒤에서 목적어와 보어가 능동 관계를 이룹니다.",
    "d49c-w15": "someone은 touch의 주체이고 my shoulder는 touch의 목적어입니다. felt + 목적어 + 원형의 5형식입니다.",
    "d49c-w16": "look 뒤의 sleepy는 He의 상태를 설명하는 주격보어입니다. 따라서 2형식입니다.",
    "d49c-w17": "sound 뒤의 interesting은 이야기가 어떤지 설명하는 형용사 주격보어입니다. 부사 interestingly가 아닙니다.",
    "d49c-w18": "smell 뒤의 nice는 꽃의 냄새 상태를 설명하는 형용사 주격보어입니다.",
    "d49c-w19": "taste 뒤의 salty는 수프의 맛 상태를 설명하는 형용사 주격보어입니다.",
    "d49c-w20": "feel 뒤의 cold는 물의 상태를 설명하는 주격보어입니다. 목적어가 없는 2형식입니다.",
    "d49c-w21": "feel 뒤의 happy는 She의 상태를 설명하는 주격보어입니다. I felt the ground shake처럼 목적어를 동반한 5형식과 구별합니다.",
    "d49c-w22": "them은 떠나는 주체이고 leave는 원형 목적격보어입니다. 목적어 자리에는 주격 they가 아니라 목적격 them을 씁니다.",
    "d49c-w23": "the baby는 우는 주체이고 crying은 진행 중인 동작을 나타내는 목적격보어입니다.",
    "d49c-w24": "him은 춤추는 주체이고 dance는 원형 목적격보어입니다. watched가 시제를 담당합니다.",
    "d49c-w25": "the floor는 움직이는 주체이고 move는 원형 목적격보어입니다. The water feels cold는 주어의 상태를 설명하는 2형식입니다.",
    "d49c-w26": "They가 복수 주어이므로 look을 쓰며, tired는 They의 상태를 설명하는 주격보어입니다.",
    "d49c-w27": "him은 달리는 주체이고 running은 진행 중인 동작을 나타내는 목적격보어입니다.",
    "d49c-w28": "sound 뒤의 good은 계획의 상태를 설명하는 형용사 주격보어입니다. 부사 well이 아닙니다.",
    "d49c-w29": "her는 소리치는 주체이고 shout는 원형 목적격보어입니다. 감각동사 heard가 시제를 담당합니다.",
    "d49c-w30": "the wind는 부는 주체이고 blow는 원형 목적격보어입니다. I feel tired와 달리 목적어가 있는 5형식입니다.",
    "d50-w1": "The dog가 주어이고 barked가 핵심 동사입니다. in the yard, loudly, at night는 장소·방식·시간을 덧붙이는 수식어구입니다.",
    "d50-w2": "My brother가 주어이고 plays가 핵심 동사입니다. soccer는 목적어, after school은 시간을 나타내는 수식어구입니다.",
    "d50-w3": "The students가 주어이고 study가 핵심 동사입니다. English는 목적어이며 in the classroom과 every day는 장소·빈도를 나타냅니다.",
    "d50-w4": "She가 주어이고 finished가 동사, her homework가 목적어입니다. after dinner는 동작이 일어난 시간을 설명합니다.",
    "d50-w5": "The books가 주어이고 are가 연결동사입니다. on the desk는 책의 위치를 설명하며 new는 주격보어입니다.",
    "d50-w6": "became은 주어의 상태 변화를 이어 주는 연결동사이고 a teacher는 She가 된 상태를 설명하는 주격보어입니다.",
    "d50-w7": "met는 목적어를 필요로 하는 3형식 동사이고 a teacher는 만난 대상을 나타내는 목적어입니다. became a teacher와 구조가 다릅니다.",
    "d50-w8": "likes가 동사이고 music은 좋아하는 대상인 목적어입니다. music은 He의 상태를 설명하는 보어가 아닙니다.",
    "d50-w9": "looks는 연결동사이고 tired는 He의 상태를 설명하는 주격보어입니다. He = tired인 2형식입니다.",
    "d50-w10": "elected는 him을 captain으로 만들었다는 의미의 5형식 동사입니다. him과 captain이 같은 대상을 가리킵니다.",
    "d50-w11": "The baby가 주어이고 cried가 동사입니다. 목적어 없이 주어와 동사만으로 의미가 완성되는 1형식입니다.",
    "d50-w12": "became은 상태 변화를 나타내는 연결동사이고 dark는 The sky의 상태를 설명하는 주격보어입니다.",
    "d50-w13": "opened가 동사이고 the window가 열린 대상인 목적어입니다. 창문은 She의 상태를 설명하는 보어가 아닙니다.",
    "d50-w14": "gave는 me와 a camera 두 목적어를 취하는 4형식입니다. me는 받는 사람이고 a camera는 주어진 물건입니다.",
    "d50-w15": "painted는 the wall을 blue한 상태로 만들었다는 5형식입니다. the wall과 blue가 주어-보어 관계를 이룹니다.",
    "d50-w16": "yesterday가 끝난 과거 시점을 나타내므로 visited를 씁니다. the museum은 방문한 대상인 목적어입니다.",
    "d50-w17": "has lived는 과거에 시작해 현재까지 이어지는 거주를 나타냅니다. for five years는 그 기간을 설명합니다.",
    "d50-w18": "can 뒤에는 주어와 관계없이 동사원형 swim을 씁니다. can이 가능의 의미를 담당합니다.",
    "d50-w19": "was broken은 be동사와 과거분사가 결합한 수동태입니다. the window가 깨지는 대상이고 by Tom은 행위자를 나타냅니다.",
    "d50-w20": "must 뒤에는 동사원형 finish를 씁니다. must가 의무를 나타내며 today는 시간을 덧붙입니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_perception_bank.dart"): [k for k in UPDATES if k.startswith("d49c-")],
    Path("lib/features/english_grammar/data/grammar_practice_eval_bank.dart"): [k for k in UPDATES if k.startswith("d50-")],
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
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-49C.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-50.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
