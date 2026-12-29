# When you have the Apple membership: TestFlight, then the App Store

Nothing is sent to Apple until you do it. The membership costs £79 a year.

1. Join at https://developer.apple.com/programs/enroll/ with your Apple ID. Approval can take a day or two.
2. Open https://appstoreconnect.apple.com. Click **Apps**, **+**, **New App**. Platform **iOS**, name **Pram Dad**, language **English (U.K.)**, bundle ID `com.malexmes.pramdad`, SKU `pramdad1`.
   If the bundle ID is not in the list, open the project in Xcode first, choose your paid team in **Signing & Capabilities**, and come back.
3. In Xcode choose **Any iOS Device** at the top. In the menu: **Product**, **Archive**.
4. When the Organizer opens, click **Distribute App**, **App Store Connect**, **Upload**.
5. Wait for the email that says processing has finished. In App Store Connect open **TestFlight**, add yourself as an internal tester, and install the **TestFlight** app on your phone.
6. Play all six days on the phone. Fill in the empty rows of [AUDIT.md](AUDIT.md): these are the ones only a real phone can prove.
7. Copy the words from [APP_STORE.md](APP_STORE.md) into the listing. Add the pictures from `docs/store`.
8. Press **Submit for Review** only when you are happy. Nobody else can press it for you.
