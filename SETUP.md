# Scannly — Setup Guide

## Step 1: Install Flutter

1. Go to https://flutter.dev/docs/get-started/install
2. Download Flutter for your OS, extract to a folder like `C:\flutter`
3. Add `C:\flutter\bin` to your PATH
4. Run `flutter doctor` — fix any issues it reports
5. Install Android Studio (for Android emulator) or Xcode (for iOS simulator)

## Step 2: Create the Flutter Project

```bash
# In a parent folder (NOT inside scannly/)
flutter create scannly --org com.yourcompany --platforms android,ios
cd scannly
```

Then **copy all the files from this repo into the new Flutter project folder**, overwriting what Flutter generated.

## Step 3: VS Code Extensions

Install these extensions in VS Code:
- **Flutter** (dart-code.flutter) — Flutter language support
- **Dart** (dart-code.dart-code) — Dart language support
- **Pubspec Assist** — Easy package management
- **Better Comments** — Colorized comments
- **GitLens** — Git history

## Step 4: Set Up Supabase

1. Go to https://supabase.com and create a new project
2. Copy your **Project URL** and **anon key** from Settings > API
3. Update your `.env` file:
   ```
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your-anon-key
   ```
4. Go to **SQL Editor** in Supabase Dashboard
5. Run the SQL from `supabase/migrations/001_initial_schema.sql`
6. Go to **Storage** and create a bucket called `scans` (set to Public)

## Step 5: Set Up Google Vision API

1. Go to https://console.cloud.google.com
2. Create a new project or select existing
3. Enable the **Cloud Vision API**
4. Create an API Key under Credentials
5. Copy the key — you'll add it to Supabase Edge Functions

## Step 6: Set Up OpenAI

1. Go to https://platform.openai.com
2. Create an API key
3. Copy it — you'll add it to Supabase Edge Functions

## Step 7: Deploy Supabase Edge Functions

Install Supabase CLI:
```bash
npm install -g supabase
```

Link your project:
```bash
supabase login
supabase link --project-ref your-project-ref
```

Set the secrets (API keys live here, never in client):
```bash
supabase secrets set GOOGLE_VISION_API_KEY=your-google-vision-key
supabase secrets set OPENAI_API_KEY=your-openai-key
supabase secrets set STRIPE_SECRET_KEY=sk_test_your-stripe-secret
supabase secrets set STRIPE_WEBHOOK_SECRET=whsec_your-webhook-secret
```

Deploy the functions:
```bash
supabase functions deploy ocr-scan
supabase functions deploy ai-summary
supabase functions deploy stripe-webhook
```

## Step 8: Set Up Stripe

1. Go to https://stripe.com and create an account
2. Get your **publishable key** (starts with `pk_test_`)
3. Add to `.env`: `STRIPE_PUBLISHABLE_KEY=pk_test_...`
4. Create products and pricing plans in the Stripe Dashboard
5. Copy the price IDs into `subscription_screen.dart`
6. Set up webhook endpoint: `https://your-project.supabase.co/functions/v1/stripe-webhook`

## Step 9: Configure Android

Open `android/app/src/main/AndroidManifest.xml` and add inside `<manifest>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

Set minimum SDK in `android/app/build.gradle`:
```gradle
minSdkVersion 21
```

## Step 10: Configure iOS

Open `ios/Runner/Info.plist` and add:
```xml
<key>NSCameraUsageDescription</key>
<string>Scannly needs camera access to scan documents</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Scannly needs photo library access to select images</string>
```

## Step 11: Install Dependencies & Run

```bash
# Install all packages
flutter pub get

# Run on connected device or emulator
flutter run

# Build release APK
flutter build apk --release

# Build release iOS
flutter build ios --release
```

## Environment Variables Reference

| Variable | Where | Purpose |
|----------|-------|---------|
| `SUPABASE_URL` | `.env` (client) | Your Supabase project URL |
| `SUPABASE_ANON_KEY` | `.env` (client) | Supabase anonymous key (safe to expose) |
| `STRIPE_PUBLISHABLE_KEY` | `.env` (client) | Stripe publishable key (safe to expose) |
| `GOOGLE_VISION_API_KEY` | Supabase secrets | Google Vision API key (NEVER in client) |
| `OPENAI_API_KEY` | Supabase secrets | OpenAI API key (NEVER in client) |
| `STRIPE_SECRET_KEY` | Supabase secrets | Stripe secret key (NEVER in client) |
| `STRIPE_WEBHOOK_SECRET` | Supabase secrets | Stripe webhook signing secret |

## Project Structure Overview

```
lib/
├── main.dart               ← App entry point
├── app.dart                ← MaterialApp with router + theme
├── core/
│   ├── constants/          ← App-wide constants
│   ├── theme/              ← Light + dark themes
│   ├── router/             ← GoRouter navigation
│   ├── utils/              ← Helpers (logger, validators, etc.)
│   └── exceptions/         ← Typed error classes
├── data/
│   ├── models/             ← JSON serializable data classes
│   ├── repositories/       ← Database access layer
│   └── services/           ← API services (Supabase, Dio, etc.)
├── domain/
│   ├── entities/           ← Pure Dart domain objects
│   └── usecases/           ← Business logic (one action per file)
├── presentation/
│   └── providers/          ← Riverpod state providers
├── features/
│   ├── auth/               ← Login, Register, Forgot Password
│   ├── scan/               ← Camera/gallery → OCR → AI summary
│   ├── tasks/              ← Task list + task detail
│   ├── history/            ← Scan history list + detail
│   ├── profile/            ← Profile, subscription, settings
│   └── home/               ← Bottom navigation shell
└── shared/
    ├── widgets/            ← Reusable UI components
    └── extensions/         ← Dart extension methods
```
