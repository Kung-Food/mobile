# The Kitchen engine is ported to Dart from the C#

Date: 2027-01-01. Status: accepted.

## Context

Scaling and units have to work with no signal. The C# engine in the server's repository is the authority, and its web app has a TypeScript port. The permission for app stores covers the C# engine and the golden tables, not the TypeScript ([server ADR 0668](https://github.com/Kung-Food/kung-food/blob/main/doc/decisions/0668-app-store-permission-for-shared-files.md)).

## Decision

- `lib/kitchen` is ported from the C# engine, not from the TypeScript.
- It has only what a phone needs with no signal. What the server works out stays there.
- The whole folder of golden tables is copied from the pinned release, and every table is run or named as the server's only.

## Costs accepted

- A third engine to keep in step. A change to a rule is made in C#, TypeScript and Dart.
- The tables do not hold every corner. One they leave open can differ until it is found.
- Dart and .NET do not know the same letters. A food written only in rare ones, such as `𠮷`, is read by the app and not by the server. Following .NET there would tie the app to a version of it.

## Not chosen

- **The server works it out.** It needs a connection.
- **The TypeScript in a JavaScript engine in the app.** No permission to take it through an app store, and an engine to ship.
- **The C# compiled for the phone.** A .NET build for each phone and a bridge to Dart, for about thirty small classes.
