import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pack_ping/app.dart';
import 'package:pack_ping/models/checklist.dart';
import 'package:pack_ping/storage/checklist_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mobileChannel, null);
  });
  Future<void> screen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
  }

  Checklist fixture() => Checklist(
    places: [
      const Place(id: 'home', name: '집'),
      const Place(id: 'cafe', name: '카페'),
    ],
    items: [
      const PackingItem(
        id: 'window',
        name: '창문 닫기',
        placeId: 'home',
        kind: ItemKind.action,
      ),
      const PackingItem(id: 'badge', name: '사원증', placeId: 'home', done: true),
      const PackingItem(id: 'charger', name: '충전기', placeId: 'cafe'),
    ],
  );
  testWidgets('장식 문구 없이 물건 예시를 표시하고 할 일을 빠르게 등록한다', (tester) async {
    await screen(tester);
    expect(find.text('고정 예시예요. 사용 기록으로 추천한 항목은 아니에요.'), findsNothing);
    expect(find.text('OUT THE DOOR'), findsNothing);
    expect(find.text('MY EVERYDAY CHECK'), findsNothing);
    expect(find.text('사원증'), findsOneWidget);
    await tester.tap(find.text('할 일'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '창문 닫기');
    await tester.tap(find.byTooltip('물건 추가'));
    await tester.pumpAndSettle();
    final item = (await ChecklistStore().read()).items.single;
    expect(item.isAction, true);
    expect(item.name, '창문 닫기');
    expect(item.done, false);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  testWidgets('웹 알림 미리보기는 해당 장소의 미완료 할 일만 보여준다', (tester) async {
    await ChecklistStore().update((s) {
      s.items.addAll(fixture().items);
      s.places.addAll(fixture().places);
    });
    await screen(tester);
    await tester.tap(find.text('이탈 알림 미리보기').first);
    await tester.pumpAndSettle();
    expect(find.text('집 이탈 알림 미리보기'), findsOneWidget);
    expect(find.text('할 일 1개: 창문 닫기'), findsOneWidget);
    expect(find.text('챙기기: 사원증'), findsNothing);
    expect(find.text('챙기기: 충전기'), findsNothing);
    expect(find.text('테스트 보내기'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  testWidgets('알림 미리보기는 같은 종류를 묶고 완료 항목과 다른 장소를 제외한다', (tester) async {
    await ChecklistStore().update((s) {
      s.places.addAll(fixture().places);
      s.items.addAll(fixture().items);
      s.items.addAll([
        const PackingItem(id: 'wallet', name: '지갑', placeId: 'home'),
        const PackingItem(id: 'keys', name: '열쇠', placeId: 'home'),
      ]);
    });
    await screen(tester);
    await tester.tap(find.text('이탈 알림 미리보기').first);
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('집에서 확인할 3개')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('챙길 물건 2개: 지갑, 열쇠')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('할 일 1개: 창문 닫기')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.textContaining('사원증')),
      findsNothing,
    );
    expect(
      find.descendant(of: dialog, matching: find.textContaining('충전기')),
      findsNothing,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  for (final allowed in [true, false]) {
    testWidgets('모바일 알림 테스트는 위치 권한 없이 알림 권한만 확인한다 $allowed', (tester) async {
      final state = fixture();
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mobileChannel, (call) async {
            calls.add(call);
            switch (call.method) {
              case 'read':
                return jsonEncode(state.toJson());
              case 'status':
                return '위치 항상 허용: 꺼짐';
              case 'notificationPermission':
                return allowed;
              case 'testNotification':
                return '약 3초 후 테스트 알림이 도착해요.';
              default:
                throw StateError('예상하지 못한 호출 ${call.method}');
            }
          });
      await screen(tester);
      await tester.tap(find.text('이탈 알림 테스트').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('테스트 보내기'));
      await tester.pumpAndSettle();
      expect(
        calls.where((c) => c.method == 'notificationPermission').length,
        1,
      );
      final sends = calls.where((c) => c.method == 'testNotification').toList();
      expect(sends.length, allowed ? 1 : 0);
      if (allowed) expect(sends.single.arguments['placeId'], 'home');
      expect(
        calls.any((c) => c.method == 'permissions' || c.method == 'save'),
        false,
      );
      expect(state.pending('home').single.name, '창문 닫기');
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
