# Architecture

How the app's code is built. Why: [decision 0007](decisions/0007-how-the-app-is-built.md). What the app does, and what is built: [the plan](plan.md).

A rule marked **T** is checked by `test/architecture`, **L** by the analyzer. The others are held only by review. The queue is not built yet: the slice that first needs it builds it on these rules.

## Folders

| Folder of `lib` | Holds | May import, beside itself |
|---|---|---|
| `kitchen/` | The Kitchen engine: exact quantity maths | nothing |
| `domain/` | Immutable types and pure rules: what a list looks like with its waiting changes, what a refusal means | `kitchen` |
| `platform/` | One wrapper for each plugin or phone ability: clock, secure storage, camera, notifications | nothing |
| `data/` | Repositories, sync, the queue, the session. `data/api/` is the API client and `data/database/` is Drift | `domain`, `kitchen`, `platform` |
| `ui/` | The look and the shared widgets. They take plain values and know no recipe | nothing |
| `features/<feature>/` | A screen, its state and its own widgets. What two features need is in `features/shared/` | `data`, `domain`, `kitchen`, `platform`, `ui` |
| `app/` | Start-up, the root scope, routes | `data`, `domain`, `features`, `platform`, `ui` |

1. **T** The table holds. So does a list of the packages and Dart libraries each folder may import, in `test/architecture/source_rules.dart`. A new package gets a line there, in the pull request that adds it.
2. **T** Only `data/` imports `data/api/` and `data/database/`. A repository answers with types of `domain/`, never with one of theirs; no test sees that.
3. **T** A feature never imports another feature, only `features/shared/`.
4. **T** Features import `package:flutter/widgets.dart`, not `material_ui`. A control that has no wrapper gets one in `ui/`.
5. **T** The time is read only in `platform/`. A rule in `domain/` is given the time.
6. **T** Nothing in `lib` exports another file, and a file's only part is its own generated one. Both hide where a name comes from. The generated API client, in `data/api/generated/`, is left out of this.
7. A screen opens another feature's screen through a callback in its constructor, such as `onOpenRecipe`. The route in `app/` gives it.

## The API client

Why it is as it is: [decision 0013](decisions/0013-the-api-client-is-generated.md). It is in `data/api/`.

1. **A slice adds the operations it uses** to `tool/api_operations.txt`, one `operationId` on each line, sorted with capitals before small letters, and runs `./checks.sh generate`. Only those operations and the types they reach are in `data/api/generated/`.
2. The generated client is given a `ServerHttpClient`. It marks each request as the app's, follows no redirect, gives up after 20 seconds without a whole answer, and throws for any status that is no success.
3. **A call of the generated client is made through `askServer`**, which answers with a `ServerAnswer`. The function it is given holds that call and nothing of ours, since a `TypeError`, `FormatException` or `ClientException` in it, and an `ArgumentError` worded as the generated decoder's, is taken for a body that was not understood. What is made of the value is made after it.
4. The four answers, and what each does to a queued change ([the table below](#data)):

   | `ServerAnswer` | When | In the table |
   |---|---|---|
   | `Answered` | A success that was understood | Success |
   | `Refused` | Any other status, with an `ApiProblem` | By its status and problem type |
   | `NotReached` | No connection, no whole answer in time, or one that is not HTTP | None |
   | `NotUnderstood` | A success whose body is not what the API document says, such as a sign-in page of a Wi-Fi | None |

5. A value the app does not know, in a list of values, is kept as it came. A field it does not know is ignored.

## Data

```
server ── sync ──▶ database ──▶ repository ──▶ provider ──▶ screen
   ▲                  │                                       │
   └──── queue ◀──────┴────────── a change ◀──────────────────┘
```

1. **A screen reads the database, never an answer.** A repository gives a stream from the database, sync writes the server's answers into it, and the screen follows. What needs a connection (Suggest, checking an import) is an action that returns its outcome and is not kept.
2. **The copy holds only what the server said.** A change made offline is a row in the queue. What is shown is the copy with the waiting changes applied, by a pure function in `domain/`. So a read can never take back a waiting change, and dropping a refused one is deleting its row.
3. **Each database has one queue**, for every kind of change. A change has its household, order, words that name it to a person, and an id made on the phone, so that sending it twice does no harm. A request that makes something outside the queue, such as saving a new recipe, carries such an id too. No feature sends a queued change itself.
4. **The queue has a line for each thing of a household**: its shopping list, its pantry, its cook log, its imports. A line is sent in order. One that has to wait does not hold up the others.
5. **What an answer does to a change:**

   | Answer | The change |
   |---|---|
   | Success, or a tick, change or delete of a thing that the server says is gone (its own problem type, a URN such as the one that ends `no-such-shopping-item`) | leaves the queue |
   | A refusal of what the change says, from a list of problem types in `domain/` | is no longer applied or sent, and stays as refused until the person has seen it |
   | None, 408, 429, 5xx | stays, and its line waits |
   | 401, or the server is too old or too new for the app | stays, and every line of that database waits |
   | Anything else: a suspended household, a full quota, a problem the app does not know | stays, and its line waits |

   A person can see what waits, why, and delete it. So a change is lost only when the list says so or a person does. A new thing (an item, a cook, an import) is never dropped because something it names is gone: that is a refusal to show. Something shared is never on the list.
6. **A change leaves the queue in the transaction that writes the server's answer to the copy.** If it left before, what the person did would vanish from the screen until the next read.
7. **An answer is written in one transaction.** One older than the copy is not written, and its change still leaves the queue, since the newer copy has it.
8. A recipe draft is in a table of its own. It is not in the copy, and not in the queue: a person saves it.

### The database

Why the recipes are kept as they are: [decision 0021](decisions/0021-every-recipe-on-the-phone.md). What the next list needs:

1. `KitchenDatabases` gives the one database of an account and deletes it. Closing one waits for the work under way and for the file to be closed, never for a listener of a stream: a page under another has paused its own, and Drift's `close()` would wait for it for ever. A list adds its tables to `KitchenDatabase`, with `household` in the key, deletes them in `deleteOtherHouseholds`, and queries them in a DAO of its own. Only `data/database/` imports Drift. Drift does not know of a cascade, so a stream over a table that one empties names the parent table in `readsFrom` too.
2. A sync writes through `runIfOpen` and one transaction, and asks in it whether the kitchen is still wanted. So nothing is written after a sign-out or for a household the account has left.
3. A table keeps the server's JSON, taken from the body with `BodyKeepingClient` once the generated call has read it. A type that needs a new field raises `ServerFit.appLevel` in the same change, and every copy is then read again.
4. `lib/app` starts `RecipeSyncer` when the app starts, comes to the front, changes kitchen or has a kitchen that is newly to be synced, and a screen when a person pulls it down. What is to be synced is said in one place, `KitchenList.isDue`. Photos are fetched after a sync and are no part of it.
5. A database that SQLite finds corrupt is replaced by the sync that meets it, or by "Try again" (`RecipeSyncer.repairKitchen`), and a repository is made again for the new one (`KitchenDatabases.watchReplacements`).
6. A sync may not delete what a person chose on the phone or what only opening a recipe brought: the scale and units of a recipe stay while it does, and its large photo while the photo's version does. So a recipe is written over its row, never removed and added.
7. `RecipeOpener` does what opening a recipe asks of the server: it says the recipe was viewed and copies the large photo. The tap starts it without waiting, no page needs it to have worked, and a failure is reported and shown nowhere.

## Kitchens kept apart

A kitchen is a household on a server. Each server and account has its own database.

1. **A repository is given its database, client and household when it is made, and keeps them.** It never asks which kitchen is open. An answer that comes after a switch is then saved where it belongs.
2. **A provider of household data takes its kitchen as an argument**: `shoppingItemsProvider(kitchen)`. A screen is given its kitchen by its route. Only `app/` and the list of kitchens know which kitchen is open. So a screen never shows the last kitchen's items while the new one's load, and an action goes to the kitchen it was shown for.
3. Every table of household data has the household in its key, and every query names it.
4. **An action takes its repositories before its first `await`, and returns its outcome.** After one the screen may be gone, and its `ref` then throws:

   ```dart
   @riverpod
   class ShoppingItems extends _$ShoppingItems {
     @override
     Stream<List<ShoppingItem>> build(Kitchen kitchen) =>
         ref.watch(shoppingRepositoryProvider(kitchen)).watchItems();

     Future<CheckOutcome> checkItems(List<String> ids) async {
       final repository = ref.read(shoppingRepositoryProvider(kitchen));
       for (final id in ids) {
         await repository.checkItem(id);
       }
       return const Checked();
     }
   }
   ```

   The screen follows the database, so an action rarely sets `state`. One that does takes `final ref = this.ref;` first and checks `ref.mounted` on that one: the notifier's own `ref` is a new one after a rebuild, and says it is mounted. What it would have set is then dropped, so nothing a person must see is only in `state`.
5. Signing out warns when something would be lost, and says what: waiting changes, files in shared storage, recipe drafts. Then it closes the database and deletes it, with that account's files. A database runs its first query before anything is given it, since one that was never opened can make its file again after the close. A write to a closed database is the one failure that is expected and dropped.

## Signing in, and parts outside the app

Why it is as it is: [decision 0016](decisions/0016-signing-in-to-a-server.md).

- **A repository is given the client of its kitchen**, made from its server and account: `Api(sessions.openClient(server, accountId), baseUrl: Uri.parse(server.origin))`, with `sessions` from `signInSessionsProvider`. The client adds the token, renews, and sends once more after a 401. A body that is a stream or files is not sent again: its 401 reaches the caller. A sign-in that has ended answers 401, and one that could not be renewed answers as not reached.
- `/oauth/token` and `/oauth/revoke` are not in the API document: `OAuthClient` calls them.
- `KitchenRepository.watchKitchens` is the list of accounts and kitchens. `app/` and the list of kitchens read which one is open.

1. **Only the app renews the sign-in**, in one place, and requests that need it at the same moment wait for the same renewal. Work in the background, in another isolate or engine, does not renew it and does not send the queue. Two renewals at once can end the sign-in.
2. A share extension or widget may read the access token. The refresh token stays with the app.
3. **The database is in the app's private folder**, never in storage shared with an extension: iOS ends an app that is suspended while it holds a lock on a shared database.
4. **What a person shares or ticks there is always written first**, in shared storage, whole, under another name and then renamed: a file, or a folder when it has photos or documents. It holds the server, the account, the household, the time and the id of the change.
5. **An extension sends only what was shared**, and only while the access token is valid. Imports may arrive in any order; a tick may not, so only the app sends one. The extension deletes the file when the server has accepted it.
6. Each time the app comes to the front, before it takes any other change, it moves the files that are left into the queue of their account, oldest first: it writes the row, with the same id, and only then deletes the file. An item sent or moved twice is kept once, since the server knows its id.

## Riverpod

1. **T** A provider is made with `@riverpod`. The legacy providers, mutations and Riverpod's own offline storage are not used.
2. A provider reads. Something a person does is a method of a notifier, called from the tap, never from a `build` or `initState`.
3. `ref.watch` in a `build`, `ref.read` in a callback, and never a `ref.read` after an `await` ([Kitchens kept apart](#kitchens-kept-apart)).
4. Only providers, notifiers and widgets have a `ref`. Every other class is given what it needs in its constructor, so a test can make it without Riverpod.
5. What one widget alone needs (typed text, an open row, an animation) is in its `State`, not in a provider.
6. `keepAlive` is for what lives as long as the app or a kitchen: databases, sessions, the queue. It does not keep a provider listening: one that nobody listens to has its own `ref.listen` paused. So `lib/app` listens to sync and the queue.
7. **T** `ProviderScope` and `ProviderContainer` are only in `lib/app`. No provider is scoped to a part of the screen.
8. A failed provider is not run again by itself (`lib/app/root_scope.dart`). Sync and the queue decide when to try again.

## Failures

1. **What can be expected is a value**: a refusal, no signal, a server that needs an update. The method answers with a sealed type and the screen handles it with a `switch` that has no default, so a new case does not compile until every screen handles it. A problem the app does not know has its own case, since a server may be newer.
2. An exception is a bug or a broken phone. **L** A `catch` names what it catches. It never drops it in silence. `askServer` also catches what the generated client throws for an answer (`FormatException`, `TypeError`, `ClientException` and some `ArgumentError`s), since that comes from the server.
3. **A tap waits for what it starts.** A control in `ui/` whose tap can do work takes a `Future<void> Function()`, is off while it runs, and reports a failure. The analyzer does not see a future dropped by a plain callback: `onPressed: () => save()` passes. Opening a page or a sheet is not work: what opens one returns `void`, so nothing waits until it is closed.
4. **L** A call whose future is dropped in a statement is an error, unless it is marked `unawaited`, which is for work that nothing depends on. Saving never is. **T** `.ignore()` is not used.
5. **L** An `// ignore` says why on the line above it.

## The Kitchen engine

1. It passes the shared golden fixtures. The C# engine is the authority: change the fixtures first, there.
2. **T** No `double`, `num`, decimal literal or `/`.
3. An amount is made of `BigInt`. Dart's `int` has 64 bits and overflows without a word, so it is for counts and positions only.

It is ported from the C# engine, with its names ([decision 0018](decisions/0018-the-kitchen-engine-in-dart.md)), and has what a phone needs with no signal:

| In the app | Worked out by the server only |
|---|---|
| Exact fractions, units, both unit views, counts and display text; scale modes; the weight view; servings, pan and scaling from an ingredient; reading an ingredient line, an amount on its own and a unit name | Linked recipes' factors, food weights, shopping sums, nutrition, what is left after cooking |

A changed table reaches the app with a newer release's copy ([files from the server](plan.md#files-from-the-server)). Its tests then fail until the engine follows. A new table fails `test/kitchen/kitchen_tables_test.dart` until a test runs it or it is named as the server's only.

## Tests

Test behaviour, each once, with the failing test first. A test has the path of what it tests, under `test/`.

| What | How | Stand-ins |
|---|---|---|
| A rule in `kitchen/` or `domain/` | Plain Dart, calling it | none |
| A repository, sync or the queue | The real classes on a real database in memory | an HTTP client that gives the answers of the API document |
| A screen | A widget test on the real repositories | the same, and the clock |
| A journey | An emulator, against the real system | none |

A database in a widget test is made with `DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true)`. Without it Drift leaves a timer and the test fails.

There are no fakes of our own repositories, and no tests that compare pictures: text is drawn differently on a Mac and on Linux. A pull request with new UI has screenshots.

## Generated code

Generated files are committed and never edited. `./checks.sh generate` writes them, and `./checks.sh check` generates them again elsewhere and fails on a file that differs, is missing or is left over.

| Folder | Made from |
|---|---|
| `lib/ui/generated/` | The server's `theme.css` and drawn covers |
| `lib/data/api/generated/` | The server's `openapi.json`, cut to `tool/api_operations.txt` |
| `*.g.dart` beside its file | The `@riverpod` providers of `lib`, by `riverpod_generator`, and the Drift database and DAOs, by `drift_dev` |

Another kind of generated code adds its folder to `checks.sh`. The API client's files tell the analyzer to leave out lints, not errors or warnings.

## Adding a feature

1. Read the feature's part of [the plan](plan.md), the server's ADR for it, and one feature that is finished.
2. Write the rules in `domain/`, tests first.
3. Add the tables, the repository and its provider in `data/`, and what sync and the queue need. A table's row class is named with `@DataClassName` and ends in `Row`: Drift's own choice of name is the one the type in `domain/` has.
4. Add `features/<feature>/`: the screen, its state, its widgets. Missing controls go in `ui/`.
5. Add the route in `app/`.
6. Update "What is built" in the plan.

## Style

- Names say what a thing does, and a method's name has a verb: `readWaitingChanges`, not `waitingChanges()`.
- A comment is there only when the code cannot say it. On a class or method it is a `///` line that says what it does.
- A file holds one public type and is named for it. The cases of a sealed type are together.
