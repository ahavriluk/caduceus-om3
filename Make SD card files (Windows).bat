@echo off
rem Unofficial video-sharpening alpha.1: makes the test version, not upstream stable.
cd /d "%~dp0"
where py >nul 2>nul && (py -3 firmware\patch.py --release v0.40.3-video-sharpening-alpha.1 %*) || (python firmware\patch.py --release v0.40.3-video-sharpening-alpha.1 %*)
echo.
pause
