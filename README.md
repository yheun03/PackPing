# PackPing

**나가기 전에, 챙겼어요?**

PackPing은 장소마다 챙길 물건과 해야 할 일을 적어두고, 떠나기 전에 확인하는 앱입니다. iOS, Android, 웹에서 사용할 수 있으며 로그인 없이 시작할 수 있습니다.

## 왜 만들었나요?

집을 나온 뒤 사원증이 없다는 걸 알거나, 카페를 떠나고 나서 충전기를 놓고 왔다는 걸 깨닫는 순간이 있습니다. 물건뿐 아니라 창문 닫기나 가스 확인하기처럼 나가기 전에 해야 할 일도 잊기 쉽습니다.

PackPing은 이런 일을 기억에만 맡기지 않도록 만들었습니다. 생각났을 때 적어두고, 휴대폰의 체크리스트와 위젯으로 확인하며, 모바일에서는 장소를 떠날 때 아직 완료하지 않은 항목을 알려줍니다.

## 이렇게 사용하세요

1. **물건이나 할 일을 적습니다.** `챙길 물건` 또는 `할 일`을 선택하고 이름을 입력합니다. 장소를 고르지 않아도 바로 등록할 수 있습니다.
2. **장소를 정합니다.** 집, 회사, 카페처럼 이름을 등록하고 현재 위치 또는 주소 검색으로 위치를 선택합니다. 이름만 저장해도 됩니다.
3. **준비한 항목을 체크합니다.** 첫 화면에서 장소별로 남은 항목을 확인하고 완료합니다. 잘못 체크했다면 완료 목록을 펼쳐 취소할 수 있습니다.
4. **필요하면 이탈 알림을 켭니다.** 모바일에서 장소의 알림을 켜고 위치와 알림 권한을 허용하면, 그 장소를 떠날 때 남은 항목을 알려줍니다.

예를 들어 전날 밤 집에 노트북과 사원증을 등록합니다. 다음 날 노트북만 체크하고 집을 떠나면 사원증이 남았다는 알림을 받습니다. 집의 항목을 모두 완료했다면 카페에 미완료 항목이 있어도 집 이탈 알림은 보내지 않습니다.

날짜가 바뀌어도 항목과 완료 상태는 자동으로 초기화되지 않습니다. 전날 적은 항목은 그대로 남고, 다시 필요한 항목은 완료를 취소하거나 빠른 등록으로 다시 넣어 사용할 수 있습니다.

### 항목과 장소 관리

- 항목의 메뉴에서 이름, 물건과 할 일 구분, 장소를 수정하거나 삭제할 수 있습니다.
- 장소를 바꾸려면 PC에서는 항목을 끌고, 모바일에서는 길게 눌러 목적지 장소에 놓습니다. 이동 후 이름과 완료 상태는 유지되며 실행 취소도 가능합니다.
- 장소 관리에서 이름과 위치, 감지 반경을 수정하거나 장소를 삭제할 수 있습니다. 장소를 삭제해도 항목은 사라지지 않고 장소 없음으로 이동합니다.

### 빠른 등록 항목은 어떻게 정하나요?

처음 보이는 사원증, 충전기 등의 버튼은 기본 예시입니다. 할 일을 선택하면 창문 닫기, 가스 확인하기 등의 예시가 표시됩니다.

`자주 등록한 항목`은 같은 이름과 종류로 3회 이상 등록한 기록을 바탕으로 최대 4개를 보여줍니다. 완료한 항목을 빠른 등록으로 다시 넣으면 등록 횟수가 늘어납니다. 단순히 체크하거나 완료를 취소하는 것, 이미 미완료인 항목을 중복 입력하는 것은 횟수에 포함하지 않습니다.

장소가 달라도 이름과 종류가 같으면 기록을 합칩니다. 이름이나 종류를 수정하면 해당 항목의 기록은 1회부터 시작하며, 항목을 삭제하면 그 기록도 삭제됩니다. 기존 항목의 과거 사용 횟수는 추정하지 않습니다.

## 장소를 떠날 때 알림 받기

모바일 앱에서 장소의 위치를 선택하고 `장소 이탈 알림`을 켭니다. 감지 반경은 100~1000m이며 장소는 최대 20개까지 등록할 수 있습니다.

설정에서 안내를 확인한 뒤 위치와 알림 권한을 허용합니다. iOS는 사용 중 위치 허용 후 항상 허용이 필요하며, Android는 앱 설정에서 백그라운드 위치를 항상 허용으로 변경해야 할 수 있습니다. 권한을 거부해도 기본 체크리스트는 계속 사용할 수 있습니다.

알림은 **떠난 장소의 미완료 항목만** 한 건으로 묶습니다. 이미 모두 완료했다면 보내지 않으며, 같은 이탈이 중복 감지돼도 알림을 반복하지 않습니다.

위치 감지와 알림 도착은 운영체제, 절전 모드, 위치 서비스 상태와 앱 강제 종료의 영향을 받습니다. Android의 위치 이탈 알림에는 Google Play services가 필요합니다.

### 알림을 미리 테스트하려면

장소 카드의 `이탈 알림 테스트`를 누르고 내용을 확인한 뒤 `테스트 보내기`를 선택합니다. 앱을 열어 두면 약 3초 후 `[테스트] 집에서 확인할 2개`처럼 실제 시스템 알림을 요청합니다. 테스트에는 위치 권한이나 실제 이동이 필요하지 않으며 완료 상태를 바꾸지 않습니다. 모두 완료한 장소에는 테스트 알림을 보내지 않습니다.

소리와 진동은 기기의 무음 모드, 집중 모드와 알림 설정을 따릅니다. 테스트 안내의 `알림 설정`에서 허용 상태를 확인할 수 있습니다. 웹에서는 `이탈 알림 미리보기`로 내용만 확인할 수 있습니다.

## 위젯으로 확인하기

### iOS

- **잠금화면:** 잠금화면을 길게 누르고 사용자화 > 잠금화면 > 위젯 추가에서 PackPing을 선택합니다. 미완료 항목을 최대 3개까지 이름과 장소로 표시하고 전체 개수와 나머지 개수를 함께 보여줍니다. 각 항목을 눌러 개별 완료할 수 있습니다.
- **홈 화면:** 홈 화면을 길게 누른 뒤 위젯 추가에서 PackPing을 검색합니다. 소형은 2개, 중형은 4개, 대형은 6개까지 표시합니다.
- 항목의 완료 버튼을 누르면 표시된 항목 하나만 완료되며 앱의 목록에도 반영됩니다.

### Android

홈 화면을 길게 눌러 위젯 목록에서 PackPing을 추가합니다. 추가한 위젯을 길게 눌러 크기를 조절하고, 목록을 스크롤해 남은 물건과 할 일을 확인할 수 있습니다. 항목을 누르면 해당 항목만 완료되며 앱에도 반영됩니다.

잠금화면 위젯은 모든 Android 기기에 공통으로 제공하는 기능이 아닙니다. 알림의 잠금화면 표시 여부와 내용은 기기 및 사용자 설정에 따라 달라집니다.

### 웹

주소를 직접 열어 물건과 할 일을 등록하고 체크할 수 있습니다. 새로고침 후에도 저장한 내용은 유지됩니다. 모바일 위젯과 백그라운드 위치 이탈 알림은 제공하지 않습니다.

## 데이터와 개인정보

로그인과 자체 서버 없이 사용합니다. 모바일 데이터는 **해당 기기**, 웹 데이터는 **현재 브라우저**에 저장됩니다. iPhone에 등록한 내용이 Android나 웹으로 자동 동기화되지 않습니다.

- 현재 위치는 장소를 선택할 때 버튼을 누른 경우에만 한 번 조회합니다.
- 모바일 이탈 알림은 기능을 켠 장소를 벗어났는지 확인하기 위해 백그라운드 위치를 사용합니다.
- 주소 검색 시 입력한 검색어는 모바일의 운영체제 지오코딩 서비스, 웹의 Photon 서비스로 전송됩니다.
- 위치 권한을 허용하지 않아도 물건과 할 일을 등록하고 체크할 수 있습니다.
- 설정의 `모든 데이터 삭제`로 항목과 장소를 지울 수 있습니다. 모바일에서는 등록한 위치 감시와 알림도 정리합니다.
- 브라우저의 사이트 데이터를 삭제하거나 비공개 브라우징을 종료하면 웹 데이터가 사라질 수 있습니다. 서버를 통한 복구 기능은 없습니다.

## 출시 상태

출시 준비는 [App Store와 Google Play 체크리스트](docs/STORE_RELEASE_CHECKLIST.md)에서 진행합니다. 스토어 문구, 개인정보처리방침과 지원 안내 초안, 심사 메모, 서명 설정 예제와 이미지 준비 방법을 함께 관리합니다.

App Store와 Google Play는 출시 준비 중입니다. 현재는 로컬 실행과 테스트 빌드를 기준으로 사용 및 검증하고 있으며, 스토어 출시와 외부 배포는 아직 진행하지 않았습니다.

---

## 개발자 안내

이 아래에는 프로젝트 구조와 로컬 실행, 빌드, 배포 준비 방법을 정리했습니다. 앱 표시 이름은 `PackPing`, 저장소 이름은 `packping`, Dart 패키지 이름은 `pack_ping`입니다.

### 프로젝트 구조

하나의 Flutter 프로젝트에서 iOS, Android, 웹의 모델, 저장 규칙과 주요 화면을 공유합니다. 위젯과 위치 알림은 플랫폼별 네이티브 코드로 구현하며, 소개 홈페이지는 같은 저장소의 Nuxt 3, Vue 3, SCSS 프로젝트로 관리합니다. 위치 감시는 iOS의 Core Location과 Android의 Geofencing API를 사용하며, 장소 수정과 삭제 시 감시 목록도 갱신합니다.

```text
packping/
├── apps/pack_ping/
│   ├── lib/
│   │   ├── main.dart, app.dart        # 공통 진입점과 디자인 테마
│   │   ├── screens/home_screen.dart  # 준비물과 장소 관리
│   │   ├── models/checklist.dart     # 날짜에 종속되지 않는 모델
│   │   └── storage/                  # 웹 저장과 모바일 채널 분기
│   ├── ios/
│   │   ├── Runner/                   # Flutter 채널, Core Location
│   │   ├── Shared/PackStore.swift    # 앱과 위젯의 App Group 저장소
│   │   └── PackPingWidget/           # WidgetKit, App Intent
│   ├── android/app/src/
│   │   ├── main/                     # 위젯, 지오펜싱, 알림 수신기
│   │   └── androidTest/              # 실제 Android 저장소 테스트
│   ├── web/                         # 웹 시작 파일과 manifest
│   ├── test/                        # 공통 모델과 저장 테스트
│   └── integration_test/            # 에뮬레이터 화면 통합 테스트
├── website/
│   ├── pages/index.vue              # 정적 소개, 기능 비교, 개인정보
│   ├── components/AppButton/        # 제공된 Vue 공통 버튼 재사용
│   ├── assets/                      # SCSS 토큰과 로컬 폰트
│   ├── config/links.ts              # 웹 앱과 스토어 주소 단일 관리
│   └── DESIGN.md                    # Figma와 Vue 소스 적용 기준
├── scripts/                         # 웹 통합 빌드와 로컬 미리보기
├── docs/VALIDATION.md                # 검증 결과와 남은 실기기 점검
└── .github/workflows/pages.yml      # 요청 시 수동 Pages 배포
```

### 저장 구조

Dart 모델은 `schema`, `revision`, `places`, `items`를 포함하는 JSON을 사용합니다. 날짜 필터가 없어 전날 등록한 물건도 계속 표시됩니다.

- 웹: `shared_preferences`의 브라우저 저장소, 키 `pack_ping.checklist.v1`
- Android: 앱 전용 SharedPreferences `pack_ping`, 키 `state`. 위젯과 수신기는 앱과 같은 프로세스의 잠금을 사용
- iOS: `group.com.packping.packPing` App Group의 `checklist.json`. 별도 `state.lock`에 파일 잠금을 걸어 앱과 위젯 프로세스 간 쓰기를 직렬화
- 모바일 앱 저장 시 버전을 비교하고 충돌하면 최신 데이터에 작업을 다시 적용. 오래된 앱 화면이 위젯의 완료 상태를 덮어쓰지 않도록 구성
- Android 자동 백업은 비활성화, iOS 체크리스트 파일은 백업 제외. 삭제된 데이터의 서버 복구 기능 없음

### Cursor에서 실행

Cursor로 저장소 루트를 열고 터미널에서 실행합니다. 검증에 사용한 버전은 Flutter **3.50.1**, Dart **3.14.0**, Node.js **24.19.0**, Java **17**입니다. 홈페이지는 Node.js 22 LTS 이상을 권장합니다. 패키지 버전은 각 프로젝트의 lock 파일로 관리합니다.

```sh
flutter doctor -v
cd apps/pack_ping
flutter pub get
flutter devices
flutter run -d chrome
```

Android Studio 또는 SDK 도구로 Android SDK와 에뮬레이터를 준비한 뒤 실행합니다. 생성된 `android/local.properties`는 로컬 설정이며 Git에 포함하지 않습니다.

```sh
cd apps/pack_ping
flutter run -d <Android-기기-ID>
flutter build apk --debug
```

iOS는 전체 Xcode 설치와 초기 설정, 사용할 시뮬레이터가 필요합니다. `ios/Runner.xcworkspace`를 Xcode에서 열어 Runner와 PackPingWidget 타깃을 함께 확인합니다. Flutter 플러그인은 생성된 Swift Package Manager 구성을 사용합니다.

```sh
cd apps/pack_ping
flutter run -d <iOS-시뮬레이터-ID>
flutter build ios --simulator
```

홈페이지는 별도 Cursor 터미널에서 실행합니다.

```sh
cd website
npm ci
npm run dev
# http://localhost:3000/packping/
npm run generate
```

홈페이지만 실행하면 Flutter 웹 앱 결과는 제공하지 않습니다. 두 화면을 함께 확인하려면 아래 통합 빌드를 사용하세요.

### 공통 테스트와 Android 통합 테스트

```sh
cd apps/pack_ping
flutter analyze
flutter test
flutter test integration_test/checklist_flow_test.dart -d <Android-기기-ID>
cd android
./gradlew :app:connectedDebugAndroidTest
```

Android 테스트는 **개발용 에뮬레이터에서만** 실행하세요. 테스트가 앱의 준비물 데이터를 초기화합니다. iOS 저장소 테스트는 Xcode에서 Runner 스킴의 Test로 실행합니다. 실제 서명된 App Group 저장소에 접근하므로 새 테스트 시뮬레이터를 사용하세요.

### GitHub Pages 통합 배포

저장소 이름과 Pages 경로는 소문자 `packping`을 사용합니다.

- `/packping/`: Nuxt 정적 소개 홈페이지
- `/packping/app/`: Flutter 웹 앱

배포는 저장소 루트에서 실행합니다. GitHub Actions가 Nuxt와 Flutter를 함께 빌드하고 배포하며, 명령은 배포 성공 또는 실패가 확인될 때까지 진행 상황을 표시합니다. 로컬에는 Node.js, Git, GitHub CLI가 필요하고 Flutter SDK는 없어도 됩니다.

최초 한 번 설정합니다.

```sh
# macOS에서 GitHub CLI가 없는 경우
brew install gh
gh auth login
```

GitHub 저장소의 Settings > Pages > Source를 **GitHub Actions**로 선택합니다. `.github/workflows/pages.yml`을 포함한 변경을 GitHub의 기본 브랜치 `main`에 먼저 반영해야 합니다. 계정에는 저장소의 Actions 실행 권한이 필요합니다.

저장소에 접근할 수 있는데 Pages API가 `HTTP 404`를 반환하면 Pages가 아직 활성화되지 않은 상태입니다. [PackPing Pages 설정](https://github.com/yheun03/packping/settings/pages)에서 Source를 선택하면 됩니다. 저장소 자체에도 접근하지 못할 때는 로그인 계정과 저장소 권한을 먼저 확인하세요.

이후 변경을 커밋하고 `origin/main`에 push한 다음 루트에서 실행합니다.

```sh
npm run deploy
```

커밋하지 않은 변경, main 이외의 브랜치, 로컬과 GitHub main의 커밋 차이가 있으면 배포 전에 중단합니다. 자동 커밋과 push는 하지 않습니다. 요청 시점의 커밋으로 빌드하며, 동시에 다른 배포 요청이 있어도 자신의 요청만 추적합니다. 배포 완료 메시지 뒤에 홈페이지와 웹 앱 주소가 표시됩니다. GitHub 환경 보호 규칙으로 승인이 필요하면 Actions 화면에서 승인해야 합니다.

외부 배포 없이 로그인, 원격 커밋과 Pages 설정만 확인하려면 다음을 사용합니다.

```sh
npm run deploy -- --check
```

위 `npm run deploy`는 실제 공개 사이트를 갱신하는 명령입니다. GitHub Actions 화면의 `Publish PackPing Pages`에서 직접 실행하는 방법도 유지합니다. 자동 push 배포는 설정하지 않았습니다.

로컬에서 배포 결과를 미리 확인하려면 Flutter SDK와 Python 3도 준비한 뒤 다음을 실행합니다.

```sh
npm run build:web
npm run preview:web
# http://127.0.0.1:4173/packping/
# http://127.0.0.1:4173/packping/app/
```

스크립트는 Nuxt와 Flutter를 각각 빌드하고 `dist/`에 합칩니다. Flutter는 `--base-href /packping/app/`을 사용합니다. 홈페이지 자산은 `_nuxt/`, 앱 자산은 `app/` 안에 있어 경로가 겹치지 않습니다. 기존 Nuxt 결과에 `app/`이 있거나 Flutter base href가 다르면 합치기를 중단합니다. 홈페이지의 웹 앱 버튼은 일반 링크이며 Flutter를 미리 로드하지 않습니다.

`dist/`의 내용이 프로젝트 사이트의 루트이며 `packping/` 폴더를 한 번 더 감싸면 안 됩니다. 스토어 제출은 별도로 준비합니다.

스토어 출시 후에는 `website/config/links.ts`의 `appStore`, `googlePlay`에 실제 주소를 입력합니다. 현재 값은 `null`이고 홈페이지에 출시 준비 중으로 표시합니다.

### 주소 검색 설정

웹의 현재 위치 선택은 HTTPS 또는 localhost에서 사용할 수 있습니다. 주소 검색은 검색 버튼을 눌렀을 때만 Photon에 요청합니다. 기본 [Photon 공개 서버](https://github.com/komoot/photon)는 요청량 제한과 가용성을 고려해야 합니다. 호환 검색 서버를 사용할 때는 Flutter 웹 빌드에 `--dart-define=PACKPING_WEB_GEOCODER=https://검색서버/api/`를 추가합니다.

### TestFlight 준비

1. Apple Developer 계정과 App Store Connect에서 앱을 준비하고 실제 사용할 Bundle ID를 확정합니다. 현재 앱은 `com.packping.packPing`, 위젯은 `com.packping.packPing.widget`입니다.
2. Apple Developer에서 App Group `group.com.packping.packPing`을 등록하고 **두 타깃 모두**에 연결합니다. 식별자를 바꾸면 두 entitlement와 `Shared/PackStore.swift`도 함께 바꿉니다.
3. Xcode에서 Runner, PackPingWidget의 Team과 서명을 설정합니다. 위젯 확장과 Embed App Extensions 단계는 프로젝트에 연결되어 있습니다.
4. 앱과 위젯의 버전 및 빌드 번호를 일치시킵니다. 현재 위젯은 `0.1.0`, 빌드 `1`입니다. `pubspec.yaml` 변경 시 위젯 타깃의 MARKETING_VERSION, CURRENT_PROJECT_VERSION도 갱신하세요.
5. 새 시뮬레이터에서 RunnerTests와 위젯의 완료 상태 공유를 확인하고, 실제 iPhone에서 잠금화면 버튼, 재실행, 권한 거부, 백그라운드 영역 이탈을 확인합니다.
6. `flutter build ipa --release` 후 아카이브를 검토합니다. 서명된 아카이브를 App Store Connect에 업로드하고 TestFlight에서 내부 테스터를 설정합니다.

인증서, 프로비저닝 프로파일, App Store Connect API 키는 저장소에 넣지 않습니다. Xcode 선택 설정을 완료했고 iOS 시뮬레이터 빌드와 실행을 확인했습니다. Apple 계정, 실기기 서명과 TestFlight 검증은 남아 있습니다.

### Google Play 내부 테스트 준비

1. Play Console 계정과 실제 Application ID를 확정합니다. 현재 Application ID는 `com.packping.pack_ping`입니다.
2. 업로드 키를 저장소 밖에 생성합니다. 비밀번호는 프롬프트에서 입력합니다.

```sh
keytool -genkeypair -v -keystore /안전한/경로/packping-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

3. Git에서 제외되는 `apps/pack_ping/android/key.properties`를 로컬에 작성합니다. 다음 값은 예시 자리표시자이며 실제 비밀번호를 커밋하지 않습니다.

```properties
storeFile=/안전한/경로/packping-upload.jks
storePassword=실제_저장소_비밀번호
keyAlias=upload
keyPassword=실제_키_비밀번호
```

4. 다음 명령으로 제출용 AAB를 생성합니다. 설정이나 업로드 키가 없으면 빌드가 중단됩니다. 릴리스에 디버그 서명을 대신 사용하지 않습니다.

```sh
cd apps/pack_ping
flutter build appbundle --release
# build/app/outputs/bundle/release/app-release.aab
```

5. 실기기에서 위젯, 알림 액션, 백그라운드 위치 허용 및 거부, 재부팅 후 감시 복원을 확인합니다. Play App Signing을 설정하고 내부 테스트 트랙에 업로드합니다. 백그라운드 위치 사용 설명과 개인정보처리방침, 데이터 보안 항목도 출시 전에 검토해야 합니다.

디버그 APK와 디버그 AAB 생성은 확인했지만 제출용 서명 AAB는 업로드 키가 없어 생성하지 않았습니다. 디버그 AAB는 스토어 제출용이 아닙니다.

### 검증 상태

Flutter 분석과 테스트, Android 디버그 빌드와 에뮬레이터 실행, iOS 시뮬레이터 빌드와 실행, Nuxt와 Flutter 웹 빌드를 확인했습니다. 실기기의 위치 이탈 감지와 소리 및 진동, 스토어 서명과 배포 확인은 남아 있습니다.

구체적인 검증 결과와 남은 점검은 [검증 기록](docs/VALIDATION.md)을 참고하세요.

### 로고와 앱 아이콘 수정

원본은 `assets/brand/wordmark.svg`와 `assets/brand/app-icon.svg`입니다. 워드마크는 외부 폰트에 의존하지 않는 글자별 경로로 구성했습니다. 출처와 자산 설명은 [브랜드 안내](assets/brand/INFO.md)에 정리했습니다.

원본을 수정한 뒤 아래 명령으로 앱 헤더 이미지, iOS와 Android 아이콘, 웹 아이콘과 홈페이지 자산을 함께 생성합니다.

```sh
cd website
npm ci
npm run brand:generate
```

생성된 플랫폼 파일을 직접 수정하면 다음 생성 시 덮어씁니다. iOS 아이콘은 투명도 없는 정사각형으로, Android 적응형 아이콘은 배경과 캐릭터 전경으로 나누어 생성합니다. 통합 웹 빌드도 이 생성 단계를 실행합니다.
