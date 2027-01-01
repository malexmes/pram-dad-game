# From membership to TestFlight to the App Store, all from a phone

No Mac is needed. Nothing goes to Apple until you press the button. The sending step cannot be tried until there is a membership, so allow for one or two goes the first time.

## Once, when Apple says you are a member

Use Safari on the iPhone. If a page looks cramped, tap the page menu, then **Request Desktop Website**.

1. **Name the app.** At https://developer.apple.com/account/resources/identifiers/add/bundleId choose **App IDs**, **App**. Description `Pram Dad`. Bundle ID, **Explicit**: `com.malexmes.pramdad`. **Continue**, **Register**.
2. **Make its page.** At https://appstoreconnect.apple.com choose **Apps**, **+**, **New App**. iOS, `Pram Dad`, English (U.K.), the bundle ID above, SKU `pramdad1`.
3. **Make a key.** In App Store Connect choose **Users and Access**, **Integrations**, **App Store Connect API**, **Team Keys**. Ask for access if it offers. Then **+**, name `GitHub`, access **Admin**. Download the file. Apple lets you download it once only.
4. **Give the key to GitHub, and to nobody else.** At https://github.com/malexmes/pram-dad-game/settings/secrets/actions press **New repository secret** four times:

| Name | What to paste |
|---|---|
| `APPLE_TEAM_ID` | Ten letters and numbers, at https://developer.apple.com/account under Membership details |
| `APPLE_ISSUER_ID` | The long number above the list of keys |
| `APPLE_KEY_ID` | The short code beside the key |
| `APPLE_KEY` | Everything inside the downloaded file, first and last lines included. If the Files app will not open it, change the end of its name from `.p8` to `.txt` |

Never paste the key into a chat, an email or a file in this project. If it is ever seen by somebody else, press **Revoke** beside it and make a new one.

## Each time you want a new version on your phone

1. Open https://github.com/malexmes/pram-dad-game/actions/workflows/testflight.yml , press **Run workflow**, type `yes`, press the green button.
2. When Apple has it ready, open the **TestFlight** app on your iPhone and install. The first time, add yourself in App Store Connect: **TestFlight**, **Internal Testing**, **+**.

## Sharing it with a few people

1. In App Store Connect choose **TestFlight**, **External Testing**, **+**. Name the group `Parents`, then add the version.
2. Apple looks at the first version before outsiders can have it. Later ones are usually quicker.
3. Under **Testers**, choose **Create Public Link** and send that link to your friends. They need an iPhone with iOS 17 or later and Apple's free TestFlight app.

## Playing it on a Mac

The same app opens on a Mac with an Apple M1 chip or newer. In App Store Connect open the tester group, then its settings, and switch on testing on Apple silicon Macs. Apple's help page is at https://developer.apple.com/help/app-store-connect/test-a-beta-version/test-iphone-and-ipad-apps-on-macs-with-apple-silicon/ . Arrow keys to push, Shift to hurry, Return to press the main button, Esc to pause. It does not run on Windows or on older Intel Macs.

## Submitting it

Only when you are happy, and only you can do it. Copy the words from [APP_STORE.md](APP_STORE.md), add the pictures from `docs/store`, choose the version you tested, then **Add for Review** and **Submit**.
