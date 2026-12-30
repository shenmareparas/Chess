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

This branch contains the **website** and its GitHub Pages export. For the Flutter app, see [`main`](https://github.com/shenmareparas/Chess/tree/main).

## Explore the site

The homepage demonstrates the Italian Game on the app’s Forest Mint board. Play, pause, replay, or step through **1. e4 e5 2. Nf3 Nc6 3. Bc4**. The floating menu provides section links, a light and dark theme switch, and a shortcut back to the top. Animations respect the device’s reduced-motion setting.

## Run locally

Use Node.js 24 and npm. From the repository root on `gh-pages`, run

```sh
npm ci
npm run dev
```

Open [localhost:3000/Chess/](http://localhost:3000/Chess/). The capital **C** matters because [Next.js](next.config.mjs) uses `/Chess` as the base path.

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

## Preview and publish

GitHub Pages serves the root of `gh-pages`. After editing the site, stop the development server and build the static export.

```sh
npm run build
```

[export.mjs](export.mjs) copies the three HTML pages, `_next/` and the contents of `public/` into the repository root. Edit the source files above because the next build replaces generated files.

To preview the exported pages from a checkout named `Chess`, run this command from the repository root.

```sh
python3 -m http.server 3000 --bind 127.0.0.1 --directory ..
```

1. Open the [homepage](http://127.0.0.1:3000/Chess/), [Privacy Policy](http://127.0.0.1:3000/Chess/privacy-policy.html) and [Terms of Use](http://127.0.0.1:3000/Chess/terms-of-use.html) directly.
2. Check the board controls, theme switch and navigation at phone and desktop widths.
3. Review `git status`. Commit the changed source and generated files together, including replaced files in `_next/` and any updated root assets. Keep [`.nojekyll`](.nojekyll) so Pages serves `_next/`.
4. Run `git push origin gh-pages` and verify the live links above after deployment.

## Credits

The icon and Classic pieces come from the [Flutter app](https://github.com/shenmareparas/Chess/tree/dedc516). Inter is distributed under the [SIL Open Font License](OFL.txt). The legal pages use the documents dated December 31, 2026 and contain no ads.
