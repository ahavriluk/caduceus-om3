@echo off
rem Unofficial video-sharpening alpha.2: diagnostic test version, not upstream stable.
cd /d "%~dp0"
where py >nul 2>nul && (py -3 firmware\patch.py --release v0.40.3-video-sharpening-alpha.2 %*) || (python firmware\patch.py --release v0.40.3-video-sharpening-alpha.2 %*)
echo.
pause
