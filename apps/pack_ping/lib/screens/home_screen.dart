import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../models/checklist.dart';
import '../storage/checklist_store.dart';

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

  Future<void> update(void Function(Checklist) change) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final next = await store.update(change);
      if (mounted) {
        setState(() {
          data = next;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('저장 실패: $e')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();
  Future<void> itemDialog([PackingItem? item]) async {
    final name = TextEditingController(text: item?.name);
    var placeId = item?.placeId;
    final result = await showDialog<PackingItem>(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, setDialog) => AlertDialog(
                  title: Text(item == null ? '물건 등록' : '물건 수정'),
                  content: SizedBox(
                      width: 360,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        TextField(
                            controller: name,
                            autofocus: true,
                            maxLength: 80,
                            decoration:
                                const InputDecoration(labelText: '물건 이름')),
                        DropdownButtonFormField<String>(
                            initialValue: placeId ?? '',
                            decoration: const InputDecoration(labelText: '장소'),
                            items: [
                              const DropdownMenuItem(
                                  value: '', child: Text('장소 없음')),
                              ...data!.places.map((p) => DropdownMenuItem(
                                  value: p.id, child: Text(p.name)))
                            ],
                            onChanged: (v) =>
                                setDialog(() => placeId = v == '' ? null : v)),
                      ])),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('취소')),
                    FilledButton(
                        onPressed: () {
                          if (name.text.trim().isEmpty) return;
                          Navigator.pop(
                              ctx,
                              PackingItem(
                                  id: item?.id ?? newId(),
                                  name: name.text.trim(),
                                  placeId: placeId,
                                  done: item?.done ?? false));
                        },
                        child: const Text('저장'))
                  ],
                )));
    // Controllers remain alive until the closing dialog animation completes.
    if (result != null) await update((s) => s.saveItem(result));
  }

  Future<void> placeDialog([Place? place]) async {
    if (place == null && data!.places.length >= 20) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('장소는 최대 20개까지 등록할 수 있어요.')));
      return;
    }
    final form = GlobalKey<FormState>();
    final name = TextEditingController(text: place?.name);
    final lat = TextEditingController(text: place?.lat?.toString());
    final lng = TextEditingController(text: place?.lng?.toString());
    final radius =
        TextEditingController(text: (place?.radius ?? 150).round().toString());
    var enabled = place?.enabled ?? false;
    final result = await showDialog<Place>(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, setDialog) => AlertDialog(
                  title: Text(place == null ? '장소 등록' : '장소 수정'),
                  content: SizedBox(
                      width: 360,
                      child: SingleChildScrollView(
                          child: Form(
                              key: form,
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextFormField(
                                        controller: name,
                                        maxLength: 40,
                                        decoration: const InputDecoration(
                                            labelText: '장소 이름'),
                                        validator: (v) =>
                                            v == null || v.trim().isEmpty
                                                ? '이름을 입력하세요.'
                                                : null),
                                    if (isMobile) ...[
                                      SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('장소 이탈 알림'),
                                          subtitle: const Text(
                                              '좌표를 저장하고 위치 권한을 설정해야 해요.'),
                                          value: enabled,
                                          onChanged: (v) =>
                                              setDialog(() => enabled = v)),
                                      TextFormField(
                                          controller: lat,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                              decimal: true, signed: true),
                                          decoration: const InputDecoration(
                                              labelText: '위도 (-90 ~ 90)'),
                                          validator: (v) => coordinateError(
                                              v, -90, 90, enabled)),
                                      TextFormField(
                                          controller: lng,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                              decimal: true, signed: true),
                                          decoration: const InputDecoration(
                                              labelText: '경도 (-180 ~ 180)'),
                                          validator: (v) => coordinateError(
                                              v, -180, 180, enabled)),
                                      TextFormField(
                                          controller: radius,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                              labelText: '감지 반경 (100 ~ 1000m)'),
                                          validator: (v) => coordinateError(
                                              v, 100, 1000, true)),
                                      const Text(
                                          '지도 앱에서 확인한 좌표를 입력하세요. 경계 감지는 기기 상태에 따라 늦어질 수 있어요.'),
                                    ],
                                  ])))),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('취소')),
                    FilledButton(
                        onPressed: () {
                          if (!form.currentState!.validate()) return;
                          Navigator.pop(
                              ctx,
                              Place(
                                  id: place?.id ?? newId(),
                                  name: name.text.trim(),
                                  lat: double.tryParse(lat.text),
                                  lng: double.tryParse(lng.text),
                                  radius: double.tryParse(radius.text) ?? 150,
                                  enabled: isMobile && enabled));
                        },
                        child: const Text('저장'))
                  ],
                )));
    if (result != null) await update((s) => s.savePlace(result));
  }

  String? coordinateError(String? v, double min, double max, bool required) {
    if (!required && (v == null || v.isEmpty)) return null;
    final n = double.tryParse(v ?? '');
    return n == null || !n.isFinite || n < min || n > max
        ? '$min ~ $max 범위의 숫자를 입력하세요.'
        : null;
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
                        child: const Text('취소')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('삭제')),
                  ])) ??
      false;
  Future<void> permissions() async {
    final agreed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('장소를 떠날 때 알려드려요'),
                content: const Text(
                    '등록한 장소를 벗어났는지 운영체제가 감지하도록 백그라운드 위치를 사용하고, 남은 물건을 알림으로 표시해요. 위치 이동 기록을 서버로 전송하지 않아요. 위치는 항상 허용, 정확한 위치를 선택해주세요. 거부해도 체크리스트는 계속 사용할 수 있어요.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('나중에')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('권한 설정'))
                ]));
    if (agreed != true) return;
    try {
      final status = await mobileChannel.invokeMethod<String>('permissions');
      if (mounted) setState(() => permission = status ?? '시스템 설정을 확인하세요.');
    } catch (e) {
      if (mounted) setState(() => permission = '권한 설정을 확인하세요. $e');
    }
  }

  Widget group(String? id, String name, {Place? place}) {
    final items = data!.items.where((i) => i.placeId == id).toList();
    final pending = items.where((i) => !i.done).length;
    return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(children: [
                Expanded(
                    child: Text('$name  $pending개 남음',
                        style: Theme.of(context).textTheme.titleMedium)),
                if (place != null)
                  PopupMenuButton<String>(
                      tooltip: '장소 관리',
                      onSelected: (v) async {
                        if (v == 'edit') {
                          await placeDialog(place);
                        } else if (await confirm(
                            '장소 삭제', '물건은 삭제하지 않고 장소 없음으로 옮겨요.')) {
                          await update((s) => s.deletePlace(place.id));
                        }
                      },
                      itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('수정')),
                            PopupMenuItem(value: 'delete', child: Text('삭제'))
                          ]),
              ]),
              if (place?.enabled == true)
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('이탈 알림 등록 요청됨, 권한 상태를 확인하세요.')),
              if (items.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(16), child: Text('등록한 물건이 없어요.')),
              ...items.map((item) => Row(children: [
                    Expanded(
                        child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(item.name,
                                style: TextStyle(
                                    decoration: item.done
                                        ? TextDecoration.lineThrough
                                        : null)),
                            value: item.done,
                            onChanged: busy
                                ? null
                                : (v) =>
                                    update((s) => s.complete(item.id, v!)))),
                    PopupMenuButton<String>(
                        tooltip: '${item.name} 관리',
                        onSelected: (v) async {
                          if (v == 'edit') {
                            await itemDialog(item);
                          } else if (await confirm(
                              '물건 삭제', '${item.name}을 삭제할까요?')) {
                            await update((s) =>
                                s.items.removeWhere((i) => i.id == item.id));
                          }
                        },
                        itemBuilder: (_) => const [
                              PopupMenuItem(
                                  value: 'edit', child: Text('이름과 장소 수정')),
                              PopupMenuItem(value: 'delete', child: Text('삭제'))
                            ]),
                  ])),
            ])));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('PackPing'), actions: [
        IconButton(
            onPressed: load, tooltip: '새로고침', icon: const Icon(Icons.refresh))
      ]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: data == null
                  ? Center(
                      child: error == null
                          ? const CircularProgressIndicator()
                          : Column(mainAxisSize: MainAxisSize.min, children: [
                              Text(error!),
                              TextButton(
                                  onPressed: load, child: const Text('다시 시도'))
                            ]))
                  : ListView(padding: const EdgeInsets.all(20), children: [
                      Text('나가기 전에, 챙겼어요?',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(isMobile
                          ? '이 기기에만 저장돼요. 다른 기기와 자동으로 동기화하지 않아요.'
                          : '이 브라우저에만 저장돼요. 다른 기기와 자동으로 동기화하지 않아요.'),
                      const Text('날짜가 바뀌어도 체크 상태는 유지돼요.'),
                      const SizedBox(height: 20),
                      TextField(
                          controller: quickName,
                          maxLength: 80,
                          enabled: !busy,
                          onSubmitted: (_) => quickAdd(),
                          decoration: InputDecoration(
                              labelText: '챙길 물건 빠르게 등록',
                              hintText: '예: 사원증',
                              suffixIcon: IconButton(
                                  tooltip: '물건 추가',
                                  onPressed: busy ? null : quickAdd,
                                  icon: const Icon(Icons.add)))),
                      Wrap(spacing: 8, children: [
                        OutlinedButton(
                            onPressed: busy ? null : () => itemDialog(),
                            child: const Text('장소를 골라 물건 등록')),
                        OutlinedButton(
                            onPressed: busy ? null : () => placeDialog(),
                            child: const Text('장소 등록'))
                      ]),
                      const SizedBox(height: 20),
                      group(null, '장소 없음'),
                      ...data!.places.map((p) => group(p.id, p.name, place: p)),
                      if (isMobile) ...[
                        const Divider(),
                        Text(permission),
                        TextButton(
                            onPressed: permissions,
                            child: const Text('위치와 알림 권한 설정')),
                        Text(defaultTargetPlatform == TargetPlatform.iOS
                            ? '잠금화면을 길게 눌러 사용자화 > 잠금화면 > 위젯 추가에서 PackPing을 선택하세요. 챙겼어요 버튼은 iOS 17 이상에서 사용할 수 있어요.'
                            : '홈 화면을 길게 누르고 위젯에서 PackPing을 추가하세요. 알림과 잠금화면 내용은 기기 권한 및 설정에 따라 달라요.'),
                      ],
                      const SizedBox(height: 24),
                      TextButton(
                          onPressed: busy
                              ? null
                              : () async {
                                  if (await confirm('모든 데이터 삭제',
                                      '준비물과 장소를 모두 삭제하고 위치 감시를 해제해요. 복구할 수 없어요.')) {
                                    await update((s) {
                                      s.items.clear();
                                      s.places.clear();
                                    });
                                  }
                                },
                          child: const Text('모든 데이터 삭제')),
                    ]))));
  Future<void> quickAdd() async {
    final name = quickName.text.trim();
    if (name.isEmpty || busy) return;
    final id = newId();
    await update((s) => s.saveItem(PackingItem(id: id, name: name)));
    // Keep the input on failure so the user can retry.
    if (data?.items.any((i) => i.id == id) == true) quickName.clear();
  }
}
