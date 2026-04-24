@echo off
REM Launches the read-only dev checklist (PowerShell).
REM Usage: Run-DevCheck.cmd
REM        Run-DevCheck.cmd -ProjectPath "C:\path\to\first-app-langgraph"
REM Optional: set FIRST_APP_LANGGRAPH_ROOT before running.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Check-DevEnvironment.ps1" %*
exit /b %ERRORLEVEL%
