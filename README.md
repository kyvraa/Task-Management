# Dayline

Flutter task app using Firestore and BLoC. The dayline package lives at the repository root.
CRUD handlers and real-time observation exist; offline/device behavior needs
validation. Recurring tasks, reminder sources/snooze, Focus View and offline
conflict explanations are implemented; mobile notification delivery still needs
device validation. Messaging is not initialized at startup.

## Setup and run

Clone this repository and enter Dayline. Install Flutter and
your target host tools. CI selects Flutter 3.19.6 as an unverified baseline.
The manifest requires Dart >=3.4.0 <4.0.0. Retain the committed lockfile.

Run flutter pub get. Configure your own Firebase project with Firestore enabled.
Using the FlutterFire CLI, run flutterfire configure from the repository root for your targets.
Startup imports the ignored lib/firebase_options.dart and reads
DefaultFirebaseOptions.currentPlatform. Keep generated options, platform
configuration and credentials local; do not commit configuration values.
Configure Firestore rules for your intended environment.

Run flutter devices, then flutter run -d <device-id>. Android, iOS, Linux,
macOS, web and Windows host directories exist; builds and plugin support on
every target remain unverified. With appropriate host tools and Firebase setup,
run flutter build <platform> from the repository root.

## Analyze and test

From the repository root, run these commands in order:

    flutter pub get
    flutter analyze --fatal-infos --fatal-warnings
    flutter test

Isolated tests use fakes without live Firebase. Analysis of startup requires
the Firebase options import above. CI supplies a temporary throwing stub for
this import without configuration; it cannot run the application.

The template in agents/ci/flutter-quality.yml defines gates on pushes, pull requests and
manual dispatch. Warnings and infos fail analysis. Flutter Lints has no global
suppressions; strict language modes await an SDK-backed audit. Configure branch
protection separately to require the job. Emulator tests, platform builds and
device smoke checks remain separate verification work.

Flutter SDK is unavailable on the task VM. Dependency resolution, analysis,
tests and builds were not run here. No passing CI result is claimed.

## Package rename note (Dayline)

The Dart package is `dayline`, Android applicationId/namespace and iOS bundle
id are `com.kyvraa.dayline`, and the app label is Dayline. Before releasing a
build with the new identifiers, register the new package in Firebase and
replace `google-services.json` / `GoogleService-Info.plist` (FCM included),
and update Supabase Auth redirect URLs / deep link scheme (`dayline://`).
Existing installs under `com.kyvraa.taskmanagement` are a different app to the
stores and will not upgrade in place.
