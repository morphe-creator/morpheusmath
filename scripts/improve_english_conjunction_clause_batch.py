import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d52c-w1": "because절이 집에 있었던 이유인 it rained를 설명합니다. because 뒤에는 주어와 동사가 있는 절이 옵니다.",
    "d52c-w2": "so가 비가 왔다는 상황과 집에 있었다는 결과를 연결합니다. 앞절은 원인, 뒤절은 결과입니다.",
    "d52c-w3": "although절이 피곤했다는 양보 배경을 제시하고, 뒤의 I studied가 예상 밖의 중심 내용입니다.",
    "d52c-w4": "but이 피곤했다는 절과 공부했다는 절을 대등하게 대비합니다.",
    "d52c-w5": "because she was happy가 미소를 지은 이유를 설명하는 종속절입니다.",
    "d52c-w6": "Though it was cold가 추웠다는 양보 배경을 제시하고, we went outside가 중심 내용입니다.",
    "d52c-w7": "because he was tired가 일찍 떠난 이유를 뒤에서 설명합니다.",
    "d52c-w8": "Although she was sick가 아팠다는 양보 배경이고, she went to school이 예상 밖의 행동입니다.",
    "d52c-w9": "so가 교통이 혼잡했다는 상황과 늦었다는 결과를 연결합니다.",
    "d52c-w10": "but이 어렸다는 내용과 침착했다는 내용을 대조하는 두 절을 연결합니다.",
    "d52c-w11": "Because it was raining이 이유절로 먼저 나오고 I stayed home이 중심절로 이어집니다. so를 함께 쓰지 않습니다.",
    "d52c-w12": "although I was tired가 뒤에서 양보 배경을 설명하고 I studied가 중심절입니다.",
    "d52c-w13": "so가 피곤했다는 원인과 일찍 떠났다는 결과를 연결합니다.",
    "d52c-w14": "but이 아팠다는 절과 학교에 갔다는 절을 같은 수준에서 대비합니다.",
    "d52c-w15": "but이 추웠다는 내용과 밖에 나갔다는 예상 밖의 행동을 연결합니다. although와 달리 두 절을 대등하게 잇습니다.",
    "d52c-w16": "so가 행복했다는 이유와 미소를 지었다는 결과를 연결합니다.",
    "d52c-w17": "because the traffic was heavy가 늦었다는 이유를 설명하는 절입니다.",
    "d52c-w18": "Although it was raining이 양보 배경으로 앞에 오며, but을 겹쳐 쓰지 않습니다.",
    "d52c-w19": "중심절 We played를 먼저 말한 뒤 although it was raining으로 양보 배경을 덧붙입니다.",
    "d52c-w20": "Although he was young이 배경이고 he was very calm이 중심절입니다.",
    "d52c-w21": "because of 뒤에는 주어와 동사가 없는 명사구 the rain이 옵니다. because + 절과 구별합니다.",
    "d52c-w22": "Because she was sick가 이유절로 먼저 나오고 she stayed home이 결과에 해당하는 중심절입니다.",
    "d52c-w23": "because he passed the test가 기뻤던 이유를 설명합니다. because 뒤에는 완전한 절이 옵니다.",
    "d52c-w24": "so가 시험을 잘 본 상황과 기뻤다는 결과를 연결합니다.",
    "d52c-w25": "although she was busy가 양보 배경을 나타내므로 but을 겹쳐 쓰지 않습니다.",
    "d52c-w26": "but이 바빴다는 절과 도와주었다는 절을 대등하게 대비합니다.",
    "d52c-w27": "so가 바람이 불었다는 상황과 창문을 닫았다는 결과를 연결합니다.",
    "d52c-w28": "because it was windy가 창문을 닫은 이유를 뒤에서 설명합니다.",
    "d52c-w29": "Though he tried가 노력했다는 양보 배경이고 he failed가 중심 결과입니다.",
    "d52c-w30": "but이 노력했다는 절과 실패했다는 절을 대등하게 대비합니다.",
    "d52d-w1": "because 뒤에 주어 it과 동사 rained가 있는 절이 옵니다. because of처럼 명사구를 뒤에 두지 않습니다.",
    "d52d-w2": "because of 뒤에는 명사구 the rain이 옵니다. 뒤에 주어와 동사가 있는 절을 바로 붙이지 않습니다.",
    "d52d-w3": "Although 뒤에 it was raining이라는 완전한 절이 오므로 접속사로 쓰였습니다.",
    "d52d-w4": "Despite 뒤에는 명사구 the rain이 옵니다. 절을 쓰려면 although를 사용합니다.",
    "d52d-w5": "while 뒤에 he was studying이라는 절이 와서 두 행동이 겹친 시간을 나타냅니다.",
    "d52d-w6": "during 뒤에는 명사구 the class가 옵니다. while처럼 주어와 동사가 있는 절을 바로 연결하지 않습니다.",
    "d52d-w7": "after가 전치사로 쓰여 뒤에 명사 school이 옵니다. 학교가 끝난 후라는 시간 관계를 나타냅니다.",
    "d52d-w8": "after가 접속사로 쓰여 뒤에 school ended라는 절이 옵니다.",
    "d52d-w9": "before 뒤에 명사 dinner가 오므로 전치사 용법입니다.",
    "d52d-w10": "before 뒤에 you eat dinner라는 절이 오므로 접속사 용법입니다.",
    "d52d-w11": "because 뒤에 she was sick라는 완전한 절이 오므로 이유를 연결하는 접속사입니다.",
    "d52d-w12": "because of 뒤에 명사구 her illness가 오므로 전치사 표현입니다.",
    "d52d-w13": "Although 뒤에 it rained라는 절이 와서 비가 왔다는 양보 배경을 나타냅니다.",
    "d52d-w14": "In spite of 뒤에 명사구 the rain이 옵니다. despite와 같은 양보 의미입니다.",
    "d52d-w15": "after 뒤에 동명사구 eating dinner가 옵니다. 전치사 뒤에서 명사 역할을 하는 표현입니다.",
    "d52d-w16": "because of 뒤에 the good news라는 명사구가 와서 미소를 지은 원인을 나타냅니다.",
    "d52d-w17": "because 뒤에 she was happy라는 절이 와서 미소를 지은 이유를 설명합니다.",
    "d52d-w18": "Despite 뒤에 명사 the cold가 와서 추위에도 불구하고라는 양보를 나타냅니다.",
    "d52d-w19": "Though 뒤에 it was cold라는 절이 오므로 접속사로 쓰였습니다.",
    "d52d-w20": "during 뒤에 the meeting이라는 명사구가 와서 회의가 진행된 시간을 나타냅니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_coord_conj3_bank.dart"): [k for k in UPDATES if k.startswith("d52c-")],
    Path("lib/features/english_grammar/data/grammar_practice_coord_conj4_bank.dart"): [k for k in UPDATES if k.startswith("d52d-")],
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
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52C.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52D.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
