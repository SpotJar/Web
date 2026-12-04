# App screenshots

The website uses five iPhone Air screenshots in German and English. The preview
in the sibling app checkout opens the real Flutter screens with seven fictional
places and nine sample trips. Each place uses a generated photo with an AI badge
added by the preview build. Seasonal decorations are disabled in this build so
the screenshots show the standard app design year-round. The trip and place
data are held in memory.

Boot a separate iPhone Air simulator so installing the preview leaves the normal
app installation alone. From the sibling `app-spotjar` checkout, run:

```sh
flutter build ios --simulator --debug --target tool/website_preview.dart \
  --dart-define=SPOTJAR_WEBSITE_PREVIEW=true
bash tool/capture_website_preview.sh SIMULATOR_UDID /tmp/spotjar-captures
```

The capture script also saves the German trip overview and leaves it open in the
simulator. From this website checkout, export the five screenshots per language:

```sh
python3 tools/export_screenshots.py /tmp/spotjar-captures
```

The exporter writes 560 × 1216 px WebP/JPEG pairs. Keep the complete capture,
including the map attribution. Raw screenshots remain outside the repository.
