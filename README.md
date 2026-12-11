# OneAid - Blood Donor & Emergency Assistance Platform

OneAid is a Flutter app that connects people who urgently need blood with
people who can donate. It is **not** a blood bank. It is a digital bridge that
is faster and better organised than social media posts or messaging groups.

Built for the Android App Development course by
**Athar Muhthasim Mahdi (241-134-025)**.

## Features

- Splash, onboarding and landing screens with animations
- English and Bangla (switch anywhere, remembered between launches)
- Sign up and log in with local accounts (salted and hashed passwords)
- Full profile: photo, personal details, location, emergency contact, privacy
- Donor search by name or area, blood group and availability
- Create and track blood requests (patient, hospital, units, urgency)
- Donation eligibility ring based on the last donation date
- Masked phone numbers, verified badges and a Report button
- Admin panel: dashboard, manage donors and requests, review reports

## Tech

Flutter, Provider (state management), shared_preferences (local storage),
image_picker, google_fonts, crypto.

## Project structure

```
lib/
  core/      theme and routes
  data/      shared in-memory store and sample data
  l10n/      English and Bangla text
  models/    Donor, BloodRequest, Report
  screens/   all app screens
  state/     auth, profile and settings (Provider)
  widgets/   reusable components (cards, buttons, dialogs, illustrations)
test/        unit tests
```

## Run it

```
flutter pub get
flutter run -d chrome      # or pick an Android device
flutter test
```

Demo admin login: `admin@oneaid.com` / `admin123` (demo only).
Normal users: create an account on the sign-up screen
(phone numbers use the Bangladeshi format, e.g. 01712345678).

## Current limitations

- Accounts, profiles and donors are stored on the device only. A real backend
  (Firebase or Supabase) with phone OTP is the next step.
- "Request contact" and "Verify" are interface previews until the backend exists.
- The 120-day donation gap is a placeholder: confirm with local health guidance.
- OneAid gives general information only, not medical advice.

## Roadmap

1. Backend with real sign-in, saved data and photo storage
2. Phone OTP and email verification
3. Google Play release (package name, icon, privacy policy)
