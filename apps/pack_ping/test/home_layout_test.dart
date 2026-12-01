import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pack_ping/app.dart';
import 'package:pack_ping/models/checklist.dart';
import 'package:pack_ping/storage/checklist_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> screen(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('너비 $width 에서 종류 탭과 입력창의 폭과 높이가 맞는다', (tester) async {
      await screen(tester, width);
      final tabs = tester.getSize(
        find.byKey(const ValueKey('quick-kind-tabs')),
      );
      final input = tester.getSize(
        find.byKey(const ValueKey('quick-name-input')),
      );
      expect(tabs.width, input.width);
      expect(tabs.height, greaterThanOrEqualTo(56));
      final segment = find
          .descendant(
            of: find.byKey(const ValueKey('quick-kind-tabs')),
            matching: find.byType(TextButton),
          )
          .first;
      expect(tester.getSize(segment).height, greaterThanOrEqualTo(56));
      expect((tabs.height - input.height).abs(), lessThanOrEqualTo(8));
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  }

  testWidgets('장소 칩은 화면 끝까지 스크롤되고 양 끝 항목이 온전히 보인다', (tester) async {
    await ChecklistStore().update((state) {
      state.places.addAll(
        List.generate(
          12,
          (index) => Place(id: 'place-$index', name: '장소 $index'),
        ),
      );
    });
    await screen(tester, 390);
    final filters = find.byKey(const ValueKey('place-filters'));
    expect(tester.getSize(filters).width, 390);
    final all = find.widgetWithText(ChoiceChip, '전체');
    final none = find.widgetWithText(ChoiceChip, '장소 없음');
    expect(tester.getTopLeft(all).dx, 20);
    expect(tester.getTopLeft(none).dx - tester.getTopRight(all).dx, 4);
    await tester.drag(filters, const Offset(-2400, 0));
    await tester.pumpAndSettle();
    final register = tester.getRect(find.widgetWithText(ActionChip, '장소 등록'));
    expect(register.left, greaterThanOrEqualTo(20));
    expect(register.right, closeTo(370, 1));
    await tester.drag(filters, const Offset(2400, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(all).dx, closeTo(20, 1));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('작은 화면에서 글자를 두 배로 키워도 등록 UI가 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await screen(tester, 320);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
