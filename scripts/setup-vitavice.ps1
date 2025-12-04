# VitalVice Flutter Environment Setup
param([switch]$Clean)

if ($Clean) { flutter clean; Remove-Item -Recurse "build/" -ErrorAction SilentlyContinue }
flutter pub get
flutter doctor --verbose
dart pub global activate flutterfire_cli
flutterfire configure --project=vitavice-prod
Write-Host "✅ VitalVice environment ready. Run 'flutter run' next." -ForegroundColor Green
