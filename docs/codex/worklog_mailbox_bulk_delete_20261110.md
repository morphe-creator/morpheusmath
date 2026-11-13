# 우편함 일괄삭제 작업 로그 (2026-11-10)

## 1단계 조사
- 우편함 화면: `lib/features/social/presentation/progress_friends_screen.dart`의 '우편함' 탭(받은 숙제, 친구·선생님 신청, 받은 선물, 받은 진도 메일).
- 저장: Firestore `progressMails`(읽음 `read`), `giftMails`(보상 `redStars`, 수령 `claimed`), `friendRequests`. 로컬은 `StorageKeys.claimedGiftMailIds`에 선물 수령만 기억.
- 이미 있던 것(오늘 17:36 작업 `worklog_mail_delete_message_badge_20261110.md`): 개별 삭제(버튼·밀어서 지우기 + 확인창), '읽은 우편 모두 삭제', 미수령 선물은 삭제 불가, 로비 메시지 배지.
- 보상: 선물(만능 별)만 해당. 진도 메일은 보상 없음. 숙제·친구 신청은 우편이 아니라 처리 대상이므로 선택·삭제 대상에서 제외.
- Firestore 규칙: `progressMails`·`giftMails` 모두 받는 사람이 `delete` 가능. 규칙 변경 필요 없음(변경하지 않음).

## 2단계 백업 (같은 폴더, `.bak_20261110mb`)
- friend_repository.dart, progress_friends_screen.dart, inbox_notifications.dart, test/inbox_mail_delete_test.dart

## 3단계 구현
- `inbox_notifications.dart`: `InboxBulkPlan`(selected / readOnly), `InboxBulkDeleteResult` 추가. 받지 않은 선물은 계획에서 빼고 개수만 센다.
- `friend_repository.dart`: `deleteInboxItems`(내 우편함 소유 확인, 미수령 선물은 서버 상태로 다시 확인해 보존, 450개씩 batch). `deleteReadInbox`도 같은 경로를 쓰도록 정리.
- 신규 `presentation/widgets/inbox_bulk_widgets.dart`: `InboxBulkBar`(선택·읽은 우편 모두 삭제 / 선택 n개·전체 선택(해제)·선택 삭제·취소, 가운데 정렬), 확인창 `confirmAndDeleteInbox`, 문구 함수.
- `progress_friends_screen.dart`: 선택 모드(체크박스, 줄 탭으로 선택, 선택 중엔 개별 삭제 버튼·밀기 삭제 숨김). 삭제 뒤 목록·탭 제목·배지 갱신. '읽은 우편 모두 삭제'도 같은 확인창 사용.
- 확인창: 'n개의 우편을 삭제할까요? 삭제한 우편은 되돌릴 수 없어요.' + 미수령이 있으면 'n개는 받지 않은 보상이 있어 남겨 두었어요.' (취소/삭제). 지울 것이 없고 미수령만 있으면 안내창만 표시.
- 규칙 변경·삭제된 파일·커밋·빌드·배포 없음.

## 4단계 테스트·analyze
- `flutter test test/inbox_bulk_delete_test.dart test/inbox_mail_delete_test.dart` → 28 passed (신규 18: 계획 5, 저장소 5, 상단 줄 위젯 4, 확인창 4).
  - 선택 삭제, 읽은 것만 삭제, 미수령 보상 제외, 취소 시 그대로, 남의 우편 보호, 450개 초과 batch 포함.
- `flutter test test/social_connection_test.dart test/lobby_message_badge_test.dart` → 13 passed.
- `flutter analyze` 바꾼 파일 6개 → No issues found! (98.5s). 전체 트리 analyze는 하지 않음.
- 테스트 중 수정 없음(1회 통과).

## 파일 목록
- 신규: lib/features/social/presentation/widgets/inbox_bulk_widgets.dart, test/inbox_bulk_delete_test.dart, docs/codex/worklog_mailbox_bulk_delete_20261110.md
- 수정: friend_repository.dart, progress_friends_screen.dart, inbox_notifications.dart
- 백업: 위 수정 3개 + test/inbox_mail_delete_test.dart(수정은 안 함, 백업만)의 `.bak_20261110mb`
