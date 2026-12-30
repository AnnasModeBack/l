import 'package:flutter/material.dart';

Color parseHexColor(String hex, {Color fallback = const Color(0xFF4A9EFF)}) {
  try {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    if (clean.length == 8) {
      return Color(int.parse(clean, radix: 16));
    }
  } catch (_) {}
  return fallback;
}

String colorToHex(Color color) {
  final value = color.value.toRadixString(16).padLeft(8, '0').toUpperCase();
  return '#${value.substring(2)}';
}
