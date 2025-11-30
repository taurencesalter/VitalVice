# GitHub Actions Local Testing
flutter analyze
flutter test --coverage
flutter build apk --release --split-per-abi
flutter build ios --release --no-codesign
flutter build web --release
Write-Host "✅ All builds complete. Artifacts in build/ folder." -ForegroundColor Green
