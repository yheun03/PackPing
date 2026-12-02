# 제출용 서명 설정

이 예제는 인증서나 키를 생성하지 않습니다. 콘솔 식별자와 Team을 먼저 확정하세요. 실제 비밀번호와 인증서, 키는 Git에 넣지 않습니다. 기존 앱 식별자를 바꾸면 저장소의 App Group, entitlement, 네이티브 상수도 함께 검토해야 합니다.

## Android

프로젝트 루트에서 설정 파일만 복사합니다.

```sh
cp apps/pack_ping/android/key.properties.example apps/pack_ping/android/key.properties
```

업로드 키는 저장소 밖에 생성합니다. 비밀번호를 명령행 인수로 쓰지 않고 프롬프트에서 입력합니다.

```sh
keytool -genkeypair -v -keystore /안전한/경로/packping-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`key.properties`의 TODO를 키의 실제 절대 경로와 비밀번호로 교체하세요. 기존 Gradle 설정은 이 파일로 릴리스에 서명하고, 파일이 없으면 릴리스 빌드를 중단합니다. 업로드 키와 비밀번호를 안전한 별도 위치에 백업하세요. Play App Signing의 앱 서명 키와 로컬 업로드 키는 역할이 다릅니다.

```sh
cd apps/pack_ping
flutter build appbundle --release
```

`build/app/outputs/bundle/release/app-release.aab`를 Play Console 내부 테스트에 업로드해 설치를 확인합니다. 서명 정보는 아래 명령으로 확인할 수 있습니다. 검증 성공만으로 Play 심사나 배포 성공을 뜻하지 않습니다.

```sh
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
```

## iOS

Xcode에서 `ios/Runner.xcworkspace`를 엽니다. Runner와 PackPingWidget 모두 실제 Team으로 서명하고 App Group `group.com.packping.packPing`을 등록 및 연결합니다. 두 타깃의 Bundle ID에 맞는 프로비저닝이 필요합니다.

기본 Xcode 서명 설정으로 빌드하려면:

```sh
cd apps/pack_ping
flutter build ipa --release
```

명시적인 내보내기 설정이 필요하면 저장소의 `ios/ExportOptions.example.plist`를 저장소 밖으로 복사하고 TODO_APPLE_TEAM_ID를 실제 Team ID로 바꿉니다. 자동 서명을 사용하는 예제이므로 수동 프로비저닝 환경은 Xcode Organizer에서 해당 계정의 설정을 내보내 사용하세요.

```sh
flutter build ipa --release --export-options-plist=/안전한/경로/ExportOptions.plist
```

Xcode Organizer에서 Validate App 후 업로드하고 TestFlight가 처리한 빌드로 확인합니다. `--no-codesign` 또는 시뮬레이터 산출물은 제출용 IPA가 아닙니다. Flutter의 버전만 바꾸면 위젯 버전은 바뀌지 않으므로 위젯의 세 빌드 구성도 함께 맞추세요.

## 저장소 제외 확인

루트 `.gitignore`는 `key.properties`, `*.jks`, `*.keystore`, `*.p12`, `*.p8`, `*.mobileprovision`을 제외합니다. 예제 파일 두 개에는 실제 비밀이 없어 커밋합니다. Git에서 제외됐다는 사실은 안전한 백업이나 접근 통제를 대신하지 않습니다.
