# 0007: How the app is built: one path for data, Riverpod and Drift

Date: 2026-12-30. Status: accepted.

## Context

Issue 7. The app ([server 0202](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0202-a-flutter-app-beside-the-web-app.md)) has a plan for what it does and none for how its code is built. Most of that code is written by AI in separate sessions, and each session copies what it finds. The app must work offline, hold several kitchens on several servers, and share its sign-in with parts that run outside it. Those are the places where two ways of doing one thing lose data.

## Decision

The rules are in [the architecture](../architecture.md). What they rest on:

1. **Layers, with imports checked by tests.** `kitchen`, `domain`, `platform`, `data`, `ui`, `features` and `app`, close to Flutter's own guide: screens over repositories over the API and the database. Features do not import each other.
2. **One path for data.** A screen follows the phone's database. Sync alone writes the server's answers there.
3. **The copy holds only what the server said**, and waiting changes are applied when it is read. The web app writes a change into its copy and applies it again after each read ([server 0050](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0050-offline-shopping-list.md), decisions 2 and 5).
4. **One queue in each database for every kind of change**, not one for each feature, with a line for each thing of a household, so that an import the server keeps failing on does not hold up the shopping list.
5. **A change is dropped only for a refusal the app has on a list.** Server 0050 drops it for any answer that is not a 5xx. The app's access token lasts an hour, so a 401 is ordinary, and a suspended household or a full quota passes: each would empty a queue that may hold days of changes. An answer not on the list keeps the change, and the person may delete it.
6. **The kitchen is an argument, never something looked up.** A provider takes it, and a repository keeps the household and database it was made with. So what comes after a switch of kitchen is saved where it belongs, and no screen shows one kitchen's items as another's.
7. **Only the app renews the sign-in.** The server takes a used refresh token again for 30 seconds and then ends the sign-in, so an extension that renews by itself could sign the phone out. Extensions read the access token only.
8. **The database is private to the app.** iOS ends an app that is suspended while it holds a lock on a database in shared storage. Extensions write files, which the app moves into its queue.
9. **Riverpod**, which the owner knows and chose, with one way to use it: generated providers, nothing legacy or experimental, no scoping, and no automatic retries, which would compete with the queue.
10. **Drift** for the database: typed SQL, streams that follow a change, transactions, and a database in memory for tests.
11. **A test for each rule that a test can hold**, in the app's own test run. An `// ignore` does not silence it, and it needs no lint package for our folders.

## Costs accepted

1. Generated code, for providers, tables and the API client, and a check that it is up to date.
2. A list of packages and folders to edit when either grows.
3. Something shared when the access token has ended waits until the app is opened.
4. `riverpod_lint` runs in the analyzer. Its own version is pinned, but the packages it brings are not in `pubspec.lock`, so a check can fail with no change of ours.
5. A refusal the app does not know holds up its line until the person deletes the change or the app learns it.
6. Several rules are held only by review: which kitchen an answer is saved in, who renews the sign-in, whole numbers that may overflow, a tap that does not wait for what it starts. The slices that build those parts add their tests.

## Not chosen

1. **Cubit (`flutter_bloc`).** Fewer ways to write the same thing, so fewer rules. The owner knows Riverpod, and the rules above close most of the difference.
2. **`ChangeNotifier` with `provider`**, as Flutter's example app has it. More to write by hand for each screen that follows the database.
3. **Riverpod's own offline storage.** It is experimental, and it keeps a provider's state, not a queue or a copy that can be searched.
4. **Read from the API, and from the database when that fails**, as the web app does. Every recipe has to be on the phone, not only those opened before, so the database is filled by sync anyway.
5. **An import lint from a package.** An `// ignore` silences it.
6. **Providers that watch which kitchen is open.** Tried: Riverpod keeps the last value while the new one loads, so a tap just after a switch sent one kitchen's item to the other.
