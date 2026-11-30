import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationResult {
  const LocationResult({
    required this.title,
    required this.address,
    required this.lat,
    required this.lng,
    this.accuracy,
  });
  final String title, address;
  final double lat, lng;
  final double? accuracy;
}

class PlaceLookup {
  final Map<String, List<LocationResult>> _cache = {};

  // One fix per explicit tap. No position stream or background polling.
  Future<LocationResult> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('기기의 위치 서비스를 켜거나 주소로 찾아주세요.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('위치를 허용하지 않아도 괜찮아요. 주소 검색이나 장소 이름으로 등록할 수 있어요.');
    }
    final point = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LocationResult(
      title: '현재 위치',
      address: '현재 위치로 지정한 곳',
      lat: point.latitude,
      lng: point.longitude,
      accuracy: point.accuracy,
    );
  }

  Future<List<LocationResult>> search(String text) async {
    final query = text.trim();
    if (query.length < 2) throw ArgumentError('주소나 장소 이름을 두 글자 이상 입력해주세요.');
    if (_cache.containsKey(query)) return _cache[query]!;
    List<LocationResult> results;
    if (kIsWeb) {
      const endpoint = String.fromEnvironment(
        'PACKPING_WEB_GEOCODER',
        defaultValue: 'https://photon.komoot.io/api/',
      );
      final uri = Uri.parse(endpoint)
          .replace(queryParameters: {'q': query, 'limit': '5'});
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw StateError('검색 서비스가 잠시 쉬고 있어요. 잠시 후 다시 검색해주세요.');
      }
      results = parsePhoton(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      final coder = geocoding.Geocoding(locale: const Locale('ko', 'KR'));
      final points = await coder
          .locationFromAddress(query)
          .timeout(const Duration(seconds: 12));
      results = [];
      for (final point in points.take(5)) {
        var address = query;
        try {
          final marks = await coder
              .placemarkFromCoordinates(point.latitude, point.longitude)
              .timeout(const Duration(seconds: 4));
          if (marks.isNotEmpty) {
            final p = marks.first;
            final parts = [
              p.administrativeArea,
              p.locality,
              p.subLocality,
              p.street,
            ].whereType<String>().where((v) => v.isNotEmpty).toSet();
            if (parts.isNotEmpty) address = parts.join(' ');
          }
        } catch (_) {
          /* Coordinates are still usable if reverse lookup fails. */
        }
        results.add(
          LocationResult(
            title: query,
            address: address,
            lat: point.latitude,
            lng: point.longitude,
          ),
        );
      }
    }
    _cache[query] = results;
    return results;
  }

  static List<LocationResult> parsePhoton(dynamic json) {
    if (json is! Map || json['features'] is! List) {
      throw const FormatException('검색 결과를 읽지 못했어요.');
    }
    final results = <LocationResult>[];
    for (final feature in json['features'] as List) {
      if (feature is! Map) continue;
      final geometry = feature['geometry'];
      final props = feature['properties'];
      if (geometry is! Map || props is! Map) continue;
      final c = geometry['coordinates'];
      if (c is! List || c.length < 2 || c[0] is! num || c[1] is! num) continue;
      final lng = (c[0] as num).toDouble(), lat = (c[1] as num).toDouble();
      if (!lat.isFinite || !lng.isFinite || lat.abs() > 90 || lng.abs() > 180) {
        continue;
      }
      final parts = ['city', 'district', 'street', 'housenumber']
          .map((key) => props[key])
          .whereType<String>()
          .where((v) => v.isNotEmpty)
          .toSet();
      final title =
          props['name'] as String? ?? props['street'] as String? ?? '검색된 위치';
      results.add(
        LocationResult(
          title: title,
          address: parts.isEmpty ? title : parts.join(' '),
          lat: lat,
          lng: lng,
        ),
      );
    }
    return results;
  }
}
