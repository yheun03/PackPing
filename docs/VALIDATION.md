# PackPing 검증 기록

검증일: 2026-11-30, Asia/Seoul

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
