@echo off
rem Fork launcher: published video-sharpening alpha.2, not this unreleased branch build.
rem Uses Python if the computer has it. Otherwise downloads Python's official portable build (no installer).
cd /d "%~dp0"
set "PYURL=https://www.python.org/ftp/python/3.12.8/python-3.12.8-embed-amd64.zip"
set "PYSHA=8d3f33be9eb810f23c102f08475af2854e50484b8e4e06275e937be61ce3d2fb"
set "PYDIR=%~dp0python-portable"
set "PYZIP=%TEMP%\om3-python-portable.zip"

where py >nul 2>nul && (py -3 -c "import sys" >nul 2>nul && (py -3 firmware\patch.py --release v0.40.3-video-sharpening-alpha.2 %* & goto :done))
if not exist "%PYDIR%\python.exe" (
  echo Downloading Python ^(about 10 MB, one time^)...
  powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; Invoke-WebRequest '%PYURL%' -OutFile '%PYZIP%'; $hash=certutil.exe -hashfile '%PYZIP%' SHA256; if ($LASTEXITCODE -ne 0 -or -not ($hash -match '^%PYSHA%$')) { throw 'the download is damaged (checksum)' }; New-Item -ItemType Directory -Path '%PYDIR%' -Force | Out-Null; tar.exe -xf '%PYZIP%' -C '%PYDIR%'; if ($LASTEXITCODE -ne 0) { throw 'could not extract Python; install Python from python.org' }"
  if errorlevel 1 (
    echo.
    echo Stopped: could not get Python. Check the internet connection and try again,
    echo or install Python from python.org and run this file again.
    rmdir /s /q "%PYDIR%" >nul 2>nul
    goto :done
  )
)
"%PYDIR%\python.exe" firmware\patch.py --release v0.40.3-video-sharpening-alpha.2 %*

:done
echo.
pause
