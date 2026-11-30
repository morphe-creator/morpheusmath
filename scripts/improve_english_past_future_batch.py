from pathlib import Path


path = Path("lib/features/english_grammar/data/grammar_practice_tense_bank.dart")
text = path.read_text(encoding="utf-8")

replacements = {
    "yesterday → 지난 사건 → opened.": "yesterday가 끝난 과거의 일을 가리키므로 과거형 opened를 씁니다.",
    "last year → 과거 → visited.": "last year는 이미 끝난 시점을 나타내므로 visit의 과거형 visited를 씁니다.",
    "then의 과거 상태 → was.": "then은 그때의 상태를 가리킵니다. 주어 She에 맞는 be동사의 과거형은 was입니다.",
    "when I was young → 과거 구간의 반복 → played.": "when I was young은 과거의 한 시기를 나타내고, 그 시기의 반복 행동이므로 played를 씁니다.",
    "ago → 과거 → left.": "ago는 지금보다 이전의 끝난 시점을 나타냅니다. leave의 과거형은 불규칙형 left입니다.",
    "last week → 과거, meet의 과거형은 met.": "last week는 끝난 과거의 시점입니다. meet의 과거형은 불규칙형 met입니다.",
    "현재의 반복 습관 → walks.": "매일 반복되는 현재의 습관이므로 현재시제 walks를 씁니다. 주어 He가 3인칭 단수입니다.",
    "과거 구간의 반복 → walked.": "어렸을 때라는 과거의 기간 안에서 반복된 일이므로 과거형 walked를 씁니다.",
    "yesterday → 과거. read 철자는 같고 발음은 /red/.": "yesterday가 과거를 나타내므로 read의 과거형을 씁니다. 철자는 같지만 이 문장에서는 /red/로 읽습니다.",
    "they + be동사 과거 → were.": "과거의 상태를 말하고 주어가 They이므로 be동사의 과거형 were를 씁니다.",
    "과거의 한 사건 → opened.": "이미 끝난 한 사건을 말하므로 open의 과거형 opened를 씁니다.",
    "ago → arrived.": "an hour ago는 한 시간 전에 끝난 일을 나타냅니다. 따라서 arrive가 arrived가 됩니다.",
    "yesterday → rained.": "yesterday가 끝난 과거의 시점을 나타내므로 rain의 과거형 rained를 씁니다.",
    "그때의 날씨 상태 → was.": "that night의 과거 날씨 상태를 말합니다. 날씨의 주어 It에는 was를 씁니다.",
    "그때의 인식 상태 → knew.": "then은 과거의 시점을 가리키고, know의 과거형은 불규칙형 knew입니다.",
    "끝난 사건 → walked.": "점심 후에 이미 끝난 행동이므로 walk의 과거형 walked를 씁니다.",
    "last year → visited.": "last year는 끝난 과거의 시점이므로 visited를 씁니다.",
    "현재의 습관 → walk.": "매일 반복되는 현재의 습관을 말합니다. 주어 I에는 동사 원형 walk를 씁니다.",
    "과거 구간 반복 → walked.": "when I was young이 과거의 기간을 정하므로 그 안의 반복 행동도 walked로 나타냅니다.",
    "과거의 한 사건 → walked.": "yesterday에 일어난 끝난 사건이므로 walked를 씁니다.",
    "그때의 상태 → was.": "여행 후의 과거 상태를 말하고 주어 She가 단수이므로 was를 씁니다.",
    "in 2019 → moved.": "in 2019는 이미 지나간 시점을 나타내므로 move의 과거형 moved를 씁니다.",
    "yesterday → saw (see의 과거).": "yesterday가 과거를 나타내고 see의 과거형은 불규칙형 saw입니다.",
    "yesterday → ate (eat의 과거).": "yesterday가 끝난 과거의 일을 가리키며 eat의 과거형은 ate입니다.",
    "last week → met.": "last week는 끝난 과거의 시점이고 meet의 과거형은 met입니다.",
    "ago → left.": "two months ago는 두 달 전에 끝난 일을 나타냅니다. leave의 과거형 left를 씁니다.",
    "I + be 과거 → was.": "과거의 상태를 말하는 I에는 be동사의 과거형 was가 옵니다.",
    "we + be 과거 → were.": "과거의 상태를 말하는 We에는 be동사의 과거형 were가 옵니다.",
    "지금도 성립하는 습관 → walks.": "지금도 반복되는 습관을 말하므로 현재시제를 씁니다. 주어 She가 3인칭 단수라 walks가 됩니다.",
    "과거 시기 안의 습관 → walked.": "when she was little이 과거의 기간을 나타내므로 그때의 반복 습관을 walked로 씁니다.",
    "의지·약속 → will help.": "말하는 순간의 의지나 약속을 나타내므로 will help를 씁니다.",
    "이미 세운 계획 → am going to study.": "이미 세운 계획을 말하므로 am going to study를 씁니다. 단순한 즉석 결정과 구별합니다.",
    "바로 시작되기 직전 → is about to start.": "is about to + 동사원형은 일이 곧 일어나려는 순간을 나타냅니다.",
    "시간표·프로그램 → starts.": "시간표에 정해진 일정은 미래의 일이어도 현재시제 starts로 나타낼 수 있습니다.",
    "지금의 결정 → will answer.": "전화를 받겠다는 결정을 지금 내리는 상황이므로 will answer가 알맞습니다.",
    "이미 세운 계획 → am going to visit.": "this weekend에 할 일을 미리 계획한 상황이므로 am going to visit를 씁니다.",
    "현재의 근거가 있는 예측 → is going to rain.": "눈앞의 먹구름이라는 현재의 근거를 보고 예측하므로 is going to rain을 씁니다.",
    "시간표 자체 → leaves.": "기차 시간표에 정해진 출발은 미래라도 현재시제 leaves로 표현할 수 있습니다.",
    "화자가 이미 세운 계획 → am going to take.": "화자가 미리 세운 계획을 말하므로 am going to take를 씁니다.",
    "공식적으로 정해진 예정 → is to visit.": "is to + 동사원형은 공식적으로 정해진 예정이나 지시를 나타냅니다.",
    "의지·약속 → will call.": "오늘 밤 전화하겠다는 화자의 의지나 약속을 will call로 나타냅니다.",
    "화자의 예측 → will rain.": "I think로 드러난 화자의 판단·예측이므로 will rain을 씁니다.",
    "떠나기 직전 → am about to leave.": "am about to + 동사원형은 떠나기 바로 직전의 상황을 나타냅니다.",
    "공식적인 지시·의무 → are to remain.": "are to + 동사원형은 공식적인 지시나 정해진 의무를 나타낼 수 있습니다.",
    "지금 내린 결정 → will take.": "다음 기차를 타겠다는 결정을 지금 내리는 상황이므로 will take를 씁니다.",
    "우리가 세운 계획 → are going to meet.": "이미 세운 만남의 계획을 are going to meet으로 나타냅니다.",
    "이미 세운 계획 → are going to buy.": "새 집을 사기로 미리 정한 계획이므로 are going to buy를 씁니다.",
    "임박 → is about to leave.": "is about to leave는 출발이 곧 일어날 상황을 나타냅니다.",
    "임박 → are about to start.": "are about to start는 시작이 바로 앞둔 상황을 나타냅니다.",
    "시간표 → leaves.": "비행기의 시간표에 정해진 출발이므로 현재시제 leaves를 씁니다.",
    "정해진 학사 일정 → begins.": "학교의 공식 일정으로 정해진 미래이므로 현재시제 begins를 사용할 수 있습니다.",
    "이미 세운 계획 → is going to buy.": "미리 세운 구매 계획을 is going to buy로 나타냅니다.",
    "미래 의지·계획적 의지 → will get up.": "내일 일찍 일어나겠다는 의지나 결심을 will get up으로 나타냅니다.",
    "의지·약속 → will wait.": "기다리겠다는 화자의 의지나 약속이므로 will wait를 씁니다.",
    "미래 예측·의지 → will study.": "내년의 일을 예측하거나 그렇게 하겠다는 의지를 will study로 나타냅니다.",
    "이미 세운 계획 → am going to see.": "의사를 만나기로 미리 정한 계획이므로 am going to see를 씁니다.",
    "임박 → are about to arrive.": "are about to arrive는 도착이 곧 일어날 상황을 나타냅니다.",
    "공식·정해진 예정 → is to begin.": "is to begin은 시험처럼 공식적으로 정해진 예정에 쓰입니다.",
}

for old, new in replacements.items():
    if old not in text:
        raise SystemExit(f"missing explanation: {old}")
    text = text.replace(old, new)

path.write_text(text, encoding="utf-8", newline="\n")
print(f"updated {len(replacements)} explanation patterns")
