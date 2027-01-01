# Kung Food mobile

The Flutter app for iPhone and Android, for [Kung Food](https://github.com/Kung-Food/kung-food), a household's recipes, meal plan, pantry and shopping list. Its design, what is built and what comes next: [the plan](doc/plan.md). How the code is built: [the architecture](doc/architecture.md).

The server, the web app and the decisions behind both are in [Kung-Food/kung-food](https://github.com/Kung-Food/kung-food).

## Running it

Install [FVM](https://fvm.app). Then `./checks.sh install`, and `fvm flutter run` with a simulator, emulator or phone.

| Command | What it does |
|---|---|
| `./checks.sh install` | The pinned Flutter and the packages of `pubspec.lock` |
| `./checks.sh check` | [The server's files](doc/plan.md#files-from-the-server) and [the generated files](doc/architecture.md#generated-code) are as they should be; format, analyze and tests, among them the architecture's rules marked T. An analyzer message of any level fails it. Needs a connection |
| `./checks.sh copy-server-files <tag>` | Takes `server_files/` from another release of the server, all of them or none |
| `./checks.sh generate` | Writes the colours and covers of `lib/ui/generated` and the API client of `lib/data/api/generated` from `server_files/`, and the `*.g.dart` files of the providers |
| `./checks.sh android` | Release app bundle. Needs a JDK and the Android SDK |
| `./checks.sh ios` | Release iPhone app, unsigned. Needs a Mac with Xcode |

CI runs `check`, `android` and `ios` on every pull request, without the two builds when only documents changed. GitHub sometimes has no Mac for the iPhone build and gives up after 15 minutes. That job is then run again by itself, up to three times.

## Rules

1. Flutter and Dart run through FVM only (`fvm flutter`, `fvm dart`), never a `flutter` on the PATH.
2. The id is `dev.kungfood.app` on both phones. It never changes.
3. Import `material_ui`, never `package:flutter/material.dart`, and only in `lib/ui` and `lib/app`.
4. Plugins come through Swift Package Manager. A plugin that needs CocoaPods is not used.
5. No signing team, key or machine path is committed. Xcode writes `DEVELOPMENT_TEAM` back into `project.pbxproj` when you pick a team: take it out before you commit.
6. A check exists once, in `checks.sh`. CI calls it.
7. A file the server owns is never edited here ([Files from the server](doc/plan.md#files-from-the-server)).
8. Only files on [the server's list](https://github.com/Kung-Food/kung-food/blob/main/LICENSE-APP-STORES.md) are copied or ported from there. A file that is not on it is added to it first.
9. A package is added only if its licence, and those of the packages it brings, allow the app stores: MIT, BSD, Apache 2.0 and similar, and for fonts the SIL Open Font License. One under the GPL, LGPL or AGPL is not used, unless it has its own permission for app stores.

## Changing the Flutter version

Run `fvm use <version>`, which edits `.fvmrc`, then `fvm flutter pub get`, then `./checks.sh check` and both builds. Commit `.fvmrc` and `pubspec.lock` together.

## The icon

It is the web app's, [`src/web/public/icon.svg`](https://github.com/Kung-Food/kung-food/blob/main/src/web/public/icon.svg). iOS has one 1024 by 1024 opaque PNG rendered from it. Android has an adaptive icon whose foreground, `drawable/ic_launcher_foreground.xml`, repeats the SVG's paths. A change to the SVG is made to both by hand.

## Licence

The [GNU Affero General Public License v3.0](LICENSE), with [a permission for app stores](LICENSE-APP-STORES.md). A contribution comes with that permission.
