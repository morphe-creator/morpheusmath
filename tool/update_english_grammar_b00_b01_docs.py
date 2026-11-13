from pathlib import Path

from docx import Document


ROOT = Path(__file__).resolve().parents[1]


def replace_cell_text(cell, text):
    cell.text = text


def update_b00(path):
    document = Document(path)
    explanations = [
        '정답: Birds fly in the sky.\n\nBirds fly가 문장의 핵심입니다. in the sky는 새들이 어디서 나는지 덧붙이는 장소 정보입니다.',
        '정답: Cats sleep.\n\nCats가 주어이고 sleep이 동사입니다. 주어와 동사만으로 뜻이 완성되는 문장입니다.',
        '정답: Cats sleep on the sofa.\n\n핵심은 Cats sleep입니다. on the sofa는 고양이들이 어디서 자는지 설명하는 장소 정보입니다.',
        '정답: Students study in the classroom.\n\nStudents가 여러 학생을 가리키므로 study를 씁니다. in the classroom은 장소 정보입니다.',
        '정답: My friend talks with me.\n\nMy friend talks가 핵심입니다. with me는 누구와 이야기하는지 보여 주는 추가 정보입니다.',
        '정답: Birds fly in the park.\n\nBirds fly가 핵심이고 in the park는 새들이 어디서 나는지 설명합니다.',
        '정답: Children play in the park.\n\nChildren이 여러 아이를 가리키므로 play를 씁니다. in the park는 놀이가 일어나는 장소입니다.',
        '정답: The door opens.\n\nThe door가 주어이고 opens가 동사입니다. 사물이 주어여도 스스로 일어나는 일을 나타낼 수 있습니다.',
        '정답: Dogs bark in the yard.\n\nDogs bark가 핵심입니다. in the yard는 개들이 어디서 짖는지 덧붙이는 장소 정보입니다.',
        '정답: We talk in the evening.\n\nWe talk가 핵심이고 in the evening은 언제 이야기하는지 보여 주는 시간 정보입니다.',
    ]
    for table, text in zip(document.tables[20:30], explanations):
        replace_cell_text(table.cell(0, 1), text)
    document.save(path)


def update_b01(path):
    document = Document(path)
    explanations = [
        '정답: Dogs\n\nDogs가 문장에서 누구의 이야기인지 보여 주는 주어입니다. run은 그 주어가 하는 일을 나타내는 동사입니다.',
        '정답: cries\n\nThe baby가 주어이고 cries가 동사입니다. 먼저 주어가 하는 일이나 상태를 찾습니다.',
        '정답: My friend talked\n\n주어가 my friend이고 동사가 talked입니다. 두 단어 이상이어도 주어는 하나의 덩어리로 읽습니다.',
        '정답: Time\n\nTime이 주어이고 flies가 동사입니다. 문장의 앞에 있는 말이 항상 주어인 것은 아니므로, 무엇의 이야기인지 확인합니다.',
        '정답: smile\n\nMy friends가 주어이고 smile이 동사입니다. friends가 여러 명이므로 동사에 -s를 붙이지 않습니다.',
        '정답: Cats sleep\n\nCats sleep이 문장의 핵심입니다. on the sofa는 고양이들이 어디서 자는지 덧붙이는 장소 정보입니다.',
        '정답: Cats sleep\n\n주어 Cats와 동사 sleep을 함께 표시해야 핵심 관계가 드러납니다. 장소 정보 on the sofa는 핵심에 포함되지 않습니다.',
        '정답: Birds\n\nBirds가 주어이고 fly가 동사입니다. 여러 새를 가리키는 Birds와 동사 원형 fly가 맞습니다.',
        '정답: Students study\n\nStudents study가 핵심입니다. in the library는 학생들이 어디서 공부하는지 설명하는 장소 정보입니다.',
        '정답: 학생들이 공부한다\n\n핵심만 남기면 The students study가 됩니다. in the library는 장소를 덧붙이는 추가 정보입니다.',
    ]
    for table, text in zip(document.tables[15:25], explanations):
        replace_cell_text(table.cell(0, 1), text)
    document.save(path)


if __name__ == '__main__':
    update_b00(ROOT / 'docs/english_grammar/applied_manuscripts/E-GR-B-00.docx')
    update_b01(ROOT / 'docs/english_grammar/applied_manuscripts/E-GR-B-01.docx')
