# Play it on your iPhone, free, in about an hour

You need a Mac, your iPhone, a cable and an Apple ID. No paid membership. Most of the hour is Xcode downloading.

## Once only: get the Mac ready

1. On the Mac, open the **App Store**. Search **Xcode**. Click **Get**. It is large, so leave it.
2. Open **Xcode**. Click **Agree**. If it asks which platforms to install, tick **iOS** and continue.
3. In the bar at the top of the screen, click **Xcode**, then **Settings**, then **Accounts**.
4. Click **+**, choose **Apple ID** and sign in with your normal Apple ID.

## Get the game

5. In a browser, open https://github.com/malexmes/pram-dad-game
6. Click the green **Code** button, then **Download ZIP**.
7. In **Downloads**, double-click the ZIP. A folder called **pram-dad-game-main** appears.
8. Open the folder and double-click **PramDad.xcodeproj**.

## Tell Xcode it is yours

9. On the left, click the top line, **PramDad**, with the blue icon.
10. In the middle, under **Targets**, click **PramDad**. Click the **Signing & Capabilities** tab.
11. Tick **Automatically manage signing**.
12. In **Team**, choose your name with **(Personal Team)**.
13. In **Bundle Identifier**, change the end so that it is only yours, for example `com.malexmes.pramdad.andrew`.

## Put it on the phone

14. Plug the iPhone into the Mac. On the phone, tap **Trust** and enter your passcode.
15. On the iPhone: **Settings**, **Privacy & Security**, scroll down to **Developer Mode**, turn it on. The phone restarts. Tap **Turn On** when it asks.
    If you cannot see Developer Mode, do step 16 and 17 first. It appears after the first try.
16. In Xcode, at the top middle, click the device name and choose your iPhone.
17. Press the **▶** button, top left. The first time takes a few minutes.
18. If the phone says **Untrusted Developer**: **Settings**, **General**, **VPN & Device Management**, tap your Apple ID, tap **Trust**. Then open **Pram Dad**.

## Good to know

| What you see | What it means |
|---|---|
| The app stops opening after 7 days | That is Apple's limit for free accounts. Plug in and press ▶ again. Your progress stays |
| "Failed to register bundle identifier" | Somebody has that name. Change the end in step 13 |
| "No account for team" | Repeat steps 3 and 4 |
| "iPhone is not available" or "preparing" | Unlock the phone and wait. The first time can take some minutes |

## No iPhone to hand

Do steps 1 to 8. At the top middle choose **iPhone 16**, or any iPhone in the list. Press **▶**. The game opens in a window. Drag with the mouse to walk.
