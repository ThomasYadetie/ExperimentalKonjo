@echo off
echo Starting Stock Analyzer GUI...

REM Check if Java is available
java -version >nul 2>&1
if errorlevel 1 (
    echo Error: Java is not installed or not in PATH
    pause
    exit /b 1
)

REM Check if the Java file exists
if not exist "StockAnalyzerGUI.class" (
    echo Compiling StockAnalyzerGUI.java...
    javac StockAnalyzerGUI.java
    if errorlevel 1 (
        echo Error: Failed to compile StockAnalyzerGUI.java
        pause
        exit /b 1
    )
)

REM Run the application
echo Launching Stock Analyzer GUI...
java StockAnalyzerGUI

echo Stock Analyzer GUI has been closed.
pause
