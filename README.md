# Rent Receipts

An Android app for making numbered rent receipts. Fill in the tenant, property, rent period, amount and payment method; the receipt updates live. Saving stores it in a ledger on the phone and opens Android's share menu so you can email, text or save the PDF.

## Get the APK

1. Open the **Actions** tab on GitHub and pick the latest **Build Android APK** run.
2. Download **Rent-Receipts-APK** at the bottom of the run (a zip holding `app-debug.apk`).
3. On the phone, unzip it, open the APK, and allow installing from this source when Android asks.

Every push to `main` builds a new APK. You can also start a build from the Actions tab with **Run workflow**.

## Notes

- Receipts are stored only on the phone. Uninstalling the app or clearing its data deletes them.
- This is a debug-signed build, fine for personal use. Publishing to the Play Store needs a release signing key.

## Develop

```
npm install
npm run sync          # copy www/ into the Android project
npx cap open android  # open in Android Studio
```

The app itself is `www/index.html`.
