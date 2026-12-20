# Trial signing key

`trial-debug.keystore` signs every test APK. It is committed to the repository on
purpose.

## Why a committed key

GitHub's hosted runners create a fresh Android debug keystore for every job, so
without a fixed key each build comes out signed by a different certificate, and
a new APK refuses to install over the previous one. The tester would have to
uninstall the app and lose his data on every update. A key in the repository is
the simplest way to keep one identity across builds.

## It is not a secret

This is a throwaway key for the trial build, not a publishing identity:

- alias `androiddebugkey`, password `android`, valid 30 years;
- anyone can read it, copy it and sign with it;
- it proves only that two APKs came from the same key, nothing about who made
  them;
- it can never be used for a store release.

Before any store release, replace it with a private upload key kept out of the
repository, and update `tool/apk-signing.sha256` in the same change.

## Do not swap it

Changing this key breaks updates: an APK signed by a new key will not install
over one signed by the old key. The CI step `Verify the APK signing certificate`
fails when a build does not match `tool/apk-signing.sha256`, which is what keeps
that from reaching the tester unnoticed.

## Fingerprint

```
SHA-256: FE:14:DC:7F:FB:67:38:31:D0:1F:FE:4C:95:0C:CF:CC:AA:01:47:07:02:FD:70:3B:26:EA:B8:9C:7C:E6:2B:D2
```
