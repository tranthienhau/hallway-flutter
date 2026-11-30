import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fixed-time pumps instead of pumpAndSettle (snackbars and the camera flash keep frames coming).
Future<void> pumpFor(WidgetTester t, [int ms = 600]) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> waitFor(WidgetTester t, Finder f, {int timeoutMs = 30000}) async {
  final end = DateTime.now().add(Duration(milliseconds: timeoutMs));
  while (f.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) throw StateError('Timed out waiting for $f');
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapKey(WidgetTester t, String key, {int settleMs = 900}) async {
  final f = find.byKey(Key(key));
  await waitFor(t, f);
  await t.ensureVisible(f.first);
  await pumpFor(t, 250);
  await t.tap(f.first);
  await pumpFor(t, settleMs);
}

/// Scroll a list back to its top so screenshots are never taken mid-scroll.
Future<void> toTop(WidgetTester t, String listKey) async {
  final f = find.byKey(Key(listKey));
  if (f.evaluate().isEmpty) return;
  final pos = t.state<ScrollableState>(find.descendant(of: f, matching: find.byType(Scrollable)).first).position;
  pos.jumpTo(0);
  await pumpFor(t, 300);
}

/// Welcome -> email sign up -> profile -> home.
Future<void> onboard(WidgetTester t, {int settleMs = 900}) async {
  await tapKey(t, 'get-started', settleMs: settleMs);
  await tapKey(t, 'verify', settleMs: settleMs);
  await tapKey(t, 'finish', settleMs: settleMs);
  await waitFor(t, find.byKey(const Key('home')));
}
