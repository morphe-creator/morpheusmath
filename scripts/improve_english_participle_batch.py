import re
from pathlib import Path

from docx import Document


ROOT = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath")

UPDATES = {
    **{
        "d52r-w1": "Walking home이 집으로 걸어가던 상황을 나타내고, walking의 의미상 주어는 주절의 I입니다.",
        "d52r-w2": "Knowing the answer가 이유나 배경을 나타내며, knowing과 raised의 주체는 모두 she입니다.",
        "d52r-w3": "Listening to music이 청소와 동시에 일어난 상황을 나타내고, listening의 주체는 주절의 he입니다.",
        "d52r-w4": "Feeling tired가 피곤한 상태를 이유로 덧붙입니다. feeling과 went의 주어는 모두 I입니다.",
        "d52r-w5": "Seeing the dog가 개를 본 뒤의 상황을 나타내며, seeing의 주체는 Mina입니다.",
        "d52r-w6": "while walking home이 집으로 걸어가는 동안이라는 시간 관계를 분명히 합니다. 생략된 주어는 주절의 I입니다.",
        "d52r-w7": "when leaving the room이 방을 나갈 때라는 시간절입니다. leaving의 의미상 주어는 주절의 you입니다.",
        "d52r-w8": "Swimming across the river가 소년이 강을 건너는 상황을 덧붙이고, swimming의 주체는 the boy입니다.",
        "d52r-w9": "Seeing the dark clouds가 우산을 챙긴 계기를 나타내며, seeing의 주체는 I입니다.",
        "d52r-w10": "Walking to school이 배경 상황이고, saw a boy running에서 running은 boy가 하고 있는 동작을 나타내는 목적격보어입니다.",
        "d52r-w11": "Walking to the library가 배경 상황이고, to study for the test는 도서관에 가는 목적을 나타냅니다.",
        "d52r-w12": "Enjoying learning English에서 enjoying의 주체는 she이고, learning English는 enjoy의 목적어인 동명사구입니다.",
        "d52r-w13": "Listening to music이 동시 상황을 덧붙이고, and가 continued studying과 finally finished his homework를 연결합니다.",
        "d52r-w14": "Entering the classroom이 배경 상황이고, saw the teacher make a student clean은 지각동사 뒤에 사역 구조가 이어진 형태입니다. make 뒤에는 목적어와 동사원형이 옵니다.",
        "d52r-w15": "Passing the place where we first met가 배경 상황입니다. where we first met은 place를 설명하는 장소 관계절입니다.",
        "d52r-w16": "Walking through the park가 배경 상황이고, riding은 boy의 동작을 나타내는 지각동사의 목적격보어입니다. that my father bought me가 bike를 설명합니다.",
        "d52r-w17": "Hearing that she passed the test에서 hearing의 주체는 she이고, that절은 들은 내용을 나타냅니다.",
        "d52r-w18": "Cleaning the room이 배경 상황이고, where I studied가 room을 설명합니다. placed on the desk는 photo가 놓인 상태를 나타내는 과거분사구입니다.",
        "d52r-w19": "Remembering the day가 기억하는 상황을 덧붙이고, when my friend made me wait가 day를 설명합니다. made me wait는 사역동사 구조입니다.",
        "d52r-w20": "Walking through the park where we first met가 배경 상황입니다. flying은 children의 동작을, that my father made for them은 kite를 설명합니다.",
        "d52r-w21": "Walking to school이 배경 상황이고 walking의 의미상 주어는 주절의 I입니다.",
        "d52r-w22": "Feeling hungry가 배고픈 상태를 이유로 나타내며, feeling과 made의 주어는 모두 I입니다.",
        "d52r-w23": "while walking through the park가 공원을 걷는 동안이라는 동시 시간 관계를 나타냅니다. walking의 주어는 I입니다.",
        "d52r-w24": "Seeing the smoke가 소방서에 전화한 계기를 나타내고, seeing의 주체는 Mina입니다.",
        "d52r-w25": "Running to catch the bus가 버스를 잡으려 달리던 상황을 나타냅니다. to catch the bus는 달리는 목적이고 running의 주체는 Jisoo입니다.",
        "d52r-w26": "Reading by the window가 언니가 책을 읽는 동시 상황을 나타내며, reading의 주체는 my sister입니다.",
        "d52r-w27": "Opening the window가 창문을 여는 동작을 먼저 제시하고, opening의 주체는 I입니다.",
        "d52r-w28": "after finishing her homework가 숙제를 끝낸 뒤라는 선후 관계를 분명히 합니다. finishing의 주체는 she입니다.",
        "d52r-w29": "Cleaning the room이 노래를 부르는 동안의 배경 상황이고, cleaning의 주체는 I입니다.",
        "d52r-w30": "Seeing it rain에서 it은 비가 오는 상황을 가리키고, seeing의 주체는 we입니다.",
    },
    **{
        "d52s-w1": "Seeing the smoke에서 Mina가 smoke를 본 주체이므로 현재분사 seeing을 씁니다.",
        "d52s-w2": "Joon은 질문 때문에 놀란 사람이므로 Surprised라는 과거분사를 씁니다. by the question이 원인을 나타냅니다.",
        "d52s-w3": "Tired after the long trip이 we의 지친 상태를 나타냅니다. 사람이 느끼는 상태이므로 tired를 씁니다.",
        "d52s-w4": "Not knowing the answer가 답을 몰랐다는 부정 상황을 나타냅니다. not은 knowing 앞에 둡니다.",
        "d52s-w5": "Having finished the report가 보고서를 끝낸 일이 보낸 일보다 먼저임을 나타냅니다. 완료 분사구문 뒤의 주어는 she입니다.",
        "d52s-w6": "Having seen the movie before가 영화를 본 일이 결말을 알고 있던 상황보다 먼저임을 나타냅니다.",
        "d52s-w7": "Having been chosen as the captain은 Mina가 먼저 선택받았다는 완료·수동 의미를 나타냅니다.",
        "d52s-w8": "Not having finished the work가 일을 끝내지 못한 선행 상황을 나타냅니다. not이 완료 분사구문 전체를 부정합니다.",
        "d52s-w9": "Having been warned about the storm은 우리가 폭풍 경고를 먼저 받은 수동 상황을 나타냅니다.",
        "d52s-w10": "Having been invited to the ceremony는 Joon이 먼저 초대받았다는 완료·수동 의미를 나타냅니다.",
        "d52s-w11": "Surprised by the message에서 I가 메시지 때문에 놀란 사람이므로 과거분사 surprised를 씁니다.",
        "d52s-w12": "Knowing that I needed more practice에서 knowing의 주체는 I이고, that절은 알고 있던 내용을 나타냅니다.",
        "d52s-w13": "Not enjoying studying alone에서 not이 enjoying을 부정하고, studying alone은 enjoy의 목적어인 동명사구입니다.",
        "d52s-w14": "Having visited the library가 도서관을 방문한 일이 먼저였음을 나타내고, where my sister studies가 library를 설명합니다.",
        "d52s-w15": "Encouraged by the teacher에서 I가 용기를 얻은 사람이므로 과거분사 encouraged를 씁니다. who helped me가 teacher를 설명합니다.",
        "d52s-w16": "Having made us practice the dialogue가 선생님이 먼저 연습을 시킨 상황을 나타냅니다. make 뒤에는 목적어 us와 동사원형 practice가 옵니다.",
        "d52s-w17": "Surprised by what I saw에서 I가 본 것에 놀란 사람이므로 surprised를 씁니다. building a model은 children의 동작을 나타내는 목적격보어입니다.",
        "d52s-w18": "Having heard my name called가 이름이 불린 것을 들은 일이 먼저였음을 나타냅니다. my name은 called의 대상입니다.",
        "d52s-w19": "Having been selected to lead the team은 Mina가 먼저 뽑힌 수동 상황을 나타내고, to lead the team은 선발된 역할을 설명합니다.",
        "d52s-w20": "Having finished the project가 프로젝트를 끝낸 일이 먼저였음을 나타냅니다. that our teacher asked us to complete가 project를 설명하고, presenting their work는 teams의 동작을 나타냅니다.",
    },
}

TARGETS = {
    "lib/features/english_grammar/data/grammar_practice_participle_clause1_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52r-")
    },
    "lib/features/english_grammar/data/grammar_practice_participle_clause2_bank.dart": {
        key: value for key, value in UPDATES.items() if key.startswith("d52s-")
    },
}

DOCS = [
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52R.docx",
    ROOT / "docs/english_grammar/applied_manuscripts/E-GR-D-52S.docx",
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
