# Installing the test build on an Android phone

This is a **test build**, not a store release. It is signed with the Android debug key so it installs
without a Play account, and it cannot be published to a store.

1. On the phone, open the build page of the latest green run:
   `https://github.com/ahmedinistanbul/aktuel-vitrin-app/actions` → newest run → **Artifacts** →
   download `aktuel-vitrin-test-apk`.
2. The download is a `.zip`. Unzip it on the phone (Files app → Extract) or send the `.apk` to the phone
   by WhatsApp/Drive/email and open it there.
3. Android asks to allow installing from this source the first time:
   **Settings → Apps → Special access → Install unknown apps → <the app you downloaded with> → Allow**.
4. Open `app-release.apk` → **Install** → **Open**.
5. First launch downloads the catalog (~500 KB compressed, 9,254 offers) and keeps it for offline use.

If Android refuses with "App not installed", the usual cause is an older build of the same app id:
uninstall the previous version, then install again.

What this build can do today: browse all offers from 20 chains, search in nine languages, open an offer,
and jump to the store page. What it does not do yet: the AI assistant (Rubi), accounts, and price alerts.
