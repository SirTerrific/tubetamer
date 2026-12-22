---
type: system
title: Android clients
description: Native Android apps under android-tv/ (shared core module, TV app, phone/tablet app) that talk to the server's /api/v1. Covers wiring, token storage, the API client, player heartbeat and block logic, release signing and CI.
tags: [android-tv, android, kotlin, client, api-v1, player, ci]
verified:
  - by: openwiki/0.11.0
    at: 2026-12-22T18:23:13.541Z
sources:
  - id: openwiki-source-18058d84d84929bd61eb1d92
    resource: repo://.github/workflows/android-tv.yaml
  - id: openwiki-source-d23cdbeebfc8ffff0415f2aa
    resource: repo://android-tv/app/build.gradle.kts
  - id: openwiki-source-5da184846665d642aae3b5d9
    resource: repo://android-tv/core/src/main/java/com/sirterrific/tubetamer/api/TubeTamerApi.kt
  - id: openwiki-source-c27aa111df38b7dd55068232
    resource: repo://android-tv/core/src/main/java/com/sirterrific/tubetamer/AppContainer.kt
  - id: openwiki-source-ce73cee009964ead2c8069c6
    resource: repo://android-tv/core/src/main/java/com/sirterrific/tubetamer/data/SessionStore.kt
  - id: openwiki-source-f2beeabb51fafa9e7b164b88
    resource: repo://android-tv/core/src/main/java/com/sirterrific/tubetamer/data/TokenCipher.kt
  - id: openwiki-source-5e30a965142ddb0a11069aff
    resource: repo://android-tv/core/src/main/java/com/sirterrific/tubetamer/ui/PlayerViewModel.kt
  - id: openwiki-source-dfb9b526e7fc074eb66a2f81
    resource: repo://android-tv/mobile/build.gradle.kts
  - id: openwiki-source-1fd631de28a4ac2f38729127
    resource: repo://android-tv/settings.gradle.kts
generated: { by: "claude-code", at: "2026-12-22T18:23:13.541Z" }
---

# Android clients

`android-tv/` is one Gradle build with three modules:

| Module | Content |
| --- | --- |
| `:core` | API client, models, session and token storage, ViewModels, shared strings and images |
| `:app` | TV app (`com.sirterrific.tubetamer`) |
| `:mobile` | Phone and tablet app (`com.sirterrific.tubetamer.mobile`) |

Both apps depend on `:core` and only add their own screens. The apps hold no business rules. The server decides budgets, schedules and approval, and the apps react to what it says. The server side is described in [API v1](api-v1.md).

## Wiring

`AppContainer` is manual dependency wiring, one instance per process:

- one `OkHttpClient` (5 s connect, 20 s read timeout);
- `TubeTamerApi`, the typed client for `/api/v1`;
- `SessionStore`, backed by `TokenCipher`;
- `AuthRepository`;
- an image loader.

Thumbnails under `/thumb/...` need authentication. The image loader therefore uses a derived client with `Credentials.interceptor`. That interceptor adds the bearer header only when the request host and port match the signed-in server, so the token is never sent to other hosts.

## Session and token storage

`SessionStore` keeps server URL, encrypted token, signed-in profile and locale in DataStore preferences. Changing the server URL drops the stored token and profile, because a token issued by another server is meaningless. `TokenCipher` encrypts the token with an AES-256-GCM key generated inside the Android Keystore. `decrypt` returns null when data is damaged or the key is gone, for example after a restore on another device.

## API client

`TubeTamerApi` wraps each endpoint and returns an `ApiResult`. Some non-2xx statuses carry a meaningful body and come back as `Ok`: `play` accepts 403, 404 and 409, and `heartbeat` accepts 403. This lets the UI show a specific reason, such as time up or outside schedule. Home rows and channel pages are fetched with `catalog` in pages of 24.

## Player behaviour

`PlayerViewModel` plays one video at a time:

1. It calls `play`. A refusal becomes a `Blocked` state.
2. While the server is still downloading, it polls `downloadStatus` every 3 s and shows progress. It gives up after four consecutive `not_found` answers, and a 401 expires the session.
3. When the video is ready it builds the stream URL, subtitles and resume position.
4. While playing it counts seconds and sends a heartbeat every 30 s of real playback, or when the local countdown reaches zero.

Heartbeat failures are handled so watch time is neither lost nor double counted. On 401 the session is marked expired. On 409 (the server forgot the video) the seconds are kept and the video is reopened. On 400 or 403 the player is blocked. On 429, 5xx or network errors the seconds are added to the next report.

Both players pause when the app goes to the background.

## Release signing

The release signing config is read from `android-tv/keystore.properties`. That file and the `.jks` key stay out of git, and `deploy.sh` removes `android-tv/` from the server. `gradlew assembleRelease -PdebugSignedRelease` signs a minified build with the debug key for local checks only. Never distribute it.

## Localization and tests

The UI language follows the locale reported by the server and stored in the session. See [i18n](i18n.md). JVM unit tests live in `:core`. `:app` and `:mobile` each have Compose UI tests that need an emulator.

## CI

`.github/workflows/android-tv.yaml` ("Android TV Tests") runs on pushes to `main` and on pull requests that touch `android-tv/**`, and can also be started by hand. The `unit` job runs `testDebugUnitTest` and `assembleDebug` on JDK 21. The `ui` job needs `unit`, is skipped for pull requests, and runs `connectedDebugAndroidTest` on an API 30 Android TV emulator. See [build, test, release](build-test-release.md).
