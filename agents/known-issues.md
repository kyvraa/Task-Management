# Known issues and follow-up candidates

These are candidates from a shallow repository check, not a complete code audit. Confirm before resolving them.

- The Flutter project is nested in `remake/` while the repository root contains a separate `README.md`; contributors may miss the package root.
- `remake/pubspec.yaml` still declares package name `remake` and description `A new Flutter project.`; confirm intended publishing/app identity before changing metadata.
- Dependency constraints include versions that may be dated. Check compatibility and lockfile impact before upgrading.
- The quick tree check found only `remake/test/widget_test.dart`; domain/data behavior coverage may be limited and needs an intentional test plan.
- The repository README may have clone URL or project-name mismatches; compare its instructions with the current remote and package before editing.
- Flutter SDK is unavailable on this VM, so Flutter commands cannot currently be verified here.
- The image asset directory declared by `remake/pubspec.yaml` is absent from this checkout; verify asset resolution with Flutter before building.

Do not treat these observations as approved product changes. Update this file when an item is verified, fixed, or ruled out.

## Verification limits

This setup checked the tree and package manifest only. README mismatch remains a candidate; dependency age does not by itself establish a compatibility problem.
