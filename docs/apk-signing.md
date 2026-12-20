# APK signing

Every test APK the CI publishes is built in release mode and signed with the
trial key committed at `android/app/signing/trial-debug.keystore`
(`signingConfigs.getByName("trial")` in `android/app/build.gradle.kts`). It is a
throwaway key, and it is in the repository on purpose: a hosted runner creates a
fresh debug keystore for every job, so without a fixed key each APK would carry
a different signature and refuse to install over the previous build.

That is deliberate for the trial period:

- a new build installs over the previous one, so the tester keeps his data;
- a private release key would make every new APK require uninstalling the old
  one first, and everything saved in the app would be lost.

The trade-off is that a debug key is not a secret and cannot be used to publish
to Google Play. Before a store release this file and the signing config both
change to a private upload key.

## Reference certificate

The trial key, with `keytool -list -v`:

```
Owner: CN=Aktuel Vitrin Trial, OU=Trial, O=Aktuel Vitrin, L=Istanbul, C=TR
SHA-256: FE:14:DC:7F:FB:67:38:31:D0:1F:FE:4C:95:0C:CF:CC:AA:01:47:07:02:FD:70:3B:26:EA:B8:9C:7C:E6:2B:D2
```

The APKs delivered before this key existed (`5989d31`, `71544fc2…`) carry a
different signature, so installing over them needs one uninstall.

## What the digest does and does not prove

The recorded digest proves **stability**: that every APK we hand out is signed
by the same certificate, so it installs over the previous build. It proves
**nothing about authenticity**: this is a throwaway trial key kept in the
repository, anyone can read it and sign with it. It is not a
publisher identity and it must never be treated as one.

If the APK job turns red on this check right after a runner image update, that
is **not** a reason to update `tool/apk-signing.sha256`. A new runner image can
ship a different default debug keystore, but it can also be something else
entirely. Confirm which keystore the build actually used (the digest the job
printed, and where the key came from) before touching the recorded value.

## The check in CI

`test APK (installable)` runs `tool/check_apk_signing.sh` after the build. The
script reads the expected digest from `tool/apk-signing.sha256` and fails the job
when any APK is signed by a different certificate, so a keystore change cannot
reach the tester as an APK that refuses to install over the previous one.
