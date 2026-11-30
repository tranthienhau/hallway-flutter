# Regenerating the screenshots and demo GIF

The screenshots and `screenshots/demo.gif` are captured from the real app on an Android emulator by a GitHub Actions workflow.

## On GitHub Actions

```sh
gh workflow run capture.yml -R tranthienhau/hallway-flutter --ref main
gh run watch <run-id> -R tranthienhau/hallway-flutter --exit-status
gh run download <run-id> -R tranthienhau/hallway-flutter -n capture -D screenshots-new
```

The `capture` artifact holds `NN-name.png` (one per key screen) and `demo.gif`. A `capture-debug` artifact keeps the logcat and the raw recording when something fails.

## How it works

1. `capture.yml` builds two debug APKs before the emulator boots: `integration_test/screenshot_test.dart` and `integration_test/demo_test.dart`.
2. `.github/scripts/capture-emulator.sh flutter` boots a Pixel 6 emulator (API 34, x86_64, KVM) and runs `flutter drive` with `test_driver/integration_test.dart`, which writes every `binding.takeScreenshot('NN-name')` to `screenshots/NN-name.png`.
3. It then records the screen while the demo walkthrough runs. The demo prints `POC_DEMO_START` and `POC_DEMO_END`; the script cuts the recording to that window and converts it to a 12 fps, 300 px wide GIF with an ffmpeg palette pass.
4. The run fails if there are fewer than 3 PNGs or no GIF, so a green run always has usable media.

The tests use fixed-time pumps (`pumpFor`) instead of `pumpAndSettle`, and tap widgets by `Key`.

## Locally (Android emulator)

```sh
flutter pub get
flutter drive --driver test_driver/integration_test.dart --target integration_test/screenshot_test.dart -d emulator-5554
```
