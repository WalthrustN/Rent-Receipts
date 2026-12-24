# Rent Receipts

Rent receipt generator for landlords: numbered receipts with live preview, PDF sharing and a ledger, for Android and iOS.

An app for making numbered rent receipts. Fill in the tenant, property, rent period, amount and payment method; the receipt updates live. Saving stores it in a ledger on the phone and opens Android's share menu so you can email, text or save the PDF.

## Get the APK

1. Open the **Actions** tab on GitHub and pick the latest **Build Android APK** run.
2. Download **Rent-Receipts-APK** at the bottom of the run (a zip holding `app-debug.apk`).
3. On the phone, unzip it, open the APK, and allow installing from this source when Android asks.

Every push to `main` rebuilds the APK. You can also start a build from the Actions tab: **Build Android APK** → **Run workflow**.

## Shared ledger

Settings has a switch for where receipts are stored. **This device** keeps the ledger in a local database on that browser or phone. That local database is IndexedDB. It stays on the device. **Shared Supabase ledger** lets this computer, an Android phone, and an iPhone share one ledger and one series of receipt numbers. Sign in with the same account on each device: email and password, Google, or a phone code.

Small settings, such as the theme and the storage switch, stay in the browser settings store. The receipts themselves live in the local database. If the shared ledger is on, that local database also keeps a copy so the list can open offline.

Export backup in Settings writes a JSON file of the current ledger. Import backup puts those receipts back.

1. Create a project at [supabase.com/dashboard](https://supabase.com/dashboard).
2. Open **SQL Editor**, paste `supabase/migrations/20261214133000_ledger.sql`, and run it.
3. Open **Authentication → Sign In / Providers**. Turn **Email** on, and turn **Confirm email** off, so a new account can sign in immediately. Google and phone sign-in stay off until you turn those providers on. Google needs a client ID and secret from Google Cloud. Phone codes need an SMS provider such as Twilio. Under **Authentication → URL Configuration**, add the page address, for example `http://localhost:58689`, to the redirect list so Google can return to the app.
4. Open **Project Settings → API**. Copy the project URL and the anon or publishable key. Keep the service_role key in the dashboard.
5. The page uses `www/config.js` as its default project. The Android build writes that file from the GitHub secrets. On this computer, open the gear, paste the project URL and publishable key, and save. Leave both empty later to return to the file default. Choose **Shared Supabase ledger** if you want those devices to share one list. The badge says Connected when the project answers, or On this device when the ledger stays local. Sign in to the shared ledger from the same gear. Templates in Settings fill the details that usually stay the same. Encryption is optional and is turned on from that same gear. Export backup writes a JSON file you can keep.
6. On GitHub, open **Settings → Secrets and variables → Actions** and create `SUPABASE_URL` and `SUPABASE_ANON_KEY` with the same two values.
7. Push to `main`, or run **Build Android APK** from the Actions tab. Download the new APK from that run and install it again.

Until those values are in place, the app still runs and keeps receipts on that one device only. You can also choose **This device** in Settings after Supabase is connected, if you want that phone or browser to keep its own ledger.

## iPhone (iOS)

The `ios/` folder holds the same app for iPhone. GitHub checks that it builds on every push (**Build iOS** in Actions), but Apple only lets signed apps onto a real iPhone. Two ways:

- **TestFlight (no Mac needed):** needs an Apple Developer account (paid yearly). Signing keys go into GitHub secrets and the workflow uploads builds to TestFlight; install from the TestFlight app.
- **Mac with Xcode:** `npm install && npm run sync:ios && npx cap open ios`, pick your iPhone and press Run. With a free Apple ID the app expires after 7 days and has to be re-run.

## Notes

- With the shared ledger on, receipts live in Supabase. Each device also keeps a copy in its local database so the list can show while it reloads. Uninstalling the app removes that copy; the shared ledger stays until you delete the receipts.
- With **This device** selected, or without Supabase, receipts are stored only in that device's local database. Uninstalling the app or clearing its data deletes them. Export a backup if you want a JSON file you can keep.
- Settings is split into sections you can open or skip: Appearance, Where receipts are stored, Templates, Encryption, Shared ledger, and Backup.
- Switching from the shared ledger to this device copies the open ledger onto that device. Switching back uses the shared ledger again. Receipts saved only on the device stay there unless you import a backup or the shared ledger is still empty.
- This is a debug-signed build, fine for personal use. Publishing to the Play Store needs a release signing key.

## Develop

```
npm install
npm run sync          # copy www/ into the Android project
npx cap open android  # open in Android Studio
```

Copy `www/config.example.js` to `www/config.js` before trying the shared ledger on this computer. The APK build writes that file from the GitHub secrets.

The app itself is `www/index.html`.
