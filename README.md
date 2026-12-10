<a href='https://play.google.com/store/apps/details?id=com.shenmareparas.chess'><img alt='Chess App Icon' src="https://github.com/shenmareparas/Chess/assets/112749923/54c38dbd-7a06-416e-8419-09f27654cbcd" width="140"/></a>

# Chess Offline: Play 2 Player

An offline chess application built with **Flutter**, **chessground** (by Lichess), and **Stockfish 19** (`multistockfish`). Supports single-player matches against Stockfish, local two-player games, customizable boards and piece sets, time controls, and automatic game save/resume.

<a href='https://play.google.com/store/apps/details?id=com.shenmareparas.chess'><img alt='Get it on Google Play' src='https://play.google.com/intl/en_us/badges/images/generic/en_badge_web_generic.png' width='240px'/></a>

## Screenshots

<p align="center">
  <img src="screenshots/slide1.png" width="19%" alt="Slide 1"/>
  <img src="screenshots/slide2.png" width="19%" alt="Slide 2"/>
  <img src="screenshots/slide3.png" width="19%" alt="Slide 3"/>
  <img src="screenshots/slide4.png" width="19%" alt="Slide 4"/>
  <img src="screenshots/slide5.png" width="19%" alt="Slide 5"/>
</p>

## Features

- **Game Modes**:
  - **Single Player (vs. Stockfish 19)**: 6 difficulty presets (`400–2000 ELO`) plus Custom ELO (`400–3000`). Levels 1–2 include a randomized blunder pass (60% / 25% random legal moves) with `Skill Level 0`; Levels 3–6 and Custom ELO use `UCI_LimitStrength` and `UCI_Elo` with scaled think times (`300ms–2000ms`). AI moves avoid and never trigger threefold-repetition draws.
  - **Two Player**: Offline pass-and-play with 4 orientation modes (`Fixed`, `Auto-Rotate Board`, `Flip Pieces Each Turn`, `Flip Opponent Pieces`).
- **Time Controls**: Presets (`None`, `5m`, `10m`, `15m`, `20m`) or custom (`1–180m`), with optional Fischer Increment or USCF Simple Delay (`None`, `3s`, `5s`, `7s`, `10s`, or custom `1–30s`).
- **Gameplay**: Drag-and-drop, tap-to-move, premoves, interactive move history review, PGN/FEN export, undo/redo (with optional ad-free Unlimited Undos Pack and Restore Purchases), captured pieces display, interactive Piece Guide, and automatic save/resume.
- **Customization**: 9 board/UI themes, 6 piece styles with `Black & White` or `Match App Theme` piece colors (featuring theme-tuned luxury palettes and crisp silhouette outlines), toggleable coordinates/hints/history, sound effects, and haptic feedback.
- **Responsive Layout**: Edge-to-edge board on phones and adaptive fullscreen/dual-pane layouts on foldables and tablets.

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter (Dart >= 3.0.0) |
| Architecture | MVVM with `provider` (`AppModel` ViewModel) |
| Board Rendering | `chessground` (Lichess) |
| AI Engine | `multistockfish` (Stockfish 19 + embedded NNUE) |
| Rules / PGN / FEN | `dartchess` & custom bitboard/move engine |
| Persistence | `shared_preferences` |
| Audio | `sound_effect` |

## Getting Started

### Prerequisites

- Flutter SDK (`>= 3.0.0`)
- Dart SDK
- Xcode (for iOS) or Android SDK (for Android)

### Setup & Run

```bash
git clone https://github.com/shenmareparas/Chess.git
cd Chess
flutter pub get
flutter run
```

### Analysis & Tests

```bash
flutter analyze
flutter test
```

## Project Structure

```text
lib/
├── main.dart                 # App entry point & initialization
├── model/                    # AppModel (ViewModel), GameState, themes, preferences
├── logic/                    # ChessBoard, GameController, StockfishService, timers, audio, storage
└── views/                    # MainMenuView, ChessView, SettingsView, PieceGuideView, components
```

## License

This project is licensed under the terms of the [LICENSE](LICENSE) file.
