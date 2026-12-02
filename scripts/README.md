# 웹 통합 빌드

```sh
bash scripts/build_web.sh
python3 scripts/preview_web.py
```

별도 SDK 경로를 쓰면 `FLUTTER_BIN=/SDK/경로/flutter/bin/flutter bash scripts/build_web.sh`로 실행합니다.

- Nuxt의 `website/.output/public/`을 루트 `dist/`에 복사합니다.
- Flutter의 `apps/pack_ping/build/web/`은 `dist/app/`에만 복사합니다.
- `.nojekyll`을 추가합니다.
- 이미 빌드된 결과만 합치려면 `python3 scripts/assemble_web.py`를 실행합니다.
- 미리보기 주소는 `/packping/`이며 앱은 `/packping/app/`입니다.

GitHub Pages에는 `dist/`의 **내용**을 프로젝트 사이트로 업로드합니다. `dist/packping/`을 한 번 더 만들지 않습니다. GitHub 저장소 설정의 Pages 배포 소스를 GitHub Actions로 선택한 뒤 수동 배포 워크플로를 실행합니다. 워크플로 실행은 실제 외부 배포이므로 사용자 요청 후 진행합니다.

# 스토어 이미지 생성

홈페이지 의존성 설치 후 루트에서 `npm run assets:store`를 실행합니다. 기존 브랜드 SVG로 App Store 아이콘 사본, Google Play 아이콘과 그래픽을 `docs/store/assets/`에 생성합니다. 앱이나 홈페이지의 자산은 바꾸지 않습니다. 실제 앱 캡처는 [촬영 안내](../docs/store/assets/README.md)에 따라 별도로 준비합니다.
