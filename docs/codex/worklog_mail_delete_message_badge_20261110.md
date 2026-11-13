# 우편 삭제·메시지 버튼·알림 배지 작업 로그 (2026-11-10)

## 1단계 조사
- 우편함 화면: `lib/features/social/presentation/progress_friends_screen.dart`의 '우편함' 탭(받은 숙제, 친구·선생님 신청, 선물, 진도 메일).
- 저장소: Firestore 컬렉션 `progressMails`, `giftMails`, `friendRequests`. 로컬은 `StorageKeys.claimedGiftMailIds`로 선물 수령만 기억. `FriendRepository`에 개별 삭제 API는 없었음(계정 삭제 시 `deleteMySocialData`만 있음).
- 보상 개념: `GiftMail.claimed` / `markGiftClaimed`로 만능 별을 받음. 진도 메일은 보상 없음(`read`만 있음). 친구 신청은 수락/거절.
- Firestore 규칙: `progressMails`·`giftMails` 모두 보낸 사람 또는 받은 사람이 `delete` 가능. `giftMails`의 `update`는 수령 표시만 허용하므로 `deleted` 숨김은 선물 우편에 쓸 수 없음. 실제 삭제로 구현(규칙 변경 없음).
- 로비 버튼: `main_hub_screen.dart`의 `_lobbyWallProps` 세 번째가 '친구'(Icons.campaign_outlined) → `AppRoutes.progressFriends`. 기존 배지 로직은 로비에 없고, 우편함 탭 제목에 개수만 표시.
- 친구 화면 경로: 같은 화면의 '연결'·'관계 명부' 탭이 친구 기능. 로비 버튼을 메시지로 바꿔도 탭이 남음. 메시지 버튼은 `?tab=inbox`로 우편함을 먼저 연다.

## 2단계 백업
- 편집 전 같은 위치에 `.bak_20261110q` 복사: friend_repository.dart, progress_friends_screen.dart, main_hub_screen.dart, social_models.dart.

## 3단계 구현
- 신규: `lib/features/social/domain/inbox_notifications.dart` (개수·배지 문구·삭제 가능 여부).
- 신규: `lib/features/social/data/inbox_notification_provider.dart` (`inboxNotificationCountProvider`).
- 신규: `lib/features/main/presentation/widgets/lobby_message_badge.dart`.
- 신규 테스트: `test/inbox_mail_delete_test.dart`, `test/lobby_message_badge_test.dart`.
- friend_repository: `countUnreadNotifications`, `deleteProgressMail`, `deleteGiftMail`(미수령 거부), `deleteReadInbox`(읽은 메일+받은 선물만 실제 삭제).
- progress_friends_screen: 개별 삭제(버튼·밀어서 지우기+확인창), 읽은 우편 모두 삭제, 미수령 선물은 막고 안내, 읽으면 목록·배지 즉시 갱신, `?tab=inbox`면 우편함 탭으로 시작.
- main_hub_screen: 라벨 '메시지', 아이콘 `Icons.mail_outline`, 오른쪽 위(위로 걸침) 빨간 배지, 0이면 숨김, 99+ 처리. 누르면 우편함 탭. 친구 기능은 같은 화면 탭으로 유지.
- social_models: `ProgressMail.copyWith`.
- firestore.rules는 변경하지 않음.

## 4단계 테스트·analyze
- `flutter analyze` 바꾼 파일 7개: 1차 실패(progress_friends_screen.dart 248줄, 여러 줄 문자열의 `\n`이 실제 줄바꿈으로 들어가 문자열이 끊김). 문자열을 `\n` 연결로 고친 뒤 재실행 → `No issues found!` (오류 0, 177.6s).
- `flutter test test/inbox_mail_delete_test.dart` → 10 passed. 수정 없음.
- `flutter test test/lobby_message_badge_test.dart` → 3 passed. 수정 없음.
- `flutter test test/social_connection_test.dart` → 10 passed. 수정 없음.
- 커밋·전체 analyze·빌드·배포는 하지 않음.

## 파일 목록
- 신규: lib/features/social/domain/inbox_notifications.dart, lib/features/social/data/inbox_notification_provider.dart, lib/features/main/presentation/widgets/lobby_message_badge.dart, test/inbox_mail_delete_test.dart, test/lobby_message_badge_test.dart, docs/codex/worklog_mail_delete_message_badge_20261110.md
- 수정: friend_repository.dart, progress_friends_screen.dart, main_hub_screen.dart, social_models.dart
- 백업: 위 4개의 `.bak_20261110q` (같은 위치)
