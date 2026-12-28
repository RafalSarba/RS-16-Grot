@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start_RS-16.ps1" %*
if errorlevel 1 pause
