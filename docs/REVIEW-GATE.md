# Review gate — what must pass before a slice merges

Every pull request to `main` needs an approving review from someone who did not write it, plus the checks below. The reviewer signs off on this list; a "looks fine" comment is not a review.

## Blocking, automated (CI fails the PR)

| Check | Where | What it proves |
|---|---|---|
| Secret scan | `.github/workflows/ci.yml` `secret-scan` | no key, token, password or private key in tracked files |
| Formatting | `dart format --set-exit-if-changed .` | no drive-by diffs |
| Static analysis | `flutter analyze --fatal-infos` with `very_good_analysis`, `public_member_api_docs`, strict casts/inference/raw types | typed, documented, lint-clean code |
| Tests | `flutter test --coverage` | behaviour, not just compilation |
| Coverage floor | `tool/coverage.sh` ≥ 70% of hand-written lines | new code comes with tests |
| Android build | `flutter build apk --debug` | the app actually assembles |
| iOS build | on `main` and on `v*` tags | the platform that needs a Mac compiles |
| Store/category contract | `test/contract/store_catalog_contract_test.dart` | the site did not add a store slug or a raw category value the app cannot render |

## Blocking, human (the reviewer checks and writes the verdict)

1. **Layer rule.** `domain/` imports no Flutter, no `dart:io`, no `http`, nothing from `data/` or `ui/`. `data/` never imports `ui/`.
2. **State machine.** Screen state is a sealed class. No `bool isLoading` next to a nullable list; no state that can mean two things.
3. **Failure paths.** Every new network or disk path has a test for: no network, timeout, 4xx/5xx, malformed payload, empty payload, and a payload that fails the sanity gate. The last good cache must survive all of them.
4. **Security.** No secret in the repo; no new permission in the Android manifest or Info.plist without a written reason; no WebView; every outbound URL validated (scheme, host, path) before use; response bodies capped by `AppConfig.maxResponseBytes`.
5. **i18n and RTL.** No hard-coded user-visible string (everything through ARB); no `left`/`right` where `start`/`end` is meant; a widget test proves the screen renders in Arabic.
6. **Accessibility.** Every interactive element has a semantic label; text scales to 200% without clipping; the reviewer checks one screen with TalkBack or VoiceOver.
7. **Performance.** No unbounded list (`ListView.builder`/slivers), images decoded at display size, no work on the UI isolate that measures over one frame (8 ms on a mid-range device), and any new claim about speed carries the command and the device it was measured on.
8. **Claims.** Any number in a doc or a comment states where it came from (a command, a file and line, a screenshot, a link). Estimates are labelled as estimates.
9. **Dependencies.** A new dependency needs a line in the PR: what it does, why the standard library or an existing dependency is not enough, and its licence.

## Reviewer's output

A table: item · verdict (pass / fail / needs work) · evidence (file:line, test name, screenshot, run link). "Fail" items block the merge; the author fixes them and the reviewer re-checks only those items plus anything the fix touched.

## Who reviews

Not the author. Today: the independent reviewer agent, with the external ChatGPT and Muse passes recorded in `docs/reviews/`.
