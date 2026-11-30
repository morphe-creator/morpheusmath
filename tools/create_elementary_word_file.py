from pathlib import Path
from docx import Document
from docx.shared import Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn

out = Path(r"C:\Users\janghwi\StudioProjects\morpheusmath\docs\초등국어_문법학습소_1-4학년군_개념정리_개념문제A.docx")
doc = Document()
style = doc.styles["Normal"]
style.font.name = "Malgun Gothic"
style._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
style.font.size = Pt(10)

def para(text="", size=10, bold=False, color=None, align=None):
    p = doc.add_paragraph()
    if align is not None:
        p.alignment = align
    r = p.add_run(text)
    r.font.name = "Malgun Gothic"
    r._element.rPr.rFonts.set(qn("w:eastAsia"), "Malgun Gothic")
    r.font.size = Pt(size)
    r.bold = bold
    if color:
        from docx.shared import RGBColor
        r.font.color.rgb = RGBColor.from_string(color)
    return p

para("초등 국어 문법학습소 1~4학년군", 20, True, "1F4E79", WD_ALIGN_PARAGRAPH.CENTER)
para("개념 설명 · 개념문제 A · 정답 해설", 11, False, "666666", WD_ALIGN_PARAGRAPH.CENTER)
para("기준: 교육부 고시 제2022-33호 [별책 5] 국어과 교육과정 · NCIC 대조용", 9, False, "666666", WD_ALIGN_PARAGRAPH.CENTER)

bands = [
("초등 1~2학년군", [
("글자와 소리", "글자와 소리가 어떻게 이어지는지 알아봐", "자음과 모음을 구별하고 글자와 소리의 관계를 익혀.", [
("다음 중 자음과 모음이 함께 이루어진 글자는 무엇일까요?", ["ㄱ", "ㅏ", "가", "ㅎ"], 2, "‘가’는 자음 ㄱ과 모음 ㅏ가 모여서 이루어진 글자야.")
]),
("낱말과 문장", "낱말이 모여 문장이 되는 모습을 살펴봐", "낱말과 문장을 구별하고 짧은 문장을 완성해.", [
("다음 중 낱말이 모여 생각을 나타내는 문장은 무엇일까요?", ["달리다", "푸른", "나는 책을 읽어요.", "책"], 2, "‘나는 책을 읽어요.’는 여러 낱말이 모여 하나의 생각을 나타내는 문장이야.")
]),
("문장 부호", "문장의 끝을 알려 주는 표시를 알아봐", "마침표·물음표·느낌표의 쓰임을 구별해.", [
("다음 문장의 맨 끝 빈칸(㉠)에 들어갈 문장 부호는 무엇일까요?\n오늘 학교에 가니 ㉠", [".", ",", "?", "!"], 2, "누군가에게 물어보는 문장이니까 문장 맨 끝에 물음표(?)를 써.")
]),
("상황에 맞는 말", "누구에게 어떻게 말하면 좋을지 생각해 봐", "상황과 상대에 맞는 인사말·높임말·예절 표현을 골라.", [
("선생님께 연필을 빌릴 때 가장 알맞은 말은 무엇일까요?", ["연필 줘.", "연필 빌려도 돼요?", "연필 내놔.", "연필 있냐?"], 1, "선생님께 부탁할 때는 공손하게 ‘빌려도 돼요?’라고 말하면 좋아.")
]),
]),
("초등 3~4학년군", [
("맞춤법과 띄어쓰기 기초", "소리와 글자가 다를 때 바르게 적어 봐", "기본 맞춤법과 낱말 사이 띄어쓰기를 실제 문장에 적용해.", [
("다음 문장에서 낱말 사이를 띄어 쓴 것은 무엇일까요?", ["나는학교에간다.", "나는 학교에 간다.", "나는 학교에간다.", "나는학교에 간다."], 1, "‘나는’, ‘학교에’, ‘간다’는 각각의 낱말이니까 낱말 사이를 띄어 써.")
]),
("낱말의 종류와 역할", "낱말이 문장에서 어떤 일을 하는지 찾아봐", "사람·사물·동작·상태를 나타내는 낱말의 역할을 구별해.", [
("다음 문장에서 움직임을 나타내는 낱말은 무엇일까요?\n민지가 공을 던졌어요.", ["민지", "공", "던졌어요", "그림"], 2, "‘던졌어요’는 무엇을 했는지 알려 주는 움직임의 낱말이야.")
]),
("문장의 중심", "누가 무엇을 하는지 문장에서 찾아봐", "문장의 중심 내용과 주어·서술어의 기본 관계를 파악해.", [
("다음 문장에서 행동을 나타내는 낱말은 무엇일까요?\n수아가 그림을 그려요.", ["수아가", "그림을", "그려요", "예뻐요"], 2, "‘그려요’는 수아가 무엇을 하는지 알려 주는 행동의 낱말이야.")
]),
("낱말의 뜻과 쓰임", "같은 말도 문장에 따라 뜻이 달라질 수 있어", "비슷한 말·반대말·문맥에 맞는 낱말을 구별해.", [
("다음 문장에서 ‘밝다’와 뜻이 반대인 낱말은 무엇일까요?\n방 안이 밝다.", ["환하다", "어둡다", "맑다", "빛나다"], 1, "‘밝다’와 반대되는 뜻을 가진 낱말은 ‘어둡다’야.")
]),
]),
]
for bidx, (band, topics) in enumerate(bands):
    para(band, 16, True, "1F4E79")
    para("개념을 읽고 중간중간 개념문제 A를 풀어 봐.", 10, False, "555555")
    for idx, (title, subtitle, goal, qs) in enumerate(topics, 1):
        para(f"{idx}. {title}", 13, True, "2F5597")
        para(subtitle, 10, False, "555555")
        para(f"배울 내용: {goal}", 10)
        if title == "낱말과 문장":
            para("오늘 배울 것", 11, True, "333333")
            para("오늘은 낱말과 문장이 어떻게 다른지 알아볼 거야.", 10)
            para("낱말이란 무엇일까?", 11, True, "333333")
            para("낱말은 뜻을 가지고 있는 말의 한 덩어리야. ‘책’, ‘학교’, ‘달리다’처럼 혼자서도 뜻을 나타낼 수 있어.", 10)
            para("예시: 책 · 학교 · 달리다", 10)
            para("문장이란 무엇일까?", 11, True, "333333")
            para("문장은 여러 낱말이 모여 하나의 생각을 나타내는 말이야. 문장을 읽으면 누가 무엇을 하는지, 어떤 일이 일어났는지 알 수 있어.", 10)
            para("예시: 나는 책을 읽어요. · 강아지가 달려요.", 10)
            para("헷갈리기 쉬운 점", 11, True, "C55A11")
            para("낱말 하나를 문장이라고 생각하지 않도록 해. 문장은 여러 낱말이 모여 하나의 생각을 나타내는지 확인해.", 10)
        for qidx, (question, choices, answer, explanation) in enumerate(qs, 1):
            para(f"개념문제 A-{qidx}", 11, True, "C55A11")
            para(question, 10)
            for i, choice in enumerate(choices, 1):
                para(f"{i}. {choice}", 10)
            para(f"정답: {answer + 1}번", 10, True)
            para(f"해설: {explanation}", 10)
        doc.add_paragraph()
    if bidx == 0:
        doc.add_page_break()
para("검토 메모", 13, True, "1F4E79")
para("이 문서는 현재 작성된 초등 1~4학년군 1차 콘텐츠를 정리한 초안입니다. 교육과정의 정확한 성취기준 코드와 교과서별 단원 연결은 후속 검증 단계에서 추가합니다.", 10)
out.parent.mkdir(parents=True, exist_ok=True)
doc.save(out)
print(out)
