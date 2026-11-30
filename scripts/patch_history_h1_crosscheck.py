import re
from pathlib import Path

from docx import Document


BASE = Path("docs/history/levels/고등한국사")


def paragraphs(document):
    for paragraph in document.paragraphs:
        yield paragraph
    for table in document.tables:
        for row in table.rows:
            for cell in row.cells:
                for paragraph in cell.paragraphs:
                    yield paragraph


def patch_file(pattern, replacements, exact_replacements=(), regex_replacements=()):
    path = next(BASE.glob(pattern))
    document = Document(path)
    changed = 0
    for paragraph in paragraphs(document):
        text = paragraph.text
        new_text = text
        for old, new in exact_replacements:
            if new_text == old:
                new_text = new
        for pattern, replacement in regex_replacements:
            new_text = re.sub(pattern, replacement, new_text)
        for old, new in replacements:
            new_text = new_text.replace(old, new)
        if new_text != text:
            paragraph.text = new_text
            changed += 1
    document.save(path)
    print(f"{path.name}: {changed} paragraphs changed")


patch_file(
    "HST1-113-02_*.docx",
    [("4년 항전 뒤", "3년여 항전 뒤")],
)
patch_file(
    "HST1-151-02_*.docx",
    [],
    [],
    [(r"^(.*)6조와 의정부\(순서가 반대\)(.*)$", r"\g<1>6조와 의정부\g<2>")],
)
patch_file(
    "HST1-152-02_*.docx",
    [],
    [],
    [(r"^(\s*(?:[①②③④1-4]\s*)?)소수 서원\s*$", r"\g<1>옥산 서원")],
)
patch_file(
    "HST1-153-03_*.docx",
    [
        (
            "양전과 호적을 정비하고 대동법을 확대해 전후 국가 재정을 회복하려 했습니다.",
            "『동의보감』은 허준이 광해군 때 편찬한 의학서로, 여러 의학 지식과 질병의 치료법을 체계적으로 정리한 책입니다.",
        )
    ],
)
patch_file(
    "HST1-243-03_*.docx",
    [
        (
            "강연과 월보의 공개 단체에 안창호의 이름을 올리지 않습니다.",
            "신민회는 안창호·양기탁 등이 1907년에 조직한 비밀 결사로, 국권 회복과 민족의 실력 양성을 위해 활동했습니다.",
        )
    ],
)
patch_file(
    "HST1-443-01_*.docx",
    [
        ("신군부를 이전 군부와 구별하는 이유로 알맞은 것은?", "12·12 사태를 통해 군권을 장악한 세력을 가리키는 말은?"),
        ("이순신의 수군이기 때문이다", "이순신이 이끈 조선의 수군"),
        ("12·12 신군부 세력", "전두환·노태우 중심의 신군부"),
        ("독립 협회의 간부이기 때문이다", "독립 협회의 간부들"),
        ("임시 정부의 요인이기 때문이다", "대한민국 임시 정부의 요인들"),
        ("박정희 시대의 군부와 이름을 나누어 부르는 까닭입니다.", "12·12 사태 뒤 전두환·노태우 등을 중심으로 군권을 장악한 세력을 신군부라고 부릅니다."),
    ],
)
patch_file(
    "HST1-443-02_*.docx",
    [
        ("5·18 기록물의 가치로 알맞은 것은?", "2011년 유네스코 세계기록유산에 등재된 자료로 알맞은 것은?"),
        ("5·18 기록 유산", "5·18 민주화 운동 기록물"),
        ("사진과 문서와 영상이 세계의 유산이 된 까닭입니다.", "5·18 민주화 운동 기록물은 사진·문서·영상 등을 통해 민주주의의 진전과 인권 회복 과정을 보여 주어 세계기록유산으로 등재되었습니다."),
        ("5·18이 아시아 민주화에 끼친 영향으로 알맞은 것은?", "5·18 민주화 운동이 다른 나라의 민주화 운동에 미친 의미로 알맞은 것은?"),
        ("아시아 민주화 영향", "아시아 민주화 운동에 참고와 자극이 되었다"),
        ("진압으로 끝나지 않은 운동이 이웃 나라의 봄에도 가닿습니다.", "5·18 민주화 운동은 진상 규명과 민주주의 회복을 향한 시민의 경험을 남겨 아시아 여러 지역의 민주화 운동에 참고와 자극이 되었습니다."),
    ],
)
patch_file(
    "HST1-443-03_*.docx",
    [
        ("중임 제한은 폐지되었지만 대통령은 국민 직선이 아닌 선거인단 간선으로 선출되었습니다.", "1980년 헌법에서는 대통령을 국민이 직접 뽑지 않고 선거인단이 선출했으며, 임기는 7년이고 중임할 수 없었습니다."),
    ],
)
patch_file(
    "HST1-471-02_*.docx",
    [
        ("서로의 체제를 인정하고 불가침에 합의한, 정부 간 최초 공식 합의입니다.", "남북 기본 합의서는 남북한 당국이 서로의 체제를 존중하고 불가침과 교류·협력의 원칙에 합의한 문서입니다."),
    ],
)
