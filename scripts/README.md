# 웹 통합 배포 스크립트

기능 구현 이후 이 폴더에 통합 빌드 스크립트를 추가합니다.

예정된 순서:

1. `website/`에서 `npm ci`와 `npm run generate` 실행
2. `apps/pack_ping/`에서 `flutter build web --base-href /PackPing/app/` 실행
3. Nuxt의 `.output/public/`을 루트 `dist/`에 복사
4. Flutter의 `build/web/`을 `dist/app/`에 복사
5. `dist/.nojekyll` 생성 후 GitHub Pages 프로젝트 사이트로 배포

홈페이지는 `/PackPing/`, 앱은 `/PackPing/app/`을 사용합니다. Flutter 파일은 `app/` 내부에만 복사해 Nuxt 정적 파일과 분리합니다.

현재 배포 스크립트와 GitHub Actions는 없으며, 배포도 수행하지 않았습니다.
