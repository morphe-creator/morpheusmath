import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52u-w11": "Walking to the library가 배경 상황이고, to study for the test는 공부할 목적을 나타냅니다.",
        "d52u-w12": "Enjoying learning English에서 Mina가 즐기는 주체이고, learning English는 enjoying의 목적어인 동명사구입니다.",
        "d52u-w13": "Walking through the park가 배경 상황이고, crossing the street은 boy가 하고 있는 동작을 나타내는 지각동사의 목적격보어입니다.",
        "d52u-w14": "Entering the classroom이 배경 상황이고, saw the teacher make a student clean은 지각동사와 사역동사가 결합된 구조입니다.",
        "d52u-w15": "Walking through the park where we first met가 배경 상황이고, where we first met은 park를 설명합니다.",
        "d52u-w16": "Seeing a boy riding the bike가 상황을 나타냅니다. riding은 boy의 동작이고, that my father bought가 bike를 설명합니다.",
        "d52u-w17": "Hearing that she had passed the test에서 Mina가 듣는 주체이고, that절은 시험에 합격했다는 내용입니다.",
        "d52u-w18": "Having finished the report가 파일을 보낸 일보다 먼저였음을 나타냅니다. that my teacher requested가 file을 설명합니다.",
        "d52u-w19": "The weather가 being fine의 자체 주어인 독립분사구문이고, where my father used to work가 place를 설명합니다. to visit는 결정한 행동입니다.",
        "d52u-w20": "Walking through the park가 배경 상황입니다. flying은 children의 동작을, that my father made for them은 kite를 설명합니다.",
        "d52u-w21": "Walking to school이 배경 상황이고 walking의 의미상 주어는 Mina입니다.",
        "d52u-w22": "Exhausted after the trip이 여행 뒤 Joon의 지친 상태를 나타냅니다. 사람이 느끼는 상태이므로 exhausted를 씁니다.",
        "d52u-w23": "when leaving the room이 방을 나갈 때라는 시간절입니다. leaving의 의미상 주어는 주절의 you입니다.",
        "d52u-w24": "Not having finished the work가 일을 끝내지 못한 선행 상황을 나타냅니다. not이 완료 분사구문 전체를 부정합니다.",
        "d52u-w25": "Having completed the project가 프로젝트를 끝낸 일이 축하보다 먼저였음을 나타냅니다. 두 동작의 주체는 the team입니다.",
        "d52u-w26": "Having been invited to the ceremony는 Joon이 먼저 초대받은 완료·수동 상황을 나타냅니다.",
        "d52u-w27": "The meeting이 being over의 자체 주어인 독립분사구문입니다. 회의가 끝난 상황을 배경으로 everyone left the room이 이어집니다.",
        "d52u-w28": "There being no bus에서 there가 존재 상황의 주어 역할을 하고, 버스가 없다는 이유로 we walked to the station이 이어집니다.",
        "d52u-w29": "with the door locked에서 door가 잠긴 대상이고 locked가 그 상태를 나타냅니다.",
        "d52u-w30": "Having completed the test가 시험을 마친 일이 답을 확인한 일보다 먼저였음을 나타냅니다. 주체는 the students입니다.",
    },
    **{
        "d52v-w1": "as tall as가 두 사람의 키가 같은 정도임을 나타냅니다. as와 as 사이에는 형용사 원급 tall이 옵니다.",
        "d52v-w2": "fast는 runs의 방식을 설명하는 부사 원급입니다. as fast as가 두 사람의 달리는 속도가 같음을 나타냅니다.",
        "d52v-w3": "not as heavy as는 두 가방의 무게가 같지 않으며 이 가방이 덜 무겁다는 뜻입니다.",
        "d52v-w4": "faster than이 내 자전거와 네 자전거의 속도 차이를 나타내고, yours가 비교 대상입니다.",
        "d52v-w5": "difficult는 비교급을 만들 때 more difficult로 쓰며, than that one이 비교 대상을 나타냅니다.",
        "d52v-w6": "less expensive than은 저 가방과 비교해 이 가방의 가격 정도가 낮다는 뜻입니다.",
        "d52v-w7": "the tallest가 최상급이고, in her class가 미나와 비교하는 범위를 나타냅니다.",
        "d52v-w8": "the most interesting이 긴 형용사 interesting의 최상급이고, in the library가 비교 범위입니다.",
        "d52v-w9": "well의 비교급은 better입니다. better than he did last year가 작년과 비교한 실력 차이를 나타냅니다.",
        "d52v-w10": "the best가 good/well의 최상급이고, of the three players가 세 선수라는 비교 범위를 나타냅니다.",
        "d52v-w11": "that I bought yesterday가 book을 설명하고, as interesting as this one이 두 책의 흥미로운 정도가 같음을 나타냅니다.",
        "d52v-w12": "learning English가 enjoys의 목적어이고, more than Joon does가 미나가 준보다 더 좋아한다는 비교를 완성합니다.",
        "d52v-w13": "quieter가 두 방의 조용한 정도를 비교하고, to study가 조용한 장소를 사용하는 목적을 나타냅니다.",
        "d52v-w14": "where I live가 neighborhood를 설명하고, the quietest place in this area가 도서관의 최상급과 비교 범위를 나타냅니다.",
        "d52v-w15": "that our teacher chose가 problem을 설명하고, the most difficult of today's problems가 오늘 문제들 중 최상급임을 나타냅니다.",
        "d52v-w16": "running이 Mina의 동작을 나타내는 목적격보어이고, faster than Joon이 준보다 빠른 정도를 설명합니다.",
        "d52v-w17": "make + Joon + read의 사역 구조 안에 more carefully than Mina가 비교 표현으로 들어갑니다. read는 동사원형입니다.",
        "d52v-w18": "of the three places가 최상급의 비교 범위이고, that we visited가 places를 설명합니다.",
        "d52v-w19": "lighter than my old one이 예전 노트북과의 무게 차이를, the most expensive device in my house가 집 안의 최상급 범위를 나타냅니다.",
        "d52v-w20": "that Mina chose가 book을 설명하고, the most useful of the books I read가 최상급 범위, easier to understand than Joon's가 비교 대상을 나타냅니다.",
        "d52v-w21": "as quiet as가 이 방과 도서관의 조용한 정도가 같음을 나타냅니다.",
        "d52v-w22": "as carefully as가 일하는 방식의 동일한 정도를 나타내고, does는 works의 반복을 대신합니다.",
        "d52v-w23": "more useful than이 이 책이 저 책보다 유용한 정도가 더 크다는 비교를 나타냅니다.",
        "d52v-w24": "bad의 비교급은 worse입니다. worse than the old one이 예전 계획과의 비교를 나타냅니다.",
        "d52v-w25": "more books than Jisu에서 more가 책의 수량을 비교합니다. many의 비교급도 more입니다.",
        "d52v-w26": "the largest가 large의 최상급이고, in the house가 집 안의 비교 범위를 나타냅니다.",
        "d52v-w27": "good의 최상급은 best입니다. the best player on the team이 팀 안에서 가장 뛰어난 선수라는 뜻입니다.",
        "d52v-w28": "the highest가 high의 최상급이고, in the area가 산의 높이를 비교하는 범위입니다.",
        "d52v-w29": "bad의 최상급은 worst입니다. of the week가 그 주의 날들을 비교 범위로 제시합니다.",
        "d52v-w30": "the least expensive가 가게 안에서 가격이 가장 낮은 정도를 나타냅니다. in the store가 비교 범위입니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_participle_summary_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52u-")
    },
    "lib/features/english_grammar/data/grammar_practice_comparison1_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52v-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52U.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52V.docx",
]


def update_bank(relative_path: str, updates: dict[str, str]) -> int:
    path = ROOT / relative_path
    text = path.read_text(encoding="utf-8")
    total = 0
    for item_id, explanation in updates.items():
        pattern = rf"(gCompose\(\s*'{re.escape(item_id)}'.*?\],\s*)'(?:[^'\\]|\\.)*'"
        text, count = re.subn(
            pattern,
            rf"\g<1>'{explanation}'",
            text,
            count=1,
            flags=re.DOTALL,
        )
        if count != 1:
            raise RuntimeError(f"expected one explanation replacement for {item_id}, got {count}")
        total += count
    path.write_text(text, encoding="utf-8", newline="\n")
    return total


def preserve_docx(path: Path) -> None:
    document = Document(path)
    document.save(path)
    print(f"document preserved: {path} ({len(document.paragraphs)} paragraphs)")


def main() -> None:
    total = 0
    for relative_path, updates in TARGETS.items():
        count = update_bank(relative_path, updates)
        total += count
        print(f"updated {count}: {relative_path}")
    for path in DOCS:
        preserve_docx(path)
    print(f"total updated: {total}")


if __name__ == "__main__":
    main()
