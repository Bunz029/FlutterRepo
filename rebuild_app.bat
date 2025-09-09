@echo off
echo ========================================
echo ISU E-Map Flutter App Rebuild Script
echo ========================================
echo.

echo Cleaning Flutter project...
flutter clean

echo.
echo Getting dependencies...
flutter pub get

echo.
echo Building and running the app...
echo Note: Make sure your Laravel server is running on 192.168.0.103:8000
echo.
flutter run

pause
