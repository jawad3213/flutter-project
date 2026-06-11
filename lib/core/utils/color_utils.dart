import 'package:flutter/material.dart';

class AppColorUtils {
  const AppColorUtils._();

  static Color fromHex(
    String? value, {
    Color fallback = const Color(0xFF607D8B),
  }) {
    if (value == null) {
      return fallback;
    }
    final String normalized = value.replaceFirst('#', '').trim();
    final int? parsed = int.tryParse(normalized, radix: 16);
    if (parsed == null) {
      return fallback;
    }
    return switch (normalized.length) {
      6 => Color(0xFF000000 | parsed),
      8 => Color(parsed),
      _ => fallback,
    };
  }
}
