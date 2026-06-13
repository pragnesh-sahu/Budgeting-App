# Build the APK with Google Antigravity

Antigravity is a desktop agentic IDE: you open this project in it and tell an
agent (in plain English) to build the APK. The agent has a real terminal, so it
runs the Flutter build for you on your own computer.

## Steps

1. Download and install Antigravity from the official site: https://antigravity.google
   Install it like any normal desktop app, then sign in with a Google account
   when it asks.

2. Unzip this project somewhere on your computer.

3. In Antigravity, open the `budget_app` folder as your workspace/project.

4. Give the agent this instruction:

   > This is a Flutter project. If Flutter or the Android SDK aren't installed,
   > install them. Then from the project root run `flutter create .`,
   > `flutter pub get`, and `flutter build apk --release`. Fix any build or
   > analyzer errors you encounter, then tell me the full path to the generated
   > APK.

5. When it finishes, the APK is at:
   `budget_app/build/app/outputs/flutter-apk/app-release.apk`

6. Move that file to your phone (USB, Google Drive, or email), tap it, allow
   "install from unknown sources" when prompted, and install.

## Notes

- Antigravity still needs Flutter + the Android SDK to compile. The agent can
  install them, but that is a sizable one-time download.
- This code has not been compile-tested, so a first build may surface errors.
  The agent can usually fix them itself; otherwise paste the error back to whoever
  is helping you.
- If you would rather not install anything locally at all, see
  `.github/workflows/build.yml` and BUILD_WITH_GITHUB.md for a cloud build.
