# SENTIX

A stock market viewer for Flutter with live quotes and crowd sentiment, backed by a small Node scraper API.

SENTIX tracks 25 large-cap tickers, pulls prices and 5-day sparklines from Yahoo Finance, and scores sentiment from StockTwits posts and Google News headlines. Everything is cached server-side for an hour, so the app stays responsive and the upstream sources stay un-hammered.

## Features

- **Live market cards** — price, daily and 5-day change, sparkline, and company branding per ticker
- **Sentiment score** — derived from StockTwits message streams and Google News RSS headlines
- **Market session clock** — countdown to the next US market open or close
- **Pinned tickers** — pin your watchlist to the top, persisted locally
- **Profiles** — pick a Trader / Analyst / Executive persona, stored in SQLite
- **Runs everywhere** — web, Android, iOS, Windows, macOS, Linux from one codebase

## Architecture

```
lib/                  Flutter app
  features/           screens: splash, login, home, news, predict, profile, settings
  repositories/       API client, 1-hour cache, pin + profile persistence
  database/           sqflite (SQLite) helper
  core/               models and theme
backend/
  server.js           Express API, logo proxy, serves the built web app
  src/services/       Yahoo quote scraper, sentiment scraper, cache manager, seed data
```

The app resolves its API base URL automatically: a build-time `API_URL`, then the hosting domain on web, then `127.0.0.1:8000` on Android (via `adb reverse`), then localhost.

## Getting started

Needs the Flutter SDK (Dart ^3.12.1) and Node 20+.

```bash
# 1. Backend
cd backend && npm install && npm start      # serves on :8000

# 2. App
flutter pub get
flutter run
```

On Windows, `start.bat` launches the backend and the web app together; `start_phone.bat` does the same for a USB-connected Android phone, setting up `adb reverse` for you. Both scripts print a hardcoded LAN IP — replace it with your own if you connect over Wi-Fi.

```bash
flutter test          # widget tests
```

## API

| Endpoint | Description |
|---|---|
| `GET /` | Health check, tracked ticker count, last refresh time |
| `GET /api/v1/stocks` | All tracked stocks; `?refresh=true` forces a re-scrape |
| `GET /api/v1/stocks/:ticker` | One stock |
| `GET /api/v1/stocks/:ticker/logo` | Company logo, proxied and cached |

Optional environment variables: `PORT` (default 8000) and `LOGO_DEV_TOKEN` for higher-quality logos via [logo.dev](https://logo.dev).

## Deployment

[render.yaml](render.yaml) deploys the backend to Render as a free web service. Build the web app with `flutter build web` and the backend will serve it from `build/web`.

## Caveats

Market and sentiment data is scraped from public endpoints that carry no uptime guarantee and can change without notice; the backend falls back to bundled seed data when a scrape fails. **For informational use only — this is not financial advice.**

## Contributors

- **[Ngo Le Minh Phuc](https://github.com/ngoleminhphuc1011)** — author and maintainer
- **Claude** (Opus 5, via [Claude Code](https://claude.com/claude-code)) — pair programming on the backend scrapers, cross-platform API resolution, and project documentation

## License

[MIT](LICENSE)
