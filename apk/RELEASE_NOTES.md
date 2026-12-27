# Sleep Pilot v1.0.0 — Android Release

## Download & Install

- **APK File:** `apk/sleep-pilot-1.0.0.apk`
- **Package ID:** `com.sleeppilot.app.sleep_pilot`
- **Version:** `1.0.0+1`
- **Minimum Android:** Android 7.0+ (per Flutter default `minSdk`)

### Install via ADB (USB debugging)
```powershell
adb install -r apk\sleep-pilot-1.0.0.apk
```

### Install directly on an Android phone
1. Download `sleep-pilot-1.0.0.apk` on your phone.
2. Open the file and allow **Install unknown apps** if prompted.
3. Tap **Install**, then launch **Sleep Pilot**.

## Publish to GitHub Releases

Since the `gh` CLI is not installed on this machine, you can publish via the GitHub web UI:

1. Push your repository commits to GitHub (or create a tag `v1.0.0`).
2. Open your repository on GitHub → **Releases** → **Draft a new release**.
3. Set Tag version to `v1.0.0` and Release title to `Sleep Pilot v1.0.0`.
4. Upload `apk/sleep-pilot-1.0.0.apk` under **Attach binaries**.
5. Click **Publish release**.
6. Share the direct download URL:
   `https://github.com/<owner>/<repo>/releases/download/v1.0.0/sleep-pilot-1.0.0.apk`

## Included Features

- Senior-friendly blue, purple, and white Material 3 theme with high-contrast mode
- Animated splash screen with custom crescent moon logo and twinkling stars
- Welcome page, user registration, secure SHA-256 login, and forgot-password reset
- User profile viewer/editor with profile photo (gallery/camera) and sleep goals
- Home dashboard with last night's sleep summary, weekly progress, and quick actions
- Sleep tracking with automatic overnight duration calculation and quality rating
- Sleep disturbances logging (night wakings, noise, pain, bathroom, temperature, stress, other)
- Daily habit tracker (coffee intake & late caffeine, exercise, daytime naps, mobile usage)
- Sleep history with edit and delete support
- 7-day weekly report charts (`fl_chart`) for duration and quality trends
- Rule-based sleep insights engine and daily sleep tips with bedtime checklist
- Bedtime, wake-up, and daily tip local notifications
- Accessibility settings: large/extra-large text scaling, high contrast, and voice read-aloud (`flutter_tts`)
- Permanent on-device SQLite persistence (`sqflite`)
