# Publish to GitHub

Create an empty repository named `dozunda`, then run:

```bash
git init
git branch -M main
git add .
git commit -m "feat: publish Dozunda portfolio project"
git remote add origin https://github.com/dveritabani/dozunda.git
git push -u origin main
```

After the first `flutter pub get`, commit `pubspec.lock` for reproducible application builds:

```bash
git add pubspec.lock
git commit -m "chore: lock Flutter dependencies"
git push
```

Before making the repository public:

1. Confirm that GitHub Actions passes.
2. Add real screenshots according to `docs/SCREENSHOTS.md`.
3. Add repository topics: `flutter`, `dart`, `medication-reminder`, `sqlite`, `sqlcipher`, `mobile-app`.
4. Add `docs/banner.png` as the repository social preview.
