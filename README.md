# Hallway

A bilingual (English and Arabic, full right-to-left) campus social app for university students: see what is happening on campus right now, and meet in real life. Built in Flutter with Riverpod, designed first in Google Stitch.

## Demo

![Android demo](screenshots/demo.gif)

Captured on an Android emulator. The same codebase builds for iOS.

## What it shows

- **Sign up and profile**: university email with a verified domain and a 6-digit code, then a short profile (major, year, interests).
- **Pulse**: a live campus feed with a live poll (one vote per student), posts with photos, and the **Same** button (one tap to say "me too").
- **Hangouts**: small plans any student can create and join (spots left, filters by day and category, an empty state that invites you to start one).
- **Moments**: photos and short clips taken with the in-app camera only (no gallery uploads), shared with everyone at the same hangout or event.
- **Events**: free QR tickets and a simulated gate scan that checks you in and awards a stamp; a shared moments album per event.
- **Clubs and circles**: your circles, a featured club, join and leave, and a group chat with a pinned note and polls.
- **Map**: a flat campus map of places and plans, never people, with a bottom sheet for the selected pin.
- **Passport**: your QR code, people met (simulated QR scan), and stamps.
- **Notifications, report and block**: an in-app notification list and an anonymous report sheet that can also block the author (their posts disappear from your feed).
- **Arabic and English**: switch on the welcome screen or from the passport header; the whole app mirrors to right-to-left.

## Screenshots

| Welcome | Sign up | Profile | Pulse |
|---|---|---|---|
| ![Welcome](screenshots/01-welcome.png) | ![Sign up](screenshots/02-signup.png) | ![Profile](screenshots/03-profile-setup.png) | ![Pulse](screenshots/04-pulse.png) |
| **Plans** | **Hangout** | **Moment camera** | **New hangout** |
| ![Plans](screenshots/05-plans.png) | ![Hangout](screenshots/06-hangout-detail.png) | ![Moment camera](screenshots/07-moment-camera.png) | ![New hangout](screenshots/08-create-hangout.png) |
| **No plans yet** | **Event ticket** | **Moments album** | **Clubs** |
| ![No plans](screenshots/09-plans-empty.png) | ![Ticket](screenshots/10-event-ticket.png) | ![Moments](screenshots/11-moments-album.png) | ![Clubs](screenshots/12-clubs.png) |
| **Group chat** | **Map** | **Passport** | **Notifications** |
| ![Chat](screenshots/13-group-chat.png) | ![Map](screenshots/14-map.png) | ![Passport](screenshots/15-passport.png) | ![Notifications](screenshots/16-notifications.png) |
| **Report and block** | **Pulse in Arabic (RTL)** | | |
| ![Report](screenshots/17-report-block.png) | ![Arabic](screenshots/18-pulse-arabic.png) | | |

## App flow

```mermaid
flowchart TD
  W[Welcome: pick English or Arabic] --> SU[Sign up with university email]
  SU --> CODE[Verify 6-digit code]
  CODE --> PR[Profile: major, year, interests]
  PR --> TABS{Five tabs}
  TABS --> P[Pulse: live feed]
  P --> POLL[Vote in live poll]
  P --> SAME[Tap Same]
  P --> REP[Report post, optionally block author]
  TABS --> PL[Plans]
  PL --> HG[Hangout detail] --> JOIN[Join, spot taken]
  HG --> CAM[Camera-only moment] --> SHARED[Shared with people at the plan]
  PL --> NEW[Create hangout] --> HG
  PL --> EV[Event] --> QR[QR ticket] --> GATE[Gate scan: checked in + stamp]
  EV --> ALB[Moments album]
  TABS --> M[Map: places and plans, never people] --> HG
  TABS --> CL[Clubs and circles] --> CHAT[Group chat]
  TABS --> PS[Passport: QR, people met, stamps]
  PS --> LANG[Switch language: RTL Arabic]
  TABS --> N[Notifications]
```

## Architecture

```
lib/
  app.dart                 MaterialApp, locale (en/ar, RTL), five-tab shell
  theme/tokens.dart        Colors, type scale and radii from the Stitch design (AA-checked)
  l10n/strings.dart        English and Arabic copy
  domain/models.dart       Person, Post, Poll, Plan, Moment, CampusEvent, Club, Stamp, MapPlace
  data/mock.dart           Realistic mock campus data
  state/providers.dart     Riverpod Notifiers: language, session, feed (Same, polls, report/block),
                           plans (join, create, moments), events (ticket, check in), clubs (chat),
                           passport (meet, stamps), notifications, tabs
  screens/                 Onboarding, Pulse, Plans/Hangouts/Events/Camera, Clubs/Chat, Map, Passport, Notifications
  ui/widgets.dart          Buttons, chips, cards, tab header, Same button, tab bar
design/                    The Stitch screens (HTML + PNG), DESIGN.md and brief.json this app is built from
test/                      Unit tests for the state, widget tests for every key flow
integration_test/          On-device screenshot run and the paced demo walkthrough
```

- **State**: Riverpod 3 `Notifier`s only. Every interaction (Same, vote, join, check in, block) is a pure state change, covered by unit tests.
- **Bilingual**: one `Lang` provider drives `MaterialApp.locale`, so Flutter mirrors layout, icons and paddings; Arabic text uses IBM Plex Sans Arabic, English uses Barlow Condensed and Oswald.
- **Privacy by design**: the map model only has places and plans; there is no location of people anywhere in the data.
- **No hardware in the demo**: camera, QR scanning and push are simulated behind a tap so the app runs on any emulator. The real versions plug in behind the same notifiers (camera package, a QR scanner, FCM/APNs).

## Run

```sh
flutter pub get
flutter run            # Android emulator or iOS simulator
flutter test           # unit + widget tests
```

Requires Flutter 3.35 or newer.
