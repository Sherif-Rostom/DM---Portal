@echo off
REM Archive and Cleanup Activity Logs
REM This script exports activity logs to Excel (saves to Desktop) and deletes old logs
REM Run every 3 days at 10:00 PM via Windows Task Scheduler

echo ========================================
echo Activity Logs Archive and Cleanup
echo ========================================
echo.
echo Archives will be saved to your Desktop
echo (same location as SQL database backups)
echo.
echo Started at: %date% %time%
echo.

REM Change to script directory
cd /d C:\xampp\htdocs

REM Run PHP script
C:\xampp\php\php.exe php\archive_and_cleanup_activity_logs.php

echo.
echo Completed at: %date% %time%
echo ========================================
echo.

REM Keep window open for 5 seconds to see results
timeout /t 5 /nobreak >nul
