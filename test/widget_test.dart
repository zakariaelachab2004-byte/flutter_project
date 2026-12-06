import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fashion_shop/theme/app_theme.dart';

void main() {
  test('RAJA premium theme exposes its core palette', () {
    expect(AppTheme.primary, const Color(0xFF00843D));
    expect(AppTheme.emerald, const Color(0xFF00A854));
    expect(AppTheme.background, const Color(0xFF03150E));
    expect(AppTheme.gold, const Color(0xFFC9A45C));
  });
}
