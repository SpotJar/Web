# SpotJar website

Static, bilingual website for [spotjar.app](https://spotjar.app). Plain HTML, CSS and vanilla JavaScript, with no build step, framework, analytics or external runtime requests.

The design follows the Flutter app's light palette and shapes in `app-spotjar/lib/ui/core/themes/`: cream `#F6F1E8`, cards `#FFFCF7`, charcoal `#2B2421`, petrol `#247E76` and orange `#F4772E`. Fredoka and Inter are self-hosted. JavaScript handles language preference, first-visit detection and store selection for the header download link. With JavaScript disabled, the header download link jumps to the section with both store links. Dedicated feature sections introduce Shake the Jar and SpotSwipe, alongside saving places, trip planning, packing, travel wishes, trip memories and medals.

## Structure

```text
index.html                  English landing page
de/index.html               German landing page
policy/ and imprint/        English legal pages
de/datenschutz/             German privacy policy
de/impressum/               German imprint
de/konto-loeschen/          German account deletion instructions
delete-account/            English account deletion instructions
t/ and j/                   Shared-trip and group-invite app links
css/base.css                Shared app palette, typography, header and footer
css/landing.css             Responsive landing-page layout
css/policy.css              Legal and app-link pages
js/lang.js                  Language detection and remembered language choice
js/download.js              App Store or Google Play selection for the header link
img/illustrations/          Optimized artwork copied from the app
img/                        Screenshots, logos, markers and app icons
fonts/                      Local variable WOFF2 fonts and licenses
images/badges/              App Store and Google Play badges
.github/workflows/pages.yml GitHub Pages deployment
```

## Run locally

```sh
python3 -m http.server 8000
```

Open <http://localhost:8000/de/> or <http://localhost:8000/>. The layout adapts to phone, tablet and desktop widths and respects reduced-motion preferences.

## Artwork

The illustrations come from `../app-spotjar/assets/images/illustrations/`. PNGs are optimized as transparent WebP images; the jar and map markers use the app's SVG originals.

| Website asset | App source |
| --- | --- |
| `spotjar-full.svg` | `jar/SpotJar_Jar_Complete_Full_Open.svg` |
| `save-a-spot.webp` | `onbaording_spotToJar.png` |
| `plan-a-trip.webp` | `onbaording_jarToTrip.png` |
| `pack-your-bag.webp` | `onbaording_packaging.png` |
| `backpack.svg` | `backpack.svg` |

The four `img/marker-*.svg` files come from `../app-spotjar/assets/images/marker/` (`marker_open.svg`, `marker_viewed.svg`, `marker_mustSee.svg`, and `marker_favorite.svg`).

Keep exported web artwork in `img/` so the existing deployment includes it. Source PNGs remain in the app. Screenshots have WebP sources and JPEG fallbacks in `img/`; update both language versions when replacing them.

The landing pages use current, localized app screenshots captured in the iPhone Air
simulator (iOS 26.4). They show the real Flutter screens with in-memory demo data,
using the light theme. Each language has its own WebP source and JPEG fallback,
exported at 560 × 1216 pixels:

| Website asset (`-de` / `-en`, WebP and JPEG) | Screen |
| --- | --- |
| `app-spot-list` | Saved places grouped by country |
| `app-shake-jar` | A spot drawn from the Jar |
| `app-spot-swipe` | Voting in the fictional Silver Bend group preview |
| `app-spot-map` | Fictional demo places on the native map |
| `app-trip-days` | Places arranged by travel day |

The save, trip and packing sections also use three localized dark-theme captures
with the `app-feature-` prefix. See [the capture and export instructions](tools/README.md).
The simulator fixtures are fictional and use AI-badged photos. Preserve visible
map attribution when replacing captures. Earlier, unused screenshots remain in
`img/` and `images/mocks/` as historical assets.

## Deploying

The existing GitHub Actions workflow deploys pushes to `main` to GitHub Pages. It copies the static files without a build step. This repository uses the custom domain `spotjar.app`; preserve `CNAME`, `.well-known/` and the `t/` and `j/` app-link pages.

English pages live at the root and German pages under `de/`. Keep both versions in sync, including language-switch links and `hreflang` metadata. Asset and navigation paths are relative so the site can also be previewed under a repository subpath.

On the default English URLs, the site uses the first supported browser language and falls back to English. The language switch in each footer saves the visitor’s choice for future visits.

## SEO upkeep

- Every indexable page carries its own title, description, Open Graph/Twitter card and JSON-LD in `<head>`. The social cards use `img/og-en.jpg` and `img/og-de.jpg` (1200×630).
- `tools/update_sitemap.py` writes `<lastmod>` into `sitemap.xml` from git history. The deploy workflow runs it, so dates stay honest. Run it locally after adding a page.
- After each deploy the workflow pings IndexNow. The key file is `8aa5193521f894bb182fa9723c702949.txt` in the repo root; the key is public by design.
- GitHub Pages cannot send custom HTTP headers. Each page sets a Content-Security-Policy and referrer policy through `<meta>`. HSTS, `X-Content-Type-Options` and `X-Frame-Options` need real response headers, for example from a CDN in front of the domain.
