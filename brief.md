# Hallway - Source Brief

## Title
Hallway - bilingual campus social app

## Description
Hallway shows university students what is happening on their campus right now and helps them meet in real life. Students sign up with a university email, post and react on a live campus feed (Pulse) with polls and a one-tap "Same" button, create and join small hangouts, share camera-only moments with the people at the same hangout or event, chat in clubs and circles, get QR tickets for events and check in at the gate, browse a map of places and plans (never people), and collect a passport of people met and stamps. The whole app runs in English and Arabic with a full right-to-left layout.

## Store links
Not yet published. Proof of concept.

## Platform
Android demo, iOS-ready codebase (Flutter).

## Category
Social networking / campus life.

## Features
- University email sign up with a verified domain and a 6-digit code; short profile (major, year, interests)
- Pulse: live campus feed, live poll with one vote per student, posts with photos, the Same button, compose
- Hangouts: small plans anyone can create and join; spots left; filters by day and category; empty state
- Moments: in-app camera only (photo or 15 s clip), shared with everyone at the same hangout or event; event moments album
- Events: free QR tickets, simulated gate scan that checks in and awards a stamp
- Clubs and circles: my circles, featured club, join/leave, group chat with pinned note and polls
- Map of places and plans, never people
- Passport: personal QR code, people met (simulated scan), stamps
- Notifications list, anonymous report with optional block (blocked author's posts disappear)
- English and Arabic, full RTL, switchable on the welcome screen and from the passport header

## Tech stack
- Flutter 3.35, Dart 3.9
- Riverpod 3 (`Notifier`) for all state
- qr_flutter for ticket and passport QR codes
- Fonts: Barlow Condensed + Oswald (English), IBM Plex Sans Arabic (Arabic), bundled
- Design: Google Stitch (18 screens, design system P29 "electric cyan"), copied into `design/`
- Tests: unit tests (state), widget tests (every key flow, real fonts), integration_test screenshot and demo runs on an Android emulator in GitHub Actions
- Stack reason: the job asks for iOS and Android with Arabic RTL and does not name a framework, so the owner's default (Flutter + Riverpod) was used; Flutter's built-in RTL mirroring fits the bilingual requirement.

## Industry
Education / student life, social.

## Metrics
Unpublished POC, no usage metrics. Built as a slice of a version 1 that also needs a backend, a university dashboard and an admin dashboard.

## Research notes
- Verified: every interaction in the demo runs on the real app on an Android emulator (screenshots and GIF are captured, not mocked up).
- Mocked: all data is in-memory (students, posts, plans, clubs, events). Camera, QR gate scanning, push notifications and email delivery are simulated behind a tap so the demo runs with no hardware.
- Slice built: the student mobile app only. Next steps: backend (auth with university SSO or email OTP, feed, plans, chat via WebSockets, media storage), push (FCM/APNs), moderation pipeline for reports, the university web dashboard (clubs, events, announcements, group-level analytics), the admin web dashboard (moderation, users, approvals) and a small waitlist website.
- Privacy: the map model only contains places and plans; no person location is stored or shown.
- Known design issues from the Stitch QA (fixed in the app tokens, not in the Stitch HTML): some Stitch screens had text on photos below 4.5:1 contrast; the app puts dark scrims behind text on photos and uses the AA-checked colors.
- Design QA (screenshot mode, capture run 46394815111): 97/100, grade A, no Critical or Major. Known Minor issues: map Food/Study filters have no matching pins yet; "Add to calendar" is not wired and does not look disabled; Arabic poll percentages use Latin digits; on a 6.1" screen the hangout moments start under the sticky Join bar.
- Stitch QA: some Stitch HTML screens had text on photos below 4.5:1; the app uses the AA-checked tokens and dark scrims instead.
