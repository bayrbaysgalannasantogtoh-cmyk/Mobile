import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const ink = Color(0xFF172C35);
  static const muted = Color(0xFF6D7F86);
  static const teal = Color(0xFF0A756C);
  static const tealDark = Color(0xFF075D57);
  static const mint = Color(0xFFE7F5F1);
  static const line = Color(0xFFE4EBE9);
  static const paper = Color(0xFFF7F9F8);
  static const coral = Color(0xFFED7258);
  static const outerBg = Color(0xFFDFE8E5);
}

/// CSS-ийн font-size / font-weight / letter-spacing(em) / line-height-ийг дууриана.
TextStyle ts(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.ink,
  double ls = 0,
  double? height,
}) {
  return GoogleFonts.manrope(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: ls * size,
    height: height,
  );
}

/// Цагаан карт (border + radius).
BoxDecoration cardBox({
  Color color = Colors.white,
  double radius = 16,
  List<BoxShadow>? shadow,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.line),
    boxShadow: shadow,
  );
}

const softShadow = [
  BoxShadow(color: Color.fromRGBO(28, 58, 52, .04), blurRadius: 15, offset: Offset(0, 5)),
];

const tealShadow = [
  BoxShadow(color: Color.fromRGBO(10, 117, 108, .18), blurRadius: 18, offset: Offset(0, 8)),
];

/// 128500 -> "128,500"
String money(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
