# My Car (Android app)

Car care app for car owners in Pakistan. It tracks service items (oil, brakes, tyres, battery and more),
shows tyre pressure and oil grade for your model, keeps a fuel log with your real fuel average,
compares cars, and has an emergency card. It works offline.

The app itself is `www/index.html`. GitHub turns it into an Android APK automatically.

## Step 1: Upload to GitHub (on your Mac)

Open **Terminal** and run:

```bash
cd /Users/zeshanhaider
unzip my-car.zip        # skip if the Mac already unzipped it
cd my-car
bash push-to-github.sh
```

The script:
1. Installs the GitHub tool `gh` if needed (may ask for your Mac password).
2. Logs you in to GitHub in your browser (copy the code it shows and paste it in the browser).
3. Creates a private repo `my-car` and uploads the project.

## Step 2: Get the APK

- GitHub builds the APK in about 5 minutes: `https://github.com/YOUR-NAME/my-car/actions`
- When the build has a green tick, open **Releases**: `https://github.com/YOUR-NAME/my-car/releases`
- Download `MyCar.apk`.

## Step 3: Install on your Android phone

1. Open the Releases page on your phone (log in to GitHub, since the repo is private), or send the APK to your phone by WhatsApp/USB/Google Drive.
2. Tap the APK. Android asks to allow "Install unknown apps" for that app (Chrome, Files, etc.). Allow it.
3. Tap **Install**. You may see a Play Protect warning because the app is not from the Play Store. Choose **Install anyway**.

## Updating the app later

Change `www/index.html`, then in Terminal:

```bash
cd /Users/zeshanhaider/my-car
git add -A && git commit -m "Update" && git push
```

A new APK appears on the Releases page. Install it over the old one: your saved data stays, because the app ID stays the same.

## Notes

- This is a **debug** APK: fine for your own phone, not for the Play Store.
- This is a new app (`pk.zeshan.mycar`). It does not replace "My Swift Guide". Both can be on the phone.
- Your data is saved inside the app on your phone. Use **More → Settings & backup → Copy backup** now and then.
- Car figures come from PakWheels, maker manuals and other sources listed on each car page. Always check your door sticker and owner's manual first.
