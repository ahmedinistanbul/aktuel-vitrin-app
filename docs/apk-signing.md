# APK signing

Every test APK the CI publishes is built in release mode but signed with the
Android **debug** keystore (`android/app/build.gradle.kts:36`,
`signingConfig = signingConfigs.getByName("debug")`). That is deliberate for the
trial period:

- a new build installs over the previous one, so the tester keeps his data;
- a private release key would make every new APK require uninstalling the old
  one first, and everything saved in the app would be lost.

The trade-off is that a debug key is not a secret and cannot be used to publish
to Google Play. Before a store release this file and the signing config both
change to a private upload key.

## Reference certificate

Measured on the delivered APK built from `5989d31`
(`aktuel-vitrin-test-arm64-v8a.apk`, and identical on the armeabi-v7a build)
with `apksigner verify --print-certs`:

```
Signer #1 certificate DN: C=US, O=Android, CN=Android Debug
Signer #1 certificate SHA-256 digest: 71544fc2c4b96649a73f8eefd6293007b9672eb5301dd0b0245dac339e5c123f
Signer #1 certificate SHA-1 digest:   d9e07f5c08a0ba613b4851f2a9d85ee08e0d5e72
```

## The check in CI

`test APK (installable)` runs `tool/check_apk_signing.sh` after the build. The
script reads the expected digest from `tool/apk-signing.sha256` and fails the job
when any APK is signed by a different certificate, so a keystore change cannot
reach the tester as an APK that refuses to install over the previous one.
