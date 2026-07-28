# 정책 페이지 호스팅 (GitHub Pages)

## 자동 배포

`main` 브랜치에 `docs/store/` 변경을 push하면 `.github/workflows/store-pages.yml`이 GitHub Pages에 배포합니다.

## 최초 1회 설정 (GitHub)

1. Repository → **Settings** → **Pages**
2. **Build and deployment** → Source: **GitHub Actions**
3. Actions 탭에서 `Deploy store policy pages` 워크플로 실행 확인

## URL (계정 `morphe-creator` · 저장소 `morpheusmath`)

| 문서 | URL |
|------|-----|
| 개인정보처리방침 | `https://morphe-creator.github.io/morpheusmath/privacy-policy.html` |
| 이용약관 | `https://morphe-creator.github.io/morpheusmath/terms-of-service.html` |

앱 상수: `lib/core/constants/app_launch_config.dart` (`_policyBaseUrl`) 과 동일해야 합니다.

## 다른 호스팅 (Notion, Google Sites 등)

HTML 내용을 복사해 공개 URL을 만든 후 `AppLaunchConfig.privacyPolicyUrl` / `termsOfServiceUrl`만 교체하면 됩니다.