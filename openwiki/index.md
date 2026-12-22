---
okf_version: "0.3"
---

# Files

- [Android clients](android-tv.md) - Native Android apps under android-tv/ (shared core module, TV app, phone/tablet app) that talk to the server's /api/v1. Covers wiring, token storage, the API client, player heartbeat and block logic, release signing and CI.
- [API v1 for native clients](api-v1.md) - The /api/v1 JSON API in web/routers/api_v1.py that serves the Android apps. Covers login and bearer tokens, home and catalog paging, search and requests, the play gate, and heartbeats.
- [Architecture and startup](architecture.md) - How main.py wires the web app, Telegram bot, downloader and database, and how a request flows from kid to parent.
- [Build, test and release](build-test-release.md) - Docker image, deployment, tests, CI workflows and release steps.
- [Configuration](configuration.md) - YAML and BRG_* environment configuration of TubeTamer.
- [Data layer](data-layer.md)
- [Internationalization](i18n.md) - Locale normalization, translation catalogs and language selection.
- [TubeTamer quickstart](quickstart.md) - What TubeTamer is, its components, how to run it and where to go next.
- [Telegram bot](telegram-bot.md)
- [Kid-facing web app](web-app.md) - FastAPI routes, middleware, caching, streaming and PWA of the web app.
- [YouTube extraction and downloads](youtube.md)
