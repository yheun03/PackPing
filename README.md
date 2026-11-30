# PackPing

**나가기 전에, 챙겼어요?**

집에 둔 사원증이나 카페에 놓고 온 충전기를 줄이기 위한 준비물 체크리스트입니다. 하나의 Flutter 앱으로 iOS, Android, 웹의 화면과 준비물 모델을 공유하고, Nuxt 소개 홈페이지를 같은 저장소에서 관리합니다.

앱 이름은 `PackPing`, Dart 패키지 이름은 `pack_ping`입니다. 원격 저장소는 [yheun03/PackPing](https://github.com/yheun03/PackPing)입니다. 로그인이나 자체 서버가 없으며, 모바일 데이터는 해당 기기에, 웹 데이터는 현재 브라우저에만 저장합니다. 플랫폼 사이에 자동 동기화하지 않습니다.

## 폴더 구조

```text
PackPing/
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

## 구현 기능

- 장소별 남은 물건 확인과 즉시 체크, 완료 취소
- 물건과 할 일을 구분하는 빠른 등록, 이름 수정, 장소 변경, 삭제
- 같은 이름과 종류로 3회 이상 명시적으로 등록한 항목 추천. 기록이 없으면 기본 예시 제공
- 현재 위치 또는 주소 검색으로 장소 선택, 이름과 반경 수정, 삭제. 장소를 삭제하면 물건은 장소 없음으로 이동
- 물건을 장소 칩이나 드래그 중 나타나는 하단 장소 목록에 놓아 이동. 모바일에서는 물건을 길게 눌러 끌고, 웹 데스크톱에서는 바로 끌기. 이름과 완료 상태를 유지하며 이동 취소 가능
- 앱 재실행과 웹 새로고침 후 데이터 및 완료 상태 복원. 날짜가 바뀌어도 자동 삭제나 자동 초기화 없음
- 모든 데이터 삭제. 모바일에서는 위치 감시와 전달된 알림도 정리
- Figma 브랜드 컬러, Pretendard, 버튼 규칙 적용. 제공된 Vue 소스에서 공통 버튼과 SCSS 토큰 재사용

iOS는 iOS 17 이상을 대상으로 잠금화면 직사각형 위젯과 소형, 중형, 대형 홈 화면 위젯을 제공합니다. 잠금화면 1개, 홈 화면 소형 2개, 중형 4개, 대형 6개의 미완료 항목을 장소와 종류와 함께 보여주며, 남은 개수와 앱 열기 링크를 표시합니다. 각 완료 버튼은 **해당 행의 ID 하나만** 완료합니다. 잠금화면을 길게 누르고 사용자화 > 잠금화면 > 위젯 추가에서 PackPing을 직접 추가합니다. iOS 시뮬레이터 빌드와 체크리스트 첫 화면 표시를 확인했습니다. 위젯의 실제 상호작용과 실기기 위치 알림 검증은 남아 있습니다.

Android는 Android 8.0, API 26 이상을 대상으로 전체 미완료 물건과 할 일을 스크롤하는 홈 화면 위젯을 제공합니다. 위젯 각 행과 알림의 완료 버튼은 해당 물건 하나를 완료하며 앱에도 반영합니다. 홈 화면을 길게 눌러 위젯에서 PackPing을 추가합니다. 잠금화면 위젯을 전 기기 공통 기능으로 제공하지 않습니다. 알림은 비공개 표시를 사용하고 공개 버전에는 물건 이름 대신 일반 문구를 표시합니다. 실제 표시 여부는 사용자의 알림, 채널, 잠금화면 설정에 따라 달라집니다.

웹은 체크리스트, 장소 검색과 브라우저 저장을 제공합니다. 현재 위치 선택 시에만 브라우저 위치 권한을 요청하며 HTTPS 또는 localhost가 필요합니다. 위치 이탈 알림과 위젯 설정 버튼은 웹 화면에 표시하지 않습니다. 비공개 브라우징이나 저장 공간 제한, 사이트 데이터 삭제 시 데이터가 사라질 수 있습니다.

현재 위치는 버튼을 누를 때 한 번만 조회합니다. 모바일 주소 검색은 Apple 또는 Android의 지오코딩 서비스를 사용합니다. 웹 주소 검색은 검색 버튼을 누른 주소를 Photon 공개 서버에 전송하며 자동완성 요청은 보내지 않습니다. [Photon 공개 서버](https://github.com/komoot/photon)는 합리적인 요청량을 전제로 제공되며 운영 서비스에서는 자체 서버나 계약한 서비스를 검토하세요. 웹 빌드의 `--dart-define=PACKPING_WEB_GEOCODER=https://검색서버/api/`로 호환 검색 서버를 지정할 수 있습니다. 위치를 거부하거나 검색을 사용할 수 없어도 장소 이름만 저장하고 체크리스트를 사용할 수 있습니다.

## 모바일 위치 알림 사용

1. 장소 등록에서 현재 위치 또는 주소 검색으로 위치를 선택합니다. 주소와 좌표는 기기에 저장됩니다.
2. 해당 장소의 장소 이탈 알림을 켭니다. 반경은 100~1000m, 장소는 최대 20개입니다.
3. 설정에서 위치와 알림 권한 설정을 눌러 용도를 확인하고 권한을 허용합니다. 정확한 위치와 백그라운드의 항상 허용이 필요합니다.
4. iOS는 사용 중 허용 후 항상 허용을 요청합니다. 필요한 경우 설정 앱에서 변경합니다. Android는 알림, 전경 위치를 순서대로 요청하고, 백그라운드 위치는 안내 후 앱 설정에서 항상 허용으로 바꿉니다.
5. 앱으로 돌아와 권한 상태를 확인합니다. 권한이 없어도 준비물 체크리스트는 계속 사용할 수 있습니다.

타이머로 위치를 반복 조회하지 않습니다. iOS는 Core Location 영역 감시, Android는 Google Play services의 Geofencing API를 사용합니다. Android 위치 알림에는 Google Play services가 필요합니다. 장소 설정을 바꾸면 감시 목록도 갱신합니다. 앱이 권한 상태를 확인하는 시점과 부팅 후 Android 수신기에서도 감시를 복원합니다.

이탈 이벤트는 최신 공통 저장소를 읽어 **해당 장소의 미완료 물건만** 알림 한 건으로 묶습니다. 모두 완료했으면 알리지 않습니다. 장소별 이탈 상태를 저장해 중복 EXIT는 억제하고 다음 ENTER에서 다시 알릴 수 있게 합니다. 물건 수정만으로 이탈 상태를 초기화하지 않습니다. 운영체제의 감지 지연, 위치 서비스 해제, 절전, 앱 강제 종료에 따른 제한이 있으므로 정해진 시각에 즉시 알린다고 보장하지 않습니다.

## 빠른 등록과 알림 테스트

빠른 등록의 `챙길 물건`, `할 일`을 선택합니다. 사원증과 충전기는 물건, 창문 닫기와 가스 확인하기는 할 일로 구분합니다. 장소를 나중에 골라도 되며 체크, 이동, 위젯 완료는 같은 저장소에 반영됩니다.

추천 기록이 없을 때 보이는 사원증, 충전기 등은 고정 예시입니다. 기본 화면에는 부가 설명이나 장식용 영문 라벨을 표시하지 않습니다. `자주 등록한 항목`은 저장된 항목 중 같은 이름과 종류의 등록 횟수를 합쳐 3회 이상인 항목을 최대 4개 보여줍니다. 완료한 항목을 빠른 등록으로 다시 넣으면 횟수가 증가하며, 미완료 중복 입력이나 체크와 완료 취소만으로는 증가하지 않습니다. 장소가 달라도 같은 이름과 종류면 합칩니다. 기존 데이터는 1회로 시작하며 과거 횟수를 추정하지 않습니다. 이름이나 종류를 수정하면 해당 항목의 횟수를 1로 시작합니다. 항목을 삭제하면 해당 기록도 지웁니다.

장소 카드의 `이탈 알림 테스트`에서 내용을 확인하고 `테스트 보내기`를 누르면 약 3초 후 모바일 시스템 알림을 요청합니다. 위치 권한이나 실제 이동은 필요하지 않습니다. 최신 저장 데이터에서 해당 장소의 미완료 항목만 사용하고 실제 지오펜스 이탈 상태를 변경하지 않습니다. 테스트 시 앱을 열어 두세요. 모두 완료했으면 보내지 않습니다. 웹은 `이탈 알림 미리보기`만 제공합니다.

알림 제목은 `[테스트] 집에서 확인할 2개`, 내용은 `챙기기: 사원증`, `할 일: 창문 닫기`처럼 표시합니다. 실제 이탈 알림은 테스트 표시만 빠집니다. iOS는 기본 알림음과 시스템 진동 설정, Android는 알림 채널의 소리와 진동 설정을 따릅니다. Android 새 채널은 두 번 진동하는 패턴을 설정하며, 이미 생성된 채널과 사용자가 변경한 설정은 덮어쓰지 않습니다. 무음 모드, 집중 모드와 시스템 알림 설정에 따라 소리, 진동과 배너가 제한될 수 있습니다. 테스트 결과 안내의 `알림 설정`에서 확인하세요. 시뮬레이터는 물리적인 진동을 검증하지 못합니다.

홈 화면 위젯은 iOS에서 홈 화면을 길게 누르고 위젯 추가에서 PackPing을 검색해 소형, 중형, 대형을 선택합니다. Android는 홈 화면 위젯 추가 후 길게 눌러 크기를 늘리거나 줄입니다. 작은 Android 위젯은 설명을 줄이고 목록 공간을 확보합니다. 시스템이 정한 위젯 크기를 앱이 임의의 픽셀 크기로 바꾸지는 않습니다.

## 기능별 코드와 커밋 살펴보기

`git show 커밋ID`로 해당 기능의 변경만 읽을 수 있습니다.

- `c0f4409`: 물건과 할 일 구분. `apps/pack_ping/lib/models/checklist.dart`의 `ItemKind`, `home_screen.dart`의 등록 UI
- `143afaa`: 3회 이상 등록 추천. `checklist.dart`의 `register`, `suggestions`, `home_screen.dart`의 `suggestionChips`
- `c2c3408`: 카드 라운드와 편집 디자인. `lib/app.dart`의 공통 테마, `home_screen.dart`의 `group`, `hero`
- `72da4f8`: 위젯 장소와 할 일 표시. iOS의 `PackingPreview`, `row`, Android의 `PackingListFactory`와 행 XML
- `3eb1545`: 위젯 크기만 변경. iOS `PackPingWidget.swift`의 `limit`, Android `pack_widget_info.xml`의 최소 크기와 셀 수, `PackWidget.kt`의 `compact` 분기
- `4416b00`: 이탈 알림 테스트. `home_screen.dart`의 `testDeparture`, 각 플랫폼의 메서드 채널, `PackLocation.swift`, `PackGeofences.kt`
- `8afaabe`: 불필요한 설명과 장식용 라벨 제거. `home_screen.dart`의 제목과 빠른 등록 영역, `home_flow_test.dart`의 라벨 부재 확인
- `29fde3e`: 잠금화면 위젯 가독성. `PackPingWidget.swift`의 `lockScreen` 분기에서 2줄 배치, 이름 21pt, 장소 12pt, 나머지 개수 표시와 긴 이름 축소를 설정

## 저장 구조

Dart 모델은 `schema`, `revision`, `places`, `items`를 포함하는 JSON을 사용합니다. 날짜 필터가 없어 전날 등록한 물건도 계속 표시됩니다.

- 웹: `shared_preferences`의 브라우저 저장소, 키 `pack_ping.checklist.v1`
- Android: 앱 전용 SharedPreferences `pack_ping`, 키 `state`. 위젯과 수신기는 앱과 같은 프로세스의 잠금을 사용
- iOS: `group.com.packping.packPing` App Group의 `checklist.json`. 별도 `state.lock`에 파일 잠금을 걸어 앱과 위젯 프로세스 간 쓰기를 직렬화
- 모바일 앱 저장 시 버전을 비교하고 충돌하면 최신 데이터에 작업을 다시 적용. 오래된 앱 화면이 위젯의 완료 상태를 덮어쓰지 않도록 구성
- Android 자동 백업은 비활성화, iOS 체크리스트 파일은 백업 제외. 삭제된 데이터의 서버 복구 기능 없음

## Cursor에서 실행

Cursor로 저장소 루트를 열고 터미널에서 실행합니다. 검증에 사용한 버전은 Flutter **3.50.1**, Dart **3.14.0**, Node.js **24.19.0**, Java **17**입니다. 홈페이지는 Node.js 22 LTS 이상을 권장합니다. 패키지 버전은 각 프로젝트의 lock 파일로 관리합니다.

```sh
flutter doctor -v
cd apps/pack_ping
flutter pub get
flutter devices
flutter run -d chrome
```

현재 작업에서는 Flutter와 Android SDK를 `/tmp/packping-flutter-sdk`, `/tmp/packping-android-sdk`에 임시 설치했습니다. 시스템 PATH를 변경하지 않았고 임시 폴더는 삭제될 수 있습니다. 이후에는 공식 SDK를 영구 경로에 설치하고 PATH를 설정하세요. 임시 SDK를 계속 사용하는 동안에는 아래와 같이 실행할 수 있습니다.

```sh
export PATH="/tmp/packping-flutter-sdk/bin:$PATH"
export ANDROID_HOME=/tmp/packping-android-sdk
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
# http://localhost:3000/PackPing/
npm run generate
```

홈페이지만 실행하면 Flutter 웹 앱 결과는 제공하지 않습니다. 두 화면을 함께 확인하려면 아래 통합 빌드를 사용하세요.

## 공통 테스트와 Android 통합 테스트

```sh
cd apps/pack_ping
flutter analyze
flutter test
flutter test integration_test/checklist_flow_test.dart -d <Android-기기-ID>
cd android
./gradlew :app:connectedDebugAndroidTest
```

Android 테스트는 **개발용 에뮬레이터에서만** 실행하세요. 테스트가 앱의 준비물 데이터를 초기화합니다. iOS 저장소 테스트는 Xcode에서 Runner 스킴의 Test로 실행합니다. 실제 서명된 App Group 저장소에 접근하므로 새 테스트 시뮬레이터를 사용하세요.

## GitHub Pages 통합 배포

저장소 이름의 대소문자를 그대로 사용합니다.

- `/PackPing/`: Nuxt 정적 소개 홈페이지
- `/PackPing/app/`: Flutter 웹 앱

```sh
bash scripts/build_web.sh
python3 scripts/preview_web.py
# http://127.0.0.1:4173/PackPing/
# http://127.0.0.1:4173/PackPing/app/
```

스크립트는 Nuxt와 Flutter를 각각 빌드하고 `dist/`에 합칩니다. Flutter는 `--base-href /PackPing/app/`을 사용합니다. 홈페이지 자산은 `_nuxt/`, 앱 자산은 `app/` 안에 있어 경로가 겹치지 않습니다. 기존 Nuxt 결과에 `app/`이 있거나 Flutter base href가 다르면 합치기를 중단합니다. 홈페이지의 웹 앱 버튼은 일반 링크이며 Flutter를 미리 로드하지 않습니다.

GitHub Pages 설정에서 Source를 GitHub Actions로 선택하고, **외부 배포를 요청한 뒤** 수동 `Publish PackPing Pages` 워크플로를 실행합니다. 자동 push 배포는 설정하지 않았습니다. `dist/`의 내용이 프로젝트 사이트의 루트이며 `PackPing/` 폴더를 한 번 더 감싸면 안 됩니다. 실제 배포와 스토어 제출은 수행하지 않았습니다.

스토어 출시 후에는 `website/config/links.ts`의 `appStore`, `googlePlay`에 실제 주소를 입력합니다. 현재 값은 `null`이고 홈페이지에 출시 준비 중으로 표시합니다.

## TestFlight 준비

1. Apple Developer 계정과 App Store Connect에서 앱을 준비하고 실제 사용할 Bundle ID를 확정합니다. 현재 앱은 `com.packping.packPing`, 위젯은 `com.packping.packPing.widget`입니다.
2. Apple Developer에서 App Group `group.com.packping.packPing`을 등록하고 **두 타깃 모두**에 연결합니다. 식별자를 바꾸면 두 entitlement와 `Shared/PackStore.swift`도 함께 바꿉니다.
3. Xcode에서 Runner, PackPingWidget의 Team과 서명을 설정합니다. 위젯 확장과 Embed App Extensions 단계는 프로젝트에 연결되어 있습니다.
4. 앱과 위젯의 버전 및 빌드 번호를 일치시킵니다. 현재 위젯은 `0.1.0`, 빌드 `1`입니다. `pubspec.yaml` 변경 시 위젯 타깃의 MARKETING_VERSION, CURRENT_PROJECT_VERSION도 갱신하세요.
5. 새 시뮬레이터에서 RunnerTests와 위젯의 완료 상태 공유를 확인하고, 실제 iPhone에서 잠금화면 버튼, 재실행, 권한 거부, 백그라운드 영역 이탈을 확인합니다.
6. `flutter build ipa --release` 후 아카이브를 검토합니다. 별도 요청이 있으면 App Store Connect 업로드와 TestFlight 내부 테스터 설정을 진행합니다.

인증서, 프로비저닝 프로파일, App Store Connect API 키는 저장소에 넣지 않습니다. Xcode 선택 설정을 완료했고 iOS 시뮬레이터 빌드와 실행을 확인했습니다. Apple 계정, 실기기 서명과 TestFlight 검증은 남아 있습니다.

## Google Play 내부 테스트 준비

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

5. 실기기에서 위젯, 알림 액션, 백그라운드 위치 허용 및 거부, 재부팅 후 감시 복원을 확인합니다. 별도 요청 후 Play App Signing과 내부 테스트 트랙 업로드를 진행합니다. 백그라운드 위치 사용 설명과 개인정보처리방침, 데이터 보안 항목도 출시 전에 검토해야 합니다.

디버그 APK와 디버그 AAB 생성은 확인했지만 제출용 서명 AAB는 업로드 키가 없어 생성하지 않았습니다. 디버그 AAB는 스토어 제출용이 아닙니다.

## 검증 상태

공통 분석과 테스트, Android 디버그 빌드, 에뮬레이터 통합 테스트, Nuxt와 Flutter 웹 빌드, 브라우저 저장 상태 복원은 확인했습니다. iOS는 Xcode 27.2에서 시뮬레이터 빌드도 통과했습니다. 위젯 제품 이름과 활성 Xcode 설정을 보완한 뒤 iPhone 18 Pro, iOS 27.2에서 Flutter 디버그 실행과 체크리스트 화면 표시를 확인했습니다. 위젯 실제 상호작용과 실기기 위치 알림 검증은 남아 있습니다.

정확한 명령과 결과, 실기기에서 남은 시나리오는 [검증 기록](docs/VALIDATION.md)을 참고하세요.
