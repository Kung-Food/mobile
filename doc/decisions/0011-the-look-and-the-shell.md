# 0011: The look and the shell: our own controls, a navigator for each tab

Date: 2026-12-30. Status: accepted.

## Context

Issue 11. The app has Kung Food's look with each phone's own behaviour. Flutter offers two sets of controls, Material's and Apple's, several packages for routes, and no way to read the web app's `theme.css`.

## Decision

1. **We draw the tab bar, buttons, rows, sheet and toast ourselves**, once for both phones, in `lib/ui`. What the phone does stays the phone's: how a page slides in, the swipe back, Android's back, text size, light and dark, the screen reader. Date pickers and menus will be the phone's own.
2. **Colours and covers are generated** from copies of the server's files, taken from one named release. The check downloads that release and compares, then generates again and compares. So it needs a connection.
3. **The fonts are in the app**, as the web app has them: only the Latin letters. Another letter is drawn in the phone's font.
4. **The tabs have the web app's order**: Tonight, Recipes, Plan, Pantry, Shopping. A person who uses both finds each in the same place.
5. **Each tab has a plain `Navigator`, and there is no package for routes.** Screens get their kitchen and callbacks in the constructor, so a route written as text would only have to be read back into them. A widget or Siri will name a tab and a thing to open, which `lib/app` can do.
6. **Toasts are drawn over the navigator**, not by the page's scaffold, so one can be read over a sheet.

## Costs accepted

1. Our controls do not follow a new iOS or Android look by themselves.
2. A colour changed in the web app comes to the phone only when the release is moved.
3. A toast can cover the foot of a sheet until it fades or is swiped away.

## Not chosen

1. **Apple's controls on iPhone and Material's on Android.** Two looks to build and check for every screen, and neither is Kung Food's.
2. **`go_router`.** Made for addresses, which this app does not have.
3. **Reading `theme.css` when the app runs.** A mistake in it would show on a phone instead of in a check.
