# App screenshots

The landing pages use native iPhone Air captures in WebP with JPEG fallbacks.
Fixtures use fictional places with AI-badged photos, and the website preview
disables seasonal decorations.

## Feature section screenshots

The save, trip and packing sections use the dark appearance from the reference
artwork. Build the preview from the sibling `app-spotjar` checkout and use a
separate booted iPhone Air simulator:

```sh
flutter build ios --simulator --debug --target tool/website_feature_preview.dart \
  --dart-define=SPOTJAR_WEBSITE_PREVIEW=true
bash tool/capture_website_features.sh SIMULATOR_UDID /tmp/spotjar-feature-captures
```

From this website checkout, export the three captures per language:

```sh
python3 tools/export_screenshots.py /tmp/spotjar-feature-captures --features
```

## Gallery and other feature screenshots

Export the existing light-theme gallery, Shake the Jar and SpotSwipe captures
with the same exporter and omit `--features`:

```sh
python3 tools/export_screenshots.py /tmp/spotjar-captures
```

The exporter writes 560 × 1216 px WebP/JPEG pairs. Keep the complete capture,
including map attribution. Raw screenshots remain outside the repository.
