# App screenshots

`app_screenshot_preview.dart` reads the simulator's existing saved places and
trips once, closes the database, and opens the real Flutter screens with those
same places and their existing images in disposable memory repositories.
It does not insert, update or delete any normal app data. A two-person SpotSwipe
preview uses a memory copy of the existing Kyoto trip; no online group is created.
The normal app must already contain the Kyoto trip and its illustrated spots.

From the sibling `app-spotjar` checkout, preserve any existing preview entrypoint,
then copy the file and run it on the already booted iPhone Air:

```sh
cp ../web-spotjar/tools/app_screenshot_preview.dart lib/website_preview.dart
flutter run -d 431FB067-DB8C-4DE0-9F28-FBB67F4D645A \
  --target lib/website_preview.dart --dart-define=SCREENSHOTS_DE=true
```

Use `SCREENSHOTS_DE=false` for English. Capture the spot list, a drawn Jar result,
the SpotSwipe voting screen, the Vienna spot map and the Kathmandu day plan. Use spots
that already have an image. The existing spot images match the twelve PNG
illustrations in `../Marketing/spots_images/`; do not replace them with unrelated
web photos or empty demo spots.

```sh
xcrun simctl io 431FB067-DB8C-4DE0-9F28-FBB67F4D645A screenshot /tmp/captures/app-spot-swipe-de.png
python3 tools/export_screenshots.py /tmp/captures
```

Keep the complete capture, including map attribution. The exporter writes 560 ×
1216 px WebP/JPEG pairs for the iPhone Air's 1260 × 2736 px screen. Raw captures
remain outside the repository.

After capturing, quit the preview, restore any previous `lib/website_preview.dart`
and relaunch the normal `lib/main.dart` app. Restore its original language and
appearance if changed during capture. The normal app will show its original
stored places and trips.
