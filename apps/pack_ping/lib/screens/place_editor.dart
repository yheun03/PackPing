import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checklist.dart';
import '../platform/place_lookup.dart';
import '../storage/checklist_store.dart';
import '../widgets/chaenggimi.dart';

class PlaceEditor extends StatefulWidget {
  const PlaceEditor({super.key, this.place});
  final Place? place;
  @override
  State<PlaceEditor> createState() => _PlaceEditorState();
}

class _PlaceEditorState extends State<PlaceEditor> {
  final form = GlobalKey<FormState>();
  final lookup = PlaceLookup();
  late final name = TextEditingController(text: widget.place?.name);
  final query = TextEditingController();
  LocationResult? selected;
  List<LocationResult>? results;
  String? message;
  bool searching = false, locating = false;
  late bool enabled = widget.place?.enabled ?? false;
  late double radius = widget.place?.radius ?? 150;
  int generation = 0;
  @override
  void initState() {
    super.initState();
    final p = widget.place;
    if (p?.lat != null && p?.lng != null) {
      selected = LocationResult(
        title: p!.name,
        address: p.address ?? '기존에 선택한 위치',
        lat: p.lat!,
        lng: p.lng!,
      );
    }
  }

  @override
  void dispose() {
    name.dispose();
    query.dispose();
    super.dispose();
  }

  Future<void> locate() async {
    FocusScope.of(context).unfocus();
    setState(() {
      locating = true;
      message = null;
    });
    try {
      final result = await lookup.current();
      if (!mounted) return;
      setState(() {
        selected = result;
        results = null;
      });
    } catch (e) {
      if (mounted) setState(() => message = readable(e));
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  Future<void> search() async {
    if (searching || locating) return;
    FocusScope.of(context).unfocus();
    final ticket = ++generation;
    setState(() {
      searching = true;
      message = null;
      results = null;
    });
    try {
      final found = await lookup.search(query.text);
      if (!mounted || ticket != generation) return;
      setState(() {
        results = found;
        if (found.isEmpty) message = '찾는 곳이 없네요. 도로명과 건물 번호를 넣어보세요.';
      });
    } catch (e) {
      if (mounted && ticket == generation) {
        setState(() => message = readable(e));
      }
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  String readable(Object e) {
    if (e is TimeoutException) return '시간이 조금 걸리네요. 주소로 다시 찾거나 장소 이름만 저장해주세요.';
    if (e is StateError) return e.message.toString();
    if (e is ArgumentError) return e.message.toString();
    return '위치를 찾지 못했어요. 인터넷과 위치 설정을 확인하거나 다른 주소를 검색해주세요.';
  }

  void save() {
    if (!form.currentState!.validate()) return;
    if (enabled && selected == null) {
      setState(() => message = '출발 알림을 쓰려면 현재 위치나 검색 결과를 먼저 선택해주세요.');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.pop(
      context,
      Place(
        id:
            widget.place?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.text.trim(),
        lat: selected?.lat,
        lng: selected?.lng,
        address: selected?.address,
        radius: radius,
        enabled: isMobile && enabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.place == null ? '어디서 챙길까요?' : '장소 수정')),
    bottomNavigationBar: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: Center(
            heightFactor: 1,
            child: SizedBox(
              width: 592,
              child: FilledButton(
                onPressed: locating || searching ? null : save,
                child: const Text('저장'),
              ),
            ),
          ),
        ),
      ),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '자주 가는 곳에\n이름을 붙여요.',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  Chaenggimi(
                    pose: selected == null ? 'think' : 'point',
                    size: 80,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: name,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: '장소 이름',
                  hintText: '집, 회사, 늘 가는 카페',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? '장소 이름을 입력해주세요.' : null,
              ),
              Wrap(
                spacing: 8,
                children: ['집', '회사', '학교', '카페']
                    .map(
                      (v) => ActionChip(
                        label: Text(v),
                        onPressed: () => setState(() => name.text = v),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: locating || searching ? null : locate,
                icon: locating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(locating ? '지금 있는 곳을 찾는 중' : '현재 위치로 선택'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  '버튼을 누를 때만 현재 위치를 한 번 확인해요.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              TextField(
                controller: query,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  labelText: '주소 검색',
                  hintText: '예: 서울특별시 중구 세종대로 110',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {
                  generation++;
                  results = null;
                  message = null;
                }),
                onSubmitted: (_) => search(),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: searching || locating ? null : search,
                child: Text(searching ? '주소 찾는 중…' : '주소 찾기'),
              ),
              const SizedBox(height: 8),
              const Text(
                kIsWeb
                    ? '검색어는 Photon 주소 검색 서비스로 보내요. 검색 버튼을 누를 때만 요청해요. 데이터: © OpenStreetMap contributors'
                    : '검색어는 기기의 Apple 또는 Google 주소 검색 서비스로 보내요.',
                style: TextStyle(fontSize: 12, color: Color(0xFF505050)),
              ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message!,
                      style: const TextStyle(color: Color(0xFF9F300E)),
                    ),
                  ),
                ),
              if (results != null)
                ...results!.map(
                  (r) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(r.title),
                      subtitle: Text(r.address),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: () => setState(() {
                        selected = r;
                        results = null;
                        message = null;
                        if (name.text.trim().isEmpty) {
                          name.text = r.title.substring(
                            0,
                            r.title.length.clamp(0, 40),
                          );
                        }
                      }),
                    ),
                  ),
                ),
              if (selected != null) ...[
                const SizedBox(height: 20),
                Card(
                  color: const Color(0xFFE9F8F4),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: const Text('이 위치로 정했어요'),
                    subtitle: Text(selected!.address),
                    trailing: IconButton(
                      tooltip: '선택한 위치 해제',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() {
                        selected = null;
                        enabled = false;
                      }),
                    ),
                  ),
                ),
                if ((selected!.accuracy ?? 0) > radius)
                  Text(
                    '현재 위치 오차는 약 ${selected!.accuracy!.round()}m예요. 주소 검색으로 더 정확히 찾거나 감지 반경을 늘려주세요.',
                  ),
              ],
              if (isMobile) ...[
                const SizedBox(height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('여기를 떠날 때 알려주기'),
                  subtitle: const Text('선택한 위치와 별도로, 항상 위치 허용과 알림 권한이 필요해요.'),
                  value: enabled,
                  onChanged: (v) => setState(() => enabled = v),
                ),
                if (enabled) ...[
                  Text('이 범위를 벗어나면 알려줘요: ${radius.round()}m'),
                  Slider(
                    value: radius.clamp(100, 1000),
                    min: 100,
                    max: 1000,
                    divisions: 18,
                    label: '${radius.round()}m',
                    onChanged: (v) => setState(() => radius = v),
                  ),
                ],
              ] else
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    '웹에서는 장소별로 목록을 정리해요. 장소 이탈 알림은 모바일 앱에서 사용할 수 있어요.',
                  ),
                ),
              const SizedBox(height: 28),
              const Text(
                '위치를 고르지 않고 장소 이름만 저장해도 괜찮아요.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    ),
  );
}
