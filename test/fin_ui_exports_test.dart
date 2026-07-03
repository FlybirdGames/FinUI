import 'package:fin_ui/fin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exports core FinUI APIs from the package entrypoint', () {
    expect(FUITokens.gap4, 4);
    expect(FUIColors.light.primary, isA<Color>());
    expect(FuiTheme.light(), isA<ThemeData>());
  });
}
