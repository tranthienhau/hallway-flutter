import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hallway/app.dart';
import 'package:integration_test/integration_test.dart';

import 'harness.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture key screens', (t) async {
    await t.pumpWidget(const ProviderScope(child: HallwayApp()));
    await binding.convertFlutterSurfaceToImage();
    await waitFor(t, find.byKey(const Key('welcome')));

    Future<void> shot(String name) async {
      await pumpFor(t, 1000);
      await binding.takeScreenshot(name);
    }

    await shot('01-welcome');
    await tapKey(t, 'get-started');
    await shot('02-signup');
    await tapKey(t, 'verify');
    await shot('03-profile-setup');
    await tapKey(t, 'finish');
    await waitFor(t, find.byKey(const Key('poll')));
    await tapKey(t, 'poll-opt-0', settleMs: 300);
    await tapKey(t, 'same-p2', settleMs: 300);
    await toTop(t, 'pulse-list');
    await shot('04-pulse');

    await tapKey(t, 'tab-plans');
    await shot('05-plans');
    await tapKey(t, 'plan-padel', settleMs: 1200);
    await shot('06-hangout-detail');
    await tapKey(t, 'add-moment', settleMs: 1200);
    await shot('07-moment-camera');
    await tapKey(t, 'shutter', settleMs: 2000);
    await tapKey(t, 'back');
    await tapKey(t, 'new-plan', settleMs: 1200);
    await shot('08-create-hangout');
    await tapKey(t, 'back');
    await tapKey(t, 'f-food');
    await shot('09-plans-empty');
    await tapKey(t, 'f-food');
    await tapKey(t, 'seg-events');
    await tapKey(t, 'event-fair', settleMs: 1200);
    await shot('10-event-ticket');
    await tapKey(t, 'open-album', settleMs: 1200);
    await shot('11-moments-album');
    await tapKey(t, 'back');
    await tapKey(t, 'back');
    await tapKey(t, 'seg-hangouts');

    await tapKey(t, 'tab-clubs');
    await shot('12-clubs');
    await tapKey(t, 'open-chat', settleMs: 1200);
    await shot('13-group-chat');
    await tapKey(t, 'back');

    await tapKey(t, 'tab-map');
    await shot('14-map');
    await tapKey(t, 'tab-passport');
    await shot('15-passport');
    await tapKey(t, 'bell', settleMs: 1200);
    await shot('16-notifications');
    await tapKey(t, 'back');

    await tapKey(t, 'tab-pulse');
    await toTop(t, 'pulse-list');
    await tapKey(t, 'more-p1', settleMs: 1200);
    await shot('17-report-block');
    await t.tapAt(const Offset(20, 60));
    await pumpFor(t, 800);

    await tapKey(t, 'tab-passport');
    await tapKey(t, 'lang-toggle');
    await tapKey(t, 'tab-pulse');
    await toTop(t, 'pulse-list');
    await shot('18-pulse-arabic');
  });
}
