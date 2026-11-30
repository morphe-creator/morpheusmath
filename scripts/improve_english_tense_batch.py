from pathlib import Path


PATH = Path("lib/features/english_grammar/data/grammar_practice_tense_bank.dart")
text = PATH.read_text(encoding="utf-8")

replacements = {
    "습관: every evening + 현재형 drinks.": "every evening은 반복되는 습관을 나타냅니다. 주어 She가 3인칭 단수이므로 drink에 -s를 붙여 drinks라고 씁니다.",
    "일반 사실·진리: goes.": "지구의 공전처럼 일반적으로 성립하는 사실에는 현재시제를 씁니다. The Earth가 3인칭 단수이므로 go가 goes로 바뀝니다.",
    "현재의 사실·상태: live.": "지금도 이어지는 거주 상태를 말하므로 현재시제 live를 씁니다. 주어 I에는 동사 원형이 옵니다.",
    "습관: often + walks.": "often은 반복되는 습관을 알려 줍니다. 주어 He가 3인칭 단수이므로 walk가 walks가 됩니다.",
    "습관: every day + practices.": "every day는 매일 반복되는 습관을 나타냅니다. She에 맞춰 practice에 -s를 붙여 practices라고 씁니다.",
    "일반 사실·진리: freezes.": "물의 어는점처럼 일반적으로 성립하는 사실은 현재시제로 말합니다. Water가 단수 주어이므로 freeze가 freezes가 됩니다.",
    "정해진 일정: leaves.": "내일의 일이지만 시간표에 정해진 출발이므로 현재시제 leaves를 쓸 수 있습니다. The train이 단수 주어라 leave에 -s가 붙습니다.",
    "습관: usually + get up.": "usually는 반복되는 습관을 나타냅니다. 주어 We가 복수이므로 get up을 그대로 씁니다.",
    "일반 사실·진리: rises.": "태양이 동쪽에서 뜨는 것은 일반적인 사실이므로 현재시제를 씁니다. The sun이 단수 주어라 rise가 rises가 됩니다.",
    "정해진 일정: starts.": "수업 시간처럼 정해진 일정은 미래의 일이어도 현재시제로 나타낼 수 있습니다. Class가 단수 주어라 starts가 알맞습니다.",
    "현재의 소유 상태: has.": "가지고 있다는 현재의 소유 상태를 말합니다. 주어 He에 맞는 have의 형태는 has입니다.",
    "현재의 태도·상태: likes.": "좋아한다는 태도·상태는 보통 단순 현재로 말합니다. She가 3인칭 단수이므로 like가 likes가 됩니다.",
    "습관·반복: walks.": "평소의 반복 습관을 말하므로 현재시제 walks를 씁니다. He가 3인칭 단수라 walk에 -s가 붙습니다.",
    "습관: every morning + eat.": "every morning은 반복되는 습관을 나타냅니다. 주어 I에는 동사 원형 eat을 씁니다.",
    "습관: sometimes + watch.": "sometimes는 가끔 반복되는 일을 나타냅니다. 주어 They가 복수이므로 watch를 그대로 씁니다.",
    "습관: always + sleeps.": "always는 반복되는 습관을 나타냅니다. 주어 She가 3인칭 단수이므로 sleep이 sleeps가 됩니다.",
    "습관: on Mondays + swim.": "on Mondays는 매주 반복되는 습관을 나타냅니다. 주어 We가 복수라 swim을 그대로 씁니다.",
    "일반 사실: fly.": "새의 비행처럼 일반적으로 성립하는 사실은 현재시제로 말합니다. Birds가 복수 주어이므로 fly를 씁니다.",
    "일반 사실: floats.": "얼음이 물에 뜨는 것은 일반적인 사실이므로 현재시제를 씁니다. Ice가 단수 주어라 float이 floats가 됩니다.",
    "정해진 학사 일정: begins.": "다음 주의 일이지만 학교 일정으로 정해져 있으므로 현재시제 begins를 쓸 수 있습니다.",
    "정해진 일정: arrives.": "버스 시간표에 정해진 도착을 말하므로 현재시제 arrives를 씁니다. The bus가 단수 주어입니다.",
    "정해진 일정: lands.": "비행 일정처럼 정해진 시간표의 일은 현재시제로 표현할 수 있습니다. The plane이 단수 주어라 lands가 됩니다.",
    "습관: often + reads.": "often은 반복되는 습관을 나타냅니다. He가 3인칭 단수이므로 read가 reads가 됩니다.",
    "습관: every week + studies.": "every week는 반복되는 습관을 나타냅니다. study는 자음+y로 끝나므로 She에 맞춰 studies로 바뀝니다.",
}

replacements.update(
    {
        "지금 장면 → am reading.": "now가 지금 진행 중인 장면을 나타내므로 현재진행형 am reading을 씁니다. 주어 I에는 am이 옵니다.",
        "now + 진행 → is cooking.": "now는 지금 진행 중인 일을 나타냅니다. 주어 She에 맞는 be동사 is와 cooking을 결합합니다.",
        "지금 진행 중 → are waiting.": "현재 진행 중인 장면이므로 are waiting을 씁니다. 주어 They에는 are가 알맞습니다.",
        "every day → 습관 단순현재 eat.": "every day는 반복 습관의 신호이므로 현재진행형이 아니라 단순 현재 eat을 씁니다.",
        "now → is running (runs/ran 아님).": "now가 지금 진행 중인 일을 나타내므로 is running을 씁니다. Tom은 3인칭 단수라 is가 필요합니다.",
        "거주 사실 → live (am living 아님).": "서울에 산다는 현재의 안정된 거주 상태를 말하므로 기본적으로 live를 씁니다. 지금 잠시 머무는 상황이 아니라는 점에 주의합니다.",
        "this week 일시적 기간 → are staying.": "this week는 일시적인 기간을 나타내므로 현재진행형 are staying을 씁니다. 주어 We에는 are가 옵니다.",
        "usually → 습관 walks (is walking 아님).": "usually는 평소의 습관을 나타내므로 현재진행형이 아닌 현재시제 walks를 씁니다.",
        "now → is sleeping.": "now가 지금 진행 중인 일을 나타냅니다. The baby가 단수 주어이므로 is sleeping을 씁니다.",
        "상태동사 like → 단순현재 (am liking 아님).": "like는 감정·태도를 나타내는 상태동사라 보통 현재진행형으로 쓰지 않습니다. 따라서 단순 현재 like가 알맞습니다.",
        "now → is working.": "now가 현재 진행 중인 일을 알려 줍니다. 주어 She에 맞춰 is working을 씁니다.",
        "직업·사실 → works.": "은행에서 일한다는 직업·현재의 사실을 말하므로 현재시제 works를 씁니다. 현재 진행 중이라는 뜻이 아닙니다.",
        "this week → am staying.": "이번 주라는 한정된 기간에 머무는 임시 상황이므로 현재진행형 am staying을 씁니다.",
        "every summer → 습관 stay.": "every summer는 매년 반복되는 습관을 나타내므로 현재시제 stay를 씁니다.",
        "these days → is studying.": "these days는 요즘 한동안 이어지는 임시 상황을 나타내므로 is studying이 알맞습니다.",
        "지금 장면 → are waiting.": "지금 버스를 기다리는 중이므로 현재진행형 are waiting을 씁니다. 주어 They에는 are가 옵니다.",
        "상태동사 know → 단순현재.": "know는 인식 상태를 나타내는 상태동사이므로 보통 현재진행형이 아닌 단순 현재를 씁니다.",
        "상태동사 want → 단순현재.": "want는 원하는 상태를 나타내는 상태동사이므로 단순 현재 want를 씁니다.",
        "소유 상태 have → has.": "자전거를 가지고 있다는 소유 상태를 나타냅니다. 주어 He에 맞는 have의 형태는 has입니다.",
        "now → is raining.": "now가 지금 내리는 장면을 나타내므로 현재진행형 is raining을 씁니다. 날씨의 주어는 it입니다.",
    }
)

for old, new in replacements.items():
    if old not in text:
        raise SystemExit(f"missing explanation: {old}")
    text = text.replace(old, new)

text = text.replace("'나는 이번 주 이 호텔에 머물고 있다.'", "'나는 이번 주에 이 호텔에 머물고 있다.'")
PATH.write_text(text, encoding="utf-8", newline="\n")
print(f"updated {len(replacements)} explanation patterns in {PATH}")
