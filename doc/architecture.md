# Architecture

How the app's code is built. Why: [ADR 0674](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0674-how-the-mobile-app-is-built.md). What the app does, and what is built: [the plan](plan.md).

A rule marked **T** is checked by `test/architecture`, **L** by the analyzer. The others are checked by nobody but the reviewer. Drift, the API client, the queue and the sign-in are not built yet: the slice that first needs one builds it on these rules.

## Folders

| Folder of `lib` | Holds | May import, beside itself |
|---|---|---|
| `kitchen/` | The Kitchen engine: exact quantity maths | nothing |
| `domain/` | Immutable types and pure rules: what a list looks like with its waiting changes, what a refusal means | `kitchen` |
| `platform/` | One wrapper for each plugin or phone ability: clock, secure storage, camera, notifications | nothing |
| `data/` | Repositories, sync, the queue, the session. `data/api/` is the generated client and `data/database/` is Drift | `domain`, `kitchen`, `platform` |
| `ui/` | The look and the shared widgets. They take plain values and know no recipe | nothing |
| `features/<feature>/` | A screen, its state and its own widgets. What two features need is in `features/shared/` | `data`, `domain`, `kitchen`, `platform`, `ui` |
| `app/` | Start-up, the root scope, routes | `data`, `domain`, `features`, `platform`, `ui` |

1. **T** The table holds. So does a list of the packages and Dart libraries each folder may import, in `test/architecture/source_rules.dart`. A new package gets a line there, in the pull request that adds it.
2. **T** Only `data/` imports `data/api/` and `data/database/`. No type of either leaves `data/`: a repository answers with types of `domain/`.
3. **T** A feature never imports another feature, only `features/shared/`.
4. **T** Features import `package:flutter/widgets.dart`, not `material_ui`. A control that has no wrapper gets one in `ui/`.
5. **T** The time is read only in `platform/`. A rule in `domain/` is given the time.

## Data

```
server ── sync ──▶ database ──▶ repository ──▶ provider ──▶ screen
   ▲                  │                                       │
   └──── queue ◀──────┴────────── a change ◀──────────────────┘
```

1. **A screen reads the database, never an answer.** A repository gives a stream from the database, sync writes the server's answers into it, and the screen follows. What needs a connection (Suggest, checking an import) is an action that returns its outcome and is not kept.
2. **The copy holds only what the server said.** A change made offline is a row in the queue. What is shown is the copy with the waiting changes applied, by a pure function in `domain/`. So a read can never take back a waiting change, and dropping a refused one is deleting its row.
3. **There is one queue**, for every kind of change, with the rules of [ADR 0050](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0050-offline-shopping-list.md). A change has its household, its order, words that name it to a person, and an id made on the phone, so that sending it twice does no harm. No feature sends a queued change itself.
4. **An answer is written in one transaction**, and an answer older than the copy is dropped.

## Kitchens kept apart

A kitchen is a household on a server. Each server and account has its own database.

1. **A repository is given its database, client and household when it is made, and keeps them.** It never asks which kitchen is open. An answer that comes after a switch is then saved where it belongs.
2. Only providers watch which kitchen is open, and switching makes new repositories.
3. Every table of household data has the household in its key, and every query names it.
4. Signing out closes the database before deleting it. A write that comes later fails and is dropped.

## Signing in, and parts outside the app

1. **Only the app renews the sign-in**, in one place, and requests that need it at the same moment wait for the same renewal. Two renewals at once can end the sign-in.
2. A share extension or widget may read the access token. The refresh token stays with the app. With no valid access token it keeps the item for the app to send.
3. **The database is in the app's private folder**, never in storage shared with an extension: iOS ends an app that is suspended while it holds a lock on a shared database.
4. Shared storage holds small files, one for each item, written under another name and then renamed. The app moves them into the queue.

## Riverpod

1. **T** A provider is made with `@riverpod`. The legacy providers, mutations and Riverpod's own offline storage are not used.
2. A provider reads. Something a person does is a method of a notifier, called from the tap, never from a `build` or `initState`.
3. `ref.watch` in a `build`, `ref.read` in a callback. After an `await` in a notifier, check `ref.mounted` before setting the state.
4. Only providers, notifiers and widgets have a `ref`. Every other class is given what it needs in its constructor, so a test can make it without Riverpod.
5. What one widget alone needs (typed text, an open row, an animation) is in its `State`, not in a provider.
6. `keepAlive` is for what lives as long as the app or a kitchen: databases, sessions, the queue.
7. **T** `ProviderScope` is only in `lib/app`, and no provider is scoped to a part of the screen.
8. A failed provider is not run again by itself (`lib/app/root_scope.dart`). Sync and the queue decide when to try again.

## Failures

1. **What can be expected is a value**: a refusal, no signal, a server that needs an update. The method answers with a sealed type and the screen handles it with a `switch` that has no default, so a new case does not compile until every screen handles it. A problem the app does not know has its own case, since a server may be newer.
2. An exception is a bug or a broken phone. **L** A `catch` names what it catches, and what it catches is never dropped in silence.
3. **L** Every future is awaited, or marked `unawaited` when nothing depends on it. Saving never is.
4. **L** An `// ignore` says why on the line above it.

## The Kitchen engine

1. It passes the shared golden fixtures. The C# engine is the authority: change the fixtures first, there.
2. **T** No `double`, `num`, decimal literal or `/`.
3. An amount is made of `BigInt`. Dart's `int` has 64 bits and overflows without a word, so it is for counts and positions only.

## Tests

Test behaviour, each once, with the failing test first. A test has the path of what it tests, under `test/`.

| What | How | Stand-ins |
|---|---|---|
| A rule in `kitchen/` or `domain/` | Plain Dart, calling it | none |
| A repository, sync or the queue | The real classes on a real database in memory | an HTTP client that gives the answers of the API document |
| A screen | A widget test on the real repositories | the same, and the clock |
| A journey | An emulator, against the real system | none |

There are no fakes of our own repositories, and no tests that compare pictures: text is drawn differently on a Mac and on Linux. A pull request with new UI has screenshots.

## Generated code

Generated files are committed and never edited. The slice that adds the first one adds its check to `checks.sh check`: generate again, and fail when a file differs.

## Adding a feature

1. Read the feature's part of [the plan](plan.md), the server's ADR for it, and one feature that is finished.
2. Write the rules in `domain/`, tests first.
3. Add the tables, the repository and its provider in `data/`, and what sync and the queue need.
4. Add `features/<feature>/`: the screen, its state, its widgets. Missing controls go in `ui/`.
5. Add the route in `app/`.
6. Update "What is built" in the plan.

## Style

- Names say what a thing does, and a method's name has a verb: `readWaitingChanges`, not `waitingChanges()`.
- A comment is there only when the code cannot say it. On a class or method it is a `///` line that says what it does.
- A file holds one public type and is named for it. The cases of a sealed type are together.
