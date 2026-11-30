import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hallway/app.dart';
import 'package:integration_test/integration_test.dart';

import 'harness.dart';

/// Paced walkthrough for the demo GIF: sign up, Pulse (vote + Same), join a hangout and
/// shoot a camera-only moment, open the event QR ticket and check in, the map, the passport,
/// then flip to Arabic (right to left).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo walkthrough', (t) async {
    await t.pumpWidget(const ProviderScope(child: HallwayApp()));
    await waitFor(t, find.byKey(const Key('welcome')));
    await pumpFor(t, 1000);
    debugPrint('POC_DEMO_START');
    await pumpFor(t, 1000);
    await onboard(t, settleMs: 1000);
    await pumpFor(t, 800);
    await tapKey(t, 'poll-opt-0', settleMs: 900);
    await tapKey(t, 'same-p1', settleMs: 1100);
    await tapKey(t, 'tab-plans', settleMs: 1100);
    await tapKey(t, 'join-padel', settleMs: 900);
    await tapKey(t, 'plan-padel', settleMs: 1300);
    await tapKey(t, 'add-moment', settleMs: 1200);
    await tapKey(t, 'shutter', settleMs: 2200);
    await tapKey(t, 'back', settleMs: 900);
    await tapKey(t, 'seg-events', settleMs: 900);
    await tapKey(t, 'event-fair', settleMs: 1300);
    await tapKey(t, 'simulate-scan', settleMs: 1600);
    await tapKey(t, 'back', settleMs: 900);
    await tapKey(t, 'tab-map', settleMs: 1100);
    await tapKey(t, 'pin-quad', settleMs: 1200);
    await tapKey(t, 'tab-passport', settleMs: 1400);
    await tapKey(t, 'lang-toggle', settleMs: 900);
    await tapKey(t, 'tab-pulse', settleMs: 1800);
    debugPrint('POC_DEMO_END');
    await pumpFor(t, 500);
  });
}
