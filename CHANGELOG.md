# Changelog

## Unreleased

### Features

- Add `Sentry.metrics` with `count`, `gauge` and `distribution`, plus `options.metrics.beforeSend` for modifying or dropping metrics on Apple, Android and JVM. Unsupported targets are no-ops ([#572](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/572)).

### Dependencies

- Bump Java SDK from v8.64.0 to v8.69.1 ([#601](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/601), [#604](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/604))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8691)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.64.0...8.69.1)
- Bump Cocoa SDK from v9.35.0 to v9.37.1 ([#605](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/605))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#9371)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/9.35.0...9.37.1)

## 0.30.0

### Dependencies

- Bump Cocoa SDK from v9.30.2 to v9.35.0 ([#596](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/596))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#9350)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/9.30.2...9.35.0)
- Bump Java SDK from v8.61.0 to v8.64.0 ([#597](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/597))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8640)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.61.0...8.64.0)

## 0.29.0

### Fixes

- Match `failedRequestTargets` as regular expressions on Apple, not only as substrings. Cocoa treats plain strings as substrings, so the default `.*` matched no URL and HTTP client errors were never captured on Apple. A target now matches when the URL contains it or when its regex matches anywhere in the URL, matching the JavaScript, Python, Cocoa and Dart SDKs. Apps using the default targets will now capture HTTP client errors (500–599 by default) on Apple ([#593](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/593)).
- Pass `appHangTimeoutIntervalMillis` to Sentry Cocoa in seconds. It was passed unconverted, so Cocoa read the default of 2000 ms as 2000 s (about 33 minutes) and app hangs were effectively never reported. Apps using the default timeout will now report app hangs on Apple ([#592](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/592)).
- Fix Apple linker errors introduced in 0.28.0 for `SentryDefaultThreadInspector` and Swift compatibility libraries ([#589](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/589)).

### Dependencies

- Bump Java SDK from v8.58.0 to v8.61.0 ([#583](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/583))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8610)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.58.0...8.61.0)
- Bump Cocoa SDK from v9.29.2 to v9.30.2 ([#582](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/582))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#9302)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/9.29.2...9.30.2)

## 0.28.0

### Breaking changes

- Raise Apple deployment minimums to iOS/tvOS 15, macOS 12, and watchOS 9 for Cocoa 9.28.0.
- Convert `watchosArm32` to a no-op stub: builds remain supported, but Sentry no longer captures events, crashes, or logs on this target. Cocoa 9.28.0 no longer ships an armv7k slice ([#581](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/581)).
- CocoaPods installation of Sentry is unsupported. Use SwiftPM instead; remove any Sentry pod declaration and `sentryKmp.autoInstall.cocoapods` configuration. The Gradle plugin no longer installs Sentry pods or treats CocoaPods as a Sentry framework provider. Other CocoaPods dependencies can remain. The retired CocoaPods sample and its run configurations have been removed.
- Apple-native customizations must use Cocoa 9 APIs, including generated Kotlin option accessors, top-level native log enablement, and `SentryAttribute` for native log attributes.
- On Apple, `captureUserFeedback` now sends a separate native `SentryFeedback` event with its own event ID, linked to the original error through `associatedEventId`. The common API is unchanged. Feedback uses source `custom`, preserves name/email, and maps comments to the message (null becomes an empty string).

### Features

- Auto-install Sentry Cocoa for Apple targets through SwiftPM ([#559](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/559), [#577](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/577))
  - Select the Apple provider with `sentryKmp.autoInstall.apple.provider` (`AUTO`, `SWIFT_PM`, `SPM4KMP`, `NONE`). The default `AUTO` uses spm4Kmp when applied, installs nothing when the Kotlin CocoaPods plugin is applied, and otherwise uses official SwiftPM on Kotlin 2.4+.
  - When using spm4Kmp (`io.github.frankois944.spmForKmp`), apply the Sentry Gradle plugin before spm4Kmp.
  - The plugin pins Sentry Cocoa to the version it was built against (9.29.2); override with `autoInstall.apple.sentryCocoaVersion`.
  - If you added `sentry-cocoa` in Xcode yourself, remove it or set the provider to `NONE`.
  - Official SwiftPM requires Kotlin's one-time [Xcode linkage-package setup](https://kotlinlang.org/docs/multiplatform/multiplatform-spm-import.html).
- Add `sentryKmp.linker.enabled` to turn off Sentry Cocoa linker configuration ([#577](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/577)).
- Add shared `strictTraceContinuation`, `orgId`, and `enablePropagateTraceparent` options for configuring native trace continuation and W3C traceparent propagation on Apple, Android, and JVM ([#571](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/571)).

### Fixes

- Preserve replacement events returned by native `beforeSend`, and honor event filtering when persisting an unhandled Kotlin exception.
- Keep unhandled-exception hooks from being wrapped repeatedly across SDK restarts, and retain debug images referenced by exception frames.
- Recognize Cocoa 9 watchOS framework slice names in the Gradle plugin.

### Internal

- Build the Apple SDK against Sentry Cocoa via SwiftPM (spm4Kmp) instead of the Kotlin CocoaPods plugin ([#557](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/557))
  - The published klibs keep the `cocoapods.Sentry` import prefix, so no changes are required for consumers
- Use Cocoa’s hybrid `SentrySDK.internal` API for SDK metadata, envelope storage, and debug images through a Swift adapter.

### Dependencies

- Update the build toolchain to Kotlin `2.2.21`, Gradle `8.13`, and Android Gradle Plugin `8.9.1` ([#556](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/556))
  - Set Android `compileSdk` and sample app `targetSdk` to `36`.
- Bump Cocoa SDK from v8.58.2 to v9.29.2 ([#567](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/567), [#578](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/578), [#579](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/579))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/9.29.2/CHANGELOG.md#9292)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.58.2...9.29.2)
- Bump Java SDK from v8.41.0 to v8.58.0 ([#568](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/568), [#574](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/574))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8580)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.41.0...8.58.0)

## 0.28.0-beta.3

### Features

- Auto-install Sentry Cocoa through official Kotlin SwiftPM import on Kotlin 2.4+ ([#577](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/577))
  - Select the Apple provider with `sentryKmp.autoInstall.apple.provider` (`AUTO`, `SWIFT_PM`, `SPM4KMP`, `NONE`). The default `AUTO` uses spm4Kmp when applied, installs nothing when the Kotlin CocoaPods plugin is applied, and otherwise uses official SwiftPM on Kotlin 2.4+.
  - This replaces the `autoInstall.spm` extension from 0.28.0-beta.1: use `autoInstall.apple.provider` instead of `spm.enabled`, and `autoInstall.apple.sentryCocoaVersion` instead of `spm.sentryCocoaVersion`.
  - The plugin pins Sentry Cocoa to the version it was built against (9.29.2); override with `autoInstall.apple.sentryCocoaVersion`.
  - If you added `sentry-cocoa` in Xcode yourself, remove it or set the provider to `NONE`.
  - Official SwiftPM requires Kotlin's one-time [Xcode linkage-package setup](https://kotlinlang.org/docs/multiplatform/multiplatform-spm-import.html).
- Add `sentryKmp.linker.enabled` to turn off Sentry Cocoa linker configuration ([#577](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/577)).

## 0.28.0-beta.2

### Breaking changes

- Raise Apple deployment minimums to iOS/tvOS 15, macOS 12, and watchOS 9 for Cocoa 9.28.0.
- Convert `watchosArm32` to a no-op stub: builds remain supported, but Sentry no longer captures events, crashes, or logs on this target. Cocoa 9.28.0 no longer ships an armv7k slice.
- CocoaPods installation of Sentry is unsupported. Use SwiftPM through spm4Kmp; remove any Sentry pod declaration and `sentryKmp.autoInstall.cocoapods` configuration. The Gradle plugin no longer installs Sentry pods or treats CocoaPods as a Sentry framework provider. Other CocoaPods dependencies can remain. The retired CocoaPods sample and its run configurations have been removed.
- Apple-native customizations must use Cocoa 9 APIs, including generated Kotlin option accessors, top-level native log enablement, and `SentryAttribute` for native log attributes.
- On Apple, `captureUserFeedback` now sends a separate native `SentryFeedback` event with its own event ID, linked to the original error through `associatedEventId`. The common API is unchanged. Feedback uses source `custom`, preserves name/email, and maps comments to the message (null becomes an empty string).

### Features

- Add shared `strictTraceContinuation`, `orgId`, and `enablePropagateTraceparent` options for configuring native trace continuation and W3C traceparent propagation on Apple, Android, and JVM ([#571](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/571)).

### Fixes

- Fix Maven publishing for the `watchosArm32` no-op target by including an empty cinterop artifact ([#581](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/581)).
- Preserve replacement events returned by native `beforeSend`, and honor event filtering when persisting an unhandled Kotlin exception.
- Keep unhandled-exception hooks from being wrapped repeatedly across SDK restarts, and retain debug images referenced by exception frames.
- Recognize Cocoa 9 watchOS framework slice names in the Gradle plugin.

### Internal

- Use Cocoa’s hybrid `SentrySDK.internal` API for SDK metadata, envelope storage, and debug images through a Swift adapter.

### Dependencies

- Bump Cocoa SDK from `8.58.2` to v9.29.2 ([#567](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/567), [#578](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/578)).
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/9.29.1/CHANGELOG.md#9292)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.58.2...9.29.2)
- Bump Java SDK from v8.57.0 to v8.58.0 ([#574](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/574))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8580)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.57.0...8.58.0)

## 0.28.0-beta.1

### Features

- Auto-install Sentry Cocoa for Apple targets when the spm4Kmp plugin (`io.github.frankois944.spmForKmp`) is applied ([#559](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/559))

  - Apply the Sentry Gradle plugin before spm4Kmp when SPM auto-install is enabled.
  - SPM auto-install takes precedence over CocoaPods auto-install. Remove any manually declared Sentry pod when adopting SPM, or disable SPM auto-install to keep using CocoaPods.

### Internal

- Build the Apple SDK against Sentry Cocoa via SwiftPM (spm4Kmp) instead of the Kotlin CocoaPods plugin ([#557](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/557))
  - The published klibs keep the `cocoapods.Sentry` import prefix, so no changes are required for consumers

### Dependencies

- Update the build toolchain to Kotlin `2.2.21`, Gradle `8.13`, and Android Gradle Plugin `8.9.1` ([#556](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/556))
  - Set Android `compileSdk` and sample app `targetSdk` to `36`, matching Sentry Android `8.41.0`.
- Bump Java SDK from v8.41.0 to v8.57.0 ([#568](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/568))
  - [changelog](https://github.com/getsentry/sentry-java/blob/8.57.0/CHANGELOG.md#8570)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.41.0...8.57.0)

## 0.27.0

### Features

- Add C++ exception monitor option ([#554](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/554))
  - **Compose Multiplatform**: It is highly recommended to disable C++ monitoring (`options.enableUnhandledCppExceptionMonitoring = false`) on Apple targets. Unhandled Kotlin exceptions from CMP can be reported as generic C++ crashes (`ExceptionObjHolderImpl`) instead of useful Kotlin stack traces when C++ monitoring is enabled.

### Dependencies

- Bump Java SDK from v8.40.0 to v8.41.0 ([#552](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/552))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8410)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.40.0...8.41.0)

## 0.26.0

### Dependencies

- Bump Cocoa SDK from v8.57.3 to v8.58.2 ([#550](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/550))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8582)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.57.3...8.58.2)
- Bump Java SDK from v8.36.0 to v8.40.0 ([#549](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/549))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8400)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.36.0...8.40.0)

## 0.25.0

### Features

- Add generic log APIs with explicit level parameter ([#520](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/520))

```kotlin
// New APIs:
// Simple message
Sentry.logger.log(SentryLogLevel.INFO, "User logged in")

// Message with parameters
Sentry.logger.log(SentryLogLevel.WARN, "Rate limit reached for %s", endpoint)

// Message with parameters and attributes
Sentry.logger.log(SentryLogLevel.ERROR, "Failed to process %s", request) {
    this["error.code"] = 500
    this["retry"] = true
}

// Full DSL
Sentry.logger.log(SentryLogLevel.FATAL) {
    message("Database connection pool exhausted for %s", dbHost)
    attributes {
        this["database"] = "users"
        this["activeConnections"] = 100
    }
}
```

### Enhancements

- Support `proguardUuid` option on JVM target in addition to Android ([#533](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/533))

### Dependencies

- Bump Java SDK from v8.31.0 to v8.36.0 ([#529](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/529), [#532](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/532))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8360)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.31.0...8.36.0)

## 0.24.0

### Features

- Add structured logs support ([#509](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/509))

Read the [full documentation](https://docs.sentry.io/platforms/kotlin/guides/kotlin-multiplatform/logs) for more details.

```kotlin
Sentry.init {
    it.dsn = "YOUR_DSN"
    // Enable logs to be sent to Sentry
    it.logs.enabled = true
}
// Simple API
Sentry.logger.warn("Rate limit reached for %s", endpoint) {
  this["currentRequests"] = 120
  this["limit"] = 100
  this["retryAfterSeconds"] = 60
}

// Full DSL
Sentry.logger.fatal {
    message("Database connection pool exhausted for %s", dbHost)
    attributes {
        this["database"] = "users"
        this["activeConnections"] = 100
    }
}
```

## 0.23.1

### Fixes

- Fix UserFeedback not being sent on iOS ([#503](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/503))

### Dependencies

- Bump Java SDK from v8.27.1 to v8.31.0 ([#507](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/507))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8310)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.27.1...8.31.0)

## 0.23.0

⚠️ This release will affect issue grouping for iOS events as Sentry now captures correct stacktraces for manually captured and crashed iOS events.

### Features

- Improve iOS crash reports by adding scope data ([#491](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/491))
- Improve stacktrace of manually captured exceptions on iOS ([#493](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/493))

## 0.22.0

### Features

### Dependencies

- Bump Java SDK from v8.25.0 to v8.27.1 ([#487](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/487))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8271)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.25.0...8.27.1)
- Bump Cocoa SDK from v8.57.1 to v8.57.3 ([#483](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/483))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8573)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.57.1...8.57.3)

## 0.21.0

### Dependencies

- Bump Cocoa SDK from v8.55.1 to v8.57.1 ([#474](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/474))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8571)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.55.1...8.57.1)

## 0.20.0

### Dependencies

- Bump Java SDK from v8.21.1 to v8.25.0 ([#472](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/472), [#473](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/473))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8250)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.21.1...8.25.0)

## 0.19.0

### Dependencies

- Bump Java SDK from v8.17.0 to v8.21.0 ([#454](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/454), [#457](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/457))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8210)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.17.0...8.21.0)
- Bump Cocoa SDK from v8.53.2 to v8.55.1 ([#455](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/455))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8551)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.53.2...8.55.1)

## 0.18.0

### Features

- Add `proguardUuid` option to `SentryOptions` ([#436](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/436))
  - This will propagate the `proguardUuid` value to Sentry Android

### Fixes

- Fix stack trace crash on Apple targets ([#434](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/434))

## 0.17.1

### Fixes

- Gradle Plugin: allow new supported targets to be installed ([#429](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/429))

## 0.17.0

### Features

- Add stubs/no-op support for unsupported targets ([#426](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/426))

## 0.16.0

Potentially breaking: this release bumps the used Kotlin version to `2.1.21`.

### Dependencies

- Bump Kotlin from `1.9.23` to `2.1.21` ([#389](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/389/))

### Internal

- Update `distZip` task to use the locally published artifacts via `publishToMavenLocal` ([#425](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/425))

## 0.15.0

### Enhancements

- Gradle Plugin: implement conditional Cocoa linking for targets ([#421](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/421), [#423](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/423))

### Dependencies

- Bump Cocoa SDK from v8.53.1 to v8.53.2 ([#419](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/419))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8532)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.53.1...8.53.2)
- Bump Java SDK from v8.16.0 to v8.17.0 ([#418](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/418))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8170)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.16.0...8.17.0)

## 0.14.0

### Dependencies

- Bump Cocoa SDK from v8.49.1 to v8.53.1 ([#405](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/405))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8531)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.49.1...8.53.1)
- Bump Java SDK from v8.15.1 to v8.16.0 ([#407](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/407))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8160)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.15.1...8.16.0)

## 0.13.0

### Features

- Add `sendDefaultPii` option ([#377](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/377))

### Fixes

- `beforeSend` overriding default release and dist even if it was not set explicitly ([#376](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/376))

### Dependencies

- Bump Java SDK from v8.8.0 to v8.15.1 ([#375](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/375), [#382](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/382), [#387](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/387), [#402](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/402), [#404](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/404), [#406](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/406))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#8151)
  - [diff](https://github.com/getsentry/sentry-java/compare/8.8.0...8.15.1)
- Bump Cocoa SDK from v8.49.0 to v8.49.1 ([#374](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/374))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8491)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.49.0...8.49.1)

## 0.12.0

### Features

- Move replay options out of experimental ([#367](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/367))
  - You can now access the replay options via `options.sessionReplay`

### Fixes

- Do not throw if exec operation fails ([#360](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/360))
- `initWithPlatforms` not sending events if `beforeSend` is not set on iOS ([#366](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/366))

### Miscellaneous

- Update native android sdk name to `sentry.native.android.kmp` ([#353](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/353))

### Dependencies

- Bump Cocoa SDK from v8.44.0 to v8.49.0 ([#345](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/345), [#363](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/363))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8490)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.44.0...8.49.0)
- Bump Java SDK from v7.18.1 to v8.8.0 ([#350](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/350), [#364](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/364))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#880)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.18.1...8.8.0)

## 0.11.0

### Fixes

- [Gradle Plugin]: Architecture folder name missmatch when using SPM and framework path searching ([#320](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/320))
- [Gradle Plugin]: Check exit value when executing `xcodebuild` command ([#326](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/326))

### Dependencies

- Bump Java SDK from v7.16.0 to v7.18.1 ([#295](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/295), [#299](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/299))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#7181)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.16.0...7.18.1)
- Bump Cocoa SDK from v8.38.0 to v8.44.0 ([#321](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/321))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8440)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.38.0...8.44.0)

## 0.10.0

### Features

- Add experimental session replay options to common code ([#275](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/275))

```kotlin
Sentry.init { options ->
  // Adjust these values for production
  options.sessionReplay.onErrorSampleRate = 1.0
  options.sessionReplay.sessionSampleRate = 1.0
}
```

- Add `Sentry.isEnabled()` API to common code ([#273](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/273))
- Add `enableWatchdogTerminationTracking` in common options ([#281](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/281))
- Add `diagnosticLevel` in common options ([#287](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/287))

### Dependencies

- Bump Cocoa SDK from v8.36.0 to v8.38.0 ([#279](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/279), [#285](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/285))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8380)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.36.0...8.38.0)
- Bump Java SDK from v7.14.0 to v7.16.0 ([#284](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/284), [#289](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/289))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#7160)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.14.0...7.16.0)

## 0.9.0

### Improvements

- Improve interop with objc headers ([#265](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/265))
- Plugin: dont use `latest.release` as default for the KMP dependency ([#262](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/262))

### Dependencies

- **Gradle Plugin:** Bump default Cocoa SDK from v8.26.0 to v8.36.0 ([#261](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/261))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8360)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.26.0...8.36.0)

## 0.8.0

### Features

- New Sentry KMP Gradle plugin ([#230](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/230))
  - Install via `plugins { id("io.sentry.kotlin.multiplatform.gradle") version "{version}" }`
  - Enables auto installing of the KMP SDK to `commonMain` (if all targets are supported)
    - This also automatically installs the Sentry Android SDK
  - Enables auto installing of the required Sentry Cocoa SDK with Cocoapods (if Cocoapods plugin is enabled)
  - Configures linking for SPM (needed if you want to compile a dynamic framework with `isStatic = false`)
  - Configure via the `sentryKmp` configuration block in your build file

```kotlin
// Example configuration in build.gradle.kts
sentryKmp {
  // Disable auto installing the KMP SDK to commonMain
  autoInstall.commonMain.enabled = false
}
```

### Dependencies

- Bump Kotlin version from v1.9.21 to v1.9.23 ([#250](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/250))
- Bump Java SDK from v7.13.0 to v7.14.0 ([#253](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/253))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#7140)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.13.0...7.14.0)
- Bump Cocoa SDK from v8.33.0 to v8.36.0 ([#258](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/258))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8360)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.33.0...8.36.0)

## 0.8.0-beta.1

### Features

- New Sentry KMP Gradle plugin ([#230](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/230))
  - Install via `plugins { id("io.sentry.kotlin.multiplatform.gradle") version "{version}" }`
  - Enables auto installing of the KMP SDK to commonMain (if all targets are supported)
  - Enables auto installing of the required Sentry Cocoa SDK with Cocoapods (if Cocoapods plugin is enabled)
  - Configures linking for SPM (needed if you want to compile a dynamic framework)
  - Configure via the `sentryKmp` configuration block in your build file

### Dependencies

- Bump Kotlin version from v1.9.21 to v1.9.23 ([#250](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/250))
- Bump Java SDK from v7.9.0 to v7.13.0 ([#236](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/236), [#242](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/242), [#248](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/248))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#7130)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.9.0...7.13.0)
- Bump Cocoa SDK from v8.26.0 to v8.33.0 ([#244](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/244), [#251](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/251))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8330)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.26.0...8.33.0)

## 0.7.1

### Fixes

- Symbol multiply defined when trying to run cocoa targets ([#226](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/226))

## 0.7.0

### Features

- Allow initializing the KMP SDK with native options ([#221](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/221))
  - This allows you to initialize the SDK with platform-specific options that may not be available in the common code of the KMP SDK yet.

Usage:

```kotlin
// build.gradle.kts
kotlin {
    sourceSets {
        all {
          languageSettings.optIn("kotlinx.cinterop.ExperimentalForeignApi")
        }
    }
}

// commonMain
fun init() {
  Sentry.initWithPlatformOptions(createPlatformOptions())
}

expect fun platformOptionsConfiguration(): PlatformOptionsConfiguration

// iOS
actual fun createPlatformOptions(): PlatformOptionsConfiguration = {
    dsn = "your_dsn"
    release = "1.0.0"
    // ...
}

// Android
actual fun createPlatformOptions(): PlatformOptionsConfiguration = {
  dsn = "your_dsn"
  release = "1.0.0"
  // ...
}
```

### Dependencies

- Bump Java SDK from v7.8.0 to v7.9.0 ([#219](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/219))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#790)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.8.0...7.9.0)
- Bump Cocoa SDK from v8.25.0 to v8.26.0 ([#222](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/222))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8260)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.25.0...8.26.0)

## 0.6.0

**Note**: This release includes a bump to Sentry Cocoa v8.25.0.
Please use at least version 8.25.0 of the Sentry Cocoa SDK starting from this release.
If you are using the Cocoapods gradle plugin you need to adjust your configuration:

```kotlin
pod("Sentry") {
    version = "8.25.0"
    // These extra options are required
    extraOpts += listOf("-compiler-option", "-fmodules")
}
```

### Fixes

- Don't crash app when `applicationContext` is not available ([#217](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/217))

### Enhancements

- Make `setSentryUnhandledExceptionHook` public ([#208](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/208))

### Dependencies

- Bump Java SDK from v7.4.0 to v7.8.0 ([#205](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/205), [#206](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/206))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#780)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.4.0...7.8.0)
- Bump Cocoa SDK from v8.20.0 to v8.25.0 ([#209](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/209))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8250)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.20.0...8.25.0)

## 0.5.0

### Features

- Add App Hang Tracking / ANR options ([#187](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/187))
  - Use `isAnrEnabled` and `anrTimeoutIntervalMillis` to configure ANR tracking for Android
  - Use `enableAppHangTracking` and `appHangTimeoutIntervalMillis` to configure App Hang tracking for iOS
  - Both options are enabled by default
- Add isCrashedLastRun ([#186](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/186))
  - You can use it with `Sentry.isCrashedLastRun()`

### Dependencies

- Bump Cocoa SDK from v8.17.2 to v8.20.0 ([#180](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/180), [#182](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/182))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8200)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.17.2...8.20.0)
- Bump Java SDK from v7.1.0 to v7.4.0 ([#177](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/177), [#181](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/181), [#189](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/189))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#740)
  - [diff](https://github.com/getsentry/sentry-java/compare/7.1.0...7.4.0)

## 0.4.0

### Dependencies

- Bump Java SDK from v6.33.1 to v7.1.0 ([#157](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/157), [#164](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/164))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#710)
  - [diff](https://github.com/getsentry/sentry-java/compare/6.33.1...7.1.0)
- Bump Cocoa SDK from v8.4.0 to v8.17.1 ([#158](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/163))
  - [changelog](https://github.com/getsentry/sentry-cocoa/blob/main/CHANGELOG.md#8172)
  - [diff](https://github.com/getsentry/sentry-cocoa/compare/8.4.0...8.17.2)
- Bump Kotlin version from v1.8.0 to v1.9.21 ([#146](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/146)

## 0.3.0

### Features

- Add sample & trace rate configuration ([#144](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/144))
- Remove need for context in Sentry.init for Android ([#117](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/117))

### Dependencies

- Bump Java SDK from v6.14.0 to v6.33.1 ([#139](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/139))
  - [changelog](https://github.com/getsentry/sentry-java/blob/main/CHANGELOG.md#6331)
  - [diff](https://github.com/getsentry/sentry-java/compare/6.14.0...6.33.1)

## 0.2.1

### Fixes

- fix: beforeBreadcrumb discarding if hook is not set ([#105](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/105))

## 0.2.0

### Features

- feat: automatically disable `io.sentry.auto-init` ([#93](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/93))

### Fixes

- fix: NSNumber to Kotlin Long crash during SentryException conversion ([#92](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/92))

### Improvements

- ref: improve samples & add SPM docs ([#82](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/82))

## 0.1.1

### Fixes

- fix: beforeSend dropping events if not set in options ([#79](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/79))

## 0.1.0

### Features

- feat: beforeSend / fingerprinting ([#70](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/70))
- feat: configuring http client errors for Apple targets ([#76](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/76))
- feat: improve Objc/Swift experience with @HiddenFromObjc ([#62](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/62))
- feat: add view hierarchy ([#53](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/53))

### Fixes

- ref: use explicit api & add code consistency ([#63](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/63))
- fix: cocoa crash handling due to sdkInfo removal in cocoa sdk ([#68](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/68))

## 0.0.3

### Fixes

- fix: crash on Android API levels 23 and below ([#61](https://github.com/getsentry/sentry-kotlin-multiplatform/pull/61))

## 0.0.2

### Various fixes & improvements

- remove other sdks in .craft.yml (#58) by @buenaflor
- fix: sdk name (#57) by @buenaflor
- chore: update readme (#56) by @buenaflor
- bump craft minVersion to 1.2.1 (#55) by @buenaflor

## 0.0.1-alpha.2

### Features

- JVM, Android, iOS, macOS, watchOS, tvOS integration
- Sentry init and close
- Capture Message
- Capture Exception with proper stack traces
- Custom unhandled exception handler on Cocoa to properly catch crashes and the stacktrace
- Scope configuration globally and locally
- User Feedback
- Attachments to Scope
- Screenshots option for Android and iOS
- Add beforeBreadcrumb hook
- Kotlin Multiplatform Sample project
