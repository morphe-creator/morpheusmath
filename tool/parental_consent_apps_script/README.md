# 모페스쿨 보호자 이메일 동의 — 실제 왕복 테스트 준비 (로컬 준비본)

- 발송 계정: `morpheschool@gmail.com`
- 소비자 Gmail 기준 Apps Script 공식 할당량: 수신자 100명/일, 이메일 읽기/쓰기 20,000회/일, 트리거 총 실행시간 90분/일, URL Fetch 20,000회/일, 실행당 6분.
- 이 문서는 로컬 준비본이다. 아직 Apps Script 생성·배포, Functions 배포, 규칙 배포, 실제 메일 발송은 하지 않았다.
- 커밋·빌드·스토어 배포도 하지 않았다.

## 지금 코드가 하는 일

1. 13세 이하·응답하지 않음 학생은 동의 전에도 기기 안에서 별을 얻고 쓸 수 있다.
2. 보호자 메일 답장이 확인되면 로그인·진도 저장·선생님/보호자 연결만 열린다. 친구, 온라인 대결, 상점·결제·광고, 외부 AI, 발음 녹음 전송은 계속 닫힌다.
3. 신규 학생의 기기 대상 식별자는 시각이 아니라 `LOCAL-` + 보안 난수 32자리 16진수다.
4. 로그인 직후 `linkParentalConsentToAccount`가 `requestId`와 `statusPollSecret`을 확인해 동의를 그 계정의 uid·아이디코드에 한 번만 연결한다.
   - 이미 다른 uid에 연결된 요청, 철회·만료·미확인 요청, `age_change` 요청은 연결하지 않는다.
   - 기존 학생이 요청 때 쓴 아이디코드가 로그인한 계정의 아이디코드와 다르면 `code_mismatch`로 거절한다.
   - 네트워크 실패는 기기에 재시도 표시만 남기고, 진도와 별은 지우지 않는다.
   - 연결 전에 다른 계정이 로그인하면, 처음 연결을 시도한 uid가 아닌 계정에는 적용하지 않는다.
5. 로그아웃하면 같은 학생이 다시 로그인할 수 있게 기기 동의는 남긴다. 다른 계정으로 로그인하면 이전 학생의 동의는 그 계정에 적용되지 않는다.
6. 계정 삭제는 기존처럼 앱의 `deleteMyAccount` → `wipeCloud`에서 처리한다. 여기에 `deleteMyParentalConsentRecords` 호출을 연결했다. 이 함수가 아직 배포되지 않았으면 호출은 실패하고, 계정 삭제 자체는 계속된다. 그때 서버 동의 기록은 남을 수 있다.
7. 13세 이하·미응답에서 14세 이상으로 올릴 때는, 화면을 열 때 이미 있던 보호자 PIN을 확인했거나 「연령대 변경」 메일 답장이 확인된 경우만 허용한다. PIN이 없던 상태에서 새로 만든 PIN만으로는 올릴 수 없다. 나이를 낮추는 변경은 그대로 단순하다.
8. 연령대 변경 메일은 제목 `[모페스쿨 연령대 변경] 보호자 확인 요청`이고, 본문에 「요청 종류: 연령대 변경」과 온라인 이용 동의가 아니라는 문구가 있다.
9. 보호자 PIN을 5번 연속 틀리면 30초 동안 다시 입력할 수 없다. 시간이 지나면 기존 보호자 리포트 PIN 확인은 다시 된다.

## 재설치·새 기기

재설치나 새 기기에서는 로컬 동의 기록과 `requestId`·`statusPollSecret`이 없다. 제한 연령은 동의 전에 로그인할 수 없어서, 로그인 후에만 읽을 수 있는 `parental_consents/{uid}`를 동의 전에 가져올 수 없다. 그래서 재설치·새 기기에서는 **다시 보호자 동의를 받아야 한다**. 이미 로그인이 유지된 채 로컬 동의만 없는 제한 연령 계정은, 로그인 동기화 때 서버의 본인 동의 문서를 읽어 복구할 수 있다. 재설치에서는 보통 로그인 상태도 사라지므로 이 복구에 기대면 안 된다.

## 실서버에 새로 배포할 함수

모두 `asia-northeast3` 기준이다. 아직 배포하지 않았다.

| 함수 | 종류 | 역할 |
| --- | --- | --- |
| `requestParentalConsentEmail` | callable | 보호자 동의 또는 연령대 변경 메일 요청 |
| `getParentalConsentStatus` | callable | 답장 확인 상태 조회. 로그인 계정은 본인 `parental_consents/{uid}`도 조회 |
| `revokeParentalConsent` | callable | 동의 철회 |
| `confirmParentalConsentReply` | HTTPS | Apps Script가 답장 확인 결과를 전달 |
| `linkParentalConsentToAccount` | callable | 로그인 직후 동의를 uid·아이디코드에 연결 |
| `deleteMyParentalConsentRecords` | callable | 계정 삭제 때 그 uid의 동의·요청 기록 삭제 |

배포 명령 예시(장휘님 승인 후에만):

```
firebase deploy --only functions:requestParentalConsentEmail,functions:getParentalConsentStatus,functions:revokeParentalConsent,functions:confirmParentalConsentReply,functions:linkParentalConsentToAccount,functions:deleteMyParentalConsentRecords
```

비밀값 이름만 코드에 있다. 값은 저장소에 넣지 않는다.

- Functions: `PARENTAL_CONSENT_APPS_SCRIPT_URL`, `PARENTAL_CONSENT_WEBHOOK_SECRET`
- Apps Script 속성: `WEBHOOK_SECRET`, `CONFIRM_WEBHOOK_URL`

## 기존 함수·규칙에 미치는 영향

- 기존 함수 본문은 바꾸지 않았다. `functions/src/index.ts` 끝에 동의 함수 export만 추가했다. 위 함수만 지정해 배포하면 다른 함수는 다시 배포되지 않는다.
- `firestore.rules`에는 `parental_consents`, `parental_consent_requests`, `parental_consent_quota` 규칙만 추가했다. 클라이언트는 이 컬렉션을 직접 읽거나 쓰지 않는다. 연결·조회·삭제는 Functions의 Admin SDK가 규칙을 우회한다.
- **왕복 테스트에 규칙 배포는 필요하지 않다.** 규칙이 없어도 새 컬렉션은 기본적으로 클라이언트 접근이 막히고, 서버 함수는 동작한다. 나중에 클라이언트가 본인 동의 문서를 직접 읽게 바꿀 때만 규칙 배포가 필요하다.
- 규칙 파일을 통째로 배포하면 다른 사람이 로컬에서 고친 규칙까지 함께 올라갈 수 있다. 이번 테스트에서는 규칙 배포를 하지 않는 편이 안전하다.

## 되돌리는 방법

1. 앱: 이번 변경 전 백업은 `%TEMP%\parental_consent_20261231\before_2`이다. 첫 작업 전 백업은 `before`이다. 필요한 파일만 골라 되돌린다. 수학 콘텐츠는 건드리지 않았다.
2. Functions: 새 함수 6개는 기존에 없던 이름이다. 문제가 있으면 그 함수만 삭제한다.
   `firebase functions:delete requestParentalConsentEmail getParentalConsentStatus revokeParentalConsent confirmParentalConsentReply linkParentalConsentToAccount deleteMyParentalConsentRecords --region asia-northeast3`
3. Apps Script: 트리거를 끄고 웹 앱 배포를 사용 중지하면 메일 발송·답장 확인이 멈춘다.
4. 규칙: 배포하지 않았다면 되돌릴 규칙이 없다. 배포했다면 이전 `firestore.rules`로 다시 배포한다.
5. 테스트로 생긴 `parental_consent_requests`, `parental_consents`, `parental_consent_quota` 문서는 테스트 계정 것만 확인한 뒤 지운다.

## 장휘님이 직접 해야 하는 것

1. `morpheschool@gmail.com`으로 Apps Script 프로젝트를 만들고 `Code.gs`, `appsscript.json`을 붙여넣는다.
2. 스크립트 속성에 `WEBHOOK_SECRET`, `CONFIRM_WEBHOOK_URL`을 넣는다. 비밀값은 채팅에 남기지 않는다.
3. 웹 앱으로 배포하고, `pollConsentReplies`를 5분 트리거로 등록한다.
4. Functions 비밀값 두 개를 등록하고, 위 함수 6개를 배포한다. 실제 배포는 승인 후에만 한다.
5. 테스트 기기에서 13세 이하 또는 응답하지 않음을 고르고, 보호자 메일로 동의 메일을 요청한다.
6. 보호자 메일함에서 메일을 확인하고 「동의합니다」라고 직접 답장한다.
7. 앱에서 상태 확인을 누른 뒤, 앱을 다시 켜지 않고 설정에서 로그인되는지 본다.
8. 연령대 변경 메일은 온라인 이용 동의 메일과 제목·본문이 다른지 확인한다.

## 대신 할 수 있는 것

- 로컬 코드 수정, 백업, `flutter analyze --no-pub`, `flutter test --no-pub`, `functions`의 `tsc --noEmit`, 메모리 가짜 DB 연결 테스트.
- README와 배포·되돌리기 명령 정리.
- 배포 후 로그를 읽어 실패 원인을 정리하는 일. 단, 실제 발송·배포·서버 데이터 변경은 승인 전에는 하지 않는다.

## 장휘님 설정 순서

1. `morpheschool@gmail.com`으로 [script.google.com](https://script.google.com)에 로그인해 새 프로젝트를 만든다.
2. 프로젝트 설정에서 **`appsscript.json` 매니페스트 표시**를 켜고, 이 폴더의 `appsscript.json`과 `Code.gs`를 붙여넣는다.
3. **프로젝트 설정 → 스크립트 속성**에 아래 2개를 등록한다.
   - `WEBHOOK_SECRET`: 32자 이상의 무작위 비밀 문자열
   - `CONFIRM_WEBHOOK_URL`: Functions 배포 후 나오는 `confirmParentalConsentReply` HTTPS URL
4. **배포 → 새 배포 → 웹 앱**(실행 주체: 본인, 액세스: 모든 사용자)으로 배포하고 웹 앱 URL을 복사한다.
5. **트리거**에서 `pollConsentReplies`를 **시간 기반(5분마다)**으로 1개 등록한다.
6. Firebase 비밀값 등록 후, 동의 함수 6개만 배포한다. 규칙 배포는 이번 왕복 테스트에 필요하지 않다.
