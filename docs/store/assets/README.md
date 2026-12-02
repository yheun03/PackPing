# 스토어 이미지

## 생성한 파일

- `app-store-icon-1024.png`: 1024 × 1024, RGB, 투명도 없는 App Store 아이콘 사본. iOS 앱에 포함되는 아이콘은 기존 AppIcon 카탈로그에서 관리합니다.
- `google-play-icon-512.png`: 512 × 512, RGB, 투명도 없는 Google Play 등록용 아이콘. 런처 적응형 전경 파일과 구분합니다.
- `google-play-feature-1024x500.png`: 1024 × 500, RGB, Google Play 그래픽 이미지. 확정 워드마크와 캐릭터를 재사용했습니다.
- `google-play-feature.svg`: 같은 그래픽의 벡터 결과. 수정은 생성 스크립트에서 합니다.

로고 원본은 `assets/brand/`의 SVG입니다. 새 캐릭터나 로고를 만들지 않습니다. 생성 도구는 홈페이지에 이미 설치된 resvg와 pngjs, 앱의 Pretendard 폰트를 사용합니다. 폰트 라이선스는 `apps/pack_ping/assets/fonts/OFL.txt`를 참고하세요.

```sh
# 저장소 루트에서 실행
npm --prefix website ci
npm run assets:store
```

위 명령은 이 폴더의 네 생성 파일만 갱신하며 앱 아이콘이나 홈페이지를 바꾸지 않습니다. PNG는 제출 가능한 규격으로 내보냈지만 최종 스토어 검토 및 승인을 완료한 것은 아닙니다.

## 실제 스크린샷 촬영

실제 제출 빌드에서 테스트용 데이터를 사용하세요. 웹 홈페이지의 `public/screens/` 이미지는 임시 화면이므로 제출에 사용하지 않습니다. 현재 이 폴더에 실제 화면 캡처는 포함하지 않았습니다.

권장 촬영 순서:

1. `01-checklist.png`: 집, 회사, 카페와 물건 및 할 일이 보이는 목록
2. `02-place.png`: 장소 위치와 이탈 알림 설정. 실제 집 주소 대신 공개된 테스트 장소 사용
3. `03-complete.png`: 완료한 항목과 남은 항목이 구분된 목록
4. `04-widget.png`: 해당 플랫폼에서 지원하는 실제 위젯
5. `05-exit-reminder.png`: 실제로 경계를 벗어난 뒤 받은 알림. 인앱 테스트 알림을 실제 이탈 알림처럼 소개하지 않음

App Store는 제출 콘솔에서 요구하는 iPhone 및 iPad 디스플레이 슬롯과 픽셀 규격을 확인해 촬영합니다. 현재 프로젝트는 iPad도 대상으로 하므로 iPad 화면을 누락하지 마세요. 업로드 가능한 장수는 디스플레이 크기별 1~10장이며 모든 실제 지원 기능을 정확히 보여줘야 합니다.

Google Play는 휴대전화 스크린샷을 최소 2장 준비합니다. 권장 작업 크기는 세로 1080 × 1920이며, PNG 또는 JPEG를 사용하고 각 변 320~3840px, 긴 변은 짧은 변의 두 배 이내인지 확인합니다. 가로와 세로 사진을 임의로 늘리거나 다른 플랫폼의 UI를 섞지 마세요. 태블릿 등에 배포한다면 해당 기기에서의 화면과 콘솔 자산 요건도 검토합니다.

파일은 실제 캡처 후 `ios/iphone/`, `ios/ipad/`, `android/phone/` 폴더에 저장해 관리할 수 있습니다. 촬영한 기기, OS, 버전과 빌드 번호를 아래 기록에 남기세요.

- 촬영 기기와 OS: TODO
- 앱 버전, 빌드와 커밋: TODO
- 촬영일 및 최종 선택 파일: TODO

## 공식 규격

- [Apple 스크린샷 규격](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- [Google Play 아이콘과 그래픽 및 스크린샷](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en)
