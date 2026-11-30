import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d52-w11": "Tom likes soccer와 Jane likes basketball이라는 두 완전한 절을 and로 대등하게 연결합니다.",
    "d52-w12": "reading과 swimming이 likes의 같은 목적어 자리에서 병렬됩니다. 두 동명사의 형태를 맞춥니다.",
    "d52-w13": "to read와 to write가 wants의 같은 목적어 역할을 하며 나란히 연결됩니다.",
    "d52-w14": "kind와 honest가 He의 상태를 설명하는 같은 주격보어 자리에서 and로 연결됩니다.",
    "d52-w15": "in the morning과 at night가 공부가 일어난 시간을 각각 설명하는 전치사구로 병렬됩니다.",
    "d52-w16": "but이 남동생이 축구를 좋아한다는 내용과 내가 농구를 좋아한다는 내용을 대조합니다. 두 절의 주어를 각각 둡니다.",
    "d52-w17": "and가 She opened the window와 fresh air came in이라는 두 완전한 절을 연결합니다. 주어가 달라 생략하지 않습니다.",
    "d52-w18": "a red shirt와 black shoes가 bought의 같은 목적어 자리에서 명사구로 병렬됩니다.",
    "d52-w19": "red, blue, green, yellow가 모두 choose의 목적어로 나열되고 마지막 or가 선택 목록을 마무리합니다.",
    "d52-w20": "neither A nor B 구조로 tea와 coffee를 모두 좋아하지 않는다는 뜻을 만듭니다.",
    "d52-w21": "both A and B 구조로 apples와 oranges를 likes의 같은 목적어 자리에 연결합니다.",
    "d52-w22": "not only A but also B 구조로 smart와 kind를 같은 주격보어 자리에 연결합니다.",
    "d52-w23": "soccer와 basketball이 played의 같은 목적어 자리에서 and로 연결됩니다.",
    "d52-w24": "can이 walk와 wait에 공통으로 적용되며 or가 두 동사구의 선택 관계를 나타냅니다.",
    "d52-w25": "so가 피곤했다는 원인과 잤다는 결과를 연결합니다. 두 절의 주어 I를 각각 둡니다.",
    "d52-w26": "Tom과 Jane이 함께 주어가 되므로 복수형 동사 are를 씁니다.",
    "d52-w27": "opened the door와 walked into the room이 같은 주어 He를 공유하는 두 동사구입니다.",
    "d52-w28": "a book과 a pen이 bought의 같은 목적어 자리에서 and로 연결됩니다.",
    "d52-w29": "either A or B 구조로 Tom과 Jane 중 한 명이 올 것이라는 선택을 나타냅니다.",
    "d52-w30": "not only A but also B 구조로 Tom과 Jane을 같은 주어 자리에 연결합니다.",
    "d52b-w1": "opened와 walked가 같은 주어 He를 공유하므로 두 번째 주어를 반복하지 않고 and로 동사구를 연결합니다.",
    "d52b-w2": "opened the book과 began to read가 같은 주어 She에 연결된 두 동사구입니다.",
    "d52b-w3": "can이 stay와 come에 공통으로 적용되므로 두 번째 can을 반복하지 않습니다. or가 선택을 나타냅니다.",
    "d52b-w4": "will이 study와 take 두 동사에 함께 적용됩니다. and가 오늘 밤의 공부와 내일의 시험 응시를 연결합니다.",
    "d52b-w5": "apples와 oranges가 bought의 같은 목적어 자리에서 and로 연결됩니다.",
    "d52b-w6": "kind와 patient가 She의 상태를 설명하는 같은 주격보어 자리에서 병렬됩니다.",
    "d52b-w7": "in the morning과 at night가 공부 시간을 나타내는 전치사구로 병렬됩니다.",
    "d52b-w8": "주어가 Tom에서 Jane으로 바뀌므로 두 번째 절의 주어 Jane을 반드시 남겨야 합니다.",
    "d52b-w9": "not only A but also B가 likes reading과 enjoys swimming이라는 두 동사구를 연결합니다.",
    "d52b-w10": "both A and B가 reading과 swimming이라는 두 동명사를 같은 목적어 자리에서 연결합니다.",
    "d52b-w11": "smiled와 waved가 같은 주어 He를 공유하는 두 동사이므로 and로 연결합니다.",
    "d52b-w12": "sat down과 waited가 같은 주어 We에 연결된 두 동사구입니다.",
    "d52b-w13": "Tom이 두 행동의 주체이므로 두 번째 Tom을 생략하고 동사구를 and로 연결합니다.",
    "d52b-w14": "Tom과 Jane이 모두 talked to의 전치사 to가 이끄는 목적어로 병렬됩니다.",
    "d52b-w15": "Tom 앞에는 to, Jane 앞에는 with가 필요하므로 서로 다른 전치사를 각각 남깁니다.",
    "d52b-w16": "to study hard와 to enter college가 Her goal의 내용을 설명하는 같은 보어 자리에서 병렬됩니다.",
    "d52b-w17": "kind, patient, honest가 모두 He의 상태를 설명하는 형용사 주격보어로 나열됩니다.",
    "d52b-w18": "Jane과 Mary가 likes의 두 목적어로 and로 연결됩니다. 두 절이 아니라 하나의 절입니다.",
    "d52b-w19": "Tom likes Jane과 Mary likes John이라는 두 절이 and로 연결되므로 두 번째 절의 주어 Mary와 동사 likes를 남깁니다.",
    "d52b-w20": "both가 likes reading과 enjoys swimming이라는 두 동사구를 열고, and also가 두 번째 동사구를 연결합니다.",
    "d52b-w21": "not only A but also B가 kind와 patient라는 두 주격보어를 연결합니다.",
    "d52b-w22": "studies English와 teaches it이라는 두 동사구를 not only A but also B로 대등하게 연결합니다.",
    "d52b-w23": "but이 피곤했다는 절과 숙제를 끝냈다는 절을 대조하며 뒤 절의 주어 I도 남깁니다.",
    "d52b-w24": "opened the door와 walked into the room이 같은 주어 He를 공유하는 병렬 동사구입니다.",
    "d52b-w25": "reading과 swimming이 likes의 같은 목적어 자리에서 동명사 형태로 병렬됩니다.",
    "d52b-w26": "to read와 to write가 wants의 목적어 역할을 하며 같은 to부정사 형태로 병렬됩니다.",
    "d52b-w27": "neither A nor B가 tea와 coffee를 모두 좋아하지 않는다는 부정 선택을 나타냅니다.",
    "d52b-w28": "either A or B가 tea와 coffee 중 하나를 선택한다는 의미를 만듭니다.",
    "d52b-w29": "두 절의 주어가 She와 fresh air로 다르므로 fresh air를 생략하지 않고 and로 연결합니다.",
    "d52b-w30": "주어가 My brother와 I로 다르므로 두 절의 주어를 각각 둔 채 but으로 대조합니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_coord_conj_bank.dart"): [k for k in UPDATES if k.startswith("d52-")],
    Path("lib/features/english_grammar/data/grammar_practice_coord_conj2_bank.dart"): [k for k in UPDATES if k.startswith("d52b-")],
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
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52B.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
