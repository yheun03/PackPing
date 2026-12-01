# 디자인 적용 기준

디자인 원본: [2026 스타일가이드 v02 조앤](https://www.figma.com/design/4oF3IyAM1kLkykCBvnAY6O/?node-id=0-1)

- 브랜드: Main `#6100FF`, Sub 1 `#39C3B6`, Sub 2 `#F59917`
- 글꼴: Pretendard Regular, SemiBold, Apple 시스템 산세리프 대체 폰트, 국문 자간 -2.5%
- 버튼: 높이 56, 48, 44, 36, 24px, 큰 라운드 6px, 작은 라운드 4px
- 텍스트: `#111111`, `#505050`, `#767676`, 비활성 `#999999`
- 배경: `#FFFFFF`, `#F7F7FB`, `#F1F1F5`, 기본 라인 `#E5E5EC`

제공된 Vue3 프로젝트에서 `AppButton.vue`, `utils/props.ts`, `utils/css.ts`, SCSS의 `_tokens.scss`, `_typography.scss`, `_typography-vars.scss`, Pretendard 웹폰트를 가져왔습니다. 공통 버튼의 API와 BEM 클래스를 유지하고, 현재 사용 중인 형태의 SCSS를 적용했습니다. `css.ts`의 외부 전역 타입은 독립 사용을 위해 `Record`로 변경했습니다.

Figma의 가이드 설명 화면을 서비스 화면으로 복제하지 않고, 확인된 색상, 타이포그래피, 컴포넌트 규칙으로 PackPing 콘텐츠를 구성했습니다. 원본 프로젝트는 수정하지 않았습니다. Flutter도 같은 브랜드 컬러, 로컬 Pretendard 폰트와 버튼 규칙을 사용합니다.

Pretendard 라이선스는 `assets/fonts/OFL.txt`에 포함했습니다.

추가 요청한 편집 디자인과 발랄한 앱 분위기에 맞춰 크림 배경, 굵은 제목, 검정 테두리와 그림자, 민트와 노랑 스티커 표현을 적용했습니다. 기존 공통 버튼 API와 SCSS 토큰 구조는 유지하고 서비스 화면에서 라운드와 강조 색상을 조정했습니다. Flutter 화면과 네이티브 위젯에도 같은 색상 방향을 적용했습니다.

웹은 Pretendard 다음으로 `-apple-system`, `BlinkMacSystemFont`, `Apple SD Gothic Neo`를 사용합니다. Flutter는 Pretendard 다음으로 `CupertinoSystemText`, `Apple SD Gothic Neo`를 지정합니다. Apple 글꼴은 운영체제가 제공하는 시스템 글꼴로 사용합니다.

## 소개 홈페이지의 현재 구성

소개 홈페이지와 Flutter 앱을 크림색 종이 배경, 얇은 구분선, 노란색 강조를 사용하는 메모지 스타일로 맞췄습니다. 홈페이지의 보라색 메인 배경, 카드형 가이드, 아이브로우와 반복 설명을 제거했습니다. 앱은 등록 카드와 섹션 제목을 줄이고 줄이 있는 체크리스트로 구성했습니다. 기존 `AppButton`, Pretendard, SCSS 토큰과 Flutter 공통 테마를 재사용합니다. 실제 iPhone 목업, 화면 캡처 교체 방식, 챙김이와 접근성 기능은 유지합니다.

웹 메인에는 직접 체크하는 체험 메모를 하나 배치했습니다. 체크, 취소선, 남은 개수, 챙김이의 표정이 연결되며 키보드 Space로도 조작할 수 있습니다. 완료 상태는 live region으로 알리고 초기화 버튼으로 다시 체험합니다. 실제 체크리스트 저장소에는 기록하지 않습니다. 동작 줄이기 설정에서는 표정과 개수만 바뀝니다.

앱에는 제목의 노란 형광펜 강조와 체크 표시만 더하고 카드나 설명 영역은 추가하지 않았습니다. 입력 라벨, 힌트, 완료 항목과 비활성 추천 항목의 글씨를 진하게 지정했습니다. 웹과 앱의 본문, 보조문구, 버튼, 체크 상태 색상 조합에 4.5:1 이상 대비 검사를 추가했습니다. 앱의 보조문구는 종이 배경에서 5.57:1이며, 브라우저에서 확인한 체험 메모의 체크한 글씨와 초기화 링크는 7.06:1입니다.

### 화면 캡처 교체

`public/screens/home.png`, `place.png`, `checklist.png`를 덮어쓰면 메인 영역과 가이드에 함께 반영됩니다. 권장 크기는 1206 × 2622px입니다. `config/screenshots.ts`에서 경로와 대체 텍스트를 관리합니다. 상세 방법은 `public/screens/README.md`에 있습니다. 임시 화면 생성 스크립트는 일반 빌드에서 실행하지 않으므로 실제 캡처를 덮어쓰지 않습니다.

### 접근성과 모션

챙김이는 인사, 생각하기, 가리키기, 완료 축하의 네 가지 표정을 사용합니다. 웹의 메인, 사용 단계와 하단 버튼 옆에 배치하며 GSAP으로 팔을 별도로 움직입니다. 앱은 목록 상태와 선택한 종류에 따라 표정을 바꾸고, 모든 항목을 완료하면 두 손을 드는 동작으로 반응합니다. 반복되는 카드나 대사 영역은 추가하지 않습니다.

`scripts/generate_mascot_assets.mjs`는 기존 캐릭터 SVG에서 웹용 SVG와 Flutter용 몸, 팔 PNG를 생성합니다. `npm run generate`와 `npm run assets:prepare`에서 자동 실행됩니다. Flutter의 `Chaenggimi` 위젯은 몸과 팔을 분리해 최대 1.5초간 움직이고 멈춥니다. 동작 줄이기에서는 처음부터 정지 상태를 표시합니다.

- 첫 키보드 초점에서 본문 바로가기를 제공합니다. 본문과 비교표는 직접 초점을 받을 수 있으며, 비교표는 방향키로 스크롤할 수 있습니다.
- 이미지 대체 텍스트, 한 개의 h1, 제목 단계, 표의 열과 행 머리글, 기본 HTML details와 summary를 사용합니다.
- GSAP은 load 이후 유휴 시간에 별도 청크로 불러옵니다. 무한 반복 모션과 스크롤 가로채기는 사용하지 않습니다. 콘텐츠를 숨기지 않으므로 JavaScript나 애니메이션 로드에 실패해도 읽을 수 있습니다.
- 동작 줄이기 설정에서는 GSAP을 불러오지 않습니다. 설정이 실행 중 바뀌면 GSAP matchMedia가 모션과 관찰자를 정리합니다. 페이지를 떠날 때도 타이머, 이벤트와 애니메이션을 정리합니다.
- 320px, 390px와 데스크톱 배치, 접근성 트리와 키보드 이동을 점검했습니다. 실제 VoiceOver와 NVDA 음성 출력은 별도 수동 점검이 필요합니다.

### 검색, AI 응답과 전송 성능

- `config/site.ts`에서 공식 주소, 제목과 설명을 관리합니다. canonical, Open Graph, Twitter 카드와 1200 × 630px 공유 이미지를 제공합니다.
- WebSite, WebPage, WebApplication, FAQPage, HowTo 구조화 데이터를 정적 HTML에 포함합니다. FAQ와 사용 단계는 화면과 구조화 데이터가 같은 배열을 사용합니다. 출시 전 모바일 앱을 다운로드 가능한 제품으로 표시하지 않습니다.
- `public/sitemap.xml`에는 소개 페이지의 canonical 주소를 넣었습니다. 공식 주소를 변경하면 이 파일과 `public/llms.txt`의 절대 주소도 갱신하세요. GitHub Pages의 프로젝트 경로에서는 도메인 루트 robots.txt를 제어할 수 없으므로 하위 경로에 유효하지 않은 robots.txt를 만들지 않습니다.
- `llms.txt`는 선택적인 참고 요약이며, 검색이나 AI 응답의 노출을 보장하는 표준이 아닙니다. 사이트맵 제출과 실제 색인 여부 확인은 Search Console에서 별도로 진행합니다.
- `scripts/prepare-assets.mjs`는 기존 폰트를 보존하고 필요한 문자만 포함한 WOFF2 두 개를 생성합니다. 프레임도 480px, 960px WebP로 만들며 이미지 크기를 미리 확보합니다. 하단 이미지는 지연 로딩합니다.
- `npm run generate` 후 `npm run test:generated`로 정적 본문, 접근성 탐색점, 이미지 경로와 크기, 링크 대상, 구조화 데이터 일치, 리소스 예산과 GSAP 미리받기 제외를 확인합니다.

참고: [GSAP matchMedia](https://gsap.com/docs/v3/GSAP/gsap.matchMedia/), [Google AI 검색 안내](https://developers.google.com/search/docs/appearance/ai-features), [W3C 본문 바로가기](https://www.w3.org/WAI/WCAG21/Techniques/general/G1.html). 검색 순위와 리치 결과 노출, WCAG 준수 인증을 보장하는 변경은 아닙니다.
