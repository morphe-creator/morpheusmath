from pathlib import Path
import re

from docx import Document


ROOT = Path(__file__).resolve().parents[1]


EXPLANATIONS = {
    "d58b-w1": "Mina is honest가 주어와 보어를 갖춘 완전한 절이므로 that을 씁니다.",
    "d58b-w2": "Mina wants ___에서 목적어 자리가 비어 있으므로 what이 그 빈자리를 포함합니다.",
    "d58b-w3": "What I need는 선행사 없이 내가 필요한 것을 뜻하는 명사절 전체로 주어 역할을 합니다.",
    "d58b-w4": "첫 That은 가방을 가리키는 지시대명사이고, 둘째 that은 I need에서 목적어를 대신하는 관계대명사입니다.",
    "d58b-w5": "I heard는 목적어가 비어 있는 절이므로 What I heard가 내가 들은 것을 뜻합니다.",
    "d58b-w6": "he left가 완전한 절이므로 believe의 내용을 이끄는 that을 씁니다.",
    "d58b-w7": "what you need는 Take의 목적어인 네가 필요한 것을 뜻하는 명사절입니다.",
    "d58b-w8": "asked 뒤의 what she bought는 she bought ___에서 목적어가 비어 있는 간접의문문입니다.",
    "d58b-w9": "what to do는 무엇을 해야 할지를 나타내는 의문사 + to부정사 구조입니다.",
    "d58b-w10": "선행사 the book이 있고 Joon bought의 목적어가 비어 있으므로 목적격 관계대명사 that을 씁니다.",
    "d58b-w11": "What I heard yesterday가 문장 전체의 주어이고, more surprising than I expected가 비교를 나타냅니다.",
    "d58b-w12": "Joon has been studying for three hours는 완전한 절이므로 that이 내용을 연결합니다.",
    "d58b-w13": "Joon has been studying ___에서 목적어 자리를 what이 담당하므로 what을 씁니다.",
    "d58b-w14": "두 that 모두 선행사가 있습니다. 첫 that은 I need의 목적어, 둘째 that은 Mina recommended의 목적어입니다.",
    "d58b-w15": "What I need가 선행사 없는 명사절 주어이고, that Mina recommended가 the book을 설명합니다.",
    "d58b-w16": "that Mina solved the problem은 fact의 내용을 설명하는 완전한 절이고, what I expected는 내가 예상한 것을 뜻합니다.",
    "d58b-w17": "why he left는 이유를 묻는 의문사절이고, that he will not come back은 완전한 내용절입니다.",
    "d58b-w18": "what he said는 그가 말한 것을 뜻하며 said의 목적어 자리를 what이 포함합니다.",
    "d58b-w19": "What I bought가 주어이고, so expensive와 that절이 너무 비싸서 다시 살 수 없었던 결과를 연결합니다.",
    "d58b-w20": "바깥 that절과 안쪽 that절 모두 주어와 동사를 갖춘 완전한 내용절입니다.",
    "d58b-w21": "Mina is busy가 완전한 절이므로 that절을 사용합니다.",
    "d58b-w22": "Mina bought ___에서 목적어 자리가 비어 있으므로 what을 씁니다.",
    "d58b-w23": "선행사 the thing이 있으므로 관계대명사 that으로 I need를 연결합니다.",
    "d58b-w24": "What I need가 필요한 것을 통째로 나타내는 명사절 주어입니다.",
    "d58b-w25": "what you like가 Eat의 목적어인 네가 좋아하는 것을 나타냅니다.",
    "d58b-w26": "asked 뒤의 what Mina wanted는 의문문 어순이 아니라 평서 어순인 간접의문문입니다.",
    "d58b-w27": "all that I need는 내가 필요한 전부를 뜻하며, 선행사 all 뒤에 관계대명사 that을 씁니다.",
    "d58b-w28": "What happened에서 what이 happened의 주어 자리를 맡아 일어난 일을 뜻합니다.",
    "d58b-w29": "what to choose는 무엇을 골라야 할지를 나타내는 의문사 + to부정사 구조입니다.",
    "d58b-w30": "what you think is right는 네가 옳다고 생각하는 것을 뜻하는 명사절입니다.",
    "d59-w1": "decide는 앞으로 할 행동을 나타내는 to부정사와 결합하므로 to start를 씁니다.",
    "d59-w2": "enjoy는 뒤에 동명사를 취하므로 enjoys reading으로 씁니다.",
    "d59-w3": "앞으로 해야 할 행동을 잊지 말라는 뜻이므로 forget to close를 씁니다.",
    "d59-w4": "이미 일어난 경험을 기억한다는 뜻이므로 remember meeting을 씁니다.",
    "d59-w5": "먹는 행동 자체를 중단했으므로 stopped eating이고, to become healthier는 목적입니다.",
    "d59-w6": "커피를 사기 위해 잠시 멈춘 목적을 나타내므로 stopped to buy를 씁니다.",
    "d59-w7": "방법으로 시험해 본다는 뜻의 try 뒤에는 동명사 restarting이 옵니다.",
    "d59-w8": "과거의 의도를 나타내는 mean은 to call과 결합합니다.",
    "d59-w9": "look forward to의 to는 전치사이므로 뒤에 동명사 meeting이 옵니다.",
    "d59-w10": "need V-ing는 방이 청소를 받아야 한다는 수동적 필요를 나타냅니다.",
    "d59-w11": "방법으로 시험해 본 것이므로 tried using을 쓰고, that he recommended가 method를 설명합니다.",
    "d59-w12": "that we met yesterday가 student를 설명하고, decide는 to study와 결합합니다.",
    "d59-w13": "공부를 멈춘 목적이 쉬는 것이므로 stopped to rest를 씁니다.",
    "d59-w14": "기억하려고 노력했다는 뜻이므로 tried to remember를 쓰고, what he had said가 remember의 목적어입니다.",
    "d59-w15": "Accepting the fact가 주어이고, means that 뒤에 계획을 바꾸어야 한다는 내용절이 옵니다.",
    "d59-w16": "avoid 뒤에는 동명사 believing이 오고, without 뒤에도 동명사 checking이 옵니다.",
    "d59-w17": "advise는 목적어를 둔 뒤 to부정사를 연결하는 advise + 목적어 + to V 구조입니다.",
    "d59-w18": "전치사 of 뒤에는 continuing이 오고, decide 뒤에는 to find가 옵니다.",
    "d59-w19": "go on to V는 하던 일을 계속한다기보다 다음 행동으로 넘어간다는 뜻입니다.",
    "d59-w20": "happy 뒤에는 만나는 행동을 나타내는 to meet가 오고, that I had been waiting for가 person을 설명합니다.",
    "d59-w21": "want는 앞으로 하려는 행동을 나타내는 to leave와 결합합니다.",
    "d59-w22": "avoid는 뒤에 동명사를 취하므로 avoided talking을 씁니다.",
    "d59-w23": "이미 미나를 만난 경험을 기억하므로 remember meeting을 씁니다.",
    "d59-w24": "앞으로 전화할 행동을 잊지 말라는 뜻이므로 forget to call을 씁니다.",
    "d59-w25": "말하는 행동 자체를 중단했으므로 stopped talking을 씁니다.",
    "d59-w26": "과거의 습관은 used to + 동사원형으로 나타냅니다.",
    "d59-w27": "be used to에서 to는 전치사이므로 뒤에 동명사 getting이 옵니다.",
    "d59-w28": "전치사 without 뒤에는 동명사 saying이 옵니다.",
    "d59-w29": "advise + 목적어 + to V 구조이므로 advised me to rest를 씁니다.",
    "d59-w30": "cannot help는 뒤에 동명사를 취하므로 cannot help laughing을 씁니다.",
    "d59b-w1": "is가 문장의 중심동사이고, standing by the door가 앞의 man을 현재분사로 설명합니다.",
    "d59b-w2": "who가 관계절을 열고, 그 절 안에 중심동사 is standing이 필요합니다.",
    "d59b-w3": "became가 주절의 중심동사이고, written by Mina가 책을 과거분사로 수식합니다.",
    "d59b-w4": "that Mina wrote가 관계절이며, 그 절의 중심동사 wrote가 필요합니다.",
    "d59b-w5": "want가 중심동사이고, to leave는 앞으로 하려는 행동을 나타내는 to부정사입니다.",
    "d59b-w6": "Reading books가 동명사 주어이고, relaxes가 주어에 맞춰진 중심동사입니다.",
    "d59b-w7": "Having finished his homework가 먼저 끝난 일을 압축하고, Joon went가 주절의 중심동사입니다.",
    "d59b-w8": "saw가 중심동사이고, Mina가 하는 진행 중인 행동을 crossing이 목적격보어로 설명합니다.",
    "d59b-w9": "made가 중심동사이며 사역동사 make 뒤의 목적격보어는 to 없는 동사원형 open입니다.",
    "d59b-w10": "To study English every day가 to부정사 주어이고, is가 주절의 중심동사입니다.",
}


TARGETS = [
    ROOT / "lib/features/english_grammar/data/grammar_practice_that_what_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_to_v_gerund_bank.dart",
    ROOT / "lib/features/english_grammar/data/grammar_practice_verb_vs_verbal_bank.dart",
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


for name in ("E-GR-D-58B.docx", "E-GR-D-59.docx", "E-GR-D-59B.docx"):
    path = ROOT / "docs/english_grammar/applied_manuscripts" / name
    document = Document(str(path))
    print(f"document preserved: {path} ({len(document.paragraphs)} paragraphs)")

print(f"total updated: {updated}")
