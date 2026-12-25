# NotchStats

[English](README.en.md) | [中文](README.md)

A macOS **notch dashboard** built with AppKit + Swift: hover the top-center notch to open a floating panel with system monitoring, markets, AI news/learning, focus timers, music, GitHub discovery, AI impact notes, and research/trading hubs.

> Single-file Swift app (`main.swift`, ~800 KB). No Electron, no third-party packages. Built for macOS 13+.

![NotchStats dino plugin](docs/notch-dino.png)

## Features

- **Notch-attached panel**: hover to open, liquid grow/shrink animation, attached under the notch; no persistent capsule.
- **System**: CPU / memory / network / battery / disk cards, process Top, safe memory cleanup, screen off, sleep, menu-bar mini mode, themes, weather background (snow / rain / sunrise / moon).
- **Markets**: BTC / ETH / SOL / BNB / XRP / DOGE + gold (PAXG/USDT spot proxy), 24h change, mini chart, macro calendar (NFP / Fed / CPI etc.), AI-generated market impact notes.
- **AI News**: aggregated headlines with in-panel Chinese summaries / translation, search and categories.
- **AI Learning**: 20-part AI curriculum, prompts, quizzes, spaced review, daily report.
- **Focus**: Pomodoro, custom countdowns, progress bar, scrolling quotes (long-text friendly, no character limit).
- **Dino Runner**: 13th plugin icon in the notch dock; jump over cacti with Space / ↑ / click, speed ramps with score, high score stored locally.
- **Music**: local audio files / folders and NetEase Cloud Music online search (VIP/copyright tracks may be unavailable).
- **GitHub Discover**: weekly hot projects and categories; optional `GITHUB_TOKEN` for higher rate limits.
- **AI Impact Atlas / Info Gap**: macro & AI-impact notes and a weekly information-gap journal.
- **R1 / Chan research hubs**: R1 paper research (A0/A1) and Chan structure views. These are research/paper only — **no orders, no API keys, no real money**. They are designed to work with the optional NotchTrade companion.
- **Alerts & privacy lock**: keyword/price/countdown alerts, fingerprint/password lock, notification sounds, night DND.
- **English / 中文 UI**, settings, launch-at-login, extensions (clipboard history, reminders, calendar).

## Requirements

- macOS 13 Ventura or newer
- Xcode Command Line Tools (`xcode-select --install`) or Xcode
- Swift 5 toolchain

## Build & run

Clone into `~/NotchStats` (the built-in dev tools and update button assume this path):

```bash
git clone https://github.com/nanchangj/NotchStats.git ~/NotchStats
cd ~/NotchStats
./scripts/build.sh          # builds build/NotchStats.app and installs to ~/Applications
```

Build only (do not install / launch):

```bash
BUILD_ONLY=1 ./scripts/build.sh
```

The script builds `build/NotchStats.app`, copies `Support/Info.plist` and `Resources/`, and ad-hoc signs the bundle. You can also open `build/NotchStats.app` directly.

Then hover the top-center notch. If macOS asks for Calendar / Reminders access on first use, grant it (or skip; other features work).

> The open-source build uses bundle id `com.notchtrade.notchstats` and is separate from any earlier private build.

## Optional integrations (not bundled)

- **NotchTrade**: the trading terminal / paper-trading / R1 ledger companion is **not included in this repository**. The R1, Chan and "open terminal" handoff buttons look for `~/Applications/NotchTrade.app`; without it those buttons may show a "not found" message. Core NotchStats features work standalone.
- **DeepSeek Harness / Codex / agent-bridge / notch-progress**: the "Collab Desk" / Dev Deck panels are optional power-user integrations for a local DSH + Codex workflow. Their helper scripts are not bundled; those panels may show missing-script messages. They are not required to build or use the dashboard.
- **DeepSeek API**: optional AI translation / summarization reads a local key file at `~/.deepseek_api_key`; if absent, NotchStats falls back to other free translation behavior or shows the original text.
- **AI logos / demo music / school crest / M5 image**: removed from this repository for trademark, copyright and privacy reasons. The code falls back gracefully. Add your own assets to `Resources/` if you want them — see `Resources/README.md`.

## Data & privacy

- Settings are stored locally in `UserDefaults` (`com.notchtrade.notchstats`); progress, R1 mirror and other app data live under `~/Library/Application Support/NotchStats/`.
- Network data comes from public endpoints (Binance spot data, public macro/AI-news pages, GitHub API, NetEase music search, etc.). No API keys, brokerage credentials or order execution are built in. **NotchStats never places trades.**
- Calendar / Reminders are read only after macOS permission is granted; clipboard history records text only (up to 20 items) when enabled.
- R1 / Chan / market material is research and paper tracking only, not investment advice. Past or simulated performance does not guarantee future results.

## Assets

The source references optional visual/audio assets by filename. Missing assets fall back to system symbols or text. See `Resources/README.md` for names if you want to supply your own.

## Known limitations

- It is a personal dashboard project, not a hardened security product; review the code before running it on a machine with sensitive data.
- The AI news / macro data sources are public pages and endpoints that may change or rate-limit.
- The notch-attached panel is tuned for a MacBook with a notch; other displays work but positioning may need adjustment.
- Online music is subject to NetEase availability / copyright restrictions.
- The NotchTrade handoff and R1 ledger are optional and require that separate app.

## License

MIT — see [LICENSE](LICENSE).

Contributions and forks are welcome. If you find a bug or want a feature, open an issue or PR.
