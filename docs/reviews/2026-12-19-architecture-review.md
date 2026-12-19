# Architecture review — 2026-12-19

Two independent reviewers were asked to attack `docs/ARCHITECTURE.md` before the app grows: ChatGPT (Plus, project chat "Review Architecture Risks") and Muse (side chat, muse.ai). Both got the same brief: measured facts, the ten design decisions, and six questions (A–F). This page records what they said, what I accepted, what I rejected, and the code that changed as a result.

## Accepted and fixed in code

**1. A valid-but-wrong snapshot could replace a good cache (both reviewers, top risk).**
An ETag proves identity, not correctness. A broken pipeline can publish well-formed JSON with half the catalog, duplicates, or absurd prices, and the old code would store it.
→ `lib/data/models/snapshot_validation.dart`: rejects an empty payload, duplicate ids, prices outside `0 < price <= 1,000,000`, discounts outside 0–100, and a count drop above 30% against the last good snapshot. The cache now stores its offer count and the repository refuses the write, keeping the previous snapshot. `SnapshotRejectedFailure` carries the reason. Covered by `snapshot_validation_test.dart` and a repository test that proves the last good cache survives a halved payload.

**2. Search only worked in Turkish (Muse, D; ChatGPT agreed on locale risk).**
`toLowerCase()` keeps `İ`, `ı`, `ş`, `ç`, so a reader typing `sut` or `sok` found nothing, and Arabic orthographic variants (`أ`/`ا`, `ى`/`ي`, `ة`/`ه`) split the same word into different keys.
→ `lib/domain/usecases/search_normalizer.dart`: folds Turkish dotted/dotless I and Latin diacritics, folds Arabic/Persian letter variants, strips Arabic diacritics and tatweel, collapses whitespace. The parser builds the index with it and the search use case normalizes the query with the same function. Covered by `search_normalizer_test.dart` (5 cases).

**3. Refresh race (Muse, "generation token").**
A slow refresh could land after a newer one and overwrite it.
→ `OffersController` keeps a generation counter and drops any outcome that is not from the newest request.

## Accepted, not yet implemented (recorded as work)

- **Image pipeline is the real performance risk, not JSON** (both). Partly done: `memCacheWidth/Height` at device pixel size and a same-size placeholder. Still owed: bound `flutter_cache_manager` disk/memory cache explicitly (the doc's 200 MB figure is a target, not a configured value today), cap concurrent downloads, and measure on a 2 GB device in profile mode. The architecture doc's desktop-JIT numbers are explicitly labelled as not representative.
- **Move the store/category dictionary into the snapshot** (both). The bundled table stays as a fallback; a contract test already fails on an unknown store slug. This is an API recommendation to the site owner, listed in §12 of the architecture doc.
- **iOS build on every PR that touches platform code** (ChatGPT). Today it runs only on `main`. Path filters plus a nightly iOS build is the next step within the 2,000-minute budget.
- **RTL goldens and integration tests** (both). Widget RTL is covered; golden files are not.
- **Transliteration index** (Muse): an Arabic reader still cannot find "Şok" by typing "شوك". Needs a synonym/transliteration table, which is a content task, not a code trick.

## Rejected, with reasons

- **"Reject the hard-coded image-host allowlist" (Muse).** Muse is right that a fixed list can break when a store changes CDN. It is still worth keeping: the alternative is the app loading an arbitrary URL a hostile payload supplies, and the failure mode of a stale list is a placeholder image, not a crash. The correct fix is to make the list data (published in the snapshot) with the bundled list as fallback — recorded as an API recommendation, not a removal.
- **"Failed discards a usable cache" (Muse).** Not accurate for this code: a refresh failure keeps `OffersReady` with the stale catalog and clears `refreshing`. Muse reviewed the design brief, not the code. Kept as a test (`offers_controller_test.dart`: "keeps the cached list when the refresh fails").
- **"R8 obfuscation is mostly theatre" (Muse).** Agreed that it is not a security boundary; it is still cheap and keeps the mapping file archived. Kept, with the doc stating it is hardening, not security.
- **"Bundled metadata is unnecessary release coupling, pay 1.5× for offers.json" (ChatGPT's reading of question B).** The answer we implemented is neither: bundled table as fallback plus a dictionary in the snapshot when the API grows it. Paying 1.5× payload for every cold start to fix a metadata drift risk that a contract test already catches is the worse trade for mobile data.

## Open for the site owner (not fixable in the app)

1. Publish `stores[]` and `categories[]` dictionaries inside `page.json`.
2. Publish `generated_at`, `read_at` and a `stale` flag per offer so the app shows the site's own freshness verdict instead of computing one.
3. Add `Cache-Control: max-age=300` (today `max-age=0, must-revalidate` means every launch revalidates).
4. Pagination or delta updates before the catalog passes ~15k offers or ~750 KB gzip (both reviewers set roughly this line).
5. Thumbnail variants so the list never decodes a 1024 px JPEG.
