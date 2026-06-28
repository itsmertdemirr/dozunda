# Contributing

1. Create a branch from `develop`.
2. Use a descriptive branch name such as `feature/calendar-filter`.
3. Run the quality checks before opening a pull request:

```bash
dart format lib test
flutter analyze
flutter test
```

4. Keep pull requests focused and describe the user-facing change.
5. Do not commit secrets, signing files, generated build folders, or local SDK paths.
