import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A phone in portrait (logical dp).
const phone = Size(390, 844);

/// The smallest phone DESIGN.md §7 supports.
const smallPhone = Size(320, 568);

/// A tablet in landscape.
const tablet = Size(1194, 834);

/// Text scales DESIGN.md §7 requires, with the width each runs at.
const textScaleSweep = <(Size, double)>[
  (phone, 1.3),
  (phone, 1.6),
  (phone, 2),
  (smallPhone, 2),
];

/// Sets a logical [size] at device pixel ratio 1, reset after the test.
void setSurface(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// DESIGN.md §7 guidelines: tap targets, labels and text contrast.
///
/// Skeleton states pass `contrast: false`, because bones aren't text.
Future<void> expectAccessible(
  WidgetTester tester, {
  bool contrast = true,
}) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  if (contrast) {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }
  handle.dispose();
}
