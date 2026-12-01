import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pack_ping/theme.dart';

void main() {
  test('앱의 본문, 보조문구와 버튼 텍스트 대비는 4.5:1 이상이다', () {
    final pairs = <String, List<Color>>{
      '본문': [PackColors.ink, PackColors.paper],
      '보조문구와 완료 항목': [PackColors.muted, PackColors.paper],
      '선택한 탭과 칩': [PackColors.ink, PackColors.yellow],
      '텍스트 버튼': [PackColors.purple, PackColors.paper],
      '기본 버튼': [Colors.white, PackColors.purple],
      '완료 체크': [PackColors.yellow, PackColors.purple],
      '비활성 버튼': [PackColors.ink, PackColors.line],
    };
    for (final pair in pairs.entries) {
      final first = pair.value.first.computeLuminance();
      final second = pair.value.last.computeLuminance();
      final ratio =
          (math.max(first, second) + .05) / (math.min(first, second) + .05);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: '${pair.key}: $ratio');
    }
  });
}
