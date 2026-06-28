# iOS setup

Dozunda targets iOS 14 or newer and uses the modern `UIScene` lifecycle required by current Flutter/iOS toolchains.

## Included integration

- `FlutterImplicitEngineDelegate` plugin registration
- `FlutterSceneDelegate` scene lifecycle configuration
- Local notification foreground delegate
- Time Sensitive Notifications entitlement for medication reminders
- Face ID usage description
- iPhone and iPad orientation support
- Privacy manifest for local preferences access

## Run on iOS

```bash
flutter clean
flutter pub get
flutter run -d ios
```

For a physical device, open `ios/Runner.xcworkspace` in Xcode and select your Apple Developer Team under **Signing & Capabilities**. Confirm that the **Time Sensitive Notifications** capability is present for the Runner target. Automatic signing should create a matching provisioning profile.

## Release build

```bash
flutter build ipa --release
```

The bundle identifier is `com.dveritabani.dozunda`. Change it in Xcode before App Store submission when a different identifier is required.
