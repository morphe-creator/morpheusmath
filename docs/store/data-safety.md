# Play Console Data safety 설문 가이드

앱 패키지: `com.morpheus_academy.app`  
앱 표기명: 모패스쿨 / Morpheschool  
버전 참고: `pubspec.yaml` · `AppLaunchConfig` (`0.1.4+27`)
최종 수정: 2026-12-24 (전연령 전환: AD_ID 권한 제거, 모든 사용자 아동 기준 비개인 맞춤 광고)  

> 아래는 **현재 코드·매니페스트 기준** 작성용 초안입니다. Console에 넣을 때 실제 출시 빌드와 한 번 더 대조하세요.

## 수집 여부 요약

| 데이터 유형 | 수집 | 전송/공유 | 비고 |
|-------------|------|-----------|------|
| 학습 기록·점수·오답 | 예 (주로 로컬) | 동기화 기능 사용 시 Firebase | 앱 데이터 삭제로 로컬 제거 |
| 사진/카메라 | 기능 사용 시 | OCR은 기기 내 ML Kit. AI에 사진을 붙이면 Firebase `aiComplete` 경유 OpenAI 또는 xAI | 카메라 `required=false` |
| AI에 넣는 글·이미지 | 로그인 후 AI 실행 시 | Firebase `aiComplete`(`asia-northeast3`) → 운영자 OpenAI 키, 실패 시 운영자 xAI 키 | 일반 이용자 API 키 없음. 함수 로그에는 프롬프트 본문을 적지 않음 |
| API 키 | 일반 이용자 없음. 관리자 Gemini 키만 로컬 | 관리자가 Gemini를 쓸 때만 기기에서 Google로 직접 | 운영 서버에 업로드하지 않음 |
| 계정/이메일·이름 | 선택 (Google 로그인) | Google / Firebase | 핵심 학습은 로그인 없이 가능. AI·친구·숙제·동기화는 로그인 |
| 구매 정보 | 인앱 구매 시 | Google Play | Play 결제. 실상품 |
| 광고 ID (AD_ID) | 사용 안 함 | — | Android 매니페스트에서 AD_ID 권한 제거. 모든 사용자에게 아동 기준 비개인 맞춤 광고(G 등급)만 제공. 보상형만 |
| 부모 음성 녹음 | 기능 사용 시 | 앱이 전송하지 않음 | 기기 앱 전용 저장 공간의 m4a. 다시 녹음하면 덮어씀. 파일 삭제는 앱 데이터 삭제·앱 삭제 |
| 마이크 | 부모 녹음 사용 시 | 녹음 파일은 전송하지 않음 | 녹음 시작 시에만 권한 요청 |
| 위치 | 아니오 | — | — |

## 권한 (Android Manifest 기준)

| Android 권한 | 용도 |
|--------------|------|
| INTERNET | 네트워크 (AI, 로그인, 광고, 결제 등) |
| CAMERA (optional) | 문제 제작 OCR·촬영 — Photo Picker 등 사용 |
| VIBRATE | 퀴즈 피드백 |
| RECORD_AUDIO | 부모가 상황별 말하기 문제·해설을 녹음할 때만 사용 |
| AD_ID | 사용 안 함 — `tools:node="remove"` 로 제거 (전연령 전환, 2026-12-24) |

**참고:** 광범위 `READ_MEDIA_IMAGES` / 구형 저장소 권한은 제거된 상태를 전제로 합니다. Console 설문에 넣지 마세요.

## 제3자 SDK / 서비스

- Google Sign-In (선택 로그인)
- Google AdMob (광고)
- Google Play Billing (인앱 구매)
- Google ML Kit (필기·OCR, 온디바이스)
- OpenAI / xAI — 로그인한 이용자의 AI 요청. 경로는 Firebase Callable `aiComplete`. 키는 운영자 시크릿(OpenAI 우선, 실패 시 xAI)
- Google Generative AI (Gemini) — 관리자 계정의 로컬 키로 기기에서 직접 호출. 서버 함수는 Gemini를 지원하지 않음
- flutter_tts — 기기 내 TTS
- record / audioplayers — 보호자 음성 녹음·기기 내 재생. 녹음 파일은 앱이 서버로 보내지 않음
- Firebase (프로젝트에 포함된 경우 Console·방침에 맞게 표기)

## 설문 작성 팁

1. **데이터 수집**: 예 — 기능에 필요한 범위
2. **데이터 공유**: 로그인한 AI(Firebase Functions → OpenAI/xAI), 광고, 로그인, 결제 기준으로 “예”. 부모 음성은 공유 아님
3. **광고·광고 ID**: 앱에 광고(AdMob 보상형)는 있지만, AD_ID 권한을 제거했고 모든 사용자에게 아동 기준 비개인 맞춤 광고만 보내므로 Advertising ID는 「사용 안 함」으로 선언. 광고 성과 측정용 기기·앱 상호작용 정보 선언 여부는 병합 매니페스트·출시 빌드와 대조
4. **데이터 삭제**: 부모 음성은 다시 녹음하면 그 문제 파일이 교체된다. 문제마다 파일만 지우는 버튼은 없다. 전체 로컬 데이터는 앱 삭제/데이터 삭제로 제거. 계정·클라우드는 앱 내 **설정 → Google 계정 → 계정 삭제**로 삭제 가능(로컬 학습 기록과 음성은 기본 유지, 완전 제거는 앱 데이터 삭제)
5. **개인정보처리방침 URL**: `https://morphe-creator.github.io/morpheusmath/privacy-policy.html`
