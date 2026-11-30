# PackPing Flutter 앱

iOS, Android, 웹에서 화면과 준비물 모델을 공유합니다. 실행, 빌드, 위젯 서명과 출시 준비 절차는 [루트 README](../../README.md)를 참고하세요.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

iOS는 17 이상, Android는 API 26 이상이 대상입니다. 모바일 위젯과 위치 이탈 알림은 네이티브 코드로 분리하고 웹에서는 해당 UI를 표시하지 않습니다.
