# Conventions

- Use package:task_management/... for local imports and exports. Document public classes and functions with ///.
- Follow the existing Dart formatting and `analysis_options.yaml` lint configuration.
- Use null-safe Dart compatible with the package SDK range (`>=3.4.0 <4.0.0`).
- Keep UI and state orchestration in presentation, business rules/contracts in domain, and Firebase/data mapping in data.
- Reuse the existing task entity, repository contract, and use cases when extending task behavior; inspect their current APIs before editing.
- Register new app dependencies through `lib/core/di/injection.dart` consistently with existing registrations.
- Keep routes in the existing presentation routing area and shared visual styles/components in their current common locations unless a task justifies a boundary change.
- Use English for repository documentation. Do not put credentials, Firebase config values, or other secrets in code or docs.
- Run available Flutter checks from the repository root. On this VM the Flutter SDK is unavailable, so listed Flutter commands are unverified here.

## Review guidance

Inspect the affected layer before extending its patterns. These guidelines describe intended practice; this setup adds no automated boundary enforcement.
Update the relevant context file alongside changes that make it inaccurate.
