@echo off
cd /d "%~dp0"
if not exist "cheminee.exe" call blood build
".\cheminee.exe" %*
