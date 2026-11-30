import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pack_ping/app.dart';
import 'package:pack_ping/storage/checklist_store.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('권한 없이 빠르게 등록하고 접힌 완료 목록과 장소를 관리한다', (tester) async {
    final store = ChecklistStore();
    await store.update((s) {
      s.items.clear();
      s.places.clear();
    });
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
    Future<void> reveal(Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(finder.first),
        alignment: .5,
      );
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byType(TextField).first, '사원증');
    await tester.tap(find.byTooltip('물건 추가'));
    await tester.pumpAndSettle();
    await reveal(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect((await store.read()).items.single.done, true);
    expect(find.text('완료한 항목 1개 보기'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
    await reveal(find.text('완료한 항목 1개 보기'));
    await tester.tap(find.text('완료한 항목 1개 보기'));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, true);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect((await store.read()).items.single.done, false);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.text('장소 등록')),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('장소 등록'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '집');
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, '저장'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, '저장'));
    await tester.pumpAndSettle();
    expect((await store.read()).places.single.name, '집');
    await Scrollable.ensureVisible(
      tester.element(find.text('전체')),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('전체'));
    await tester.pumpAndSettle();
    await reveal(find.byTooltip('사원증 관리'));
    final stateBeforeMove = await store.read();
    final itemId = stateBeforeMove.items.single.id;
    final homeId = stateBeforeMove.places.single.id;
    final drag = find.byKey(ValueKey('drag-$itemId'));
    final gesture = await tester.startGesture(tester.getCenter(drag));
    await tester.pump(const Duration(milliseconds: 450));
    final target = find.byKey(ValueKey('tray-drop-$homeId'));
    expect(target, findsOneWidget);
    await gesture.moveTo(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 250));
    await gesture.up();
    await tester.pumpAndSettle();
    expect((await store.read()).items.single.placeId, homeId);
    expect((await store.read()).items.single.done, false);
    await reveal(find.byTooltip('사원증 관리'));
    await tester.tap(find.byTooltip('사원증 관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이름과 장소 수정'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '출입 사원증');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.byType(DropdownButtonFormField<String>)),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('집').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    await reveal(find.text('집  1개 남음'));
    expect(find.text('출입 사원증'), findsOneWidget);
    await tester.tap(find.byTooltip('장소 관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect((await store.read()).items.single.placeId, isNull);
    await tester.tap(find.byTooltip('출입 사원증 관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect((await store.read()).items, isEmpty);
  });
  testWidgets('수정 창을 연 동안 바뀐 완료 상태를 이름 저장이 덮어쓰지 않는다', (tester) async {
    final store = ChecklistStore();
    await store.update((s) {
      s.items.clear();
      s.places.clear();
    });
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '노트북');
    await tester.tap(find.byTooltip('물건 추가'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byTooltip('노트북 관리'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(
      tester.element(find.byTooltip('노트북 관리')),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('노트북 관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이름과 장소 수정'));
    await tester.pumpAndSettle();
    final id = (await store.read()).items.single.id;
    await store.update((s) => s.complete(id, true));
    await tester.enterText(find.byType(TextField).last, '업무용 노트북');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect((await store.read()).items.single.done, true);
    expect((await store.read()).items.single.name, '업무용 노트북');
  });
}
