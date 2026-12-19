# Aktuel Vitrin — Mobile App Architecture

Status: **v1 draft — for review** (ChatGPT + Muse review pending, independent code reviewer gate active)
Date: 2026-12-19
Targets: Android (min SDK 23) and iOS (13+), single Flutter codebase, Flutter 3.50.3 / Dart 3.14.3 (stable, verified locally).

---

## 0. What this app is, and what it is not

The app is a native client for the offers site `aktuel-vitrin.pages.dev`: browse ~9,254 supermarket offers from 20 Turkish chains, search them, open a product page, read the offer in the chosen language, and leave to the store. The AI chat (Rubi) is **out of scope for v1**; it is its own slice once the site's Worker CPU limit is raised (paid plan is Ahmed's open decision, recorded in `aktuel-vitrin-workers-paid-plan`).

Non-goals for v1: accounts, price alerts, push notifications, basket sync, in-app purchases.

Constraints that shape every decision below:

| Constraint | Measured fact | Where it comes from |
|---|---|---|
| No Mac, no budget | iOS builds run on GitHub Actions (macOS runner) or Codemagic free tier; nothing paid without Ahmed | task brief; `av-tech-comparison` report |
| Private repo | GitHub Actions free minutes on private repos: 2,000/month | Ahmed, 19 Dec 2026 |
| No write API for our tools | Code is pushed from this workspace with a scoped, short-lived token kept in the vault | tool surface (read + issues only) |
| Data source is a static snapshot | `/data/page.json`: 2,958,963 bytes raw, 9,254 offers, 20 stores, 59 categories | curl + Dart benchmark, 19 Dec 2026 |
| No pagination exists | whole catalog arrives in one response; `ETag` + `Cache-Control: max-age=0, must-revalidate`, `access-control-allow-origin: *` | response headers, 19 Dec 2026 |
| Images are third-party CDNs | 20+ hosts (migrosone, rossmann, ceptesok, tkkoop, gratis retter, watsons, bim, a101, ...), sizes from 95×95 to 1024×1024, 109 offers have no image | `page.json` audit, 19 Dec 2026 |
| 9 languages, 3 of them RTL | Arabic, Turkish, English, Persian, Urdu, Russian, German, French, Spanish | product decision, this doc §7 |

---

## 1. Goals

1. Open to a usable offers list in **under 1.5 s** on a mid-range Android phone with a warm cache, under 3 s cold.
2. **60 fps** scrolling through 9,254 items (no dropped frames while images stream in).
3. Search across the whole catalog in **under 50 ms** after typing stops, offline included.
4. Works **fully offline** with the last downloaded catalog, clearly labelled with its date.
5. **Zero known vulnerabilities** in shipped code: no secrets, TLS-only, no WebView, validated deep links, audited dependencies.
6. Same code, same behaviour on Android and iOS; RTL correct on all three RTL locales.
7. CI that fails on: analyzer error, failing test, coverage below threshold, dependency with a known advisory.

## 2. Layered architecture

Three layers, one direction of dependency: `ui → domain ← data`. The domain layer knows nothing about HTTP, files or Flutter widgets.

```
lib/
├── main.dart                     # bootstrap: ProviderScope, error handlers, runApp
├── app/
│   ├── app.dart                  # MaterialApp.router, theme, locale wiring
│   ├── router.dart               # go_router: /, /search, /offer/:id, /settings
│   └── theme.dart                # "Fresh Market" tokens (green #103D2C / lime #D5F65B)
├── core/
│   ├── config.dart               # base URLs, timeouts, feature flags (compile-time via --dart-define)
│   ├── errors.dart               # sealed AppFailure hierarchy
│   ├── result.dart               # Result<T> (success | failure) — no exceptions across layers
│   ├── logger.dart               # debug-only logging, no PII, stripped in release
│   └── clock.dart                # injectable time source (testability)
├── data/
│   ├── sources/offers_remote_source.dart   # HTTP: conditional GET, ETag, timeout, retry
│   ├── sources/offers_local_source.dart    # file cache: atomic write, schema version
│   ├── models/offer_dto.dart               # tolerant JSON mapping (unknown fields ignored)
│   ├── models/snapshot_dto.dart
│   └── repositories/offers_repository_impl.dart
├── domain/
│   ├── entities/offer.dart                 # immutable, no JSON, no Flutter
│   ├── entities/snapshot_meta.dart         # generatedAt, weekLabel, counts
│   ├── repositories/offers_repository.dart # abstract interface
│   └── usecases/
│       ├── load_offers.dart                # cache-first, then revalidate
│       ├── search_offers.dart              # index-backed, debounced by the UI
│       └── filter_offers.dart              # store, category, discount, price range
└── ui/
    ├── offers/                             # list screen, tile widget, controller
    ├── offer/                              # detail screen
    ├── search/                             # search screen
    ├── settings/                           # language, cache size, about
    └── shared/                             # widgets, formatting, skeletons
```

Rules enforced by the analyzer and review:

- `domain/` may not import `dart:io`, `package:http`, `package:flutter`, or anything from `data/` or `ui/`.
- `data/` may not import `ui/`.
- Widgets never call a data source directly; they read a provider that returns domain entities.
- Every public class/function has a doc comment; `very_good_analysis` is the lint baseline, plus `public_member_api_docs` and `always_declare_return_types`.

## 3. State management

**Riverpod 2** (`flutter_riverpod`), chosen over Bloc/Provider for three concrete reasons:

1. Compile-time safety: providers are typed; a missing dependency is a compile error, not a runtime `ProviderNotFoundException`.
2. Testability: `ProviderContainer` with overrides gives unit tests without a widget tree, which is what the repository and search tests need.
3. No `BuildContext` coupling: the repository layer can be composed in tests and in the isolate-based loader without a widget tree.

Provider graph (all `Notifier`-based, no `StateProvider`):

```
configProvider ─┐
httpClientProvider ─┼→ offersRemoteSourceProvider ─┐
localCacheProvider ─┘                              ├→ offersRepositoryProvider ─→ offersControllerProvider
clockProvider ─────────────────────────────────────┘        └→ snapshotMetaProvider
                                                             └→ searchQueryProvider → searchResultsProvider
```

`offersControllerProvider` exposes an explicit state machine, so the UI never guesses:

```dart
sealed class OffersState {}
class OffersLoading  extends OffersState {}
class OffersReady    extends OffersState { final List<Offer> offers; final SnapshotMeta meta; final bool fromCache; }
class OffersEmpty    extends OffersState {}
class OffersFailure  extends OffersState { final AppFailure failure; final List<Offer>? staleOffers; }
```

Never `bool isLoading` + `List? data` in the same object: the type makes "loaded but empty" and "failed but showing stale data" impossible to confuse.

## 4. API client

### 4.1 Endpoints (verified 19 Dec 2026)

| Endpoint | Size | Notes |
|---|---|---|
| `GET /data/page.json` | 2,958,963 B raw / 500,055 B gzip / 526,990 B br | lean list: `id,title,brand,unit,price,store,category,image` + optional `old_price, discount_pct, unit_price` |
| `GET /data/offers.json` | 5,519,183 B raw / 747,415 B gzip | superset: adds `generated_at`, `week_label`, `sources[]` (store slug → display name, url, status, count), `counts`, `errors[]`, and per-offer `desc,size,url,source_url,valid,catalog` |
| `GET /offer/{id}/` | 50,318 B HTML | detail page, JSON-LD `Product`; **not used by the app** (we render from the snapshot) |

Decision: the app downloads **`page.json` for the catalog** and ships a small bundled metadata table (20 stores, 59 categories, 9 locales) for display names and translations. `offers.json` is the fallback source if the store-name table and the API ever drift; it costs 1.5× the bytes for metadata we already have. Verified consequence: `page.json` carries store slugs only (`sok`), never display names (`Şok`), so the table is mandatory, not optional.

### 4.2 Request policy

- Single conditional GET on start: `If-None-Match: <stored ETag>`. `304` → keep cache, update `lastCheckedAt`. `200` → parse, persist, swap.
- Timeouts: connect 10 s, total 25 s (a 500 KB gzip payload on a 3G connection is ~8–15 s; a 10 s total would fail honest users).
- Retry: 2 attempts with jittered backoff (400 ms, 1.2 s) on `SocketException`, `TimeoutException`, `HttpException` and 5xx. Never retry 4xx.
- Headers sent: `Accept-Encoding: gzip` (Dart's `http` does this automatically), `User-Agent: AktuelVitrinApp/<version> (<platform>)`. No cookies, no identifiers.
- No certificate pinning. Rationale: pinning a Cloudflare-fronted domain breaks on certificate rotation and would brick the app for users on old builds; TLS 1.2+ with platform trust is the correct level here. This is a recorded decision, not an oversight — reviewers should challenge it explicitly if they disagree.
- Response is decoded **off the UI isolate** (`Isolate.run`), then mapped to domain entities inside the same isolate.

### 4.3 Failure taxonomy (`AppFailure`)

`NetworkFailure`, `TimeoutFailure`, `ServerFailure(status)`, `ParseFailure`, `CacheFailure`, `NoDataFailure`. Each maps to one localized message; nothing raw (status text, stack, URL) is shown to a user.

## 5. Cache and offline

Two tiers:

1. **Memory**: parsed `List<Offer>` + search index, held by the repository while the app lives.
2. **Disk**: `snapshot.json` (the raw response) + `snapshot.meta.json` (`etag`, `fetchedAt`, `schemaVersion`, `bytes`) in the app support directory via `path_provider`.

Write policy: write to `snapshot.json.tmp`, `flush`, then `rename` — a killed process never leaves a half-written snapshot. Schema version bump discards an unreadable cache instead of crashing.

Read policy (cache-first, revalidate):

```
start → read disk snapshot (schema ok?) ──yes──→ parse in isolate → show list (fromCache: true, date shown)
                                          └─no──→ skeleton → network
     → network (If-None-Match) → 304: refresh timestamp; 200: parse + persist + swap
     → network fails and cache exists → OffersFailure(staleOffers: cache) — list stays, banner "showing data from <date>"
     → network fails and no cache → OffersFailure with retry
```

Staleness rule mirrors the site's own contract: data older than 48 h is labelled **stale**, never presented as today's price (the site's rule for its own stale store files).

Cache size: ~2.9 MB JSON + image cache capped at 200 MB with LRU eviction by `flutter_cache_manager` (configured explicitly, not left at default).

## 6. Security

Threat model for a read-only catalog app: (a) a hostile network, (b) a hostile payload, (c) a hostile link that opens the app, (d) leaked credentials, (e) supply chain.

| # | Control | Implementation |
|---|---|---|
| S1 | TLS only, no cleartext | Android `network_security_config.xml` with `cleartextTrafficPermitted="false"`; iOS ATS default (no exceptions) |
| S2 | No secrets in the repo or the app | nothing but public base URLs in `config.dart`; CI reads `--dart-define` values from Actions secrets only; a pre-commit + CI grep gate fails on `api[_-]?key|secret|token|password|BEGIN PRIVATE KEY` |
| S3 | No WebView, no arbitrary URL loading | product images only from an **allowlist of the 20 store CDN hosts** parsed from `Uri.host`; anything else renders a placeholder. Store links open via `url_launcher` in the external browser, never inside the app |
| S4 | Deep links validated | `go_router` accepts only `aktuelvitrin://offer/<id>` and `https://aktuel-vitrin.pages.dev/offer/<id>/`; `<id>` must match `^[a-z0-9][a-z0-9-]{1,64}$`; unknown ids show "offer not found", never a blank screen or a fetch |
| S5 | Secure storage for future session material | `flutter_secure_storage` (Keystore / Keychain) — v1 stores nothing sensitive, the dependency is in place for the Rubi session token and price alerts; no SharedPreferences for anything secret |
| S6 | Release hardening | R8/ProGuard + resource shrinking on Android; `--obfuscate --split-debug-info` for Dart symbols; debug logs compiled out (`kReleaseMode`) |
| S7 | No tracking, no ads, minimal permissions | v1 requests **INTERNET only**; no analytics SDK, no advertising ID, no location, no contacts |
| S8 | Supply chain | `pubspec.lock` committed; `dart pub outdated` reviewed at each release; CI runs `dart pub deps --style=compact` and blocks on new direct dependencies without review; every dependency needs a reviewer's note |
| S9 | Parser hardening | `OfferDto.fromJson` tolerates missing/null fields, ignores unknown keys, caps string lengths (title 300, image URL 2,000), rejects non-finite prices; a malformed row is dropped, never fatal — a hostile payload can at worst hide an offer |
| S11 | Response size cap | every request is bounded by `AppConfig.maxResponseBytes` (8 MB): a declared `Content-Length` over the cap fails the request, and a streamed body is abandoned the moment it crosses the cap, so a hostile or broken server cannot exhaust memory |
| S10 | Independent review gate | no branch merges without a second reviewer's approval (not the author). Reviewer's checklist: `docs/REVIEW-GATE.md` |

Explicitly **not** done, with reasons: certificate pinning (breaks on rotation), root/jailbreak detection (no value for read-only data), custom crypto (nothing to encrypt), in-app browser (S3).

## 7. Languages and RTL

Nine locales, one JSON resource per locale, wired through Flutter's built-in `gen-l10n` (ARB) so a missing key is a **build failure**, not a blank label:

| Locale | Direction | Why |
|---|---|---|
| `ar` | RTL | primary audience; the site's default |
| `tr` | LTR | host country, product names are Turkish |
| `en` | LTR | the site's third live language; store listings |
| `fa` | RTL | large Istanbul readership; RTL coverage |
| `ur` | RTL | RTL coverage |
| `ru` | LTR | large Istanbul readership |
| `de` | LTR | diaspora and tourism |
| `fr` | LTR | diaspora and tourism |
| `es` | LTR | long-tail discovery |

Adding a language = one ARB file + one entry in `supportedLocales`; no widget changes. The set is data, not code, so Ahmed can cut or add locales without a rewrite.

Rules:

- Direction comes from `Directionality` + `MaterialApp.locale`; layouts use logical properties (`EdgeInsetsDirectional`, `AlignmentDirectional`, `start/end`) — no hard-coded `left/right` anywhere (lint + review).
- **Product names stay Turkish**, as on the site: they are what the user sees on the shelf. Everything around them is localized: category name, store name, "price unchanged since", "cheaper in the same category", unit-price labels, dates, plurals.
- Numbers, prices and dates via `intl` with the locale's own digits/separators (`₺299,00` in `tr`, `299.00 ₺` in `en`); prices always show the currency symbol because the catalog is TRY-only today.
- Arabic/Urdu/Persian font: bundled Noto Naskh Arabic subset if the platform font renders poorly on Android 6–8 devices; decided by a golden test on the three RTL locales, not by assumption.
- **Bidirectional text is its own problem.** A Turkish product name (`Peros Sıvı Bakım Deterjanı 4 L`) sits inside an Arabic sentence, and a bare run of Latin inside RTL text reorders punctuation and the trailing `4 L`. Product names, brand names and unit strings are wrapped in Unicode isolates (U+2068 FSI … U+2069 PDI) when interpolated into an RTL sentence, and prices are formatted as a single `NumberFormat` run with the currency, never concatenated by hand. A widget test renders the detail screen in `ar` with a Turkish name and a price to prove the order.
- **Accessibility is part of the language work, not an afterthought**: every tappable element carries a `Semantics` label in the active locale, the list announces "offer N of M" through `Semantics`, and text must survive `textScaler` at 2.0 without clipping — checked on the tile and the detail screen, because Arabic and German both expand.

### 7b. Accessibility (was missing from v1 of this document)

| Requirement | Where it is enforced |
|---|---|
| Every icon-only control has a localized semantic label | review gate item 6; widget tests assert `find.bySemanticsLabel` for the language and refresh buttons |
| Text scales to 200% without clipping or overlap | tile and detail screen tests at `textScaler: 2.0` |
| Contrast of text and badges ≥ 4.5:1 | `StoreBadge` derives its colours from the slug and a unit test asserts AA for all 20 stores — the website shipped 17 of 20 badges as white-on-transparent |
| Screen reader order matches visual order in RTL | manual TalkBack/VoiceOver pass before a release, recorded in the PR |
| No information conveyed by colour alone | discount is text, not only a green pill |

## 8. Performance

### 8.1 Measured baseline — desktop JIT, not a phone

Reproduce with:

```
curl -s https://aktuel-vitrin.pages.dev/data/page.json -o /tmp/page.json
dart run tool/bench.dart /tmp/page.json        # Dart 3.14.3, Flutter 3.50.3, Linux x86-64 dev container
```

These are **estimates for mobile, not measurements**: a desktop JIT run of the parse path says nothing
about a 2 GB Android phone in release AOT mode. Treat the numbers below as a lower bound and the
budgets in §8.2 as the real target, to be proven with `flutter drive` timings and a DevTools timeline
on a physical device before any release.

| Operation (production code path) | Run 1 | Run 3 |
|---|---|---|
| `jsonDecode` of the 2,958,963 B payload | 79.1 ms | 19.8 ms |
| `parseSnapshot` (decode + defensive DTO mapping + folded search index) | 220.0 ms | 166.5 ms |
| `SearchOffers` over 9,254 offers, term `deterjan`, 55 hits | 8.93 ms | 1.83 ms |

Measured with `dart run tool/bench.dart /tmp/page.json` on 2026-12-19, Dart 3.14.3, Linux x86-64 dev container (desktop JIT).

On a mid-range Android device expect 3–6× these numbers, inside an isolate: parse + index ≈ 500 ms–1.3 s, per-keystroke search ≤ 50 ms. That is why the parse runs in an isolate and why the first frame never waits for it. That is why the whole-catalog approach is viable in v1 without a server-side search API — and it is exactly why these figures are labelled an estimate until a device run replaces them.

### 8.2 Budgets (enforced by review, measured by DevTools timeline and `flutter drive` timings)

| Metric | Budget |
|---|---|
| Cold start → first frame | ≤ 1,200 ms |
| Cold start → list with data (warm cache) | ≤ 1,500 ms |
| Cold start → list with data (network, 4G) | ≤ 3,000 ms |
| Scroll jank (frames > 16 ms) on a 9,254-item list | < 1% |
| Search keystroke → results | ≤ 50 ms |
| Memory (list + 200 MB image cache) | ≤ 350 MB RSS |
| APK (arm64 release, split per ABI) | ≤ 12 MB |

### 8.3 Techniques

- `ListView.builder` inside a `CustomScrollView` with `SliverList`; item extent not fixed (titles wrap), but `addAutomaticKeepAlives: false` and `RepaintBoundary` per tile.
- Images: `cached_network_image` with `memCacheWidth`/`memCacheHeight` sized to the device pixel width of the tile (~360 px @2x → 720 px), so a 1024×1024 CDN JPEG never decodes at full size. Placeholder is a brand-tinted box with the product's first letter, not a spinner, so scrolling never flashes grey.
- Parsing, index building and filtering run in `Isolate.run`; the UI isolate never touches the raw JSON.
- "Cheaper in the same category" is a claim, so it has a rule: same canonical category, both offers publish a unit price, identical unit labels, and a strictly lower price per unit. Anything else shows no claim at all (`CheaperAlternative`, with tests). The website once printed "nothing cheaper" for an offer that had nine cheaper matches; the app does not repeat that.
- `const` constructors and `select`-scoped providers so a search keystroke does not rebuild the list header or the nav bar.
- Startup does no network call before the first frame: cache read first, then revalidate.

## 9. Testing

| Level | What | Tool | Gate |
|---|---|---|---|
| Unit | DTO mapping (tolerant parsing, hostile payloads), failures taxonomy, repository cache/304/500 paths, search index, filters, price formatting per locale | `flutter test` | ≥ 70% line coverage of hand-written code (the same floor the CI gate enforces) |
| Widget | Offers list (empty/loading/error/ready/stale), tile in RTL and LTR, search debounce, detail screen | `flutter test` | key screens covered |
| Golden | Offers list and detail screen in `ar` and `en`, with the real theme and the bundled Naskh face | `flutter test test/goldens` | visual regression on every PR (`test/goldens/images/`) |
| Contract | Real `page.json` fetched in CI, parsed by the same DTO code, all 9,254 rows map without loss; field-coverage assertion fails if the API adds a field the app ignores silently | `flutter test` (network, allowed in CI) | fails the build |
| Integration | Cold start → list → search → detail → store link, on an Android emulator | `flutter drive` (nightly) | nightly report |
| Static | `flutter analyze` (very_good_analysis, strict) + `dart format --set-exit-if-changed` | CI | blocking |
| Security | secret grep, `osv-scanner` over `pubspec.lock`, Android permission diff against `android/permission-baseline.txt` | CI | blocking |

Test data: a 200-row fixture cut from the real snapshot (committed), plus a synthetic 9,254-row generator for list performance tests, so tests never depend on the live site being up.

## 10. CI/CD (GitHub Actions, private repo)

`.github/workflows/ci.yml`, triggered on `pull_request` and on `push` to `main`:

```
jobs:
  secret-scan:   grep for keys/tokens/passwords in tracked files
  permissions:   tool/check_permissions.sh  (Android manifest vs permission-baseline.txt)
  advisories:    osv-scanner --lockfile=pubspec.lock
  analyze:       flutter pub get → dart format --set-exit-if-changed → flutter analyze --fatal-infos
  test:          flutter test --coverage → golden tests → coverage floor (70%) → upload artifact
  build-android: flutter build apk --debug (ubuntu, Android SDK preinstalled)
  build-ios:     flutter build ios --no-codesign (macos-latest, main and tags only)
```

Rules:

- Every job uses `subosito/flutter-action` pinned to `3.50.3` with `cache: true`; `actions/*` pinned to a major version and reviewed.
- Minutes budget: the free 2,000 min/month on a private repo. Estimate per run: analyze ~2, test ~4, android ~6, ios ~9, contract ~1 → ~22 min per PR. That allows ~90 PR runs/month. macOS minutes bill at 10× on private repos — so `build-ios` runs **only on `main` and on release tags**, not on every PR, and the estimate above drops to ~13 min per PR. This is a hard budget, recorded here so nobody discovers it in week three.
- Branch protection on `main`: required checks `analyze`, `test`, `build-android`; **required approving review** (the independent reviewer, never the author); no force-push; linear history.
- Releases: tags `vX.Y.Z` → build `app-release.apk` (arm64 + universal) and an unsigned iOS archive as artifacts; Play/App Store upload is a separate, explicitly approved step (Ahmed's accounts, paid fees).

## 11. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Snapshot grows past ~5 MB (more stores, more catalogs) | slower cold start, more data cost | isolate parse + gzip + cache-first (already); if it exceeds 4 MB gzip, push for a paginated/delta API (see §12) |
| Third-party CDNs block or hotlink-protect the app | broken images | allowlist + graceful placeholder; thumbnails requested through the site (see §12) |
| Store list/name drift between app table and API | wrong store name shown | contract test asserts every `store` slug in `page.json` exists in the bundled table — fails CI on drift |
| iOS build minutes (macOS runner) | cost/time | iOS compile only on `main`; Codemagic free tier as fallback |
| Android 6–8 font shaping for Arabic/Urdu | ugly text on old devices | golden tests on 3 RTL locales; bundled Noto subset if needed |
| Ahmed's Play/Apple accounts | cannot publish | v1 ships as APK + TestFlight; publishing is his decision and his fees |
| 99 live offers publish 3840×3840 images | decode time and memory on a 2 GB device | decoded at display size (`memCacheWidth`), placeholder first; the real fix is a thumbnail variant from the site (§12) |
| Google Play personal account needs 12 testers for 14 days before production | cannot publish on day one | start the closed test as soon as the first APK is stable; this is calendar time, not code |
| No pagination upstream | whole-catalog download on every cold start without cache | ETag revalidation keeps repeat cost near zero; flagged as API recommendation |

## 12. What the API should grow (recommendations to the website owner — not changes I make)

1. `GET /api/offers.json?page=1&per_page=500&store=&category=&q=` — pagination + server-side filter, so the app can drop the full snapshot when it grows.
2. Thumbnail variants: `image_thumb` (≤200 px) and `image_full` (99 live offers publish 3840×3840 files), generated through Cloudflare Image Resizing or the store's own resize path, so the list never decodes a 1024 px JPEG.
3. `stores[]` and `categories[]` metadata inside `page.json` (slug → display name per locale, icon/colour) — removes the app's bundled table and its drift risk.
4. `read_at` per offer and `stale` flag, so the app shows the site's own freshness verdict instead of computing one.
5. `desc` per locale in the snapshot (today the site generates descriptions procedurally at build time; the app would otherwise duplicate that logic).
6. Brotli on `offers.json` (currently gzip is smaller than br there: 747,415 B vs 789,485 B), and `Cache-Control: max-age=300` for the snapshot instead of `max-age=0`.

## 13. Decision log

| # | Decision | Alternatives rejected | Why |
|---|---|---|---|
| D1 | Flutter | React Native/Expo, KMP, TWA, WebView | Ahmed's call after the documented comparison: list/scroll performance and identical UI on weak Android devices, first-class RTL |
| D2 | Riverpod 2 | Bloc, Provider, setState | typed graph, container-level tests, no context coupling |
| D3 | `page.json` + bundled metadata | `offers.json` (5.5 MB) | 1.9× smaller payload; metadata is 20 stores + 59 categories |
| D4 | Whole snapshot + local search | server search | no server endpoint exists; measured 2–7 ms per query over 9,254 items |
| D5 | Isolate parsing | parse on UI isolate | 35–170 ms measured on desktop; 3–6× on device would jank the first frame |
| D6 | No certificate pinning | pinning | rotation breaks old builds; Cloudflare-fronted host |
| D7 | `gen-l10n` ARB with 9 locales | runtime JSON lookup | missing key fails the build instead of shipping a blank label |
| D8 | Cache-first, revalidate with ETag | always download | 500 KB per cold start is unacceptable on mobile data |
| D9 | iOS build only on `main` | every PR | macOS runner minutes on a private repo bill 10× |

## 13b. What the reviewers changed

Both external reviews (ChatGPT and Muse) and the fixes they produced are recorded in
[`docs/reviews/2026-12-19-architecture-review.md`](reviews/2026-12-19-architecture-review.md).
Three findings were accepted and fixed in code: the snapshot sanity gate (a valid but
wrong payload can no longer replace a good cache), search normalization for Turkish and
Arabic (ASCII and Arabic queries now match Turkish titles), and a generation guard
against refresh races. The image pipeline, iOS-on-PR and transliteration items are
recorded there as open work with their reasons.


## 15. How the website and the app stay one product

Ahmed's rule: the site and the app must be linked, not two products that look alike. Six contracts, each
with a place where it lives and a way to test it.

| # | Contract | Where it lives in the app | What the site must publish |
|---|---|---|---|
| L1 | **One data source.** The app reads the same snapshot the site renders; there is no app-only dataset, no export step, no hand-maintained copy. | `OffersRemoteSource` → `https://aktuel-vitrin.pages.dev/data/page.json` (the exact file the site loads) | nothing new — keep the URL stable |
| L2 | **"My list" syncs across both.** A basket saved on the site appears in the app and the reverse. | `domain/basket` (not built yet; contract below) | an endpoint that accepts a list of `{offer_id, qty, added_at}` against an anonymous key, and returns the merged list with per-item `updated_at` |
| L3 | **Links open the right place.** A product link opens the app when it is installed and the website when it is not. | `go_router` route `/offer/:id` plus a validated fallback that opens the web page | `/.well-known/assetlinks.json` (Android) and `/.well-known/apple-app-site-association` (iOS), with the app ids `com.aktuelvitrin.aktuel_vitrin_app` and the iOS bundle id |
| L4 | **Same nine languages, same keys.** A new string is added to both products in the same change. | `lib/l10n/app_<code>.arb` | the site's own locale files, keyed identically, so a diff can be automated |
| L5 | **Every share leaves the app as a web link.** Sharing from the app produces `https://aktuel-vitrin.pages.dev/offer/<id>/`, never an internal scheme, so it opens for someone who has neither the app nor an account. | `ui/shared/share_link.dart` (to build with the share sheet) | nothing — the offer pages already exist and carry Open Graph tags |
| L6 | **One exported schema version.** The payload carries a version; an app that meets a newer schema refuses to overwrite its good cache and tells the user to update, instead of crashing or showing wrong prices. | `data/models/snapshot_validation.dart` + `AppConfig.schemaVersion` | a `schema_version` field in `page.json` (integer, bumped only on breaking change) |

### L2, the basket contract (proposed, needs the site's side)

```
POST /api/list            { "device_key": "<random 32 hex>", "items": [ {offer_id, qty, added_at} ] }
                       →  { "items": [ {offer_id, qty, added_at, updated_at} ], "server_time": "..." }
GET  /api/list?device_key=...
```

- **Identity:** an anonymous device key generated on first launch and kept in secure storage. No account,
  no email, no phone number. A user who later makes an account can claim the key.
- **Sync:** last-writer-wins per item, by `updated_at`; deletions are tombstones (`qty: 0`) so a deletion
  is not resurrected by the other side.
- **Conflict:** the item with the newer `updated_at` wins; if the timestamps are equal, the higher `qty`
  wins and the user sees nothing (this is a shopping list, not a ledger).
- **Offline:** the app writes locally first and flushes when it has a connection; the response is the
  merged truth.

### What the site needs to do (for the parent to pass to the site agent)

1. Publish `schema_version` in `page.json` (integer).
2. Publish `/.well-known/assetlinks.json` and `/.well-known/apple-app-site-association`.
3. Add `url` (store product page) and `image_thumb` to each offer in `page.json`.
4. Add the basket endpoints above (or say no, and the app ships read-only).
5. Keep the locale keys in one place the app can diff against.

### What is not built yet, and roughly how long

| Work | Why it matters | Estimate |
|---|---|---|
| Release APK artifact on CI + install notes | the first thing Ahmed can hold | done in this slice (`docs/INSTALL.md`) |
| Basket sync (L2) client + tests | the "linked products" promise | 1–1.5 days, plus the site endpoint |
| Deep links with assetlinks/AASA + unknown-link fallback | L3 | 0.5 day after the site files exist |
| Share sheet producing web links | L5 | 0.5 day |
| Rubi (AI assistant) | the site's most important feature | blocked on the site's paid Workers plan |
| Price alerts and notifications | next feature users ask for | 2–3 days |
| iOS on a real device | TestFlight needs Ahmed's Apple account ($99/yr) | blocked on his decision |

## 14. Open questions for the reviewers

1. Is `Isolate.run` per refresh the right granularity, or should the app keep a long-lived isolate for parse + index + filter?
2. Is a bundled store/category table (D3) acceptable, or should the app pay the 1.5× for `offers.json` to remove drift risk entirely?
3. For 9 locales, is ARB `gen-l10n` with ~120 keys per locale the right weight, or should v1 ship 3 locales (ar/tr/en) and add the rest in v1.1?
4. Is `cached_network_image` + `flutter_cache_manager` worth its sqflite dependency, or should the app keep a hand-rolled disk cache for images?
5. Anything in §6 that a mobile security reviewer would reject outright?
