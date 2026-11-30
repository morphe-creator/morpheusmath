import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d52d-w21": "while 뒤에 she talked라는 절이 와서 그녀가 이야기하는 시간과 기다린 시간이 겹쳤음을 나타냅니다.",
    "d52d-w22": "before 뒤에 명사 dinner가 오므로 전치사 용법입니다. 문장 앞에 와도 뒤에는 명사구가 옵니다.",
    "d52d-w23": "after 뒤에 school ended라는 절이 와서 학교가 끝난 뒤 집에 갔다는 시간 순서를 나타냅니다.",
    "d52d-w24": "because of 뒤에 the rain이라는 명사구가 와서 떠난 이유를 나타냅니다.",
    "d52d-w25": "because 뒤에 it rained라는 절이 와서 비가 온 이유를 설명합니다.",
    "d52d-w26": "despite 뒤에 the rain이라는 명사구가 와서 비에도 불구하고라는 양보를 나타냅니다.",
    "d52d-w27": "although 뒤에 it was raining이라는 절이 와서 비가 오는 상황과 놀았다는 결과를 연결합니다.",
    "d52d-w28": "because of 뒤에 the heavy rain이라는 명사구가 와서 집에 있었던 이유를 나타냅니다.",
    "d52d-w29": "with 뒤에 목적격 대명사 him이 와서 함께 간 대상을 나타냅니다. 전치사 뒤에는 목적격을 씁니다.",
    "d52d-w30": "after 뒤에 the class ended라는 절이 와서 수업이 끝난 뒤 집에 갔다는 순서를 나타냅니다.",
    "d52e-w1": "when절이 미래의 도착 시점을 나타내도 will arrive가 아니라 현재형 arrive를 씁니다. 미래는 주절 will call이 표시합니다.",
    "d52e-w2": "before가 저녁을 먹은 시점과 손을 씻은 시점의 순서를 연결합니다. before절의 동사는 과거형 ate입니다.",
    "d52e-w3": "until he came은 기다림이 그가 온 시점까지 이어졌다는 한계를 나타냅니다.",
    "d52e-w4": "if절이 미래 조건을 나타내도 현재형 rains를 쓰고, 주절에서 will stay로 결과를 나타냅니다.",
    "d52e-w5": "because I was sick가 집에 있었던 이유를 설명하는 이유절입니다.",
    "d52e-w6": "Although I was tired가 피곤했다는 양보 배경을 제시하고 I studied가 예상 밖의 중심 행동입니다.",
    "d52e-w7": "so that everyone could understand가 천천히 말한 목적을 나타냅니다. could는 과거 시점의 가능을 나타냅니다.",
    "d52e-w8": "so + 형용사 + that 구조로 피곤한 정도가 잠든 결과로 이어집니다. 목적을 나타내는 so that과 다릅니다.",
    "d52e-w9": "such a difficult test에서 such는 명사구의 정도를 강조하고, that절은 많은 학생이 떨어진 결과를 나타냅니다.",
    "d52e-w10": "while I was studying이 음악을 들은 시간과 공부한 시간이 겹쳤음을 나타냅니다.",
    "d52e-w11": "when I arrived home이 전화한 시점을 나타내는 시간절입니다. 두 사건의 과거 시점 관계를 연결합니다.",
    "d52e-w12": "after school ended에서 학교가 끝난 일이 먼저이고, 그 뒤에 I went home이 일어났습니다.",
    "d52e-w13": "when절의 미래 의미에도 현재형 arrive를 쓰고, 주절의 will call이 미래를 표시합니다.",
    "d52e-w14": "if it rains가 미래 조건이고 will stay home이 그 조건에서 예상되는 결과입니다.",
    "d52e-w15": "Since it was late가 집에 간 이유나 배경을 설명하고, we went home이 중심절입니다.",
    "d52e-w16": "As I was tired가 일찍 잠자리에 든 이유를 설명합니다. 여기서 as는 시간보다 이유의 뜻입니다.",
    "d52e-w17": "Even though it was raining heavily가 실제 비가 온 사실을 인정하면서도 밖에서 놀았다는 결과를 강조합니다.",
    "d52e-w18": "so that she could catch the bus가 일찍 출발한 목적을 설명합니다. could catch는 목적절의 과거 시점에 맞춘 표현입니다.",
    "d52e-w19": "so + 부사 quickly + that 구조로 달린 속도가 따라잡지 못한 결과를 만들었다는 뜻입니다. 목적의 so that과 다릅니다.",
    "d52e-w20": "When I arrive home이 미래의 시간절이므로 현재형 arrive를 쓰고, 주절에서 will call을 씁니다.",
    "d52e-w21": "Because I was sick가 아팠다는 이유절로 먼저 오고, I stayed home이 그 결과에 해당하는 중심절입니다.",
    "d52e-w22": "Though it was cold가 추웠다는 양보 배경을 나타내고, we went outside가 예상 밖의 행동입니다.",
    "d52e-w23": "before절의 she leaves는 미래 의미를 가지지만 시간절에서는 현재형을 씁니다. 주절 will call이 미래를 표시합니다.",
    "d52e-w24": "so가 비가 왔다는 상황과 집에 있었다는 결과를 연결합니다.",
    "d52e-w25": "because it was raining이 집에 있었던 이유를 설명합니다. because와 so는 원인·결과의 방향이 다릅니다.",
    "d52e-w26": "but이 피곤했다는 내용과 공부했다는 예상 밖의 내용을 대등하게 대비합니다.",
    "d52e-w27": "so + 부사 slowly + that 구조로 말하는 속도가 모두가 이해한 결과로 이어졌음을 나타냅니다.",
    "d52e-w28": "so that everyone could understand는 모두가 이해할 수 있도록 말한 목적을 나타냅니다. 결과를 말하는 so ... that과 구별합니다.",
    "d52e-w29": "before she left가 그녀가 떠난 시점보다 먼저 기다렸다는 시간 순서를 나타냅니다.",
    "d52e-w30": "until he came은 그가 올 때까지 문을 열린 상태로 유지했다는 지속의 끝점을 나타냅니다.",
    "d52f-w1": "that he is honest 전체가 know의 목적어인 명사절입니다. because나 although처럼 이유·양보를 나타내는 부사절이 아닙니다.",
    "d52f-w2": "that she is right가 think의 목적어로서 생각의 내용을 나타냅니다.",
    "d52f-w3": "that he can do it 전체가 believes의 목적어인 명사절입니다. 절 안에서는 he가 주어, can do가 동사구입니다.",
    "d52f-w4": "that the store was closed가 들은 내용 전체를 나타내는 목적어 명사절입니다.",
    "d52f-w5": "that she was tired가 그녀가 말했다는 내용의 명사절입니다. that 뒤에는 주어와 동사가 있는 완전한 절이 옵니다.",
    "d52f-w6": "That he passed the test 전체가 문장의 주어인 주어 명사절입니다. 주어로 쓰인 that은 생략할 수 없습니다.",
    "d52f-w7": "that we have no time이 The problem의 내용을 설명하는 보어 명사절입니다.",
    "d52f-w8": "think 뒤 목적어 명사절의 that이 생략된 형태입니다. she is ready는 여전히 완전한 절입니다.",
    "d52f-w9": "that he finished the work 전체가 know의 목적어이고, 절 안에서 he가 finished의 주어입니다.",
    "d52f-w10": "that we are ready 전체가 know의 목적어로, 그들이 아는 내용을 나타냅니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_coord_conj4_bank.dart"): [k for k in UPDATES if k.startswith("d52d-")],
    Path("lib/features/english_grammar/data/grammar_practice_adv_clause2_bank.dart"): [k for k in UPDATES if k.startswith("d52e-")],
}


path = FILES.keys().__iter__().__next__()
text = path.read_text(encoding="utf-8")
for item_id in FILES[path]:
    explanation = UPDATES[item_id]
    pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)(?:'(?:[^'\\]|\\.)*'\s*)+(?=,\s*distractors:)"
    text, count = re.subn(pattern, rf"\g<1>'{explanation}'", text, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit(f"could not update {item_id}")
path.write_text(text, encoding="utf-8", newline="\n")

path = Path("lib/features/english_grammar/data/grammar_practice_adv_clause2_bank.dart")
text = path.read_text(encoding="utf-8")
for item_id in FILES[path]:
    explanation = UPDATES[item_id]
    pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)(?:'(?:[^'\\]|\\.)*'\s*)+(?=,\s*distractors:)"
    text, count = re.subn(pattern, rf"\g<1>'{explanation}'", text, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit(f"could not update {item_id}")
text = text.replace(
    "'모두가 이해하도록 나는 천천히 말했다.'",
    "'모두가 이해할 수 있도록 나는 천천히 말했다.'",
).replace(
    "['I', 'spoke', 'slowly', 'so', 'that', 'everyone', 'understood'],\n    'so that everyone could understand는 모두가 이해할 수 있도록 말한 목적을 나타냅니다. 결과를 말하는 so ... that과 구별합니다.'",
    "['I', 'spoke', 'slowly', 'so', 'that', 'everyone', 'could', 'understand'],\n    'so that everyone could understand는 모두가 이해할 수 있도록 말한 목적을 나타냅니다. 결과를 말하는 so ... that과 구별합니다.'",
)
path.write_text(text, encoding="utf-8", newline="\n")

path = Path("lib/features/english_grammar/data/grammar_practice_noun_clause1_bank.dart")
text = path.read_text(encoding="utf-8")
for item_id in [k for k in UPDATES if k.startswith("d52f-")]:
    explanation = UPDATES[item_id]
    pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)(?:'(?:[^'\\]|\\.)*'\s*)+(?=,\s*distractors:)"
    text, count = re.subn(pattern, rf"\g<1>'{explanation}'", text, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit(f"could not update {item_id}")
path.write_text(text, encoding="utf-8", newline="\n")


for path in [
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52D.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52E.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52F.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
