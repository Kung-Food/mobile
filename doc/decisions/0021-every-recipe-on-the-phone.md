# Every recipe is kept on the phone, and searched there

Date: 2027-01-01. Status: accepted.

## Context

Issue 21. The app shows every recipe with no signal, also one never opened. The server gives each recipe a stamp, and up to 50 copies at once ([server ADR 0689](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0689-a-stamp-for-each-recipe.md)). This is the first slice with a database, so what it settles holds for the lists after it.

## Decision

1. **Drift, one database file for each server and account**, in the app's private folder, named by a hash of the two. Signing out deletes the file. A file no listed account has is deleted when the app starts, since the app may have been stopped halfway through a sign-out.
2. **A copy is the JSON the server sent**, kept as it came once the generated types have read it. A field this app does not know is then there for a later one. Beside it are the stamp, and the lines a search reads.
3. **A copy is read again whole when the app's API level is not the one it was written at.** A type that needs a new field needs a server that gives it, so the level goes up in the same change.
4. **A sync compares stamps**: it deletes what is gone, and fetches what differs 25 at a time (the server gives 50, which is too much for a slow line in the time an answer has), in the server's order, each answer in one transaction with its lines. One that is cut off leaves what it wrote, and the next goes on from there. Cookbooks the server does not give are no failure: those kept stay, and the next sync asks again.
5. **What the app does not understand is left out, one recipe at a time.** An answer that is not understood is asked for again one recipe at a time, and one still not understood is left out: the sync completes, its stamp is not kept so the next asks again, and the page says how many could not be read. While no recipe of the household has ever been read, a full batch of which none is understood stops the sync, since the server then speaks another language. A copy is not whole with a kept recipe this app cannot read, or with none kept when there are some.
6. **Every kitchen of the phone is synced**, the open one first: when the app starts or comes to the front, at once from the list the phone has and again after the servers have answered, and when another kitchen is opened or one is newly to be synced, such as after signing in again, unless it was within the last minute, and when a person pulls the list down. A household the account is no longer in is deleted.
7. **The list photo of each recipe is kept in the database**, as the smallest WebP of at least 320 pixels. It goes in the transaction that deletes or changes its recipe. Photos are fetched after a sync and are no part of it, so nothing waits for them: one run at a time, the open kitchen's first, by name. A 401, 403, 429 or no signal ends a kitchen's photos until the next run. One photo can fail for ever, so a 408 or 5xx ends them at the third in a run. Another refusal skips the photo.
8. **A damaged database is deleted and made anew**, by the sync that meets the damage, which then fills it, or by "Try again" on the page that cannot read it, which has SQLite check the whole file after a sync. It holds copies, and the chosen order, which goes back to the usual one.
9. **Search, filters and order run on the phone, also with a signal.** Every word must be in the title, a tag, an ingredient, a note or a step, as part of a word, with English plurals joined. A screen then has one source, and finds the same in the shop as at home.

## Costs accepted

- The server reads a whole household for each sync.
- The first sync fetches every photo, also on a mobile network.
- The database is not encrypted by the app. The phone's own protection covers it, and it is in no backup.

## Not chosen

- **Asking the server to search when there is a signal.** It forgives typing mistakes and knows more word forms, but the same words would give two answers, and the list would wait.
- **SQLite's full-text index.** It matches the start of a word only, so "berry" would not find "strawberry". Reading the lines is fast enough for a household.
- **Photos as files.** Two stores to keep in step, and files left over after a stop.
- **Syncing only the open kitchen.** A switch with no signal would show an empty list.
