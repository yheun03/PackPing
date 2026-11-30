import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/checklist.dart';

const mobileChannel = MethodChannel('pack_ping/native');

bool get isMobile =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android);

class ChecklistStore {
  static const key = 'pack_ping.checklist.v1';
  Future<Checklist> read() async {
    String? raw;
    if (isMobile) {
      raw = await mobileChannel.invokeMethod<String>('read');
    } else {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      raw = preferences.getString(key);
    }
    return raw == null ? Checklist() : Checklist.fromJson(jsonDecode(raw));
  }

  // Native compare-and-set retries against the latest widget revision.
  Future<Checklist> update(void Function(Checklist) change) async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final state = await read();
      final expected = state.revision;
      change(state);
      state.revision++;
      final raw = jsonEncode(state.toJson());
      if (isMobile) {
        final saved = await mobileChannel.invokeMethod<bool>('save', {
          'expected': expected,
          'json': raw,
        });
        if (saved != true) continue;
      } else {
        final saved = await (await SharedPreferences.getInstance()).setString(
          key,
          raw,
        );
        if (!saved) throw StateError('저장하지 못했습니다. 브라우저 저장 공간을 확인하세요.');
      }
      return state;
    }
    throw StateError('다른 화면에서 데이터가 변경됐습니다. 다시 시도하세요.');
  }
}
