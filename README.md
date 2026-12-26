# Mobile app

The Flutter app for iPhone and Android. Why it exists: [ADR 0202](../../doc/decisions/0202-a-flutter-app-beside-the-web-app.md). Its design: [the mobile plan](../../doc/plans/13-mobile-app.md). What is built: [the roadmap](../../doc/plans/08-roadmap.md). Its licence has one permission the rest of the repository does not: [LICENSE.md](LICENSE.md).

## Running it

Install [FVM](https://fvm.app). Then, from the repository root, `./build.ps1 Mobile-Install`, and in this folder `fvm flutter run` with a simulator, emulator or phone. The checks and release builds are the `Mobile-*` targets ([commands](../../CLAUDE.md#commands)).

## Rules

1. Flutter and Dart run through FVM only (`fvm flutter`, `fvm dart`), never a `flutter` on the PATH.
2. The id is `dev.kungfood.app` on both phones. It never changes.
3. Import `material_ui`, never `package:flutter/material.dart`.
4. Plugins come through Swift Package Manager. A plugin that needs CocoaPods is not used.
5. No signing team, key or machine path is committed. Xcode writes `DEVELOPMENT_TEAM` back into `project.pbxproj` when you pick a team: take it out before you commit.
6. Where a test goes: [the tests README](../../tests/README.md).

## Changing the Flutter version

Run `fvm use <version>` here, which edits `.fvmrc`, then `fvm flutter pub get`, then `./build.ps1 Mobile-Checks` and both builds. Commit `.fvmrc` and `pubspec.lock` together.

## The icon

It is the web app's, `src/web/public/icon.svg`. iOS has one 1024 by 1024 opaque PNG rendered from it. Android has an adaptive icon whose foreground, `drawable/ic_launcher_foreground.xml`, repeats the SVG's paths. A change to the SVG is made to both by hand.
