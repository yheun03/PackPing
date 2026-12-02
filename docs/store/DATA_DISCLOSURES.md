# 개인정보와 데이터 보안 신고 검토

작성 기준: 2026-12-02. 아래 내용은 소스 기준 검토 메모이며 콘솔의 최종 답변이 아닙니다. 최종 서명 빌드와 SDK의 처리 조건을 확인한 후 제출합니다.

## 확인한 처리 경로

- `lib/models/checklist.dart`: 항목 이름, 종류, 완료 상태, 등록 횟수, 장소 이름과 좌표 등 저장
- `ios/Shared/PackStore.swift`: 앱과 위젯이 App Group 파일 공유. 자체 체크리스트 서버 전송 없음
- `android/app/src/main/`: SharedPreferences 저장, Google Play services 위치 감시, 시스템 알림
- `lib/platform/place_lookup.dart`: 현재 위치를 명시적 버튼으로 한 번 조회. 모바일 주소 검색과 역지오코딩은 운영체제 서비스, 웹 주소 검색은 Photon HTTP 요청
- `pubspec.yaml`: geocoding, geolocator, http, shared_preferences 등 사용. 광고, 분석 또는 로그인 SDK 의존성 없음

## Apple App Privacy

기기에만 저장하고 외부로 보내지 않는 항목과 장소 데이터는 Apple의 수집 정의와 구분해서 판단합니다. Apple은 기기 안에서만 처리한 데이터를 수집 신고 대상에서 제외한다고 안내합니다. 다만 앱의 주소 검색과 SDK 경로까지 모두 기기 안에서 끝난다는 뜻은 아닙니다.

제출 전 확인할 내용:

- [ ] Apple 서비스가 처리하는 데이터와 개발자 및 제3자 SDK가 수집하는 데이터를 공식 지침에 따라 구분
- [ ] 지오코딩 검색어, 좌표, 기기 정보의 외부 전송과 요청 이후 보관 여부 확인
- [ ] 릴리스에 추가된 SDK의 분석, 진단, 식별자 수집 여부 확인
- [ ] 사용자 추적 및 광고 식별자 사용 여부 확인. 현재 소스에는 구현 없음
- [ ] 아카이브 개인정보 보고서에서 앱과 각 SDK의 manifest 및 필수 사유 API 검토

현재 프로젝트에 앱 자체 `PrivacyInfo.xcprivacy`는 없습니다. 파일 존재 여부만으로 제출 가능 여부를 판단하지 않습니다. SDK가 포함한 manifest와 앱 자체의 실제 필수 사유 API를 함께 확인하고, 필요할 때 정확한 사유를 선언합니다. App Privacy 응답과 manifest는 별개이며 서로 대체하지 않습니다.

## Google Play Data safety

기기 안에서만 처리하는 항목과 장소는 수집 범위에서 제외될 수 있습니다. 그러나 자체 서버가 없어도 SDK나 외부 서비스로 전송하면 검토 대상입니다.

- [ ] Google Play services Location 및 기기의 지오코더 제공자 데이터 처리 자료 검토
- [ ] 검색어 및 위치를 기기 밖으로 보내는 경로를 실제 Android 빌드에서 확인
- [ ] 위치, 앱 활동의 검색 기록, 진단과 식별자 등 콘솔 데이터 유형과 대조
- [ ] 수집과 공유를 구분하고, 임시 처리 및 공유 예외에 해당하는지 근거 기록
- [ ] 전송 중 암호화, 삭제 요청 등 질문에 모든 전송 경로를 확인한 뒤 응답
- [ ] 현재 계정 생성 기능 없음 확인. 계정 삭제 요구와 로컬 데이터 삭제 기능을 구분
- [ ] 위치 권한 고지, 공개 개인정보처리방침, 실제 처리, Data safety가 일치

## 미확정 항목 기록

- 제출 버전과 커밋: TODO
- SDK 버전 및 제공사 처리 자료: TODO
- 실제 요청과 수신처 확인 결과: TODO
- 외부 처리, 보관 및 공유 판단 근거: TODO
- 최종 Apple 답변: TODO
- 최종 Google 답변: TODO
- 작성자와 확인일: TODO

## 근거

- [Apple App Privacy의 기기 내 처리 및 Apple 서비스 안내](https://developer.apple.com/app-store/app-privacy-details/)
- [Apple 필수 사유 API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [Google 수집과 공유의 정의 및 예외](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- [Google Play services SDK 데이터 공개 안내](https://developers.google.com/android/guides/play-data-disclosure)
