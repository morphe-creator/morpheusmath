# content_upload — 개념정리 파일 Storage 업로드 도구

- 버킷: `gs://morphetrainning.firebasestorage.app`
- 경로: `content/{subject}/{level}/{unit}/{fileId}.{docx|pdf}` (예: `content/history/h1/hs-111/HST1-111_concept.docx`)
- 대상 정의: `sources.json` (과목 추가 시 항목만 추가)
- 결과 목록: `manifest.json` (fileId, 경로, sha256, 크기, 버전, 한글 파일명)
- 기본 DryRun. `-Apply` 일 때만 sha가 바뀐 파일/새 파일을 올림. **삭제 없음.**
- 의존성: `functions/node_modules/@google-cloud/storage` 재사용 (별도 설치 없음)

## 1회 인증 준비 (서비스 계정 키, 저장소에 넣지 말 것)
1. https://console.cloud.google.com/iam-admin/serviceaccounts?project=morphetrainning → 서비스 계정 만들기 `content-uploader`
2. 역할: **Storage 개체 관리자 (roles/storage.objectAdmin)** — 버킷 범위로만 주려면 Storage → 버킷 → 권한에서 부여
3. 계정 → 키 → 키 추가 → JSON → `C:\Users\janghwi\.secrets\morphetrainning-content-uploader.json` 에 저장 (저장소 밖)
4. 실행 시 `-KeyFile` 로 지정 (스크립트가 저장소 안 키는 거부함)
