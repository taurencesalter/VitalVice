# Sync Apple HealthKit & Health Connect
flutter packages pub run health:latest_data
flutter packages pub run health_connect:authorize
Write-Host "✅ Health metrics synced (HRV/BP/Sleep). Check lib/services/health_service.dart" -ForegroundColor Green
