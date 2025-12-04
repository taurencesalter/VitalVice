# Deploy from Codespaces to Firebase Hosting
git checkout feature/ci-cd-setup
git pull origin feature/ci-cd-setup
flutter build web --release
firebase deploy --only hosting
gh codespace create --repo kingozone/VitalVice --branch feature/ci-cd-setup
Write-Host "✅ Deployed to Firebase + Codespace ready." -ForegroundColor Green
