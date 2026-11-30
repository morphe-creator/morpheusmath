from pathlib import Path
import re

from docx import Document


ROOT = Path(__file__).resolve().parents[1]


EXPLANATIONS = {
    "d56-w20": "Had I known은 If I had known을 도치한 가정이고, would never have assumed가 과거의 반대 결과입니다. that every student was responsible가 assumed의 내용을 나타냅니다.",
    "d56-w21": "장소 On the hill을 먼저 제시하고 stood 뒤에 실제 주어 a small house를 둔 장소 도치입니다.",
    "d56-w22": "앞 문장의 과거 부정 did not agree를 받아 Neither did I라고 하며, did가 주어 I 앞으로 옵니다.",
    "d56-w23": "Rarely가 거의 ~않는다는 부정 의미로 문두에 와서, 일반동사 complain을 대신하는 does가 주어 Mina 앞으로 도치됩니다.",
    "d56-w24": "Not until midnight가 문두에 오면 주절에서 did Joon return처럼 과거 조동사 did가 도치됩니다.",
    "d56-w25": "Mina가 3인칭 단수이므로 강조 조동사는 does이고, 뒤의 본동사는 원형 like입니다.",
    "d56-w26": "과거 사실을 강조하는 did 뒤에는 본동사의 원형 finish가 옵니다.",
    "d56-w27": "the red bag이 사물인 강조 대상이므로 It was ... that 강조구문을 씁니다.",
    "d56-w28": "yesterday라는 시간을 강조하고, 강조구문에서는 It was ... that 형태를 사용합니다.",
    "d56-w29": "not necessarily wrong은 반드시 틀렸다고 단정하지 않는 부분부정 표현입니다.",
    "d56-w30": "hardly는 거의 ~않다는 뜻으로 일반동사 know 앞에 놓입니다.",
    "d57-w1": "for two hours가 현재까지 이어진 기간을 나타내고, 공부하는 과정에 초점을 두므로 have been studying을 씁니다.",
    "d57-w2": "since this morning이 시작점부터 현재까지 이어진 비를 나타내므로 has been raining을 씁니다.",
    "d57-w3": "lately와 현재까지 이어지는 수면 상태가 함께 제시되어 has not been sleeping을 씁니다.",
    "d57-w4": "Joon이 도착한 과거 기준점까지 기다림이 한 시간 동안 이어졌으므로 had been waiting을 씁니다.",
    "d57-w5": "과거의 피곤함이 나타난 시점까지 달리기가 계속된 과정이 원인이므로 had been running을 씁니다.",
    "d57-w6": "다음 달이라는 미래 기준점까지 5년 동안 거주하는 과정이 이어지므로 will have been living을 씁니다.",
    "d57-w7": "정오라는 미래 기준점까지 네 시간 동안 일하는 과정이 이어지므로 will have been working을 씁니다.",
    "d57-w8": "know는 상태동사이므로 진행형이 아니라 현재완료 have known을 사용합니다.",
    "d57-w9": "지금까지 다섯 페이지를 완성한 결과량에 초점을 두므로 현재완료 have written을 씁니다.",
    "d57-w10": "두 시간 동안 글을 쓰는 과정이 현재까지 이어지므로 have been writing을 씁니다.",
    "d57-w11": "who is sitting by the window가 student를 설명하고, 오늘 아침부터 이어진 공부 과정은 has been studying으로 나타냅니다.",
    "d57-w12": "Mina가 피곤한 이유가 과거까지 보고서를 계속 작성한 과정이므로 had been working을 씁니다. that절은 report를 설명합니다.",
    "d57-w13": "내년까지 10년째 살아가는 과정이므로 will have been living을 쓰고, where he found his first job이 city를 설명합니다.",
    "d57-w14": "내가 도착한 과거 기준점까지 비가 두 시간 동안 계속 내렸으므로 had already been raining을 씁니다.",
    "d57-w15": "세 시간째 공부하는 과정은 has been studying으로, 아직 끝내지 못한 결과는 has not finished로 나누어 나타냅니다.",
    "d57-w16": "that they are repairing이 machine을 설명하고, 지난주부터 이어진 문제 발생 과정은 has been causing으로 나타냅니다.",
    "d57-w17": "Joon이 도착한 과거 시점까지 기다림이 계속되었으므로 had been waiting을 쓰며, more tired than before가 비교를 나타냅니다.",
    "d57-w18": "that he has been writing for years가 book을 수식하며 오랫동안 이어진 집필 과정을 나타냅니다.",
    "d57-w19": "밤새 공부한 과정이 먼저 끝난 뒤의 장면이므로 after절에서 had been studying을 씁니다.",
    "d57-w20": "밤새 계속 일한 과거 과정을 반대로 가정하고 결과는 현재의 피곤함이므로 had not been working과 would not be를 함께 씁니다.",
    "d57-w21": "lately가 최근부터 현재까지 이어진 일을 나타내므로 has been working을 씁니다.",
    "d57-w22": "since noon이 기다림의 시작점을 나타내고 현재까지 이어지므로 have been waiting을 씁니다.",
    "d57-w23": "How long이 현재까지 이어진 학습 기간을 묻기 때문에 have you been learning을 씁니다.",
    "d57-w24": "all morning이 아침부터 현재까지 이어진 읽기 과정을 나타내므로 have been reading을 씁니다.",
    "d57-w25": "for ten years가 기간을 나타내고 거주 과정이 현재까지 이어져 have been living을 씁니다.",
    "d57-w26": "own은 소유라는 상태동사이므로 진행형이 아닌 현재완료 has owned를 씁니다.",
    "d57-w27": "belong to는 소속 상태를 나타내는 표현이므로 진행형이 아닌 has belonged to를 씁니다.",
    "d57-w28": "버스가 온 과거 기준점까지 한 시간 동안 기다림이 이어졌으므로 had been waiting을 씁니다.",
    "d57-w29": "내년이라는 미래 기준점까지 20년 동안 가르치는 과정이 이어지므로 will have been teaching을 씁니다.",
    "d57-w30": "has been to Japan twice는 일본에 간 경험 횟수를 나타내는 현재완료이며, 진행형이 아닙니다.",
    "d58-w1": "that이 단독으로 주어 자리를 차지하므로 지시대명사입니다.",
    "d58-w2": "that이 뒤의 명사 book을 직접 꾸미므로 지시한정사입니다.",
    "d58-w3": "that절 전체가 know의 목적어인 완전한 명사절입니다.",
    "d58-w4": "Joon recommended ___에서 목적어 자리가 비어 있으므로 that은 목적격 관계대명사입니다.",
    "d58-w5": "Mina left는 자체로 완전하고 fact의 내용을 설명하므로 동격의 that절입니다.",
    "d58-w6": "it은 가주어이고, 뒤의 that Joon needs help가 실제 주어인 내용절입니다.",
    "d58-w7": "Mina를 강조하는 It was ... that 강조구문이며, that 뒤의 절은 문장 성분이 완전합니다.",
    "d58-w8": "so that everyone could understand는 천천히 말한 목적을 나타내는 부사절입니다.",
    "d58-w9": "so tired가 원인인 정도이고, that he could not walk가 그 결과를 나타냅니다.",
    "d58-w10": "too tired to walk는 너무 피곤해서 걸을 수 없다는 정도와 결과를 to부정사로 압축합니다.",
    "d58-w11": "that I bought yesterday가 book을 설명하고, much harder than I expected가 비교 결과를 나타냅니다.",
    "d58-w12": "Joon has been studying for three hours가 fact의 내용을 설명하는 완전한 동격의 that절입니다.",
    "d58-w13": "첫 that은 I heard에서 목적어 역할을 하는 관계대명사이고, 뒤의 that절은 news의 내용입니다.",
    "d58-w14": "it은 가주어이고, that Joon can solve the problem이 실제 내용인 명사절입니다.",
    "d58-w15": "Mina를 강조하는 구문이며, the fastest는 문제를 푼 방식을 나타내는 최상급 표현입니다.",
    "d58-w16": "why Joon is so tired는 know의 목적어인 의문사절이고, that he had studied all night는 fact의 내용입니다.",
    "d58-w17": "so fast가 원인인 정도이고 that절이 결과이며, what he said는 said의 목적어 자리를 포함하는 명사절입니다.",
    "d58-w18": "If I were you가 가정이고, that he is right는 thinks의 목적어인 명사절입니다.",
    "d58-w19": "앞 that은 movie를 설명하는 관계대명사이고, 뒤 that절은 so interesting의 결과를 나타냅니다.",
    "d58-w20": "that절이 believe의 목적어이고, 그 안의 will have been living은 미래 기준점까지 이어질 거주 과정입니다.",
    "d58-w21": "that이 want의 목적어로 단독 사용되므로 지시대명사입니다.",
    "d58-w22": "___ called me에서 주어 자리가 비어 있으므로 that은 주격 관계대명사입니다.",
    "d58-w23": "that Joon is right 전체가 think의 목적어인 명사절입니다.",
    "d58-w24": "to exercise regularly를 뒤로 보내고 it을 앞에 둔 가주어 it + to부정사 구조입니다.",
    "d58-w25": "that you exercise regularly가 실제 내용인 완전한 절이므로 가주어 it 구조를 사용합니다.",
    "d58-w26": "why는 미나가 떠난 이유를 묻는 의문사이며, why Mina left는 know의 목적어절입니다.",
    "d58-w27": "Mina wants ___에서 목적어 자리가 비어 있으므로 what이 그 빈자리를 포함합니다.",
    "d58-w28": "so tired가 원인인 정도이고, that he fell asleep가 그 결과를 나타냅니다.",
    "d58-w29": "so that I could catch the bus는 일찍 나온 목적을 완전한 절로 나타냅니다.",
    "d58-w30": "to catch the bus는 앞의 행동 목적을 to부정사로 압축한 표현입니다.",
}


TARGETS = [
    ROOT / "lib/features/english_grammar/data/grammar_practice_inv_emph_neg_summary_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_perf_prog_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_that_roles_bank.dart",
]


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


updated = 0
for path in TARGETS:
    source = path.read_text(encoding="utf-8")
    for item_id, explanation in EXPLANATIONS.items():
        if re.search(rf"gCompose\(\s*'{re.escape(item_id)}'", source):
            source = replace_explanation(source, item_id, explanation)
            updated += 1
    path.write_text(source, encoding="utf-8")
    print(f"updated source: {path.name}")


for name in ("E-GR-D-56.docx", "E-GR-D-57.docx", "E-GR-D-58.docx"):
    path = ROOT / "docs/english_grammar/applied_manuscripts" / name
    document = Document(str(path))
    print(f"document preserved: {path} ({len(document.paragraphs)} paragraphs)")

print(f"total updated: {updated - 1} target sentences + 1 carryover correction")
