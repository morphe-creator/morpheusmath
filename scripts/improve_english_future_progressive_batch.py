import re
from pathlib import Path


path = Path("lib/features/english_grammar/data/grammar_practice_tense_bank.dart")
text = path.read_text(encoding="utf-8")

updates = {
    'b10-c21': '학교의 공식 일정으로 정해진 미래이므로 현재시제 begins를 사용할 수 있습니다. 개인의 계획과 구별합니다.',
    'b10-c22': '새 차를 사기로 미리 정한 계획이므로 is going to buy를 씁니다.',
    'b10-c23': '내일 일찍 일어나겠다는 의지나 결심을 will get up으로 나타냅니다.',
    'b10-c24': '기다리겠다는 화자의 의지나 약속이므로 will wait를 씁니다.',
    'b10-c25': '내년의 일을 예측하거나 그렇게 하겠다는 의지를 will study로 나타냅니다.',
    'b10-c26': '의사를 만나기로 미리 정한 계획이므로 am going to see를 씁니다.',
    'b10-c27': 'are about to arrive는 도착이 곧 일어날 상황을 나타냅니다.',
    'b10-c28': 'is to begin은 시험처럼 공식적으로 정해진 예정에 쓰입니다.',
    'b10-c29': '버스 시간표에 정해진 도착이므로 현재시제 arrives를 씁니다.',
    'b10-c30': '이번 주말에 공부하기로 미리 정한 계획이므로 am going to study를 씁니다.',
    'b10b-c1': 'at ten은 미래의 특정 시점을 가리킵니다. 그때 이미 자는 중인 장면이므로 will be sleeping을 씁니다.',
    'b10b-c2': '여덟 시라는 특정 미래 시점에 요리하는 중인 장면을 나타내므로 will be cooking을 씁니다.',
    'b10b-c3': '열 시에 할 한 번의 행동을 말하므로 단순미래 will call을 씁니다. 진행 중인 장면을 강조하지 않습니다.',
    'b10b-c4': '내일 이 시각에 비행이 진행 중인 장면을 나타내므로 will be flying을 씁니다.',
    'b10b-c5': 'When절의 도착 시점을 기준으로 그때 이미 식사 중인 장면이므로 주절에 will be eating을 씁니다. When절에는 현재형 arrive를 씁니다.',
    'b10b-c6': '아홉 시에 일을 시작하는 한 번의 행동이므로 will start를 씁니다.',
    'b10b-c7': '아홉 시라는 미래 시점에 이미 일하는 중인 장면이므로 will be working을 씁니다.',
    'b10b-c8': '다음 주 이 시각에 부산에 머무는 과정이 진행 중이므로 will be staying을 씁니다.',
    'b10b-c9': 'know는 상태를 나타내는 동사라 진행형보다 미래의 상태를 나타내는 will know가 자연스럽습니다.',
    'b10b-c10': '오후 세 시에 버스가 다리를 건너는 과정의 중간을 보여 주므로 will be crossing을 씁니다.',
    'b10b-c11': '열 시라는 특정 미래 시점에 일하는 중인 장면이므로 will be working을 씁니다.',
    'b10b-c12': '여섯 시에 저녁을 먹는 중인 장면을 나타내므로 will be eating을 씁니다.',
    'b10b-c13': '여섯 시에 식사를 시작하는 한 번의 행동이므로 will start를 씁니다.',
    'b10b-c14': '아홉 시에 공부가 진행 중인 장면이므로 will be studying을 씁니다.',
    'b10b-c15': '내일 이 시각에 여행 중인 장면을 보여 주므로 will be traveling을 씁니다.',
    'b10b-c16': '아홉 시에 할 전화라는 한 번의 행동이므로 will call을 씁니다.',
    'b10b-c17': '미래의 특정 시점에 기다리는 중인 상태를 나타내므로 will be waiting을 씁니다.',
    'b10b-c18': '미래 시점에 운전이 진행 중인 장면이므로 will be driving을 씁니다.',
    'b10b-c19': 'Tom이 미래 시점에 공부하는 중인 장면이므로 will be studying을 씁니다.',
    'b10b-c20': '8시 5분에 버스가 다리를 건너는 과정의 중간이므로 will be crossing을 씁니다.',
    'b10b-c21': 'want는 상태를 나타내는 동사이므로 진행형이 아닌 미래의 상태 will want를 씁니다.',
    'b10b-c22': '열 시에 공부가 진행 중인 장면이므로 will be studying을 씁니다.',
    'b10b-c23': '일곱 시에 운동하는 중인 장면을 나타내므로 will be exercising을 씁니다.',
    'b10b-c24': '내일 아침에 떠나는 한 번의 행동이므로 will leave를 씁니다.',
    'b10b-c25': 'When절의 시점에 이미 읽는 중인 장면이므로 주절에 will be reading을 씁니다. When절에는 현재형 come을 씁니다.',
    'b10b-c26': '여덟 시에 TV를 보는 중인 장면이므로 will be watching을 씁니다.',
    'b10b-c27': 'know는 상태동사이므로 진행형이 아닌 미래의 상태 will know를 씁니다.',
    'b10b-c28': '다음 주 이 시각에 부산에 머무는 중인 장면이므로 will be staying을 씁니다.',
    'b10b-c29': '여덟 시에 Tom과 대화하는 중인 장면이므로 will be talking을 씁니다.',
    'b10b-c30': '아홉 시에 일을 시작하는 한 번의 행동이므로 will start를 씁니다.',
    'b11-c1': 'every day가 반복 습관을 나타내므로 단순현재를 씁니다. She에 맞춰 drink가 drinks가 됩니다.',
    'b11-c2': 'now가 지금 진행 중인 장면을 나타내므로 is drinking을 씁니다.',
    'b11-c3': 'yesterday가 끝난 과거의 시점을 나타내므로 drink의 과거형 drank를 씁니다.',
    'b11-c4': '내일의 행동에 대한 의지나 약속을 will help로 나타냅니다.',
    'b11-c5': '내일 이 시각에 공부가 진행 중인 장면이므로 will be studying을 씁니다.',
    'b11-c6': 'usually는 반복 습관을 나타내므로 현재시제 get up을 씁니다.',
    'b11-c7': 'an hour ago는 끝난 과거의 시점이고 leave의 과거형은 불규칙형 left입니다.',
    'b11-c8': '기차 시간표에 정해진 출발은 미래라도 현재시제 leaves로 표현할 수 있습니다.',
    'b11-c9': 'now가 지금 비가 내리는 장면을 나타내므로 is raining을 씁니다.',
    'b11-c10': 'When절의 시점에 이미 저녁을 먹는 중인 장면이므로 주절에 will be eating을 씁니다. When절에는 현재형 arrive를 씁니다.',
}

for item_id, explanation in updates.items():
    pattern = rf"(gCompose\('{re.escape(item_id)}'.*?\], )'[^']*'(, distractors.*)"
    text, count = re.subn(pattern, rf"\g<1>'{explanation}'\g<2>", text, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit(f"could not update {item_id}: {count}")

path.write_text(text, encoding="utf-8", newline="\n")
print(f"updated {len(updates)} sentence explanations")
