@echo off
"C:\Program Files\Docker\Docker\Docker Desktop.exe" > C:\jellyfin\dockerstart.log 2>&1
echo EXIT %ERRORLEVEL% >> C:\jellyfin\dockerstart.log
