# 상담 프롬프트 캐시 설계

CloudAiClient는 지금 **프롬프트 전체를 매 요청마다** 보낸다. 서버 캐시가 없다.

그래서 상담은 블록을 둘로 나눈다.

1. **공유 블록 `kCounselSharedSystem`**  
   모르페스쿨 로어, 학교 안전, 비밀 격리, 기억 JSON 포맷.  
   캐릭터가 바뀌어도 같다.  
   이후 백엔드로 옮기고 Gemini cached content / OpenAI prompt cache 로 고정하면, 이 토큰은 재전송·재과금하지 않아도 된다.

2. **턴 페이로드 (클라가 매 회 보내는 것)**  
   `characterId` + 8줄 페르소나 카드 + 현재 기억 불릿(짧음) + 최근 6턴 + 유저 한 줄.  
   은설/흑설 전체 바이블은 보내지 않는다.

조립은 `CounselChatService.composePrompt`. 히스토리 API가 없으면 역할 태그를 붙인 한 문자열로 합친다.

기억 삭제는 로컬에 바로 저장되고, 다음 턴 페이로드의 memories에서 빠진다.
