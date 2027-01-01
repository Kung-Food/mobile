# 0016: The app signs in on the server's own page, through a sheet of our own code

Date: 2026-12-31. Status: accepted.

## Context

Issue 16. A household's server is its own OAuth server. The app is a public client it knows by a fixed id, signs in with the code flow and PKCE, and takes the answer back on the scheme `dev.kungfood.app`. A home server may have a certificate from the person's own authority, and some phones have no Google services. A phone stays signed in for a year of use, so a token must not be lost, leaked or ended by anything but the server saying so.

## Decision

1. **The sheet is our own Swift and Kotlin**, behind `SignInSheet`: `ASWebAuthenticationSession`, not ephemeral, on iPhone; a Custom Tab on Android. Android may stop the app while the page is open, so the attempt (state, verifier, server, time) is kept in the secure store before the page opens, and an answer nobody waits for is kept until Dart asks. An attempt is used once and is dropped after a day.
2. **Packages**: `flutter_secure_storage` for the Keychain and Keystore; `cupertino_http` and `cronet_http` for the phone's own network libraries, so that the phone's certificates and network settings count; `crypto` for the PKCE challenge; `path_provider` for the app's folder; `device_info_plus` for the phone's model; `objective_c` to read the code of an iPhone's network error; `androidx.browser` for the Custom Tab. All are BSD, MIT or Apache 2.0.
3. **Cronet is inside the app** (`cronet-embedded`), not Google's Play services. `android/build.gradle.kts` sets `cronetHttpNoPlay`, so a plain `flutter run` or `build` has it, and the build fails if the Play one is resolved.
4. **Tokens are in the secure store, the list of kitchens in a file without them.** Neither goes into a backup. A missing file means a new install, and empties the secure store, which an iPhone keeps when an app is deleted. A file that cannot be read as ours is put aside as `kitchens.damaged.json`, and the app starts with no kitchens.
5. **An account's tokens have two slots.** On an iPhone the plugin overwrites by deleting and then adding, so a failed or interrupted overwrite would lose both pairs. A pair carries a growing number and is written whole into the other slot before the old one is deleted; the newest readable pair counts.
6. **A key is lost only when Android says it cannot read with it**: `BadPaddingException`, `AEADBadTagException`, `KeyPermanentlyInvalidatedException`, or `Failed to unwrap key` with the Keystore code -1000, which is what a damaged key gives on the emulator. Its other Keystore errors may pass, and delete nothing. `Failed to unwrap key` alone is said for all of them.
7. **A sign-in stopped after its code was exchanged is finished later.** Its pair waits in the secure store with the server's origin until the account is listed or the sign-in is revoked. While it waits, only a `401` or `403` for it ends it; with any other answer, or none, it is kept for the next start. The server ends a whole sign-in on a revoke, so the waiting pair is deleted before any revoke, signing out drops it, and a sign-in taken up later revokes no sign-in that was there before.
8. **One session renews a sign-in.** Renewals and sign-out of one account run one at a time. A new refresh token is stored before its access token is used. Only `400` with `invalid_grant` ends a sign-in. Signing out revokes the newest refresh token, and nothing that was still running writes after it.
9. **A token goes only to the origin it came from.** No redirect is followed.

## Costs accepted

1. About 200 lines of Swift and Kotlin are ours, and no test runs them: a change is tried on both phones.
2. Embedded Cronet is several MB for each processor type, and gets security fixes only with a new version of the app.
3. On Android a secure store whose key is gone is told apart by the names of Java exceptions in the plugin's error. A new version of the plugin has to be tried for it.
4. A server that answers a rule the app does not know with `invalid_grant` signs the phone out.
5. A damaged file loses the list: the person signs in again, and the old sign-ins stay on their account page.
6. An Android phone whose Keystore fails for good in another way cannot sign in until the app's data is cleared. One that gives -1000 for an error that passes is signed out.
7. A sign-in taken up later can leave the one before it on the person's account page.

## Not chosen

1. **flutter_appauth.** It brings AppAuth and its own way of asking for tokens. The token calls here are two, and must go through our client and our rules of renewal.
2. **flutter_web_auth_2.** It does the sheet. What the app needs beyond that, an answer kept after Android stopped it, would be worked around from outside.
3. **Play services Cronet.** Not on a phone without Google's services.
4. **Dart's own network code.** It has its own list of certificates, and does not use the phone's.
