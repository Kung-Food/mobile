---
name: app-slice
description: Deliver one slice of the Kung Food mobile app (Kung-Food/mobile) from issue to open pull request, or clean up after one merges. Use when choosing, starting or continuing work on the app. A slice marked Server in the plan is built in Kung-Food/kung-food with that repository's own slice skill.
---

# App slice

One slice is one issue, one branch and one pull request. What the next session needs goes in the repository, the issue or the pull request.

## 1. Pick

Skip this when the user named the work. Otherwise read [the plan](../../../doc/plan.md): "What is built", then "Order". Recommend the next slice and ask. Say what in it needs the user: a real phone, a store account, a decision.

A slice that needs a server change waits for that change to be merged and released.

## 2. Issue

Read the epic, the plan's part for it, [the architecture](../../../doc/architecture.md) and the decisions it builds on, here and in the server repository. Settle the design: the rules, the numbers, the words on screen, what is left out, what happens with no signal and when the kitchen is switched halfway. Open an issue labelled `slice` and `mobile` with What, Given/When/Then scenarios and Not in this slice. Add it to project 1 of the Kung-Food organization, In Progress.

A new rule or a change to one is a decision in [doc/decisions](../../../doc/decisions/README.md), in the same pull request. `Kung-Food/kung-food` gets an issue and a pull request only when the server or web app changes.

## 3. Build

Branch `<issue>-<slug>` from the current `origin/main`, in a worktree.

Give the code and tests to a cheaper sub-agent and keep the design and the judging. Its brief holds the issue, `doc/architecture.md`, `README.md` (Rules), the design with its exact words, one test for each behaviour seen failing first, and an honest report of which were not.

New UI: read the web app's version and the phone drawing first, and take screenshots on an iPhone and an Android phone, light and dark, and once with the largest text. They go in `doc/screenshots/<issue>-<slug>/`.

Flutter and its packages change faster than a model's memory. Look up an API in the installed package (`~/.pub-cache/hosted/pub.dev/<package>`) before using it.

## 4. Adversarial review

Give the diff (`git add -N .`, then `git diff $(git merge-base origin/main HEAD)`) to a fresh sub-agent on the main model that neither built nor designed it. Leave out the builder's report. Its job is to refute each scenario, then to attack:

- the rules of `doc/architecture.md` with no **T** or **L**: nothing else checks them
- a kitchen switched, a sign-out or a lost signal in the middle of every `await`
- a change sent twice, sent out of order, refused, or read over by an older answer
- the app stopped by the phone halfway through a write
- quantities rounded or changed; AI output kept without a person accepting it
- tests that still pass with the behaviour broken
- documents or screen text that say more than was built

Each finding needs `file:line`, the state, the wrong result and how bad it is. Check each against the code. A confirmed bug gets a failing test, then the fix, and a changed behaviour gets another fresh review.

## 5. Pull request

Merge `origin/main` in and push. Open the pull request without asking: `Closes #<issue>`, What it does, Screenshots, Worth a look, Tests, Not checked. Say which tests were never seen failing and that no real phone was tried, when that is so. CI runs `checks.sh`; merging is the user's.

## After the merge

Confirm it is merged at your last commit. Remove the slice's branch and worktree. The issue is closed and Done on the project, "What is built" in the plan is right, and the epic has a comment on what is still open.

## Limits

- The repository is public: no real recipes, photos, addresses, keys, signing team or machine paths.
- A real model call costs money and needs the user's yes each time.
