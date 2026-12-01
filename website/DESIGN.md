# 디자인 적용 기준

디자인 원본: [2026 스타일가이드 v02 조앤](https://www.figma.com/design/4oF3IyAM1kLkykCBvnAY6O/?node-id=0-1)

- 브랜드: Main `#6100FF`, Sub 1 `#39C3B6`, Sub 2 `#F59917`
- 글꼴: Pretendard Regular, SemiBold, 국문 자간 -2.5%
- 버튼: 높이 56, 48, 44, 36, 24px, 큰 라운드 6px, 작은 라운드 4px
- 텍스트: `#111111`, `#505050`, `#767676`, 비활성 `#999999`
- 배경: `#FFFFFF`, `#F7F7FB`, `#F1F1F5`, 기본 라인 `#E5E5EC`

제공된 Vue3 프로젝트에서 `AppButton.vue`, `utils/props.ts`, `utils/css.ts`, SCSS의 `_tokens.scss`, `_typography.scss`, `_typography-vars.scss`, Pretendard 웹폰트를 가져왔습니다. 공통 버튼의 API와 BEM 클래스를 유지하고, 현재 사용 중인 형태의 SCSS를 적용했습니다. `css.ts`의 외부 전역 타입은 독립 사용을 위해 `Record`로 변경했습니다.

Figma의 가이드 설명 화면을 서비스 화면으로 복제하지 않고, 확인된 색상, 타이포그래피, 컴포넌트 규칙으로 PackPing 콘텐츠를 구성했습니다. 원본 프로젝트는 수정하지 않았습니다. Flutter도 같은 브랜드 컬러, 로컬 Pretendard 폰트와 버튼 규칙을 사용합니다.

Pretendard 라이선스는 `assets/fonts/OFL.txt`에 포함했습니다.

추가 요청한 편집 디자인과 발랄한 앱 분위기에 맞춰 크림 배경, 굵은 제목, 검정 테두리와 그림자, 민트와 노랑 스티커 표현을 적용했습니다. 기존 공통 버튼 API와 SCSS 토큰 구조는 유지하고 서비스 화면에서 라운드와 강조 색상을 조정했습니다. Flutter 화면과 네이티브 위젯에도 같은 색상 방향을 적용했습니다.

## 소개 홈페이지의 현재 구성

보라색 메인 영역, 실제 iPhone 16 Pro 프레임과 챙김이로 앱을 소개합니다. 흰 배경의 사용 가이드와 FAQ를 이어서 배치하며 기존 `AppButton`, Pretendard와 SCSS 토큰을 재사용합니다. Flutter 화면의 디자인은 이번 홈페이지 변경에 포함하지 않습니다.

### 화면 캡처 교체

`public/screens/home.png`, `place.png`, `checklist.png`를 덮어쓰면 메인 영역과 가이드에 함께 반영됩니다. 권장 크기는 1206 × 2622px입니다. `config/screenshots.ts`에서 경로와 대체 텍스트를 관리합니다. 상세 방법은 `public/screens/README.md`에 있습니다. 임시 화면 생성 스크립트는 일반 빌드에서 실행하지 않으므로 실제 캡처를 덮어쓰지 않습니다.

### 접근성과 모션

- 첫 키보드 초점에서 본문 바로가기를 제공합니다. 본문과 비교표는 직접 초점을 받을 수 있으며, 비교표는 방향키로 스크롤할 수 있습니다.
- 이미지 대체 텍스트, 한 개의 h1, 제목 단계, 표의 열과 행 머리글, 기본 HTML details와 summary를 사용합니다.
- GSAP은 load 이후 유휴 시간에 별도 청크로 불러옵니다. 반복 모션과 스크롤 가로채기는 사용하지 않습니다. 콘텐츠를 숨기지 않으므로 JavaScript나 애니메이션 로드에 실패해도 읽을 수 있습니다.
- 동작 줄이기 설정에서는 GSAP을 불러오지 않습니다. 설정이 실행 중 바뀌면 GSAP matchMedia가 모션과 관찰자를 정리합니다. 페이지를 떠날 때도 타이머, 이벤트와 애니메이션을 정리합니다.
- 320px, 390px와 데스크톱 배치, 접근성 트리와 키보드 이동을 점검했습니다. 실제 VoiceOver와 NVDA 음성 출력은 별도 수동 점검이 필요합니다.
