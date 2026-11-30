# PackPing

나가기 전에, 챙겼어요?

집에 둔 사원증이나 카페에 놓고 온 충전기를 줄이기 위한 준비물 체크리스트 서비스입니다. 하나의 Flutter 프로젝트로 iOS, Android, 웹 앱을 개발하고, Nuxt 소개 홈페이지를 같은 저장소에서 관리합니다.

## 현재 상태

최초 커밋을 위한 프로젝트 구조와 시작 화면만 준비한 상태입니다. 준비물 관리, 로컬 저장, 위치 알림, 위젯은 아직 구현하지 않았습니다. 로그인과 서버 없이 시작하고, 향후 데이터는 모바일 기기 또는 현재 웹 브라우저에 저장합니다. 플랫폼 간 자동 동기화는 제공하지 않을 예정입니다.

- 앱 표시 이름: `PackPing`
- Dart 패키지 이름: `pack_ping`
- Git 원격 저장소: `https://github.com/yheun03/PackPing.git`

## 폴더 구조

```text
PackPing/
├── apps/
│   └── pack_ping/
│       ├── lib/
│       │   ├── main.dart          # 앱 진입점
│       │   ├── app.dart          # 앱 공통 설정
│       │   ├── screens/          # 공통 화면
│       │   ├── models/           # 준비물, 장소 모델 예정
│       │   ├── storage/          # 로컬 저장 구현 예정
│       │   └── platform/         # 플랫폼별 연동 예정
│       ├── ios/                  # Flutter 생성 전 자리 확보
│       ├── android/              # Flutter 생성 전 자리 확보
│       ├── web/                  # Flutter 생성 전 자리 확보
│       ├── analysis_options.yaml
│       └── pubspec.yaml
├── website/
│   ├── app.vue
│   ├── pages/index.vue
│   ├── assets/scss/main.scss
│   ├── config/links.ts           # 웹 앱, 스토어 주소 관리
│   ├── public/
│   ├── nuxt.config.ts
│   └── package.json
├── scripts/                     # 통합 웹 빌드 작업 예정
├── .editorconfig
├── .gitignore
└── README.md
```

기존 Vue 파일이 없는 빈 저장소에서 시작했습니다. 홈페이지는 Vue 3의 `script setup`, 데이터 배열, `v-for`와 BEM 방식의 SCSS 구조를 사용합니다. Flutter 코드는 홈페이지에서 불러오지 않습니다.

## Cursor에서 앱 실행 준비

Flutter SDK를 설치하고 PATH에 등록한 뒤, Cursor 터미널에서 실행합니다. 현재 환경에는 Flutter SDK가 없으므로 네이티브 프로젝트 파일을 아직 생성하지 않았습니다. `ios/`, `android/`, `web/`은 실행 가능한 플랫폼 프로젝트가 아닌 빈 폴더입니다.

```sh
cd apps/pack_ping
flutter doctor -v
flutter create --empty --platforms=ios,android,web --project-name pack_ping --org com.example .
flutter pub get
flutter devices
flutter run -d chrome
```

`flutter create` 실행 후 생성된 변경 내용을 확인합니다. 개발용 조직 식별자 `com.example`은 출시 전에 실제 Bundle ID와 Application ID로 확정해야 합니다. iOS와 Android의 표시 이름도 생성 후 `PackPing`으로 설정해야 합니다.

iOS는 Xcode와 시뮬레이터, Android는 Android SDK와 에뮬레이터를 준비한 뒤 `flutter devices`에 표시된 기기 ID로 실행합니다.

```sh
flutter run -d <기기-ID>
flutter analyze
flutter build ios --simulator
flutter build apk --debug
flutter build web --base-href /PackPing/app/
```

테스트는 기능 구현 시 추가한 뒤 `flutter test`로 실행합니다.

## Cursor에서 홈페이지 실행

Node.js 22 LTS와 npm을 준비한 뒤 실행합니다.

```sh
cd website
npm install
npm run dev
```

터미널에 표시된 개발 서버의 `/PackPing/` 경로로 접속합니다. 최초 의존성 설치 때 생성되는 `package-lock.json`은 Git에 추가하고, 이후에는 `npm ci`를 사용합니다.

```sh
npm run generate
npm run preview
```

Nuxt 정적 빌드 결과는 `website/.output/public/`에 생성됩니다. 현재 스토어 URL은 `website/config/links.ts`에서 `null`로 관리하며 다운로드 버튼을 제공하지 않습니다.

## 플랫폼별 구현 예정 기능

- 공통: 물건과 장소 관리, 완료와 취소, 로컬 저장, 날짜와 무관한 상태 유지
- iOS: WidgetKit 잠금화면 위젯, 앱과 위젯의 저장 데이터 공유, 지오펜싱 이탈 알림
- Android: 홈 화면 위젯, 알림에서 완료 처리, 지오펜싱 이탈 알림
- 웹: 모바일과 데스크톱 체크리스트, 브라우저 저장, 모바일 전용 기능 제외

## 웹 통합 배포 준비

- `/PackPing/`: Nuxt 소개 홈페이지
- `/PackPing/app/`: Flutter 웹 앱

Nuxt 기본 경로는 `/PackPing/`으로 설정했습니다. Flutter 웹 빌드에는 `--base-href /PackPing/app/`을 사용합니다. 두 결과를 합치는 순서는 `scripts/README.md`에 정리했습니다. 자동 빌드와 GitHub Pages 워크플로는 후속 구현 범위입니다.

배포 전 통합 결과를 로컬에서 같은 하위 경로로 제공하고 홈페이지 진입, 앱 이동, 앱 직접 접속과 새로고침을 검증해야 합니다. 현재 이 검증과 외부 배포는 수행하지 않았습니다.

## TestFlight와 Google Play 내부 테스트 준비

- iOS: Apple Developer 계정, 실제 Bundle ID, App Group과 위젯 확장, 위치와 알림 권한, 서명 설정이 필요합니다. 구현 후 `flutter build ipa --release`로 아카이브하고 App Store Connect 내부 테스트를 준비합니다.
- Android: 실제 Application ID, 업로드 키와 로컬 서명 설정, Google Play Console 계정이 필요합니다. 구현 후 `flutter build appbundle --release`로 AAB를 생성하고 내부 테스트를 준비합니다.
- 서명 키, 인증서, 비밀번호, 서비스 비밀값은 저장소에 넣지 않습니다. 현재 서명 설정이나 스토어 제출을 수행하지 않았습니다.
- 위젯과 앱 간 완료 상태 공유, 백그라운드 위치 이탈 알림, 권한 거부 후 체크리스트 사용은 기능 구현 후 시뮬레이터와 실기기에서 각각 확인해야 합니다.

## 환경 확인 결과

- 현재 작업 폴더와 Git 원격은 `PackPing`이며 기존 커밋과 코드가 없습니다.
- `flutter doctor -v`: `flutter` 명령이 없어 실행하지 못했습니다.
- Xcode: Command Line Tools만 선택되어 있어 iOS 빌드 환경이 준비되지 않았습니다.
- 네트워크 DNS 연결 문제로 SDK 다운로드와 npm 의존성 설치를 진행하지 않았습니다.
- 앱 실행, 플랫폼 빌드, 홈페이지 정적 빌드는 아직 검증하지 않았습니다.
