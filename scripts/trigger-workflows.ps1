# Trigger CI/CD workflows manually
gh workflow run flutter-ci.yml --ref feature/ci-cd-setup
gh workflow run android-apk.yml --ref feature/ci-cd-setup
gh pr create --title "CI/CD Pipeline Update" --body "Automated workflow validation" --base develop --head feature/ci-cd-setup
Write-Host "✅ Workflows triggered + PR created." -ForegroundColor Green
