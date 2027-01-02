# Mobile app

A Flutter app for iPhone and Android, beside the web app. Why there is one: [ADR 0202](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0202-a-flutter-app-beside-the-web-app.md). Why it has its own repository: [ADR 0214](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0214-the-mobile-app-has-its-own-repository.md). "Hard rule" means one in the server repository's [CLAUDE.md](https://github.com/Kung-Food/kung-food/blob/main/CLAUDE.md#hard-rules).

## What is built

Epic A, and slices 1 to 4 of epic B:

- An app that starts on both phones, with its checks, builds and licence permission.
- The look, the five tabs (all but Recipes with an empty screen), and the shared controls in `lib/ui`, shown together on a gallery page that release builds do not have.
- In the server: `/api` accepts the app's sign-in, and `GET /api/server` says what a server is.
- Connect, sign in and switch: a server's address, sign-in on its own page, the list of servers and kitchens, sign-out, and what is said when a sign-in has ended or an update is needed ([decision 0016](decisions/0016-signing-in-to-a-server.md)).
- [The API client](architecture.md#the-api-client), generated for the operations the app uses.
- [The Kitchen engine](architecture.md#the-kitchen-engine) in Dart, which passes the golden rows of the parts it has.
- Every recipe of every kitchen on the phone, with its list photo and the cookbooks' names ([decision 0021](decisions/0021-every-recipe-on-the-phone.md)), and the rules of the list's search, filters and sort.
- The Recipes tab: the list with its search, filters and sort, read from the phone, and what it says while the first copy runs or there is no connection.
- A recipe's page, read from the phone: facts, food warnings and the note from last time; ingredients, instructions, notes and nutrition; scaling by servings, by what there is and to a pan, in US, metric or weight, kept for each recipe; the screen stays on while it is shown. Cook history, and finding ingredients a step names without a link, are not built.

[The architecture](architecture.md)'s rules, with checks for some of them. Not built: the rest.

## What it is for

1. **Sharing into Kung Food** from any app. iOS gives this to native apps only.
2. **Working with no signal**: every recipe on the phone, not only the ones opened before.
3. **What a phone does well**: camera, scanner, timers that ring when it is locked, widgets, Siri.

It is not a second copy of the web app. What is left out opens in the phone's browser.

| In the app | In the browser, from a link |
|---|---|
| Tonight, week plan, recipes, recipe editor, import, cookbooks, shopping, pantry, cook mode, cook log, menus | Account, household members and invitations, sharing a cookbook, reading a shared cookbook, access tokens, model key, export and restore, printing |

Admin has no link. An admin uses the web app.

## Decided by the owner, 2026-12-26

1. iOS and Android both, from the start.
2. Kung Food's look, with each phone's own behaviour.
3. Offline: read everything; list, pantry, cook log and shared links are changed offline and sent later; a recipe edit is a draft until online.
4. TestFlight and Google Play testing first, then both stores, with a licence exception for app stores in the first slice. Decided on 1 January 2027: all of it after the rest of the app is built and the owner has tried it.
5. The Flutter version is pinned with FVM.
6. The first store release has the screens in the table above. Reading shared cookbooks in the app comes later.
7. Sharing shows a small sheet and leaves the person in the app they were in.
8. Widgets, lock screen timers, Siri and the scanner are all planned, after the main screens.
9. A phone stays signed in until it has not been used for one year.
10. The app's id is `dev.kungfood.app` on both phones. It can never change after release.

## Signing in and staying signed in

The server is already an OAuth server ([ADR 0080](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0080-oauth-authorization-server.md)), but its tokens open only `/mcp`, for one household, and end after 30 days unused. The app needs more:

1. **The app is a client the server knows by itself**, with a fixed id. It is not found through a metadata document, so signing in needs no call to `kungfood.dev`.
2. **Sign-in is the web app's own page** in the system's sign-in sheet (`ASWebAuthenticationSession`, Custom Tabs or Auth Tab), with the code flow and PKCE. Passkeys, Google and passwords all work with no code in the app. Passkeys inside the app itself cannot work: iOS and Android tie them to web addresses fixed when the app is built, and every household's server has its own.
3. **The answer comes back on a custom scheme.** An `https` address would also need the server's host built into the app. Any app can claim a scheme, so PKCE is what protects the code, and the consent page is always shown.
4. **The token is for the account, not one household**, since the app switches household. It is for a new resource, `<origin>/api`. It does not open `/mcp`, and an `/mcp` token does not open `/api`.
5. **Some things need a browser session.** Admin, ways to sign in, access tokens, model keys, owners, deletion and consent refuse the app's token, through an authorization policy (hard rule 16).
6. **Every request checks the account**, as for a cookie ([ADR 0138](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0138-session-checked-every-request.md)), so a disabled account stops at once.
7. **Lifetimes, for this client only:** access token 1 hour, refresh token 1 year from its last use.
8. **A lost answer never signs a phone out.** Today a refresh token used again after 30 seconds ends the whole sign-in. A phone loses answers often: the signal drops, or iOS stops the app halfway. The slice settles how, without turning rotation off for other clients, and a test proves it: refresh, lose the answer, come back a day later, still signed in.
9. **Each phone is listed** on `/account` with its name and when it signed in, and can be ended there. Signing in on a second phone must not end the first; today a new consent ends the earlier one of the same client.
10. **Tokens are kept in the Keychain and the Android Keystore**, never in the app's database or logs. The share sheet and widgets can read the access token; only the app has the refresh token and renews the sign-in ([architecture](architecture.md#signing-in-and-parts-outside-the-app)).

## Several servers

- A **kitchen** is a household on a server. The switcher lists every kitchen by household name and server address, whatever server it is on.
- Adding a server: type its address. The app asks `GET /api/server` and says so if it is not Kung Food, cannot be reached, or is too old.
- Each server and account has its own database file and token. Signing out deletes both, after a warning if changes have not been sent.
- Only https. The session cookie already requires it. The app uses the phone's own network libraries so a certificate the owner installed on the phone is trusted; Dart's own does not look there.
- No server address is built in. The first screen may name the hosted one as an example.

### Old servers and new apps

Today the web app and server ship together, so the API may change freely. A phone app is updated by a store and a server by its owner, so they will differ.

1. `GET /api/server` (anonymous) answers the product name and an **API level**, a whole number. It gives no version, which would tell a stranger what to attack.
2. From the first store release, an endpoint the app uses only gains things. Removing or renaming needs a new API level and a period with both.
3. It also answers `oldestAppLevel`. An app written for level N works on a server when `oldestAppLevel <= N <= apiLevel`. Below it the app needs an update; above it the server does.
4. A check in the server compares `openapi.json` with a kept copy for each released app level and fails on a breaking change. A copy holds what that app uses: the document cut to its `tool/api_operations.txt`. There is no copy, and so no check, until the first store release.
5. The app will name its level. An older server gets one screen: "This server needs an update", with the address.

Why: [server ADR 0680](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0680-a-server-says-its-api-level.md).

## Offline

| | Read | Change |
|---|---|---|
| Recipes, photos, search, tags | All | A draft, saved when online |
| Cookbooks, menus, week plan, Tonight | All cookbooks and menus; this week and the next two | No |
| Shopping list | Yes | Yes: tick, add, delete, amount |
| Pantry | Yes | Yes: have, low, out, use-by, add by typing |
| Cook mode, cook log | Yes | Yes |
| A shared link, page, text, photo or file | | Kept and sent later |

- **The rules are in [the architecture](architecture.md#data)**: a copy and a queue in order; a change that cannot be sent waits; a refusal the app knows is dropped and named; a read never takes back a waiting change. They come from [ADR 0050](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0050-offline-shopping-list.md) and differ from it where [decision 0007](decisions/0007-how-the-app-is-built.md) says.
- **Every queued change is safe to send twice.** The shopping add already takes an id from the device. Pantry adds, cook log entries, imports and new recipes need the same.
- **The server gives each recipe a stamp**, and up to 50 copies at once ([server ADR 0689](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0689-a-stamp-for-each-recipe.md)). A stamp also moves with the last cook, food warnings and nutrition, which change without a new recipe version.
- **A draft remembers the version it was made from.** Saving uses the conflict answer the editor has today.
- **Photos**: list size for every recipe, kept in the database; the large one once opened, for the last 100 recipes opened. WebP, since Flutter does not promise AVIF.
- **Live changes** use the existing hub with the token in the header, while the app is open.

## Look

- Colours, type and drawn covers come from the web app. The colours are generated from the server's `theme.css` into Dart, and a check fails when they differ, so there is one home for them.
- The phone drawings in [doc/design](https://github.com/Kung-Food/kung-food/blob/main/doc/design/README.md) are the target for content and words. [Plan 12](https://github.com/Kung-Food/kung-food/blob/main/doc/plans/12-design-upgrade.md)'s rules hold, including what the owner rejected.
- The phone's own: page transitions and swipe back, sheets, menus, swipe on a row, pull to refresh, date and time pickers, haptics, text size, share sheet. Each has one wrapper in `lib/ui`, as hard rule 9 asks of the web app, or in `lib/platform` when it is a plugin.
- Tabs, in the web app's order: Tonight, Recipes, Plan, Pantry, Shopping. Why, and which controls are ours: [decision 0011](decisions/0011-the-look-and-the-shell.md). Cookbooks and menus are inside Recipes, and the kitchen switcher and settings are behind the round picture on Tonight.
- Tablets get the phone layout with a widest width. A layout of their own is not planned.

## Sharing

**iPhone.** A share extension in Swift, not Flutter: Flutter's own guide warns about the memory an extension gets. It takes a link, a Safari page, text, photos, PDF and Word.

- From Safari it takes the page as the person sees it and sends it to `POST .../imports/pages`, as the bookmark does ([ADR 0100](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0100-importing-the-page-open-in-the-browser.md)). This works for a page behind a login, which the server cannot fetch.
- It writes the item to the storage it shares with the app first, then tries to send it if the access token is still valid, then closes. What was not sent goes when the app next opens. Nothing shared is lost.
- It never opens the app: Apple documents no way for a share extension to do that.
- Saving a shared item starts an import. The recipe is still checked and saved by a person in the app (hard rule 3).

**Android.** The same sheet, as a small activity for the same kinds of item, with the same storage and sending. Pages arrive as links only.

## Engineering

How the code is built (layers, data, Riverpod, tests): [architecture](architecture.md).

- **One Flutter project**, this repository. `.fvmrc` pins an exact stable version. Every command is `fvm flutter` or `fvm dart`, in `checks.sh`, CI and docs. `.fvm/` is not committed.
- **New Flutter rules to start on, not migrate to:** `material_ui` and `cupertino_ui` (the built-in libraries are deprecated from 3.50), Swift Package Manager (CocoaPods is being retired), the iOS scene lifecycle. A plugin that needs CocoaPods is not used. Lowest versions: iOS 17 and Android 10 unless a slice shows a reason.
- **A third Kitchen port.** Scaling and units must work offline, so `lib/kitchen` is the engine in Dart and passes the shared golden fixtures. C# stays the authority (hard rule 8).
- **A generated client** from the server's `openapi.json`, committed and checked for staleness, as for the web app. `swagger_parser` writes it on `package:http`, from a rewritten copy that holds only the operations the app uses ([decision 0013](decisions/0013-the-api-client-is-generated.md)).
- **Checks are in `checks.sh`**: `check` (format, analyze, tests, generated files up to date) and `android` on Linux, `ios` on macOS. CI runs all three on every pull request, or `check` alone when only documents changed.
- **Tests** ([hard rule 2](https://github.com/Kung-Food/kung-food/blob/main/CLAUDE.md#hard-rules)): golden fixtures for the maths; the queue and sync on a real database in memory; widget tests on answers shaped by the API document; a few journeys on an emulator against the real system started by Aspire.
- **No push notifications.** They are sent with the app publisher's key, so every self-hosted server would have to send through a service run by the owner. Timers use notifications made on the phone.
- **No analytics or crash service.**

### Files from the server

`server_files/` holds copies of files the server repository owns, under the paths they have there: the colours (`theme.css`), the drawn covers with their examples, the API document (`src/web/openapi.json`) and the Kitchen's golden fixtures (`src/fixtures/kitchen`). The fixtures are copied as a whole folder, so a table that is new in a release comes along.

1. All are from one server release, whose tag is in `server_files/RELEASE`.
2. `checks.sh check` downloads that release's files and fails when a copy differs, or a golden fixture of the release is missing or one is extra.
3. Moving to a newer release is a pull request of its own: `./checks.sh copy-server-files <tag>`, `./checks.sh generate`, fix what breaks.

## Licence

The AGPL allows no further restrictions, and the App Store's terms add some. The owner may publish their own code there anyway; a contributor's code, or someone else's fork, could not be. This repository has an extra permission under section 7 of the AGPL: it may also be distributed through app stores, as long as its source stays available under the AGPL. The README says contributions come with that permission. The files the app takes from the server repository have [the same permission](https://github.com/Kung-Food/kung-food/blob/main/LICENSE-APP-STORES.md); the rest of the server and web app stays plain AGPL. The Kitchen engine is ported from the C# one, which is on that list, not from the web app's TypeScript port, which is not. No contributor agreement (CLA) is needed for this. Why: [ADR 0668](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0668-app-store-permission-for-shared-files.md).

## Epics and slices

One pull request each. A slice gets its own issue, with scenarios, when it starts. **Server** marks work in `Kung-Food/kung-food`, which gets its issue and pull request there.

### A. Foundation: a signed-in app on both phones ([epic 1](https://github.com/Kung-Food/mobile/issues/1))

1. **The project.** FVM, the three build targets, CI, the licence exception, the app's id, an empty app that starts on both phones.
2. **Look and shell.** Colours from `theme.css`, type, the five tabs, sheet, toast with Undo, row, button and cover wrappers, a gallery page, light and dark.
3. **Server: `/api` accepts the app's sign-in.** Points 1 to 9 of Signing in, with phones listed on `/account`.
4. **Server: what this server is.** `GET /api/server` and the API level. The check for breaking changes is ready and off until the first store release.
5. **The Dart client.** Generated, with the problem answers typed as in the web app.
6. **Connect, sign in, switch.** Add a server, sign in, choose a kitchen, a second server, sign out.

### B. The kitchen on a phone, offline ([epic 2](https://github.com/Kung-Food/mobile/issues/2))

1. **The Kitchen engine in Dart**, on the golden fixtures.
2. **Server: a stamp for each recipe.** The stamps, and copies of many recipes at once.
3. **The copy on the phone and the recipes list.** Sync, photos, search, tags, filters.
4. **A recipe.** Scale, units, food warnings, notes.
5. **Shopping list.** Live, the queue, by type or by dinner, putting away.
6. **Pantry.** Use first, one tap to change a state, add by typing, the queue. **Server:** adds safe to repeat.
7. **Cookbooks.** Shelf, sections, add and move a recipe.
8. **Tonight and the week.** See, place, move, skip, send to the list, Suggest.
9. **Cook mode.** Steps, screen on, timers that ring when locked, "How was it?", "What is left?", the cook history, and finding ingredients a step names without a link. **Server:** cook log entries safe to repeat.
10. **Recipe editor.** New and edit, photo, drafts, the save conflict, versions. **Server:** new recipes safe to repeat.
11. **Menus.** The list, dishes, and the timeline that ends at the serving time.
12. **Journeys on an emulator** in CI: sign in, shop offline, cook, edit.

### C. Share and capture ([epic 3](https://github.com/Kung-Food/mobile/issues/3))

1. **Import in the app.** One box, the queue of imports, checking a draft with its photo. **Server:** imports safe to repeat.
2. **Share from iPhone.**
3. **Share from Android.**
4. **Scanner for recipe cards.** The phone's document scanner, several pages, into an import.
5. **Pantry by camera.** Shelf photo, receipt, barcode, each into the checklist the web app has.

### D. On the home and lock screen ([epic 4](https://github.com/Kung-Food/mobile/issues/4))

1. **Widgets.** Tonight, and the shopping list with items to tick.
2. **Timers on the lock screen.** Live Activity and Dynamic Island on iPhone, a live notification on Android.
3. **Siri and Shortcuts, iPhone only.** "Add milk to Kung Food." Google takes no new app integrations with its assistant; the replacement, AppFunctions, was still a preview in December 2026. Android gets shortcuts on the app's icon.

### E. In the stores ([epic 5](https://github.com/Kung-Food/mobile/issues/5))

1. **Test builds.** A workflow that sends a signed build to TestFlight and Play testing.
2. **Ready for review.** Delete account starts in the app and finishes on the server's own page, a privacy page, what is sent to an AI provider said before the first photo, screen reader and large text pass.
3. **A demo server** Apple and Google can sign in to, with invented recipes, reset daily.
4. **App Store and Google Play release**, both listings, the breaking change check on.
5. **Docs.** "The mobile app" on the documentation site, and links to the stores.

## Order

A first, in order, except that 3 and 4 can go beside 1 and 2. In B, 1 to 4 come first; the rest in any order. C1 needs B3, and C2 and C3 need C1. C can start before B is finished, and is worth doing early: sharing is the main reason for the app. D needs B5, B8 and B9. E is last, once the owner has tried the whole app.

## What only the owner can do

1. Join the Apple Developer Program and open a Google Play Console account. Needed by E1.
2. Find 12 people for Google Play. A personal account made after 13 November 2023 must run a closed test with 12 testers for 14 days in a row before it may publish. Start in E1.
3. Pay for a small demo server, or offer the hosted one. Needed by E3.

## Behaviour

1. **Stays signed in.** Given I signed in and did not open the app for 11 months, when I open it, then I see my kitchen and am not asked to sign in.
2. **Lost answer.** Given the phone lost its signal while renewing its sign-in, when I open the app the next day, then I am still signed in.
3. **Lost phone.** Given my phone is listed on `/account`, when I end it there, then its next request is refused and the app asks to sign in.
4. **Two servers.** Given kitchens on two servers, when I switch, then I see only that kitchen's recipes and list, also with no signal.
5. **In the shop.** Given no signal, when I tick three items and add one, then they show at once, and my partner's phone shows the same after I reconnect.
6. **A recipe never opened.** Given I opened the app online yesterday, when I search with no signal for a recipe I never opened, then I can read it, scale it and cook it.
7. **Share.** Given a recipe page in Safari, when I share it to Kung Food and tap Save, then I am back on the page, and the recipe waits in the app to be checked.
8. **Share with no signal.** Given no signal, when I share a page, then it is kept, and imported once when I open the app with a signal.
9. **Old server.** Given a server older than the app needs, when I add it, then the app says it needs an update and does not ask me to sign in.
10. **Not for admins.** Given I am an instance admin, when the app's token is used on an admin endpoint, then it is refused.

## Open questions

1. Does Google sign-in on a server's page bring Apple's rule 4.8 (another private way to sign in) to the app? A passkey may satisfy it. Ask in E2; the demo server can leave Google off.
2. Does `cupertino_ui` follow the current iOS look closely enough for date pickers and menus? Bars and sheets are our own. Look in the first slice that needs one, on a real phone.
3. How much space does a large household take on the phone? 3,000 invented recipes took 34 MB with photos of about 4 KB each. Measure it with real photos, which are larger.
