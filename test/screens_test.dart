import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hallway/app.dart';

/// Pixel-6-like phone: 412x915 logical.
Future<void> boot(WidgetTester t) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.625;
  addTearDown(t.view.reset);
  await t.pumpWidget(const ProviderScope(child: HallwayApp()));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

Future<void> signIn(WidgetTester t) async {
  await tap(t, 'get-started');
  await tap(t, 'verify');
  await tap(t, 'finish');
  expect(find.byKey(const Key('home')), findsOneWidget);
}

/// Load the real fonts so overflow checks match the device (tests default to Ahem).
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await l.load();
  }

  await load('Barlow Condensed', ['BarlowCondensed-Regular.ttf', 'BarlowCondensed-Medium.ttf', 'BarlowCondensed-SemiBold.ttf', 'BarlowCondensed-Bold.ttf']);
  await load('Oswald', ['Oswald.ttf']);
  await load('IBM Plex Sans Arabic', ['IBMPlexSansArabic-Regular.ttf', 'IBMPlexSansArabic-SemiBold.ttf']);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('onboarding: welcome, email sign up, profile, then Pulse', (t) async {
    await boot(t);
    expect(find.text('Get started'), findsOneWidget);
    await tap(t, 'get-started');
    expect(find.byKey(const Key('signup')), findsOneWidget);
    await tap(t, 'verify');
    expect(find.byKey(const Key('profile-setup')), findsOneWidget);
    await tap(t, 'interest-Debate');
    // Chips hug their label instead of stretching across the Wrap.
    expect(t.getSize(find.byKey(const Key('interest-Debate'))).width, lessThan(150));
    await tap(t, 'finish');
    expect(find.byKey(const Key('poll')), findsOneWidget);
  });

  testWidgets('Arabic flips the app to right to left', (t) async {
    await boot(t);
    await tap(t, 'lang-ar');
    expect(find.text('ابدأ'), findsOneWidget);
    expect(Directionality.of(t.element(find.byKey(const Key('welcome')))), TextDirection.rtl);
    await signIn(t);
    expect(find.text('النبض'), findsWidgets);
    expect(find.textContaining('قهوة مجانية'), findsOneWidget);
  });

  testWidgets('Pulse: vote, Same, report and block', (t) async {
    await boot(t);
    await signIn(t);
    await tap(t, 'poll-opt-0');
    expect(find.text('313 votes, 18 min left'), findsOneWidget);
    await tap(t, 'same-p1');
    expect(find.text('Same 85'), findsOneWidget);
    await tap(t, 'more-p1');
    expect(find.byKey(const Key('report-sheet')), findsOneWidget);
    await tap(t, 'send-report');
    expect(find.byKey(const Key('same-p1')), findsNothing);
  });

  testWidgets('Plans: join, detail, moment camera, create hangout, empty state', (t) async {
    await boot(t);
    await signIn(t);
    await tap(t, 'tab-plans');
    await tap(t, 'join-padel');
    expect(find.text('Joined'), findsOneWidget);
    await tap(t, 'plan-padel');
    expect(find.byKey(const Key('hangout-detail')), findsOneWidget);
    await tap(t, 'add-moment');
    expect(find.byKey(const Key('moment-camera')), findsOneWidget);
    await tap(t, 'shutter');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await tap(t, 'back');
    await tap(t, 'f-food');
    expect(find.byKey(const Key('plans-empty')), findsOneWidget);
    await tap(t, 'new-plan');
    expect(find.byKey(const Key('create-hangout')), findsOneWidget);
    await tap(t, 'post-plan');
    expect(find.byKey(const Key('hangout-detail')), findsOneWidget);
  });

  testWidgets('Events: QR ticket, gate check in, moments album', (t) async {
    await boot(t);
    await signIn(t);
    await tap(t, 'tab-plans');
    await tap(t, 'seg-events');
    await tap(t, 'event-fair');
    expect(find.byKey(const Key('ticket-qr')), findsOneWidget);
    await tap(t, 'simulate-scan');
    expect(find.text('Checked in'), findsOneWidget);
    await tap(t, 'open-album');
    expect(find.byKey(const Key('moments-album')), findsOneWidget);
  });

  testWidgets('Clubs chat, map, passport and notifications', (t) async {
    await boot(t);
    await signIn(t);
    await tap(t, 'tab-clubs');
    await tap(t, 'club-photo');
    await tap(t, 'open-chat');
    expect(find.byKey(const Key('group-chat')), findsOneWidget);
    await tap(t, 'send');
    expect(find.text('See you all in 210!'), findsOneWidget);
    await tap(t, 'back');
    await tap(t, 'tab-map');
    await tap(t, 'pin-quad');
    expect(find.text('Spring Food Fair, 6:00 pm'), findsOneWidget);
    await tap(t, 'bell');
    expect(find.byKey(const Key('notifications')), findsOneWidget);
    await tap(t, 'mark-read');
    await tap(t, 'back');
    await tap(t, 'tab-passport');
    expect(find.byKey(const Key('passport-card')), findsOneWidget);
    await tap(t, 'scan-passport');
    expect(find.text('39'), findsOneWidget);
  });
}
