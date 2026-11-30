from pathlib import Path
import re

from docx import Document


ROOT = Path(__file__).resolve().parents[1]


EXPLANATIONS = {
    **{
        "d53c-w1": "if it rains tomorrow가 실제 가능한 미래 조건이고, will stay가 그 결과입니다.",
        "d53c-w2": "knew는 현재 답을 모르는 현실과 거리를 둔 가정이고, would tell이 결과입니다.",
        "d53c-w3": "had left와 would have caught가 이미 지나간 과거의 조건과 결과를 나타냅니다.",
        "d53c-w4": "had gone이 과거의 조건이고, would not be tired now가 현재 상태의 결과인 혼합 가정법입니다.",
        "d53c-w5": "wish I knew는 현재 답을 모르는 현실과 다른 바람을 나타냅니다.",
        "d53c-w6": "wish I had studied는 이미 지나간 공부에 대한 과거의 아쉬움입니다.",
        "d53c-w7": "as if he knew everything은 실제로 모든 것을 아는 것은 아닐 수 있다는 현실과의 거리를 나타냅니다.",
        "d53c-w8": "without your help가 과거의 숨은 조건이고, could not have finished가 그 결과입니다.",
        "d53c-w9": "otherwise 뒤에는 택시를 타지 않았더라면이라는 조건이 숨어 있고, would have been late가 결과입니다.",
        "d53c-w10": "Had I known은 If I had known을 도치한 형태이며, 의문문이 아닙니다.",
    },
    **{
        "d54b-w21": "Seldom이 거의 ~않는다는 부정 의미로 문두에 와서, 일반동사 complain을 대신해 does가 Mina 앞으로 옵니다.",
        "d54b-w22": "At no time이 문장 전체를 부정하므로 과거 조동사 did가 주어 Joon 앞으로 옵니다.",
        "d54b-w23": "Under no circumstances가 문두에 오면 조동사 should가 주어 you 앞으로 도치됩니다.",
        "d54b-w24": "Nowhere가 장소를 전면적으로 부정하며 문두에 와서 조동사 could가 주어 I 앞으로 옵니다.",
        "d54b-w25": "Only by practicing every day가 조건을 제한하므로, 주절에서 can이 주어 you 앞으로 도치됩니다.",
        "d54b-w26": "Only when절 안은 평서 어순이고, 그 뒤의 주절에서 did I realize로 도치합니다.",
        "d54b-w27": "Only if절 안은 평서 어순이고, 주절에서 will이 주어 you 앞으로 도치됩니다.",
        "d54b-w28": "Not until midnight가 문두에 와서, 주절에서 과거 조동사 did가 주어 Joon 앞으로 옵니다.",
        "d54b-w29": "Not only가 문두에 와서 첫 절을 can Joon swim으로 도치하고, but he can also dive가 이어집니다.",
        "d54b-w30": "Seldom이 문두에 오고 이미 현재완료 has가 있으므로, has가 주어 Mina 앞으로 도치됩니다.",
    },
    **{
        "d55-w1": "강조를 위해 do를 넣으며, 조동사 do 뒤의 본동사는 원형 understand입니다.",
        "d55-w2": "Mina가 3인칭 단수이므로 강조 조동사는 does이고, 뒤의 본동사는 원형 like입니다.",
        "d55-w3": "과거 사실을 강조하는 did 뒤에는 본동사의 원형 finish가 옵니다.",
        "d55-w4": "It was Mina who opened the door에서 Mina가 강조 대상인 사람이라 관계사 who를 씁니다.",
        "d55-w5": "the red bag이 사물인 강조 대상이므로 It was ... that 강조구문을 씁니다.",
        "d55-w6": "yesterday라는 시간을 강조하고, 강조구문에서는 It was ... that 형태를 사용합니다.",
        "d55-w7": "Not every student는 모든 학생이 동의한 것은 아니라는 부분부정이며, 아무도 없다는 뜻은 아닙니다.",
        "d55-w8": "Not all students는 학생 전원이 온 것은 아니라는 부분부정입니다.",
        "d55-w9": "not always는 항상 그런 것은 아니라는 부분부정이고, never처럼 한 번도 없다는 뜻은 아닙니다.",
        "d55-w10": "Neither answer는 두 답 모두 맞지 않는다는 전체부정이며, 보통 단수 명사와 함께 씁니다.",
        "d55-w11": "do가 remember를 강조하고, where we first met가 the place를 설명합니다.",
        "d55-w12": "Mina는 사람인 강조 대상이라 who를 쓰고, that I bought가 the book을 설명합니다.",
        "d55-w13": "after the meeting이 시간의 강조 대상이고, why Mina had left가 understood의 목적어인 명사절입니다.",
        "d55-w14": "Not every student는 부분부정이고, who joined the club이 student를 설명합니다.",
        "d55-w15": "Not all the books는 책 전부가 그렇지는 않다는 부분부정이고, that I bought가 books를 설명합니다.",
        "d55-w16": "강조 did 뒤에는 원형 try가 오고, that the teacher gave her가 the problem을 설명합니다.",
        "d55-w17": "in the library라는 장소를 강조하므로 It was ... that 구문을 쓰고, saw 뒤에 Mina reading이 옵니다.",
        "d55-w18": "Not both of the plans는 두 계획 모두 실용적인 것은 아니라는 부분부정입니다.",
        "d55-w19": "not necessarily better는 더 나을 가능성을 남기면서 반드시 그렇지는 않다고 제한하는 표현입니다.",
        "d55-w20": "Had I known은 과거완료 가정의 도치이고, that not every student was responsible가 realized의 내용을 나타냅니다.",
        "d55-w21": "현재 사실을 강조하는 do 뒤에는 본동사의 원형 remember가 옵니다.",
        "d55-w22": "과거 사실을 강조하는 did 뒤에는 원형 try가 오고, to help us가 try의 목적을 나타냅니다.",
        "d55-w23": "Joon이 사람인 강조 대상이므로 It was Joon who called me first라고 합니다.",
        "d55-w24": "in the library라는 장소를 강조하므로 that을 사용한 강조구문을 만듭니다.",
        "d55-w25": "not necessarily wrong은 반드시 틀렸다고 단정하지 않는 부분부정 표현입니다.",
        "d55-w26": "No student는 어떤 학생도 없었다는 전체부정이고, 뒤에는 단수 명사 student가 옵니다.",
        "d55-w27": "None of the students는 특정 학생 집합에서 한 명도 없었다는 전체부정입니다.",
        "d55-w28": "never는 한 번도 ~않다는 전체부정이며, be동사 is 뒤에 놓입니다.",
        "d55-w29": "hardly는 거의 ~않다는 뜻으로 일반동사 know 앞에 놓입니다.",
        "d55-w30": "little은 셀 수 없는 명사 time과 함께 거의 없다는 뜻을 나타냅니다.",
    },
    **{
        "d56-w1": "Here가 장소를 먼저 제시하고, comes 뒤에 실제 주어 the bus가 옵니다.",
        "d56-w2": "대명사 주어 she는 동사 앞에 두어 Here she comes라고 하며, 명사 주어 도치와 구별합니다.",
        "d56-w3": "앞 문장의 현재 일반동사 likes를 받아 So does Joon이라고 하며, does가 likes를 대신합니다.",
        "d56-w4": "부정어 Never가 문두에 오면 현재완료 조동사 have가 주어 I 앞으로 도치됩니다.",
        "d56-w5": "Only then이 문두에 오면 주절에서 did I understand처럼 부분도치가 일어납니다.",
        "d56-w6": "현재 사실을 강조하는 do 뒤에는 본동사의 원형 understand가 옵니다.",
        "d56-w7": "Mina가 사람인 강조 대상이므로 who를 사용한 It was ... who 강조구문을 씁니다.",
        "d56-w8": "Not every student는 모든 학생이 동의한 것은 아니라는 부분부정입니다.",
        "d56-w9": "Neither answer는 두 답 모두 맞지 않는다는 전체부정입니다.",
        "d56-w10": "Few students는 학생 수가 아주 적다는 뜻으로, many처럼 많다는 의미가 아닙니다.",
        "d56-w11": "Never가 문두에 와서 have I read로 도치하고, as interesting as와 that you recommended가 book을 설명합니다.",
        "d56-w12": "Only after절 안은 평서 어순이고, 주절에서 did Mina understand로 도치합니다. that she had made가 mistake를 설명합니다.",
        "d56-w13": "Joon이 사람인 강조 대상이라 who를 쓰고, that I bought가 the book을 설명합니다.",
        "d56-w14": "do가 remember를 강조하고, where we first met가 the place를 설명합니다.",
        "d56-w15": "Not every student는 부분부정이고, who joined the club이 student를 설명합니다.",
        "d56-w16": "No sooner와 than이 짝을 이루며, that we were waiting for가 the bus를 설명합니다.",
        "d56-w17": "in the library라는 장소를 강조하므로 It was ... that 구문을 쓰고, saw 뒤에 Mina reading이 옵니다.",
        "d56-w18": "Only after절 뒤의 주절에서 did Joon realize로 도치하고, that the problem was easier가 realize의 내용을 나타냅니다.",
        "d56-w19": "not necessarily better는 결과가 반드시 더 좋은 것은 아니라고 제한하는 부분부정 표현입니다.",
        "d56-w20": "Scarcely와 when이 짝을 이루며, Scarcely had Joon begun처럼 첫 절에서 도치합니다. standing by the window가 student를 설명합니다.",
    },
}


TARGETS = [
    ROOT / "lib/features/english_grammar/data/grammar_practice_conditional_summary_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_inversion2_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_emphasis_neg_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_inv_emph_neg_summary_bank.dart",
]


def replace_explanation(source: str, item_id: str, explanation: str) -> str:
    pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
    updated, count = re.subn(pattern, lambda match: match.group(1) + repr(explanation), source, count=1, flags=re.S)
    if count != 1:
        raise ValueError(f"could not update {item_id}")
    return updated


updated = 0
for path in TARGETS:
    source = path.read_text(encoding="utf-8")
    for item_id, explanation in EXPLANATIONS.items():
        if re.search(rf"gCompose\(\s*'{re.escape(item_id)}'", source):
            source = replace_explanation(source, item_id, explanation)
            updated += 1
    path.write_text(source, encoding="utf-8")
    print(f"updated source: {path.name}")


for name in ("E-GR-D-53C.docx", "E-GR-D-54B.docx", "E-GR-D-55.docx", "E-GR-D-56.docx"):
    path = ROOT / "docs/english_grammar/applied_manuscripts" / name
    document = Document(str(path))
    print(f"document preserved: {path} ({len(document.paragraphs)} paragraphs)")

print(f"total updated: {updated}")
