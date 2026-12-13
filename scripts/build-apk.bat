@echo off
setlocal enabledelayedexpansion
rem Baut die Debug-APK der Wochenplan-App unter Windows.
rem Voraussetzungen: Node.js 22+, JDK 21, Android SDK 36, ANDROID_HOME gesetzt.
rem Aufruf: scripts\build-apk.bat

cd /d "%~dp0\.."

where node >nul 2>nul || goto :no_node
for /f "tokens=1 delims=." %%v in ('node -p "process.versions.node"') do set NODE_MAJOR=%%v
if !NODE_MAJOR! LSS 22 goto :old_node

where java >nul 2>nul || goto :no_java
if "%ANDROID_HOME%"=="" if "%ANDROID_SDK_ROOT%"=="" goto :no_sdk

echo ==^> Abhaengigkeiten installieren
call npm install --no-audit --no-fund || goto :failed

echo.
echo ==^> Web-App nach www/ kopieren
call npm run build:web || goto :failed

if not exist "android" (
  echo.
  echo ==^> Android-Projekt erzeugen ^(einmalig^)
  call npx cap add android || goto :failed
)

echo.
echo ==^> Capacitor synchronisieren
call npx cap sync android || goto :failed

echo.
echo ==^> Debug-APK bauen ^(Gradle^)
cd android
call gradlew.bat assembleDebug --no-daemon || goto :failed
cd ..

set "APK=%CD%\android\app\build\outputs\apk\debug\app-debug.apk"
if not exist "%APK%" goto :no_apk

echo.
echo ======================================================
echo  FERTIG: %APK%
echo ======================================================
echo.
echo Installation: adb install -r "%APK%"
pause
exit /b 0

:no_node
echo FEHLER: Node.js fehlt. Bitte Node 22 oder neuer installieren.
pause
exit /b 1
:old_node
echo FEHLER: Node.js 22 oder neuer wird benoetigt. Gefunden:
node -v
pause
exit /b 1
:no_java
echo FEHLER: Java fehlt. Bitte JDK 21 installieren.
pause
exit /b 1
:no_sdk
echo FEHLER: ANDROID_HOME ist nicht gesetzt.
echo Beispiel: set ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk
pause
exit /b 1
:no_apk
echo FEHLER: APK wurde nach dem Build nicht gefunden.
pause
exit /b 1
:failed
echo.
echo FEHLER: Der Build ist abgebrochen. Siehe Ausgabe oben.
pause
exit /b 1
