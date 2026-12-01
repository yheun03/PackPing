import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pack_ping/widgets/chaenggimi.dart';
import 'package:pack_ping/app.dart';
import 'package:pack_ping/models/checklist.dart';
import 'package:pack_ping/storage/checklist_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget screen({String pose = 'wave', bool reduceMotion = false}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Center(child: Chaenggimi(pose: pose)),
        ),
      );

  testWidgets('표정별 몸과 팔 에셋을 표시하고 동작이 끝나면 멈춘다', (tester) async {
    for (final pose in ['wave', 'think', 'point', 'celebrate']) {
      await tester.pumpWidget(screen(pose: pose));
      await tester.pumpAndSettle();
      final images = tester.widgetList<Image>(find.byType(Image));
      expect(images.map((image) => (image.image as AssetImage).assetName), [
        'assets/brand/mascot/$pose-body.png',
        'assets/brand/mascot/$pose-arms.png',
      ]);
      expect(tester.binding.hasScheduledFrame, false);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('동작 줄이기 설정에서는 몸과 팔을 움직이지 않는다', (tester) async {
    await tester.pumpWidget(screen(pose: 'celebrate', reduceMotion: true));
    await tester.pumpAndSettle();
    final transforms = find.descendant(
      of: find.byType(Chaenggimi),
      matching: find.byType(Transform),
    );
    for (final transform in tester.widgetList<Transform>(transforms)) {
      expect(transform.transform.isIdentity(), true);
    }
    expect(tester.binding.hasScheduledFrame, false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('항목을 모두 완료하면 안내 표정이 기뻐하는 표정으로 바뀐다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await ChecklistStore().update((state) {
      state.items.add(const PackingItem(id: 'badge', name: '사원증'));
    });
    await tester.pumpWidget(const PackPingApp());
    await tester.pumpAndSettle();
    expect(tester.widget<Chaenggimi>(find.byType(Chaenggimi)).pose, 'point');
    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Chaenggimi>(find.byType(Chaenggimi)).pose,
      'celebrate',
    );
    expect((await ChecklistStore().read()).items.single.done, true);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
