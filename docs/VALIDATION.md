# PackPing 검증 기록

2026-12-02부터 저장소 이름과 Pages 경로는 `packping`, `/packping/`, `/packping/app/`을 사용합니다. 아래의 `/PackPing/` 기록은 변경 전 검증 당시 경로입니다.

최신 검증일: 2026-12-02, Asia/Seoul

## 잠금화면 목록과 이탈 알림 개선, 실기기 릴리즈 설치

검증일: 2026-12-02, Asia/Seoul.

- iOS 잠금화면 직사각형 위젯에 미완료 항목을 최대 3개 표시합니다. 각 행에 이름과 장소를 표시하며 누른 항목만 완료합니다. 전체 개수와 표시되지 않은 나머지 개수를 머리말에 표시합니다.
- iOS와 Android의 이탈 알림, 앱의 알림 미리보기에서 물건과 할 일을 종류별로 묶습니다. 예: `챙길 물건 2개: 지갑, 열쇠`, `할 일 1개: 창문 닫기`. 해당 장소의 미완료 항목만 포함하는 규칙은 유지합니다.
- `flutter analyze` 통과, 기존 Flutter 테스트 24개 통과. 그룹 표시 회귀 테스트 추가 후 `home_flow_test.dart` 5개 통과.
- Android API 35 전용 에뮬레이터에서 네이티브 테스트 8개 통과. 그룹별 본문, 확장 알림 내용과 전체 개수, 장소 필터, 완료와 중복 이탈 규칙을 검증했습니다. 위치 권한 미허용 전제를 맞추고 알림 채널 등록 후 재실행한 결과입니다.
- `flutter run --release`의 iOS 빌드는 성공했습니다. 실제 iPhone에 `devicectl device install app`으로 앱과 포함된 위젯의 릴리즈 설치 성공을 확인했습니다. 최초 실행은 기기 잠금으로 차단됐으며 재시도에서 `Launched application`으로 실제 실행 성공을 확인했습니다.
- TestFlight용 아카이브 `0.1.0 (2)` 생성은 성공했으나 배포용 인증서와 App Store 프로비저닝 권한 부족으로 IPA 내보내기는 실패했습니다. 사용자가 요청한 배포 대상은 스토어가 아닌 개발용 실제 iPhone의 릴리즈 설치로 확인했습니다.
- 실제 잠금화면에서 긴 항목명과 3개 행 표시, 각 행의 완료 동작, 실제 위치 이탈 감지와 시스템 알림 표시는 별도 확인이 필요합니다.

## 스토어 제출 준비 파일

검증일: 2026-12-02, Asia/Seoul.

- [출시 체크리스트](STORE_RELEASE_CHECKLIST.md), 등록 문구, 개인정보처리방침과 지원 안내 초안, 데이터 신고 검토 메모, 심사 안내를 작성했습니다. 공개 운영자 정보와 URL 등은 TODO로 남겼습니다.
- Android `key.properties.example`과 iOS `ExportOptions.example.plist`를 추가했습니다. 실제 키나 인증서는 생성하지 않았습니다. `plutil -lint` 통과, 실제 `key.properties`가 Git 제외 대상임을 확인했습니다.
- `npm run assets:store`로 기존 SVG에서 스토어 이미지를 생성합니다. App Store 아이콘 1024 × 1024, Google Play 아이콘 512 × 512, 그래픽 1024 × 500의 크기와 PNG RGB 색상 유형을 검사했습니다. 생성 과정에서 모든 픽셀의 불투명도를 확인했습니다.
- 그래픽 PNG를 직접 열어 워드마크, 한글 문구와 캐릭터의 표시 및 잘림 여부를 확인했습니다.
- 등록 문구의 제한 길이 8개 항목, 제출 준비 문서 8개의 상대 링크와 금지 문자 검사, 생성 스크립트의 Node.js 구문 검사, `git diff --check`를 통과했습니다.
- 앱 동작과 홈페이지 소스는 수정하지 않았으며 Flutter 테스트와 플랫폼 빌드는 이번 문서 작업에서 다시 실행하지 않았습니다. 실제 스크린샷 촬영, 개인정보 문서 공개 게시 및 인앱 링크 연결, 서명 빌드와 스토어 업로드, 실기기 검증은 수행하지 않았습니다.

## npm 통합 배포 명령

- 루트 `npm run deploy`에서 기존 Pages 워크플로를 요청하고 해당 실행의 성공 또는 실패를 기다리도록 연결했습니다. 소개 홈페이지와 Flutter 웹은 기존 통합 빌드 스크립트로 함께 생성합니다. 로컬 Flutter 설치 없이 GitHub의 빌드 환경을 사용합니다.
- `npm run test:deploy`: Git과 GitHub CLI를 대체한 테스트 9개 통과. 잘못된 저장소와 브랜치, 미커밋 변경, push하지 않은 커밋, 인증 실패, 잘못된 Pages 설정에서 배포 요청을 보내지 않는 것을 확인했습니다. 읽기 전용 사전 검사, 요청한 커밋과 배포 실행의 연결, 원격 빌드 실패 시 종료 코드도 확인했습니다.
- Node.js 구문 검사와 워크플로 YAML 구문 검사 통과. `npm run deploy -- --check`를 실제 실행해 GitHub CLI 미설치 안내를 확인했습니다.
- 이후 공식 GitHub CLI 2.106.0을 Homebrew로 설치했습니다. 사전 검사를 다시 실행해 로그인 필요 안내와 종료 코드 1을 확인했습니다. 현재 환경에서는 `gh auth login`이 필요합니다.
- 실제 GitHub 워크플로 요청, 계정 인증과 Pages 설정 변경, 소스 push와 공개 사이트 갱신은 실행하지 않았습니다. 원격 빌드와 배포 성공을 확인한 결과는 아닙니다. 모의 테스트는 외부 명령을 전부 대체해 실제 배포를 발생시키지 않습니다.

## 확정 브랜드의 앱과 홈페이지 적용

이 절은 로고 적용 후 확인한 결과입니다. 아래 기능 검증 기록은 각각 수행 당시의 범위를 유지합니다.

- 둥글게 보정한 g를 포함한 확정 워드마크를 Flutter 공통 헤더와 홈페이지의 머리말, 사용 예시, 꼬리말에 적용했습니다. 캐릭터는 iOS, Android, 웹 앱 아이콘과 홈페이지 사용 예시 및 파비콘에 적용했습니다.
- 원본 SVG 두 개에서 플랫폼 자산을 생성했습니다. iOS 1024px 아이콘의 PNG가 알파 채널 없는 RGB 형식인 것을 확인했습니다. Android 적응형 전경은 캐릭터가 66dp 안전 원 안에 들어가는지 알파 영역의 최대 반경으로 확인했습니다. 실제 제조사 런처의 마스크 검증을 대체하지 않습니다.
- `flutter analyze`: 문제 없음. `flutter test`: 15개 통과.
- `flutter build web --base-href /PackPing/app/`, `flutter build apk --debug`, `flutter build ios --simulator`, Nuxt `npm run generate`: 모두 통과했습니다. 두 웹 결과를 `dist/`에 다시 조합했습니다.
- 로컬 브라우저에서 소개 홈페이지의 데스크톱 화면과 390px, 320px 너비를 확인했습니다. 워드마크와 캐릭터가 표시되며, 320px에서는 메뉴가 줄바꿈됩니다.
- 홈페이지의 `웹에서 사용하기`로 `/PackPing/app/`에 이동해 새 워드마크를 확인했습니다. 새로고침 후 기존 사원증, 로션과 완료 상태가 유지됐습니다. 서버 로그에서 홈페이지, 브랜드 SVG와 Flutter 헤더 이미지의 GET 200을 확인했습니다.
- iPhone 18 Pro, iOS 27.2 시뮬레이터에 다시 설치하고 Flutter 디버거로 실행했습니다. Device Hub에서 새 헤더, 기존 8개 항목과 3개 완료 상태를 확인했고, 홈 화면의 새 캐릭터 아이콘으로 재진입했습니다. 기존 데이터는 초기화하지 않았습니다.
- 이번 로고 적용 후 Android는 디버그 APK 빌드까지 확인했습니다. 실행 중인 Android 에뮬레이터가 없어 새 아이콘의 런처 화면은 확인하지 않았습니다. iOS와 Android 실기기, 스토어 서명 및 외부 배포는 수행하지 않았습니다.

## 잠금화면 위젯 가독성 개선

- 잠금화면만 3줄에서 2줄로 변경했습니다. 장소와 나머지 개수를 첫 줄에, 이름과 완료 아이콘을 둘째 줄에 표시합니다. 이름을 15pt에서 21pt로 키우고 긴 이름은 최대 20%까지 축소합니다. 홈 화면 위젯의 크기와 표시 개수는 변경하지 않았습니다.
- `flutter build ios --simulator` 통과. 빌드한 Runner.app으로 기존 iPhone 18 Pro 시뮬레이터에 다시 설치하고 실행했습니다.
- Device Hub의 Controls > Lock에서 실제 잠금화면을 열어 첫 미완료 항목이 큰 글자로 표시되고 나머지 `+5개`가 장소 옆에 표시됨을 확인했습니다. 데이터와 완료 상태를 수정하지 않았습니다.
- 밝은 배경, 긴 한국어 이름과 접근성 글자 크기 조합의 실기기 검증은 남아 있습니다.

## 물건과 할 일, 위젯 크기, 알림 테스트

이 절은 아래 이전 검증 기록보다 최신입니다.

- `flutter analyze`: 문제 없음. `flutter test`: 15개 통과. 이전 저장 데이터 호환, 할 일 종류와 등록 횟수 보존, 명시적인 3회 재등록 추천, 웹의 장소별 미완료 미리보기, 모바일 알림 권한 허용과 거부 흐름을 포함합니다. 모바일 권한 흐름 2개는 메서드 채널을 대체한 화면 테스트입니다.
- 별도 Android API 35 에뮬레이터에서 네이티브 테스트 7개 통과. 실제 NotificationManager에 올라온 테스트 알림의 장소, 할 일 문구와 대상 항목을 확인했습니다. 테스트 알림을 보내도 실제 이탈 중복 방지 상태를 소비하지 않고, 위젯에서 완료해도 종류와 등록 횟수를 보존하는 것을 확인했습니다.
- Flutter 웹 빌드와 iOS 시뮬레이터 빌드 통과. 소형 홈 위젯의 실제 표시와 iOS 크기 메뉴에서 소형, 중형, 대형을 선택할 수 있음을 확인했습니다. 각 크기에서 항목을 가득 채운 실기기 화면과 큰 글자 설정 검증은 남아 있습니다.
- Device Hub의 기존 iPhone 18 Pro에서 최신 앱 실행을 확인했습니다. 모두 완료한 장소에는 테스트 보내기 버튼이 나타나지 않았습니다. 미완료 지갑을 잠시 company에 지정해 실제 테스트 버튼을 누르고 `[테스트] company에서 확인할 1개`, `챙기기: 지갑` 시스템 배너를 확인한 뒤 지갑을 원래 장소 없음으로 복원했습니다. 이름과 완료 상태는 유지했습니다.
- 기본 화면의 고정 예시 설명, 장소 선택 안내 문장, `OUT THE DOOR`, `나가기 전 10초`, 목록 위 영문 라벨을 제거했습니다. 테스트 15개가 통과한 뒤 추가한 라벨 부재 확인을 포함해 화면 테스트 4개도 통과했습니다. 등록 기준은 문서와 추천 항목의 툴팁에서 확인할 수 있습니다.
- 최종 Android 화면 통합 테스트 2개 통과. 320 x 640 화면에서 키보드를 닫고 대상이 화면 중앙에 보이도록 테스트를 보완했습니다. 길게 눌러 장소 이동, 완료 취소, 이름과 장소 수정, 수정 창을 열어 둔 동안 바뀐 완료 상태 보존을 확인했습니다. 해당 테스트는 사용자의 기기가 아닌 별도 에뮬레이터에서 데이터를 초기화해 수행했습니다.
- 마지막 웹 빌드, 디버그 APK와 iOS 시뮬레이터 Runner.app 생성도 통과했습니다. 로컬 웹을 새로고침해 설명과 라벨이 제거되고 기존 사원증, 로션과 완료 상태가 유지됨을 확인했습니다.

알림 테스트는 지오펜싱 이벤트나 위치 권한을 발생시키지 않습니다. 실기기에서 실제 경계를 벗어나는 감지, 소리와 물리 진동, 무음과 집중 모드 조합은 아직 확인하지 않았습니다. iOS는 기본 알림음, Android 새 알림 채널은 소리와 두 번 진동 패턴을 요청하며 최종 표시는 사용자의 시스템 설정을 따릅니다. 기존 Android 채널의 사용자 설정은 변경하지 않습니다. 구현 참고: [Apple 전경 알림 처리](https://developer.apple.com/documentation/usernotifications/handling-notifications-and-notification-related-actions), [Android 알림 채널](https://developer.android.com/reference/android/app/NotificationChannel).

## 장소 선택과 목록 UX 추가 검증

아래 결과는 뒤에 있는 초기 구현 기록보다 최신입니다.

- `flutter analyze`: 문제 없음. `flutter test`: 9개 통과. 장소 이동 시 ID, 이름과 완료 상태 보존, 잘못된 목적지 거부를 포함합니다.
- 별도 Android API 35 테스트 에뮬레이터에서 화면 통합 테스트 2개 통과. 권한 없이 빠른 등록, 완료 취소, 장소 이름만 저장, 길게 눌러 장소 이동, 수정 창을 열어 둔 동안 외부에서 완료한 상태 보존을 확인했습니다.
- 현재 위치 화면 통합 테스트 1개 통과. 에뮬레이터에 주입한 서울시청 좌표를 한 번 조회해 장소에 저장했습니다. 실제 GPS 수신 품질과 실기기 권한 안내를 검증한 결과는 아닙니다.
- Android 네이티브 테스트 6개 통과. 13개 미완료 물건 전체를 위젯 목록 데이터로 제공하고 마지막 행의 ID만 완료한 뒤 12개로 갱신되는 것을 확인했습니다. 런처에서 직접 스크롤하고 누르는 시험은 남아 있습니다.
- 브라우저에서 주소 `서울특별시청`을 검색해 실제 결과를 선택하고 카페로 저장했습니다. Photon 서버의 응답과 브라우저 교차 출처 요청을 확인했습니다.
- 브라우저에서 장소 없음의 충전기를 카페 칩으로 드래그해 이동한 뒤 장소별 개수와 이동 안내를 확인했습니다. 모바일 길게 누르기는 Android 통합 테스트에서 확인했습니다.
- 웹 새로고침 후 저장한 물건과 장소가 유지됨을 확인했습니다. 기존 사용자의 브라우저 데이터는 초기화하지 않았습니다.
- Nuxt 정적 생성, Flutter 웹 빌드, Android 디버그 빌드와 iOS 시뮬레이터 빌드를 확인했습니다. 최종 소스에서도 웹 빌드, 디버그 APK와 시뮬레이터 Runner.app 생성이 모두 통과했습니다.
- 통합 산출물을 다시 조합하고 `/PackPing/`, `/PackPing/app/`의 GET 응답 200을 확인했습니다. 기존 사용자의 4173 포트 앱을 새로고침해 저장한 사원증, 로션과 완료 상태가 최신 디자인에서도 유지됨을 화면에서 확인했습니다.

휴대폰은 항상 들고 다니지만 사원증과 충전기를 자주 잊는 20대 사용 흐름으로 등록, 체크, 장소 변경을 점검했습니다. 선택한 장소의 남은 개수가 바로 보이도록 바꾸고, 추천 물건 한 번 등록, 완료 목록 접기, 이동 실행 취소를 적용했습니다. 작은 화면의 키보드에 저장 버튼이 가려지는 문제는 하단 고정 버튼으로 수정했습니다. 위젯은 Android 전체 스크롤 목록과 iOS 크기별 목록으로 보완했습니다. 이 점검은 사용성 리서치 참여자 시험이 아니라 구현자가 정한 사용 흐름의 직접 점검입니다.

위치 권한 거부 시 이름만 등록하는 경로는 유지됩니다. 웹도 현재 위치 버튼을 누른 경우에만 위치 권한을 요청합니다. 웹 주소 검색에는 입력한 주소를 Photon에 전송하며, 모바일 검색에는 운영체제 지오코딩 서비스를 사용합니다. 실제 iPhone과 Android의 백그라운드 이탈, WidgetKit 버튼과 App Group 동시 갱신, 런처 위젯 조작, 스토어 서명은 별도 검증이 필요합니다.

## 환경

최초 `flutter doctor -v`는 Flutter가 없어 실패했습니다. 이후 공식 저장소의 stable Flutter 3.50.1을 임시 설치하고 진단했습니다.

- macOS arm64, Dart 3.14.0
- Flutter: `/tmp/packping-flutter-sdk`
- Android SDK: `/tmp/packping-android-sdk`, Java 17
- Android 에뮬레이터: API 35, Google APIs, arm64
- Node.js 24.19.0, npm 11.17.0, Nuxt 3.21.11, Vue 3.5.46
- 초기 검증 당시 전체 Xcode와 iOS 시뮬레이터 없음. 이후 설치와 실행 결과는 마지막 추가 확인 기록 참고
- 시스템 PATH나 기존 프로젝트의 소스는 변경하지 않음

## 통과한 검사

- `flutter analyze`: 문제 없음
- `flutter test`: 공통 모델과 브라우저 저장소 모의 테스트 5개 통과
- `flutter test integration_test/checklist_flow_test.dart -d emulator-5554`: 실제 Flutter 화면 통합 테스트 1개 통과. Android 위치 권한 없이 물건 등록, 완료, 화면 재생성, 저장 복원, 완료 취소, 장소 이동과 장소 삭제 확인
- `flutter build apk --debug`: 디버그 APK 생성
- Android Gradle `:app:assembleDebug :app:connectedDebugAndroidTest :app:bundleDebug`: 성공, 네이티브 테스트 5개 통과, 디버그 AAB 생성
- Android APK 설치와 MainActivity 실행 성공, 앱 프로세스 유지 확인
- `flutter build web --base-href /PackPing/app/`: 성공
- `npm run generate`: Nuxt 정적 빌드 성공
- `scripts/build_web.sh`: 의존성 설치, 두 프로젝트 빌드, 통합 결과 생성
- `swiftc -frontend -parse`: 앱, 공유 저장소, 위젯과 테스트 Swift 파일의 구문 검사 통과
- `swiftc -module-cache-path /tmp/packping-swift-cache -typecheck ios/Shared/PackStore.swift`: macOS SDK에서 공유 저장소 타입 검사 통과. iOS SDK 타입 검사나 iOS 앱 빌드를 대체하지 않음
- `plutil -lint`: 앱과 위젯 plist, entitlement, Xcode 프로젝트 파일 통과
- Xcode 프로젝트에 Runner, RunnerTests, PackPingWidget 타깃과 공유 소스, 확장 의존성, Embed App Extensions 연결 확인

## 로컬 브라우저 확인

`python3 scripts/preview_web.py`로 실제 프로젝트 경로와 같은 `/PackPing/`, `/PackPing/app/`을 제공했습니다.

1. 홈페이지 진입과 웹에서 사용하기 버튼의 앱 이동 확인
2. Flutter 웹에서 `웹 보관 확인 사원증` 등록, 체크 확인
3. 페이지 새로고침 후 같은 물건과 체크 상태가 유지되는 것을 확인
4. 별도 탭에서 `/PackPing/app/` 직접 접속 후 동일 데이터와 완료 상태 복원 확인
5. 홈페이지 390px 모바일 너비와 1280px 데스크톱 너비 확인, 모바일 가로 넘침 없음
6. 버튼 배경 `rgb(97, 0, 255)`와 Pretendard 글꼴 적용 확인
7. 홈페이지 문서에 Flutter 스크립트 사전 로드 없음 확인
8. Flutter 웹에 위치 권한 및 위젯 설정 버튼이 나타나지 않음 확인

공통 저장 테스트의 브라우저 저장소는 모의 구현이고, 위 브라우저 확인은 실제 브라우저 저장소로 별도 수행했습니다.

## 요청 시나리오와 확인 범위

1. **집의 노트북을 위젯에서 완료한 뒤 집 이탈 시 사원증만 남음**: Android의 실제 CompleteReceiver와 공통 저장소로 완료하고 이탈 처리 함수를 호출하는 네이티브 테스트 통과. 실제 홈 화면 위젯 버튼을 눌러 GPS 경계를 이동하는 실기기 시험은 남음. iOS App Intent와 저장소 테스트 소스는 있으나 Xcode 테스트는 실행하지 못함.
2. **집이 모두 완료됐으면 카페 물건이 남아도 집 알림 없음**: Dart 모델과 Android 네이티브 테스트 통과. 운영체제의 실제 위치 이벤트 수신은 남음.
3. **웹 새로고침 후 유지**: 실제 브라우저에서 물건과 완료 상태 모두 확인.
4. **위치 권한 거부 후 기본 체크리스트 사용**: 위치 권한이 부여되지 않은 Android 에뮬레이터에서 네이티브 테스트와 화면 통합 테스트 통과. 웹은 위치 권한을 요청하지 않음. iPhone의 실제 거부 상태 검증은 남음.
5. **중복 이탈 억제**: Android 저장소에서 EXIT 두 번 중 두 번째는 빈 결과이며, ENTER 후 다시 EXIT하면 재활성화되는 테스트 통과. 실제 GPS 수신 빈도나 경계 진동 시험은 남음.
6. **오래된 앱 저장과 위젯 완료 충돌**: Android 네이티브 버전 비교 테스트 통과. iOS는 파일 잠금과 동일 버전 비교를 구현했으나 별도 프로세스 동시 동작 시험은 남음.

## 실행하지 못했거나 남은 검사

- `flutter build ios --simulator`: 실패. 최종 메시지는 `Application not configured for iOS`. 전체 Xcode가 없어 `xcodebuild`를 통해 타깃의 제품 설정을 읽지 못하는 환경이며, 프로젝트 파일 자체는 존재하고 plist 검사는 통과함. Xcode 설치 후 빌드해야 iOS 타입, 링크, 서명 관련 오류 유무를 확정할 수 있음.
- iOS 앱과 위젯의 실제 App Group 공유, 잠금화면 App Intent, 위젯 새로고침
- Android 실제 홈 화면 위젯 렌더링, 위젯 클릭과 알림 클릭 후 앱 반영. 현재는 수신기와 저장소를 네이티브 테스트로 검증
- iOS와 Android의 백그라운드 실제 이동, 기기 잠금, 절전, 앱 강제 종료 및 재부팅 후 위치 감시
- 실제 위치와 알림 권한 거부 또는 철회 후 시스템 설정에서 다시 허용하는 흐름
- 실제 iPhone과 Android 제조사별 알림 미리보기, 잠금화면 표시 설정
- Apple Developer, App Group 프로비저닝, TestFlight 업로드
- Android 업로드 키로 서명한 릴리스 AAB와 Play Console 내부 테스트
- `flutter build appbundle --release`: 업로드 키가 없어 의도한 안내 문구와 함께 중단되는 것을 확인. 제출용 빌드 성공을 확인한 것은 아님
- 외부 GitHub Pages 배포와 스토어 심사 제출

## 의존성 점검

`npm audit fix`를 실행했으나 Nuxt 3.21.11의 도구 체인에 moderate 8건이 남았습니다. 현재 배포 결과는 정적 파일이며 Nitro 서버를 운영하지 않습니다. 출시 전 Nuxt 3 지원 패치 여부를 다시 확인해야 합니다. 사용자 요구 범위를 유지하기 위해 Nuxt 4로 강제 변경하지 않았습니다.

## 구현 참고

- [Flutter 설치와 SDK](https://docs.flutter.dev/install/manual)
- [Android 지오펜싱](https://developer.android.com/develop/sensors-and-location/location/geofencing)
- [Android 백그라운드 위치 권한](https://developer.android.com/develop/sensors-and-location/location/permissions/background)
- [Apple 대화형 위젯](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [Apple 영역 감시](https://developer.apple.com/documentation/corelocation/monitoring-the-user-s-proximity-to-geographic-regions)

## Xcode 설치 후 추가 확인

- Xcode 27.2와 iOS 27.2 런타임 설치를 확인했고 iPhone 18 Pro 시뮬레이터를 부팅했습니다.
- 첫 실제 빌드에서 위젯 PRODUCT_NAME 누락으로 확장 출력 경로가 비는 문제가 발견되어 모든 위젯 구성에 `$(TARGET_NAME)`을 지정했습니다.
- 재시도 시 위젯 출력 충돌은 사라졌으나 `objective_c` 네이티브 빌드 훅이 iOS SDK 경로를 찾지 못해 중단됐습니다. 기본 개발 도구는 아직 `/Library/Developer/CommandLineTools`입니다.
- 빌드 명령의 `DEVELOPER_DIR` 지정만으로는 격리된 네이티브 빌드 훅에 설정이 전달되지 않았습니다. 관리자 인증이 필요한 `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`를 사용자에게 안내했습니다.
- 이 단계까지는 iOS 실행에 도달하지 못했습니다. 아래 Xcode 선택 완료 후 결과로 갱신했습니다.

## Xcode 선택 완료 후 iOS 실행 성공

- 사용자가 활성 개발 도구를 `/Applications/Xcode.app/Contents/Developer`로 변경한 것을 확인했습니다.
- `flutter build ios --simulator`: 성공, `build/ios/iphonesimulator/Runner.app` 생성. 위젯 확장 `PlugIns/PackPingWidget.appex` 포함 확인.
- iPhone 18 Pro, iOS 27.2 시뮬레이터에 앱 설치 성공.
- `flutter run -d 07719C90-C007-4F67-B158-FF9063411A19`: Flutter 디버그 서비스 연결과 앱 실행 성공.
- Xcode > Open Developer Tool > Device Hub 화면에서 PackPing 제목, 빠른 등록 입력창, 장소 없음 목록, 권한 상태 및 위젯 안내 표시를 직접 확인했습니다.
- 첫 `simctl launch`만으로 실행했을 때 빈 화면에 머물렀고, Flutter 디버거를 함께 연결한 후 정상 화면을 확인했습니다. 개발용 실행은 `flutter run`을 사용합니다.
- iOS에서 실제 물건 등록과 복원, 위젯 버튼의 App Intent, 백그라운드 지오펜싱과 실기기 서명까지 검증한 것은 아닙니다. 시뮬레이터 화면은 영역 감시 미지원 상태로 표시됐습니다.
