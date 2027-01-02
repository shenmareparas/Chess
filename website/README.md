<p align="center">
  <img src="public/icon.png" width="96" height="96" alt="">
</p>

<h1 align="center">Chess Offline: Play 2 Player</h1>

<p align="center">
  <a href="https://shenmareparas.github.io/Chess/">Website</a> ·
  <a href="https://play.google.com/store/apps/details?id=com.shenmareparas.chess">Google Play</a> ·
  <a href="https://shenmareparas.github.io/Chess/privacy-policy.html">Privacy Policy</a> ·
  <a href="https://shenmareparas.github.io/Chess/terms-of-use.html">Terms of Use</a>
</p>

Play against Stockfish 19 or pass one phone between two players. Both modes work offline.

## Run locally

Use Node.js 24 and npm. From `website/`, run:

```sh
npm ci
npm run dev
```

Open [localhost:3000/Chess/](http://localhost:3000/Chess/). The capital **C** matters because [next.config.mjs](next.config.mjs) uses `/Chess` as the base path.

## Where to edit

| Change | Source |
| --- | --- |
| Homepage copy and sections | [app/page.jsx](app/page.jsx) |
| Shared header, layout and footer | [app/SitePage.jsx](app/SitePage.jsx) |
| Opening moves and playback controls | [app/Board.jsx](app/Board.jsx) |
| Floating menu and navigation links | [app/Flux.jsx](app/Flux.jsx) and [app/SiteLinks.jsx](app/SiteLinks.jsx) |
| Colors, responsive layout and motion | [app/style.css](app/style.css) |
| Legal documents | [Privacy Policy](app/privacy-policy/page.jsx) and [Terms of Use](app/terms-of-use/page.jsx) |
| App icon, chess pieces and font | [public/](public/) |

## Build and deploy

Build the static export locally (output goes to `website/out/`, which is gitignored):

```sh
npm run build
```

Pushes to `main` that touch `website/` automatically build and deploy to GitHub Pages via [`.github/workflows/pages.yml`](../.github/workflows/pages.yml). Make sure **Settings → Pages → Build and deployment → Source** is set to **GitHub Actions** in GitHub.

## Credits

The icon and Classic pieces come from the Flutter app in the repository root. Inter is distributed under the [SIL Open Font License](public/OFL.txt).
