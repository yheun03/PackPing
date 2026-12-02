# PackPing 스토어 출시 체크리스트

작성 기준: 2026-12-02, Asia/Seoul. 체크는 근거를 확인한 항목만 완료로 바꿉니다. 문서 준비는 심사 승인이나 배포 완료를 뜻하지 않습니다.

## 현재 기준

- 앱: Flutter, 표시 이름 `PackPing`, 버전 `0.1.0+1`
- iOS: `com.packping.packPing`, 위젯 `com.packping.packPing.widget`, App Group `group.com.packping.packPing`, 최소 iOS 17
- Android: `com.packping.pack_ping`, 최소 API 26, target SDK는 Flutter SDK 기본값 사용
- 로그인, 자체 서버, 광고, 결제 구현 없음. 모바일 위젯과 선택적 백그라운드 위치 알림 제공
- 기존 테스트 결과는 [검증 기록](VALIDATION.md) 참고. 이전 디버그 빌드와 시뮬레이터 성공을 제출용 빌드 성공으로 간주하지 않음

## 준비된 저장소 파일

- [x] 출시 체크리스트와 콘솔 입력용 한국어 문구 초안
- [x] 개인정보처리방침 및 지원 안내 초안. 운영자 정보와 게시 URL은 미확정
- [x] 데이터 신고 검토 메모와 심사 안내, 동영상 촬영 순서
- [x] 비밀 값이 없는 Android 및 iOS 서명 설정 예제
- [x] App Store 아이콘 사본, Google Play 아이콘 및 그래픽, 재생성 명령과 캡처 안내

## 1. 운영자와 계정

- [ ] Apple Developer와 Google Play Console 가입, 본인 또는 사업자 확인, 계약 완료
- [ ] 두 스토어 개발자 표시 이름, 공개 연락처, 지원 이메일 확정
- [ ] 앱 식별자 소유권 확인. 첫 업로드 전 최종 확정
- [ ] 출시 국가, 가격, 출시일, 수동 출시 여부 결정
- [ ] EU 배포 시 사업자 여부 등 각 콘솔의 지역별 정보 작성
- [ ] 콘텐츠 등급과 대상 연령 설문을 실제 기능에 맞게 완료

## 2. 공개 문서와 개인정보

- [ ] [개인정보처리방침 초안](store/PRIVACY_POLICY.ko.md)의 `TODO`를 채우고 운영 방식 검토
- [ ] [지원 안내 초안](store/SUPPORT.ko.md)에 실제 문의처 작성
- [ ] 두 문서를 로그인 없이 열리는 HTTPS 웹 페이지로 게시하고 실제 URL 기록
- [ ] 앱 안에서 개인정보처리방침을 쉽게 열 수 있는 경로 추가 및 확인. 현재 설정 화면에 전용 링크 없음
- [ ] 스토어의 개인정보 URL, 지원 URL, 연락처에 위 정보를 입력
- [ ] [데이터 신고 검토](store/DATA_DISCLOSURES.md)를 바탕으로 Apple App Privacy와 Play Data safety 작성
- [ ] 실제 릴리스 의존성과 네트워크 요청, SDK 제공사 자료를 확인한 뒤 데이터 수집 여부 확정
- [ ] 필수 사유 API와 SDK PrivacyInfo.xcprivacy를 Xcode 아카이브의 개인정보 보고서에서 확인. 누락 시 실제 API 용도에 맞는 사유 추가
- [ ] 위치 권한 요청 직전 앱 안의 고지와 동의를 확인하고 공개 문서 및 콘솔 신고와 일치시킴
- [ ] 설정의 모든 데이터 삭제로 항목, 장소, 감시, 알림을 지우는지 실기기 확인

서명 설정과 키 보관 방법은 [서명 안내](store/SIGNING.md)를 참고합니다.

## 3. App Store 빌드와 제출

- [ ] Runner와 PackPingWidget의 Team, 인증서, 프로비저닝 설정
- [ ] App Group을 Apple Developer에 등록하고 두 타깃 모두 연결
- [ ] pubspec 버전과 위젯 MARKETING_VERSION, CURRENT_PROJECT_VERSION을 일치시킴
- [ ] 제출 시점 SDK 기준 재확인. 확인한 공식 안내는 2026-04-28부터 Xcode 26 이상 및 iOS 26 SDK 이상 요구
- [ ] Flutter 분석, 공통 테스트, 새 시뮬레이터의 RunnerTests 실행
- [ ] 실제 iPhone과 지원 iPad에서 아래 실기기 항목 확인
- [ ] 암호화 사용 여부와 수출 규정 질문을 실제 앱 및 SDK에 맞게 답변. 면제 여부를 임의로 확정하지 않음
- [ ] 아래 명령으로 서명한 IPA 생성 후 Xcode Organizer의 Validate App 확인
- [ ] 아카이브 안 앱과 위젯의 버전, entitlement, 아이콘, 개인정보 보고서 검토
- [ ] App Store Connect 업로드 후 처리 오류 해결, TestFlight 설치 검증
- [ ] [스토어 문구](store/LISTING.ko.md), [심사 안내](store/REVIEW_NOTES.md), 실제 스크린샷 등록
- [ ] 심사 연락처 작성, 빌드 선택, 개인정보와 등급 설문 완료 후 심사 제출

```sh
cd apps/pack_ping
flutter pub get
flutter analyze
flutter test
flutter build ipa --release
# build/ios/archive/Runner.xcarchive
# build/ios/ipa/
```

자동 서명 내보내기 예제는 [ExportOptions.example.plist](../apps/pack_ping/ios/ExportOptions.example.plist)를 참고합니다. 인증서와 계정 설정은 별도입니다.

## 4. Google Play 빌드와 제출

- [ ] 업로드 키를 저장소 밖에 생성하고 안전한 별도 위치에 백업
- [ ] [key.properties.example](../apps/pack_ping/android/key.properties.example)을 로컬 `key.properties`로 복사해 실제 값 입력
- [ ] versionCode를 이전 업로드보다 높게 설정
- [ ] 최종 AAB의 targetSdk 확인. 확인한 공식 안내는 2026-08-31부터 신규 모바일 앱에 API 36 이상 요구. Flutter 기본값만 보고 충족으로 판단하지 않음
- [ ] API 36 이상 대상 OS 동작과 네이티브 라이브러리의 16KB 페이지 크기 호환 확인
- [ ] 아래 명령으로 업로드 키 서명 AAB 생성. 디버그 AAB로 대체하지 않음
- [ ] Play App Signing 설정 후 내부 테스트 트랙 업로드, Play가 배포한 빌드 설치
- [ ] 백그라운드 위치 권한 선언과 [심사 동영상](store/REVIEW_NOTES.md) 준비
- [ ] 앱 액세스: 로그인 없이 전체 기능을 사용할 수 있다고 설명
- [ ] 광고 여부, 대상 연령, 콘텐츠 등급, 데이터 보안, 개인정보 URL 등 앱 콘텐츠 작성
- [ ] 계정에 비공개 테스트 요건이 적용되면 12명 이상이 14일 연속 참여하는 비공개 테스트와 프로덕션 액세스 신청 완료. 내부 테스트로 대체하지 않음
- [ ] [스토어 문구](store/LISTING.ko.md), 512px 아이콘, 1024 × 500 그래픽, 실제 휴대전화 스크린샷 등록
- [ ] 사전 출시 보고서의 충돌, ANR, 접근성 문제 검토 후 프로덕션 심사 제출

```sh
cd apps/pack_ping
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
# build/app/outputs/bundle/release/app-release.aab
```

## 5. 실기기 출시 차단 검사

각 결과에 기기, OS, 빌드, 날짜와 증거를 기록합니다. 사용자 데이터가 없는 테스트 기기를 사용합니다.

- [ ] 신규 설치 후 물건과 할 일 등록, 수정, 장소 이동, 완료, 완료 취소, 재실행 후 보존
- [ ] 이전 버전에서 업데이트 후 항목과 완료 상태 보존
- [ ] 위치와 알림을 모두 거부해도 기본 체크리스트 사용 가능
- [ ] 위치 사용 중 허용, 항상 허용, 정확한 위치 끄기, 권한 철회와 재허용
- [ ] 앱 안의 알림 테스트, 시스템 알림 탭과 완료 액션 반영
- [ ] 위치가 있는 장소를 실제로 벗어나면 그 장소의 미완료 항목만 알림
- [ ] 모두 완료한 장소, 중복 EXIT, 재진입 후 재이탈 시 알림 규칙 확인
- [ ] 잠금, 백그라운드, 앱 강제 종료, 절전, 재부팅 조건별 동작과 제한 기록
- [ ] iOS 잠금화면 및 소형, 중형, 대형 위젯과 앱 간 완료 상태 공유
- [ ] Android 런처 위젯 스크롤, 크기 변경, 완료, 재부팅 후 감시 복원
- [ ] 큰 글자, 긴 한국어 이름, 작은 화면, VoiceOver와 TalkBack 기본 조작
- [ ] 모든 데이터 삭제 후 앱, 위젯, 알림과 위치 감시가 함께 정리됨

## 6. 이미지와 공개 후 확인

- [ ] [이미지 촬영 안내](store/assets/README.md)에 따라 제출할 실제 화면 캡처
- [ ] 웹 소개 페이지의 임시 캡처를 스토어 이미지로 사용하지 않음
- [ ] 모든 `TODO` 제거, 문서와 실제 빌드의 기능 일치 확인
- [ ] 수동 출시를 선택했다면 승인 후 콘솔에서 출시 실행
- [ ] 양쪽 스토어 공개 주소와 신규 설치 확인
- [ ] `website/config/links.ts`에 실제 스토어 주소 입력, 홈페이지 빌드와 배포
- [ ] 크래시, ANR, 문의와 권한 관련 심사 피드백 확인

## 출시 기록

- 제출 버전과 빌드: TODO
- 제출 커밋: TODO
- 개인정보 URL / 지원 URL: TODO
- iOS 검증 기기와 결과: TODO
- Android 검증 기기와 결과: TODO
- TestFlight / Play 테스트 증거: TODO
- 심사 제출일과 결과: TODO
- 공개 스토어 주소: TODO

## 공식 근거

요구사항은 바뀔 수 있으므로 제출일에 다시 확인합니다.

- [Apple SDK 최소 요건](https://developer.apple.com/news/upcoming-requirements/?id=04282026a)
- [Apple App Privacy](https://developer.apple.com/app-store/app-privacy-details/)
- [Apple 필수 사유 API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [Apple 스크린샷 규격](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- [Google target API 요건](https://developer.android.com/google/play/requirements/target-sdk)
- [Android 16KB 페이지 크기](https://developer.android.com/guide/practices/page-sizes)
- [Google 백그라운드 위치 심사](https://support.google.com/googleplay/android-developer/answer/9799150?hl=en)
- [Google Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- [Google 신규 개인 계정 테스트](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Google 스토어 이미지 규격](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en)
