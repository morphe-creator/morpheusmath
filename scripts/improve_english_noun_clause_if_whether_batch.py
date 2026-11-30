import re
from pathlib import Path

from docx import Document


UPDATES = {
    "d52f-w11": "that he is here 전체가 know의 목적어인 명사절입니다. 명사 한 단어가 아니라 절 전체가 목적어 역할을 합니다.",
    "d52f-w12": "that the test is difficult가 thinks의 목적어로 생각의 내용을 나타냅니다.",
    "d52f-w13": "that she is honest 전체가 believe의 목적어인 명사절입니다.",
    "d52f-w14": "It은 가주어이고 that he passed the test가 뒤에서 실제 내용을 설명하는 진주어절입니다.",
    "d52f-w15": "that we are late가 The problem의 내용을 설명하는 보어 명사절입니다.",
    "d52f-w16": "That he lied 전체가 문장의 주어인 명사절입니다. 주어 that절의 that은 생략하지 않습니다.",
    "d52f-w17": "think 뒤 목적어절의 that이 생략되었습니다. he is honest는 그대로 완전한 절입니다.",
    "d52f-w18": "that he finished the work 전체가 know의 목적어이고, 절 안에서는 he가 finished의 주어입니다.",
    "d52f-w19": "that we are ready 전체가 believe의 목적어로 믿는 내용을 나타냅니다.",
    "d52f-w20": "that we have no time이 know의 목적어입니다. that절 안의 주어는 we입니다.",
    "d52f-w21": "that I am right가 believes의 목적어이고, 명사절 안의 주어 I와 바깥 주어 She를 구별합니다.",
    "d52f-w22": "It은 가주어이고 that he is honest가 실제 내용인 진주어절입니다.",
    "d52f-w23": "that she was late가 heard의 내용 목적어입니다. 들은 내용 전체가 명사절입니다.",
    "d52f-w24": "that we were ready가 He가 말한 내용을 나타내는 목적어 명사절입니다.",
    "d52f-w25": "that the answer is correct가 think의 목적어로 판단의 내용을 나타냅니다.",
    "d52f-w26": "That she would come 전체가 문장의 주어인 명사절이며, made가 그 주어를 받아 me를 happy하게 했습니다.",
    "d52f-w27": "that he was late가 The fact의 내용을 설명하는 보어 명사절입니다. 동격 that과 역할이 다릅니다.",
    "d52f-w28": "know 뒤 목적어절의 that이 생략되었습니다. she is kind는 명사절 안의 완전한 절입니다.",
    "d52f-w29": "that the test is difficult 전체가 know의 목적어로 시험에 대한 사실을 나타냅니다.",
    "d52f-w30": "That he passed 전체가 문장의 주어이므로 주어 명사절을 여는 that을 생략하지 않습니다.",
    "d52g-w1": "whether he will come 전체가 know의 목적어로 ‘그가 올지’를 나타내는 명사절입니다.",
    "d52g-w2": "목적어 자리의 if는 조건이 아니라 ‘~인지’를 뜻합니다. if he will come 전체가 know의 목적어입니다.",
    "d52g-w3": "조건 부사절 if it rains에서는 미래 의미라도 현재형 rains를 쓰고, 주절의 will stay가 결과를 나타냅니다.",
    "d52g-w4": "명사절 if it will rain은 내일 비가 올지라는 미래 내용을 목적어로 나타내므로 will rain을 씁니다.",
    "d52g-w5": "whether she is ready가 wonder의 내용 목적어인 명사절입니다.",
    "d52g-w6": "tell me 뒤의 if the store is open이 알려 달라는 내용인 명사절입니다. 조건절이 아닙니다.",
    "d52g-w7": "whether he will come or not이 올 가능성과 오지 않을 가능성을 함께 나타내는 명사절입니다.",
    "d52g-w8": "whether to go는 갈지 말지를 뜻하는 명사절이며, whether 뒤에 to부정사가 올 수 있습니다.",
    "d52g-w9": "전치사 about 뒤에는 whether he would come이라는 명사절을 쓸 수 있습니다. 이 위치에서는 whether가 자연스럽습니다.",
    "d52g-w10": "if she calls는 전화하는 조건을 나타내는 부사절이고, 주절 tell me가 조건에 따른 명령입니다.",
    "d52g-w11": "whether she is here가 있는지 여부를 나타내는 know의 목적어 명사절입니다.",
    "d52g-w12": "목적어 자리의 if she is here는 조건이 아니라 ‘그녀가 여기 있는지’를 뜻합니다.",
    "d52g-w13": "if it rains tomorrow가 미래 조건이지만 조건절에서는 현재형 rains를 씁니다.",
    "d52g-w14": "wonder의 목적어로 if he will come을 사용해 그가 올지에 대한 궁금함을 나타냅니다.",
    "d52g-w15": "whether the store is open 전체가 know의 목적어이며 가게가 열려 있는지 여부를 나타냅니다.",
    "d52g-w16": "tell me 뒤의 if she calls가 알려 달라는 내용인 명사절입니다.",
    "d52g-w17": "whether to stay는 머물지 말지를 뜻합니다. if는 일반적으로 to부정사 앞에 쓰지 않습니다.",
    "d52g-w18": "전치사 about 뒤에서 whether she was ready가 질문한 내용을 나타냅니다.",
    "d52g-w19": "if he is ready 전체가 know의 목적어 명사절이며, 조건을 제시하는 부사절이 아닙니다.",
    "d52g-w20": "if she calls는 조건 부사절이고, 미래 결과는 주절 I will tell you에 나타납니다.",
    "d52g-w21": "whether he will come or not이 올지 안 올지의 두 가능성을 모두 포함하는 명사절입니다.",
    "d52g-w22": "whether it will rain이 비가 올지 여부를 나타내는 know의 목적어입니다.",
    "d52g-w23": "if he comes는 미래 조건이므로 현재형 comes를 쓰고, 주절 will start가 결과를 나타냅니다.",
    "d52g-w24": "목적어 명사절 if the store is open은 가게가 열려 있는지를 뜻합니다.",
    "d52g-w25": "about 뒤에 whether she would come이 와서 그녀가 올지에 대해 이야기한 내용을 나타냅니다.",
    "d52g-w26": "whether she will come or not이 올지 안 올지의 여부를 나타내는 목적어 명사절입니다.",
    "d52g-w27": "tell me 뒤의 whether he is ready가 말해 달라는 내용을 나타내는 명사절입니다.",
    "d52g-w28": "if she will come tomorrow는 내일 그녀가 올지 여부를 나타내는 목적어 명사절입니다.",
    "d52g-w29": "if he is late는 조건 부사절이므로 현재형 is를 쓰고, 주절 will wait가 결과입니다.",
    "d52g-w30": "whether to wait는 기다릴지 말지를 뜻하는 명사절입니다. if to wait는 쓰지 않습니다.",
}


FILES = {
    Path("lib/features/english_grammar/data/grammar_practice_noun_clause1_bank.dart"): [k for k in UPDATES if k.startswith("d52f-")],
    Path("lib/features/english_grammar/data/grammar_practice_noun_clause2_bank.dart"): [k for k in UPDATES if k.startswith("d52g-")],
}


for path, ids in FILES.items():
    text = path.read_text(encoding="utf-8")
    for item_id in ids:
        explanation = UPDATES[item_id]
        pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)(?:'(?:[^'\\]|\\.)*'\s*)+(?=,\s*distractors:)"
        text, count = re.subn(pattern, rf"\g<1>'{explanation}'", text, count=1, flags=re.DOTALL)
        if count != 1:
            raise SystemExit(f"could not update {item_id}")
    path.write_text(text, encoding="utf-8", newline="\n")


for path in [
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52F.docx"),
    Path("docs/english_grammar/applied_manuscripts/E-GR-D-52G.docx"),
]:
    document = Document(path)
    document.save(path)
    print(f"{path.name}: document preserved")

print(f"updated {len(UPDATES)} sentence explanations")
