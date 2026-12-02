# 심사 담당자 안내

제출 전 TODO를 채우고 실제 제출 빌드로 아래 순서를 확인합니다. 운영자 연락처는 각 콘솔의 심사 연락처에도 별도로 입력하세요.

- 심사 연락처: TODO_REVIEW_CONTACT
- 제출 버전과 빌드: TODO_REVIEW_BUILD
- 개인정보 URL: TODO_PRIVACY_POLICY_URL
- 지원 URL: TODO_SUPPORT_URL

## App Store Review Notes 초안

PackPing is a place-based checklist for belongings and tasks. No account, sign-in, purchase, or review credentials are required.

To test the checklist, add an item or task, assign a place, mark it complete, then reopen the app. The state is stored locally and is not reset at midnight. Home Screen and Lock Screen widgets use the app's App Group storage. Completing an item in a widget updates that item in the app.

Location is optional for the basic checklist. To test place-exit reminders, create a place with a location, enable its exit reminder, and grant the requested location and notification permissions. Background location detects leaving that place while the app is not in use. Only unfinished items for the departed place are included in the notification. Detection depends on operating system conditions and may be delayed.

The in-app notification test requests a local notification after about three seconds without requiring movement or location permission. It does not test a real geofence transition. A place needs an unfinished item for this test.

Address lookup uses operating system geocoding services. Checklist data is stored on the device; there is no account-based synchronization. The settings screen includes a delete-all-data action.

## Google Play 백그라운드 위치 신고 메모

콘솔에는 아래 한국어 문구를 사용하거나 요구 언어에 맞게 번역합니다.

### 위치가 필요한 핵심 기능

사용자가 지정한 장소를 떠날 때 해당 장소에 남아 있는 미완료 물건과 할 일을 알려주는 장소 이탈 알림입니다. 출발 전에 확인하지 못한 항목을 사용자가 이동하는 상황에서 확인하도록 돕습니다.

### 백그라운드 권한이 필요한 이유

이탈은 사용자가 앱을 보고 있지 않을 때도 발생합니다. 전경에서만 위치를 사용할 경우 앱을 닫거나 화면을 잠근 채 장소를 떠나는 핵심 상황을 감지할 수 없습니다. 사용자가 위치가 있는 장소의 알림을 켠 경우에만 감시하며, 권한을 거부해도 기본 체크리스트는 사용할 수 있습니다. Google Play services가 필요합니다.

### 앱 고지 검증

현재 고지 위치는 홈 화면의 장소 이탈 알림 설정 흐름입니다. 고지에는 백그라운드 위치와 미완료 물건 알림 목적이 표시됩니다. 실제 제출 기기에서 고지가 운영체제 권한 요청보다 먼저 나타나는지, 앱이 닫히거나 사용하지 않을 때의 위치 이용이 분명한지 확인하세요. 부족한 문구는 제출 전에 앱에 반영합니다. 개인정보처리방침에만 적는 것으로 대체하지 않습니다.

### 심사 동영상 촬영 순서

1. 새 테스트 설치에서 미완료 항목이 있는 장소를 생성합니다. 실제 집 주소 대신 테스트 장소를 사용합니다.
2. 위치 알림을 켜고 앱 안 고지, 사용자 동의, 위치 권한과 백그라운드 허용 흐름을 보여줍니다.
3. 앱을 백그라운드로 보내고 실제 테스트 장소의 경계를 벗어납니다.
4. 해당 장소의 미완료 항목만 담긴 시스템 알림과 앱으로 복귀하는 장면을 보여줍니다.
5. 제출 콘솔이 요구하는 형식으로 로그인 없이 볼 수 있는 동영상 URL을 제공하고 접근 여부를 확인합니다.

인앱 테스트 알림만 촬영하면 실제 백그라운드 위치 기능을 증명하지 못합니다. 동영상에는 집 주소, 실명, 실제 개인 목록이 노출되지 않게 합니다.

- 동영상 URL: TODO_BACKGROUND_LOCATION_VIDEO_URL
- 촬영 기기, OS, 빌드와 날짜: TODO
- 실제 이탈 결과 및 제한 사항: TODO

## 심사 제출 전

- [ ] 로그인 없이 재현할 수 있음
- [ ] iOS와 Android에 각각 맞는 위젯 기능만 소개
- [ ] 공개 정책, 지원 페이지와 동영상이 심사 환경에서 열림
- [ ] 백그라운드 위치 기능의 필요성 및 권한 고지 검증 완료
- [ ] 모든 TODO를 실제 정보로 바꾸고 관계없는 초안 안내는 콘솔에 붙여넣지 않음

공식 안내: [Google 백그라운드 위치 권한 심사](https://support.google.com/googleplay/android-developer/answer/9799150?hl=en)
