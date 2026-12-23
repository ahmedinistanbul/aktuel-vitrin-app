import 'dart:math' as math;

import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.1 relative luminance of an sRGB colour.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG 2.1 contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // 4.5:1 is the WCAG AA minimum for text below 18 pt / 14 pt bold. Every
  // style here is small, so every one of them has to clear it.
  const surfaces = {'white card': VitrinColors.surface, 'page background': VitrinColors.page};

  test('the numbers in the docs still match the palette', () {
    expect(contrast(const Color(0xFF98A39C), VitrinColors.surface), closeTo(2.61, 0.01));
    expect(contrast(const Color(0xFF6B7A72), VitrinColors.page), closeTo(4.17, 0.01));
    expect(contrast(VitrinColors.muted, VitrinColors.surface), closeTo(4.90, 0.01));
    expect(contrast(VitrinColors.muted, VitrinColors.page), closeTo(4.53, 0.01));
  });

  test('secondary text reaches 4.5:1 on every surface it sits on', () {
    for (final entry in surfaces.entries) {
      final ratio = contrast(VitrinColors.muted, entry.value);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: 'muted on ${entry.key} is ${ratio.toStringAsFixed(2)}:1',
      );
    }
  });

  test('the unit price, labels and nav labels all use the readable grey', () {
    // The defect was 2.61:1: VitrinType.caption painted the unit price in
    // `faint`. These styles must never go back to a sub-4.5 colour.
    for (final style in [VitrinType.caption, VitrinType.label, VitrinType.navLabel]) {
      expect(style.color, VitrinColors.muted);
      final ratio = contrast(style.color!, VitrinColors.surface);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: '${style.fontSize}sp at $ratio:1');
    }
  });

  test('no text style paints itself in faint', () {
    final styles = <String, TextStyle?>{
      'display': VitrinType.display,
      'h1': VitrinType.h1,
      'h2': VitrinType.h2,
      'title': VitrinType.title,
      'bodyStrong': VitrinType.bodyStrong,
      'body': VitrinType.body,
      'label': VitrinType.label,
      'caption': VitrinType.caption,
      'badge': VitrinType.badge,
      'navLabel': VitrinType.navLabel,
    };
    for (final entry in styles.entries) {
      expect(entry.value?.color, isNot(VitrinColors.faint), reason: entry.key);
    }
  });
}
