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
