# PackPing 확정 로고

- `wordmark.svg`: 첫 번째 p에 보라색 크로스백을 결합한 확정 워드마크
- `app-icon.svg`: 하늘색 바탕에 보라색 크로스백을 멘 캐릭터 앱 아이콘
- `wordmark.png`, `app-icon.png`: 각 SVG에서 내보낸 투명 배경 PNG
- `preview.png`: 확정 워드마크와 앱 아이콘을 함께 배치한 흰 배경 미리보기

## 글자와 폰트

워드마크는 사용자가 확정한 이미지의 글자 윤곽을 기준으로 벡터화했습니다. 특정 배포 폰트로 다시 조합하지 않았으며, 생성 이미지의 원래 폰트명은 확인할 수 없습니다. 이전 시안에 사용한 Fredoka는 이 확정 워드마크의 제작 폰트가 아닙니다.

글자는 각각 `letter-p-1`, `letter-a-2` 등의 그룹에 분리되어 있습니다. 보라색 가방과 스트랩은 `purple-crossbody-bag` 그룹에서 수정할 수 있습니다. 두 SVG 모두 viewBox를 사용하고 외부 폰트나 래스터 이미지를 불러오지 않습니다.

마지막 g는 p의 둥근 몸통과 연결에 맞춰 조정했습니다.

## 앱과 홈페이지 적용

편집 원본은 이 폴더의 `wordmark.svg`, `app-icon.svg`입니다. `website`에서 `npm ci` 후 저장소 루트에서 `npm --prefix website run brand:generate`를 실행하면 필요한 파일을 다시 생성합니다. `scripts/build_web.sh`도 생성 단계를 포함합니다.

- Flutter 화면: `apps/pack_ping/assets/brand/wordmark.png`
- iOS: 기존 AppIcon 카탈로그의 크기별 PNG. 모서리는 운영체제가 처리하도록 정사각형으로 만들고 알파 채널을 제거합니다.
- Android: 밀도별 기존 런처 이미지와 적응형 아이콘의 전경, 배경 레이어. 전경은 중앙 안전 영역 안에 맞춥니다.
- Flutter 웹: 파비콘, Apple 터치 아이콘, 일반 및 maskable 아이콘
- Nuxt 홈페이지: `website/public/brand/`의 SVG, 파비콘과 Apple 터치 아이콘

생성 도구는 홈페이지의 개발 의존성에 버전을 고정했습니다. 생성한 PNG나 복사한 SVG 대신 원본 SVG를 수정한 뒤 다시 생성합니다.
