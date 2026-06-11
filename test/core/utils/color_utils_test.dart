import 'package:flutter/material.dart';
import 'package:flutter_project/core/utils/color_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppColorUtils.fromHex', () {
    test('adds an opaque alpha channel to six-digit colors', () {
      expect(AppColorUtils.fromHex('FF5A4F'), const Color(0xFFFF5A4F));
    });

    test('preserves eight-digit ARGB colors', () {
      expect(AppColorUtils.fromHex('8057D56D'), const Color(0x8057D56D));
    });

    test('uses fallback for malformed colors', () {
      expect(AppColorUtils.fromHex('not-a-color'), const Color(0xFF607D8B));
    });
  });
}
