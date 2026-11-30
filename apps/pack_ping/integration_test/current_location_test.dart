import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pack_ping/app.dart';
import 'package:pack_ping/storage/checklist_store.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('에뮬레이터의 현재 위치를 한 번 선택해 장소에 저장한다', (tester) async {
    final store = ChecklistStore();
    await store.update((s) {
      s.items.clear();
      s.places.clear();
    });
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('장소 등록'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '현재 위치 테스트');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('현재 위치로 선택'));
    await tester.tap(find.text('현재 위치로 선택'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 200),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 35),
    );
    expect(find.text('이 위치로 정했어요'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '저장'));
    await tester.pumpAndSettle();
    final place = (await store.read()).places.single;
    expect(place.lat, closeTo(37.5667, .01));
    expect(place.lng, closeTo(126.9784, .01));
    expect(place.enabled, false);
  });
}
