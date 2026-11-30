단계별 훈련(단계별 독해) 변환 도구.

1) 원고 docx → JSON
   python tool/staged_reading/extract_staged_reading_units.py
   (이 저장소에서는 원고가 박스 /workspace/phil_stage_review/final 에 있다.)

2) JSON → Dart
   python tool/staged_reading/generate_staged_reading_dart.py
   결과는 lib/features/staged_reading/data/generated/

분야 키는 field=philosophy 이다. 다른 분야를 더할 때 같은 형식을 쓴다.
기존 tool/nonfiction 스크립트는 철학 계보(5지선다) 전용으로 그대로 둔다.
