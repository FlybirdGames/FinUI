# Publishing checklist

Use this checklist before publishing FinUI to pub.dev.

## Package metadata

- `pubspec.yaml` has the correct `name`, `description`, `version`, `homepage`, `repository`, `issue_tracker`, `documentation`, `topics`, and `platforms`.
- `README.md` documents installation, quick start, core APIs, navigation rules, and release checks.
- `CHANGELOG.md` has an entry for the version being published.
- `LICENSE` is present.
- `.pubignore` excludes generated and repository-only files.
- No `build/`, `.dart_tool/`, IDE files, or root `pubspec.lock` are included.

## Local validation

```bash
flutter pub get
dart format --set-exit-if-changed lib test example
flutter analyze
flutter test
flutter pub publish --dry-run
```

Read the dry-run file list before confirming publication.

## Versioning

Before `1.0.0`, public APIs may still change. Use:

- Patch releases for fixes: `0.1.1`.
- Minor releases for new APIs or behavior changes: `0.2.0`.
- Prerelease versions while testing unstable APIs: `0.2.0-dev.1`.

After `1.0.0`, breaking API changes should move the major version.
