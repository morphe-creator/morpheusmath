# Social connection verification

## Re-run local server checks

From the repository root:

    npx --yes firebase-tools@13.35.1 emulators:exec --project demo-social-connections --config firebase.social-verification.json --only auth,firestore "node tool/social_verification/verify.cjs"

Requires Node.js, Java 17, and the first-run emulator download.
Uses only localhost Auth and Firestore emulators and the repository's firestore.rules.
The demo project does not connect to production services.
The script creates disposable local accounts, exits on failures, and writes report.json after all checks pass.

The 20 checks cover all three relationship types:
- Invite-code/email index lookup without exposing private profiles before acceptance.
- Request creation and recipient/sender queries.
- Sender acceptance denial and outsider read denial.
- Atomic acceptance, both relationship lists, and profile read permissions afterward.
- Teacher/student assignment permissions in both directions.
- Denied relationship write rolling back request status.
- Recipient rejection.

These are real emulator rules/transaction checks via REST, not device UI tests or tests of deployed production rules.

## App logic tests

    flutter test test/social_connection_test.dart

Ten tests exercise the Dart repository using fake Firestore/Auth. The server suite above complements the fake tests.

## Physical device check (2026-09-17)

- Built build/app/outputs/flutter-apk/app-debug.apk successfully.
- Updated the connected SM-S918N using adb install -r, retaining app data.
- Debug certificate SHA-1 matches an Android OAuth client in google-services.json.
- App launched and navigated from intro to main to Friends to Inbox.
- Existing signed-in account's Inbox displayed the new request section with zero incoming requests.
- Initial single-device check was followed by the completed two-account verification below.

Device UI dumps and screenshots are local inspection artifacts; do not commit them.


## Physical two-account verification completed (2026-09-17)

Devices: SM-S918N and SM-F766N, both updated with the latest debug APK using install -r.
Production accounts: CH687L (sender) and WCL3WW (recipient), supplied/confirmed by the user.

Observed on the actual app UI:
1. Sender entered WCL3WW with Friend selected and received the sent confirmation.
2. Recipient's already-open Inbox changed automatically to Inbox (1) and showed the sender's friend request without refresh.
3. Recipient tapped Accept and received the success confirmation.
4. Pending request disappeared and Inbox count returned to zero.
5. Sender's open Friends list updated automatically to show the recipient as Friend.
6. Recipient's Friends list showed the sender as Friend.
7. Sender app was force-stopped and relaunched. Login and the accepted friendship remained.

Result: production friend request, real-time delivery, acceptance, bilateral list updates, and persistence PASSED.
The newly created friend connection was retained.
Teacher/student variants remain covered by the 20 local Firebase server checks, not by physical-device acceptance tests.


