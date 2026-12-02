# Release — Change Backlog

> Running log of changes to this feature. Every change is one dated line, newest first.
> Format: `- YYYY-MM-DD — <what changed>` (one or two lines max).

## Changes

- 2026-12-02 — Flavors removed (owner: no environments for now): `lib/main.dart` is the only entry point and the release script builds it. Preflight now checks the iOS SDK for Apple's ITMS-90725 (Xcode 27 from April 2027): warns now, refuses from 2027-04-01. README reduced to run / build / deploy commands.
- 2026-11-28 — Initial user-story documentation authored (business + technical) while implementing `scripts/deploy_stores.sh` (ported from sweetgathering, split into `scripts/release/*`) and shipping 1.0.0+1: Play internal testing (versionCode 1) and TestFlight (delivered), both obfuscated with symbols in Crashlytics.
