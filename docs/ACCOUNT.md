# The optional sign-in is written, and switched off

It needs an Apple Developer membership, so it stays off until there is one. While it is off, no part of it is offered to a player and nothing is collected.

| Question | Answer |
|---|---|
| Must people sign in? | No. The game is the same without it |
| Which sign-in? | Sign in with Apple only. We ask Apple for no name and no email address |
| What is kept? | An age group, man, woman, another way or rather not say, and for each day: tries, finishes, best score, minutes, sudden stops and whether they laughed |
| What is not kept? | Name, email address, date of birth, location, adverts or tracking numbers |
| Under 18? | They can play everything. They cannot sign in, and nothing is kept |
| Where? | One record for each person in the owner's CloudKit container, run by Apple |
| Leaving? | Settings, My account, Delete my account. The record goes first, then the copy on the phone |

## Before it is switched on

1. Membership active. Turn on Sign in with Apple and iCloud (CloudKit) for the app.
2. In CloudKit, make the record type `Player` with the text fields `age`, `gender` and `plays`. Only the creator may read or write it. Take away the "world can read" permission that Apple adds by itself.
3. Add `ACCOUNT` to the build's compilation conditions, and the two entitlements.
4. Change `PrivacyInfo.xcprivacy`, [PRIVACY.md](PRIVACY.md) and the App Store privacy answers to match the table above. `tools/check.py` fails if the switch is on and the privacy file still says nothing is collected.
5. Check with the ICO whether the data protection fee is due.
6. Decide how long records are kept once somebody stops playing, and who clears them.
7. Test joining, deleting and playing with no signal on a real iPhone.
