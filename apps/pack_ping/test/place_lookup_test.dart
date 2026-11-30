import 'package:flutter_test/flutter_test.dart';
import 'package:pack_ping/models/checklist.dart';
import 'package:pack_ping/platform/place_lookup.dart';

void main() {
  test('기존 장소 데이터는 주소 필드 없이도 그대로 읽는다', () {
    final place = Place.fromJson({
      'id': 'home',
      'name': '집',
      'lat': 37.5,
      'lng': 127.0,
      'enabled': true,
      'radius': 150,
    });
    expect(place.address, isNull);
    expect(place.enabled, true);
    expect(place.lat, 37.5);
    final updated = Place(
      id: place.id,
      name: place.name,
      lat: place.lat,
      lng: place.lng,
      enabled: place.enabled,
      address: '서울특별시 중구 세종대로 110',
    );
    expect(Place.fromJson(updated.toJson()).address, updated.address);
  });
  test('주소 결과의 GeoJSON 경도 위도를 올바르게 바꾸고 잘못된 좌표는 제외한다', () {
    final result = PlaceLookup.parsePhoton({
      'features': [
        {
          'properties': {
            'name': '서울특별시청',
            'city': '서울특별시',
            'street': '세종대로',
            'housenumber': '110',
          },
          'geometry': {
            'coordinates': [126.9784, 37.5667],
          },
        },
        {
          'properties': {'name': '잘못된 결과'},
          'geometry': {
            'coordinates': [190, 100],
          },
        },
        {
          'properties': {},
          'geometry': {
            'coordinates': ['invalid', 37],
          },
        },
      ],
    });
    expect(result.single.title, '서울특별시청');
    expect(result.single.lat, 37.5667);
    expect(result.single.lng, 126.9784);
    expect(result.single.address, contains('세종대로 110'));
  });
  test('검색 실패 응답을 빈 결과로 숨기지 않는다', () {
    expect(
      () => PlaceLookup.parsePhoton({'error': 'unavailable'}),
      throwsFormatException,
    );
  });
}
