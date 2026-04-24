# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
flutter pub get          # Install dependencies
flutter pub upgrade      # Upgrade dependencies
flutter analyze          # Static analysis (flutter_lints)
flutter test             # Run all tests
flutter test test/widget_test.dart  # Run a single test file
flutter run              # Run on connected device/emulator
flutter build apk        # Build Android APK
flutter build ios        # Build iOS
flutter build web        # Build web
```

## Architecture

This is a Lumen template using **MVP + Provider** state management.

### Core Pattern

Every feature screen inherits from `BaseScreen` (in `lib/utils/base_utils/base_screen/`), which wires together:

- A **Provider** (`BaseProvider extends ChangeNotifier`) for reactive UI state
- A **Presenter** (`BasePresenter`) for business logic
- `ChangeNotifierProvider` integration and configurable scaffold (AppBar, FAB, bottom nav)

```dart
class MyScreen extends BaseScreen<MyProvider, MyPresenter> {
  @override MyProvider setProvider() => MyProvider();
  @override MyPresenter setPresenter() => MyPresenter();
  @override Widget createView() => /* UI */;
}
```

### Key Utilities (`lib/utils/`)

| Directory                   | Purpose                                                                                     |
| --------------------------- | ------------------------------------------------------------------------------------------- |
| `api_utils/`                | Dio HTTP client with auth interceptors and token refresh; `BaseResponse<T>` generic wrapper |
| `base_utils/`               | `BaseScreen`, `BaseView`, `BaseProvider`, `BasePresenter` base classes                      |
| `shared_preferences_utils/` | Typed enum-based SharedPreferences abstraction                                              |
| `res/`                      | `AppColors`, `AppStrings`, `AppTheme`, `AppAsset` — all constants live here                 |
| `fab_utils/`                | Reusable FAB component                                                                      |

### API Client

`ApiClient` is a singleton (`ApiClient.instance()`) built on Dio. It handles:

- Bearer token attachment via interceptor
- Automatic token refresh on 401 with loop prevention
- Session expiration and 403 unauthorized access callbacks
- Pre-defined endpoint constants for Auth, Users, Communities, Events, Posts, Friends, Reports

### Resources

All colors, strings, asset paths, and theme configuration are centralized in `lib/utils/res/`. Add new values there rather than inline.

- `AppColors` — Material color palettes and named constants
- `AppTheme` — `ThemeData` with Google Fonts (Cabin, Inter, Roboto) and Material 3
- `AppAsset` — Paths to graphics, icons, and Lottie animations
- `AppStrings` — User-facing string constants
