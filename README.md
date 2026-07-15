# camera_flutter

A full-featured Flutter camera application: photo & video capture, real-time
color filters, flash/zoom/focus controls, self-timer, rule-of-thirds grid,
image editing (crop/rotate/flip + brightness/contrast/saturation) and device
gallery integration — built with **Clean Architecture** and **BLoC**.

> Camera features power social apps, e-commerce product photography, document
> scanning and identity verification. This project demonstrates native device
> API mastery (camera pipeline, permissions, gallery, image processing).

---

## Screenshots

| Camera | Filters | Editor | Gallery |
| :----: | :-----: | :----: | :-----: |
| _placeholder_ | _placeholder_ | _placeholder_ | _placeholder_ |

_(Add real screenshots to `docs/screenshots/` and update these links.)_

---

## Features

- 📷 **Photo capture** with a capture flash animation and photo review
  (Use / Retake / Edit).
- 🎥 **Video recording** with a red recording indicator, `MM:SS` timer and a
  configurable max duration (default **60s**), plus playback review.
- 🔁 **Front/back camera switch** with an animated rotation icon.
- ⚡ **Flash modes** cycling **auto → on → off → torch**.
- 🔍 **Pinch-to-zoom** mapped to the controller's min/max zoom.
- 🎯 **Tap-to-focus** with an animated focus ring; sets focus **and** exposure
  point.
- ☀️ **Manual exposure** via a vertical slider.
- ⏱️ **Self-timer** — off / 3s / 5s / 10s with a large animated countdown.
- ▦ **Rule-of-thirds grid** overlay (CustomPainter).
- 🎨 **8 real-time color filters** (Normal, Warm, Cool, B&W, Sepia, Vintage,
  Vivid, Fade) previewed with `ColorFilter.matrix` and baked into the saved
  file with the `image` package.
- ✂️ **Image editor** — native crop (free / 1:1 / 4:3 / 16:9), rotate 90°,
  flip H/V, and brightness/contrast/saturation adjustment.
- 🖼️ **Gallery integration** — device photo grid (`photo_manager`) and simple
  single-pick (`image_picker`).
- 🔐 **Permission handling** — camera, microphone and photos, including the
  permanently-denied state with an "Open Settings" path.
- 🌙 Dark, full-screen camera UI with haptic feedback.

---

## Architecture

Clean Architecture with feature-based modules. Each feature is split into
`data` (services / plugin adapters), `domain` (entities) and `presentation`
(bloc / pages / widgets). The presentation layer never imports plugin types —
services translate plugin exceptions into the app's own `Failure` hierarchy.

```
┌─────────────────────────── presentation ───────────────────────────┐
│  Pages / Widgets  ──▶  Bloc / Cubit  ──▶  (events)                   │
└───────────────────────────────┬─────────────────────────────────────┘
                                 │ calls
┌───────────────────────────────▼─────────────── data ────────────────┐
│  CameraService · StorageService · FilterService · ImageEditorService │
│  GalleryService · PermissionService   (wrap camera / photo_manager…) │
└───────────────────────────────┬─────────────────────────────────────┘
                                 │ uses
┌───────────────────────────────▼────────────── domain ───────────────┐
│  CameraSettings · CapturedMedia · ColorFilterEntity (pure Dart)      │
└──────────────────────────────────────────────────────────────────────┘
```

- **State management:** `flutter_bloc` (`CameraBloc`, `EditorBloc`,
  `GalleryCubit`). States/events use `equatable`.
- **DI:** `get_it` (`lib/core/di/injection.dart`) — services are lazy
  singletons, blocs are factories.
- **Routing:** `go_router` (`lib/core/router/app_router.dart`).

> **Note on `freezed`:** the reference spec lists `freezed`, which requires a
> `build_runner` codegen step. To keep this repository **buildable as-is with
> no code generation**, bloc states/events use `equatable` instead — the same
> immutability and value-equality guarantees, no generated files.

### Folder structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/        app + filter constants
│   ├── di/               get_it setup
│   ├── errors/           exceptions + failures
│   ├── permissions/      permission_service
│   ├── router/           go_router config
│   └── theme/            dark theme
└── features/
    ├── camera/
    │   ├── data/services/       camera_service, storage_service, filter_service
    │   ├── domain/entities/     camera_settings, captured_media, color_filter
    │   └── presentation/        bloc/, pages/, widgets/
    ├── editor/
    │   ├── data/services/       image_editor_service
    │   └── presentation/        bloc/, pages/, widgets/
    ├── gallery/
    │   ├── data/services/       gallery_service
    │   └── presentation/        bloc/, pages/, widgets/
    └── shared/widgets/          loading_indicator, error_view
```

---

## Getting started

> This repository contains the **Dart source, tests and platform permission
> manifests**. Generate the platform runners once, then run:

```bash
# 1. Create the android/ios/etc. runners in-place (keeps lib/ and test/):
flutter create .

# 2. Fetch packages
flutter pub get

# 3. Run
flutter run
```

`flutter create .` will scaffold the native projects. The provided
`android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist` already
contain the required permission declarations — merge/keep them after scaffolding.

Requires **Flutter 3.24+** and **Dart 3.5+**.

---

## Permissions setup

### Android (`android/app/src/main/AndroidManifest.xml`)

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
```

- `photo_manager` also needs `minSdkVersion` **21+** in
  `android/app/build.gradle`.
- On Android 13+ the granular `READ_MEDIA_*` permissions are used; older
  versions fall back to `READ_EXTERNAL_STORAGE`. `permission_handler` resolves
  the correct one at runtime.

### iOS (`ios/Runner/Info.plist`)

```xml
<key>NSCameraUsageDescription</key>
<string>This app uses the camera to take photos and record video.</string>
<key>NSMicrophoneUsageDescription</key>
<string>This app uses the microphone to record audio while filming video.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs access to your photo library to pick and browse photos.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>This app saves the photos and videos you capture to your photo library.</string>
```

`image_cropper` additionally requires a `UIImagePickerController` entry and,
on Android, the `UCropActivity` in the manifest — both are added automatically
by `flutter create` / the plugin's manifest merge.

---

## Supported features by platform

| Feature                     | Android | iOS |
| --------------------------- | :-----: | :-: |
| Photo capture               |   ✅    | ✅  |
| Video recording + audio     |   ✅    | ✅  |
| Front/back switch           |   ✅    | ✅  |
| Flash (auto/on/off)         |   ✅    | ✅  |
| Torch                       |   ✅    | ✅  |
| Pinch zoom                  |   ✅    | ✅  |
| Tap focus / exposure point  |   ✅    | ✅  |
| Manual exposure offset      |   ✅    | ✅  |
| Real-time filters           |   ✅    | ✅  |
| Native crop (image_cropper) |   ✅    | ✅  |
| Gallery grid (photo_manager)|   ✅    | ✅  |

> Camera hardware behavior varies by device; simulators/emulators may report
> limited zoom/exposure ranges (handled defensively in the sliders).

---

## Testing

```bash
flutter test
flutter test --coverage      # generates coverage/lcov.info
```

Covered (hardware-independent) logic:

- **`CameraBloc`** state transitions (init success/failure, flash cycle, grid,
  filter, timer, capture-mode toggles) — `test/camera/camera_bloc_test.dart`.
- **`EditorBloc`** rotate/adjust/reset flows — `test/editor/editor_bloc_test.dart`.
- **Filter matrix** application & clamping — `test/camera/filter_service_test.dart`.
- **Settings & timer logic** — `test/camera/camera_settings_test.dart`.
- **Recording duration formatting** — `test/camera/recording_duration_test.dart`.
- **Widget tests** for controls, filter strip, overlays —
  `test/widgets/`.

Live camera capture cannot run in unit tests (no hardware), so those paths are
covered via mocked services rather than end-to-end.

---

## License

MIT — see `LICENSE`.
