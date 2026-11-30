class Place {
  const Place({
    required this.id,
    required this.name,
    this.lat,
    this.lng,
    this.radius = 150,
    this.enabled = false,
    this.address,
  });
  final String id, name;
  final double? lat, lng;
  final double radius;
  final bool enabled;
  final String? address;
  factory Place.fromJson(Map<String, dynamic> j) => Place(
    id: j['id'] as String,
    name: j['name'] as String,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    radius: (j['radius'] as num?)?.toDouble() ?? 150,
    enabled: j['enabled'] == true,
    address: j['address'] as String?,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': lat,
    'lng': lng,
    'radius': radius,
    'enabled': enabled,
    'address': address,
  };
}

enum ItemKind { item, action }

class PackingItem {
  const PackingItem({
    required this.id,
    required this.name,
    this.placeId,
    this.done = false,
    this.kind = ItemKind.item,
    this.registrations = 1,
  });
  final String id, name;
  final String? placeId;
  final bool done;
  final ItemKind kind;
  final int registrations;
  bool get isAction => kind == ItemKind.action;
  factory PackingItem.fromJson(Map<String, dynamic> j) => PackingItem(
    id: j['id'] as String,
    name: j['name'] as String,
    placeId: j['placeId'] as String?,
    done: j['done'] == true,
    kind: j['kind'] == 'action' ? ItemKind.action : ItemKind.item,
    registrations: (j['registrations'] as int?) ?? 1,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'placeId': placeId,
    'done': done,
    'kind': kind.name,
    'registrations': registrations,
  };
}

class Checklist {
  Checklist({this.revision = 0, List<Place>? places, List<PackingItem>? items})
    : places = places ?? [],
      items = items ?? [];
  int revision;
  final List<Place> places;
  final List<PackingItem> items;
  factory Checklist.fromJson(Map<String, dynamic> j) {
    if (j['schema'] != 1) throw const FormatException('지원하지 않는 저장 형식입니다.');
    return Checklist(
      revision: j['revision'] as int,
      places: (j['places'] as List).map((v) => Place.fromJson(v)).toList(),
      items: (j['items'] as List).map((v) => PackingItem.fromJson(v)).toList(),
    );
  }
  Map<String, dynamic> toJson() => {
    'schema': 1,
    'revision': revision,
    'places': places.map((v) => v.toJson()).toList(),
    'items': items.map((v) => v.toJson()).toList(),
  };
  List<PackingItem> pending(String? placeId) =>
      items.where((i) => i.placeId == placeId && !i.done).toList();
  void saveItem(PackingItem item) {
    if (item.name.trim().isEmpty) throw ArgumentError('항목 이름을 입력하세요.');
    final index = items.indexWhere((i) => i.id == item.id);
    if (index < 0) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }

  void complete(String id, bool done) {
    final index = items.indexWhere((i) => i.id == id);
    if (index < 0) return;
    final i = items[index];
    items[index] = PackingItem(
      id: i.id,
      name: i.name,
      placeId: i.placeId,
      done: done,
      kind: i.kind,
      registrations: i.registrations,
    );
  }

  // Explicit registration counts only. Checking, undoing and widget completion do not add uses.
  void register(String id, String name, String? placeId, ItemKind kind) {
    final existing = items
        .where(
          (i) =>
              i.placeId == placeId &&
              i.kind == kind &&
              i.name.trim().toLowerCase() == name.trim().toLowerCase(),
        )
        .firstOrNull;
    if (existing != null && !existing.done) return;
    saveItem(
      PackingItem(
        id: existing?.id ?? id,
        name: name.trim(),
        placeId: placeId,
        kind: kind,
        registrations: (existing?.registrations ?? 0) + 1,
      ),
    );
  }

  List<PackingItem> suggestions(ItemKind kind) {
    final grouped = <String, PackingItem>{};
    for (final item in items.where((i) => i.kind == kind)) {
      final key = item.name.trim().toLowerCase();
      final count = (grouped[key]?.registrations ?? 0) + item.registrations;
      grouped[key] = PackingItem(
        id: item.id,
        name: item.name,
        kind: kind,
        registrations: count,
      );
    }
    final result = grouped.values.where((i) => i.registrations >= 3).toList();
    result.sort((a, b) {
      final order = b.registrations.compareTo(a.registrations);
      return order == 0 ? a.name.compareTo(b.name) : order;
    });
    return result.take(4).toList();
  }

  void savePlace(Place place) {
    if (place.name.trim().isEmpty) throw ArgumentError('장소 이름을 입력하세요.');
    final index = places.indexWhere((p) => p.id == place.id);
    if (index < 0 && places.length >= 20) throw StateError('장소는 최대 20개입니다.');
    if (index < 0) {
      places.add(place);
    } else {
      places[index] = place;
    }
  }

  void moveItem(String id, String? placeId) {
    if (placeId != null && !places.any((p) => p.id == placeId)) {
      throw StateError('옮길 장소가 없어졌어요. 다른 장소를 골라주세요.');
    }
    final item = items.where((i) => i.id == id).firstOrNull;
    if (item == null) return;
    saveItem(
      PackingItem(
        id: item.id,
        name: item.name,
        placeId: placeId,
        done: item.done,
        kind: item.kind,
        registrations: item.registrations,
      ),
    );
  }

  void deletePlace(String id) {
    places.removeWhere((p) => p.id == id);
    for (var n = 0; n < items.length; n++) {
      final i = items[n];
      if (i.placeId == id) {
        items[n] = PackingItem(
          id: i.id,
          name: i.name,
          done: i.done,
          kind: i.kind,
          registrations: i.registrations,
        );
      }
    }
  }
}
