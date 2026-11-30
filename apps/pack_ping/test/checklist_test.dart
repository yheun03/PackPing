import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pack_ping/models/checklist.dart';
import 'package:pack_ping/storage/checklist_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Checklist sample() => Checklist(
  places: [
    const Place(id: 'home', name: '집'),
    const Place(id: 'cafe', name: '카페'),
  ],
  items: [
    const PackingItem(id: 'laptop', name: '노트북', placeId: 'home'),
    const PackingItem(id: 'badge', name: '사원증', placeId: 'home'),
    const PackingItem(id: 'charger', name: '충전기', placeId: 'cafe'),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.linux);
  tearDown(() => debugDefaultTargetPlatformOverride = null);
  test('표시된 물건만 완료하면 집에는 사원증만 남는다', () {
    final s = sample()..complete('laptop', true);
    expect(s.pending('home').map((i) => i.name), ['사원증']);
    s.complete('laptop', true);
    expect(s.pending('home').length, 1);
  });
  test('집이 모두 완료되면 카페의 미완료는 집 알림에 포함하지 않는다', () {
    final s = sample()
      ..complete('laptop', true)
      ..complete('badge', true);
    expect(s.pending('home'), isEmpty);
    expect(s.pending('cafe').length, 1);
  });
  test('저장과 재로딩은 날짜를 기준으로 물건이나 완료 상태를 바꾸지 않는다', () {
    final s = sample()..complete('laptop', true);
    final loaded = Checklist.fromJson(jsonDecode(jsonEncode(s.toJson())));
    expect(loaded.items.first.done, true);
    expect(loaded.pending('home').single.id, 'badge');
  });
  test('장소 삭제는 물건과 완료 상태를 보존한다', () {
    final s = sample()
      ..complete('laptop', true)
      ..deletePlace('home');
    expect(s.items.length, 3);
    expect(s.items.first.placeId, isNull);
    expect(s.items.first.done, true);
  });
  test('드래그 이동은 물건 ID와 이름, 완료 상태를 유지한다', () {
    final s = sample()..complete('laptop', true);
    s.moveItem('laptop', 'cafe');
    expect(s.items.first.id, 'laptop');
    expect(s.items.first.name, '노트북');
    expect(s.items.first.done, true);
    expect(s.items.first.placeId, 'cafe');
    expect(s.items.length, 3);
    s.moveItem('laptop', null);
    expect(s.items.first.placeId, isNull);
    expect(() => s.moveItem('laptop', 'deleted'), throwsStateError);
    expect(s.items.first.placeId, isNull);
  });
  test('이전 항목은 물건으로 읽고 할 일의 종류와 등록 횟수를 보존한다', () {
    final old = PackingItem.fromJson({
      'id': 'old',
      'name': '사원증',
      'done': false,
    });
    expect(old.kind, ItemKind.item);
    expect(old.registrations, 1);
    final s = sample()
      ..saveItem(
        const PackingItem(
          id: 'gas',
          name: '가스 확인하기',
          kind: ItemKind.action,
          registrations: 3,
          placeId: 'home',
        ),
      );
    s.complete('gas', true);
    s.moveItem('gas', 'cafe');
    s.deletePlace('cafe');
    final action = Checklist.fromJson(jsonDecode(jsonEncode(s.toJson())))
        .items
        .last;
    expect(action.isAction, true);
    expect(action.registrations, 3);
    expect(action.done, true);
    expect(action.placeId, isNull);
  });
  test('명시적 재등록 3회부터 추천하고 체크 취소와 중복 입력은 집계하지 않는다', () {
    final s = Checklist();
    s.register('1', '창문 닫기', null, ItemKind.action);
    s.register('2', '창문 닫기', null, ItemKind.action);
    expect(s.items.single.registrations, 1);
    expect(s.suggestions(ItemKind.action), isEmpty);
    s.complete('1', true);
    s.register('3', '창문 닫기', null, ItemKind.action);
    expect(s.suggestions(ItemKind.action), isEmpty);
    s.complete('1', true);
    s.complete('1', false);
    expect(s.items.single.registrations, 2);
    s.complete('1', true);
    s.register('4', '창문 닫기', null, ItemKind.action);
    expect(s.items.single.done, false);
    expect(s.suggestions(ItemKind.action).single.registrations, 3);
    expect(s.suggestions(ItemKind.item), isEmpty);
    s.items.clear();
    expect(s.suggestions(ItemKind.action), isEmpty);
  });
  test('브라우저 저장소에서 새 저장 객체로 복원하고 완료를 취소한다', () async {
    SharedPreferences.setMockInitialValues({});
    await ChecklistStore().update(
      (s) => s.saveItem(const PackingItem(id: '1', name: '사원증')),
    );
    await ChecklistStore().update((s) => s.complete('1', true));
    expect((await ChecklistStore().read()).items.single.done, true);
    await ChecklistStore().update((s) => s.complete('1', false));
    expect((await ChecklistStore().read()).items.single.done, false);
  });
}
