# 국어 문법학습소 Word

과학·역사와 같이 **앱 내부 원고**를 여기 둡니다. 인쇄·수정은 이 폴더를 기준으로 합니다.

개정 zip을 풀어 둔 곳은 `applied_manuscripts/` 입니다. 바탕 화면 `KG-*.zip` 원본이며, 앱 반영 전 원고입니다. 다시 풀 때:

```
node tool/copy_korean_grammar_manuscripts.js
```

| 폴더 | zip | 내용정리 |
|------|-----|----------|
| `applied_manuscripts/KG-PH/` | 1단원 | PH-01~06 음운·음절·자음·모음·변동 |
| `applied_manuscripts/KG-WD/` | 2단원 | WD-01~08 형태소~품사 |
| `applied_manuscripts/KG-ST/` | 3단원 | ST-01~05 문장 성분·짜임·표현 |
| `applied_manuscripts/KG-DC/` | 4단원 | DC-01~03 담화 |
| `applied_manuscripts/KG-OR/` | 5단원 | OR-01~04 맞춤법·표준·로마자 |
| `applied_manuscripts/KG-HS/` | 6단원 | HS-01~04 국어사 |

앱이 읽는 본문은 `lib/features/korean_grammar/data/` 의 Dart입니다.
개정 반영의 원본은 `applied_manuscripts/` 입니다.

- DualPane: 왼쪽 요점 · 오른쪽 풀어 읽기·용어정리
- 구앱 Word는 바탕화면 `모페스쿨_보관/사용안함_Word원고/korean_grammar/levels_구앱/` 으로 옮김 (앱이 읽지 않음)

지금 앱에 반영된 별: 내용정리 DualPane PH·WD·ST·DC·OR·HS 전 단원, 단원 끝 총괄평가 1·2세트(심화).
연습 선지·정답은 `applied_manuscripts/` Word에서 복원했다. 앱 단원 화면 「워드 받기」로 같은 원고를 저장한다.

```
node docs/korean_grammar/_restore_practice_from_word.js
```

## 다시 만들기

```
node docs/korean_grammar/_build_ph01_docx.js
node docs/korean_grammar/_build_ph_change_docx.js
node docs/korean_grammar/_build_wd02_docx.js
node docs/korean_grammar/_build_wd03_docx.js
node docs/korean_grammar/_build_wd04_docx.js
node docs/korean_grammar/_build_wd05_docx.js
node docs/korean_grammar/_build_dc01_docx.js
node docs/korean_grammar/_build_or01_docx.js
node docs/korean_grammar/_build_or02_docx.js
node docs/korean_grammar/_build_hn02_docx.js
```
