import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checklist.dart';
import 'place_editor.dart';
import '../storage/checklist_store.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final store = ChecklistStore();
  final quickName = TextEditingController();
  Checklist? data;
  String? error;
  String permission = '위치 알림을 켜려면 권한을 설정하세요.';
  bool busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    quickName.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) load();
  }

  Future<void> load() async {
    try {
      final next = await store.read();
      if (mounted) {
        setState(() {
          data = next;
          error = null;
        });
      }
      if (isMobile) {
        final status = await mobileChannel.invokeMethod<String>('status');
        if (mounted && status != null) setState(() => permission = status);
      }
    } catch (e) {
      if (mounted) setState(() => error = '데이터를 읽지 못했습니다. $e');
    }
  }

  Future<bool> update(void Function(Checklist) change) async {
    if (busy) return false;
    setState(() => busy = true);
    try {
      final next = await store.update(change);
      if (mounted) {
        setState(() {
          data = next;
          error = null;
        });
      }
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('저장 실패: $e')));
      }
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();
  Future<void> itemDialog([PackingItem? item]) async {
    final name = TextEditingController(text: item?.name);
    String? nameError;
    var kind = item?.kind ?? _quickKind;
    var placeId = item == null ? _quickPlace : item.placeId;
    final route = DialogRoute<PackingItem>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          scrollable: true,
          title: Text(item == null ? '항목 등록' : '항목 수정'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<ItemKind>(
                  segments: const [
                    ButtonSegment(
                      value: ItemKind.item,
                      label: Text('챙길 물건'),
                      icon: Icon(Icons.backpack_outlined),
                    ),
                    ButtonSegment(
                      value: ItemKind.action,
                      label: Text('할 일'),
                      icon: Icon(Icons.task_alt),
                    ),
                  ],
                  selected: {kind},
                  onSelectionChanged: (v) => setDialog(() => kind = v.single),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: name,
                  autofocus: true,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: kind == ItemKind.action ? '할 일' : '물건 이름',
                    errorText: nameError,
                  ),
                  onChanged: (_) {
                    if (nameError != null) setDialog(() => nameError = null);
                  },
                ),
                DropdownButtonFormField<String>(
                  initialValue: placeId ?? '',
                  decoration: const InputDecoration(labelText: '장소'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('장소 없음')),
                    ...data!.places.map(
                      (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ),
                  ],
                  onChanged: (v) =>
                      setDialog(() => placeId = v == '' ? null : v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) {
                  setDialog(() => nameError = '물건이나 할 일을 입력해주세요.');
                  return;
                }
                Navigator.pop(
                  ctx,
                  PackingItem(
                    id: item?.id ?? newId(),
                    name: name.text.trim(),
                    placeId: placeId,
                    done: item?.done ?? false,
                    kind: kind,
                    registrations: item?.registrations ?? 1,
                  ),
                );
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
    final result = await Navigator.of(context).push(route);
    await route.completed;
    name.dispose();
    if (!mounted) return;
    if (result != null) {
      await update((s) {
        final latest = s.items.where((i) => i.id == result.id).firstOrNull;
        if (item != null && latest == null) return;
        s.saveItem(
          PackingItem(
            id: result.id,
            name: result.name,
            placeId: result.placeId,
            done: latest?.done ?? result.done,
            kind: result.kind,
            registrations:
                latest != null &&
                    (latest.kind != result.kind ||
                        latest.name.trim().toLowerCase() !=
                            result.name.trim().toLowerCase())
                ? 1
                : latest?.registrations ?? result.registrations,
          ),
        );
      });
    }
  }

  Future<void> placeDialog([Place? place]) async {
    if (place == null && data!.places.length >= 20) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('장소는 최대 20개까지 등록할 수 있어요.')));
      return;
    }
    final result = await Navigator.of(
      context,
    ).push<Place>(MaterialPageRoute(builder: (_) => PlaceEditor(place: place)));
    if (result != null) {
      final saved = await update((s) => s.savePlace(result));
      if (!saved || !mounted) return;
      if (place == null) setState(() => _filter = result.id);
      if (result.enabled && place?.enabled != true && mounted) {
        await permissions();
      }
    }
  }

  Future<bool> confirm(String title, String description) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('삭제'),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> permissions() async {
    final agreed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('장소를 떠날 때 알려드려요'),
        content: const Text(
          '등록한 장소를 벗어났는지 운영체제가 감지하도록 백그라운드 위치를 사용하고, 남은 물건을 알림으로 표시해요. 위치 이동 기록을 서버로 전송하지 않아요. 위치는 항상 허용, 정확한 위치를 선택해주세요. 거부해도 체크리스트는 계속 사용할 수 있어요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('나중에'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('권한 설정'),
          ),
        ],
      ),
    );
    if (agreed != true) return;
    try {
      final status = await mobileChannel.invokeMethod<String>('permissions');
      if (mounted) setState(() => permission = status ?? '시스템 설정을 확인하세요.');
    } catch (e) {
      if (mounted) setState(() => permission = '권한 설정을 확인하세요. $e');
    }
  }

  ItemKind _quickKind = ItemKind.item;
  String _filter = 'all';
  String? _dragging;
  final Set<String> _expanded = {};
  String? get _quickPlace =>
      _filter == 'all' || _filter == 'none' ? null : _filter;

  Future<void> managePlaces() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * .75,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Text('내가 오가는 곳', style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              ...data!.places.map(
                (p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.place_outlined),
                  title: Text(p.name),
                  subtitle: Text(p.address ?? '위치는 나중에 골라도 돼요.'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => Navigator.pop(ctx, p.id),
                ),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.pop(ctx, 'new'),
                icon: const Icon(Icons.add),
                label: const Text('새 장소 등록'),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    Place? place;
    for (final p in data!.places) {
      if (p.id == choice) place = p;
    }
    await placeDialog(place);
  }

  Future<void> settings() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * .8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Text(
                '가볍게 쓰는 PackPing',
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_outline),
                title: Text(isMobile ? '이 기기에만 저장해요' : '이 브라우저에만 저장해요'),
                subtitle: const Text(
                  '로그인 없이 사용해요. 다른 기기와 자동으로 동기화하지 않아요. 날짜가 바뀌어도 체크 상태는 그대로예요.',
                ),
              ),
              if (isMobile) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notifications_none),
                  title: const Text('장소 이탈 알림'),
                  subtitle: Text(permission),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => Navigator.pop(ctx, 'permissions'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.widgets_outlined),
                  title: const Text('폰을 켤 때마다 챙길 목록'),
                  subtitle: Text(
                    defaultTargetPlatform == TargetPlatform.iOS
                        ? '홈 화면을 길게 눌러 PackPing 위젯을 추가해요. 소형 2개, 중형 4개, 대형 6개를 장소와 함께 보여줘요. 잠금화면은 사용자화 > 위젯 추가에서 선택해요. 한 항목의 장소와 내용을 크게 보여줘요.'
                        : '홈 화면을 길게 눌러 위젯에서 PackPing을 추가해요. 목록을 스크롤하면 남은 물건을 전부 볼 수 있어요. 물건을 누르면 그 물건만 완료돼요.',
                  ),
                ),
              ],
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.travel_explore),
                title: Text('위치를 찾을 때만 검색해요'),
                subtitle: Text(
                  '현재 위치는 버튼을 누를 때 한 번만 확인해요. 주소 검색은 모바일의 Apple 또는 Google 서비스, 웹의 Photon 서비스로 검색어를 보내요.',
                ),
              ),
              const Divider(height: 32),
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'delete'),
                child: const Text('모든 데이터 삭제'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'permissions') await permissions();
    if (choice == 'delete' &&
        await confirm('모든 데이터 삭제', '준비물과 장소를 모두 삭제해요. 복구할 수 없어요.')) {
      await update((s) {
        s.items.clear();
        s.places.clear();
      });
      if (mounted) setState(() => _filter = 'all');
    }
  }

  Future<void> toggleItem(PackingItem item, bool done) async {
    if (!await update((s) => s.complete(item.id, done)) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          done
              ? '${item.name}, ${item.isAction ? '해냈다!' : '챙겼다!'}'
              : '${item.name}, 다시 할 목록에 넣었어요.',
        ),
        action: done
            ? SnackBarAction(
                label: '되돌리기',
                onPressed: () => update((s) => s.complete(item.id, false)),
              )
            : null,
      ),
    );
  }

  Widget itemRow(PackingItem item) {
    final row = Row(
      key: ValueKey(item.id),
      children: [
        Expanded(
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            checkboxShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(item.isAction ? 12 : 6),
            ),
            activeColor: PackColors.purple,
            title: Text(
              item.name,
              style: TextStyle(
                fontSize: 17,
                fontWeight: item.done ? FontWeight.w400 : FontWeight.w600,
                color: item.done ? const Color(0xFF6C6E67) : PackColors.ink,
                decoration: item.done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              item.isAction ? '할 일' : '챙길 물건',
              style: const TextStyle(fontSize: 12, color: PackColors.muted),
            ),
            value: item.done,
            onChanged: busy ? null : (v) => toggleItem(item, v!),
          ),
        ),
        const Tooltip(
          message: '길게 눌러 장소로 이동',
          child: Icon(Icons.drag_indicator, size: 18, color: Color(0xFF767676)),
        ),
        PopupMenuButton<String>(
          tooltip: '${item.name} 관리',
          onSelected: (v) async {
            if (v == 'edit') {
              await itemDialog(item);
            } else if (await confirm('항목 삭제', '${item.name}을 삭제할까요?')) {
              await update((s) => s.items.removeWhere((i) => i.id == item.id));
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('이름과 장소 수정')),
            PopupMenuItem(value: 'delete', child: Text('삭제')),
          ],
        ),
      ],
    );
    final feedback = Material(
      color: PackColors.yellow,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.drive_file_move_outline),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
    void started() => setState(() => _dragging = item.id);
    void ended(DraggableDetails _) {
      if (mounted) setState(() => _dragging = null);
    }

    if (busy) return row;
    final touch =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
    if (touch) {
      return LongPressDraggable<String>(
        key: ValueKey('drag-${item.id}'),
        data: item.id,
        delay: const Duration(milliseconds: 300),
        feedback: feedback,
        onDragStarted: started,
        onDragEnd: ended,
        childWhenDragging: Opacity(opacity: .3, child: row),
        child: row,
      );
    }
    return Draggable<String>(
      key: ValueKey('drag-${item.id}'),
      data: item.id,
      feedback: feedback,
      onDragStarted: started,
      onDragEnd: ended,
      childWhenDragging: Opacity(opacity: .3, child: row),
      child: row,
    );
  }

  Future<void> moveItem(String id, String? destination, String label) async {
    final before = data!.items.where((i) => i.id == id).firstOrNull;
    if (before == null || before.placeId == destination) return;
    if (!await update((s) => s.moveItem(id, destination)) || !mounted) return;
    if (_filter != 'all') setState(() => _filter = destination ?? 'none');
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${before.name} 이동 완료 → $label'),
        action: SnackBarAction(
          label: '되돌리기',
          onPressed: () async {
            await update(
              (s) => s.moveItem(
                id,
                s.places.any((p) => p.id == before.placeId)
                    ? before.placeId
                    : null,
              ),
            );
            if (mounted && _filter != 'all') {
              setState(
                () => _filter =
                    data!.items.where((i) => i.id == id).firstOrNull?.placeId ??
                    'none',
              );
            }
          },
        ),
      ),
    );
  }

  Widget placeDropTarget(
    String? id,
    String label,
    Widget child, {
    bool tray = false,
  }) => DragTarget<String>(
    key: ValueKey('${tray ? 'tray' : 'chip'}-drop-${id ?? 'none'}'),
    onWillAcceptWithDetails: (details) =>
        !busy &&
        data!.items.any((i) => i.id == details.data && i.placeId != id),
    onAcceptWithDetails: (details) => moveItem(details.data, id, label),
    builder: (_, candidates, rejected) => AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: candidates.isNotEmpty
            ? PackColors.softPurple
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: candidates.isNotEmpty ? PackColors.purple : Colors.transparent,
          width: 2,
        ),
      ),
      child: child,
    ),
  );

  Future<void> testDeparture(Place place) async {
    final latest = await store.read();
    if (!mounted) return;
    final pending = latest.pending(place.id);
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('${place.name} 이탈 알림 ${isMobile ? '테스트' : '미리보기'}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pending.isEmpty
                  ? '모두 완료했어요. 이 장소를 떠나도 알림을 보내지 않아요.'
                  : '${place.name}에서 확인할 ${pending.length}개',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ...pending.map(
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('${i.isAction ? '할 일' : '챙기기'}: ${i.name}'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isMobile
                  ? '테스트를 보내면 약 3초 후 실제 알림이 도착해요. 기본 알림음과 진동은 기기의 무음, 집중 모드, 알림 설정을 따라요. 위치 권한은 필요 없고 실제 이탈 감지 상태나 완료 상태는 바꾸지 않아요.'
                  : '웹에서는 내용만 미리 볼 수 있어요. 실제 백그라운드 알림과 소리, 진동 테스트는 모바일 앱에서 사용해주세요.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('닫기'),
          ),
          if (isMobile && pending.isNotEmpty)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('테스트 보내기'),
            ),
        ],
      ),
    );
    if (send != true || !mounted) return;
    try {
      final allowed = await mobileChannel.invokeMethod<bool>(
        'notificationPermission',
      );
      if (!mounted) return;
      if (allowed != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('알림이 꺼져 있어요. 알림 설정에서 허용해주세요.'),
            action: SnackBarAction(
              label: '알림 설정',
              onPressed: () =>
                  mobileChannel.invokeMethod('notificationSettings'),
            ),
          ),
        );
        return;
      }
      final message = await mobileChannel.invokeMethod<String>(
        'testNotification',
        {'placeId': place.id},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message ?? '테스트 알림을 요청했어요.'),
            action: SnackBarAction(
              label: '알림 설정',
              onPressed: () =>
                  mobileChannel.invokeMethod('notificationSettings'),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('알림 테스트를 보내지 못했어요. $e')));
      }
    }
  }

  Widget group(String? id, String name, {Place? place}) {
    final items = data!.items.where((i) => i.placeId == id).toList();
    final pending = items.where((i) => !i.done).toList();
    final done = items.where((i) => i.done).toList();
    final expanded = _expanded.contains(id ?? 'none');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: PackColors.line),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: PackColors.softPurple,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
            child: Row(
              children: [
                Icon(
                  place == null
                      ? Icons.backpack_outlined
                      : Icons.near_me_outlined,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$name  ${pending.length}개 남음',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.4,
                    ),
                  ),
                ),
                if (place != null)
                  PopupMenuButton<String>(
                    tooltip: '장소 관리',
                    onSelected: (v) async {
                      if (v == 'edit') {
                        await placeDialog(place);
                      } else if (await confirm(
                        '장소 삭제',
                        '물건은 남겨두고 장소 없음으로 옮겨요.',
                      )) {
                        await update((s) => s.deletePlace(place.id));
                        if (mounted && _filter == place.id) {
                          setState(() => _filter = 'all');
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('수정')),
                      PopupMenuItem(value: 'delete', child: Text('삭제')),
                    ],
                  )
                else
                  const SizedBox(width: 20),
              ],
            ),
          ),
          if (place?.address != null || place?.enabled == true)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  const Icon(Icons.place_outlined, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      place!.address ?? '선택한 위치',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF505050),
                      ),
                    ),
                  ),
                  if (place.enabled)
                    const Tooltip(
                      message: '이탈 알림은 설정에서 권한 상태를 확인해주세요.',
                      child: Icon(Icons.notifications_none, size: 18),
                    ),
                ],
              ),
            ),
          if (place != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: busy ? null : () => testDeparture(place),
                icon: const Icon(Icons.notifications_active_outlined, size: 16),
                label: Text(isMobile ? '이탈 알림 테스트' : '이탈 알림 미리보기'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  ...pending.map(itemRow),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('여기서 챙길 물건이나 할 일을 적어보세요.'),
                    ),
                  if (done.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setState(() {
                          final key = id ?? 'none';
                          expanded ? _expanded.remove(key) : _expanded.add(key);
                        }),
                        icon: Icon(
                          expanded ? Icons.expand_less : Icons.expand_more,
                        ),
                        label: Text(
                          '완료한 항목 ${done.length}개 ${expanded ? '접기' : '보기'}',
                        ),
                      ),
                    ),
                    if (expanded) ...done.map(itemRow),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget hero() {
    final scoped = _filter == 'all'
        ? data!.items
        : data!.items.where((i) => i.placeId == _quickPlace).toList();
    final total = scoped.length;
    final left = scoped.where((i) => !i.done).length;
    final done = total - left;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          total == 0
              ? '챙길 물건과 할 일'
              : left == 0
              ? '모두 완료했어요'
              : '$left개 남았어요',
          style: TextStyle(
            fontSize: MediaQuery.sizeOf(context).width < 380 ? 26 : 30,
            height: 1.3,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        if (total > 0) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: done / total,
                    minHeight: 6,
                    backgroundColor: PackColors.line,
                    color: PackColors.purple,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$done / $total 완료',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: _dragging == null
        ? null
        : SafeArea(
            child: Material(
              color: PackColors.yellow,
              elevation: 12,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '어디로 옮길까요? 장소 위에 놓아주세요.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          placeDropTarget(
                            null,
                            '장소 없음',
                            const Chip(label: Text('장소 없음')),
                            tray: true,
                          ),
                          ...data!.places.map(
                            (p) => placeDropTarget(
                              p.id,
                              p.name,
                              Chip(label: Text(p.name)),
                              tray: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    appBar: AppBar(
      toolbarHeight: 64,
      titleSpacing: 0,
      title: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Image.asset(
                      'assets/brand/wordmark.png',
                      width: 136,
                      height: 36,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      semanticLabel: 'PackPing',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: busy ? null : load,
                  tooltip: '새로고침',
                  icon: const Icon(Icons.refresh),
                ),
                IconButton(
                  onPressed: data == null ? null : settings,
                  tooltip: '설정과 위젯 안내',
                  icon: const Icon(Icons.tune),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: data == null
            ? Center(
                child: error == null
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error!),
                          TextButton(
                            onPressed: load,
                            child: const Text('다시 시도'),
                          ),
                        ],
                      ),
              )
            : ListView(
                padding: const EdgeInsets.only(top: 24, bottom: 32),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: hero(),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '장소 선택',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: busy ? null : managePlaces,
                          child: const Text('장소 관리'),
                        ),
                      ],
                    ),
                  ),
                  // 스크롤 영역은 화면 폭을 사용하고 양 끝 여백은 콘텐츠에 둡니다.
                  SingleChildScrollView(
                    key: const ValueKey('place-filters'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        filterChip('all', '전체'),
                        filterChip('none', '장소 없음'),
                        ...data!.places.map((p) => filterChip(p.id, p.name)),
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 16),
                          label: const Text('장소 등록'),
                          onPressed: busy ? null : () => placeDialog(),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                '빠르게 등록',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: busy ? null : () => itemDialog(),
                              child: const Text('자세히 등록'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: SegmentedButton<ItemKind>(
                            key: const ValueKey('quick-kind-tabs'),
                            expandedInsets: EdgeInsets.zero,
                            showSelectedIcon: false,
                            style: SegmentedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 0,
                              ),
                              visualDensity: VisualDensity.standard,
                              backgroundColor: const Color(0xFFF7F8FA),
                              foregroundColor: PackColors.muted,
                              selectedBackgroundColor: PackColors.softPurple,
                              selectedForegroundColor: PackColors.purple,
                              side: const BorderSide(color: PackColors.line),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            segments: [
                              ButtonSegment(
                                value: ItemKind.item,
                                label: ConstrainedBox(
                                  constraints: const BoxConstraints(minHeight: 56),
                                  child: const Center(child: Text('챙길 물건')),
                                ),
                              ),
                              ButtonSegment(
                                value: ItemKind.action,
                                label: ConstrainedBox(
                                  constraints: const BoxConstraints(minHeight: 56),
                                  child: const Center(child: Text('할 일')),
                                ),
                              ),
                            ],
                            selected: {_quickKind},
                            onSelectionChanged: busy
                                ? null
                                : (v) => setState(() => _quickKind = v.single),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('quick-name-input'),
                          controller: quickName,
                          maxLength: 80,
                          enabled: !busy,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => quickAdd(),
                          decoration: InputDecoration(
                            hintText: _quickPlace == null
                                ? (_quickKind == ItemKind.action
                                      ? '예: 창문 닫기, 가스 확인하기'
                                      : '예: 사원증, 에어팟, 충전기')
                                : '${selectedPlaceName()}에서 ${_quickKind == ItemKind.action ? '할 일' : '챙길 물건'}',
                            labelText: _quickKind == ItemKind.action
                                ? '할 일 빠르게 등록'
                                : '챙길 물건 빠르게 등록',
                            counterText: '',
                            suffixIcon: Padding(
                              padding: const EdgeInsets.all(4),
                              child: IconButton.filled(
                                style: IconButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: PackColors.purple,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                tooltip: '물건 추가',
                                onPressed: busy ? null : quickAdd,
                                icon: const Icon(Icons.add),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        suggestionChips(),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Text(
                      '내 목록',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (data!.items.isEmpty && _filter == 'all')
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 32,
                            color: PackColors.muted,
                          ),
                          SizedBox(height: 12),
                          Text(
                            '등록한 항목이 없어요.',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            '위에서 물건이나 할 일을 추가해보세요.',
                            style: TextStyle(
                              fontSize: 13,
                              color: PackColors.muted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...visibleGroups().map(
                      (group) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: group,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Text(
                      isMobile
                          ? '이 기기에만 저장돼요. 다른 기기와 자동으로 동기화하지 않아요.'
                          : '이 브라우저에만 저장돼요. 다른 기기와 자동으로 동기화하지 않아요.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: PackColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    ),
  );

  String selectedPlaceName() =>
      data!.places.where((p) => p.id == _quickPlace).firstOrNull?.name ??
      '장소 없음';
  Widget filterChip(String value, String label) {
    final chip = ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: _filter == value ? PackColors.purple : PackColors.ink,
        fontSize: 13,
        fontWeight: _filter == value ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: busy ? null : (_) => setState(() => _filter = value),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: value == 'all'
          ? chip
          : placeDropTarget(value == 'none' ? null : value, label, chip),
    );
  }

  List<Widget> visibleGroups() {
    if (_filter == 'none') return [group(null, '장소 없음')];
    if (_filter != 'all') {
      final p = data!.places.where((p) => p.id == _filter).firstOrNull;
      return p == null ? [] : [group(p.id, p.name, place: p)];
    }
    final places = data!.places
        .where((p) => data!.items.any((i) => i.placeId == p.id))
        .toList();
    places.sort(
      (a, b) =>
          data!.pending(b.id).length.compareTo(data!.pending(a.id).length),
    );
    return [
      if (data!.items.any((i) => i.placeId == null)) group(null, '장소 없음'),
      ...places.map((p) => group(p.id, p.name, place: p)),
    ];
  }

  Future<void> quickAdd() async {
    final name = quickName.text.trim();
    if (name.isEmpty || busy) return;
    if (await addName(name)) quickName.clear();
  }

  Future<bool> addName(String name) async {
    return update((s) => s.register(newId(), name, _quickPlace, _quickKind));
  }

  Widget suggestionChips() {
    final suggestions = data!.suggestions(_quickKind);
    final examples = _quickKind == ItemKind.action
        ? ['창문 닫기', '가스 확인하기', '불 끄기']
        : ['사원증', '충전기', '에어팟', '지갑'];
    final names = suggestions.isEmpty
        ? examples
        : suggestions.map((i) => i.name).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (suggestions.isNotEmpty) ...[
          const Tooltip(
            message: '같은 이름과 종류로 3회 이상 등록한 항목',
            child: Text(
              '자주 등록한 항목',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Wrap(
          spacing: 4,
          runSpacing: 0,
          children: names.map((name) {
            final exists = data!.items.any(
              (i) =>
                  i.name.trim().toLowerCase() == name.toLowerCase() &&
                  i.kind == _quickKind &&
                  i.placeId == _quickPlace &&
                  !i.done,
            );
            return ActionChip(
              avatar: Icon(exists ? Icons.check : Icons.add, size: 14),
              label: Text(name),
              onPressed: busy || exists ? null : () => addName(name),
            );
          }).toList(),
        ),
      ],
    );
  }
}
