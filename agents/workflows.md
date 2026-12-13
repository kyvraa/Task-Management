# Workflows

The Flutter package root is `remake/`; execute Flutter and Dart package commands from there.

| Goal | Command |
|---|---|
| Resolve dependencies | `flutter pub get` |
| Analyze | `flutter analyze` |
| Run tests | `flutter test` |
| Launch a configured target | `flutter run` |
| Build a target | `flutter build <platform>` |

The Flutter SDK is not available on the current VM. These commands are documented for contributors but have not been verified here. Platform folders present in the package are Android, iOS, Linux, macOS, web, and Windows; build prerequisites vary by host platform.

Do not include Firebase secrets or configuration values in command examples. Consult project-owned setup documentation and local secure configuration when Firebase setup is required.
